[CmdletBinding()]
param(
    [string]$WorkRoot = (Join-Path $env:USERPROFILE 'ARGON-Zen'),
    [switch]$Build
)

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

$UpstreamUrl = 'https://github.com/zen-browser/desktop.git'
$UpstreamCommit = '137e73850fc14c6e559bf0a9cfa29a1fd3c6a763'
$RepoDirectory = Join-Path $WorkRoot 'desktop'
$SurferConfig = Join-Path $RepoDirectory 'surfer.json'
$GeneratedHashFile = Join-Path $WorkRoot '.argon-surfer-generated.sha256'

function Require-Command {
    param([Parameter(Mandatory = $true)][string]$Name)
    if (-not (Get-Command $Name -ErrorAction SilentlyContinue)) {
        throw "Required command not found: $Name"
    }
}

function Invoke-Git {
    param([Parameter(Mandatory = $true)][string[]]$Arguments)
    & git -C $RepoDirectory @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "git $($Arguments -join ' ') failed with exit code $LASTEXITCODE"
    }
}

function Invoke-Npm {
    param([Parameter(Mandatory = $true)][string[]]$Arguments)
    & npm.cmd @Arguments
    if ($LASTEXITCODE -ne 0) {
        throw "npm $($Arguments -join ' ') failed with exit code $LASTEXITCODE"
    }
}

Require-Command -Name 'git'
Require-Command -Name 'node'
Require-Command -Name 'npm'

New-Item -ItemType Directory -Force -Path $WorkRoot | Out-Null

if (-not (Test-Path -LiteralPath (Join-Path $RepoDirectory '.git'))) {
    if (Test-Path -LiteralPath $RepoDirectory) {
        throw "The folder exists but is not a Git checkout: $RepoDirectory"
    }

    Write-Host 'Cloning the pinned Zen Browser source...' -ForegroundColor Cyan
    & git clone --depth 1 --branch dev --single-branch $UpstreamUrl $RepoDirectory
    if ($LASTEXITCODE -ne 0) {
        throw "Could not clone Zen Browser (exit code $LASTEXITCODE)."
    }
}

# The branding patch changes only surfer.json. Restore it on a later run only
# when its hash still matches the file this script generated.
$status = @(& git -C $RepoDirectory status --porcelain)
if ($LASTEXITCODE -ne 0) {
    throw 'Could not inspect the source checkout status.'
}

if ($status.Count -gt 0) {
    $onlySurferConfig = ($status.Count -eq 1 -and $status[0].TrimEnd() -eq 'M surfer.json')
    if (-not $onlySurferConfig -or -not (Test-Path -LiteralPath $GeneratedHashFile)) {
        throw "The Zen checkout has local edits. No files were overwritten. Review: $RepoDirectory"
    }

    $expectedHash = (Get-Content -Raw -LiteralPath $GeneratedHashFile).Trim().ToLowerInvariant()
    $actualHash = (Get-FileHash -LiteralPath $SurferConfig -Algorithm SHA256).Hash.ToLowerInvariant()
    if ($actualHash -ne $expectedHash) {
        throw 'surfer.json was edited after ARGON branding was applied. Back it up or review it manually; no changes were made.'
    }

    Invoke-Git -Arguments @('checkout', '--', 'surfer.json')
    Remove-Item -LiteralPath $GeneratedHashFile -Force
}

$currentCommit = (& git -C $RepoDirectory rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0) {
    throw 'Could not read the current source commit.'
}
if ($currentCommit -ne $UpstreamCommit) {
    Write-Host 'Fetching the pinned upstream snapshot...' -ForegroundColor Cyan
    Invoke-Git -Arguments @('fetch', '--depth', '1', 'origin', $UpstreamCommit)
    Invoke-Git -Arguments @('checkout', '--detach', $UpstreamCommit)
}

if (-not (Test-Path -LiteralPath $SurferConfig)) {
    throw "Zen build configuration is missing: $SurferConfig"
}

$config = Get-Content -Raw -LiteralPath $SurferConfig | ConvertFrom-Json
$config.name = 'ARGON Browser'
$config.vendor = 'ARGON Project'
$config.appId = 'argon'
$config.binaryName = 'argon'

$config.brands.release.brandShorterName = 'ARGON'
$config.brands.release.brandShortName = 'ARGON'
$config.brands.release.brandFullName = 'ARGON Browser'
$config.brands.release.release.displayVersion = '0.1.0'
$config.brands.release.release.github.repo = 'ItzRealShiki/Fabric-26.3-Mods'

$config.brands.twilight.brandShorterName = 'ARGON'
$config.brands.twilight.brandShortName = 'ARGON Preview'
$config.brands.twilight.brandFullName = 'ARGON Preview'
$config.brands.twilight.release.displayVersion = '0.1.0-preview'

# Never let a custom ARGON build consume Zen's production update channel.
# This reserved domain intentionally has no update service configured.
$config.updateHostname = 'updates.argon-browser.invalid'

$json = $config | ConvertTo-Json -Depth 100
[System.IO.File]::WriteAllText($SurferConfig, ($json + [Environment]::NewLine), [System.Text.UTF8Encoding]::new($false))

$newHash = (Get-FileHash -LiteralPath $SurferConfig -Algorithm SHA256).Hash.ToLowerInvariant()
[System.IO.File]::WriteAllText($GeneratedHashFile, $newHash + [Environment]::NewLine, [System.Text.UTF8Encoding]::new($false))

Write-Host ''
Write-Host 'ARGON source prepared from the real Zen Browser code.' -ForegroundColor Green
Write-Host "Source: $RepoDirectory"
Write-Host "Upstream commit: $UpstreamCommit"
Write-Host 'Zen UI and its original first-run welcome/ad-blocker flow have not been modified.'
Write-Host 'ARGON branding metadata has been applied. Upstream MPL notices are preserved.'

if ($Build) {
    Write-Host ''
    Write-Host 'Starting the full local browser build. This requires the Mozilla/Zen toolchain.' -ForegroundColor Yellow
    Push-Location $RepoDirectory
    try {
        Invoke-Npm -Arguments @('ci')
        Invoke-Npm -Arguments @('run', 'init')
        Invoke-Npm -Arguments @('run', 'build')
        Invoke-Npm -Arguments @('run', 'package')
    }
    finally {
        Pop-Location
    }

    Write-Host ''
    Write-Host "Build commands completed. Inspect output under: $(Join-Path $RepoDirectory 'dist')" -ForegroundColor Green
}
else {
    Write-Host ''
    Write-Host 'Source preparation only. Add -Build to attempt the local compile/package steps.'
}
