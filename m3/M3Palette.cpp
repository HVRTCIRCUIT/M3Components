#include "M3Palette.h"

#include "cpp/scheme/scheme_expressive.h"
#include "cpp/scheme/scheme_fruit_salad.h"
#include "cpp/scheme/scheme_monochrome.h"
#include "cpp/scheme/scheme_neutral.h"
#include "cpp/scheme/scheme_rainbow.h"
#include "cpp/scheme/scheme_tonal_spot.h"
#include "cpp/scheme/scheme_vibrant.h"

namespace {

material_color_utilities::DynamicScheme makeScheme(const QColor &seed, bool dark, M3Palette::Style style)
{
    using namespace material_color_utilities;
    const Hct source(seed.rgb());

    switch (style) {
    case M3Palette::Rainbow:
        return SchemeRainbow(source, dark);
    case M3Palette::Vibrant:
        return SchemeVibrant(source, dark);
    case M3Palette::Expressive:
        return SchemeExpressive(source, dark);
    case M3Palette::Spritz:
        return SchemeNeutral(source, dark);
    case M3Palette::FruitSalad:
        return SchemeFruitSalad(source, dark);
    case M3Palette::Monochromatic:
        return SchemeMonochrome(source, dark);
    case M3Palette::TonalSpot:
    default:
        return SchemeTonalSpot(source, dark);
    }
}

} // namespace

M3Palette::M3Palette(QObject *parent)
    : QObject(parent)
    , m_scheme(std::make_unique<material_color_utilities::DynamicScheme>(makeScheme(m_seed, m_dark, m_style)))
{
}

M3Palette::~M3Palette() = default;

QColor M3Palette::seed() const { return m_seed; }
bool M3Palette::dark() const { return m_dark; }
M3Palette::Style M3Palette::style() const { return m_style; }

void M3Palette::setSeed(const QColor &seed)
{
    if (!seed.isValid())
        return;
    const QColor opaqueSeed = QColor::fromRgb(seed.rgb());
    if (m_seed == opaqueSeed)
        return;

    m_seed = opaqueSeed;
    *m_scheme = makeScheme(m_seed, m_dark, m_style);
    emit seedChanged();
    emit colorsChanged();
}

void M3Palette::setDark(bool dark)
{
    if (m_dark == dark)
        return;

    m_dark = dark;
    *m_scheme = makeScheme(m_seed, m_dark, m_style);
    emit darkChanged();
    emit colorsChanged();
}

void M3Palette::setStyle(Style style)
{
    if (m_style == style)
        return;

    m_style = style;
    *m_scheme = makeScheme(m_seed, m_dark, m_style);
    emit styleChanged();
    emit colorsChanged();
}

QColor M3Palette::primary() const { return QColor::fromRgba(m_scheme->GetPrimary()); }
QColor M3Palette::onPrimary() const { return QColor::fromRgba(m_scheme->GetOnPrimary()); }
QColor M3Palette::primaryContainer() const { return QColor::fromRgba(m_scheme->GetPrimaryContainer()); }
QColor M3Palette::onPrimaryContainer() const { return QColor::fromRgba(m_scheme->GetOnPrimaryContainer()); }
QColor M3Palette::secondary() const { return QColor::fromRgba(m_scheme->GetSecondary()); }
QColor M3Palette::onSecondary() const { return QColor::fromRgba(m_scheme->GetOnSecondary()); }
QColor M3Palette::secondaryContainer() const { return QColor::fromRgba(m_scheme->GetSecondaryContainer()); }
QColor M3Palette::onSecondaryContainer() const { return QColor::fromRgba(m_scheme->GetOnSecondaryContainer()); }
QColor M3Palette::tertiary() const { return QColor::fromRgba(m_scheme->GetTertiary()); }
QColor M3Palette::onTertiary() const { return QColor::fromRgba(m_scheme->GetOnTertiary()); }
QColor M3Palette::tertiaryContainer() const { return QColor::fromRgba(m_scheme->GetTertiaryContainer()); }
QColor M3Palette::onTertiaryContainer() const { return QColor::fromRgba(m_scheme->GetOnTertiaryContainer()); }
QColor M3Palette::error() const { return QColor::fromRgba(m_scheme->GetError()); }
QColor M3Palette::onError() const { return QColor::fromRgba(m_scheme->GetOnError()); }
QColor M3Palette::errorContainer() const { return QColor::fromRgba(m_scheme->GetErrorContainer()); }
QColor M3Palette::onErrorContainer() const { return QColor::fromRgba(m_scheme->GetOnErrorContainer()); }
QColor M3Palette::inversePrimary() const { return QColor::fromRgba(m_scheme->GetInversePrimary()); }

QColor M3Palette::surface() const { return QColor::fromRgba(m_scheme->GetSurface()); }
QColor M3Palette::surfaceDim() const { return QColor::fromRgba(m_scheme->GetSurfaceDim()); }
QColor M3Palette::surfaceBright() const { return QColor::fromRgba(m_scheme->GetSurfaceBright()); }
QColor M3Palette::surfaceContainerLowest() const { return QColor::fromRgba(m_scheme->GetSurfaceContainerLowest()); }
QColor M3Palette::surfaceContainerLow() const { return QColor::fromRgba(m_scheme->GetSurfaceContainerLow()); }
QColor M3Palette::surfaceContainer() const { return QColor::fromRgba(m_scheme->GetSurfaceContainer()); }
QColor M3Palette::surfaceContainerHigh() const { return QColor::fromRgba(m_scheme->GetSurfaceContainerHigh()); }
QColor M3Palette::surfaceContainerHighest() const { return QColor::fromRgba(m_scheme->GetSurfaceContainerHighest()); }
QColor M3Palette::onSurface() const { return QColor::fromRgba(m_scheme->GetOnSurface()); }
QColor M3Palette::onSurfaceVariant() const { return QColor::fromRgba(m_scheme->GetOnSurfaceVariant()); }
QColor M3Palette::outline() const { return QColor::fromRgba(m_scheme->GetOutline()); }
QColor M3Palette::outlineVariant() const { return QColor::fromRgba(m_scheme->GetOutlineVariant()); }
QColor M3Palette::inverseSurface() const { return QColor::fromRgba(m_scheme->GetInverseSurface()); }
QColor M3Palette::inverseOnSurface() const { return QColor::fromRgba(m_scheme->GetInverseOnSurface()); }
QColor M3Palette::scrim() const { return QColor::fromRgba(m_scheme->GetScrim()); }
QColor M3Palette::shadow() const { return QColor::fromRgba(m_scheme->GetShadow()); }
