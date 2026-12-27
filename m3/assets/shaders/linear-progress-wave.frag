#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Paint {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 waveColor;
    vec2 waveSize;
    float strokeWidth;
    float wavelength;
    float phase;
    float waveAmplitude;
} paint;

vec2 wavePoint(float x)
{
    float angle = x * (6.28318530718 / paint.wavelength) + paint.phase;
    float amplitude = paint.waveAmplitude;
    return vec2(x, paint.waveSize.y * 0.5 + amplitude * sin(angle));
}

void main()
{
    vec2 p = qt_TexCoord0 * paint.waveSize;
    float radius = paint.strokeWidth * 0.5;
    float aa = max(0.25, 0.5 * max(length(dFdx(p)), length(dFdy(p))));
    float stepSize = (radius + aa) / 5.0;
    float left = radius;
    float right = paint.waveSize.x - radius;
    float start = p.x - 5.0 * stepSize;
    vec2 a = wavePoint(clamp(start, left, right));
    float minDistance2 = 1e6;

    // Sample only the part of the centerline close enough to cover this pixel
    for (int i = 1; i <= 10; ++i) {
        vec2 b = wavePoint(clamp(start + float(i) * stepSize, left, right));
        vec2 ab = b - a;
        vec2 ap = p - a;
        float t = clamp(dot(ap, ab) / max(dot(ab, ab), 0.000001), 0.0, 1.0);
        vec2 distance = ap - ab * t;
        minDistance2 = min(minDistance2, dot(distance, distance));
        a = b;
    }

    float coverage = 1.0 - smoothstep(radius - aa, radius + aa, sqrt(minDistance2));
    fragColor = paint.waveColor * (coverage * paint.qt_Opacity);
}
