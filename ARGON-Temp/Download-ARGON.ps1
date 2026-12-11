[CmdletBinding()]
param(
    [string]$Destination = (Join-Path $env:USERPROFILE 'Downloads\ARGON')
)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$repo = 'ItzRealShiki/Fabric-26.3-Mods'
$api = "https://api.github.com/repos/$repo/releases?per_page=30"

Write-Host 'ARGON - Suche den neuesten Windows-Build ...' -ForegroundColor Cyan
try {
    $releases = Invoke-RestMethod -Uri $api -Headers @{ 'Accept' = 'application/vnd.github+json'; 'User-Agent' = 'ARGON-Downloader' }
} catch {
    throw "GitHub-Releases konnten nicht gelesen werden: $($_.Exception.Message)"
}

$release = $releases |
    Where-Object { $_.tag_name -like 'argon-temp-build-*' } |
    Sort-Object { [datetime]$_.published_at } -Descending |
    Select-Object -First 1

if (-not $release) {
    throw 'Noch kein erfolgreicher ARGON-Build veröffentlicht. Prüfe den GitHub-Actions-Workflow und starte ihn nach einem erfolgreichen Commit.'
}

$asset = $release.assets | Where-Object { $_.name -eq 'ARGON-Setup.exe' } | Select-Object -First 1
if (-not $asset) {
    throw "Im neuesten Build ($($release.tag_name)) wurde ARGON-Setup.exe nicht gefunden."
}

New-Item -ItemType Directory -Force -Path $Destination | Out-Null
$outFile = Join-Path $Destination 'ARGON-Setup.exe'
Write-Host "Lade $($release.tag_name) herunter ..." -ForegroundColor Cyan
Invoke-WebRequest -Uri $asset.browser_download_url -OutFile $outFile -Headers @{ 'User-Agent' = 'ARGON-Downloader' }

$file = Get-Item $outFile
if ($file.Length -lt 1MB) {
    Remove-Item $outFile -Force -ErrorAction SilentlyContinue
    throw 'Die heruntergeladene Datei ist unerwartet klein. Der Download wurde verworfen.'
}

Write-Host ''
Write-Host 'Download abgeschlossen:' -ForegroundColor Green
Write-Host $file.FullName
Write-Host ('Groesse: {0:N1} MB' -f ($file.Length / 1MB))
Write-Host 'Der Installer wurde nur heruntergeladen und nicht automatisch gestartet.'
