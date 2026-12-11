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
    [pscustomobject]@{ From = 'button->setFixedSize(40, 40);'; To = 'button->setFixedSize(36, 36);' },
    [pscustomobject]@{ From = 'header->setFixedHeight(56);'; To = ('header->setFixedHeight(0);' + [Environment]::NewLine + '    header->hide();') },
    [pscustomobject]@{ From = 'tabStrip->setFixedHeight(43);'; To = 'tabStrip->setFixedHeight(40);' },
    [pscustomobject]@{ From = 'tabLayout->setContentsMargins(14, 5, 16, 0);'; To = 'tabLayout->setContentsMargins(12, 5, 14, 0);' },
    [pscustomobject]@{ From = 'navigation->setFixedHeight(62);'; To = 'navigation->setFixedHeight(60);' },
    [pscustomobject]@{ From = 'navigationLayout->setContentsMargins(18, 9, 18, 9);'; To = 'navigationLayout->setContentsMargins(14, 9, 14, 9);' },
    [pscustomobject]@{ From = 'navigationLayout->setSpacing(8);'; To = 'navigationLayout->setSpacing(8);' }
)
foreach ($pair in $replacements) {
    if (-not $browser.Contains($pair.From)) {
        throw "Expected browser UI source token not found: $($pair.From)"
    }
    $browser = $browser.Replace($pair.From, $pair.To)
}

