param([string]$FilePath = 'artifacts/publish/MinimalFirewall.exe')

$ErrorActionPreference = 'Stop'
$publicPath = Join-Path $PSScriptRoot '../scripts/MinimalFirewall.Integration.cer'
$public = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new((Resolve-Path $publicPath).Path)
$signature = Get-AuthenticodeSignature -LiteralPath $FilePath
if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Thumbprint -ne $public.Thumbprint -or
    !$signature.TimeStamperCertificate) { throw 'Expected a valid, timestamped integration signature.' }

$copy = Join-Path ([IO.Path]::GetTempPath()) ('integration-tamper-' + [Guid]::NewGuid().ToString('N') + '.exe')
try {
    $bytes = [IO.File]::ReadAllBytes((Resolve-Path $FilePath).Path)
    $bytes[1024] = $bytes[1024] -bxor 1
    [IO.File]::WriteAllBytes($copy, $bytes)
    if ((Get-AuthenticodeSignature -LiteralPath $copy).Status -ne 'HashMismatch') {
        throw 'A modified executable must fail signature verification.'
    }
} finally {
    if (Test-Path -LiteralPath $copy) { Remove-Item -LiteralPath $copy -Force }
}
Write-Host 'Integration signature and tamper checks passed.'
