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
                           const QUrl &url,
                           const std::function<void(const QUrl &)> &onClick,
                           QWidget *parent)
{
    auto *button = new QPushButton(parent);
    button->setObjectName(QStringLiteral("quickLink"));
    button->setCursor(Qt::PointingHandCursor);
    button->setFixedSize(112, 104);

    auto *layout = new QVBoxLayout(button);
    layout->setContentsMargins(7, 11, 7, 9);
    layout->setSpacing(8);

    auto *badge = new QLabel(monogram, button);
    badge->setObjectName(QStringLiteral("quickLinkBadge"));
    badge->setAlignment(Qt::AlignCenter);
    badge->setFixedSize(44, 44);

    auto *label = new QLabel(name, button);
    label->setObjectName(QStringLiteral("quickLinkLabel"));
    label->setAlignment(Qt::AlignCenter);

    layout->addWidget(badge, 0, Qt::AlignHCenter);
    layout->addWidget(label, 0, Qt::AlignHCenter);

    QObject::connect(button, &QPushButton::clicked, button, [url, onClick]() {
        onClick(url);
    });
    return button;
}
}

HomePage::HomePage(QWidget *parent)
    : QWidget(parent)
{
    setObjectName(QStringLiteral("homePage"));
    setAttribute(Qt::WA_StyledBackground, true);

    auto *outer = new QVBoxLayout(this);
    outer->setContentsMargins(32, 26, 32, 26);
    outer->setSpacing(0);
    outer->addStretch(1);

    auto *content = new QWidget(this);
    content->setObjectName(QStringLiteral("homeContent"));
    content->setMaximumWidth(880);

    auto *contentLayout = new QVBoxLayout(content);
    contentLayout->setContentsMargins(0, 0, 0, 0);
    contentLayout->setSpacing(0);

    auto *brandRow = new QHBoxLayout;
    brandRow->setSpacing(12);

    auto *mark = new QLabel(QStringLiteral("A"), content);
    mark->setObjectName(QStringLiteral("heroMark"));
    mark->setAlignment(Qt::AlignCenter);
    mark->setFixedSize(48, 48);

    auto *brandStack = new QVBoxLayout;
    brandStack->setSpacing(1);

    auto *brand = new QLabel(QStringLiteral("ARGON"), content);
    brand->setObjectName(QStringLiteral("heroBrand"));

    auto *brandSub = new QLabel(QStringLiteral("DESKTOP BROWSER"), content);
    brandSub->setObjectName(QStringLiteral("heroBrandSub"));

    brandStack->addWidget(brand);
    brandStack->addWidget(brandSub);

    brandRow->addStretch(1);
    brandRow->addWidget(mark);
    brandRow->addLayout(brandStack);
    brandRow->addStretch(1);

    auto *headline = new QLabel(QStringLiteral("A clearer way to browse."), content);
    headline->setObjectName(QStringLiteral("heroHeadline"));
    headline->setAlignment(Qt::AlignCenter);

    auto *subheadline = new QLabel(
        QStringLiteral("Search Google or enter a website to get started."), content);
    subheadline->setObjectName(QStringLiteral("heroSubheadline"));
    subheadline->setAlignment(Qt::AlignCenter);

    auto *searchBox = new QFrame(content);
    searchBox->setObjectName(QStringLiteral("homeSearchBox"));
    searchBox->setMaximumWidth(700);

    auto *searchLayout = new QHBoxLayout(searchBox);
    searchLayout->setContentsMargins(18, 7, 8, 7);
    searchLayout->setSpacing(10);

    auto *searchGlyph = new QLabel(QStringLiteral("⌕"), searchBox);
    searchGlyph->setObjectName(QStringLiteral("searchGlyph"));
    searchGlyph->setAlignment(Qt::AlignCenter);
    searchGlyph->setFixedWidth(27);

    m_searchField = new QLineEdit(searchBox);
    m_searchField->setObjectName(QStringLiteral("homeSearchField"));
    m_searchField->setPlaceholderText(QStringLiteral("Search Google or enter a website…"));
    m_searchField->setClearButtonEnabled(true);

    auto *searchButton = new QPushButton(QStringLiteral("Search"), searchBox);
    searchButton->setObjectName(QStringLiteral("homeSearchButton"));
    searchButton->setCursor(Qt::PointingHandCursor);
    searchButton->setMinimumWidth(92);
    searchButton->setMinimumHeight(43);

    searchLayout->addWidget(searchGlyph);
    searchLayout->addWidget(m_searchField, 1);
    searchLayout->addWidget(searchButton);

    auto *searchCenter = new QHBoxLayout;
    searchCenter->addStretch(1);
    searchCenter->addWidget(searchBox);
    searchCenter->addStretch(1);

    auto *quickTitle = new QLabel(QStringLiteral("FAVORITES"), content);
    quickTitle->setObjectName(QStringLiteral("sectionEyebrow"));
    quickTitle->setAlignment(Qt::AlignCenter);

    auto *quickLinks = new QHBoxLayout;
    quickLinks->setSpacing(9);
    quickLinks->addStretch(1);

    quickLinks->addWidget(makeQuickLink(
        QStringLiteral("G"), QStringLiteral("Google"),
        QUrl(QStringLiteral("https://www.google.com")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    quickLinks->addWidget(makeQuickLink(
        QStringLiteral("▶"), QStringLiteral("YouTube"),
        QUrl(QStringLiteral("https://www.youtube.com")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    quickLinks->addWidget(makeQuickLink(
        QStringLiteral("T"), QStringLiteral("Twitch"),
        QUrl(QStringLiteral("https://www.twitch.tv")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    quickLinks->addWidget(makeQuickLink(
        QStringLiteral("GH"), QStringLiteral("GitHub"),
        QUrl(QStringLiteral("https://github.com")),
        [this](const QUrl &url) { emit shortcutRequested(url); }, content));

    quickLinks->addStretch(1);

    auto *footer = new QLabel(QStringLiteral("ARGON  ·  YOUR WEB, YOUR WAY"), content);
    footer->setObjectName(QStringLiteral("homeFooter"));
    footer->setAlignment(Qt::AlignCenter);

    contentLayout->addLayout(brandRow);
    contentLayout->addSpacing(36);
    contentLayout->addWidget(headline);
    contentLayout->addSpacing(8);
    contentLayout->addWidget(subheadline);
    contentLayout->addSpacing(27);
    contentLayout->addLayout(searchCenter);
    contentLayout->addSpacing(37);
    contentLayout->addWidget(quickTitle);
    contentLayout->addSpacing(12);
    contentLayout->addLayout(quickLinks);
    contentLayout->addSpacing(35);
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
