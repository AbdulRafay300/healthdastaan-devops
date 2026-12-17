[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location -LiteralPath $RepoRoot

function Invoke-Checked([string]$Command, [string[]]$Arguments) {
    & $Command @Arguments
    if ($LASTEXITCODE -ne 0) { throw "$Command failed with exit code $LASTEXITCODE." }
}

function Set-LocalSecret([string]$Name, [string[]]$Files) {
    $SecretYaml = & kubectl create secret generic $Name --namespace hd-devops --dry-run=client --output=yaml @Files
    if ($LASTEXITCODE -ne 0) { throw "Could not prepare Kubernetes Secret $Name." }
    $SecretYaml | & kubectl apply -f - | Out-Null
    if ($LASTEXITCODE -ne 0) { throw "Could not apply Kubernetes Secret $Name." }
}

$ClusterNames = @(kind get clusters)
if ($LASTEXITCODE -ne 0) { throw 'Could not query Kind clusters.' }
if ($ClusterNames -notcontains 'hd-devops') {
    Invoke-Checked 'kind' @('create','cluster','--config','k8s/cluster/kind.yaml','--image','kindest/node:v1.34.11@sha256:44e222ee2132dab25ff87301682f89eb82c7880ea3a1bf543bfe9708fd08d67d','--wait','5m')
}
Invoke-Checked 'kubectl' @('config','use-context','kind-hd-devops')
Invoke-Checked 'kubectl' @('apply','-f','k8s/namespace.yaml')

if (-not (Test-Path -LiteralPath '.env.secrets/pg_owner')) {
    Invoke-Checked 'powershell.exe' @('-NoProfile','-ExecutionPolicy','Bypass','-File','scripts/Initialize-DevOpsSecrets.ps1')
}
$SecretFiles = '.env.secrets'
Set-LocalSecret 'hd-devops-db-bootstrap' @("--from-file=pg_owner=$SecretFiles/pg_owner", "--from-file=pg_app=$SecretFiles/pg_app", "--from-file=pg_migrate=$SecretFiles/pg_migrate")
Set-LocalSecret 'hd-devops-db-migration' @("--from-file=pg_migrate=$SecretFiles/pg_migrate", "--from-file=demo_admin=$SecretFiles/demo_admin", "--from-file=demo_patient=$SecretFiles/demo_patient", "--from-file=demo_patient_two=$SecretFiles/demo_patient_two", "--from-file=demo_staff=$SecretFiles/demo_staff")
Set-LocalSecret 'hd-devops-backend-runtime' @("--from-file=pg_app=$SecretFiles/pg_app", "--from-file=jwt_access=$SecretFiles/jwt_access", "--from-file=jwt_refresh=$SecretFiles/jwt_refresh", "--from-file=cnic_hmac=$SecretFiles/cnic_hmac", "--from-file=cnic_key=$SecretFiles/cnic_key", "--from-file=s3_user=$SecretFiles/s3_user", "--from-file=s3_password=$SecretFiles/s3_password", "--from-file=payment_webhook=$SecretFiles/payment_webhook")
Set-LocalSecret 'hd-devops-minio-root' @("--from-file=minio_root_user=$SecretFiles/minio_root_user", "--from-file=minio_root_password=$SecretFiles/minio_root_password")
Set-LocalSecret 'hd-devops-minio-app' @("--from-file=s3_user=$SecretFiles/s3_user", "--from-file=s3_password=$SecretFiles/s3_password")

$KindImages = @('hd-devops-backend:1.0.0','hd-devops-ai:1.0.0','hd-devops-web:1.0.0','hd-devops-admin:kind-1.0.0','hd-devops-mobile-web:kind-1.0.0','hd-devops-postgres:1.0.0','hd-devops-db-migrate:1.0.0','hd-devops-minio:1.0.0','hd-devops-minio-init:1.0.0','hd-devops-fhir:1.0.0')
$MissingImages = @()
$KindNodes = @(kind get nodes --name hd-devops)
if ($LASTEXITCODE -ne 0) { throw 'Could not query nodes for the dedicated Kind cluster.' }
foreach ($Node in $KindNodes) {
    $ImageJson = docker exec $Node crictl images --output json | Out-String
    if ($LASTEXITCODE -ne 0) { throw "Could not inspect images on Kind node $Node." }
    $NodeImages = (ConvertFrom-Json $ImageJson).images
    foreach ($Image in $KindImages) {
        $ImageName, $ImageTag = $Image.Split(':')
        $RuntimeTag = "docker.io/library/${ImageName}:${ImageTag}"
        if (-not ($NodeImages | Where-Object { $_.repoTags -contains $RuntimeTag })) {
            if ($MissingImages -notcontains $Image) { $MissingImages += $Image }
        }
    }
}
if ($MissingImages.Count -gt 0) {
    $LoadArgs = @('load','docker-image') + $MissingImages + @('--name','hd-devops')
    Invoke-Checked 'kind' $LoadArgs
}
$HelmRepositoriesJson = & helm repo list --output json 2>$null
if ($LASTEXITCODE -ne 0 -or -not $HelmRepositoriesJson) { $HelmRepositoriesJson = '[]' }
$HelmRepositories = @(ConvertFrom-Json $HelmRepositoriesJson)
if (-not ($HelmRepositories | Where-Object { $_.name -eq 'traefik' })) {
    Invoke-Checked 'helm' @('repo','add','traefik','https://traefik.github.io/charts')
}
Invoke-Checked 'helm' @('upgrade','--install','traefik','traefik/traefik','--version','43.3.0','--namespace','traefik','--create-namespace','--values','k8s/cluster/traefik-values.yaml','--wait','--timeout','10m')
Invoke-Checked 'helm' @('upgrade','--install','healthdastaan','charts/healthdastaan','--namespace','hd-devops','--values','charts/healthdastaan/values.yaml','--wait','--wait-for-jobs','--timeout','20m')

Write-Output 'PASS Kind cluster and local HealthDastaan release installed. Secrets were applied without printing their values.'
