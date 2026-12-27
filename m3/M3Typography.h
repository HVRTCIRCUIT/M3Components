#pragma once

#include <QFont>
#include <QFontDatabase>
#include <QObject>
#include <QQmlEngine>
#include <QString>
#include <qfontdatabase.h>
#include <qhashfunctions.h>

struct M3TextStyle {
    Q_GADGET
    QML_VALUE_TYPE(m3TextStyle)

    Q_PROPERTY(QFont font MEMBER font CONSTANT)
    Q_PROPERTY(int lineHeight MEMBER lineHeight CONSTANT)

public:
    QFont font;
    int lineHeight = 0;
};

struct M3TypeScale {
    Q_GADGET
    QML_VALUE_TYPE(m3TypeScale)

    Q_PROPERTY(M3TextStyle displayLarge MEMBER displayLarge CONSTANT)
    Q_PROPERTY(M3TextStyle displayMedium MEMBER displayMedium CONSTANT)
    Q_PROPERTY(M3TextStyle displaySmall MEMBER displaySmall CONSTANT)
    Q_PROPERTY(M3TextStyle headlineLarge MEMBER headlineLarge CONSTANT)
    Q_PROPERTY(M3TextStyle headlineMedium MEMBER headlineMedium CONSTANT)
    Q_PROPERTY(M3TextStyle headlineSmall MEMBER headlineSmall CONSTANT)
    Q_PROPERTY(M3TextStyle titleLarge MEMBER titleLarge CONSTANT)
    Q_PROPERTY(M3TextStyle titleMedium MEMBER titleMedium CONSTANT)
    Q_PROPERTY(M3TextStyle titleSmall MEMBER titleSmall CONSTANT)
    Q_PROPERTY(M3TextStyle bodyLarge MEMBER bodyLarge CONSTANT)
    Q_PROPERTY(M3TextStyle bodyMedium MEMBER bodyMedium CONSTANT)
    Q_PROPERTY(M3TextStyle bodySmall MEMBER bodySmall CONSTANT)
    Q_PROPERTY(M3TextStyle labelLarge MEMBER labelLarge CONSTANT)
    Q_PROPERTY(M3TextStyle labelMedium MEMBER labelMedium CONSTANT)
    Q_PROPERTY(M3TextStyle labelSmall MEMBER labelSmall CONSTANT)

public:
    M3TextStyle displayLarge;
    M3TextStyle displayMedium;
    M3TextStyle displaySmall;
    M3TextStyle headlineLarge;
    M3TextStyle headlineMedium;
    M3TextStyle headlineSmall;
    M3TextStyle titleLarge;
    M3TextStyle titleMedium;
    M3TextStyle titleSmall;
    M3TextStyle bodyLarge;
    M3TextStyle bodyMedium;
    M3TextStyle bodySmall;
    M3TextStyle labelLarge;
    M3TextStyle labelMedium;
    M3TextStyle labelSmall;
};

class M3Typography : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QString robotoFlex READ robotoFlex CONSTANT)
    Q_PROPERTY(QString googleSansFlex READ googleSansFlex CONSTANT)
    Q_PROPERTY(QString materialSymbolsRounded READ materialSymbolsRounded CONSTANT)
    Q_PROPERTY(QString family READ family WRITE setFamily NOTIFY familyChanged)
    Q_PROPERTY(M3TypeScale baseline READ baseline NOTIFY familyChanged)
    Q_PROPERTY(M3TypeScale emphasized READ emphasized NOTIFY familyChanged)

public:
    explicit M3Typography(QObject *parent = nullptr) : QObject(parent), m_family(robotoFlex()) {
    }

    QString robotoFlex() const {
        static const QString family = loadFamily(":/qt/qml/m3/assets/fonts/RobotoFlex-Variable.ttf");
        return family;
    }

    QString googleSansFlex() const {
        static const QString family = loadFamily(":/qt/qml/m3/assets/fonts/GoogleSansFlex-Variable.ttf");
        return family;
    }

    QString materialSymbolsRounded() const {
        static const QString family = loadFamily(":/qt/qml/m3/assets/fonts/MaterialSymbolsRounded-Variable.ttf");
        return family;
    }

    QString family() const { return m_family; }

    void setFamily(const QString &family) {
        if (m_family == family)
            return;

        m_family = family;
        emit familyChanged();
    }

    M3TypeScale baseline() const { return typeScale(false); }
    M3TypeScale emphasized() const { return typeScale(true); }

signals:
    void familyChanged();

private:
    static QString loadFamily(const char *resourcePath) {
        const int id = QFontDatabase::addApplicationFont(QString::fromLatin1(resourcePath));
        return QFontDatabase::applicationFontFamilies(id).value(0);
    }

    M3TypeScale typeScale(bool emphasized) const {
        using Weight = QFont::Weight;
        const auto style = [this, emphasized](int size, int lineHeight, qreal tracking,
                                              Weight baselineWeight, Weight emphasizedWeight) {
            QFont font(m_family);
            font.setPixelSize(size);
            font.setWeight(emphasized ? emphasizedWeight : baselineWeight);
            font.setLetterSpacing(QFont::AbsoluteSpacing, tracking);
            return M3TextStyle{font, lineHeight};
        };

        // Material 3 values as published in AndroidX TypeScaleTokens (41.1.19)
        // Size, line height and tracking in logical pixels; then baseline and emphasized weights
        return {
            style(57, 64, -0.25, Weight::Normal, Weight::Medium), // Display large
            style(45, 52,  0.00, Weight::Normal, Weight::Medium), // Display medium
            style(36, 44,  0.00, Weight::Normal, Weight::Medium), // Display small
            style(32, 40,  0.00, Weight::Normal, Weight::Medium), // Headline large
            style(28, 36,  0.00, Weight::Normal, Weight::Medium), // Headline medium
            style(24, 32,  0.00, Weight::Normal, Weight::Medium), // Headline small
            style(22, 28,  0.00, Weight::Normal, Weight::Medium), // Title large
            style(16, 24,  0.15, Weight::Medium, Weight::Bold),   // Title medium
            style(14, 20,  0.10, Weight::Medium, Weight::Bold),   // Title small
            style(16, 24,  0.50, Weight::Normal, Weight::Medium), // Body large
            style(14, 20,  0.25, Weight::Normal, Weight::Medium), // Body medium
            style(12, 16,  0.40, Weight::Normal, Weight::Medium), // Body small
            style(14, 20,  0.10, Weight::Medium, Weight::Bold),   // Label large
            style(12, 16,  0.50, Weight::Medium, Weight::Bold),   // Label medium
            style(11, 16,  0.50, Weight::Medium, Weight::Bold),   // Label small
        };
    }

    QString m_family;
};
