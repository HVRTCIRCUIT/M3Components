#pragma once

#include <QObject>
#include <QQmlEngine>
#include <QVariantList>

struct MotionToken {
    Q_GADGET
    QML_VALUE_TYPE(motionToken)

    Q_PROPERTY(int duration MEMBER duration CONSTANT)
    Q_PROPERTY(QVariantList curve MEMBER curve CONSTANT)

public:
    int duration = 0;
    QVariantList curve;
};

struct MotionScheme {
    Q_GADGET
    QML_VALUE_TYPE(motionScheme)

    Q_PROPERTY(MotionToken fastSpatial MEMBER fastSpatial CONSTANT)
    Q_PROPERTY(MotionToken defaultSpatial MEMBER defaultSpatial CONSTANT)
    Q_PROPERTY(MotionToken slowSpatial MEMBER slowSpatial CONSTANT)

    Q_PROPERTY(MotionToken fastEffects MEMBER fastEffects CONSTANT)
    Q_PROPERTY(MotionToken defaultEffects MEMBER defaultEffects CONSTANT)
    Q_PROPERTY(MotionToken slowEffects MEMBER slowEffects CONSTANT)


public:
    MotionToken fastSpatial;
    MotionToken defaultSpatial;
    MotionToken slowSpatial;

    MotionToken fastEffects;
    MotionToken defaultEffects;
    MotionToken slowEffects;

};

class MotionTokens : public QObject {
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON

    Q_PROPERTY(MotionScheme expressive MEMBER m_expressive CONSTANT)
    Q_PROPERTY(MotionScheme standard MEMBER m_standard CONSTANT)

public:
    explicit MotionTokens(QObject *parent = nullptr) : QObject(parent) {}

private:
    const MotionScheme m_expressive {
        {350, {0.42, 1.67, 0.21, 0.90, 1.0, 1.0}}, //Expressive fast spatial
        {500, {0.38, 1.21, 0.22, 1.00, 1.0, 1.0}}, //Expressive default spatial
        {650, {0.39, 1.29, 0.35, 0.98, 1.0, 1.0}}, //Expressive slow spatial
        {150, {0.31, 0.94, 0.34, 1.00, 1.0, 1.0}}, //Expressive fast effects
        {200, {0.34, 0.80, 0.34, 1.00, 1.0, 1.0}}, //Expressive default effects
        {300, {0.34, 0.88, 0.34, 1.00, 1.0, 1.0}}, //Expressive slow effects
    };

    const MotionScheme m_standard {
        {350, {0.27, 1.06, 0.18, 1.00, 1.0, 1.0}}, //Standard fast spatial
        {500, {0.27, 1.06, 0.18, 1.00, 1.0, 1.0}}, //Standard default spatial
        {750, {0.27, 1.06, 0.18, 1.00, 1.0, 1.0}}, //Standard slow spatial
        {150, {0.31, 0.94, 0.34, 1.00, 1.0, 1.0}}, //Standard fast effects
        {200, {0.34, 0.80, 0.34, 1.00, 1.0, 1.0}}, //Standard default effects
        {300, {0.34, 0.88, 0.34, 1.00, 1.0, 1.0}}, //Standard slow effects
    };
};