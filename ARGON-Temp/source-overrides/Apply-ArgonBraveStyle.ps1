param(
    [Parameter(Mandatory = $true)]
    [string]$SourceRoot
)

$ErrorActionPreference = 'Stop'
$browserPath = Join-Path $SourceRoot 'src/BrowserWindow.cpp'
$homePath = Join-Path $SourceRoot 'src/HomePage.cpp'
if (-not (Test-Path $browserPath)) { throw "BrowserWindow.cpp not found: $browserPath" }
if (-not (Test-Path $homePath)) { throw "HomePage.cpp not found: $homePath" }

$browser = [IO.File]::ReadAllText($browserPath)
$replacements = @(
    [pscustomobject]@{ From = 'button->setFixedSize(40, 40);'; To = 'button->setFixedSize(34, 34);' },
    [pscustomobject]@{ From = 'header->setFixedHeight(56);'; To = ('header->setFixedHeight(0);' + [Environment]::NewLine + '    header->hide();') },
    [pscustomobject]@{ From = 'tabStrip->setFixedHeight(43);'; To = 'tabStrip->setFixedHeight(38);' },
    [pscustomobject]@{ From = 'tabLayout->setContentsMargins(14, 5, 16, 0);'; To = 'tabLayout->setContentsMargins(10, 4, 12, 0);' },
    [pscustomobject]@{ From = 'navigation->setFixedHeight(62);'; To = 'navigation->setFixedHeight(54);' },
    [pscustomobject]@{ From = 'navigationLayout->setContentsMargins(18, 9, 18, 9);'; To = 'navigationLayout->setContentsMargins(12, 6, 12, 6);' },
    [pscustomobject]@{ From = 'navigationLayout->setSpacing(8);'; To = 'navigationLayout->setSpacing(6);' }
)
foreach ($pair in $replacements) {
    if (-not $browser.Contains($pair.From)) {
        throw "Expected browser UI source token not found: $($pair.From)"
    }
    $browser = $browser.Replace($pair.From, $pair.To)
}

