[CmdletBinding()]
param([switch]$Recreate)

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
Add-Type -AssemblyName System.Net.Http
$handler = New-Object System.Net.Http.HttpClientHandler
$handler.AllowAutoRedirect = $false
$handler.UseProxy = $false
$handler.UseCookies = $false
$client = New-Object System.Net.Http.HttpClient($handler)
$client.Timeout = [TimeSpan]::FromSeconds(8)

function Assert-Check($Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Get-Containers([string[]]$Names) {
    $json = docker inspect --type container $Names | Out-String
    Assert-Check ($LASTEXITCODE -eq 0) 'Docker container inspection failed.'
    foreach ($container in (ConvertFrom-Json -InputObject $json)) { $container }
}

function Invoke-Local([string]$Method, [string]$Url, [int[]]$Expected, $Headers = @{}, $Content = $null) {
    $request = New-Object System.Net.Http.HttpRequestMessage(([System.Net.Http.HttpMethod]::new($Method)), $Url)
    try {
        foreach ($key in $Headers.Keys) {
            [void]$request.Headers.TryAddWithoutValidation($key, $Headers[$key])
        }
        if ($null -ne $Content) { $request.Content = $Content }
        $response = $client.SendAsync($request).GetAwaiter().GetResult()
        if ([int]$response.StatusCode -notin $Expected) {
            $errorCode = ''
            try {
                $body = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult() | ConvertFrom-Json
                if ($body.errorCode -cmatch '^[A-Z0-9_]+$') { $errorCode = " [$($body.errorCode)]" }
            } catch {}
            throw "$Method $Url returned HTTP $([int]$response.StatusCode)$errorCode"
        }
        $response
    } finally {
        $request.Dispose()
    }
}

function Read-Json($Response) {
    $Response.Content.ReadAsStringAsync().GetAwaiter().GetResult() | ConvertFrom-Json
}

function Get-Header($Response, [string]$Name) {
    if ($Response.Headers.Contains($Name)) { $Response.Headers.GetValues($Name) }
}

function Login([string]$Url, [string]$Origin, [string]$Email, [string]$Secret, [string]$Portal) {
    $payload = @{
        identifier = $Email
        password = [IO.File]::ReadAllText((Join-Path (Get-Location) ".env.secrets/$Secret")).Trim()
    }
    if ($Portal -eq 'mobile') { $payload.platform = 'web' }
    if ($Portal) { $payload.portal = $Portal }
    $content = New-Object System.Net.Http.StringContent(
        ($payload | ConvertTo-Json -Compress), [Text.Encoding]::UTF8, 'application/json')
    Invoke-Local POST $Url 200 @{ Origin = $Origin; 'Sec-Fetch-Site' = 'same-origin' } $content
}

try {
    $config = (docker compose config --format json | Out-String) | ConvertFrom-Json
    Assert-Check ($LASTEXITCODE -eq 0 -and $config.name -eq 'hd-devops') 'Unexpected Compose project.'
    $ports = $config.services.gateway.ports
    $backendPort = ($ports | Where-Object { $_.target -eq 8080 -and $_.published -ne '3000' }).published
    $api = "http://localhost:$backendPort/v1"
    $web = "http://localhost:$(($ports | Where-Object target -EQ 8081).published)"
    $admin = "http://localhost:$(($ports | Where-Object target -EQ 8082).published)"
    $mobile = "http://localhost:$(($ports | Where-Object target -EQ 8083).published)"

    $running = @('backend','ai','web','admin','mobile-web','postgres','minio','fhir','gateway')
    $jobs = @('db-migrate','minio-init')
    $containers = @(Get-Containers (($running + $jobs) | ForEach-Object { "hd-devops-$_" }))
    foreach ($container in $containers) {
        Assert-Check ($container.Config.Labels.'com.docker.compose.project' -eq 'hd-devops') 'Unexpected project label.'
        $service = $container.Config.Labels.'com.docker.compose.service'
        foreach ($network in $container.NetworkSettings.Networks.PSObject.Properties.Name) {
            $private = $network -in @('hd-devops_edge','hd-devops_data','hd-devops_integrations')
            Assert-Check ($private -or ($service -eq 'gateway' -and $network -eq 'hd-devops_ingress')) "Unexpected network on $service."
        }
        foreach ($mount in $container.Mounts) {
            if ($mount.Type -eq 'volume') {
                Assert-Check ($mount.Name -eq "hd-devops_$service") "Unexpected data volume on $service."
            }
        }
        foreach ($port in $container.HostConfig.PortBindings.PSObject.Properties.Value) {
            foreach ($binding in $port) {
                Assert-Check ($service -eq 'gateway' -and $binding.HostIp -eq '127.0.0.1') "Unexpected host binding on $service."
            }
        }
        if ($service -in $jobs) {
            Assert-Check ($container.State.Status -eq 'exited' -and $container.State.ExitCode -eq 0) "$service did not complete."
        } else {
            Assert-Check ($container.State.Health.Status -eq 'healthy') "$service is not healthy."
        }
    }
    $networks = (docker network inspect hd-devops_edge hd-devops_data hd-devops_integrations hd-devops_ingress | Out-String) | ConvertFrom-Json
    Assert-Check ($LASTEXITCODE -eq 0 -and $networks.Count -eq 4) 'Unexpected Compose networks.'
    foreach ($network in $networks) {
        Assert-Check (($network.Name -eq 'hd-devops_ingress') -ne $network.Internal) "Unexpected network isolation on $($network.Name)."
        foreach ($member in $network.Containers.PSObject.Properties.Value) {
            Assert-Check ($member.Name -in ($containers.Name | ForEach-Object { $_.TrimStart('/') })) "Unrelated container on $($network.Name)."
            if ($network.Name -eq 'hd-devops_ingress') {
                Assert-Check ($member.Name -eq 'hd-devops-gateway') 'Unexpected ingress network member.'
            }
        }
    }
    foreach ($service in @('backend','ai','web','admin','mobile-web','gateway')) {
        $status = docker compose exec -T $service cat /proc/1/status | Select-String '^Uid:'
        Assert-Check ($LASTEXITCODE -eq 0 -and "$status" -match '^Uid:\s+[1-9]\d*\s+[1-9]\d*\s') "PID 1 has an unexpected UID on $service."
    }
    Write-Output 'PASS container health, init jobs, loopback bindings, dedicated volumes, and non-root application processes'

    Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'Check-DevOpsDatabase.cjs') |
        docker compose exec -T backend sh ./runtime-env.sh node
    Assert-Check ($LASTEXITCODE -eq 0) 'Database check failed.'

    $health = Read-Json (Invoke-Local GET "$api/health" 200)
    Assert-Check ($health.db -eq 'ok' -and $health.ai -eq 'ok') 'Backend cannot reach private dependencies.'
    $null = Invoke-Local GET "$api/health/ready" 200
    $null = Invoke-Local GET 'http://localhost:3000/v1/health/ready' 200
    $null = Invoke-Local GET "$web/status" 200
    $null = Invoke-Local GET "$web/api/proxy/v1/health" 200
    $null = Invoke-Local GET "$admin/api/health" 200
    $null = Invoke-Local GET "$mobile/" 200
    $null = Invoke-Local GET "$mobile/flutter_bootstrap.js" 200
    $null = Invoke-Local GET "$mobile/main.dart.js" 200

    $allowed = Invoke-Local OPTIONS 'http://localhost:3000/v1/auth/login' 204 @{
        Origin = $mobile; 'Access-Control-Request-Method' = 'POST'; 'Access-Control-Request-Headers' = 'content-type'
    }
    Assert-Check ((Get-Header $allowed 'Access-Control-Allow-Origin') -eq $mobile) 'Expected mobile origin was rejected.'
    $denied = Invoke-Local OPTIONS "$api/auth/login" @(204, 404) @{
        Origin = 'https://unrelated.example.invalid'; 'Access-Control-Request-Method' = 'POST'
    }
    Assert-Check (-not $denied.Headers.Contains('Access-Control-Allow-Origin')) 'Unexpected origin was accepted.'
    Write-Output 'PASS backend readiness, web health proxy, admin and Flutter assets, and exact-origin CORS'

    $rejected = Read-Json (Invoke-Local POST "$web/api/auth/login" 403 @{ Origin = 'https://unrelated.example.invalid' })
    Assert-Check ($rejected.errorCode -eq 'CSRF_FORBIDDEN') 'The web portal accepted an untrusted origin.'
    $orgLogin = Login "$web/api/auth/login" $web 'staff@example.invalid' 'demo_staff' 'org'
    $orgBody = Read-Json $orgLogin
    $orgCookie = @(Get-Header $orgLogin 'Set-Cookie' | Where-Object { $_ -match '^hd_access_token=[^;]+;.*' })
    Assert-Check ($orgCookie.Count -eq 1 -and $orgCookie[0] -match 'httponly' -and $orgCookie[0] -match 'secure' -and -not $orgBody.accessToken) 'Web did not keep authentication in a secure cookie.'
    $null = Invoke-Local GET "$web/api/auth/me" 200 @{ Cookie = $orgCookie[0].Split(';')[0] }
    $adminLogin = Login "$admin/api/proxy/auth/login" $admin 'admin@example.invalid' 'demo_admin' ''
    $adminBody = Read-Json $adminLogin
    $adminCookie = @(Get-Header $adminLogin 'Set-Cookie' | Where-Object { $_ -match '^hd_admin_mfa=[^;]+;.*' })
    Assert-Check ($adminBody.mfaRequired -and -not $adminBody.mfaToken -and $adminCookie.Count -eq 1 -and
        $adminCookie[0] -match 'httponly' -and $adminCookie[0] -match 'secure') 'Admin login did not enforce MFA with a secure cookie.'
    Write-Output 'PASS web staff sign-in and current-session proxy, and admin MFA challenge'

    $patient = Read-Json (Login "$api/auth/login" $mobile 'patient.one@example.invalid' 'demo_patient' 'mobile')
    $second = Read-Json (Login "$api/auth/login" $mobile 'patient.two@example.invalid' 'demo_patient_two' 'mobile')
    Assert-Check ($patient.accessToken -and $second.accessToken) 'Patient authentication did not issue sessions.'
    $own = @{ Authorization = "Bearer $($patient.accessToken)" }
    $other = @{ Authorization = "Bearer $($second.accessToken)" }
    $null = Invoke-Local GET "$api/phr/me" 401
    $null = Invoke-Local GET "$api/phr/me" 200 $own
    $null = Invoke-Local GET "$api/phr/me/timeline" 200 $own

    $png = [Convert]::FromBase64String('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a3ioAAAAASUVORK5CYII=')
    $form = New-Object System.Net.Http.MultipartFormDataContent
    $attachment = [System.Net.Http.ByteArrayContent]::new($png)
    $attachment.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new('image/png')
    $form.Add($attachment, 'file', 'synthetic.png')
    $form.Add([System.Net.Http.StringContent]::new('other'), 'docType')
    $document = Read-Json (Invoke-Local POST "$api/phr/documents" 201 $own $form)
    $id = $document.data.id
    Assert-Check ($id -match '^[0-9a-f-]{36}$') 'Storage upload did not create a document reference.'
    $downloadUrl = "$api/phr/documents/$id/download"
    $received = (Invoke-Local GET $downloadUrl 200 $own).Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
    Assert-Check ([Convert]::ToBase64String($received) -eq [Convert]::ToBase64String($png)) 'Downloaded file differs from upload.'
    $null = Invoke-Local GET $downloadUrl @(403, 404) $other
    Write-Output 'PASS patient sign-in, guarded PHR and timeline, byte-identical MinIO upload/download, and cross-patient denial'

    Get-Content -Raw -LiteralPath (Join-Path $PSScriptRoot 'Check-DevOpsFhir.cjs') |
        docker compose exec -T backend node - $id
    Assert-Check ($LASTEXITCODE -eq 0) 'Private FHIR synchronization check failed.'

    if ($Recreate) {
        $dataServices = @('hd-devops-postgres','hd-devops-minio')
        $before = @(Get-Containers $dataServices)
        docker compose --progress quiet up -d --no-deps --force-recreate --wait --wait-timeout 120 postgres minio
        Assert-Check ($LASTEXITCODE -eq 0) 'Local PostgreSQL or MinIO recreation failed.'
        $after = @(Get-Containers $dataServices)
        foreach ($old in $before) {
            $new = $after | Where-Object Name -EQ $old.Name
            $oldVolume = @($old.Mounts | Where-Object Type -EQ 'volume')
            $newVolume = @($new.Mounts | Where-Object Type -EQ 'volume')
            Assert-Check ($new.Id -ne $old.Id -and $oldVolume.Count -eq 1 -and $newVolume.Count -eq 1 -and
                $newVolume[0].Name -eq $oldVolume[0].Name) "Unexpected recreation result for $($old.Name)."
        }
        # Existing Prisma connections can close during recreation. Wait for readiness to recover.
        $deadline = [DateTime]::UtcNow.AddSeconds(45)
        do {
            $readiness = Invoke-Local GET "$api/health/ready" @(200, 502, 503)
            if ([int]$readiness.StatusCode -eq 200) { break }
            Start-Sleep -Seconds 2
        } while ([DateTime]::UtcNow -lt $deadline)
        Assert-Check ([int]$readiness.StatusCode -eq 200) 'Backend readiness did not recover after recreation.'
        $received = (Invoke-Local GET $downloadUrl 200 $own).Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
        Assert-Check ([Convert]::ToBase64String($received) -eq [Convert]::ToBase64String($png)) 'Stored document failed after recreation.'
        Write-Output 'PASS new PostgreSQL and MinIO container IDs, same volumes, original authenticated document still readable'
    }
} finally {
    $client.Dispose()
}
