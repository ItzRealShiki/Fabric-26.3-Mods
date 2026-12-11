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
        QMainWindow, QWidget#root { background: #100d18; color: #eee9ff; }
        QWidget#appHeader { background: #100d18; border: none; }
        QWidget#tabStrip { background: #100d18; }
        QTabBar::tab {
            color: #c7bddb; background: #1c1826; border: 1px solid #2c253a;
            border-bottom: 0; border-top-left-radius: 10px; border-top-right-radius: 10px;
            padding: 7px 15px; margin-right: 4px; min-width: 116px; max-width: 210px;
            height: 22px; font-size: 11px;
        }
        QTabBar::tab:selected {
            color: #f6f1ff; background: #2c253a; border-color: #493c61;
            border-bottom: 2px solid #9d79f5;
        }
        QTabBar::tab:hover:!selected { color: #f6f1ff; background: #35363a; }
        QToolButton#newTabButton, QToolButton#bookmarkButton {
            color: #c7bddb; background: transparent; border: 1px solid transparent;
            border-radius: 17px; font-size: 18px; font-weight: 500;
        }
        QToolButton#newTabButton:hover, QToolButton#bookmarkButton:hover {
            color: #ffffff; background: #2c253a; border-color: #493c61;
        }
        QWidget#navigationBar {
            background: #100d18; border-top: 0; border-bottom: 1px solid #2c253a;
        }
        QToolButton#navButton {
            color: #c7bddb; background: transparent; border: 1px solid transparent;
            border-radius: 18px; font-size: 18px; font-weight: 500;
        }
        QToolButton#navButton:hover:enabled {
            color: #ffffff; background: #2c253a; border-color: #493c61;
        }
        QToolButton#navButton:disabled {
            color: #70657f; background: transparent; border-color: transparent;
        }
        QToolButton#protectionButton {
            color: #c1a7ff; background: #2b2c30; border: 1px solid #57456e;
            border-radius: 18px; font-size: 17px;
        }
        QToolButton#protectionButton:hover {
            color: #d1bcff; background: #30253c; border-color: #8e5849;
        }
        QLineEdit#addressBar {
            color: #eee9ff; background: #221c2d; border: 1px solid #221c2d;
            border-radius: 22px; padding: 8px 17px; selection-background-color: #5f438c;
            font-size: 13px;
        }
        QLineEdit#addressBar:focus {
            color: #ffffff; background: #1c1826; border: 1px solid #9d79f5;
        }
        QStackedWidget#pageStack { background: #100d18; border: none; }
        QStatusBar { color: #a79bb8; background: #100d18; border-top: 1px solid #221c2d; font-size: 9px; }
        QMenu, QDialog { color: #eee9ff; background: #1c1826; }
        QMenu { border: 1px solid #493c61; padding: 6px; }
        QMenu::item { padding: 8px 26px 8px 12px; border-radius: 6px; }
        QMenu::item:selected { background: #2c253a; }
        QDialog { border: 1px solid #493c61; }
        QLabel#dialogTitle { color: #f6f1ff; }
        QLabel#dialogMuted { color: #b3a8c7; }
        QLabel#dialogSection { color: #c1a7ff; }
        QCheckBox { color: #eee9ff; }
        QCheckBox::indicator { border: 1px solid #6b7076; background: #221c2d; }
        QCheckBox::indicator:checked { background: #9d79f5; border: 1px solid #c1a7ff; }
        QListWidget { color: #eee9ff; background: #100d18; border: 1px solid #493c61; }
        QListWidget::item:selected { background: #352b47; color: #ffffff; }
        QPushButton {
            color: #eee9ff; background: #2c253a; border: 1px solid #493c61;
            border-radius: 8px; padding: 8px 14px; font-weight: 600;
        }
        QPushButton:hover { background: #4a4d52; border-color: #8c7e9f; }
        QPushButton#primaryButton {
            color: #ffffff; background: #7046b7; border-color: #9d79f5;
        }
        QPushButton#primaryButton:hover { background: #845ed5; }
        QTabWidget::pane { border: 1px solid #493c61; border-radius: 8px; top: -1px; }
        QTabWidget QTabBar::tab { background: #221c2d; color: #c7bddb; border: 1px solid #493c61; }
        QTabWidget QTabBar::tab:selected { color: #ffffff; background: #352b47; border-bottom: 2px solid #9d79f5; }
        QFrame#settingsCard { background: #1c1826; border: 1px solid #2c253a; border-radius: 11px; }

        QWidget#homePage { background: #100d18; }
        QWidget#homeContent { background: transparent; }
        QLabel#heroMark {
            color: #ffffff; background: #9d79f5; border: 1px solid #c1a7ff;
            border-radius: 15px; font-size: 27px; font-weight: 900;
        }
        QLabel#heroBrand { color: #f6f1ff; font-size: 23px; font-weight: 800; letter-spacing: 2px; }
        QLabel#heroBrandSub { color: #a79bb8; font-size: 9px; font-weight: 700; letter-spacing: 1.7px; }
        QLabel#heroHeadline { color: #f6f1ff; font-size: 32px; font-weight: 650; }
        QLabel#heroSubheadline { color: #b3a8c7; font-size: 13px; }
        QFrame#homeSearchBox {
            background: #221c2d; border: 1px solid #493c61; border-radius: 28px;
        }
        QLabel#searchGlyph { color: #c7bddb; font-size: 25px; }
        QLineEdit#homeSearchField {
            color: #eee9ff; background: transparent; border: none;
            padding: 8px 2px; font-size: 13px;
        }
        QPushButton#homeSearchButton {
            color: #ffffff; background: #7046b7; border: 1px solid #9d79f5;
            border-radius: 20px; padding: 0 17px; font-size: 11px; font-weight: 700;
        }
        QPushButton#homeSearchButton:hover { background: #845ed5; border-color: #c1a7ff; }
        QLabel#sectionEyebrow {
            color: #a79bb8; font-size: 9px; font-weight: 800; letter-spacing: 2px;
        }
        QPushButton#quickLink {
            color: #eee9ff; background: transparent; border: 1px solid transparent;
            border-radius: 13px; text-align: center;
        }
        QPushButton#quickLink:hover { background: #221c2d; border-color: #352b47; }
        QLabel#quickLinkBadge {
            color: #f6f1ff; background: #221c2d; border: 1px solid #493c61;
            border-radius: 22px; font-size: 13px; font-weight: 800;
        }
        QLabel#quickLinkLabel { color: #c7bddb; font-size: 11px; font-weight: 600; }
        QLabel#quickLinkDescription { color: #988ba9; font-size: 9px; }
        QLabel#sectionDescription { color: #a79bb8; font-size: 11px; }
        QLabel#homeFooter { color: #83798f; font-size: 9px; font-weight: 700; letter-spacing: 1.5px; }
'@

$needle = '    )QSS");'
if (-not $browser.Contains($needle)) {
    throw 'Could not locate the end of the browser stylesheet.'
}
$browser = $browser.Replace($needle, $theme + [Environment]::NewLine + $needle)
[IO.File]::WriteAllText($browserPath, $browser, [Text.UTF8Encoding]::new($false))

Write-Host 'Applied ARGON dark, Brave-inspired browser chrome.'
