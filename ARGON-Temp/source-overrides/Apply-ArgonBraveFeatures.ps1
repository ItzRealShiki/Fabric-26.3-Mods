param(
    [Parameter(Mandatory = $true)]
    [string]$SourceRoot
)

$ErrorActionPreference = 'Stop'
$cppPath = Join-Path $SourceRoot 'src/BrowserWindow.cpp'
$headerPath = Join-Path $SourceRoot 'src/BrowserWindow.h'
foreach ($path in @($cppPath, $headerPath)) {
    if (-not (Test-Path -LiteralPath $path)) { throw "Required ARGON source file missing: $path" }
}

$header = [IO.File]::ReadAllText($headerPath)
if (-not $header.Contains('void toggleDeveloperTools();')) {
    if (-not $header.Contains('    void setupUi();')) { throw 'BrowserWindow header method anchor missing.' }
    $header = $header.Replace(
        '    void setupUi();',
        '    void toggleDeveloperTools();' + [Environment]::NewLine +
        '    void toggleSidebar();' + [Environment]::NewLine +
        '    void refreshSidebar();' + [Environment]::NewLine + '    void setupUi();'
    )
} elseif (-not $header.Contains('void toggleSidebar();')) {
    $header = $header.Replace(
        '    void toggleDeveloperTools();',
        '    void toggleDeveloperTools();' + [Environment]::NewLine +
        '    void toggleSidebar();' + [Environment]::NewLine +
        '    void refreshSidebar();'
    )
}
if (-not $header.Contains('class QDockWidget;')) {
    $header = $header.Replace('class QLineEdit;', 'class QDockWidget;' + [Environment]::NewLine + 'class QLineEdit;')
}
if (-not $header.Contains('class QListWidget;')) {
    $header = $header.Replace('class QLineEdit;', 'class QListWidget;' + [Environment]::NewLine + 'class QLineEdit;')
}
if (-not $header.Contains('class QTabWidget;')) {
    $header = $header.Replace('class QLineEdit;', 'class QTabWidget;' + [Environment]::NewLine + 'class QLineEdit;')
}
if (-not $header.Contains('QToolButton *m_devToolsButton = nullptr;')) {
    $header = $header.Replace(
        '    QToolButton *m_menuButton = nullptr;',
        '    QToolButton *m_menuButton = nullptr;' + [Environment]::NewLine +
        '    QToolButton *m_devToolsButton = nullptr;'
    )
}
if (-not $header.Contains('QToolButton *m_sidebarButton = nullptr;')) {
    $header = $header.Replace(
        '    QToolButton *m_devToolsButton = nullptr;',
        '    QToolButton *m_devToolsButton = nullptr;' + [Environment]::NewLine +
        '    QToolButton *m_sidebarButton = nullptr;'
    )
}
if (-not $header.Contains('QDockWidget *m_devToolsDock = nullptr;')) {
    $header = $header.Replace(
        '    QWebEngineProfile *m_profile = nullptr;',
        '    QDockWidget *m_devToolsDock = nullptr;' + [Environment]::NewLine +
        '    QWebEngineView *m_devToolsView = nullptr;' + [Environment]::NewLine +
        '    QWebEngineProfile *m_profile = nullptr;'
    )
}
if (-not $header.Contains('QDockWidget *m_sidebarDock = nullptr;')) {
    $header = $header.Replace(
        '    QDockWidget *m_devToolsDock = nullptr;',
        '    QDockWidget *m_devToolsDock = nullptr;' + [Environment]::NewLine +
        '    QDockWidget *m_sidebarDock = nullptr;' + [Environment]::NewLine +
        '    QTabWidget *m_sidebarTabs = nullptr;' + [Environment]::NewLine +
        '    QListWidget *m_sidebarBookmarks = nullptr;' + [Environment]::NewLine +
        '    QListWidget *m_sidebarHistory = nullptr;'
    )
}
[IO.File]::WriteAllText($headerPath, $header, [Text.UTF8Encoding]::new($false))

