#version 440
// Partículas do Wallpaper Engine sem estado, calculadas inteiras na GPU.
// A malha é um GridMesh de 1 linha com 4 colunas por partícula: as colunas 0/1 são as bordas
// esquerda/direita do quad; 2 e 3 colapsam no meio da borda direita desta partícula e da borda
// esquerda da próxima, de modo que os quads "entre" partículas têm área zero.
layout(location = 0) in vec4 qt_Vertex;
layout(location = 1) in vec2 qt_MultiTexCoord0;

layout(location = 0) out vec2 vTex;
layout(location = 1) out vec4 vCor;

layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    float tempo;
    float colunas;
    vec4 emissao;      // n máx, taxa (/s), vida mín, vida máx
    vec4 forma;        // centro x, centro y, meia largura, meia altura
    vec4 forma2;       // tipo (0 caixa, 1 elipse), distância mínima (fração), rajada, 0
    vec4 vel;          // vx mín, vy mín, vx máx, vy máx
    vec4 vel2;         // radial mín, radial máx, gravidade x, gravidade y
    vec4 vel3;         // arrasto, turbulência velocidade, turbulência escala, 0
    vec4 tam;          // mín, máx, expoente, 0
    vec4 tamMuda;      // início, fim, tempoIni, tempoFim
    vec4 oscTam;       // freq, escalaMin, escalaMax, ligado
    vec4 corMin;
    vec4 corMax;
    vec4 corMuda0;     // rgb, ligado
    vec4 corMuda1;
    vec4 alfa;         // mín, máx, fadeIn, fadeOut
    vec4 oscAlfa;      // freqMín, freqMáx, escalaMín, escalaMáx
    vec4 oscPos;       // freqMín, freqMáx, escalaMín, escalaMáx
    vec4 rot;          // mín, máx, velAng mín, velAng máx
    vec4 trilha;       // comprimento(s), máx px, mín px, ligado
    vec4 quadros;      // colunas, linhas, total, fps (0 = ao longo da vida)
    float aditivo;
};

float h(float n) { return fract(sin(n * 12.9898 + 78.233) * 43758.5453); }

struct P { vec2 c; vec2 eixoX; vec2 eixoY; vec4 cor; vec2 tex0; vec2 tex1; };

