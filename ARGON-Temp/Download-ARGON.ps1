$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$repo = 'ItzRealShiki/Fabric-26.3-Mods'
$api = "https://api.github.com/repos/$repo/releases?per_page=50"
$headers = @{
    Accept = 'application/vnd.github+json'
    'User-Agent' = 'ARGON-Updater'
}

function Get-LatestArgonRelease {
    Write-Host 'Suche den neuesten erfolgreichen ARGON-Windows-Build ...' -ForegroundColor Cyan
    $releases = Invoke-RestMethod -Uri $api -Headers $headers
    $eligible = $releases | Where-Object { $_.tag_name -like 'argon-temp-build-*' -and -not $_.draft } | Sort-Object { [datetime]$_.published_at } -Descending
    foreach ($candidate in $eligible) {
        $installer = $candidate.assets | Where-Object { $_.name -eq 'ARGON-Setup.exe' } | Select-Object -First 1
        if (-not $installer) {
            $installer = $candidate.assets | Where-Object { $_.name -match '^ARGON-Setup-[0-9][0-9.]*\.exe$' } | Select-Object -First 1
        }
        $checksum = $candidate.assets | Where-Object { $_.name -eq 'ARGON-Setup.exe.sha256' } | Select-Object -First 1
        if ($installer -and $checksum) {
            return [pscustomobject]@{ Release = $candidate; Installer = $installer; Checksum = $checksum }
        }
    }
    throw 'Kein ARGON-Release mit Installer und SHA-256-Pruefsumme gefunden.'
}

function Get-ExistingArgonUninstallers {
    $found = @{}
    $registryPaths = @(
        'HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    foreach ($registryPath in $registryPaths) {
        $entries = Get-ItemProperty -Path $registryPath -ErrorAction SilentlyContinue
        foreach ($entry in $entries) {
            if ($entry.DisplayName -and $entry.DisplayName -match '^ARGON(\s|$)|ARGON Browser') {
                $location = [string]$entry.InstallLocation
                if ($location) {
                    $candidate = Join-Path $location 'unins000.exe'
                    if (Test-Path -LiteralPath $candidate) { $found[$candidate] = $true }
                }
                $uninstallText = [string]$entry.UninstallString
                if ($uninstallText) {
                    $match = [regex]::Match($uninstallText, '^\s*"([^"]+\.exe)"')
                    if (-not $match.Success) {
                        $match = [regex]::Match($uninstallText, '^\s*(.+?\.exe)(?:\s|$)')
                    }
                    if ($match.Success -and (Test-Path -LiteralPath $match.Groups[1].Value)) {
                        $found[$match.Groups[1].Value] = $true
                    }
                }
            }
        }
    }
    $knownFolders = @(
        (Join-Path $env:LOCALAPPDATA 'Programs\ARGON'),
        (Join-Path $env:LOCALAPPDATA 'Programs\ARGON Browser')
    )
    foreach ($folder in $knownFolders) {
        $candidate = Join-Path $folder 'unins000.exe'
        if (Test-Path -LiteralPath $candidate) { $found[$candidate] = $true }
    }
    return @($found.Keys)
}

function Remove-OldArgonVersion {
    Write-Host 'Pruefe auf eine vorhandene ARGON-Installation ...' -ForegroundColor Cyan
    $running = Get-Process -Name 'ARGON' -ErrorAction SilentlyContinue
    if ($running) {
        Write-Host 'Schliesse ARGON fuer das Update ...' -ForegroundColor Yellow
        $running | Stop-Process -Force
        Start-Sleep -Seconds 2
    }
    $uninstallers = @(Get-ExistingArgonUninstallers)
    foreach ($uninstaller in $uninstallers) {
        Write-Host "Entferne alte Programmversion: $uninstaller" -ForegroundColor Yellow
        $process = Start-Process -FilePath $uninstaller -ArgumentList @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART') -Wait -PassThru
        if ($process.ExitCode -ne 0) {
            throw "Die alte ARGON-Version konnte nicht entfernt werden (Exit-Code $($process.ExitCode))."
        }
    }
    if ($uninstallers.Count -eq 0) {
        Write-Host 'Keine vorherige ARGON-Installation gefunden. Fahre mit der Erstinstallation fort.' -ForegroundColor DarkGray
    }
}

$tempDir = Join-Path $env:TEMP ('ARGON-Update-' + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory -Force -Path $tempDir | Out-Null
$installerPath = Join-Path $tempDir 'ARGON-Setup.exe'
$checksumPath = Join-Path $tempDir 'ARGON-Setup.exe.sha256'

try {
    try {
        $latest = Get-LatestArgonRelease
    } catch {
        throw "ARGON-Releases konnten nicht gelesen werden: $($_.Exception.Message)"
    }
    $release = $latest.Release
    Write-Host "Gefundener Release: $($release.tag_name)" -ForegroundColor Cyan
    Write-Host 'Lade Installer und Pruefsumme herunter ...' -ForegroundColor Cyan

    Invoke-WebRequest -Uri $latest.Installer.browser_download_url -OutFile $installerPath -Headers $headers
    Invoke-WebRequest -Uri $latest.Checksum.browser_download_url -OutFile $checksumPath -Headers $headers

    $expectedLine = (Get-Content -Raw $checksumPath).Trim()
    if ($expectedLine -notmatch '^([0-9a-fA-F]{64})\s+ARGON-Setup\.exe$') {
        throw 'Die SHA-256-Pruefsummendatei hat ein ungueltiges Format.'
    }
    $expectedHash = $Matches[1].ToLowerInvariant()
    $actualHash = (Get-FileHash -Path $installerPath -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actualHash -ne $expectedHash) {
        throw 'Sicherheitspruefung fehlgeschlagen: SHA-256 stimmt nicht ueberein. Die Datei wird nicht ausgefuehrt.'
    }
    $file = Get-Item $installerPath
    if ($file.Length -lt 1MB) { throw 'Der Installer ist unerwartet klein. Die Datei wird nicht ausgefuehrt.' }

    Write-Host ('Download und SHA-256-Pruefung erfolgreich ({0:N1} MiB).' -f ($file.Length / 1MB)) -ForegroundColor Green

    # Only after the new installer is verified, remove the old version.
    Remove-OldArgonVersion

    Write-Host 'Installiere die neue ARGON-Version ...' -ForegroundColor Cyan
    $process = Start-Process -FilePath $installerPath -ArgumentList @('/VERYSILENT', '/SUPPRESSMSGBOXES', '/NORESTART', '/SP-') -Wait -PassThru
    if ($process.ExitCode -ne 0) {
        throw "Der neue ARGON-Installer wurde mit Exit-Code $($process.ExitCode) beendet."
    }

    $installedExe = Join-Path $env:LOCALAPPDATA 'Programs\ARGON\ARGON.exe'
    if (-not (Test-Path -LiteralPath $installedExe)) {
        throw "Installation meldete Erfolg, aber ARGON.exe fehlt: $installedExe"
    }

    Write-Host ''
    Write-Host 'ARGON wurde erfolgreich aktualisiert/installiert.' -ForegroundColor Green
    Write-Host 'Deine Browserdaten, Lesezeichen und Einstellungen bleiben erhalten.' -ForegroundColor Green
    Write-Host 'Starte ARGON jetzt ...' -ForegroundColor Cyan
    Start-Process -FilePath $installedExe
    Write-Host $installedExe
} finally {
    Remove-Item -LiteralPath $tempDir -Recurse -Force -ErrorAction SilentlyContinue
}
