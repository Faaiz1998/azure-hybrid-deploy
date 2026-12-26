param([string]$Password)
$ErrorActionPreference = 'Stop'
Import-Module WebAdministration
$secure = ConvertTo-SecureString $Password -AsPlainText -Force
$cert = Import-PfxCertificate -FilePath "$HOME\site.pfx" -CertStoreLocation Cert:\LocalMachine\My -Password $secure
if (-not (Get-WebBinding -Name 'Default Web Site' -Protocol https)) {
    New-WebBinding -Name 'Default Web Site' -Protocol https -Port 443
}
(Get-WebBinding -Name 'Default Web Site' -Protocol https).AddSslCertificate($cert.Thumbprint, 'My')
Remove-Item "$HOME\site.pfx"
Write-Output 'HTTPS ready'