$theme = @'
/* ARGON modern browser UI: soft surfaces, generous spacing and violet accents */
QMainWindow, QWidget#root {
    background: #100e17;
    color: #eeeaf7;
}
QWidget#appHeader { background: #100e17; border: none; }
QWidget#tabStrip {
    background: #100e17;
    border: none;
}
QTabBar {
    background: transparent;
    border: none;
}
QTabBar::tab {
    color: #aaa3ba;
    background: #191622;
    border: 1px solid #292436;
    border-bottom: 0;
    border-top-left-radius: 13px;
    border-top-right-radius: 13px;
    padding: 8px 17px;
    margin-right: 5px;
    min-width: 112px;
    max-width: 220px;
    height: 23px;
    font-size: 11px;
}
QTabBar::tab:selected {
    color: #f7f3ff;
    background: #282238;
    border-color: #514266;
    border-bottom: 2px solid #a68bff;
}
QTabBar::tab:hover:!selected {
    color: #f2edff;
    background: #211c2c;
}
QToolButton#newTabButton, QToolButton#bookmarkButton {
    color: #c9c1d9;
    background: transparent;
    border: 1px solid transparent;
    border-radius: 18px;
    font-size: 18px;
    font-weight: 500;
}
QToolButton#newTabButton:hover, QToolButton#bookmarkButton:hover {
    color: #fff;
    background: #292338;
    border-color: #403650;
}
QWidget#navigationBar {
    background: #100e17;
    border: none;
    border-bottom: 1px solid #262131;
}
QToolButton#navButton {
    color: #c8c0d8;
    background: transparent;
    border: 1px solid transparent;
    border-radius: 18px;
    font-size: 18px;
    font-weight: 500;
}
QToolButton#navButton:hover:enabled {
    color: #fff;
    background: #292338;
    border-color: #403650;
}
QToolButton#navButton:disabled {
    color: #625b70;
    background: transparent;
    border-color: transparent;
}
QToolButton#protectionButton {
    color: #d3c4ff;
    background: #282139;
    border: 1px solid #50416a;
    border-radius: 18px;
    font-size: 17px;
}
QToolButton#protectionButton:hover {
    color: #fff;
    background: #352a49;
    border-color: #8065b2;
}
QLineEdit#addressBar {
    color: #eeeaf7;
    background: #201c2a;
    border: 1px solid #201c2a;
    border-radius: 22px;
    padding: 9px 18px;
    selection-background-color: #654b9c;
    font-size: 13px;
}
QLineEdit#addressBar:hover {
    background: #252031;
}
QLineEdit#addressBar:focus {
    color: #fff;
    background: #1d1927;
    border: 1px solid #9678e8;
}
QStackedWidget#pageStack {
    background: #100e17;
    border: none;
}
QStatusBar {
    color: #9c94aa;
    background: #100e17;
    border-top: 1px solid #262131;
    font-size: 9px;
}
QMenu, QDialog {
    color: #eeeaf7;
    background: #201c2a;
}
QMenu {
    border: 1px solid #403650;
    border-radius: 13px;
    padding: 7px;
}
QMenu::item {
    padding: 9px 28px 9px 13px;
    border-radius: 8px;
    margin: 2px;
}
QMenu::item:selected { background: #352b48; color: #fff; }
QMenu::separator {
    height: 1px;
    background: #393247;
    margin: 6px 9px;
}
QDialog {
    border: 1px solid #403650;
    border-radius: 16px;
}
QLabel#dialogTitle { color: #f8f5ff; font-size: 19px; font-weight: 700; }
QLabel#dialogMuted { color: #aaa1b9; }
QLabel#dialogSection { color: #c4afff; font-size: 10px; font-weight: 800; letter-spacing: 1px; }
QCheckBox { color: #eeeaf7; spacing: 9px; }
QCheckBox::indicator {
    width: 17px;
    height: 17px;
    border: 1px solid #655b76;
    border-radius: 5px;
    background: #201c2a;
}
QCheckBox::indicator:checked {
    background: #9678e8;
    border: 1px solid #b9a4ff;
}
QListWidget {
    color: #eeeaf7;
    background: #15121e;
    border: 1px solid #393247;
    border-radius: 12px;
    padding: 5px;
    outline: none;
}
QListWidget::item {
    padding: 9px 10px;
    margin: 2px;
    border-radius: 8px;
}
QListWidget::item:selected { background: #352b48; color: #fff; }
QPushButton {
    color: #eeeaf7;
    background: #292338;
    border: 1px solid #403650;
    border-radius: 11px;
    padding: 9px 15px;
    font-weight: 600;
}
QPushButton:hover { background: #352d45; border-color: #75618f; }
QPushButton:pressed { background: #211b2e; }
QPushButton#primaryButton {
    color: #fff;
    background: #7959c6;
    border-color: #a68bff;
}
QPushButton#primaryButton:hover { background: #896bd4; }
QComboBox, QSpinBox, QDoubleSpinBox {
    color: #eeeaf7;
    background: #201c2a;
    border: 1px solid #403650;
    border-radius: 10px;
    padding: 8px 11px;
    min-height: 20px;
}
QComboBox:hover, QSpinBox:hover, QDoubleSpinBox:hover { border-color: #75618f; }
QComboBox QAbstractItemView {
    color: #eeeaf7;
    background: #201c2a;
    border: 1px solid #403650;
    selection-background-color: #352b48;
    outline: none;
}
QTabWidget::pane { border: 0; top: -1px; }
QTabWidget QTabBar::tab {
    background: #201c2a;
    color: #bdb4ce;
    border: 1px solid #393247;
    border-radius: 9px;
    padding: 7px 12px;
    margin: 3px;
    height: auto;
}
QTabWidget QTabBar::tab:selected {
    color: #fff;
    background: #352b48;
    border-color: #8065b2;
}
QFrame#settingsCard {
    background: #1b1724;
    border: 1px solid #302a3d;
    border-radius: 16px;
}
QDockWidget {
    color: #e7e0f2;
    titlebar-close-icon: none;
    titlebar-normal-icon: none;
}
QDockWidget::title {
    color: #c8b7ef;
    background: #1b1724;
    padding: 10px 12px;
    border: 0;
}
QScrollBar:vertical {
    width: 9px;
    background: transparent;
    margin: 3px;
}
QScrollBar::handle:vertical {
    background: #494057;
    border-radius: 4px;
    min-height: 28px;
}
QScrollBar::handle:vertical:hover { background: #76628e; }
QScrollBar::add-line:vertical, QScrollBar::sub-line:vertical { height: 0; }
QScrollBar:horizontal {
    height: 9px;
    background: transparent;
    margin: 3px;
}
QScrollBar::handle:horizontal {
    background: #494057;
    border-radius: 4px;
    min-width: 28px;
}
QScrollBar::add-line:horizontal, QScrollBar::sub-line:horizontal { width: 0; }

/* New tab page */
QWidget#homePage { background: #100e17; }
QWidget#homeContent { background: transparent; }
QLabel#heroMark {
    color: #fff;
    background: #8063cf;
    border: 1px solid #aa91f5;
    border-radius: 14px;
    font-size: 25px;
    font-weight: 900;
}
QLabel#heroBrand {
    color: #f8f5ff;
    font-size: 20px;
    font-weight: 800;
    letter-spacing: 2px;
}
QLabel#heroBrandSub {
    color: #9389a5;
    font-size: 8px;
    font-weight: 800;
    letter-spacing: 2px;
}
QLabel#heroSubheadline {
    color: #aaa2b6;
    font-size: 12px;
}
QFrame#homeSearchBox {
    background: #1d1927;
    border: 1px solid #373044;
    border-radius: 30px;
}
QFrame#homeSearchBox:hover { border-color: #514366; }
QLabel#searchGlyph { color: #b9a6e7; font-size: 27px; }
QLineEdit#homeSearchField {
    color: #f4efff;
    background: transparent;
    border: none;
    padding: 8px 2px;
    font-size: 13px;
}
QLineEdit#homeSearchField:focus { border: none; }
QPushButton#homeSearchButton {
    color: #fff;
    background: #7959c6;
    border: 1px solid #9678e8;
    border-radius: 22px;
    padding: 0 17px;
    font-size: 11px;
    font-weight: 700;
}
QPushButton#homeSearchButton:hover {
    background: #896bd4;
    border-color: #b9a4ff;
}
QLabel#shortcutSectionTitle {
    color: #bfb4d0;
    font-size: 13px;
    font-weight: 700;
}
QPushButton#shortcutTile {
    color: #e9e3f3;
    background: #171420;
    border: 1px solid #292436;
    border-radius: 17px;
    padding: 0;
    text-align: center;
}
QPushButton#shortcutTile:hover {
    color: #fff;
    background: #211c2e;
    border: 1px solid #75619b;
}
QPushButton#shortcutTile:pressed { background: #2a2338; }
QLabel#shortcutIcon { background: transparent; border: none; }
QLabel#shortcutName {
    color: #c8c0d7;
    background: transparent;
    font-size: 10px;
    font-weight: 650;
}
QLabel#homeFooter {
    color: #756e83;
    font-size: 8px;
    font-weight: 700;
    letter-spacing: 1.5px;
}
'@

$needle = '    )QSS");'
if (-not $browser.Contains($needle)) {
    throw 'Could not locate the end of the browser stylesheet.'
}
$browser = $browser.Replace($needle, $theme + [Environment]::NewLine + $needle)
[IO.File]::WriteAllText($browserPath, $browser, [Text.UTF8Encoding]::new($false))

Write-Host 'Applied ARGON rounded, modern violet browser redesign.'
