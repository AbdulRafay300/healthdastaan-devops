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
$web = 'http://localhost:8088'
$admin = 'http://admin.localhost:8088'
$mobile = 'http://mobile.localhost:8088'

function Assert-Check($Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Invoke-Kind([string]$Method, [string]$Url, [int[]]$Expected, $Headers = @{}, $Content = $null, [string]$HostName = '') {
    $request = New-Object System.Net.Http.HttpRequestMessage(([System.Net.Http.HttpMethod]::new($Method)), $Url)
    try {
        if ($HostName) { $request.Headers.Host = "$HostName`:8088" }
        foreach ($key in $Headers.Keys) {
            if ($key -eq 'Host') { $request.Headers.Host = $Headers[$key] }
            else { [void]$request.Headers.TryAddWithoutValidation($key, $Headers[$key]) }
        }
        if ($null -ne $Content) { $request.Content = $Content }
        $response = $client.SendAsync($request).GetAwaiter().GetResult()
        if ([int]$response.StatusCode -notin $Expected) {
            throw "$Method $Url returned HTTP $([int]$response.StatusCode)."
        }
        $response
    } finally { $request.Dispose() }
}

function Read-Json($Response) {
    $Response.Content.ReadAsStringAsync().GetAwaiter().GetResult() | ConvertFrom-Json
}

function Login([string]$Url, [string]$Origin, [string]$Email, [string]$Secret, [string]$Portal, [string]$HostName = '') {
    $payload = @{
        identifier = $Email
        password = [IO.File]::ReadAllText((Join-Path (Get-Location) ".env.secrets/$Secret")).Trim()
    }
    if ($Portal -eq 'mobile') { $payload.platform = 'web' }
    if ($Portal) { $payload.portal = $Portal }
    $content = New-Object System.Net.Http.StringContent(
        ($payload | ConvertTo-Json -Compress), [Text.Encoding]::UTF8, 'application/json')
    Invoke-Kind POST $Url 200 @{ Origin = $Origin; 'Sec-Fetch-Site' = 'same-origin' } $content $HostName
}

try {
    $context = kubectl config current-context
    Assert-Check ($LASTEXITCODE -eq 0 -and $context -eq 'kind-hd-devops') 'The active kubectl context is not the dedicated Kind cluster.'
    $health = Read-Json (Invoke-Kind GET "$api/health" 200)
    Assert-Check ($health.db -eq 'ok' -and $health.ai -eq 'ok') 'Backend cannot reach its private database or AI service.'
    $null = Invoke-Kind GET "$api/health/ready" 200
    $null = Invoke-Kind GET "$web/status" 200
    $null = Invoke-Kind GET "$web/api/proxy/v1/health" 200
    $null = Invoke-Kind GET "$web/api/health" 200 @{} $null 'admin.localhost'
    $null = Invoke-Kind GET "$web/healthz" 204 @{} $null 'mobile.localhost'
    $null = Invoke-Kind GET "$web/flutter_bootstrap.js" 200 @{} $null 'mobile.localhost'
    $null = Invoke-Kind GET "$web/main.dart.js" 200 @{} $null 'mobile.localhost'
    Write-Output 'PASS Traefik ingress routes for API, web, admin, and Flutter assets.'

    $allowed = Invoke-Kind OPTIONS "$api/auth/login" 204 @{
        Origin = $mobile; 'Access-Control-Request-Method' = 'POST'; 'Access-Control-Request-Headers' = 'content-type'
    }
    Assert-Check (($allowed.Headers.GetValues('Access-Control-Allow-Origin') -join '') -eq $mobile) 'The expected Flutter origin was rejected by CORS.'
    $denied = Invoke-Kind OPTIONS "$api/auth/login" @(204, 404) @{
        Origin = 'https://unrelated.example.invalid'; 'Access-Control-Request-Method' = 'POST'
    }
    Assert-Check (-not $denied.Headers.Contains('Access-Control-Allow-Origin')) 'An unrelated CORS origin was accepted.'
    Write-Output 'PASS exact-origin CORS allow and unrelated-origin denial.'

    $staff = Login "$web/api/auth/login" $web 'staff@example.invalid' 'demo_staff' 'org'
    $staffCookie = @($staff.Headers.GetValues('Set-Cookie') | Where-Object { $_ -match '^hd_access_token=[^;]+;.*' })
    Assert-Check ($staffCookie.Count -eq 1 -and $staffCookie[0] -match 'httponly' -and $staffCookie[0] -match 'secure') 'Web sign-in did not return its Secure, HttpOnly session cookie.'
    $null = Invoke-Kind GET "$web/api/auth/me" 200 @{ Cookie = $staffCookie[0].Split(';')[0] }

    $adminLogin = Login "$web/api/proxy/auth/login" $admin 'admin@example.invalid' 'demo_admin' '' 'admin.localhost'
    $adminBody = Read-Json $adminLogin
    $adminCookie = @($adminLogin.Headers.GetValues('Set-Cookie') | Where-Object { $_ -match '^hd_admin_mfa=[^;]+;.*' })
    Assert-Check ($adminBody.mfaRequired -and -not $adminBody.mfaToken -and $adminCookie.Count -eq 1 -and
        $adminCookie[0] -match 'httponly' -and $adminCookie[0] -match 'secure') 'Admin login did not enforce the MFA challenge with a secure cookie.'
    Write-Output 'PASS synthetic staff authentication and admin MFA challenge.'

    $patient = Read-Json (Login "$api/auth/login" $mobile 'patient.one@example.invalid' 'demo_patient' 'mobile' 'localhost')
    $second = Read-Json (Login "$api/auth/login" $mobile 'patient.two@example.invalid' 'demo_patient_two' 'mobile' 'localhost')
    Assert-Check ($patient.accessToken -and $second.accessToken) 'Synthetic patient authentication did not issue sessions.'
    $own = @{ Authorization = "Bearer $($patient.accessToken)" }
    $other = @{ Authorization = "Bearer $($second.accessToken)" }
    $null = Invoke-Kind GET "$api/phr/me" 401
    $null = Invoke-Kind GET "$api/phr/me" 200 $own
    $null = Invoke-Kind GET "$api/phr/me/timeline" 200 $own

    $png = [Convert]::FromBase64String('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAwMCAO+a3ioAAAAASUVORK5CYII=')
    $form = New-Object System.Net.Http.MultipartFormDataContent
    $attachment = [System.Net.Http.ByteArrayContent]::new($png)
    $attachment.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::new('image/png')
    $form.Add($attachment, 'file', 'synthetic.png')
    $form.Add([System.Net.Http.StringContent]::new('other'), 'docType')
    $upload = Read-Json (Invoke-Kind POST "$api/phr/documents" 201 $own $form)
    $documentId = $upload.data.id
    Assert-Check ($documentId -match '^[0-9a-f-]{36}$') 'Synthetic document upload returned an invalid identifier.'
    $received = (Invoke-Kind GET "$api/phr/documents/$documentId/download" 200 $own).Content.ReadAsByteArrayAsync().GetAwaiter().GetResult()
    Assert-Check ([Convert]::ToBase64String($received) -eq [Convert]::ToBase64String($png)) 'The private MinIO download did not match the uploaded bytes.'
    $null = Invoke-Kind GET "$api/phr/documents/$documentId/download" @(403, 404) $other
    Write-Output 'PASS patient authentication, guarded PHR/timeline, private MinIO upload/download and cross-patient denial.'
    Write-Output "PASS synthetic document id $documentId retained in the isolated Kubernetes database and bucket."
} finally {
    $client.Dispose()
}