$cpp = [IO.File]::ReadAllText($cppPath)
if (-not $cpp.Contains('#include <QDockWidget>')) {
    $anchor = '#include <QDesktopServices>'
    if (-not $cpp.Contains($anchor)) { throw 'BrowserWindow.cpp include anchor missing.' }
    $cpp = $cpp.Replace($anchor, $anchor + [Environment]::NewLine + '#include <QDockWidget>')
}
if (-not $cpp.Contains('#include <QColor>')) {
    $anchor = '#include <QCheckBox>'
    if (-not $cpp.Contains($anchor)) { throw 'Color include anchor missing.' }
    $cpp = $cpp.Replace($anchor, $anchor + [Environment]::NewLine + '#include <QColor>')
}
if (-not $cpp.Contains('#include <QVariantMap>')) {
    $anchor = '#include <QUrlQuery>'
    if (-not $cpp.Contains($anchor)) { throw 'QVariantMap include anchor missing.' }
    $cpp = $cpp.Replace($anchor, $anchor + [Environment]::NewLine + '#include <QVariantMap>')
}

$tabMenuAnchor = '    m_tabBar->setDrawBase(false);'
$tabMenuCode = @'
    m_tabBar->setContextMenuPolicy(Qt::CustomContextMenu);
    connect(m_tabBar, &QWidget::customContextMenuRequested, this, [this](const QPoint &position) {
        const int index = m_tabBar->tabAt(position);
        if (index < 0)
            return;

        const QVariantMap metadata = m_tabBar->tabData(index).toMap();
        const bool pinned = metadata.value(QStringLiteral("pinned")).toBool();
        QMenu tabMenu(this);

        QAction *pinAction = tabMenu.addAction(
            pinned ? QStringLiteral("Unpin tab") : QStringLiteral("Pin tab"));
        connect(pinAction, &QAction::triggered, this, [this, index, pinned]() {
            if (index < 0 || index >= m_tabBar->count())
                return;
            QVariantMap data = m_tabBar->tabData(index).toMap();
            data.insert(QStringLiteral("pinned"), !pinned);
            m_tabBar->setTabData(index, data);

            QString label = m_tabBar->tabText(index);
            if (!pinned && !label.startsWith(QStringLiteral("◆ ")))
                label.prepend(QStringLiteral("◆ "));
            else if (pinned && label.startsWith(QStringLiteral("◆ ")))
                label.remove(0, 2);
            m_tabBar->setTabText(index, label);
            showStatus(pinned
                ? QStringLiteral("Tab unpinned.")
                : QStringLiteral("Tab pinned. Unpin it before closing."));
        });

        QMenu *groupMenu = tabMenu.addMenu(QStringLiteral("Tab group"));
        const auto addGroup = [this, groupMenu, index](const QString &name, const QColor &color) {
            QAction *action = groupMenu->addAction(name);
            connect(action, &QAction::triggered, this, [this, index, name, color]() {
                if (index < 0 || index >= m_tabBar->count())
                    return;
                QVariantMap data = m_tabBar->tabData(index).toMap();
                data.insert(QStringLiteral("group"), name);
                m_tabBar->setTabData(index, data);
                m_tabBar->setTabTextColor(index, color);
                showStatus(QStringLiteral("Tab added to group: %1").arg(name));
            });
        };
        addGroup(QStringLiteral("Gaming"), QColor(QStringLiteral("#aa8cff")));
        addGroup(QStringLiteral("Development"), QColor(QStringLiteral("#73b5ff")));
        addGroup(QStringLiteral("Other"), QColor(QStringLiteral("#70d6b3")));
        QAction *ungroupAction = groupMenu->addAction(QStringLiteral("Remove from group"));
        connect(ungroupAction, &QAction::triggered, this, [this, index]() {
            if (index < 0 || index >= m_tabBar->count())
                return;
            QVariantMap data = m_tabBar->tabData(index).toMap();
            data.remove(QStringLiteral("group"));
            m_tabBar->setTabData(index, data);
            m_tabBar->setTabTextColor(index, QColor(QStringLiteral("#c7bddb")));
        });

        tabMenu.addSeparator();
        QAction *reloadAction = tabMenu.addAction(QStringLiteral("Reload tab"));
        connect(reloadAction, &QAction::triggered, this, [this, index]() {
            if (auto *view = qobject_cast<QWebEngineView *>(m_pages->widget(index)))
                view->reload();
        });

        QAction *closeAction = tabMenu.addAction(QStringLiteral("Close tab"));
        connect(closeAction, &QAction::triggered, this, [this, index]() { closeTab(index); });

        QAction *closeOthersAction = tabMenu.addAction(QStringLiteral("Close other tabs"));
        connect(closeOthersAction, &QAction::triggered, this, [this, index]() {
            if (index < 0 || index >= m_pages->count())
                return;
            QWidget *keepPage = m_pages->widget(index);
            for (int i = m_pages->count() - 1; i >= 0; --i) {
                if (m_pages->widget(i) != keepPage)
                    closeTab(i);
            }
            const int keepIndex = m_pages->indexOf(keepPage);
            if (keepIndex >= 0)
                m_tabBar->setCurrentIndex(keepIndex);
        });

        tabMenu.exec(m_tabBar->mapToGlobal(position));
    });
