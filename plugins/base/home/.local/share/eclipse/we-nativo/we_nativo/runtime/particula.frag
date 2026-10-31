#version 440
layout(location = 0) in vec2 vTex;
layout(location = 1) in vec4 vCor;
layout(location = 0) out vec4 fragColor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float tempo;
    float colunas;
    vec4 emissao;
    vec4 forma;
    vec4 forma2;
    vec4 vel;
    vec4 vel2;
    vec4 vel3;
    vec4 tam;
    vec4 tamMuda;
    vec4 oscTam;
    vec4 corMin;
    vec4 corMax;
    vec4 corMuda0;
    vec4 corMuda1;
    vec4 alfa;
    vec4 oscAlfa;
    vec4 oscPos;
    vec4 rot;
    vec4 trilha;
    vec4 quadros;
    float aditivo;
};
layout(binding = 1) uniform sampler2D source;

void main() {
    vec4 tx = texture(source, vTex);          // já pré-multiplicada
    float a = clamp(vCor.a, 0.0, 1.0) * qt_Opacity;
    vec4 c = vec4(tx.rgb * vCor.rgb, tx.a) * a;
    if (aditivo > 0.5)
        c.a = 0.0;                            // soma no blend pré-multiplicado do Qt
    fragColor = c;
}
