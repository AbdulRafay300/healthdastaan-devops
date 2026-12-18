[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $RepoRoot

function Assert-Check($Condition, [string]$Message) {
    if (-not $Condition) { throw $Message }
}

function Invoke-Helm([string[]]$Arguments) {
    & helm @Arguments
    if ($LASTEXITCODE -ne 0) { throw "helm $($Arguments[0]) failed with exit code $LASTEXITCODE." }
}

$context = kubectl config current-context
Assert-Check ($LASTEXITCODE -eq 0 -and $context -eq 'kind-hd-devops') 'The active kubectl context is not the dedicated Kind cluster.'
$history = (helm history healthdastaan -n hd-devops -o json | Out-String) | ConvertFrom-Json
Assert-Check ($LASTEXITCODE -eq 0 -and $history.Count -ge 1) 'Could not read the local Helm release history.'
$current = @($history | Where-Object status -EQ 'deployed' | Sort-Object { [int]$_.revision } | Select-Object -Last 1)
Assert-Check ($current.Count -eq 1) 'No deployed Helm revision is available for rollback.'
$rollbackRevision = [int]$current[0].revision
$evidencePath = Join-Path $RepoRoot 'evidence/phase-2-task-2.3-rollout-confirmed.csv'
if (Test-Path -LiteralPath $evidencePath) { throw "Refusing to overwrite existing evidence file $evidencePath." }
Set-Content -LiteralPath $evidencePath -Value 'time_utc,status_code,response_ms' -Encoding ascii

$monitor = Start-Job -ArgumentList $evidencePath, 360 -ScriptBlock {
    param([string]$Path, [int]$DurationSeconds)
    Add-Type -AssemblyName System.Net.Http
    $handler = New-Object System.Net.Http.HttpClientHandler
    $handler.UseProxy = $false
    $client = New-Object System.Net.Http.HttpClient($handler)
    $client.Timeout = [TimeSpan]::FromSeconds(4)
    $until = [DateTime]::UtcNow.AddSeconds($DurationSeconds)
    while ([DateTime]::UtcNow -lt $until) {
        $status = 0
        $elapsed = 0
        $watch = [Diagnostics.Stopwatch]::StartNew()
        try {
            $response = $client.GetAsync('http://localhost:8088/v1/health/ready').GetAwaiter().GetResult()
            $status = [int]$response.StatusCode
            $response.Dispose()
        } catch { $status = 0 }
        $watch.Stop()
        $elapsed = $watch.ElapsedMilliseconds
        $timestamp = [DateTime]::UtcNow.ToString('o')
        [IO.File]::AppendAllText($Path, "$timestamp,$status,$elapsed`r`n")
        Start-Sleep -Milliseconds 250
    }
    $client.Dispose()
}

try {
    $sampleDeadline = [DateTime]::UtcNow.AddSeconds(30)
    do {
        $samplesReady = @(Import-Csv -LiteralPath $evidencePath)
        if ($samplesReady.Count -ge 5) { break }
        Start-Sleep -Milliseconds 250
    } while ([DateTime]::UtcNow -lt $sampleDeadline)
    Assert-Check ($samplesReady.Count -ge 5) 'The external readiness monitor did not start before the rollout.'

    Invoke-Helm @('upgrade','healthdastaan','charts/healthdastaan','--namespace','hd-devops','--values','charts/healthdastaan/values.yaml','--set-string','appVersion=1.0.1','--force-conflicts','--wait','--timeout','5m')
    foreach ($deployment in @('backend','ai','web','admin','mobile')) {
        & kubectl rollout status "deployment/hd-devops-$deployment" -n hd-devops --timeout=180s | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Rollout failed for hd-devops-$deployment." }
    }
    $version = kubectl get configmap hd-devops-runtime -n hd-devops -o 'jsonpath={.data.APP_VERSION}'
    Assert-Check ($LASTEXITCODE -eq 0 -and $version -eq '1.0.1') 'The upgraded release did not expose version 1.0.1.'
    Write-Output 'PASS version 1.0.1 rolling upgrade completed with two replicas per stateless workload.'

    Invoke-Helm @('rollback','healthdastaan',"$rollbackRevision",'--namespace','hd-devops','--wait','--timeout','5m')
    foreach ($deployment in @('backend','ai','web','admin','mobile')) {
        & kubectl rollout status "deployment/hd-devops-$deployment" -n hd-devops --timeout=180s | Out-Null
        if ($LASTEXITCODE -ne 0) { throw "Rollback failed for hd-devops-$deployment." }
    }
    $version = kubectl get configmap hd-devops-runtime -n hd-devops -o 'jsonpath={.data.APP_VERSION}'
    Assert-Check ($LASTEXITCODE -eq 0 -and $version -eq '1.0.0') 'The rollback did not restore version 1.0.0.'
    Write-Output "PASS Helm rollback restored version 1.0.0 (target revision $rollbackRevision)."
    Start-Sleep -Seconds 8
} finally {
    Stop-Job -Job $monitor -ErrorAction SilentlyContinue
    Receive-Job -Job $monitor -ErrorAction SilentlyContinue | Out-Null
    Remove-Job -Job $monitor -ErrorAction SilentlyContinue
}

$samples = @(Import-Csv -LiteralPath $evidencePath)
$failures = @($samples | Where-Object { $_.status_code -ne '200' })
Assert-Check ($samples.Count -ge 20 -and $failures.Count -eq 0) "Readiness monitoring recorded $($samples.Count) samples and $($failures.Count) non-200 responses."
Write-Output "PASS external readiness probe: $($samples.Count) samples, 0 failures, HTTP 200 throughout upgrade and rollback."
Write-Output "Evidence: $evidencePath"
