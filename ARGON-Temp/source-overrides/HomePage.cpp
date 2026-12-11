#include "HomePage.h"

#include <QColor>
#include <QFont>
#include <QFrame>
#include <QGridLayout>
#include <QHBoxLayout>
#include <QIcon>
#include <QLabel>
#include <QLinearGradient>
#include <QLineEdit>
#include <QPainter>
#include <QPainterPath>
#include <QPixmap>
#include <QPolygonF>
#include <QPushButton>
#include <QSizePolicy>
#include <QVBoxLayout>

#include <functional>

namespace
{
QPixmap makeAppIcon(const QString &appId)
{
    QPixmap pixmap(72, 72);
    pixmap.fill(Qt::transparent);

    QPainter painter(&pixmap);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setRenderHint(QPainter::SmoothPixmapTransform);

    QColor top;
    QColor bottom;
    if (appId == QStringLiteral("minecraft")) {
        top = QColor(QStringLiteral("#69b943"));
        bottom = QColor(QStringLiteral("#397c36"));
    } else if (appId == QStringLiteral("steam")) {
        top = QColor(QStringLiteral("#2876b9"));
        bottom = QColor(QStringLiteral("#123451"));
    } else if (appId == QStringLiteral("discord")) {
        top = QColor(QStringLiteral("#7b83f7"));
        bottom = QColor(QStringLiteral("#5865f2"));
    } else if (appId == QStringLiteral("twitch")) {
        top = QColor(QStringLiteral("#a970ff"));
        bottom = QColor(QStringLiteral("#6441a5"));
    } else if (appId == QStringLiteral("github")) {
        top = QColor(QStringLiteral("#484454"));
        bottom = QColor(QStringLiteral("#24212d"));
    } else if (appId == QStringLiteral("cpp")) {
        top = QColor(QStringLiteral("#4c9bd7"));
        bottom = QColor(QStringLiteral("#17649d"));
    } else if (appId == QStringLiteral("qt")) {
        top = QColor(QStringLiteral("#48b879"));
        bottom = QColor(QStringLiteral("#187c4c"));
    } else if (appId == QStringLiteral("roblox")) {
        top = QColor(QStringLiteral("#34323d"));
        bottom = QColor(QStringLiteral("#111015"));
    } else if (appId == QStringLiteral("youtube")) {
        top = QColor(QStringLiteral("#ff5c65"));
        bottom = QColor(QStringLiteral("#d51e35"));
    } else if (appId == QStringLiteral("tiktok")) {
        top = QColor(QStringLiteral("#282632"));
        bottom = QColor(QStringLiteral("#111017"));
    } else if (appId == QStringLiteral("reddit")) {
        top = QColor(QStringLiteral("#ff884d"));
        bottom = QColor(QStringLiteral("#e34b20"));
    } else if (appId == QStringLiteral("instagram")) {
        top = QColor(QStringLiteral("#f7a04d"));
        bottom = QColor(QStringLiteral("#9c3ed0"));
    } else {
        top = QColor(QStringLiteral("#4848a9"));
        bottom = QColor(QStringLiteral("#29286f"));
    }

    QLinearGradient background(0, 0, 72, 72);
    background.setColorAt(0, top);
    background.setColorAt(1, bottom);
    painter.setPen(Qt::NoPen);
    painter.setBrush(background);
    painter.drawRoundedRect(QRectF(1, 1, 70, 70), 19, 19);

    const QColor white(QStringLiteral("#ffffff"));

    if (appId == QStringLiteral("minecraft")) {
        painter.setBrush(QColor(QStringLiteral("#83d65a")));
        painter.drawPolygon(QPolygonF{QPointF(14, 26), QPointF(36, 14),
                                      QPointF(58, 26), QPointF(36, 39)});
        painter.setBrush(QColor(QStringLiteral("#95633d")));
        painter.drawPolygon(QPolygonF{QPointF(14, 26), QPointF(36, 39),
                                      QPointF(36, 62), QPointF(14, 49)});
        painter.setBrush(QColor(QStringLiteral("#70452f")));
        painter.drawPolygon(QPolygonF{QPointF(36, 39), QPointF(58, 26),
                                      QPointF(58, 49), QPointF(36, 62)});
        painter.setBrush(QColor(QStringLiteral("#a7e27b")));
        painter.drawRect(QRectF(25, 25, 6, 5));
        painter.drawRect(QRectF(43, 29, 6, 5));
    } else if (appId == QStringLiteral("steam")) {
        painter.setPen(QPen(white, 5, Qt::SolidLine, Qt::RoundCap));
        painter.drawLine(QPointF(22, 43), QPointF(39, 51));
        painter.setPen(QPen(white, 4));
        painter.setBrush(Qt::NoBrush);
        painter.drawEllipse(QRectF(35, 33, 22, 22));
        painter.setBrush(white);
        painter.setPen(Qt::NoPen);
        painter.drawEllipse(QRectF(42, 40, 8, 8));
        painter.setBrush(QColor(QStringLiteral("#b8dcf5")));
        painter.drawEllipse(QRectF(14, 36, 15, 15));
        painter.setBrush(QColor(QStringLiteral("#2876b9")));
        painter.drawEllipse(QRectF(18, 40, 7, 7));
    } else if (appId == QStringLiteral("discord")) {
        QPainterPath gamepad;
        gamepad.moveTo(18, 25);
        gamepad.quadTo(36, 15, 54, 25);
        gamepad.quadTo(61, 38, 57, 48);
        gamepad.quadTo(53, 56, 47, 49);
        gamepad.lineTo(25, 49);
        gamepad.quadTo(18, 57, 13, 48);
        gamepad.quadTo(9, 36, 18, 25);
        painter.setPen(Qt::NoPen);
        painter.setBrush(white);
        painter.drawPath(gamepad);
        painter.setBrush(QColor(QStringLiteral("#5865f2")));
        painter.drawRoundedRect(QRectF(19, 33, 15, 4), 2, 2);
        painter.drawRoundedRect(QRectF(24.5, 28, 4, 14), 2, 2);
        painter.drawEllipse(QRectF(41, 31, 5, 5));
        painter.drawEllipse(QRectF(48, 37, 5, 5));
    } else if (appId == QStringLiteral("twitch")) {
        QPolygonF bubble{QPointF(16, 16), QPointF(58, 16), QPointF(58, 45),
                         QPointF(43, 45), QPointF(33, 55), QPointF(33, 45),
                         QPointF(16, 45)};
        painter.setBrush(white);
        painter.drawPolygon(bubble);
        painter.setBrush(QColor(QStringLiteral("#7650bb")));
        painter.drawRoundedRect(QRectF(27, 24, 5, 15), 1, 1);
        painter.drawRoundedRect(QRectF(41, 24, 5, 15), 1, 1);
    } else if (appId == QStringLiteral("github")) {
        painter.setPen(Qt::NoPen);
        painter.setBrush(white);
        painter.drawEllipse(QRectF(17, 19, 38, 38));
        painter.drawPolygon(QPolygonF{QPointF(20, 27), QPointF(22, 13),
                                      QPointF(34, 22)});
        painter.drawPolygon(QPolygonF{QPointF(52, 27), QPointF(50, 13),
                                      QPointF(38, 22)});
        painter.setBrush(QColor(QStringLiteral("#484454")));
        painter.drawEllipse(QRectF(26, 32, 5, 6));
        painter.drawEllipse(QRectF(41, 32, 5, 6));
        painter.setBrush(white);
        painter.drawRoundedRect(QRectF(29, 44, 14, 11), 5, 5);
    } else if (appId == QStringLiteral("roblox")) {
        painter.save();
        painter.translate(36, 36);
        painter.rotate(30);
        painter.setBrush(white);
        painter.drawRoundedRect(QRectF(-18, -18, 36, 36), 2, 2);
        painter.setBrush(QColor(QStringLiteral("#292631")));
        painter.drawRoundedRect(QRectF(-6, -6, 12, 12), 1, 1);
        painter.restore();
    } else if (appId == QStringLiteral("youtube")) {
        painter.setBrush(white);
        painter.drawRoundedRect(QRectF(13, 21, 46, 30), 10, 10);
        painter.setBrush(QColor(QStringLiteral("#e43d4d")));
        painter.drawPolygon(QPolygonF{QPointF(31, 28), QPointF(31, 44), QPointF(45, 36)});
    } else if (appId == QStringLiteral("tiktok")) {
        QFont noteFont(QStringLiteral("Segoe UI Symbol"), 39, QFont::Bold);
        painter.setFont(noteFont);
        painter.setPen(QColor(QStringLiteral("#25f4ee")));
        painter.drawText(QRectF(15, 11, 48, 52), Qt::AlignCenter, QStringLiteral("♪"));
        painter.setPen(QColor(QStringLiteral("#fe2c55")));
        painter.drawText(QRectF(18, 11, 48, 52), Qt::AlignCenter, QStringLiteral("♪"));
        painter.setPen(white);
        painter.drawText(QRectF(16, 10, 48, 52), Qt::AlignCenter, QStringLiteral("♪"));
    } else if (appId == QStringLiteral("reddit")) {
        painter.setPen(QPen(white, 4, Qt::SolidLine, Qt::RoundCap));
        painter.drawLine(QPointF(36, 20), QPointF(42, 13));
        painter.drawEllipse(QRectF(40, 10, 7, 7));
        painter.setPen(Qt::NoPen);
        painter.setBrush(white);
        painter.drawEllipse(QRectF(14, 24, 44, 34));
        painter.setBrush(QColor(QStringLiteral("#ef5a2f")));
        painter.drawEllipse(QRectF(25, 36, 6, 7));
        painter.drawEllipse(QRectF(42, 36, 6, 7));
        painter.setPen(QPen(QColor(QStringLiteral("#ef5a2f")), 2, Qt::SolidLine, Qt::RoundCap));
        painter.drawArc(QRectF(27, 39, 18, 10), 205 * 16, 130 * 16);
    } else if (appId == QStringLiteral("instagram")) {
        painter.setBrush(Qt::NoBrush);
        painter.setPen(QPen(white, 4));
        painter.drawRoundedRect(QRectF(17, 17, 38, 38), 11, 11);
        painter.drawEllipse(QRectF(27, 27, 18, 18));
        painter.setBrush(white);
        painter.setPen(Qt::NoPen);
        painter.drawEllipse(QRectF(44, 22, 5, 5));
    } else {
        QString glyph;
        int pointSize = 19;
        if (appId == QStringLiteral("cpp")) {
            glyph = QStringLiteral("C++");
            pointSize = 18;
        } else if (appId == QStringLiteral("qt")) {
            glyph = QStringLiteral("Qt");
            pointSize = 26;
        } else if (appId == QStringLiteral("mdn")) {
            glyph = QStringLiteral("MDN");
            pointSize = 17;
        } else {
            glyph = QStringLiteral("cm");
            pointSize = 25;
        }
        QFont font(QStringLiteral("Segoe UI"), pointSize, QFont::Bold);
        painter.setFont(font);
        painter.setPen(white);
        painter.drawText(QRectF(4, 4, 64, 64), Qt::AlignCenter, glyph);
    }

    painter.end();
    return pixmap;
}

QPushButton *makeShortcut(const QString &appId,
                          const QString &name,
                          const QUrl &url,
                          const std::function<void(const QUrl &)> &onClick,
                          QWidget *parent)
{
    auto *button = new QPushButton(parent);
    button->setObjectName(QStringLiteral("shortcutTile"));
    button->setCursor(Qt::PointingHandCursor);
    button->setFixedSize(116, 112);
    button->setToolTip(QStringLiteral("%1 öffnen").arg(name));

    auto *layout = new QVBoxLayout(button);
    layout->setContentsMargins(8, 9, 8, 7);
    layout->setSpacing(7);

    auto *icon = new QLabel(button);
    icon->setObjectName(QStringLiteral("shortcutIcon"));
    icon->setAlignment(Qt::AlignCenter);
    icon->setFixedSize(60, 60);
    icon->setPixmap(makeAppIcon(appId).scaled(60, 60, Qt::KeepAspectRatio,
                                               Qt::SmoothTransformation));

    auto *label = new QLabel(name, button);
    label->setObjectName(QStringLiteral("shortcutName"));
    label->setAlignment(Qt::AlignCenter);
    label->setSizePolicy(QSizePolicy::Preferred, QSizePolicy::Fixed);

    layout->addWidget(icon, 0, Qt::AlignHCenter);
    layout->addWidget(label, 0, Qt::AlignHCenter);

    QObject::connect(button, &QPushButton::clicked, button, [url, onClick]() {
        onClick(url);
    });
    return button;
}

QWidget *makeShortcutSection(const QString &title,
                             const QList<QPair<QString, QString>> &apps,
                             const QList<QUrl> &urls,
                             const std::function<void(const QUrl &)> &onClick,
                             QWidget *parent)
{
    auto *section = new QWidget(parent);
    section->setObjectName(QStringLiteral("shortcutSection"));

    auto *layout = new QVBoxLayout(section);
    layout->setContentsMargins(0, 0, 0, 0);
    layout->setSpacing(10);

    auto *heading = new QLabel(title, section);
    heading->setObjectName(QStringLiteral("shortcutSectionTitle"));
    layout->addWidget(heading);

    auto *gridHost = new QWidget(section);
    auto *grid = new QGridLayout(gridHost);
    grid->setContentsMargins(0, 0, 0, 0);
    grid->setHorizontalSpacing(12);
    grid->setVerticalSpacing(8);

    for (qsizetype i = 0; i < apps.size() && i < urls.size(); ++i) {
        const auto &app = apps.at(i);
        grid->addWidget(makeShortcut(app.first, app.second, urls.at(i), onClick, gridHost),
                        0, static_cast<int>(i), Qt::AlignCenter);
    }

    layout->addWidget(gridHost, 0, Qt::AlignHCenter);
    return section;
}
}

