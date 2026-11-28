#version 440
// tira o fundo (cartão) de um widget: a cor do cartão é conhecida; se ela for translúcida, separa
// exatamente o que foi desenhado por cima (desfaz a mistura); se for opaca, recorta por distância
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 fundo;
};
layout(binding = 1) uniform sampler2D source;

void main() {
    vec4 c = texture(source, qt_TexCoord0);
    float aB = fundo.a;
    vec4 r;
    if (aB < 0.97) {
        float af = clamp((c.a - aB) / (1.0 - aB), 0.0, 1.0);
        vec3 rgb = c.rgb - fundo.rgb * aB * (1.0 - af);
        r = af < 0.004 ? vec4(0.0) : vec4(clamp(rgb, vec3(0.0), vec3(af)), af);
    } else {
        if (c.a < 1e-4) { fragColor = vec4(0.0); return; }
        float d = length(c.rgb / c.a - fundo.rgb);
        float af = smoothstep(0.015, 0.10, d) * c.a;
        r = vec4(c.rgb / c.a * af, af);
    }
    fragColor = r * qt_Opacity;
}
