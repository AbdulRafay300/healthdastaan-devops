[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')]
    [string]$Domain,

    [Parameter(Mandatory = $true)]
    [ValidatePattern('^[A-Za-z0-9-]+$')]
    [string]$GitHubUser
)

$ErrorActionPreference = 'Stop'
$RepoRoot = (Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
Set-Location -LiteralPath $RepoRoot

if (git status --porcelain) { throw 'Publish preparation requires a clean committed checkout.' }
$CommitSha = (git rev-parse HEAD).Trim().ToLowerInvariant()
if ($CommitSha -notmatch '^[0-9a-f]{40}$') { throw 'Could not resolve a full source commit SHA.' }
$Tag = "sha-$CommitSha"
$RegistryPrefix = 'ghcr.io/abdulrafay300/healthdastaan-devops'

$DockerConfigPath = if ($env:DOCKER_CONFIG) {
    Join-Path $env:DOCKER_CONFIG 'config.json'
} else {
    Join-Path $env:USERPROFILE '.docker/config.json'
}
if (-not (Test-Path -LiteralPath $DockerConfigPath)) { throw 'Configure Docker Desktop with a credential helper before GHCR login.' }
$DockerConfig = Get-Content -LiteralPath $DockerConfigPath -Raw | ConvertFrom-Json
$HasGhcrHelper = $DockerConfig.credHelpers -and $DockerConfig.credHelpers.'ghcr.io'
if (-not $DockerConfig.credsStore -and -not $HasGhcrHelper) {
    throw 'Refusing GHCR login because Docker has no credential helper; configure an OS-backed credential store first.'
}

$Reuse = @(
    @{ Source = 'hd-devops-backend:1.0.0'; Name = 'backend' },
    @{ Source = 'hd-devops-ai:1.0.0'; Name = 'ai' },
    @{ Source = 'hd-devops-web:1.0.0'; Name = 'web' },
    @{ Source = 'hd-devops-postgres:1.0.0'; Name = 'postgres' },
    @{ Source = 'hd-devops-db-migrate:1.0.0'; Name = 'db-migrate' },
    @{ Source = 'hd-devops-minio:1.0.0'; Name = 'minio' },
    @{ Source = 'hd-devops-minio-init:1.0.0'; Name = 'minio-init' },
    @{ Source = 'hd-devops-fhir:1.0.0'; Name = 'fhir' }
)
foreach ($Image in $Reuse) {
    docker image inspect $Image.Source *> $null
    if ($LASTEXITCODE -ne 0) { throw "Required verified local image is missing: $($Image.Source)." }
}

Write-Output "This publishes eight existing verified images and rebuilds Admin/Flutter only for the required HTTPS API origin https://$Domain/v1."
Write-Output "Registry tag: $Tag. Ensure the resulting GHCR packages remain private."
$Confirmation = Read-Host "Type PUBLISH $CommitSha to continue"
if ($Confirmation -cne "PUBLISH $CommitSha") { Write-Output 'Cancelled; no image was built or pushed.'; exit 0 }

docker login ghcr.io --username $GitHubUser
if ($LASTEXITCODE -ne 0) { throw 'GHCR login failed; no image pushes were attempted.' }

docker build --file src/admin/Dockerfile --tag "hd-devops-admin:$Tag" `
    --build-arg "NEXT_PUBLIC_API_BASE_URL=https://$Domain/v1" `
    --build-arg "NEXT_PUBLIC_API_URL=https://$Domain/v1" src/admin
if ($LASTEXITCODE -ne 0) { throw 'Admin endpoint-specific image build failed.' }
docker build --file src/mobile/Dockerfile --tag "hd-devops-mobile-web:$Tag" `
    --build-arg 'ENV_NAME=staging' --build-arg "API_BASE_URL=https://$Domain/v1" src/mobile
if ($LASTEXITCODE -ne 0) { throw 'Flutter HTTPS endpoint-specific image build failed.' }

$Images = @($Reuse) + @(
    @{ Source = "hd-devops-admin:$Tag"; Name = 'admin' },
    @{ Source = "hd-devops-mobile-web:$Tag"; Name = 'mobile-web' }
)
foreach ($Image in $Images) {
    $Remote = "$RegistryPrefix-$($Image.Name):$Tag"
    docker tag $Image.Source $Remote
    if ($LASTEXITCODE -ne 0) { throw "Could not tag $($Image.Name)." }
    $PushSucceeded = $false
    for ($Attempt = 1; $Attempt -le 3; $Attempt++) {
        docker push $Remote
        if ($LASTEXITCODE -eq 0) {
            $PushSucceeded = $true
            break
        }
        if ($Attempt -lt 3) {
            $DelaySeconds = [int][Math]::Pow(2, $Attempt)
            Write-Output "GHCR push attempt $Attempt of 3 failed for $($Image.Name); retrying in $DelaySeconds seconds."
            Start-Sleep -Seconds $DelaySeconds
        }
    }
    if (-not $PushSucceeded) { throw "GHCR push failed after 3 attempts for $($Image.Name)." }
}
Write-Output "PASS image push completed for tag $Tag. Confirm all ten GHCR packages are private in GitHub before deployment."
