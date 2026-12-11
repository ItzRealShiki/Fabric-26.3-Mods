#include "HomePage.h"

#include <QFrame>
#include <QHBoxLayout>
#include <QLabel>
#include <QLineEdit>
#include <QPushButton>
#include <QVBoxLayout>

#include <functional>

namespace
{
QPushButton *makeQuickLink(const QString &monogram,
                           const QString &name,
                           const QString &description,
                           const QUrl &url,
                           const std::function<void(const QUrl &)> &onClick,
                           QWidget *parent)
{
    auto *button = new QPushButton(parent);
    button->setObjectName(QStringLiteral("quickLink"));
    button->setCursor(Qt::PointingHandCursor);
    button->setFixedSize(152, 116);
    button->setToolTip(url.toString());

    auto *layout = new QVBoxLayout(button);
    layout->setContentsMargins(10, 12, 10, 10);
    layout->setSpacing(7);

    auto *badge = new QLabel(monogram, button);
    badge->setObjectName(QStringLiteral("quickLinkBadge"));
    badge->setAlignment(Qt::AlignCenter);
    badge->setFixedSize(42, 42);

    auto *label = new QLabel(name, button);
    label->setObjectName(QStringLiteral("quickLinkLabel"));
    label->setAlignment(Qt::AlignCenter);

    auto *subtitle = new QLabel(description, button);
    subtitle->setObjectName(QStringLiteral("quickLinkDescription"));
    subtitle->setAlignment(Qt::AlignCenter);
    subtitle->setWordWrap(true);

    layout->addWidget(badge, 0, Qt::AlignHCenter);
    layout->addWidget(label, 0, Qt::AlignHCenter);
    layout->addWidget(subtitle, 1, Qt::AlignHCenter);

    QObject::connect(button, &QPushButton::clicked, button, [url, onClick]() {
        onClick(url);
    });
    return button;
}

QLabel *makeSectionTitle(const QString &title,
                         const QString &subtitle,
                         QWidget *parent)
{
    auto *container = new QWidget(parent);
    auto *layout = new QVBoxLayout(container);
    layout->setContentsMargins(0, 0, 0, 0);
    layout->setSpacing(3);

    auto *heading = new QLabel(title, container);
    heading->setObjectName(QStringLiteral("sectionEyebrow"));

    auto *description = new QLabel(subtitle, container);
    description->setObjectName(QStringLiteral("sectionDescription"));

    layout->addWidget(heading);
    layout->addWidget(description);
    return heading;
}
}

