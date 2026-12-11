# ARGON temporary Windows build notes

- Source archive: 13 checked Base64 parts under `source-parts/`; the Windows workflow verifies the archive SHA-256 before extraction.
- Build runner: standard GitHub-hosted `windows-2022` x64 runner.
- Toolchain: Qt 6.8.3 Open Source MSVC 2022 kit with Qt WebEngine, Visual Studio 2022, CMake and Inno Setup.
- The workflow applies the Qt compile fix for the missing `QStatusBar` include to the extracted source before compiling.
- The Inno Setup configuration is normalized to install per-user under `%LOCALAPPDATA%\Programs\ARGON` without requiring administrator privileges.
- After packaging, the workflow calculates SHA-256 and publishes it alongside `ARGON-Setup.exe`.
- One rolling prerelease is kept. Older `argon-temp-build-*` releases are deleted only after a newer build and release upload complete successfully.
- The PowerShell and CMD install commands download the newest successful release, verify SHA-256, and run the installer silently. They stop safely if there is no release or checksum validation fails.
- The Actions artifact is retained for one day as a backup.
- No paid GitHub Actions runners, Packages, Codespaces, or external AI APIs are used.

- Packaging fix for the per-user Inno Setup script: ensure a trailing line break after the generated [Setup] section so following sections such as [Languages] remain separate.
