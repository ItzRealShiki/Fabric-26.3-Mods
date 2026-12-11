# ARGON temporary Windows build notes

- Source archive: 13 checked Base64 parts under `source-parts/`; the Windows workflow verifies the archive SHA-256 before extraction.
- Build runner: standard GitHub-hosted `windows-2022` x64 runner.
- Toolchain: Qt 6.8.3 Open Source MSVC 2022 kit with Qt WebEngine, Visual Studio 2022, CMake and Inno Setup.
- The workflow applies the Qt compile fix for the missing `QStatusBar` include to the extracted source before compiling.
- Brave-inspired interface work is implemented as original ARGON code and styling; no Brave branding, logos, or source files are copied.
- Main interface focus: gaming and software development, with a violet/dark theme, compact browser chrome, Google search, gaming/dev shortcut groups, a bookmarks/history sidebar, pinned/grouped tabs, and native Chromium Developer Tools.
- Developer Tools are provided by Qt WebEngine's `QWebEnginePage` DevTools API (F12 / Ctrl+Shift+I).
- Gaming Mode uses Chromium page lifecycle states to freeze eligible inactive tabs while leaving pages active when Chromium recommends it.
- Privacy controls remain ARGON's own lightweight domain filters and third-party cookie controls; they are not represented as a full Brave Shields or EasyList-equivalent engine.
- The Inno Setup configuration installs per-user under `%LOCALAPPDATA%\\Programs\\ARGON` without requiring administrator privileges.
- PowerShell and CMD installers find the latest successful ARGON release, verify SHA-256, uninstall an existing ARGON program version, and install the new one. The browser profile and settings are stored separately and are not deleted by the updater.
- ARGON checks GitHub releases at startup and offers an update when a newer build is available. The menu also contains a manual update check.
- The build finds the versioned Inno Setup output dynamically, then publishes stable assets named `ARGON-Setup.exe` and `ARGON-Setup.exe.sha256`.
- One rolling prerelease is kept. Older `argon-temp-build-*` releases are deleted only after a newer build and release upload complete successfully.
- PowerShell source scripts are parsed for syntax errors before they are applied. The C++ source is then compiled, packaged and verified before release publication.
- The Actions artifact is retained for one day as a backup.
- No paid GitHub Actions runners, Packages, Codespaces, or external AI APIs are used.

- Packaging fix for the per-user Inno Setup script: ensure a trailing line break after the generated [Setup] section so following sections such as [Languages] remain separate.
- Versioned installer discovery avoids assuming that the installer filename always ends in a fixed version number.

- The latest interface workflow is rebuilt as a clean GitHub Actions YAML file; installer discovery uses the generated version number rather than a fixed old filename.
- The sidebar includes a bookmarks list and browsing-history list. Tab groups are visual labels (Gaming, Development, Other); they do not yet move tabs into separate native tab-group containers.
