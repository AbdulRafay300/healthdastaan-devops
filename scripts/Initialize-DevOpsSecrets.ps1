# Run with Windows PowerShell 5.1. Values are never written to the console.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$secretDir = Join-Path $root '.env.secrets'
if (-not (Test-Path -LiteralPath $secretDir -PathType Container)) {
    $sid = [Security.Principal.WindowsIdentity]::GetCurrent().User
    $acl = New-Object System.Security.AccessControl.DirectorySecurity
    $acl.SetAccessRuleProtection($true, $false)
    $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
        $sid, 'FullControl', 'ContainerInherit,ObjectInherit', 'None', 'Allow')
    $acl.AddAccessRule($rule)
    [IO.Directory]::CreateDirectory($secretDir, $acl) | Out-Null
}

$requests = [ordered]@{
    pg_owner = ''; pg_migrate = ''; pg_app = ''
    jwt_access = ''; jwt_refresh = ''; cnic_hmac = ''; cnic_key = ''
    minio_root_user = 'hd-root-'; minio_root_password = ''
    s3_user = 'hd-app-'; s3_password = ''; payment_webhook = ''
    demo_admin = 'Aa1!'; demo_patient = 'Aa1!'; demo_patient_two = 'Aa1!'; demo_staff = 'Aa1!'
}

$rng = [Security.Cryptography.RandomNumberGenerator]::Create()
try {
    foreach ($name in $requests.Keys) {
        $path = Join-Path $secretDir $name
        if (Test-Path -LiteralPath $path -PathType Leaf) { continue }
        $length = if ($name -in @('minio_root_user', 's3_user', 'demo_admin', 'demo_patient', 'demo_patient_two', 'demo_staff')) { 12 } else { 32 }
        $bytes = New-Object byte[] $length
        $rng.GetBytes($bytes)
        $value = $requests[$name] + [BitConverter]::ToString($bytes).Replace('-', '').ToLowerInvariant()
        $stream = [IO.File]::Open($path, [IO.FileMode]::CreateNew, [IO.FileAccess]::Write)
        try {
            $data = [Text.Encoding]::ASCII.GetBytes($value)
            $stream.Write($data, 0, $data.Length)
        } finally {
            $stream.Dispose()
        }
    }
} finally {
    $rng.Dispose()
}
Write-Output 'Local DevOps secret files are ready.'
