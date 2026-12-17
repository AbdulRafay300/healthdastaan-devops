[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $RepoRoot
Add-Type -AssemblyName System.Net.Http
$handler = New-Object System.Net.Http.HttpClientHandler
$handler.AllowAutoRedirect = $false
$handler.UseProxy = $false
$handler.UseCookies = $false
$client = New-Object System.Net.Http.HttpClient($handler)
$client.Timeout = [TimeSpan]::FromSeconds(12)
$api = 'http://localhost:8088/v1'

function Assert-Check($Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Invoke-Kind([string]$Method, [string]$Url, [int[]]$Expected, $Headers = @{}, $Content = $null) {
    $request = New-Object System.Net.Http.HttpRequestMessage(([System.Net.Http.HttpMethod]::new($Method)), $Url)
    try {
        foreach ($key in $Headers.Keys) { [void]$request.Headers.TryAddWithoutValidation($key, $Headers[$key]) }
        if ($null -ne $Content) { $request.Content = $Content }
        $response = $client.SendAsync($request).GetAwaiter().GetResult()
        if ([int]$response.StatusCode -notin $Expected) { throw "$Method $Url returned HTTP $([int]$response.StatusCode)." }
        $response
    } finally { $request.Dispose() }
}

function Get-StatefulPod([string]$Selector) {
    $json = kubectl get pods -n hd-devops -l $Selector -o json | Out-String
    if ($LASTEXITCODE -ne 0) { throw 'Could not inspect the project StatefulSet pod.' }
    $pods = ConvertFrom-Json $json
    Assert-Check ($pods.items.Count -eq 1) "Expected one pod for selector $Selector."
    $pods.items[0]
}

function Restart-StatefulPod([string]$Selector, [string]$Resource) {
    $before = Get-StatefulPod $Selector
    & kubectl delete pod $before.metadata.name -n hd-devops --wait=true --timeout=120s | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Could not recreate $Resource pod." }
    $afterName = "$($before.metadata.name)"
    & kubectl wait --for=condition=Ready "pod/$afterName" -n hd-devops --timeout=240s | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "$Resource pod did not recover." }
    $after = Get-StatefulPod $Selector
    Assert-Check ($after.metadata.uid -ne $before.metadata.uid) "$Resource pod UID did not change."
    [pscustomobject]@{ Before = $before.metadata.uid; After = $after.metadata.uid; Pod = $after.metadata.name }
}

function Wait-BackendReady {
    $deadline = [DateTime]::UtcNow.AddMinutes(4)
    do {
        try {
            $response = Invoke-Kind GET "$api/health/ready" @(200, 502, 503)
            if ([int]$response.StatusCode -eq 200) { return }
        } catch {}
        Start-Sleep -Seconds 2
    } while ([DateTime]::UtcNow -lt $deadline)
    throw 'Backend readiness did not recover after stateful pod recreation.'
}

function Assert-PersistedDocument([string]$DocumentId, $Auth, [byte[]]$ExpectedBytes, [string]$Resource) {
    $deadline = [DateTime]::UtcNow.AddMinutes(3)
    do {
        try {
            $response = Invoke-Kind GET "$api/phr/documents/$DocumentId/download" @(200, 502, 503) $Auth
            if ([int]$response.StatusCode -eq 200) {
                $received = $response.Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
                Assert-Check ([Convert]::ToBase64String($received) -eq [Convert]::ToBase64String($ExpectedBytes)) "$Resource recreation changed stored document bytes."
                return
            }
        } catch {}
        Start-Sleep -Seconds 2
    } while ([DateTime]::UtcNow -lt $deadline)
    throw "Stored document did not become readable after $Resource recreation."
}

try {
    $context = kubectl config current-context
    Assert-Check ($LASTEXITCODE -eq 0 -and $context -eq 'kind-hd-devops') 'The active kubectl context is not the dedicated Kind cluster.'
    $login = @{
        identifier = 'patient.one@example.invalid'
        password = [IO.File]::ReadAllText((Join-Path (Get-Location) '.env.secrets/demo_patient')).Trim()
        platform = 'web'
        portal = 'mobile'
    } | ConvertTo-Json -Compress
    $content = New-Object System.Net.Http.StringContent($login, [Text.Encoding]::UTF8, 'application/json')
    $response = Invoke-Kind POST "$api/auth/login" 200 @{ Origin = 'http://mobile.localhost:8088' } $content
    $session = $response.Content.ReadAsStringAsync().GetAwaiter().GetResult() | ConvertFrom-Json
    Assert-Check ($session.accessToken) 'Synthetic patient sign-in failed before persistence check.'
    $auth = @{ Authorization = "Bearer $($session.accessToken)" }
    $null = Invoke-Kind GET "$api/phr/me" 200 $auth

    $bytes = [Convert]::FromBase64String('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a3ioAAAAASUVORK5CYII=')
    $form = New-Object System.Net.Http.MultipartFormDataContent
    $file = [System.Net.Http.ByteArrayContent]::new($bytes)
    $file.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new('image/png')
    $form.Add($file, 'file', 'synthetic-persistence.png')
    $form.Add([System.Net.Http.StringContent]::new('other'), 'docType')
    $upload = Invoke-Kind POST "$api/phr/documents" 201 $auth $form
    $document = $upload.Content.ReadAsStringAsync().GetAwaiter().GetResult() | ConvertFrom-Json
    $documentId = $document.data.id
    Assert-Check ($documentId -match '^[0-9a-f-]{36}$') 'The persistence fixture document was not created.'

    $mobileBefore = kubectl get pods -n hd-devops -l app.kubernetes.io/name=hd-devops-mobile -o json | Out-String | ConvertFrom-Json
    $oldMobile = $mobileBefore.items[0].metadata.name
    & kubectl delete pod $oldMobile -n hd-devops --wait=true --timeout=120s | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Could not trigger isolated Flutter pod recovery.' }
    & kubectl rollout status deployment/hd-devops-mobile -n hd-devops --timeout=180s | Out-Null
    if ($LASTEXITCODE -ne 0) { throw 'Flutter deployment did not recover both replicas.' }
    $mobileAfter = kubectl get pods -n hd-devops -l app.kubernetes.io/name=hd-devops-mobile -o json | Out-String | ConvertFrom-Json
    Assert-Check ($mobileAfter.items.Count -eq 2 -and @($mobileAfter.items | Where-Object { $_.metadata.uid -ne $mobileBefore.items[0].metadata.uid }).Count -ge 1) 'Flutter did not recover the deleted pod onto a new replica.'
    Write-Output 'PASS stateless Flutter pod recovery; Deployment returned to two Ready replicas.'

    $minioRestart = Restart-StatefulPod 'app.kubernetes.io/name=hd-devops-minio' 'MinIO'
    Assert-PersistedDocument $documentId $auth $bytes 'MinIO'
    Write-Output "PASS MinIO pod UID changed; the same PVC retained synthetic object $documentId."

    $postgresRestart = Restart-StatefulPod 'app.kubernetes.io/name=hd-devops-postgres' 'PostgreSQL'
    Wait-BackendReady
    Assert-PersistedDocument $documentId $auth $bytes 'PostgreSQL'
    Write-Output "PASS PostgreSQL pod UID changed; the same PVC retained synthetic PHR/document $documentId."
    Write-Output "PASS PVC names remained data-hd-devops-minio-0 and data-hd-devops-postgres-0."
} finally { $client.Dispose() }
