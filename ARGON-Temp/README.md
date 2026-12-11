# ARGON temporary build area

This folder temporarily hosts the **ARGON desktop browser** inside the existing `ItzRealShiki/Fabric-26.3-Mods` repository. ARGON is a separate Windows desktop application (C++ / Qt WebEngine); it is **not** a Minecraft/Fabric mod. Existing mod folders are left untouched.

## Download the latest Windows installer

PowerShell (no GitHub CLI needed):

```powershell
irm https://raw.githubusercontent.com/ItzRealShiki/Fabric-26.3-Mods/main/ARGON-Temp/Download-ARGON.ps1 | iex
```

CMD:

```bat
curl.exe -L https://raw.githubusercontent.com/ItzRealShiki/Fabric-26.3-Mods/main/ARGON-Temp/Download-ARGON.cmd -o Download-ARGON.cmd && Download-ARGON.cmd
```

The downloader finds the latest published ARGON build and saves `ARGON-Setup.exe` into `%USERPROFILE%\Downloads\ARGON`. It does not execute the installer automatically. A release must exist first.

## Build

The workflow is `.github/workflows/argon-temp-build-v2.yml` at the repository root. It builds on pushes that change this folder or the workflow and can also be started manually in GitHub Actions. Standard GitHub-hosted Windows runners are used; standard runners on public repositories are free under GitHub's published policy. The workflow publishes a single rolling prerelease and removes older `argon-temp-build-*` releases after a new successful build.

## Scope and privacy

The repository is public. Do not put personal browser data, cookies, passwords, private keys, or other secrets in this folder. “Personal use” describes the intended user, not access control: public source and public release downloads can be viewed/downloaded by others. ARGON source code has its own notice in `LICENSE-ARGON.txt`; third-party components keep their own licenses.
