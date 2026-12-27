#pragma once

#include <QColor>
#include <QObject>
#include <QQmlEngine>

#include <memory>

namespace material_color_utilities {
struct DynamicScheme;
}

class M3Palette : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(QColor seed READ seed WRITE setSeed NOTIFY seedChanged)
    Q_PROPERTY(bool dark READ dark WRITE setDark NOTIFY darkChanged)
    Q_PROPERTY(Style style READ style WRITE setStyle NOTIFY styleChanged)

    Q_PROPERTY(QColor primary READ primary NOTIFY colorsChanged)
    Q_PROPERTY(QColor onPrimary READ onPrimary NOTIFY colorsChanged)
    Q_PROPERTY(QColor primaryContainer READ primaryContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor onPrimaryContainer READ onPrimaryContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor secondary READ secondary NOTIFY colorsChanged)
    Q_PROPERTY(QColor onSecondary READ onSecondary NOTIFY colorsChanged)
    Q_PROPERTY(QColor secondaryContainer READ secondaryContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor onSecondaryContainer READ onSecondaryContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor tertiary READ tertiary NOTIFY colorsChanged)
    Q_PROPERTY(QColor onTertiary READ onTertiary NOTIFY colorsChanged)
    Q_PROPERTY(QColor tertiaryContainer READ tertiaryContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor onTertiaryContainer READ onTertiaryContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor error READ error NOTIFY colorsChanged)
    Q_PROPERTY(QColor onError READ onError NOTIFY colorsChanged)
    Q_PROPERTY(QColor errorContainer READ errorContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor onErrorContainer READ onErrorContainer NOTIFY colorsChanged)

    Q_PROPERTY(QColor surface READ surface NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceDim READ surfaceDim NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceBright READ surfaceBright NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainerLowest READ surfaceContainerLowest NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainerLow READ surfaceContainerLow NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainer READ surfaceContainer NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainerHigh READ surfaceContainerHigh NOTIFY colorsChanged)
    Q_PROPERTY(QColor surfaceContainerHighest READ surfaceContainerHighest NOTIFY colorsChanged)
    Q_PROPERTY(QColor onSurface READ onSurface NOTIFY colorsChanged)
    Q_PROPERTY(QColor onSurfaceVariant READ onSurfaceVariant NOTIFY colorsChanged)
    Q_PROPERTY(QColor outline READ outline NOTIFY colorsChanged)
    Q_PROPERTY(QColor outlineVariant READ outlineVariant NOTIFY colorsChanged)
    Q_PROPERTY(QColor inverseSurface READ inverseSurface NOTIFY colorsChanged)
    Q_PROPERTY(QColor inverseOnSurface READ inverseOnSurface NOTIFY colorsChanged)
    Q_PROPERTY(QColor inversePrimary READ inversePrimary NOTIFY colorsChanged)
    Q_PROPERTY(QColor scrim READ scrim NOTIFY colorsChanged)
    Q_PROPERTY(QColor shadow READ shadow NOTIFY colorsChanged)

public:
    enum Style {
        TonalSpot,
        Rainbow,
        Vibrant,
        Expressive,
        Spritz,
        FruitSalad,
        Monochromatic
    };
    Q_ENUM(Style)

    explicit M3Palette(QObject *parent = nullptr);
    ~M3Palette() override;

    QColor seed() const;
    bool dark() const;
    Style style() const;
    void setSeed(const QColor &seed);
    void setDark(bool dark);
    void setStyle(Style style);

    QColor primary() const;
    QColor onPrimary() const;
    QColor primaryContainer() const;
    QColor onPrimaryContainer() const;
    QColor secondary() const;
    QColor onSecondary() const;
    QColor secondaryContainer() const;
    QColor onSecondaryContainer() const;
    QColor tertiary() const;
    QColor onTertiary() const;
    QColor tertiaryContainer() const;
    QColor onTertiaryContainer() const;
    QColor error() const;
    QColor onError() const;
    QColor errorContainer() const;
    QColor onErrorContainer() const;
    QColor inversePrimary() const;

    QColor surface() const;
    QColor surfaceDim() const;
    QColor surfaceBright() const;
    QColor surfaceContainerLowest() const;
    QColor surfaceContainerLow() const;
    QColor surfaceContainer() const;
    QColor surfaceContainerHigh() const;
    QColor surfaceContainerHighest() const;
    QColor onSurface() const;
    QColor onSurfaceVariant() const;
    QColor outline() const;
    QColor outlineVariant() const;
    QColor inverseSurface() const;
    QColor inverseOnSurface() const;
    QColor scrim() const;
    QColor shadow() const;

signals:
    void seedChanged();
    void darkChanged();
    void styleChanged();
    void colorsChanged();

private:
    // Android Monet's default source color
    QColor m_seed = QColor::fromRgb(0x1B6EF3);
    bool m_dark = true;
    Style m_style = Rainbow;
    std::unique_ptr<material_color_utilities::DynamicScheme> m_scheme;
};
