#include <metal_stdlib>
#include <SwiftUI/SwiftUI.h>
using namespace metal;

static float materialHash(float2 point) {
    return fract(sin(dot(point, float2(127.1, 311.7))) * 43758.5453);
}

static float specularBand(float coordinate, float center, float width) {
    float distance = (coordinate - center) / width;
    return exp(-distance * distance);
}

[[ stitchable ]] half4 brushedAluminum(
    float2 position, half4 color, float2 size, float2 tilt, float time, half4 tint, float shine
) {
    float2 uv = position / max(size, float2(1.0));
    float line = materialHash(float2(floor(position.y), 3.0));
    float streak = materialHash(float2(floor(position.y * 0.5), floor(position.x / 64.0)));
    float brush = (mix(line, streak, 0.4) - 0.5) * 0.10;
    float shade = 0.92 + 0.12 * (1.0 - uv.y);
    float center = 0.5 + tilt.x * 0.45;
    float band = specularBand(uv.x + uv.y * 0.25, center, 0.16) * (0.32 + 0.12 * tilt.y) * shine;
    half3 base = color.rgb * half(shade + brush) + half3(band);
    half3 tinted = mix(base, base * (half3(0.55) + tint.rgb), half(0.45));
    return half4(clamp(tinted, half3(0.0), half3(1.0)) * color.a, color.a);
}

[[ stitchable ]] half4 titanium(
    float2 position, half4 color, float2 size, float2 tilt, float time, half4 tint, float shine
) {
    float2 uv = position / max(size, float2(1.0));
    float grain = (materialHash(floor(position * 0.75)) - 0.5) * 0.07;
    float shade = 0.88 + 0.16 * uv.x * (1.0 - uv.y);
    float center = 0.45 + tilt.x * 0.4;
    float band = specularBand(uv.x * 0.7 + uv.y * 0.6, center, 0.28) * (0.24 + 0.1 * tilt.y) * shine;
    half3 base = color.rgb * half(shade + grain) + half3(band);
    half3 tinted = mix(base, base * (half3(0.5) + tint.rgb), half(0.5));
    return half4(clamp(tinted, half3(0.0), half3(1.0)) * color.a, color.a);
}
