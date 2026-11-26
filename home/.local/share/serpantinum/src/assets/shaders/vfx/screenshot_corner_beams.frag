#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 itemSize;
    float time;
    float scale;
    vec4 selection;
    vec4 activeColor;
};

// Same layered, white-core lightning treatment as the network node beams,
// with exact corner endpoints instead of their circular-node offsets.
float noise(float seed) {
    return fract(sin(seed * 127.1 + 311.7) * 43758.5453) * 2.0 - 1.0;
}
vec4 beam(vec2 p, vec2 from, vec2 to, float seed) {
    vec2 delta = to - from;
    float len = length(delta);
    if (len < 1.0) return vec4(0.0);
    vec2 direction = delta / len;
    vec2 relative = p - from;
    float along = dot(relative, direction);
    if (along < -2.0 || along > len + 2.0) return vec4(0.0);
    float sc = max(scale, 0.5);
    float perpendicular = dot(relative, vec2(-direction.y, direction.x));
    // Fast rejection keeps most fullscreen pixels out of the noise work.
    if (abs(perpendicular) > 28.0 * sc) return vec4(0.0);
    float t = clamp(along / len, 0.0, 1.0);
    float envelope = sin(t * 3.14159265);
    // Continuous in space and time: no segment/phase boundaries to pop.
    float offset = envelope * sc * (
        (2.0 / 3.14159265) * asin(sin(t * 18.0 + time * 4.5 + seed)) * 7.0 +
        sin(t * 33.0 - time * 5.5 + seed * 0.7) * 2.0);
    float signedDistance = perpendicular - offset;
    float distanceToBolt = abs(signedDistance);
    // Derivative-aware AA keeps diagonal and steep sections connected at any DPI.
    float aa = max(fwidth(signedDistance) * 0.7, 0.65 * sc);
    float pulse = 0.85 + 0.15 * sin(time * 10.0 + seed + t * 16.0);
    float glow = (1.0 - smoothstep(sc, 14.0 * sc, distanceToBolt)) * 0.38 * pulse;
    float mid = (1.0 - smoothstep(1.2 * sc, 3.8 * sc + aa, distanceToBolt)) * 0.65;
    float core = (1.0 - smoothstep(1.0 * sc, 2.0 * sc + aa, distanceToBolt)) * 0.95;
    float branchOffset = offset + envelope * sc * (5.0 + 3.0 * sin(t * 27.0 + seed - time * 5.0));
    float branchDistance = perpendicular - branchOffset;
    float branchAA = max(fwidth(branchDistance) * 0.7, 0.65 * sc);
    float branch = (1.0 - smoothstep(0.5 * sc, 2.0 * sc + branchAA, abs(branchDistance))) * 0.32 * envelope;
    float alpha = max(core, max(branch, max(mid, glow)));
    vec3 color = mix(activeColor.rgb, vec3(1.0), core * 0.85);
    return vec4(color * alpha, alpha);
}
void main() {
    vec2 p = qt_TexCoord0 * itemSize;
    vec2 topLeft = selection.xy;
    vec2 bottomRight = selection.xy + selection.zw;
    // Keep the selected image clear: VFX exist only in the dimmed outside area.
    if (p.x > topLeft.x && p.x < bottomRight.x && p.y > topLeft.y && p.y < bottomRight.y) {
        fragColor = vec4(0.0);
        return;
    }
    float sc = max(scale, 0.5);
    vec2 outside = max(max(topLeft - p, p - bottomRight), vec2(0.0));
    float shadow = 0.65 * exp(-length(outside) / (13.0 * sc));
    vec4 result = vec4(0.0, 0.0, 0.0, shadow);
    vec4 b = beam(p, vec2(0.0), topLeft, 0.0);
    result = b + result * (1.0 - b.a);
    b = beam(p, vec2(itemSize.x, 0.0), vec2(bottomRight.x, topLeft.y), 31.0);
    result = b + result * (1.0 - b.a);
    b = beam(p, vec2(0.0, itemSize.y), vec2(topLeft.x, bottomRight.y), 67.0);
    result = b + result * (1.0 - b.a);
    b = beam(p, itemSize, bottomRight, 109.0);
    result = b + result * (1.0 - b.a);
    fragColor = result * qt_Opacity;
}
