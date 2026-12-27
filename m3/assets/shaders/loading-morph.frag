#version 440

layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform Paint {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 fillColor;
    vec2 profileDimensions;
    float morphProgress;
    int shapeIndex;
} paint;

layout(binding = 1) uniform sampler2D profileTexture;

const float tau = 6.28318530718;

float profileRadius(int sampleIndex, int shapeIndex)
{
    vec2 uv = (vec2(float(sampleIndex), float(shapeIndex)) + 0.5) / paint.profileDimensions;
    // R and G store the original 16-bit radius, most significant byte first
    vec2 bytes = floor(texture(profileTexture, uv).rg * 255.0 + 0.5);
    return dot(bytes, vec2(256.0, 1.0)) / 5200.0;
}

vec2 contourPoint(int index, int sampleCount, int nextShape, float progress)
{
    int sampleIndex = (index + sampleCount) % sampleCount;
    float angle = tau * float(sampleIndex) / float(sampleCount);
    float radius = mix(profileRadius(sampleIndex, paint.shapeIndex),
                       profileRadius(sampleIndex, nextShape), progress);
    return radius * vec2(cos(angle), sin(angle));
}

float segmentDistanceSquared(vec2 p, vec2 a, vec2 b)
{
    vec2 edge = b - a;
    float along = clamp(dot(p - a, edge) / dot(edge, edge), 0.0, 1.0);
    vec2 delta = p - (a + along * edge);
    return dot(delta, delta);
}

void main()
{
    vec2 p = qt_TexCoord0 - 0.5;
    int sampleCount = int(paint.profileDimensions.x);
    int nextShape = (paint.shapeIndex + 1) % int(paint.profileDimensions.y);
    float angle = atan(p.y, p.x == 0.0 ? 1e-8 : p.x);
    int sector = int(floor(fract(angle / tau) * float(sampleCount)));
    float progress = clamp(paint.morphProgress, 0.0, 1.0);

    // Every ray meets the polygon in its own angular sector. Include the two
    // adjacent edges when measuring distance so antialiasing follows the corners
    vec2 prev = contourPoint(sector - 1, sampleCount, nextShape, progress);
    vec2 a = contourPoint(sector, sampleCount, nextShape, progress);
    vec2 b = contourPoint(sector + 1, sampleCount, nextShape, progress);
    vec2 next = contourPoint(sector + 2, sampleCount, nextShape, progress);
    vec2 edge = b - a;
    vec2 offset = p - a;
    bool inside = edge.x * offset.y - edge.y * offset.x >= 0.0;
    float distanceSquared = min(segmentDistanceSquared(p, a, b),
                                min(segmentDistanceSquared(p, prev, a),
                                    segmentDistanceSquared(p, b, next)));
    float distance = sqrt(distanceSquared) * (inside ? -1.0 : 1.0);
    float pixelWidth = max(length(vec2(dFdx(distance), dFdy(distance))), 1e-5);
    float coverage = clamp(0.5 - distance / pixelWidth, 0.0, 1.0);
    fragColor = paint.fillColor * (coverage * paint.qt_Opacity);
}
