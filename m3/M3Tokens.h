#pragma once

#include <QObject>
#include <QtQmlIntegration/qqmlintegration.h>

// Material 3 Expressive: AndroidX MeasurementTokens, ShapeTokens and component tokens
// All dimensions are logical pixels in Qt Quick
struct M3SpacingTokens {
    Q_GADGET
    QML_VALUE_TYPE(m3SpacingTokens)
    Q_PROPERTY(int space0 MEMBER space0 CONSTANT)
    Q_PROPERTY(int space25 MEMBER space25 CONSTANT)
    Q_PROPERTY(int space50 MEMBER space50 CONSTANT)
    Q_PROPERTY(int space75 MEMBER space75 CONSTANT)
    Q_PROPERTY(int space100 MEMBER space100 CONSTANT)
    Q_PROPERTY(int space125 MEMBER space125 CONSTANT)
    Q_PROPERTY(int space150 MEMBER space150 CONSTANT)
    Q_PROPERTY(int space175 MEMBER space175 CONSTANT)
    Q_PROPERTY(int space200 MEMBER space200 CONSTANT)
    Q_PROPERTY(int space250 MEMBER space250 CONSTANT)
    Q_PROPERTY(int space300 MEMBER space300 CONSTANT)
    Q_PROPERTY(int space400 MEMBER space400 CONSTANT)
    Q_PROPERTY(int space500 MEMBER space500 CONSTANT)
    Q_PROPERTY(int space600 MEMBER space600 CONSTANT)
    Q_PROPERTY(int space700 MEMBER space700 CONSTANT)
    Q_PROPERTY(int space800 MEMBER space800 CONSTANT)
    Q_PROPERTY(int space900 MEMBER space900 CONSTANT)

public:
    int space0 = 0;
    int space25 = 2;
    int space50 = 4;
    int space75 = 6;
    int space100 = 8;
    int space125 = 10;
    int space150 = 12;
    int space175 = 14;
    int space200 = 16;
    int space250 = 20;
    int space300 = 24;
    int space400 = 32;
    int space500 = 40;
    int space600 = 48;
    int space700 = 56;
    int space800 = 64;
    int space900 = 72;
};

struct M3ShapeTokens {
    Q_GADGET
    QML_VALUE_TYPE(m3ShapeTokens)
    Q_PROPERTY(int none MEMBER none CONSTANT)
    Q_PROPERTY(int extraSmall MEMBER extraSmall CONSTANT)
    Q_PROPERTY(int small MEMBER small CONSTANT)
    Q_PROPERTY(int medium MEMBER medium CONSTANT)
    Q_PROPERTY(int large MEMBER large CONSTANT)
    Q_PROPERTY(int largeIncreased MEMBER largeIncreased CONSTANT)
    Q_PROPERTY(int extraLarge MEMBER extraLarge CONSTANT)
    Q_PROPERTY(int extraLargeIncreased MEMBER extraLargeIncreased CONSTANT)
    Q_PROPERTY(int extraExtraLarge MEMBER extraExtraLarge CONSTANT)

public:
    int none = 0;
    int extraSmall = 4;
    int small = 8;
    int medium = 12;
    int large = 16;
    int largeIncreased = 20;
    int extraLarge = 28;
    int extraLargeIncreased = 32;
    int extraExtraLarge = 48;
};

struct M3ButtonTokens {
    Q_GADGET
    QML_VALUE_TYPE(m3ButtonTokens)
    Q_PROPERTY(int height MEMBER height CONSTANT)
    Q_PROPERTY(int iconSize MEMBER iconSize CONSTANT)
    Q_PROPERTY(int arrowSize MEMBER arrowSize CONSTANT)
    Q_PROPERTY(int arrowPadding MEMBER arrowPadding CONSTANT)

public:
    int height = 32;
    int iconSize = 20;
    int arrowSize = 22;
    int arrowPadding = 13;
};

struct M3SwitchControlTokens {
    Q_GADGET
    QML_VALUE_TYPE(m3SwitchControlTokens)
    Q_PROPERTY(int trackWidth MEMBER trackWidth CONSTANT)
    Q_PROPERTY(int trackHeight MEMBER trackHeight CONSTANT)
    Q_PROPERTY(int outlineWidth MEMBER outlineWidth CONSTANT)
    Q_PROPERTY(int checkedHandle MEMBER checkedHandle CONSTANT)
    Q_PROPERTY(int uncheckedHandle MEMBER uncheckedHandle CONSTANT)
    Q_PROPERTY(int pressedHandle MEMBER pressedHandle CONSTANT)

public:
    int trackWidth = 52;
    int trackHeight = 32;
    int outlineWidth = 2;
    int checkedHandle = 24;
    int uncheckedHandle = 16;
    int pressedHandle = 28;
};

struct M3ProgressTokens {
    Q_GADGET
    QML_VALUE_TYPE(m3ProgressTokens)
    Q_PROPERTY(int thickness MEMBER thickness CONSTANT)
    Q_PROPERTY(int stopSize MEMBER stopSize CONSTANT)
    Q_PROPERTY(int wavelength MEMBER wavelength CONSTANT)
    Q_PROPERTY(int indeterminateWavelength MEMBER indeterminateWavelength CONSTANT)
    Q_PROPERTY(int waveAmplitude MEMBER waveAmplitude CONSTANT)

public:
    int thickness = 4;
    int stopSize = 4;
    int wavelength = 40;
    int indeterminateWavelength = 20;
    int waveAmplitude = 3;
};

struct M3SliderTokens {
    Q_GADGET
    QML_VALUE_TYPE(m3SliderTokens)
    Q_PROPERTY(int trackHeight MEMBER trackHeight CONSTANT)
    Q_PROPERTY(int handleHeight MEMBER handleHeight CONSTANT)
    Q_PROPERTY(int handleWidth MEMBER handleWidth CONSTANT)
    Q_PROPERTY(int pressedHandleWidth MEMBER pressedHandleWidth CONSTANT)
    Q_PROPERTY(int insideCorner MEMBER insideCorner CONSTANT)

public:
    int trackHeight = 16;
    int handleHeight = 32;
    int handleWidth = 4;
    int pressedHandleWidth = 2;
    int insideCorner = 2;
};

struct M3LoadingTokens {
    Q_GADGET
    QML_VALUE_TYPE(m3LoadingTokens)
    Q_PROPERTY(int activeSize MEMBER activeSize CONSTANT)
    Q_PROPERTY(int containerSize MEMBER containerSize CONSTANT)

public:
    int activeSize = 38;
    int containerSize = 48;
};

class M3Tokens : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(M3SpacingTokens spacing MEMBER spacing CONSTANT)
    Q_PROPERTY(M3ShapeTokens shape MEMBER shape CONSTANT)
    Q_PROPERTY(M3ButtonTokens button MEMBER button CONSTANT)
    Q_PROPERTY(M3SwitchControlTokens switchControl MEMBER switchControl CONSTANT)
    Q_PROPERTY(M3ProgressTokens progress MEMBER progress CONSTANT)
    Q_PROPERTY(M3SliderTokens slider MEMBER slider CONSTANT)
    Q_PROPERTY(M3LoadingTokens loading MEMBER loading CONSTANT)

public:
    using QObject::QObject;

    const M3SpacingTokens spacing;
    const M3ShapeTokens shape;
    const M3ButtonTokens button;
    const M3SwitchControlTokens switchControl;
    const M3ProgressTokens progress;
    const M3SliderTokens slider;
    const M3LoadingTokens loading;

    Q_INVOKABLE qreal fullCorner(qreal extent) const { return extent / 2.0; }
};
