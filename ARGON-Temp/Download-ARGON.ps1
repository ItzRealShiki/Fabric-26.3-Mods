$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$repo = 'ItzRealShiki/Fabric-26.3-Mods'
$api = "https://api.github.com/repos/$repo/releases?per_page=30"
$headers = @{
    Accept = 'application/vnd.github+json'
    'User-Agent' = 'ARGON-Installer'
}

Write-Host ''
Write-Host '  ARGON Browser - Installer' -ForegroundColor Magenta
Write-Host '  Suche den neuesten erfolgreichen Windows-Build ...' -ForegroundColor Cyan

try {
    $releases = Invoke-RestMethod -Uri $api -Headers $headers
} catch {
    throw "GitHub-Releases konnten nicht gelesen werden: $($_.Exception.Message)"
}

$release = $releases |
    Where-Object { $_.tag_name -like 'argon-temp-build-*' -and -not $_.draft } |
    Sort-Object { [datetime]$_.published_at } -Descending |
    Select-Object -First 1

if (-not $release) {
    throw 'Es gibt noch keinen erfolgreichen ARGON-Windows-Build. Sobald GitHub Actions den ersten Build veroeffentlicht hat, funktioniert dieser Installationsbefehl.'
}

# gh release create keeps the input file's basename; earlier builds used the versioned filename.
$installerAsset = $release.assets |
    Where-Object { $_.name -match '^ARGON-Setup(?:-[0-9][0-9.]*)?\.exe
$checksumAsset = $release.assets | Where-Object { $_.name -eq 'ARGON-Setup.exe.sha256' } | Select-Object -First 1

if (-not $installerAsset -or -not $checksumAsset) {
    throw "Der Release $($release.tag_name) enthaelt nicht den Installer und die SHA-256-Pruefsumme."
}

$tempDir = Join-Path $env:TEMP ('ARGON-Install-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $tempDir | Out-Null
$installerPath = Join-Path $tempDir 'ARGON-Setup.exe'
$checksumPath = Join-Path $tempDir 'ARGON-Setup.exe.sha256'

try {
    Write-Host "Lade ARGON $($release.tag_name) herunter ..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $installerAsset.browser_download_url -OutFile $installerPath -Headers $headers
    Invoke-WebRequest -Uri $checksumAsset.browser_download_url -OutFile $checksumPath -Headers $headers

    $expectedLine = (Get-Content -Raw $checksumPath).Trim()
    if ($expectedLine -notmatch '^([0-9a-fA-F]{64})\s+ARGON-Setup\.exe$') {
        throw 'Die SHA-256-Pruefsummendatei hat ein ungueltiges Format.'
    }
    $expectedHash = $Matches[1].ToLowerInvariant()
    $actualHash = (Get-FileHash -Path $installerPath -Algorithm SHA256).Hash.ToLowerInvariant()

    if ($actualHash -ne $expectedHash) {
        throw 'Sicherheitspruefung fehlgeschlagen: Die Installer-Pruefsumme stimmt nicht ueberein. Die Datei wird nicht gestartet.'
    }

    $size = (Get-Item $installerPath).Length
    if ($size -lt 1MB) {
        throw 'Der Installer ist unerwartet klein. Die Datei wird nicht gestartet.'
    }

    Write-Host 'Pruefsumme erfolgreich verifiziert.' -ForegroundColor Green
    Write-Host 'Installiere ARGON fuer dein Windows-Benutzerkonto ...' -ForegroundColor Cyan

    $process = Start-Process -FilePath $installerPath -ArgumentList @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-') -Wait -PassThru
    if ($process.ExitCode -ne 0) {
        throw "Der ARGON-Installer wurde mit Exit-Code $($process.ExitCode) beendet."
    }

    Write-Host ''
    Write-Host 'ARGON wurde erfolgreich installiert.' -ForegroundColor Green
    Write-Host 'Du findest ARGON im Startmenue und gegebenenfalls auf dem Desktop.'
} finally {
    Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}
 } |
    Sort-Object { if ($_.name -eq 'ARGON-Setup.exe') { 0 } else { 1 } } |
    Select-Object -First 1
$checksumAsset = $release.assets | Where-Object { $_.name -eq 'ARGON-Setup.exe.sha256' } | Select-Object -First 1

if (-not $installerAsset -or -not $checksumAsset) {
    throw "Der Release $($release.tag_name) enthaelt nicht den Installer und die SHA-256-Pruefsumme."
}

$tempDir = Join-Path $env:TEMP ('ARGON-Install-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $tempDir | Out-Null
$installerPath = Join-Path $tempDir 'ARGON-Setup.exe'
$checksumPath = Join-Path $tempDir 'ARGON-Setup.exe.sha256'

try {
    Write-Host "Lade ARGON $($release.tag_name) herunter ..." -ForegroundColor Cyan
    Invoke-WebRequest -Uri $installerAsset.browser_download_url -OutFile $installerPath -Headers $headers
    Invoke-WebRequest -Uri $checksumAsset.browser_download_url -OutFile $checksumPath -Headers $headers

    $expectedLine = (Get-Content -Raw $checksumPath).Trim()
    if ($expectedLine -notmatch '^([0-9a-fA-F]{64})\s+ARGON-Setup\.exe$') {
        throw 'Die SHA-256-Pruefsummendatei hat ein ungueltiges Format.'
    }
    $expectedHash = $Matches[1].ToLowerInvariant()
    $actualHash = (Get-FileHash -Path $installerPath -Algorithm SHA256).Hash.ToLowerInvariant()

    if ($actualHash -ne $expectedHash) {
        throw 'Sicherheitspruefung fehlgeschlagen: Die Installer-Pruefsumme stimmt nicht ueberein. Die Datei wird nicht gestartet.'
    }

    $size = (Get-Item $installerPath).Length
    if ($size -lt 1MB) {
        throw 'Der Installer ist unerwartet klein. Die Datei wird nicht gestartet.'
    }

    Write-Host 'Pruefsumme erfolgreich verifiziert.' -ForegroundColor Green
    Write-Host 'Installiere ARGON fuer dein Windows-Benutzerkonto ...' -ForegroundColor Cyan

    $process = Start-Process -FilePath $installerPath -ArgumentList @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-') -Wait -PassThru
    if ($process.ExitCode -ne 0) {
        throw "Der ARGON-Installer wurde mit Exit-Code $($process.ExitCode) beendet."
    }

    Write-Host ''
    Write-Host 'ARGON wurde erfolgreich installiert.' -ForegroundColor Green
    Write-Host 'Du findest ARGON im Startmenue und gegebenenfalls auf dem Desktop.'
} finally {
    Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}
