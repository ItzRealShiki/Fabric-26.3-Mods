# ARGON Browser

ARGON is a personal Windows desktop browser project. It is hosted temporarily in this repository under `ARGON-Temp/`; it is not a Minecraft/Fabric mod.

## One-command installation (Windows)

Run this in **PowerShell**:

```powershell
irm https://raw.githubusercontent.com/ItzRealShiki/Fabric-26.3-Mods/main/ARGON-Temp/Download-ARGON.ps1 | iex
```

Run this in **CMD**:

```cmd
powershell.exe -NoProfile -ExecutionPolicy Bypass -Command "Invoke-Expression (Invoke-RestMethod -Uri 'https://raw.githubusercontent.com/ItzRealShiki/Fabric-26.3-Mods/main/ARGON-Temp/Download-ARGON.ps1')"
```

Both commands download the latest successful ARGON Windows installer, verify its SHA-256 checksum, and run a quiet **per-user** installation. No administrator access should be required. The installer is not started unless the checksum matches.

The first successful Windows build must be published before either command can install ARGON. If no release exists yet, the script reports that clearly.

## Build

Workflow: `.github/workflows/argon-temp-build-v2.yml`.

The workflow restores and verifies the archived Qt/C++ sources, builds on a standard Windows x64 hosted runner, packages the desktop app with Inno Setup, and publishes one rolling prerelease. It also uploads a one-day Actions artifact as a backup. Standard GitHub-hosted runners for public repositories are used; there are no paid Actions features, Packages, Codespaces, or external AI APIs in this setup.

The installer is published as `ARGON-Setup.exe` with `ARGON-Setup.exe.sha256`. The downloader also accepts the earlier versioned filename used by build 10. Older `argon-temp-build-*` releases are removed only after the new release was successfully published.

## Personal use and privacy

The repository is public, so anyone can inspect its source and download public releases. Personal use describes the intended user, not access control. Do not store browser profiles, cookies, passwords, private keys, or other personal data in this repository.

ARGON-specific source files are covered by `LICENSE-ARGON.txt`. Third-party components retain their own licenses and notices.
