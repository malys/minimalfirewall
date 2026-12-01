param(
    [string]$FilePath = 'artifacts/publish/MinimalFirewall.exe'
)

$ErrorActionPreference = 'Stop'
Import-Module "$PSHOME/Modules/Microsoft.PowerShell.Security"
$publicPath = Join-Path $PSScriptRoot 'MinimalFirewall.Integration.cer'
$public = [System.Security.Cryptography.X509Certificates.X509Certificate2]::new($publicPath)
$certificate = Get-Item "Cert:\CurrentUser\My\$($public.Thumbprint)"
if (!$certificate.HasPrivateKey) { throw 'The integration signing private key is missing.' }
if ($certificate.NotAfter -le (Get-Date)) { throw 'The integration signing certificate has expired.' }

$signature = Set-AuthenticodeSignature -LiteralPath $FilePath -Certificate $certificate `
    -HashAlgorithm SHA256 -TimestampServer 'http://timestamp.digicert.com'
if ($signature.SignerCertificate.Thumbprint -ne $public.Thumbprint -or
    $signature.Status -ne 'Valid' -or
    !$signature.TimeStamperCertificate) {
    throw "Integration signing failed: $($signature.Status) $($signature.StatusMessage)"
}
Copy-Item -LiteralPath $publicPath -Destination (Join-Path (Split-Path $FilePath) 'MinimalFirewall.Integration.cer') -Force
Write-Host "Signed $FilePath with $($public.Thumbprint) (self-signed; trust must be configured separately)."
