# Temporary build notes

- Source archive: `ARGON-Source.tar.gz.b64` (Base64 representation of the current Qt/C++ project sources).
- Workflow decodes and extracts the source archive on a standard Windows x64 hosted runner.
- Qt 6.8.3 Open Source kit with Qt WebEngine is installed using aqtinstall.
- Inno Setup is installed on the runner to package the installer.
- The build publishes one rolling prerelease asset named `ARGON-Setup.exe` and keeps a one-day Actions artifact as a backup.
- Previous `argon-temp-build-*` releases are deleted after the next build is successfully published.
- If compilation fails, inspect the logs for `ARGON Windows temporary build` in the repository Actions tab.
