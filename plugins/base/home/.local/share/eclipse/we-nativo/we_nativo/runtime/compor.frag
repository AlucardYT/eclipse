#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec3 cor;
    float brilho;
    float aditivo;
};
layout(binding = 1) uniform sampler2D source;
void main() {
    vec4 c = texture(source, qt_TexCoord0);
    c.rgb *= cor * brilho;
    if (aditivo > 0.5)
        c.a = 0.0;
    fragColor = c * qt_Opacity;
}
