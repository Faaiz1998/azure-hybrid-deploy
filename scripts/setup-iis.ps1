$ErrorActionPreference = 'Stop'
Install-WindowsFeature -Name Web-Server | Out-Null
$keys = 'C:\ProgramData\ssh\administrators_authorized_keys'
Get-Content "$HOME\azure-hybrid.pub" | Set-Content -Encoding ascii $keys
icacls $keys /inheritance:r /grant '*S-1-5-32-544:F' /grant '*S-1-5-18:F' | Out-Null
Write-Output 'IIS and SSH key ready'
