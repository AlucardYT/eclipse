"""Tradução de shaders do Wallpaper Engine (GLSL "estilo HLSL") para GLSL 440 do Qt
(ShaderEffect) e compilação com qsb.

Um passe de efeito do WE vira um par .vert/.frag:
- uniforms soltos → um único bloco std140 (igual nos dois estágios, como o Qt exige),
  começando por qt_Matrix/qt_Opacity;
- samplers → layout(binding=N);
- attribute a_Position/a_TexCoord → qt_Vertex/qt_MultiTexCoord0;
- varying → in/out com location;
- arrays float[N] (espectro de áudio) → N/4 vec4 no bloco, copiados para um array global.
"""
import hashlib, json, os, re, subprocess
from pathlib import Path

QSB = "/usr/lib/qt6/bin/qsb"

PRELUDIO = r"""
#define texSample2D(s, uv) we_unpm(texture(s, uv))
#define texSample2DLod(s, uv, l) we_unpm(textureLod(s, uv, l))
#define frac fract
#define lerp mix
#define saturate(x) clamp((x), 0.0, 1.0)
#define CAST2(x) vec2(x)
#define CAST3(x) vec3(x)
#define CAST4(x) vec4(x)
#define CAST3X3(x) mat3(x)
#define mul(x, y) ((y) * (x))
#define atan2 atan
#define fmod mod
#define ddx dFdx
#define ddy dFdy
#define rsqrt inversesqrt
#define float1 float
#define float2 vec2
#define float3 vec3
#define float4 vec4
#define float2x2 mat2
#define float3x3 mat3
#define float4x4 mat4
#define GLSL 1
"""

TIPOS_QML = {
    "float": "real", "int": "int", "uint": "int", "bool": "bool",
    "vec2": "point", "vec3": "vector3d", "vec4": "vector4d", "mat4": "matrix4x4",
}


def _json_comentario(linha):
    i = linha.find("//")
    if i < 0:
        return None
    t = linha[i + 2:].strip()
    if not t.startswith("{"):
        return None
    try:
        return json.loads(t)
    except Exception:
        # alguns têm vírgula sobrando / aspas estranhas
        try:
            return json.loads(re.sub(r",\s*}", "}", t))
        except Exception:
            return None


class FonteShader:
    """Acha arquivos .vert/.frag/.h nas pastas de busca (projeto, efeito, assets)."""

    def __init__(self, ler):
        self.ler = ler  # ler(caminho_relativo) -> bytes | None

    def texto(self, rel):
        b = self.ler(rel)
        return None if b is None else b.decode("utf-8", "replace")

    def expandir(self, texto, vistos=None):
        vistos = set() if vistos is None else vistos
        saida = []
        for linha in texto.splitlines():
            m = re.match(r'\s*#include\s+"([^"]+)"', linha)
            if m:
                nome = m.group(1)
                if nome in vistos:
                    continue
                vistos.add(nome)
                inc = self.texto("shaders/" + nome)
                if inc is None:
                    raise FileNotFoundError("include " + nome)
                saida.append(self.expandir(inc, vistos))
            else:
                saida.append(linha)
        return "\n".join(saida)


def metadados(texto):
    """[COMBO] e anotações de uniforms do código cru."""
    combos, uniforms = {}, {}
    for linha in texto.splitlines():
        s = linha.strip()
        if s.startswith("// [COMBO]"):
            try:
                c = json.loads(s[len("// [COMBO]"):].strip())
                combos[c["combo"]] = c
            except Exception:
                pass
            continue
        m = re.match(r"\s*uniform\s+(?:lowp\s+|mediump\s+|highp\s+)?(\w+)\s+(\w+)(\s*\[\s*\w+\s*\])?\s*;", linha)
        if m:
            meta = _json_comentario(linha) or {}
            uniforms.setdefault(m.group(2), {}).update({"tipo": m.group(1), **meta})
    return combos, uniforms


RESERVADAS = ("sample", "input", "output", "filter", "active", "common", "partition", "buffer", "shared",
              "smooth", "flat", "patch", "subroutine", "precise", "coherent", "resource", "superp", "half",
              "fixed", "unsigned", "cast", "namespace", "using", "inline", "public", "static", "extern",
              "external", "interface", "long", "short", "template", "this", "packed", "goto", "sizeof",
              "union", "enum", "class", "typedef", "noinline", "volatile", "restrict", "readonly", "writeonly")
RE_RESERV = re.compile(r"\b(" + "|".join(RESERVADAS) + r")\b")


