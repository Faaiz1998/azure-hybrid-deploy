param([string]$Vault)
$ErrorActionPreference = 'Stop'
Import-Module WebAdministration
$token = (Invoke-RestMethod -Headers @{Metadata='true'} -Uri 'http://169.254.169.254/metadata/identity/oauth2/token?api-version=2018-02-01&resource=https%3A%2F%2Fvault.azure.net').access_token
$b64 = (Invoke-RestMethod -Headers @{Authorization="Bearer $token"} -Uri "https://$Vault.vault.azure.net/secrets/site-pfx?api-version=7.4").value
$file = "$env:TEMP\site.pfx"
[IO.File]::WriteAllBytes($file, [Convert]::FromBase64String($b64))
try { $cert = Import-PfxCertificate -FilePath $file -CertStoreLocation Cert:\LocalMachine\My }
finally { Remove-Item $file }
$binding = Get-WebBinding -Name 'Default Web Site' -Protocol https
if ($binding.certificateHash -ne $cert.Thumbprint) {
    if ($binding.certificateHash) { $binding.RemoveSslCertificate() }
    $binding.AddSslCertificate($cert.Thumbprint, 'My')
}
Write-Output 'Windows certificate loaded from Key Vault'