HomePage::HomePage(QWidget *parent)
    : QWidget(parent)
{
    setObjectName(QStringLiteral("homePage"));
    setAttribute(Qt::WA_StyledBackground, true);

    setStyleSheet(QString::fromUtf8(R"QSS(
        QWidget#homePage {
            background: qlineargradient(x1:0, y1:0, x2:0, y2:1,
                stop:0 #100e17, stop:0.55 #13101d, stop:1 #100e17);
        }
        QWidget#homeContent { background: transparent; }
        QLabel#heroMark {
            color: #ffffff;
            background: qlineargradient(x1:0, y1:0, x2:1, y2:1,
                stop:0 #a88aff, stop:1 #6547b4);
            border: 1px solid #bca8ff;
            border-radius: 17px;
            font-size: 25px;
            font-weight: 900;
        }
        QLabel#heroBrand {
            color: #fbf9ff;
            font-size: 23px;
            font-weight: 850;
            letter-spacing: 2px;
        }
        QLabel#heroBrandSub {
            color: #8f879f;
            font-size: 8px;
            font-weight: 800;
            letter-spacing: 2px;
        }
        QLabel#heroSubheadline { color: #aaa2b7; font-size: 12px; }
        QFrame#homeSearchBox {
            background: #1d1927;
            border: 1px solid #383047;
            border-radius: 31px;
        }
        QFrame#homeSearchBox:hover { border-color: #675384; }
        QLabel#searchGlyph { color: #c4b1f4; font-size: 27px; }
        QLineEdit#homeSearchField {
            color: #f5f1fc;
            background: transparent;
            border: none;
            padding: 8px 2px;
            font-size: 14px;
            selection-background-color: #6951a0;
        }
        QLineEdit#homeSearchField:focus { border: none; }
        QPushButton#homeSearchButton {
            color: #ffffff;
            background: #7859c4;
            border: 1px solid #9879e5;
            border-radius: 22px;
            padding: 0 18px;
            font-size: 11px;
            font-weight: 750;
        }
        QPushButton#homeSearchButton:hover {
            background: #8b6bd7;
            border-color: #c2adff;
        }
        QPushButton#shortcutTile {
            color: #eee8f8;
            background: #191622;
            border: 1px solid #302a3d;
            border-radius: 19px;
            padding: 0;
            text-align: center;
        }
        QPushButton#shortcutTile:hover {
            color: #ffffff;
            background: #242033;
            border: 1px solid #8068af;
        }
        QPushButton#shortcutTile:pressed { background: #302541; }
        QLabel#shortcutIcon { background: transparent; border: none; }
        QLabel#shortcutName {
            color: #d2cbde;
            background: transparent;
            font-size: 10px;
            font-weight: 650;
        }
        QLabel#shortcutSectionTitle {
            color: #d3c9e6;
            font-size: 12px;
            font-weight: 750;
            letter-spacing: 1px;
        }
        QLabel#homeFooter {
            color: #70687e;
            font-size: 8px;
            font-weight: 700;
            letter-spacing: 1.6px;
        }
    )QSS"));

    auto *outer = new QVBoxLayout(this);
    outer->setContentsMargins(28, 24, 28, 22);
    outer->setSpacing(0);
    outer->addStretch(1);

    auto *content = new QWidget(this);
    content->setObjectName(QStringLiteral("homeContent"));
    content->setMaximumWidth(900);
    content->setMinimumWidth(520);

    auto *contentLayout = new QVBoxLayout(content);
    contentLayout->setContentsMargins(0, 0, 0, 0);
    contentLayout->setSpacing(0);

    auto *brandRow = new QHBoxLayout;
    brandRow->setSpacing(10);

    auto *mark = new QLabel(QStringLiteral("A"), content);
    mark->setObjectName(QStringLiteral("heroMark"));
    mark->setAlignment(Qt::AlignCenter);
    mark->setFixedSize(42, 42);

    auto *brandStack = new QVBoxLayout;
    brandStack->setSpacing(1);

    auto *brand = new QLabel(QStringLiteral("ARGON"), content);
    brand->setObjectName(QStringLiteral("heroBrand"));

    auto *brandSub = new QLabel(QStringLiteral("BROWSER"), content);
    brandSub->setObjectName(QStringLiteral("heroBrandSub"));

    brandStack->addWidget(brand);
    brandStack->addWidget(brandSub);

    brandRow->addStretch(1);
    brandRow->addWidget(mark);
    brandRow->addLayout(brandStack);
    brandRow->addStretch(1);

    auto *subheadline = new QLabel(
        QStringLiteral("Dein Platz für Gaming, Videos und alles, was du machst."),
        content);
    subheadline->setObjectName(QStringLiteral("heroSubheadline"));
    subheadline->setAlignment(Qt::AlignCenter);

    auto *searchBox = new QFrame(content);
    searchBox->setObjectName(QStringLiteral("homeSearchBox"));
    searchBox->setMaximumWidth(760);
    searchBox->setMinimumHeight(64);

    auto *searchLayout = new QHBoxLayout(searchBox);
    searchLayout->setContentsMargins(20, 7, 9, 7);
    searchLayout->setSpacing(12);

    auto *searchGlyph = new QLabel(QStringLiteral("⌕"), searchBox);
    searchGlyph->setObjectName(QStringLiteral("searchGlyph"));
    searchGlyph->setAlignment(Qt::AlignCenter);
    searchGlyph->setFixedWidth(27);

    m_searchField = new QLineEdit(searchBox);
    m_searchField->setObjectName(QStringLiteral("homeSearchField"));
    m_searchField->setPlaceholderText(
        QStringLiteral("Mit Google suchen oder eine Adresse eingeben"));
    m_searchField->setClearButtonEnabled(true);
    m_searchField->setMinimumHeight(38);

    auto *searchButton = new QPushButton(QStringLiteral("Suchen"), searchBox);
    searchButton->setObjectName(QStringLiteral("homeSearchButton"));
    searchButton->setCursor(Qt::PointingHandCursor);
    searchButton->setFixedSize(94, 44);

    searchLayout->addWidget(searchGlyph);
    searchLayout->addWidget(m_searchField, 1);
    searchLayout->addWidget(searchButton);

    auto *searchCenter = new QHBoxLayout;
    searchCenter->addStretch(1);
    searchCenter->addWidget(searchBox, 1);
    searchCenter->addStretch(1);

    const auto openShortcut = [this](const QUrl &url) {
        emit shortcutRequested(url);
    };

    const QList<QPair<QString, QString>> gamingApps{
        {QStringLiteral("minecraft"), QStringLiteral("Minecraft")},
        {QStringLiteral("steam"), QStringLiteral("Steam")},
        {QStringLiteral("discord"), QStringLiteral("Discord")},
        {QStringLiteral("twitch"), QStringLiteral("Twitch")}
    };
    const QList<QUrl> gamingUrls{
        QUrl(QStringLiteral("https://www.minecraft.net/")),
        QUrl(QStringLiteral("https://store.steampowered.com/")),
        QUrl(QStringLiteral("https://discord.com/app")),
        QUrl(QStringLiteral("https://www.twitch.tv/"))
    };

    const QList<QPair<QString, QString>> platformApps{
        {QStringLiteral("youtube"), QStringLiteral("YouTube")},
        {QStringLiteral("tiktok"), QStringLiteral("TikTok")},
        {QStringLiteral("reddit"), QStringLiteral("Reddit")},
        {QStringLiteral("instagram"), QStringLiteral("Instagram")},
        {QStringLiteral("github"), QStringLiteral("GitHub")}
    };
    const QList<QUrl> platformUrls{
        QUrl(QStringLiteral("https://www.youtube.com/")),
        QUrl(QStringLiteral("https://www.tiktok.com/")),
        QUrl(QStringLiteral("https://www.reddit.com/")),
        QUrl(QStringLiteral("https://www.instagram.com/")),
        QUrl(QStringLiteral("https://github.com/"))
    };

    auto *gaming = makeShortcutSection(
        QStringLiteral("Gaming"), gamingApps, gamingUrls, openShortcut, content);
    auto *platforms = makeShortcutSection(
        QStringLiteral("Social & Plattformen"), platformApps, platformUrls, openShortcut, content);

    auto *footer = new QLabel(
        QStringLiteral("DEIN WORKSPACE  ·  ARGON"),
        content);
    footer->setObjectName(QStringLiteral("homeFooter"));
    footer->setAlignment(Qt::AlignCenter);

    contentLayout->addLayout(brandRow);
    contentLayout->addSpacing(12);
    contentLayout->addWidget(subheadline);
    contentLayout->addSpacing(22);
    contentLayout->addLayout(searchCenter);
    contentLayout->addSpacing(29);
    contentLayout->addWidget(gaming);
    contentLayout->addSpacing(20);
    contentLayout->addWidget(platforms);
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