def _limpar(texto):
    """Conserta o que o compilador do WE tolera: #endif sobrando, palavras reservadas do GLSL 4."""
    linhas, prof = [], 0
    for l in texto.splitlines():
        s = l.strip()
        if re.match(r"#\s*if", s):
            prof += 1
        elif re.match(r"#\s*endif", s):
            if prof == 0:
                continue
            prof -= 1
        linhas.append(l)
    texto = "\n".join(linhas)
    texto = RE_RESERV.sub(r"we_\1", texto)
    if not re.search(r"\bfloat\s+log10\s*\(", texto):
        texto = "#define log10(x) (log2(x) * 0.30102999566)\n" + texto
    return texto


def preprocessar(texto, defines):
    texto = _limpar(texto)
    args = ["cpp", "-P", "-undef", "-nostdinc", "-x", "c", "-w"]
    for k, v in defines.items():
        args.append(f"-D{k}={v}")
    r = subprocess.run(args, input=PRELUDIO + "\n" + texto, capture_output=True, text=True)
    if r.returncode != 0:
        raise RuntimeError("cpp: " + r.stderr[:500])
    return r.stdout


RE_DECL = re.compile(
    r"^\s*(uniform|attribute|varying)\s+(?:(?:lowp|mediump|highp|flat|centroid)\s+)*(\w+)\s+(\w+)\s*(\[\s*(\d+)\s*\])?\s*;\s*$",
    re.M)


def _analisar(codigo):
    decl = {"uniform": {}, "attribute": {}, "varying": {}}
    for m in RE_DECL.finditer(codigo):
        tipo, nome, n = m.group(2), m.group(3), m.group(5)
        decl[m.group(1)][nome] = (tipo, int(n) if n else 0)
    corpo = RE_DECL.sub("", codigo)
    return decl, corpo


# uniforms que o motor preenche (fora disso, valor do material/padrão)
SISTEMA = {
    "g_Time", "g_Daytime", "g_PointerPosition", "g_PointerPositionLast", "g_TexelSize", "g_TexelSizeHalf",
    "g_Screen", "g_ParallaxPosition", "g_EyePosition", "g_Frametime",
}


