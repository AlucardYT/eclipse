#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 accent;
    float mode;
    float saturation;
};
layout(binding = 1) uniform sampler2D source;

vec3 rgb2hsl(vec3 c) {
    float mx = max(c.r, max(c.g, c.b));
    float mn = min(c.r, min(c.g, c.b));
    float l = (mx + mn) * 0.5;
    float d = mx - mn;
    if (d < 1e-5) return vec3(0.0, 0.0, l);
    float s = l > 0.5 ? d / (2.0 - mx - mn) : d / (mx + mn);
    float h;
    if (mx == c.r) h = (c.g - c.b) / d + (c.g < c.b ? 6.0 : 0.0);
    else if (mx == c.g) h = (c.b - c.r) / d + 2.0;
    else h = (c.r - c.g) / d + 4.0;
    return vec3(h / 6.0, s, l);
}

float hue2rgb(float p, float q, float t) {
    if (t < 0.0) t += 1.0;
    if (t > 1.0) t -= 1.0;
    if (t < 1.0 / 6.0) return p + (q - p) * 6.0 * t;
    if (t < 0.5) return q;
    if (t < 2.0 / 3.0) return p + (q - p) * (2.0 / 3.0 - t) * 6.0;
    return p;
}

vec3 hsl2rgb(vec3 hsl) {
    if (hsl.y < 1e-5) return vec3(hsl.z);
    float q = hsl.z < 0.5 ? hsl.z * (1.0 + hsl.y) : hsl.z + hsl.y - hsl.z * hsl.y;
    float p = 2.0 * hsl.z - q;
    return vec3(hue2rgb(p, q, hsl.x + 1.0 / 3.0), hue2rgb(p, q, hsl.x), hue2rgb(p, q, hsl.x - 1.0 / 3.0));
}

float satFor(float chroma, float l) {
    return clamp(chroma / max(1e-4, 1.0 - abs(2.0 * l - 1.0)), 0.0, 1.0);
}

void main() {
    vec4 c = texture(source, qt_TexCoord0);
    if (c.a < 1e-4) { fragColor = vec4(0.0); return; }
    vec3 rgb = c.rgb / c.a;
    vec3 hsl = rgb2hsl(rgb);
    vec3 acc = rgb2hsl(accent.rgb);
    float w = smoothstep(0.04, 0.18, hsl.y);
    float accC = max(accent.r, max(accent.g, accent.b)) - min(accent.r, min(accent.g, accent.b));
    float pixC = hsl.y * (1.0 - abs(2.0 * hsl.z - 1.0));
    vec3 outRgb = rgb;

    if (mode < 0.5) {
        outRgb = rgb;
    } else if (mode < 1.5) {
        float t = smoothstep(0.05, 0.9, qt_TexCoord0.y);
        float l = hsl.z * mix(0.8, 1.0, t);
        vec3 tinted = hsl2rgb(vec3(acc.x, satFor(mix(0.03, max(accC, 0.08), t), l), l));
        outRgb = mix(rgb, tinted, w);
    } else if (mode < 2.5) {
        vec3 tinted = hsl2rgb(vec3(acc.x, satFor(mix(pixC, accC, 0.8), hsl.z), hsl.z));
        outRgb = mix(rgb, tinted, w);
    } else if (mode < 3.5) {
        float l = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
        outRgb = hsl2rgb(vec3(acc.x, acc.y, mix(0.12, 0.92, l)));
    } else {
        float l = dot(rgb, vec3(0.2126, 0.7152, 0.0722));
        outRgb = vec3(l);
    }

    float lum = dot(outRgb, vec3(0.2126, 0.7152, 0.0722));
    outRgb = clamp(mix(vec3(lum), outRgb, saturation), 0.0, 1.0);

    fragColor = vec4(outRgb * c.a, c.a) * qt_Opacity;
}