'@
if (-not $cpp.Contains('customContextMenuRequested')) {
    if (-not $cpp.Contains($tabMenuAnchor)) { throw 'Tab bar context menu insertion point missing.' }
    $cpp = $cpp.Replace($tabMenuAnchor, $tabMenuAnchor + [Environment]::NewLine + $tabMenuCode.TrimEnd())
}

$buttonAnchor = @'
    m_menuButton = makeToolButton(QStringLiteral("⋯"), QStringLiteral("navButton"),
                                  QStringLiteral("Browser menu"), navigation);
'@
$buttonReplacement = @'
    m_menuButton = makeToolButton(QStringLiteral("⋯"), QStringLiteral("navButton"),
                                  QStringLiteral("Browser menu"), navigation);
    m_devToolsButton = makeToolButton(QStringLiteral("</>"), QStringLiteral("navButton"),
                                      QStringLiteral("Developer tools (F12)"), navigation);
'@
if (-not $cpp.Contains('m_devToolsButton = makeToolButton')) {
    if (-not $cpp.Contains($buttonAnchor)) { throw 'Developer tools toolbar button insertion point missing.' }
    $cpp = $cpp.Replace($buttonAnchor, $buttonReplacement.TrimEnd())
}
if (-not $cpp.Contains('m_sidebarButton = makeToolButton')) {
    $sidebarButton = '    m_sidebarButton = makeToolButton(QStringLiteral("▤"), QStringLiteral("navButton"),' +
        [Environment]::NewLine + '                                      QStringLiteral("Sidebar (Ctrl+Shift+S)"), navigation);'
    $cpp = $cpp.Replace('    m_devToolsButton = makeToolButton(QStringLiteral("</>"), QStringLiteral("navButton"),' +
        [Environment]::NewLine + '                                      QStringLiteral("Developer tools (F12)"), navigation);',
        '    m_devToolsButton = makeToolButton(QStringLiteral("</>"), QStringLiteral("navButton"),' +
        [Environment]::NewLine + '                                      QStringLiteral("Developer tools (F12)"), navigation);' +
        [Environment]::NewLine + $sidebarButton)
}
$layoutAnchor = '    navigationLayout->addWidget(m_downloadButton);'
if (-not $cpp.Contains('navigationLayout->addWidget(m_devToolsButton);')) {
    if (-not $cpp.Contains($layoutAnchor)) { throw 'Developer tools toolbar layout insertion point missing.' }
    $cpp = $cpp.Replace($layoutAnchor, $layoutAnchor + [Environment]::NewLine + '    navigationLayout->addWidget(m_devToolsButton);')
}
if (-not $cpp.Contains('navigationLayout->addWidget(m_sidebarButton);')) {
    $cpp = $cpp.Replace('    navigationLayout->addWidget(m_devToolsButton);',
        '    navigationLayout->addWidget(m_devToolsButton);' + [Environment]::NewLine +
        '    navigationLayout->addWidget(m_sidebarButton);')
}
if (-not $cpp.Contains('connect(m_devToolsButton')) {
    $connectAnchor = '    connect(m_downloadButton, &QToolButton::clicked, this, &BrowserWindow::openDownloads);'
    if (-not $cpp.Contains($connectAnchor)) { throw 'Developer tools toolbar connection insertion point missing.' }
    $cpp = $cpp.Replace($connectAnchor, $connectAnchor + [Environment]::NewLine +
        '    connect(m_devToolsButton, &QToolButton::clicked, this, &BrowserWindow::toggleDeveloperTools);')
}
if (-not $cpp.Contains('connect(m_sidebarButton')) {
    $cpp = $cpp.Replace('    connect(m_devToolsButton, &QToolButton::clicked, this, &BrowserWindow::toggleDeveloperTools);',
        '    connect(m_devToolsButton, &QToolButton::clicked, this, &BrowserWindow::toggleDeveloperTools);' +
        [Environment]::NewLine + '    connect(m_sidebarButton, &QToolButton::clicked, this, &BrowserWindow::toggleSidebar);')
}