def traduzir(vert_src, frag_src, defines):
    """Devolve (vert440, frag440, uniforms{nome:(tipo,n)}, samplers{nome:binding})."""
    v = preprocessar(vert_src, defines)
    f = preprocessar(frag_src, defines)
    dv, cv = _analisar(v)
    df, cf = _analisar(f)

    uniforms = {}
    for d in (dv["uniform"], df["uniform"]):
        uniforms.update(d)
    samplers = sorted(n for n, (t, _) in uniforms.items() if t.startswith("sampler"))
    blocos = {n: tn for n, tn in uniforms.items() if not n.startswith("g_ModelViewProjectionMatrix")
              and not uniforms[n][0].startswith("sampler")}
    binding = {n: i + 1 for i, n in enumerate(samplers)}

    linhas_bloco = ["mat4 qt_Matrix;", "float qt_Opacity;"]
    arrays = []
    for n, (t, k) in blocos.items():
        if k:
            if t != "float" or k % 4:
                # raro (luzes); vira constante zerada
                arrays.append((n, t, k, None))
                continue
            for i in range(k // 4):
                linhas_bloco.append(f"vec4 {n}_v{i};")
            arrays.append((n, t, k, k // 4))
        else:
            linhas_bloco.append(f"{t} {n};")
    bloco = "layout(std140, binding = 0) uniform buf {\n    " + "\n    ".join(linhas_bloco) + "\n};\n"
    samp = "".join(f"layout(binding = {binding[n]}) uniform {uniforms[n][0]} {n};\n" for n in samplers)

    globais_arr, init_arr = "vec4 we_unpm(vec4 c) { return c.a > 0.0001 ? vec4(c.rgb / c.a, c.a) : vec4(0.0); }\n", ""
    for n, t, k, nv in arrays:
        globais_arr += f"{t} {n}[{k}];\n"
        if nv:
            init_arr += "".join(f"    {n}[{i}] = {n}_v{i // 4}.{'xyzw'[i % 4]};\n" for i in range(k))
        else:
            init_arr += f"    for (int i = 0; i < {k}; ++i) {n}[i] = {t}(0);\n"

    # varyings: mesma location e mesmo nome nos dois lados (no GL o link é por nome).
    # Arrays viram um varying por elemento; o código usa globais copiadas de/para eles.
    nomes_var = sorted(set(dv["varying"]) | set(df["varying"]))
    tipo_var = {n: (dv["varying"].get(n) or df["varying"].get(n)) for n in nomes_var}
    slots = []  # (nome_io, tipo, expr_global)
    for n in nomes_var:
        t, k = tipo_var[n]
        if k:
            for i in range(k):
                slots.append((f"we_io_{n}_{i}", t, f"{n}[{i}]"))
        else:
            slots.append((f"we_io_{n}", t, n))
    decl_io = {"in": "", "out": ""}
    pos = 0
    for nome_io, t, _ in slots:
        for lado in decl_io:
            decl_io[lado] += f"layout(location = {pos}) {lado} {t} {nome_io};\n"
        pos += 4 if t.startswith("mat4") else 3 if t.startswith("mat3") else 2 if t.startswith("mat2") else 1
    glob_var = "".join(f"{t} {n}{f'[{k}]' if k else ''};\n" for n, (t, k) in tipo_var.items())
    sai_v = "".join(f"    {io} = {g};\n" for io, _, g in slots)
    ent_f = "".join(f"    {g} = {io};\n" for io, _, g in slots)

    cab = "#version 440\n"
    macros = "#define g_ModelViewProjectionMatrix qt_Matrix\n#define g_ModelViewProjectionMatrixInverse inverse(qt_Matrix)\n"

    attrs = ""
    init_attr = ""
    clip = not re.search(r"\bg_ModelViewProjectionMatrix\b", cv)
    for n, (t, _) in dv["attribute"].items():
        attrs += f"{t} {n};\n"
        if n == "a_Position":
            if clip:
                # o shader escreve a_Position direto em gl_Position (quad em espaço de recorte)
                init_attr += f"    {n} = {t}(vec3(qt_MultiTexCoord0.x * 2.0 - 1.0, 1.0 - qt_MultiTexCoord0.y * 2.0, 0.0){', 1.0' if t == 'vec4' else ''});\n"
            else:
                init_attr += f"    {n} = {t}(qt_Vertex.xyz);\n" if t == "vec3" else f"    {n} = qt_Vertex;\n"
        elif n == "a_TexCoord":
            init_attr += f"    {n} = {t}(qt_MultiTexCoord0{', 0.0, 0.0' if t == 'vec4' else ', 0.0' if t == 'vec3' else ''});\n"
        else:
            init_attr += f"    {n} = {t}(0);\n"
    cv = re.sub(r"\bvoid\s+main\s*\(\s*(void)?\s*\)", "void we_main()", cv)
    vert = (cab + macros + "#define fwidth(x) (0.0 * (x))\n#define dFdx(x) (0.0 * (x))\n#define dFdy(x) (0.0 * (x))\n" +
            "layout(location = 0) in vec4 qt_Vertex;\nlayout(location = 1) in vec2 qt_MultiTexCoord0;\n" +
            decl_io["out"] + glob_var + bloco + samp + globais_arr + attrs +
            "out gl_PerVertex { vec4 gl_Position; };\n" + cv +
            "\nvoid main() {\n" + init_arr + init_attr + "    we_main();\n" +
            ("    gl_Position = qt_Matrix * qt_Vertex;\n" if clip else "") + sai_v + "}\n")

    cf = re.sub(r"\bvoid\s+main\s*\(\s*(void)?\s*\)", "void we_main()", cf)
    cf = re.sub(r"\bgl_FragColor\b", "we_FragColor", cf)
    frag = (cab + macros + decl_io["in"] + glob_var + "layout(location = 0) out vec4 fragColor;\n" +
            bloco + samp + globais_arr + "vec4 we_FragColor;\n" + cf +
            "\nvoid main() {\n" + init_arr + ent_f + "    we_FragColor = vec4(0.0);\n    we_main();\n"
            "    vec4 c = we_FragColor;\n    c.a = clamp(c.a, 0.0, 1.0);\n    fragColor = vec4(c.rgb * c.a, c.a) * qt_Opacity;\n}\n")

    tipos = {}
    for n, (t, k) in blocos.items():
        if k and t == "float" and k % 4 == 0:
            for i in range(k // 4):
                tipos[f"{n}_v{i}"] = ("vec4", 0)
        elif not k:
            tipos[n] = (t, 0)
    return vert, frag, tipos, binding


def compilar(codigo, saida):
    """GLSL 440 → .qsb (com cache por hash do código)."""
    saida = Path(saida)
    if saida.exists():
        return saida
    tmp = saida.with_suffix(saida.suffix + ".src")
    tmp.write_text(codigo)
    r = subprocess.run([QSB, "-O", "--glsl", "150", "--hlsl", "50", "--msl", "12",
                        "-o", str(saida), str(tmp)], capture_output=True, text=True)
    if r.returncode != 0:
        saida.unlink(missing_ok=True)
        raise RuntimeError("qsb: " + (r.stderr or r.stdout)[-1500:])
    tmp.unlink(missing_ok=True)
    return saida


def hash_codigo(*partes):
    return hashlib.sha1("\0".join(partes).encode()).hexdigest()[:16]
