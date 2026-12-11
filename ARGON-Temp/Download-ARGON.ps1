$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$repo = 'ItzRealShiki/Fabric-26.3-Mods'
$api = "https://api.github.com/repos/$repo/releases?per_page=50"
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

# Build 10 used a versioned asset filename. Newer builds use ARGON-Setup.exe.
$release = $null
$installerAsset = $null
$checksumAsset = $null

$eligibleReleases = $releases |
    Where-Object { $_.tag_name -like 'argon-temp-build-*' -and -not $_.draft } |
    Sort-Object { [datetime]$_.published_at } -Descending

foreach ($candidate in $eligibleReleases) {
    $candidateInstaller = $candidate.assets |
        Where-Object { $_.name -eq 'ARGON-Setup.exe' } |
        Select-Object -First 1

    if (-not $candidateInstaller) {
        $candidateInstaller = $candidate.assets |
            Where-Object { $_.name -match '^ARGON-Setup-[0-9][0-9.]*\.exe$' } |
            Select-Object -First 1
    }

    $candidateChecksum = $candidate.assets |
        Where-Object { $_.name -eq 'ARGON-Setup.exe.sha256' } |
        Select-Object -First 1

    if ($candidateInstaller -and $candidateChecksum) {
        $release = $candidate
        $installerAsset = $candidateInstaller
        $checksumAsset = $candidateChecksum
        break
    }
}

if (-not $release) {
    throw 'Kein ARGON-Release mit Installer und SHA-256-Pruefsumme gefunden. Bitte den letzten Windows-Build auf GitHub pruefen.'
}

$tempDir = Join-Path $env:TEMP ('ARGON-Install-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $tempDir | Out-Null
$installerPath = Join-Path $tempDir 'ARGON-Setup.exe'
$checksumPath = Join-Path $tempDir 'ARGON-Setup.exe.sha256'

try {
    Write-Host "Release: $($release.tag_name)" -ForegroundColor Cyan
    Write-Host "Installer-Datei: $($installerAsset.name)" -ForegroundColor DarkGray
    Write-Host 'Lade ARGON herunter ...' -ForegroundColor Cyan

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

    $file = Get-Item $installerPath
    if ($file.Length -lt 1MB) {
        throw 'Der Installer ist unerwartet klein. Die Datei wird nicht gestartet.'
    }

    Write-Host ('Download und SHA-256-Pruefung erfolgreich ({0:N1} MiB).' -f ($file.Length / 1MB)) -ForegroundColor Green
    Write-Host 'Installiere ARGON fuer dein Windows-Benutzerkonto ...' -ForegroundColor Cyan

    $process = Start-Process -FilePath $installerPath -ArgumentList @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-') -Wait -PassThru
    if ($process.ExitCode -ne 0) {
        throw "Der ARGON-Installer wurde mit Exit-Code $($process.ExitCode) beendet."
    }

    Write-Host ''
    Write-Host 'ARGON wurde erfolgreich installiert.' -ForegroundColor Green
    Write-Host 'Du findest ARGON im Startmenue.'
} finally {
    Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}