$menuAnchor = '    QAction *downloadsAction = menu->addAction(QStringLiteral("Open downloads"));'
if (-not $cpp.Contains('QAction *sidebarAction')) {
    $sidebarMenu = '    QAction *sidebarAction = menu->addAction(QStringLiteral("Sidebar (Ctrl+Shift+S)"));' +
        [Environment]::NewLine + '    connect(sidebarAction, &QAction::triggered, this, &BrowserWindow::toggleSidebar);'
    $cpp = $cpp.Replace($menuAnchor, $menuAnchor + [Environment]::NewLine + $sidebarMenu)
}
if (-not $cpp.Contains('QAction *devToolsAction')) {
    if (-not $cpp.Contains($menuAnchor)) { throw 'Developer tools menu insertion point missing.' }
    $cpp = $cpp.Replace(
        $menuAnchor,
        $menuAnchor + [Environment]::NewLine +
        '    QAction *devToolsAction = menu->addAction(QStringLiteral("Developer tools (F12)"));' + [Environment]::NewLine +
        '    connect(devToolsAction, &QAction::triggered, this, &BrowserWindow::toggleDeveloperTools);'
    )
}

$createTabAnchor = '    const int index = m_tabBar->addTab(QStringLiteral("New Tab"));'
if (-not $cpp.Contains('QVariantMap initialTabData;')) {
    if (-not $cpp.Contains($createTabAnchor)) { throw 'New tab metadata insertion point missing.' }
    $cpp = $cpp.Replace(
        $createTabAnchor,
        $createTabAnchor + [Environment]::NewLine +
        '    QVariantMap initialTabData;' + [Environment]::NewLine +
        '    initialTabData.insert(QStringLiteral("pinned"), false);' + [Environment]::NewLine +
        '    m_tabBar->setTabData(index, initialTabData);'
    )
}

$closeAnchor = @'
    if (index < 0 || index >= m_pages->count())
        return;

    QWidget *page = m_pages->widget(index);
'@
$closeReplacement = @'
    if (index < 0 || index >= m_pages->count())
        return;

    if (m_tabBar->tabData(index).toMap().value(QStringLiteral("pinned")).toBool()) {
        showStatus(QStringLiteral("Unpin this tab before closing it."));
        return;
    }

    QWidget *page = m_pages->widget(index);
'@
if (-not $cpp.Contains('Unpin this tab before closing it.')) {
    if (-not $cpp.Contains($closeAnchor)) { throw 'Pinned-tab close guard insertion point missing.' }
    $cpp = $cpp.Replace($closeAnchor, $closeReplacement)
}

$titleAnchor = @'
    const QString safeTitle = title.trimmed().isEmpty() ? QStringLiteral("New Tab") : title.trimmed();
    m_tabBar->setTabText(index, safeTitle.left(24));
'@
$titleReplacement = @'
    QString safeTitle = title.trimmed().isEmpty() ? QStringLiteral("New Tab") : title.trimmed();
    const bool pinned = m_tabBar->tabData(index).toMap().value(QStringLiteral("pinned")).toBool();
    if (pinned)
        safeTitle.prepend(QStringLiteral("◆ "));
    m_tabBar->setTabText(index, safeTitle.left(pinned ? 22 : 24));
'@
if (-not $cpp.Contains('const bool pinned = m_tabBar->tabData(index)')) {
    if (-not $cpp.Contains($titleAnchor)) { throw 'Pinned tab title insertion point missing.' }
    $cpp = $cpp.Replace($titleAnchor, $titleReplacement)
}

$bookmarkHistoryRefresh = @'
$saveBookmarksPattern = '(?s)(void BrowserWindow::saveBookmarks\(\)\s*\{.*?m_settings\.sync\(\);\s*)(\})'
if (-not [regex]::IsMatch($cpp, '(?s)void BrowserWindow::saveBookmarks\(\).*?refreshSidebar\(\);')) {
    if (-not [regex]::IsMatch($cpp, $saveBookmarksPattern)) { throw 'Could not find saveBookmarks() for sidebar refresh.' }
    $cpp = [regex]::Replace($cpp, $saveBookmarksPattern,
        '$1    refreshSidebar();' + [Environment]::NewLine + '$2', 1)
}
$saveHistoryPattern = '(?s)(void BrowserWindow::saveHistory\(\)\s*\{.*?m_settings\.sync\(\);\s*)(\})'
if (-not [regex]::IsMatch($cpp, '(?s)void BrowserWindow::saveHistory\(\).*?refreshSidebar\(\);')) {
    if (-not [regex]::IsMatch($cpp, $saveHistoryPattern)) { throw 'Could not find saveHistory() for sidebar refresh.' }
    $cpp = [regex]::Replace($cpp, $saveHistoryPattern,
        '$1    refreshSidebar();' + [Environment]::NewLine + '$2', 1)
}