P particula(float i) {
    P p;
    float n = max(emissao.x, 1.0);
    float taxa = max(emissao.y, 0.0001);
    float periodo = max(n / taxa, emissao.w);
    // nascimento da partícula i no ciclo atual
    float fase = i / taxa;
    float agora = tempo + periodo;                 // já "aquecido": começa em regime
    float ciclo = floor((agora - fase) / periodo);
    float idade = agora - fase - ciclo * periodo;
    float s = i * 1.618 + ciclo * 97.13;          // semente por partícula/ciclo
    float vida = mix(emissao.z, emissao.w, h(s + 1.0));
    float t = idade / max(vida, 0.001);
    bool viva = t <= 1.0 && i < n;
    if (forma2.z > 0.5)                            // rajada: nasce tudo de uma vez e não repete
        viva = i < n && tempo <= vida;
    if (forma2.z > 0.5) { idade = tempo; t = idade / max(vida, 0.001); }

    // posição inicial dentro da forma
    vec2 r2 = vec2(h(s + 2.0), h(s + 3.0));
    vec2 o;
    if (forma2.x > 0.5) {
        float ang = r2.x * 6.2831853;
        float rad = mix(forma2.y, 1.0, sqrt(r2.y));
        o = vec2(cos(ang), sin(ang)) * rad;
    } else {
        o = r2 * 2.0 - 1.0;
    }
    vec2 pos0 = forma.xy + o * forma.zw;

    // velocidade
    vec2 v = mix(vel.xy, vel.zw, vec2(h(s + 4.0), h(s + 5.0)));
    float radial = mix(vel2.x, vel2.y, h(s + 6.0));
    if (radial != 0.0) {
        vec2 d = length(o) > 0.0001 ? normalize(o) : vec2(cos(r2.x * 6.28), sin(r2.x * 6.28));
        v += d * radial;
    }
    vec2 g = vel2.zw;
    float drag = vel3.x;
    vec2 pos;
    vec2 vAtual;
    if (drag > 0.0001) {
        float e = exp(-drag * idade);
        pos = pos0 + (v - g / drag) * (1.0 - e) / drag + g * idade / drag;
        vAtual = (v - g / drag) * e + g / drag;
    } else {
        pos = pos0 + v * idade + 0.5 * g * idade * idade;
        vAtual = v + g * idade;
    }
    // turbulência / oscilação de posição (somas de senos com fase por partícula)
    if (vel3.y > 0.0) {
        float ts = max(vel3.z, 0.01);
        pos += vel3.y * vec2(sin(idade * ts * 1.3 + h(s + 7.0) * 6.28) + 0.5 * sin(idade * ts * 2.9 + h(s + 8.0) * 6.28),
                             cos(idade * ts * 1.1 + h(s + 9.0) * 6.28) + 0.5 * cos(idade * ts * 2.3 + h(s + 10.0) * 6.28)) / ts;
    }
    if (oscPos.w > 0.0) {
        float f = mix(oscPos.x, oscPos.y, h(s + 11.0));
        float a = mix(oscPos.z, oscPos.w, h(s + 12.0));
        pos += a * vec2(sin(idade * f * 6.2831853 + h(s + 13.0) * 6.28), cos(idade * f * 6.2831853 + h(s + 14.0) * 6.28));
    }

    // tamanho
    float sz = mix(tam.x, tam.y, pow(h(s + 15.0), max(tam.z, 0.01)));
    float k = clamp((t - tamMuda.z) / max(0.0001, tamMuda.w - tamMuda.z), 0.0, 1.0);
    sz *= mix(tamMuda.x, tamMuda.y, k);
    if (oscTam.w > 0.5)
        sz *= mix(oscTam.y, oscTam.z, 0.5 + 0.5 * sin(idade * oscTam.x * 6.2831853 + h(s + 16.0) * 6.28));
    if (!viva)
        sz = 0.0;

    // orientação
    if (trilha.w > 0.5) {
        float vl = length(vAtual);
        vec2 dir = vl > 0.0001 ? vAtual / vl : vec2(0.0, 1.0);
        float comp = clamp(vl * trilha.x, trilha.z, trilha.y);
        comp = max(comp, sz);
        p.eixoX = vec2(-dir.y, dir.x) * sz * 0.5;
        p.eixoY = dir * comp * 0.5;
        p.c = pos - dir * comp * 0.5;
    } else {
        float ang = mix(rot.x, rot.y, h(s + 17.0)) + mix(rot.z, rot.w, h(s + 18.0)) * idade;
        float c = cos(ang), sn = sin(ang);
        p.eixoX = vec2(c, sn) * sz * 0.5;
        p.eixoY = vec2(-sn, c) * sz * 0.5;
        p.c = pos;
    }

    // cor/alfa
    vec3 cor = mix(corMin.rgb, corMax.rgb, h(s + 19.0));
    if (corMuda0.w > 0.5)
        cor *= mix(corMuda0.rgb, corMuda1.rgb, clamp(t, 0.0, 1.0));
    float a = mix(alfa.x, alfa.y, h(s + 20.0));
    if (alfa.z > 0.0)
        a *= smoothstep(0.0, alfa.z, t);
    if (alfa.w < 1.0)
        a *= 1.0 - smoothstep(alfa.w, 1.0, t);
    if (oscAlfa.y > 0.0) {
        float f = mix(oscAlfa.x, oscAlfa.y, h(s + 21.0));
        a *= mix(oscAlfa.z, oscAlfa.w, 0.5 + 0.5 * sin(idade * f * 6.2831853 + h(s + 22.0) * 6.28));
    }
    p.cor = vec4(cor, a);

    // quadro da folha de animação
    float total = max(quadros.z, 1.0);
    float q = quadros.w > 0.0 ? floor(idade * quadros.w) : floor(clamp(t, 0.0, 0.9999) * total);
    q = mod(q, total);
    vec2 tamQ = vec2(1.0 / max(quadros.x, 1.0), 1.0 / max(quadros.y, 1.0));
    p.tex0 = vec2(mod(q, max(quadros.x, 1.0)), floor(q / max(quadros.x, 1.0))) * tamQ;
    p.tex1 = p.tex0 + tamQ;
    return p;
}

void main() {
    float col = floor(qt_MultiTexCoord0.x * colunas + 0.5);
    float linha = qt_MultiTexCoord0.y > 0.5 ? 1.0 : -1.0;
    float i = floor(col / 4.0);
    float k = col - i * 4.0;
    vec2 pos;
    if (k < 2.5) {
        P p = particula(i);
        float lado = k < 0.5 ? -1.0 : 1.0;
        if (k > 1.5) linha = 0.0;   // meio da borda direita
        pos = p.c + p.eixoX * lado + p.eixoY * linha;
        vTex = vec2(lado > 0.0 ? p.tex1.x : p.tex0.x, linha > 0.0 ? p.tex1.y : p.tex0.y);
        vCor = p.cor;
    } else {
        P p = particula(i + 1.0);   // meio da borda esquerda da próxima
        pos = p.c - p.eixoX;
        vTex = p.tex0;
        vCor = vec4(0.0);
    }
    gl_Position = qt_Matrix * vec4(pos, 0.0, 1.0);
}
