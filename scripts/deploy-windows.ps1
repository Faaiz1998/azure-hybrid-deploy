param([string]$Package, [string]$Version)
$ErrorActionPreference = 'Stop'
$web = 'C:\inetpub\wwwroot'
$backup = Join-Path $env:TEMP "backup-$(Get-Random)"
New-Item -ItemType Directory $backup | Out-Null
Copy-Item "$web\*" $backup -Recurse -Force
try {
    tar -xzf $Package -C $web
    if ($LASTEXITCODE -ne 0) { throw 'Extract failed' }
    $page = (Invoke-WebRequest http://localhost/index.html -UseBasicParsing).Content
    $health = "$((Invoke-WebRequest http://localhost/health.txt -UseBasicParsing).Content)".Trim()
    if (-not $page.Contains("version $Version<") -or $health -ne 'ok') { throw 'Health check failed' }
    Write-Output "Windows healthy on $Version"
} catch {
    Copy-Item "$backup\*" $web -Recurse -Force
    Write-Output "Windows deploy failed, rolled back: $_"
    exit 1
}