'@

$targetAnchor = @'
        updateChrome();
        applyGamingMode();
    });
'@
$targetReplacement = @'
        updateChrome();
        if (m_devToolsDock && m_devToolsDock->isVisible() && m_devToolsView) {
            if (auto *activeView = currentWebView()) {
                activeView->page()->setDevToolsPage(m_devToolsView->page());
                m_devToolsView->page()->setInspectedPage(activeView->page());
            }
        }
        applyGamingMode();
    });
'@
if (-not $cpp.Contains('m_devToolsView->page()->setInspectedPage(activeView->page())')) {
    if (-not $cpp.Contains($targetAnchor)) { throw 'Developer tools tab-change insertion point missing.' }
    $cpp = $cpp.Replace($targetAnchor, $targetReplacement)
}

$method = @'


void BrowserWindow::toggleSidebar()
{
    if (!m_sidebarDock) {
        m_sidebarDock = new QDockWidget(QStringLiteral("ARGON Sidebar"), this);
        m_sidebarDock->setObjectName(QStringLiteral("argonSidebarDock"));
        m_sidebarDock->setAllowedAreas(Qt::LeftDockWidgetArea | Qt::RightDockWidgetArea);
        m_sidebarDock->setMinimumWidth(230);
        m_sidebarDock->setMaximumWidth(360);

        auto *container = new QWidget(m_sidebarDock);
        auto *layout = new QVBoxLayout(container);
        layout->setContentsMargins(10, 12, 10, 10);
        layout->setSpacing(10);

        auto *heading = new QLabel(QStringLiteral("WORKSPACE"), container);
        heading->setObjectName(QStringLiteral("dialogSection"));

        m_sidebarTabs = new QTabWidget(container);
        m_sidebarBookmarks = new QListWidget(m_sidebarTabs);
        m_sidebarHistory = new QListWidget(m_sidebarTabs);
        m_sidebarTabs->addTab(m_sidebarBookmarks, QStringLiteral("Bookmarks"));
        m_sidebarTabs->addTab(m_sidebarHistory, QStringLiteral("History"));

        layout->addWidget(heading);
        layout->addWidget(m_sidebarTabs, 1);
        m_sidebarDock->setWidget(container);
        addDockWidget(Qt::LeftDockWidgetArea, m_sidebarDock);

        connect(m_sidebarBookmarks, &QListWidget::itemDoubleClicked, this,
                [this](QListWidgetItem *item) {
            if (item)
                navigateTab(m_tabBar->currentIndex(), item->data(Qt::UserRole).toString());
        });
        connect(m_sidebarHistory, &QListWidget::itemDoubleClicked, this,
                [this](QListWidgetItem *item) {
            if (item)
                navigateTab(m_tabBar->currentIndex(), item->data(Qt::UserRole).toString());
        });
    }

    refreshSidebar();
    if (m_sidebarDock->isVisible()) {
        m_sidebarDock->hide();
    } else {
        m_sidebarDock->show();
        m_sidebarDock->raise();
    }
}

void BrowserWindow::refreshSidebar()
{
    if (m_sidebarBookmarks) {
        m_sidebarBookmarks->clear();
        for (const SavedPage &saved : m_bookmarks) {
            auto *item = new QListWidgetItem(
                QStringLiteral("%1\n%2").arg(saved.title, saved.url.host()),
                m_sidebarBookmarks);
            item->setData(Qt::UserRole, saved.url.toString());
        }
    }

    if (m_sidebarHistory) {
        m_sidebarHistory->clear();
        for (const SavedPage &saved : m_history) {
            auto *item = new QListWidgetItem(
                QStringLiteral("%1\n%2").arg(saved.title, saved.url.host()),
                m_sidebarHistory);
            item->setData(Qt::UserRole, saved.url.toString());
        }
    }
}