$theme = @'
        /* ARGON dark browser chrome, inspired by modern Chromium browsers */
        QMainWindow, QWidget#root { background: #202124; color: #e8eaed; }
        QWidget#appHeader { background: #202124; border: none; }
        QWidget#tabStrip { background: #202124; }
        QTabBar::tab {
            color: #bdc1c6; background: #292a2d; border: 1px solid #3c4043;
            border-bottom: 0; border-top-left-radius: 10px; border-top-right-radius: 10px;
            padding: 7px 15px; margin-right: 4px; min-width: 116px; max-width: 210px;
            height: 22px; font-size: 11px;
        }
        QTabBar::tab:selected {
            color: #f1f3f4; background: #3c4043; border-color: #5f6368;
            border-bottom: 2px solid #fb542b;
        }
        QTabBar::tab:hover:!selected { color: #f1f3f4; background: #35363a; }
        QToolButton#newTabButton, QToolButton#bookmarkButton {
            color: #bdc1c6; background: transparent; border: 1px solid transparent;
            border-radius: 17px; font-size: 18px; font-weight: 500;
        }
        QToolButton#newTabButton:hover, QToolButton#bookmarkButton:hover {
            color: #ffffff; background: #3c4043; border-color: #5f6368;
        }
        QWidget#navigationBar {
            background: #202124; border-top: 0; border-bottom: 1px solid #3c4043;
        }
        QToolButton#navButton {
            color: #bdc1c6; background: transparent; border: 1px solid transparent;
            border-radius: 18px; font-size: 18px; font-weight: 500;
        }
        QToolButton#navButton:hover:enabled {
            color: #ffffff; background: #3c4043; border-color: #5f6368;
        }
        QToolButton#navButton:disabled {
            color: #666b70; background: transparent; border-color: transparent;
        }
        QToolButton#protectionButton {
            color: #ff805e; background: #2b2c30; border: 1px solid #494b50;
            border-radius: 18px; font-size: 17px;
        }
        QToolButton#protectionButton:hover {
            color: #ff9a7f; background: #3a302e; border-color: #8e5849;
        }
        QLineEdit#addressBar {
            color: #e8eaed; background: #303134; border: 1px solid #303134;
            border-radius: 22px; padding: 8px 17px; selection-background-color: #8f402d;
            font-size: 13px;
        }
        QLineEdit#addressBar:focus {
            color: #ffffff; background: #292a2d; border: 1px solid #fb542b;
        }
        QStackedWidget#pageStack { background: #202124; border: none; }
        QStatusBar { color: #9aa0a6; background: #202124; border-top: 1px solid #303134; font-size: 9px; }
        QMenu, QDialog { color: #e8eaed; background: #292a2d; }
        QMenu { border: 1px solid #5f6368; padding: 6px; }
        QMenu::item { padding: 8px 26px 8px 12px; border-radius: 6px; }
        QMenu::item:selected { background: #3c4043; }
        QDialog { border: 1px solid #5f6368; }
        QLabel#dialogTitle { color: #f1f3f4; }
        QLabel#dialogMuted { color: #aeb3b9; }
        QLabel#dialogSection { color: #ff805e; }
        QCheckBox { color: #e8eaed; }
        QCheckBox::indicator { border: 1px solid #6b7076; background: #303134; }
        QCheckBox::indicator:checked { background: #fb542b; border: 1px solid #ff805e; }
        QListWidget { color: #e8eaed; background: #202124; border: 1px solid #5f6368; }
        QListWidget::item:selected { background: #45474d; color: #ffffff; }
        QPushButton {
            color: #e8eaed; background: #3c4043; border: 1px solid #5f6368;
            border-radius: 8px; padding: 8px 14px; font-weight: 600;
        }
        QPushButton:hover { background: #4a4d52; border-color: #858b92; }
        QPushButton#primaryButton {
            color: #ffffff; background: #c94b2b; border-color: #fb542b;
        }
        QPushButton#primaryButton:hover { background: #e25735; }
        QTabWidget::pane { border: 1px solid #5f6368; border-radius: 8px; top: -1px; }
        QTabWidget QTabBar::tab { background: #303134; color: #bdc1c6; border: 1px solid #5f6368; }
        QTabWidget QTabBar::tab:selected { color: #ffffff; background: #45474d; border-bottom: 2px solid #fb542b; }
        QFrame#settingsCard { background: #292a2d; border: 1px solid #3c4043; border-radius: 11px; }

        QWidget#homePage { background: #202124; }
        QWidget#homeContent { background: transparent; }
        QLabel#heroMark {
            color: #ffffff; background: #fb542b; border: 1px solid #ff805e;
            border-radius: 15px; font-size: 27px; font-weight: 900;
        }
        QLabel#heroBrand { color: #f1f3f4; font-size: 23px; font-weight: 800; letter-spacing: 2px; }
        QLabel#heroBrandSub { color: #9aa0a6; font-size: 9px; font-weight: 700; letter-spacing: 1.7px; }
        QLabel#heroHeadline { color: #f1f3f4; font-size: 32px; font-weight: 650; }
        QLabel#heroSubheadline { color: #aeb3b9; font-size: 13px; }
        QFrame#homeSearchBox {
            background: #303134; border: 1px solid #5f6368; border-radius: 28px;
        }
        QLabel#searchGlyph { color: #bdc1c6; font-size: 25px; }
        QLineEdit#homeSearchField {
            color: #e8eaed; background: transparent; border: none;
            padding: 8px 2px; font-size: 13px;
        }
        QPushButton#homeSearchButton {
            color: #ffffff; background: #c94b2b; border: 1px solid #fb542b;
            border-radius: 20px; padding: 0 17px; font-size: 11px; font-weight: 700;
        }
        QPushButton#homeSearchButton:hover { background: #e25735; border-color: #ff805e; }
        QLabel#sectionEyebrow {
            color: #9aa0a6; font-size: 9px; font-weight: 800; letter-spacing: 2px;
        }
        QPushButton#quickLink {
            color: #e8eaed; background: transparent; border: 1px solid transparent;
            border-radius: 13px; text-align: center;
        }
        QPushButton#quickLink:hover { background: #303134; border-color: #45474d; }
        QLabel#quickLinkBadge {
            color: #f1f3f4; background: #303134; border: 1px solid #5f6368;
            border-radius: 22px; font-size: 13px; font-weight: 800;
        }
        QLabel#quickLinkLabel { color: #bdc1c6; font-size: 11px; font-weight: 600; }
        QLabel#homeFooter { color: #777d84; font-size: 9px; font-weight: 700; letter-spacing: 1.5px; }
'@

$needle = '    )QSS");'
if (-not $browser.Contains($needle)) {
    throw 'Could not locate the end of the browser stylesheet.'
}
$browser = $browser.Replace($needle, $theme + [Environment]::NewLine + $needle)
[IO.File]::WriteAllText($browserPath, $browser, [Text.UTF8Encoding]::new($false))

Write-Host 'Applied ARGON dark, Brave-inspired browser chrome.'
