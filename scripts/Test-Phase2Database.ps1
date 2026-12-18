# Windows PowerShell 5.1. Run from the dedicated DevOps checkout.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
Push-Location -LiteralPath $repo
try {
    $remote = git remote get-url origin
    if ($LASTEXITCODE -ne 0 -or $remote -ne 'https://github.com/AbdulRafay300/healthdastaan-devops.git') {
        throw 'Unexpected origin. Run only in the separate HealthDastaan DevOps checkout.'
    }
    if ($env:DOCKER_HOST -or $env:DOCKER_CONTEXT) {
        throw 'Docker host or context override detected. Use a local Docker Desktop shell.'
    }
    $context = docker context show
    if ($LASTEXITCODE -ne 0) { throw 'Docker context unavailable.' }
    $endpoint = docker context inspect $context --format '{{.Endpoints.docker.Host}}'
    if ($LASTEXITCODE -ne 0 -or $endpoint -notmatch '^npipe://') {
        throw 'This check requires a local Windows Docker named pipe.'
    }
    $osType = docker info --format '{{.OSType}}'
    if ($LASTEXITCODE -ne 0 -or $osType -ne 'linux') { throw 'Start Docker Desktop with Linux containers.' }

    $file = 'docker/.env.pg-owner'
    git check-ignore -q -- $file
    if ($LASTEXITCODE -ne 0) { throw 'Password file must be untracked and ignored by Git.' }
    $volume = 'hd-phase2_phase2_pgdata'
    $volumes = docker volume ls --format '{{.Name}}'
    if ($LASTEXITCODE -ne 0) { throw 'Cannot inspect Docker volumes.' }
    if ($volumes -contains $volume) {
        $owner = docker volume inspect $volume --format '{{json .Labels}}'
        if ($LASTEXITCODE -ne 0) { throw 'Cannot read the volume labels.' }
        $labels = $owner | ConvertFrom-Json
        if ($labels.'com.docker.compose.project' -ne 'hd-phase2' -or $labels.'com.docker.compose.volume' -ne 'phase2_pgdata') {
            throw 'An unrelated volume uses the expected name. No database started.'
        }
        if (-not (Test-Path -LiteralPath $file)) { throw 'Existing volume has no matching password file. Restore the local file first.' }
    }
    if (-not (Test-Path -LiteralPath $file)) {
        $bytes = New-Object byte[] 32
        $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
        try { $rng.GetBytes($bytes) } finally { $rng.Dispose() }
        $value = [BitConverter]::ToString($bytes).Replace('-', '').ToLowerInvariant()
        $stream = [IO.File]::Open((Join-Path $repo $file), 'CreateNew', 'Write', 'None')
        try { $stream.Write([Text.Encoding]::ASCII.GetBytes($value), 0, 64) } finally { $stream.Dispose() }
    }
    if ((Get-Content -LiteralPath $file -Raw) -cnotmatch '^[0-9a-f]{64}$') {
        throw 'Unexpected password file format. No database started.'
    }

    $composeArgs = @('compose', '-p', 'hd-phase2', '-f', 'docker/compose.db.yaml')
    docker @composeArgs config --quiet
    if ($LASTEXITCODE -ne 0) { throw 'Compose validation failed.' }
    docker @composeArgs up -d --wait --wait-timeout 150 postgres
    if ($LASTEXITCODE -ne 0) { throw 'Local PostgreSQL did not become ready.' }
    $sql = "SELECT current_database(), current_user, current_setting('server_version_num')::int / 10000, EXISTS(SELECT 1 FROM pg_available_extensions WHERE name='vector')"
    $row = docker @composeArgs exec -T postgres psql -X -A -t -v ON_ERROR_STOP=1 -U hd_bootstrap -d hd_phase2 -c $sql
    if ($LASTEXITCODE -ne 0 -or $row -ne 'hd_phase2|hd_bootstrap|16|t') { throw 'Unexpected database, user, version or pgvector availability.' }
    $id = docker @composeArgs ps -q postgres
    if ($LASTEXITCODE -ne 0 -or -not $id) { throw 'Cannot locate the database container.' }
    $published = docker port $id
    if ($LASTEXITCODE -ne 0 -or $published) { throw 'Check database port exposure.' }
    $internal = docker network inspect hd-phase2_data --format '{{.Internal}}'
    if ($LASTEXITCODE -ne 0 -or $internal -ne 'true') { throw 'Expected an internal data network.' }
    Write-Output 'PASS: hd_phase2 | PostgreSQL 16 | pgvector available | internal network | no published database ports'
    Write-Output 'Only the database was started. No application migrations, seeds or RLS tests ran.'
} finally {
    Pop-Location
}