void BrowserWindow::toggleDeveloperTools()
{
    auto *view = currentWebView();
    if (!view) {
        showStatus(QStringLiteral("Open a website before using Developer Tools."));
        return;
    }

    if (m_devToolsDock && m_devToolsDock->isVisible()) {
        m_devToolsDock->hide();
        return;
    }

    if (!m_devToolsDock) {
        m_devToolsDock = new QDockWidget(QStringLiteral("ARGON Developer Tools"), this);
        m_devToolsDock->setObjectName(QStringLiteral("developerToolsDock"));
        m_devToolsDock->setAllowedAreas(Qt::BottomDockWidgetArea | Qt::RightDockWidgetArea);
        m_devToolsDock->setMinimumHeight(190);

        m_devToolsView = new QWebEngineView(m_devToolsDock);
        auto *devToolsPage = new QWebEnginePage(m_profile, m_devToolsView);
        m_devToolsView->setPage(devToolsPage);
        m_devToolsDock->setWidget(m_devToolsView);
        addDockWidget(Qt::BottomDockWidgetArea, m_devToolsDock);
    }

    view->page()->setDevToolsPage(m_devToolsView->page());
    m_devToolsView->page()->setInspectedPage(view->page());
    m_devToolsDock->show();
    m_devToolsDock->raise();
}

'@
if (-not $cpp.Contains('void BrowserWindow::toggleDeveloperTools()')) {
    $methodAnchor = 'void BrowserWindow::installShortcuts()'
    if (-not $cpp.Contains($methodAnchor)) { throw 'Developer tools method insertion point missing.' }
    $cpp = $cpp.Replace($methodAnchor, $method + $methodAnchor)
}

$shortcutAnchor = '    addShortcut(QStringLiteral("F5"), [this]() { if (auto *view = currentWebView()) view->reload(); });'
$shortcutReplacement = @'
    addShortcut(QStringLiteral("F12"), [this]() { toggleDeveloperTools(); });
    addShortcut(QStringLiteral("Ctrl+Shift+I"), [this]() { toggleDeveloperTools(); });
    addShortcut(QStringLiteral("Ctrl+K"), [this]() { m_addressBar->setFocus(); m_addressBar->selectAll(); });
    addShortcut(QStringLiteral("F5"), [this]() { if (auto *view = currentWebView()) view->reload(); });
'@
if (-not $cpp.Contains('addShortcut(QStringLiteral("F12")')) {
    if (-not $cpp.Contains($shortcutAnchor)) { throw 'Developer tools shortcut insertion point missing.' }
    $cpp = $cpp.Replace($shortcutAnchor, $shortcutReplacement.TrimEnd())
}
if (-not $cpp.Contains('addShortcut(QStringLiteral("Ctrl+Shift+S")')) {
    $cpp = $cpp.Replace('    addShortcut(QStringLiteral("F12"), [this]() { toggleDeveloperTools(); });',
        '    addShortcut(QStringLiteral("F12"), [this]() { toggleDeveloperTools(); });' +
        [Environment]::NewLine + '    addShortcut(QStringLiteral("Ctrl+Shift+S"), [this]() { toggleSidebar(); });')
}


$saveBookmarksPattern = '(?s)(void BrowserWindow::saveBookmarks\(\)\s*\{.*?m_settings\.sync\(\);\s*)(\})'
if ($cpp -notmatch '(?s)void BrowserWindow::saveBookmarks\(\).*?refreshSidebar\(\);') {
    if (-not [regex]::IsMatch($cpp, $saveBookmarksPattern)) { throw 'Could not find saveBookmarks() for sidebar refresh.' }
    $cpp = [regex]::Replace($cpp, $saveBookmarksPattern, '$1    refreshSidebar();' + [Environment]::NewLine + '$2', 1)
}
$saveHistoryPattern = '(?s)(void BrowserWindow::saveHistory\(\)\s*\{.*?m_settings\.sync\(\);\s*)(\})'
if ($cpp -notmatch '(?s)void BrowserWindow::saveHistory\(\).*?refreshSidebar\(\);') {
    if (-not [regex]::IsMatch($cpp, $saveHistoryPattern)) { throw 'Could not find saveHistory() for sidebar refresh.' }
    $cpp = [regex]::Replace($cpp, $saveHistoryPattern, '$1    refreshSidebar();' + [Environment]::NewLine + '$2', 1)
}

[IO.File]::WriteAllText($cppPath, $cpp, [Text.UTF8Encoding]::new($false))
Write-Host 'Added native Chromium DevTools, tab pinning, and tab groups.'
