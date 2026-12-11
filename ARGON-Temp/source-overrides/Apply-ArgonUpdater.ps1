param(
    [Parameter(Mandatory = $true)]
    [string]$SourceRoot
)

$ErrorActionPreference = 'Stop'
$cppPath = Join-Path $SourceRoot 'src/BrowserWindow.cpp'
$headerPath = Join-Path $SourceRoot 'src/BrowserWindow.h'
$cmakePath = Join-Path $SourceRoot 'CMakeLists.txt'
$issPath = Join-Path $SourceRoot 'packaging/argon.iss'

foreach ($path in @($cppPath, $headerPath, $cmakePath, $issPath)) {
    if (-not (Test-Path -LiteralPath $path)) { throw "Required ARGON source file missing: $path" }
}

$header = [IO.File]::ReadAllText($headerPath)
if (-not $header.Contains('void checkForUpdates(bool silent);')) {
    $header = $header.Replace(
        '    void setupUi();',
        '    void checkForUpdates(bool silent);' + [Environment]::NewLine + '    void setupUi();'
    )
    $header = $header.Replace(
        '    QWebEngineProfile *m_profile = nullptr;',
        '    QNetworkAccessManager *m_updateNetwork = nullptr;' + [Environment]::NewLine +
        '    bool m_updateCheckInProgress = false;' + [Environment]::NewLine +
        '    QWebEngineProfile *m_profile = nullptr;'
    )
    $header = $header.Replace('#include <QMainWindow>', '#include <QMainWindow>' + [Environment]::NewLine + 'class QNetworkAccessManager;')
}
[IO.File]::WriteAllText($headerPath, $header, [Text.UTF8Encoding]::new($false))

$cpp = [IO.File]::ReadAllText($cppPath)
$includeAnchor = '#include <QMessageBox>'
$extraIncludes = @'
#include <QCoreApplication>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QProcess>
#include <QRegularExpression>
'@
if (-not $cpp.Contains('#include <QNetworkAccessManager>')) {
    if (-not $cpp.Contains($includeAnchor)) { throw 'BrowserWindow.cpp include anchor missing.' }
    $cpp = $cpp.Replace($includeAnchor, $includeAnchor + [Environment]::NewLine + $extraIncludes.TrimEnd())
}

if (-not $cpp.Contains('checkForUpdates(true)')) {
    $constructorPattern = '(?s)(BrowserWindow::BrowserWindow\\(QWidget \\*parent\\).*?createTab\\(\\);\\s*applyGamingMode\\(\\);\\s*)(\\})'
    if (-not [regex]::IsMatch($cpp, $constructorPattern)) {
        throw 'Could not locate the end of the BrowserWindow constructor.'
    }
    $cpp = [regex]::Replace(
        $cpp,
        $constructorPattern,
        '$1    QTimer::singleShot(3500, this, [this]() { checkForUpdates(true); });' + [Environment]::NewLine + '$2',
        1
    )
}

$menuAnchor = '    QAction *aboutAction = menu->addAction(QStringLiteral("About ARGON"));'
$menuReplacement = @'
    QAction *updateAction = menu->addAction(QStringLiteral("Check for updates"));
    connect(updateAction, &QAction::triggered, this, [this]() { checkForUpdates(false); });
    menu->addSeparator();
    QAction *aboutAction = menu->addAction(QStringLiteral("About ARGON"));
'@
if (-not $cpp.Contains('Check for updates')) {
    if (-not $cpp.Contains($menuAnchor)) { throw 'Browser menu insertion point missing.' }
    $cpp = $cpp.Replace($menuAnchor, $menuReplacement.TrimEnd())
}

$method = @'