HomePage::HomePage(QWidget *parent)
    : QWidget(parent)
{
    setObjectName(QStringLiteral("homePage"));
    setAttribute(Qt::WA_StyledBackground, true);

    auto *outer = new QVBoxLayout(this);
    outer->setContentsMargins(30, 22, 30, 20);
    outer->setSpacing(0);
    outer->addStretch(1);

    auto *content = new QWidget(this);
    content->setObjectName(QStringLiteral("homeContent"));
    content->setMaximumWidth(980);

    auto *contentLayout = new QVBoxLayout(content);
    contentLayout->setContentsMargins(0, 0, 0, 0);
    contentLayout->setSpacing(0);

    auto *brandRow = new QHBoxLayout;
    brandRow->setSpacing(11);

    auto *mark = new QLabel(QStringLiteral("A"), content);
    mark->setObjectName(QStringLiteral("heroMark"));
    mark->setAlignment(Qt::AlignCenter);
    mark->setFixedSize(44, 44);

    auto *brandStack = new QVBoxLayout;
    brandStack->setSpacing(1);

    auto *brand = new QLabel(QStringLiteral("ARGON"), content);
    brand->setObjectName(QStringLiteral("heroBrand"));

    auto *brandSub = new QLabel(QStringLiteral("GAMING  /  DEVELOPMENT"), content);
    brandSub->setObjectName(QStringLiteral("heroBrandSub"));

    brandStack->addWidget(brand);
    brandStack->addWidget(brandSub);

    brandRow->addStretch(1);
    brandRow->addWidget(mark);
    brandRow->addLayout(brandStack);
    brandRow->addStretch(1);

    auto *headline = new QLabel(QStringLiteral("Dein Workspace. Dein Flow."), content);
    headline->setObjectName(QStringLiteral("heroHeadline"));
    headline->setAlignment(Qt::AlignCenter);

    auto *subheadline = new QLabel(
        QStringLiteral("Schneller Zugriff auf deine Gaming- und Entwickler-Tools."),
        content);
    subheadline->setObjectName(QStringLiteral("heroSubheadline"));
    subheadline->setAlignment(Qt::AlignCenter);

    auto *searchBox = new QFrame(content);
    searchBox->setObjectName(QStringLiteral("homeSearchBox"));
    searchBox->setMaximumWidth(720);

    auto *searchLayout = new QHBoxLayout(searchBox);
    searchLayout->setContentsMargins(17, 7, 8, 7);
    searchLayout->setSpacing(10);

    auto *searchGlyph = new QLabel(QStringLiteral("⌕"), searchBox);
    searchGlyph->setObjectName(QStringLiteral("searchGlyph"));
    searchGlyph->setAlignment(Qt::AlignCenter);
    searchGlyph->setFixedWidth(27);

    m_searchField = new QLineEdit(searchBox);
    m_searchField->setObjectName(QStringLiteral("homeSearchField"));
    m_searchField->setPlaceholderText(
        QStringLiteral("Google durchsuchen oder Webadresse eingeben …"));
    m_searchField->setClearButtonEnabled(true);

    auto *searchButton = new QPushButton(QStringLiteral("Suchen"), searchBox);
    searchButton->setObjectName(QStringLiteral("homeSearchButton"));
    searchButton->setCursor(Qt::PointingHandCursor);
    searchButton->setMinimumWidth(94);
    searchButton->setMinimumHeight(42);

    searchLayout->addWidget(searchGlyph);
    searchLayout->addWidget(m_searchField, 1);
    searchLayout->addWidget(searchButton);

    auto *searchCenter = new QHBoxLayout;
    searchCenter->addStretch(1);
    searchCenter->addWidget(searchBox);
    searchCenter->addStretch(1);

    auto *gamingTitle = new QLabel(QStringLiteral("GAMING"), content);
    gamingTitle->setObjectName(QStringLiteral("sectionEyebrow"));
    auto *gamingDescription = new QLabel(
        QStringLiteral("Games, Community und Streams"), content);
    gamingDescription->setObjectName(QStringLiteral("sectionDescription"));

    auto *gamingHeader = new QVBoxLayout;
    gamingHeader->setSpacing(3);
    gamingHeader->addWidget(gamingTitle);
    gamingHeader->addWidget(gamingDescription);

    auto *gamingLinks = new QHBoxLayout;
    gamingLinks->setSpacing(10);
    gamingLinks->addStretch(1);

    gamingLinks->addWidget(makeQuickLink(
        QStringLiteral("MC"), QStringLiteral("Minecraft"),
        QStringLiteral("Official game site"),
        QUrl(QStringLiteral("https://www.minecraft.net/")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    gamingLinks->addWidget(makeQuickLink(
        QStringLiteral("S"), QStringLiteral("Steam"),
        QStringLiteral("Games and library"),
        QUrl(QStringLiteral("https://store.steampowered.com/")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    gamingLinks->addWidget(makeQuickLink(
        QStringLiteral("D"), QStringLiteral("Discord"),
        QStringLiteral("Communities and chat"),
        QUrl(QStringLiteral("https://discord.com/app")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    gamingLinks->addWidget(makeQuickLink(
        QStringLiteral("T"), QStringLiteral("Twitch"),
        QStringLiteral("Live streams"),
        QUrl(QStringLiteral("https://www.twitch.tv/")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    gamingLinks->addStretch(1);

    auto *devTitle = new QLabel(QStringLiteral("DEVELOPMENT"), content);
    devTitle->setObjectName(QStringLiteral("sectionEyebrow"));
    auto *devDescription = new QLabel(
        QStringLiteral("Code, Dokumentation und Entwickler-Tools"), content);
    devDescription->setObjectName(QStringLiteral("sectionDescription"));

    auto *devHeader = new QVBoxLayout;
    devHeader->setSpacing(3);
    devHeader->addWidget(devTitle);
    devHeader->addWidget(devDescription);

    auto *devLinks = new QHBoxLayout;
    devLinks->setSpacing(9);
    devLinks->addStretch(1);

    devLinks->addWidget(makeQuickLink(
        QStringLiteral("GH"), QStringLiteral("GitHub"),
        QStringLiteral("Repositories and Actions"),
        QUrl(QStringLiteral("https://github.com/")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    devLinks->addWidget(makeQuickLink(
        QStringLiteral("</>"), QStringLiteral("C++ Reference"),
        QStringLiteral("Language documentation"),
        QUrl(QStringLiteral("https://en.cppreference.com/")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    devLinks->addWidget(makeQuickLink(
        QStringLiteral("Qt"), QStringLiteral("Qt Docs"),
        QStringLiteral("C++ and WebEngine"),
        QUrl(QStringLiteral("https://doc.qt.io/")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    devLinks->addWidget(makeQuickLink(
        QStringLiteral("MDN"), QStringLiteral("MDN"),
        QStringLiteral("Web development"),
        QUrl(QStringLiteral("https://developer.mozilla.org/")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    devLinks->addWidget(makeQuickLink(
        QStringLiteral("CMake"), QStringLiteral("CMake"),
        QStringLiteral("Build system docs"),
        QUrl(QStringLiteral("https://cmake.org/cmake/help/latest/")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    devLinks->addStretch(1);

    auto *footer = new QLabel(
        QStringLiteral("GAMING  ·  CODE  ·  PERFORMANCE  ·  PRIVACY"),
        content);
    footer->setObjectName(QStringLiteral("homeFooter"));
    footer->setAlignment(Qt::AlignCenter);

    contentLayout->addLayout(brandRow);
    contentLayout->addSpacing(20);
    contentLayout->addWidget(headline);
    contentLayout->addSpacing(6);
    contentLayout->addWidget(subheadline);
    contentLayout->addSpacing(22);
    contentLayout->addLayout(searchCenter);
    contentLayout->addSpacing(27);
    contentLayout->addLayout(gamingHeader);
    contentLayout->addSpacing(10);
    contentLayout->addLayout(gamingLinks);
    contentLayout->addSpacing(21);
    contentLayout->addLayout(devHeader);
    contentLayout->addSpacing(10);
    contentLayout->addLayout(devLinks);
    contentLayout->addSpacing(22);
    contentLayout->addWidget(footer);

    outer->addWidget(content, 0, Qt::AlignHCenter);
    outer->addStretch(1);

    connect(m_searchField, &QLineEdit::returnPressed, this, [this]() {
        emit searchRequested(m_searchField->text());
    });
    connect(searchButton, &QPushButton::clicked, this, [this]() {
        emit searchRequested(m_searchField->text());
    });
}
