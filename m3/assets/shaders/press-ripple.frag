#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;

    vec4 rippleColor;
    vec4 corners;
    vec2 size;
    vec2 center;
    float radius;
    float layerOpacity;
};

float sdRoundedBox(vec2 p, vec2 b, vec4 r) {
    r.xy = (p.x > 0.0) ? r.xy : r.zw;
    r.x  = (p.y > 0.0) ? r.x  : r.y;
    vec2 q = abs(p) - b + r.x;
    return min(max(q.x, q.y), 0.0) + length(max(q, 0.0)) - r.x;
}

void main() {
    vec2 pos = qt_TexCoord0 * size;

    vec2 halfSize = size * 0.5;
    float boxDist = sdRoundedBox(pos - halfSize, halfSize, corners);
    float boxAlpha = 1.0 - smoothstep(-0.75, 0.75, boxDist);

    float waveDist = length(pos - center) - radius;
    float waveAlpha = 1.0 - smoothstep(-0.75, 0.75, waveDist);

    float alpha = boxAlpha * waveAlpha * layerOpacity * rippleColor.a * qt_Opacity;
    fragColor = vec4(rippleColor.rgb * alpha, alpha);
}