void BrowserWindow::checkForUpdates(bool silent)
{
    if (m_updateCheckInProgress)
        return;

    m_updateCheckInProgress = true;
    if (!m_updateNetwork)
        m_updateNetwork = new QNetworkAccessManager(this);

    QNetworkRequest request(QUrl(QStringLiteral(
        "https://api.github.com/repos/ItzRealShiki/Fabric-26.3-Mods/releases?per_page=50")));
    request.setRawHeader("Accept", "application/vnd.github+json");
    request.setRawHeader("User-Agent", "ARGON-Browser");

    QNetworkReply *reply = m_updateNetwork->get(request);
    connect(reply, &QNetworkReply::finished, this, [this, reply, silent]() {
        m_updateCheckInProgress = false;
        const auto networkError = reply->error();
        const QByteArray payload = reply->readAll();
        const QString networkMessage = reply->errorString();
        reply->deleteLater();

        if (networkError != QNetworkReply::NoError) {
            if (!silent)
                QMessageBox::warning(this, QStringLiteral("ARGON Updates"),
                    QStringLiteral("The update check failed: %1").arg(networkMessage));
            return;
        }

        QJsonParseError parseError;
        const QJsonDocument document = QJsonDocument::fromJson(payload, &parseError);
        if (parseError.error != QJsonParseError::NoError || !document.isArray()) {
            if (!silent)
                QMessageBox::warning(this, QStringLiteral("ARGON Updates"),
                    QStringLiteral("GitHub returned an invalid release list."));
            return;
        }

        int latestBuild = 0;
        const QRegularExpression tagPattern(QStringLiteral("^argon-temp-build-(\\d+)-\\d+$"));

        for (const QJsonValue &value : document.array()) {
            if (!value.isObject())
                continue;
            const QJsonObject release = value.toObject();
            if (release.value(QStringLiteral("draft")).toBool())
                continue;

            const QString tag = release.value(QStringLiteral("tag_name")).toString();
            const auto match = tagPattern.match(tag);
            if (!match.hasMatch())
                continue;

            const int buildNumber = match.captured(1).toInt();
            if (buildNumber <= latestBuild)
                continue;

            bool hasInstaller = false;
            bool hasChecksum = false;
            const QJsonArray assets = release.value(QStringLiteral("assets")).toArray();
            for (const QJsonValue &assetValue : assets) {
                const QString assetName = assetValue.toObject().value(QStringLiteral("name")).toString();
                hasInstaller = hasInstaller || assetName == QStringLiteral("ARGON-Setup.exe");
                hasChecksum = hasChecksum || assetName == QStringLiteral("ARGON-Setup.exe.sha256");
            }

            if (hasInstaller && hasChecksum)
                latestBuild = buildNumber;
        }

        const int installedBuild = QStringLiteral(ARGON_BUILD_NUMBER).toInt();
        if (latestBuild <= installedBuild) {
            if (!silent)
                QMessageBox::information(this, QStringLiteral("ARGON Updates"),
                    QStringLiteral("You are already using the latest ARGON build (Build %1).")
                        .arg(installedBuild));
            return;
        }

        const auto answer = QMessageBox::question(
            this,
            QStringLiteral("ARGON update available"),
            QStringLiteral("A newer ARGON version is available.\n\nInstalled build: %1\nLatest build: %2\n\nUpdate now?")
                .arg(installedBuild)
                .arg(latestBuild),
            QMessageBox::Yes | QMessageBox::No,
            QMessageBox::Yes);

        if (answer != QMessageBox::Yes)
            return;

        const QString scriptUrl = QStringLiteral(
            "https://raw.githubusercontent.com/ItzRealShiki/Fabric-26.3-Mods/main/ARGON-Temp/Download-ARGON.ps1");
        const QString command = QStringLiteral(
            "Invoke-Expression (Invoke-RestMethod -Uri '%1')").arg(scriptUrl);
        const QStringList arguments = {
            QStringLiteral("-NoLogo"),
            QStringLiteral("-NoProfile"),
            QStringLiteral("-ExecutionPolicy"),
            QStringLiteral("Bypass"),
            QStringLiteral("-Command"),
            command
        };

        if (!QProcess::startDetached(QStringLiteral("powershell.exe"), arguments)) {
            QMessageBox::warning(this, QStringLiteral("ARGON Updates"),
                QStringLiteral("The ARGON updater could not be started."));
            return;
        }

        showStatus(QStringLiteral("Updater started. ARGON will close now."), 5000);
        QTimer::singleShot(250, this, []() { QCoreApplication::quit(); });
    });
}

'@

if (-not $cpp.Contains('void BrowserWindow::checkForUpdates(bool silent)')) {
    $methodAnchor = 'void BrowserWindow::installShortcuts()'
    if (-not $cpp.Contains($methodAnchor)) { throw 'Could not find insertion point for update checker.' }
    $cpp = $cpp.Replace($methodAnchor, $method + $methodAnchor)
}
[IO.File]::WriteAllText($cppPath, $cpp, [Text.UTF8Encoding]::new($false))

$cmake = [IO.File]::ReadAllText($cmakePath)
$cmake = $cmake.Replace(
    'find_package(Qt6 6.8 REQUIRED COMPONENTS Widgets WebEngineCore WebEngineWidgets)',
    'find_package(Qt6 6.8 REQUIRED COMPONENTS Widgets WebEngineCore WebEngineWidgets Network)'
)
$cmake = $cmake.Replace(
    '    Qt6::WebEngineWidgets',
    '    Qt6::WebEngineWidgets' + [Environment]::NewLine + '    Qt6::Network'
)
$projectVersionPlaceholder = '$' + '{PROJECT_VERSION}'
$buildNumberPlaceholder = '$' + '{ARGON_BUILD_NUMBER}'
$versionDefinition = '    ARGON_VERSION="' + $projectVersionPlaceholder + '"'
$buildDefinition = $versionDefinition + [Environment]::NewLine + '    ARGON_BUILD_NUMBER="' + $buildNumberPlaceholder + '"'
if (-not $cmake.Contains('ARGON_BUILD_NUMBER="' + $buildNumberPlaceholder + '"')) {
    if (-not $cmake.Contains($versionDefinition)) { throw 'Could not locate ARGON_VERSION compile definition.' }
    $cmake = $cmake.Replace($versionDefinition, $buildDefinition)
}
if (-not $cmake.Contains('Qt6::Network')) { throw 'Could not add Qt Network to CMake.' }
if (-not $cmake.Contains('ARGON_BUILD_NUMBER="' + $buildNumberPlaceholder + '"')) {
    throw 'Could not add ARGON_BUILD_NUMBER compile definition.'
}
[IO.File]::WriteAllText($cmakePath, $cmake, [Text.UTF8Encoding]::new($false))

$cmake = [IO.File]::ReadAllText($cmakePath)
$cmake = [regex]::Replace($cmake, '(?m)^project\(ARGON VERSION [0-9.]+ LANGUAGES CXX\)$', 'project(ARGON VERSION 0.2.1 LANGUAGES CXX)')
if (-not $cmake.Contains('project(ARGON VERSION 0.2.1 LANGUAGES CXX)')) { throw 'Could not set ARGON project version 0.2.1.' }
[IO.File]::WriteAllText($cmakePath, $cmake, [Text.UTF8Encoding]::new($false))

$iss = [IO.File]::ReadAllText($issPath)
$iss = [regex]::Replace($iss, '(?m)^#define AppVersion "[^"]+"', '#define AppVersion "0.2.1"')
if (-not $iss.Contains('#define AppVersion "0.2.1"')) { throw 'Could not set installer version 0.2.1.' }
[IO.File]::WriteAllText($issPath, $iss, [Text.UTF8Encoding]::new($false))

Write-Host 'Added startup update checks and version-aware updater integration.'
