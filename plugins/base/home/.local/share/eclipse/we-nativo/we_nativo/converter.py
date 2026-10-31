#!/usr/bin/env python3
"""Converte uma cena do Wallpaper Engine (scene.pkg/scene.json) em uma cena QML nativa
para o Eclipse: ~/.cache/eclipse/wenativo/<id>/cena.qml (+ tex/, sh/, s/).

Uso: python3 -m we_nativo.converter <pasta-do-projeto|id> [...] [--forcar]
"""
import io, json, subprocess, math, os, re, shutil, sys, traceback
from pathlib import Path

from PIL import Image

from . import pkgtex, shaders

ASSETS = Path.home() / ".local/share/Steam/steamapps/common/wallpaper_engine/assets"
WORKSHOP = Path.home() / ".local/share/Steam/steamapps/workshop/content/431960"
CACHE = Path.home() / ".cache/eclipse/wenativo"
RUNTIME = Path(__file__).with_name("runtime")
VERSAO = 4


# propriedades do usuário da cena atual (project.json general.properties + ajustes do usuário)
PROPS = {}
AJUSTES = Path.home() / ".config/eclipse/wenativo"


def _prop(nome):
    if nome in PROPS:
        return PROPS[nome]
    return None


def val(x, padrao=None):
    """Propriedades podem vir como {"user":..., "value":...} ou {"script":..., "value":...}.
    "user" liga à propriedade do usuário: nome (usa o valor dela) ou {"name", "condition"}
    (verdadeiro quando a propriedade tem aquele valor, ex.: combo de fonte do relógio)."""
    if isinstance(x, dict):
        u = x.get("user")
        if isinstance(u, dict) and u.get("name"):
            v = _prop(u["name"])
            if v is not None:
                return str(v).lower() == str(u.get("condition")).lower()
        elif isinstance(u, str) and u:
            v = _prop(u)
            if v is not None:
                return v
        return x.get("value", padrao)
    return padrao if x is None else x


def carregar_props(proj):
    PROPS.clear()
    props = ((proj.projeto.get("general") or {}).get("properties") or {})
    for nome, d in props.items():
        if isinstance(d, dict) and "value" in d:
            PROPS[nome] = d["value"]
    f = AJUSTES / f"{proj.id}.json"
    if f.exists():
        try:
            PROPS.update((json.loads(f.read_text("utf-8")).get("propriedades") or {}))
        except Exception:
            pass


def vec(x, n=3, padrao=0.0):
    x = val(x)
    if x is None:
        return [padrao] * n
    if isinstance(x, (int, float)):
        return [float(x)] * n
    p = [float(t) for t in str(x).split()]
    while len(p) < n:
        p.append(padrao if len(p) else 0.0)
    return p[:n]


def qstr(s):
    return json.dumps(str(s), ensure_ascii=False)


def num(x):
    x = float(x)
    if math.isnan(x) or math.isinf(x):
        x = 0.0
    return repr(round(x, 6))


class Projeto:
    def __init__(self, pasta):
        self.dir = Path(pasta)
        self.id = self.dir.name
        self.pkg = {}
        for p in sorted(self.dir.glob("*.pkg")):
            for nome, dados in pkgtex.ler_pkg(p):
                self.pkg[nome.replace("\\", "/")] = dados
        self.projeto = json.loads(self.dir.joinpath("project.json").read_text("utf-8", "replace"))

    def ler(self, rel, extras=()):
        rel = rel.replace("\\", "/").lstrip("/")
        if rel in self.pkg:
            return self.pkg[rel]
        for base in (self.dir, *extras, ASSETS):
            f = Path(base) / rel
            if f.is_file():
                return f.read_bytes()
        return None

    def json(self, rel, extras=()):
        b = self.ler(rel, extras)
        if b is None:
            return None
        t = b.decode("utf-8", "replace").lstrip("﻿")
        try:
            return json.loads(t)
        except json.JSONDecodeError:
            return json.loads(re.sub(r",\s*([}\]])", r"\1", t))


class Conversor:
    def __init__(self, proj, saida):
        self.p = proj
        self.out = Path(saida)
        self.tex_cache = {}
        self.avisos = []
        self.sem_suporte = []
        self.qml = []
        self.scripts = []      # (id_modulo, arquivo)
        self.ticks = []        # código chamado a cada quadro (scripts)
        self.inits = []
        self.ids_objeto = {}   # id WE → id QML
        self.nomes = {}        # nome da camada → id QML
        self.n = 0
        self.usa_tempo = False
        self.usa_audio = False
        self.usa_mouse = False
        self.fontes = {}
        self.extras_passe = []

    # ------------------------------------------------------------ util
    def novo_id(self, pref):
        self.n += 1
        return f"{pref}{self.n}"

    def aviso(self, msg):
        if msg not in self.avisos:
            self.avisos.append(msg)

    # ------------------------------------------------------------ texturas
    def textura(self, nome, extras=()):
        """nome WE ('masks/x', 'util/noise', '_rt_...') → dict(url, w, h, tipo) ou None."""
        if not nome or nome.startswith("_rt_"):
            return None
        chave = nome
        if chave in self.tex_cache:
            return self.tex_cache[chave]
        info = None
        for rel in (f"materials/{nome}.tex", f"{nome}.tex", f"materials/{nome}"):
            b = self.p.ler(rel, extras)
            if b is None:
                continue
            try:
                info = self._salvar_tex(nome, b)
            except Exception as e:
                self.aviso(f"textura {nome}: {e}")
            break
        if info is None and not nome.endswith(".tex"):
            # imagens soltas (png/jpg) referenciadas direto
            for rel in (nome, f"materials/{nome}"):
                b = self.p.ler(rel, extras)
                if b is not None:
                    try:
                        im = Image.open(io.BytesIO(b))
                        arq = self._arq_tex(nome, "png")
                        im.save(self.out / arq)
                        info = {"url": arq, "w": im.width, "h": im.height, "tipo": "img"}
                    except Exception:
                        pass
                    break
        if info is None:
            self.aviso(f"textura não encontrada: {nome}")
        self.tex_cache[chave] = info
        return info

    def _arq_tex(self, nome, ext):
        base = re.sub(r"[^\w\-]+", "_", nome)[-80:]
        return f"tex/{base}.{ext}"

    def _salvar_tex(self, nome, dados):
        saidas = pkgtex.converter_tex(dados)
        (self.out / "tex").mkdir(exist_ok=True)
        # prioridade: vídeo > gif > imagem
        por_ext = {}
        for ext, b in saidas:
            por_ext.setdefault(ext.split(".")[-1], []).append(b)
        if "mp4" in por_ext:
            arq = self._arq_tex(nome, "mp4")
            (self.out / arq).write_bytes(por_ext["mp4"][0])
            return {"url": arq, "w": 0, "h": 0, "tipo": "video"}
        if "gif" in por_ext:
            arq = self._arq_tex(nome, "gif")
            (self.out / arq).write_bytes(por_ext["gif"][0])
            im = Image.open(io.BytesIO(por_ext["gif"][0]))
            info = {"url": arq, "w": im.width, "h": im.height, "tipo": "gif"}
            if "folha" in por_ext:
                meta, png = por_ext["folha"][0]
                arqf = self._arq_tex(nome + "_folha", "png")
                (self.out / arqf).write_bytes(png)
                info["folha"] = {"url": arqf, **json.loads(meta)}
            return info
        for ext in ("png", "jpg", "bmp", "tga", "webp", "tif"):
            if ext in por_ext:
                b = por_ext[ext][0]
                im = Image.open(io.BytesIO(b))
                if ext not in ("png", "jpg"):
                    buf = io.BytesIO(); im.save(buf, "PNG"); b = buf.getvalue(); ext = "png"
                arq = self._arq_tex(nome, ext)
                (self.out / arq).write_bytes(b)
                info = {"url": arq, "w": im.width, "h": im.height, "tipo": "img"}
                if "la" in por_ext:
                    arq_la = self._arq_tex(nome + "_la", "png")
                    (self.out / arq_la).write_bytes(por_ext["la"][0])
                    info["la"] = arq_la
                return info
        raise ValueError("sem imagem")

    # ------------------------------------------------------------ cena
    def converter(self):
        cena = self.p.json(self.p.projeto.get("file") or "scene.json")
        if cena is None:
            raise FileNotFoundError("scene.json")
        g = cena.get("general", {})
        orto = g.get("orthogonalprojection") or {}
        if orto.get("auto") or not orto.get("width"):
            self.aviso("projeção automática/perspectiva: usando 1920x1080")
            self.cw, self.ch = 1920, 1080
        else:
            self.cw, self.ch = int(orto["width"]), int(orto["height"])
        self.geral = g
        clear = vec(g.get("clearcolor"), 3, 0) if g.get("clearenabled", True) else [0, 0, 0]

        objetos = [o for o in cena.get("objects", []) if isinstance(o, dict)]
        self.por_id = {o.get("id"): o for o in objetos}

        corpo = []
        # pilha de grupos para camadas de composição (que capturam tudo que está embaixo)
        for o in objetos:
            try:
                q = self.objeto(o, corpo)
                if q:
                    corpo.append(q)
            except Exception as e:
                self.aviso(f"objeto {o.get('name')!r}: {e}")
                # mantém o id (filhos e scripts podem apontar pra ele)
                try:
                    self.scripts_de = lambda *a: None
                    corpo.append(self.no_vazio(o))
                finally:
                    del self.scripts_de
                if os.environ.get("WENATIVO_DEBUG"):
                    traceback.print_exc()

        par = g.get("cameraparallax", False)
        self.paralaxe = bool(val(par))
        cab = self.cabecalho(clear)
        qml = cab + "\n".join(corpo) + self.rodape()
        (self.out / "cena.qml").write_text(qml, "utf-8")

        info = {
            "versao": VERSAO, "id": self.p.id, "titulo": self.p.projeto.get("title", ""),
            "largura": self.cw, "altura": self.ch, "avisos": self.avisos,
            "semSuporte": self.sem_suporte, "tempo": self.usa_tempo, "audio": self.usa_audio,
            "mouse": self.usa_mouse or self.paralaxe,
        }
        (self.out / "info.json").write_text(json.dumps(info, ensure_ascii=False, indent=1), "utf-8")
        return info

    def cabecalho(self, clear):
        imports = ["import QtQuick", "import QtQuick.Particles", "import QtMultimedia",
                   'import "rt/we.mjs" as WE']
        for mid, arq in self.scripts:
            imports.append(f'import "{arq}" as {mid}')
        g = self.geral
        return "\n".join(imports) + f"""

Item {{
    id: cena
    width: {self.cw}
    height: {self.ch}
    clip: true
    // preenchidos pelo Eclipse (CenaNativa.qml)
    property real tempo: 0
    property real dt: 0.016
    property point mouse: Qt.point(0.5, 0.5)
    property point mouseSuave: Qt.point(0.5, 0.5)
    property var espectro: null
    property real volume: 1
    property bool mudo: false
    property bool rodando: true
    // escala tela/cena (o Eclipse preenche); texturas intermediárias usam isso
    property real resolucao: 1
    readonly property real diaHora: {{ const d = new Date(); return (d.getHours() * 3600 + d.getMinutes() * 60 + d.getSeconds()) / 86400; }}
    readonly property bool paralaxe: {"true" if val(g.get("cameraparallax")) else "false"}
    readonly property real paralaxeQtd: {num(val(g.get("cameraparallaxamount"), 0.5))}
    readonly property real paralaxeMouse: {num(val(g.get("cameraparallaxmouseinfluence"), 0.5))}
    readonly property real paralaxeAtraso: {num(val(g.get("cameraparallaxdelay"), 0.1))}
    readonly property bool usaTempo: {"true" if self.usa_tempo or self.ticks else "false"}
    readonly property bool usaScripts: {"true" if self.ticks else "false"}
    readonly property bool usaAudio: {"true" if self.usa_audio else "false"}

    function aud(res, lado, i) {{
        const e = cena.espectro;
        if (!e) return Qt.vector4d(0, 0, 0, 0);
        const a = (lado === 0 ? e.left : e.right) || e.left || [];
        const k = i * 4, n = a.length || 1, f = n / res;
        const v = j => a[Math.min(n - 1, Math.floor((k + j) * f))] || 0;
        return Qt.vector4d(v(0), v(1), v(2), v(3));
    }}
    function mx(dx) {{ return cena.paralaxe ? (cena.mouseSuave.x - 0.5) * cena.paralaxeQtd * cena.paralaxeMouse * dx * {num(self.cw * 0.1)} : 0; }}
    function my(dy) {{ return cena.paralaxe ? (cena.mouseSuave.y - 0.5) * cena.paralaxeQtd * cena.paralaxeMouse * dy * {num(self.ch * 0.1)} : 0; }}
    function camada(nome) {{ return cena.camadas[nome] || null; }}
    property var camadas: ({{}})

    ShaderEffectSource {{ id: vazio; width: 1; height: 1; visible: false; sourceItem: Item {{ width: 1; height: 1 }} }}
    Rectangle {{ anchors.fill: parent; color: Qt.rgba({num(clear[0])}, {num(clear[1])}, {num(clear[2])}, 1) }}

"""

    def rodape(self):
        inits = "\n".join("        " + l for l in self.inits)
        ticks = "\n".join("        " + l for l in self.ticks)
        reg = ",\n".join(f"            {qstr(n)}: {i}" for n, i in self.nomes.items())
        return f"""
    function tickScripts() {{
        WE.quadro(cena.tempo, cena.dt, cena.mouse, cena.espectro);
{ticks}
    }}
    Component.onCompleted: {{
        cena.camadas = {{
{reg}
        }};
        WE.iniciar(cena, {self.cw}, {self.ch});
{inits}
    }}
}}
"""

    # ------------------------------------------------------------ objetos
    def objeto(self, o, corpo):
        if o.get("image"):
            return self.camada_imagem(o, corpo)
        if "text" in o and o.get("text") is not None:
            return self.camada_texto(o)
        if o.get("particle"):
            return self.particulas(o)
        if o.get("sound"):
            return self.som(o)
        if o.get("model") or o.get("light"):
            self.sem_suporte.append("modelo 3D/luz: " + str(o.get("name")))
            return self.no_vazio(o)
        # grupos/objetos vazios: só transformação (pais de outros)
        return self.no_vazio(o)

    def transformacao(self, o, qid, w, h, ancora="center"):
        """Propriedades de posição/escala/rotação (locais + absolutas, encadeadas no pai)."""
        org = vec(o.get("origin"), 3)
        esc = vec(o.get("scale"), 3, 1.0)
        ang = vec(o.get("angles"), 3)
        par = vec(o.get("parallaxDepth"), 2, 1.0) if o.get("parallaxDepth") is not None else [1.0, 1.0]
        pai = self.ids_objeto.get(o.get("parent"))
        if o.get("parent") in getattr(self, "no_modelo", {}):
            pai = self.ossos_no.get((o.get("parent"), o.get("attachment"))) or self.no_modelo[o.get("parent")]
        vis = val(o.get("visible"), True)
        alpha = val(o.get("alpha"), 1.0)
        dx, dy = 0.0, 0.0
        # alinhamento: origem é o ponto indicado, não o centro
        al = str(val(o.get("alignment"), "center") or "center").lower()
        if "left" in al: dx = w / 2
        if "right" in al: dx = -w / 2
        if "top" in al: dy = -h / 2
        if "bottom" in al: dy = h / 2
        P = pai or "null"
        linhas = f"""
        property real ox: {num(org[0])}
        property real oy: {num(org[1])}
        property real sx: {num(esc[0])}
        property real sy: {num(esc[1])}
        property real rz: {num(ang[2])}
        property bool vis: {"true" if vis else "false"}
        property real alfa: {num(alpha)}
        property real pdx: {num(par[0])}
        property real pdy: {num(par[1])}
        readonly property var pai: {P}
        readonly property real ar: (pai ? pai.ar : 0) + rz
        readonly property real asx: (pai ? pai.asx : 1) * sx
        readonly property real asy: (pai ? pai.asy : 1) * sy
        readonly property real ax: pai ? pai.ax + (ox * Math.cos(pai.ar) - oy * Math.sin(pai.ar)) * pai.asx : ox
        readonly property real ay: pai ? pai.ay + (ox * Math.sin(pai.ar) + oy * Math.cos(pai.ar)) * pai.asy : oy
        readonly property bool avis: vis && (pai ? pai.avis : true)"""
        pos = f"""
        x: ax - width / 2 + {num(dx)} + cena.mx(pdx)
        y: cena.height - ay - height / 2 + {num(dy)} + cena.my(pdy)
        width: {num(w)}
        height: {num(h)}
        visible: avis
        opacity: alfa
        transform: [
            Scale {{ origin.x: {num(w / 2 - dx)}; origin.y: {num(h / 2 - dy)}; xScale: {qid}.asx; yScale: {qid}.asy }},
            Rotation {{ origin.x: {num(w / 2 - dx)}; origin.y: {num(h / 2 - dy)}; angle: -{qid}.ar * 180 / Math.PI }}
        ]"""
        self.registrar(o, qid)
        self.scripts_de(o, qid)
        return linhas + pos

    def registrar(self, o, qid):
        self.ids_objeto[o.get("id")] = qid
        nome = o.get("name")
        self.nome_obj = getattr(self, "nome_obj", {})
        if nome and (nome not in self.nomes or self.nome_obj.get(nome) == o.get("id")):
            self.nomes[nome] = qid
            self.nome_obj[nome] = o.get("id")

    def no_vazio(self, o):
        qid = self.novo_id("o")
        t = self.transformacao(o, qid, 0, 0)
        return f"    Item {{\n        id: {qid}{t}\n    }}\n"

    # ------------------------------------------------------------ imagem
    def camada_imagem(self, o, corpo):
        modelo = self.p.json(o["image"])
        if modelo is None:
            raise FileNotFoundError(o["image"])
        mat = self.p.json(modelo.get("material", "")) if modelo.get("material") else None
        passe = (mat or {}).get("passes", [{}])[0] if mat else {}
        shader = passe.get("shader", "")
        tamanho = vec(o.get("size"), 2) if o.get("size") is not None else None
        qid = self.novo_id("o")

        captura = modelo.get("fullscreen") or modelo.get("passthrough") or shader in ("composelayer", "passthrough")
        solido = modelo.get("solidlayer") or shader == "flat"

        tela_cheia = False
        if captura:
            vis = o.get("visible")
            tem_efeito = any(val(e.get("visible"), True) for e in (o.get("effects") or []) if isinstance(e, dict))
            if (vis is False or (isinstance(vis, dict) and not isinstance(vis.get("script"), str) and not val(vis, True))) or not tem_efeito:
                # camada de composição escondida ou sem efeito: não muda nada na imagem
                return self.no_vazio(o)
            # embrulha tudo que já foi desenhado num grupo; a camada copia a região dela
            gid = self.novo_id("g")
            antes = "\n".join(corpo)
            corpo.clear()
            corpo.append(f"    Item {{\n        id: {gid}\n        width: {self.cw}; height: {self.ch}\n{antes}\n    }}\n")
            tela_cheia = bool(modelo.get("fullscreen")) or tamanho is None
            if tela_cheia:
                w, h = self.cw, self.ch
                base_item = f"ShaderEffectSource {{ id: {qid}_b; anchors.fill: parent; sourceItem: {gid}; hideSource: true; live: true; textureSize: Qt.size(Math.ceil(width * cena.resolucao), Math.ceil(height * cena.resolucao)) }}"
                o = dict(o)
                o["origin"] = f"{self.cw / 2} {self.ch / 2} 0"
                o["parent"] = None
                o["scale"] = "1 1 1"
                o["angles"] = "0 0 0"
                o["parallaxDepth"] = "0 0"
                o["alignment"] = "center"
            else:
                w, h = tamanho
                base_item = (f"ShaderEffectSource {{ id: {qid}_b; anchors.fill: parent; sourceItem: {gid}; hideSource: false; live: true; "
                             f"sourceRect: Qt.rect({qid}.ax - {num(w / 2)} * {qid}.asx, cena.height - {qid}.ay - {num(h / 2)} * {qid}.asy, "
                             f"{num(w)} * {qid}.asx, {num(h)} * {qid}.asy); textureSize: Qt.size(Math.ceil(width * cena.resolucao), Math.ceil(height * cena.resolucao)) }}")
        elif solido:
            w, h = (tamanho or [self.cw, self.ch])
            cor = vec(o.get("color"), 3, 1.0)
            base_item = f"Rectangle {{ id: {qid}_b; anchors.fill: parent; color: Qt.rgba({num(cor[0])}, {num(cor[1])}, {num(cor[2])}, 1) }}"
        else:
            texs = passe.get("textures") or []
            tex = self.textura(texs[0]) if texs and texs[0] else None
            if tex is None:
                raise FileNotFoundError(f"textura da camada {o.get('name')}")
            if tamanho is None or tamanho == [0, 0]:
                w = modelo.get("width") or tex["w"]
                h = modelo.get("height") or tex["h"]
            else:
                w, h = tamanho
            base_item = self.item_textura(qid + "_b", dict(tex, url=tex.get("la", tex["url"])), "anchors.fill: parent")
            if modelo.get("puppet"):
                mont = self.marionete(modelo["puppet"], tex)
                if mont:
                    tex, cx, cy = mont
                    w, h = tex["w"], tex["h"]
                    base_item = self.item_textura(qid + "_b", tex, "anchors.fill: parent")
                    # a imagem montada não fica centrada na origem do modelo
                    org = vec(o.get("origin"), 3)
                    esc = vec(o.get("scale"), 3, 1.0)
                    corpo.append(self.nos_marionete(o, modelo["puppet"]))
                    o = dict(o)
                    o["origin"] = f"{org[0] + cx * esc[0]} {org[1] + cy * esc[1]} {org[2]}"
                    self.aviso(f"camada {o.get('name')!r}: marionete montada parada (sem animação)")
                else:
                    self.aviso(f"camada {o.get('name')!r}: marionete (puppet) não montou; atlas cru")

        t = self.transformacao(o, qid, w, h)
        efeitos, saida = self.efeitos(o, qid, f"{qid}_b", w, h)
        cor = vec(o.get("color"), 3, 1.0) if not solido else [1, 1, 1]
        brilho = float(val(o.get("brightness"), 1.0) or 1.0)
        aditivo = passe.get("blending") == "additive"
        final = ""
        if efeitos or cor != [1, 1, 1] or brilho != 1 or aditivo:
            # a base vira textura escondida; o último passe (ou a composição) é que aparece
            if cor != [1, 1, 1] or brilho != 1 or aditivo:
                final = self.compor(qid, saida, cor, brilho, aditivo)
            elif efeitos:
                pass
        visivel_base = "false" if (efeitos or final) else "true"
        if not efeitos and final:
            # base direto na composição
            efeitos = f"        ShaderEffectSource {{ id: {qid}_s; anchors.fill: parent; sourceItem: {qid}_b; hideSource: true; textureSize: Qt.size(Math.ceil(width * cena.resolucao), Math.ceil(height * cena.resolucao)) }}\n"
            final = final.replace(f"source: {saida}", f"source: {qid}_s")
        if final:
            efeitos += final
        base = "        " + base_item + "\n"
        if captura:
            base = "        " + base_item.replace("live: true }", "live: true; visible: false }") + "\n"
        q = f"    Item {{\n        id: {qid}{t}\n{base}{efeitos}    }}\n"
        if tela_cheia:
            # filhos de uma camada de tela cheia usam o espaço da cena (origem 0,0)
            zid = self.novo_id("z")
            q += (f"    Item {{ id: {zid}; readonly property var pai: null; readonly property real ar: 0; "
                  f"readonly property real asx: 1; readonly property real asy: 1; readonly property real ax: 0; "
                  f"readonly property real ay: 0; readonly property bool avis: {qid}.avis }}\n")
            self.ids_objeto[o.get("id")] = zid
        return q

    def nos_marionete(self, o, rel):
        """Nó na origem do modelo (para os filhos) + um nó por osso (filhos com "attachment")."""
        from . import puppet
        mid = self.novo_id("m")
        q = self.no_vazio_id(o, mid)
        try:
            ossos = puppet.ossos_mundo(self.p.ler(rel))
        except Exception:
            ossos = {}
        self.ossos_no = getattr(self, "ossos_no", {})
        for nome, (x, y, a, sx, sy) in ossos.items():
            oid = self.novo_id("b")
            q += (f"    Item {{ id: {oid}; readonly property var pai: {mid}; readonly property real ar: pai.ar + {num(a)}; "
                  f"readonly property real asx: pai.asx * {num(sx)}; readonly property real asy: pai.asy * {num(sy)}; "
                  f"readonly property real ax: pai.ax + ({num(x)} * Math.cos(pai.ar) - {num(y)} * Math.sin(pai.ar)) * pai.asx; "
                  f"readonly property real ay: pai.ay + ({num(x)} * Math.sin(pai.ar) + {num(y)} * Math.cos(pai.ar)) * pai.asy; "
                  f"readonly property bool avis: pai.avis }}\n")
            self.ossos_no[(o.get("id"), nome)] = oid
        self.no_modelo = getattr(self, "no_modelo", {})
        self.no_modelo[o.get("id")] = mid
        return q

    def no_vazio_id(self, o, qid):
        o2 = dict(o)
        for k in ("text", "image", "particle", "sound"):
            o2.pop(k, None)
        salvo = (dict(self.ids_objeto), dict(self.nomes), getattr(self, "nome_obj", {}).copy())
        t = self.transformacao(o2, qid, 0, 0)
        self.ids_objeto, self.nomes, self.nome_obj = salvo
        return f"    Item {{\n        id: {qid}{t}\n    }}\n"

    def marionete(self, rel, tex):
        """Monta a malha do puppet na pose de repouso → (tex, cx, cy) ou None."""
        from . import puppet
        b = self.p.ler(rel)
        if b is None:
            return None
        chave = ("puppet", rel)
        if chave in self.tex_cache:
            return self.tex_cache[chave]
        try:
            atlas = Image.open(self.out / tex.get("la", tex["url"]))
            im, cx, cy = puppet.desenhar(b, atlas)
            arq = self._arq_tex(rel, "png")
            im.save(self.out / arq)
            r = ({"url": arq, "w": im.width, "h": im.height, "tipo": "img"}, cx, cy)
        except Exception as e:
            self.aviso(f"marionete {rel}: {e}")
            r = None
        self.tex_cache[chave] = r
        return r

    def item_textura(self, iid, tex, extra=""):
        url = qstr(tex["url"])
        if tex["tipo"] == "gif":
            return f"AnimatedImage {{ id: {iid}; {extra}; source: {url}; playing: cena.rodando; smooth: true; cache: false }}"
        if tex["tipo"] == "video":
            # o VideoOutput para de receber quadros se ficar escondido (hideSource):
            # a base de vídeo continua visível embaixo dos efeitos
            self.bases_video = getattr(self, "bases_video", set())
            self.bases_video.add(iid)
            return (f"Item {{ id: {iid}; {extra}; "
                    f"VideoOutput {{ id: {iid}_o; anchors.fill: parent; fillMode: VideoOutput.Stretch }} "
                    f"MediaPlayer {{ id: {iid}_p; source: {url}; loops: MediaPlayer.Infinite; videoOutput: {iid}_o; "
                    f"Component.onCompleted: play() }} "
                    f"Connections {{ target: cena; function onRodandoChanged() {{ cena.rodando ? {iid}_p.play() : {iid}_p.pause(); }} }} }}")
        return f"Image {{ id: {iid}; {extra}; source: {url}; smooth: true; asynchronous: false; mipmap: false }}"

    def compor(self, qid, fonte, cor, brilho, aditivo):
        self.garantir_shader_comum()
        return f"""        ShaderEffect {{
            id: {qid}_c
            anchors.fill: parent
            property var source: {fonte}
            property vector3d cor: Qt.vector3d({num(cor[0])}, {num(cor[1])}, {num(cor[2])})
            property real brilho: {num(brilho)}
            property real aditivo: {1 if aditivo else 0}
            fragmentShader: "rt/compor.frag.qsb"
        }}
"""

    def garantir_shader_comum(self):
        pass  # copiados junto com o runtime

    # ------------------------------------------------------------ efeitos
    def efeitos(self, o, qid, base_id, w, h):
        """Gera a cadeia de passes. Devolve (qml, id_da_saida)."""
        lista = [e for e in (o.get("effects") or []) if isinstance(e, dict)]
        qml = ""
        anterior_item = base_id   # item que gera a imagem atual da cadeia
        anterior_src = None       # ShaderEffectSource da imagem atual
        ultimo_shader = None
        for ie, ef in enumerate(lista):
            if not val(ef.get("visible"), True):
                continue
            arq = ef.get("file", "")
            pasta_ef = str(Path(arq).parent)
            extras = [ASSETS / pasta_ef] if (ASSETS / pasta_ef).is_dir() else []
            defn = self.p.json(arq, extras)
            if defn is None:
                self.sem_suporte.append(f"efeito não encontrado: {arq}")
                continue
            nomes_fbo = {}
            for fb in defn.get("fbos") or []:
                nomes_fbo[fb["name"]] = fb
            buffers = {}  # nome → id do SES com o conteúdo atual
            passes_scene = ef.get("passes") or []
            ip = 0
            erro = None
            gerado = ""
            cadeia_item, cadeia_src = anterior_item, anterior_src
            ultimo_local = None
            for passe in defn.get("passes", []):
                if passe.get("command") == "copy":
                    if passe.get("source") in buffers:
                        buffers[passe["target"]] = buffers[passe["source"]]
                    continue
                if "material" not in passe:
                    continue
                ps = passes_scene[ip] if ip < len(passes_scene) else {}
                ip += 1
                # entrada "previous" = cadeia atual
                if cadeia_src is None:
                    cadeia_src = f"{qid}_s{self.n + 1}"
                    self.n += 1
                    esconder = "false" if cadeia_item in getattr(self, "bases_video", set()) else "true"
                    gerado += f"        ShaderEffectSource {{ id: {cadeia_src}; anchors.fill: parent; sourceItem: {cadeia_item}; hideSource: {esconder}; visible: false; textureSize: Qt.size(Math.ceil(width * cena.resolucao), Math.ceil(height * cena.resolucao)) }}\n"
                binds = {}
                for b in passe.get("bind") or []:
                    nome = b.get("name")
                    if nome == "previous":
                        binds[int(b["index"])] = cadeia_src
                    elif nome in buffers:
                        binds[int(b["index"])] = buffers[nome]
                    else:
                        # buffer de realimentação (quadro anterior, ex.: motion blur): usa a entrada atual
                        binds[int(b["index"])] = cadeia_src
                if not passe.get("bind"):
                    binds[0] = cadeia_src
                alvo = passe.get("target")
                escala = 1
                if alvo and alvo in nomes_fbo:
                    escala = float(nomes_fbo[alvo].get("scale", 1) or 1)
                try:
                    pid = self.novo_id(qid + "_e")
                    gerado += self.passe_efeito(pid, passe["material"], extras, ps, binds, w, h, ef)
                except Exception as e:
                    erro = e
                    break
                if alvo:
                    sid = pid + "_t"
                    tam_rt = f"Qt.size(Math.ceil({num(w / escala)} * cena.resolucao), Math.ceil({num(h / escala)} * cena.resolucao))"
                    gerado += f"        ShaderEffectSource {{ id: {sid}; anchors.fill: parent; sourceItem: {pid}; hideSource: true; visible: false; textureSize: {tam_rt} }}\n"
                    buffers[alvo] = sid
                else:
                    cadeia_item, cadeia_src = pid, None
                    ultimo_local = pid
            if erro is not None:
                self.sem_suporte.append(f"efeito {Path(arq).parent.name}: {str(erro)[:300]}")
                continue
            qml += gerado
            anterior_item, anterior_src = cadeia_item, cadeia_src
            if ultimo_local:
                ultimo_shader = ultimo_local
        if ultimo_shader is None:
            return "", base_id
        # só o último passe da cadeia aparece
        if anterior_src is None:
            return qml, anterior_item
        return qml, anterior_item

    def passe_efeito(self, pid, mat_rel, extras, ps, binds, w, h, ef):
        mat = self.p.json(mat_rel, extras)
        if mat is None:
            raise FileNotFoundError(mat_rel)
        mp = mat["passes"][0]
        nome_sh = mp["shader"]
        fonte = shaders.FonteShader(lambda rel: self.p.ler(rel, extras))
        vs = fonte.texto(f"shaders/{nome_sh}.vert")
        fs = fonte.texto(f"shaders/{nome_sh}.frag")
        if vs is None or fs is None:
            raise FileNotFoundError(f"shader {nome_sh}")
        vs, fs = fonte.expandir(vs), fonte.expandir(fs)
        cv, uv = shaders.metadados(vs)
        cf, uf = shaders.metadados(fs)
        meta_combos = {**cv, **cf}
        meta_u = {**uv}
        for k, v in uf.items():
            meta_u.setdefault(k, {}).update(v)

        # texturas: material → cena (null mantém) → binds
        texs = list(mp.get("textures") or [])
        for i, t in enumerate(ps.get("textures") or []):
            while len(texs) <= i:
                texs.append(None)
            if t is not None:
                texs[i] = t
        combos = {k: int(c.get("default", 0)) for k, c in meta_combos.items()}
        combos.update({k: int(v) for k, v in (mp.get("combos") or {}).items()})
        # samplers com "combo": ligado se tiver textura
        amostras = {}
        for nome, m in meta_u.items():
            mm = re.match(r"g_Texture(\d+)$", nome)
            if not mm:
                continue
            i = int(mm.group(1))
            t = texs[i] if i < len(texs) else None
            if i in binds:
                amostras[i] = ("bind", binds[i])
                if m.get("combo"):
                    combos[m["combo"]] = 1
                continue
            if t:
                amostras[i] = ("tex", t)
                if m.get("combo"):
                    combos[m["combo"]] = 1
            elif m.get("default"):
                amostras[i] = ("tex", m["default"])
        combos.update({k: int(val(v, 0)) for k, v in (ps.get("combos") or {}).items()})

        vert, frag, tipos, binding = shaders.traduzir(vs, fs, combos)
        h_ = shaders.hash_codigo(vert, frag)
        (self.out / "sh").mkdir(exist_ok=True)
        shaders.compilar(vert, self.out / "sh" / f"{h_}.vert.qsb")
        shaders.compilar(frag, self.out / "sh" / f"{h_}.frag.qsb")

        # valores
        consts = {}
        for k, v in (mp.get("constantshadervalues") or {}).items():
            consts[k.lower()] = v
        for k, v in (ps.get("constantshadervalues") or {}).items():
            consts[k.lower()] = v
        props = []
        for nome, (tipo, _) in tipos.items():
            props.append(self.prop_uniform(nome, tipo, meta_u.get(nome, {}), consts, amostras, w, h))
        for nome, b in binding.items():
            i = int(re.match(r"g_Texture(\d+)", nome).group(1)) if nome.startswith("g_Texture") else -1
            props.append(self.prop_sampler(pid, nome, amostras.get(i)))
        corpo = "\n".join("            " + p for p in props if p)
        extras_txt = "".join(self.extras_passe)
        self.extras_passe = []
        return extras_txt + f"""        ShaderEffect {{
            id: {pid}
            anchors.fill: parent
            blending: true
{corpo}
            vertexShader: "sh/{h_}.vert.qsb"
            fragmentShader: "sh/{h_}.frag.qsb"
        }}
"""

    def prop_sampler(self, pid, nome, amostra):
        if amostra is None:
            return f"property var {nome}: vazio"
        tipo, ref = amostra
        if tipo == "bind":
            return f"property var {nome}: {ref}"
        tex = self.textura(ref)
        if tex is None:
            return f"property var {nome}: vazio"
        tid = f"{pid}_{nome}"
        self.extras_passe.append(
            "        " + self.item_textura(tid + "_i", tex, f'width: {max(1, tex["w"])}; height: {max(1, tex["h"])}; visible: false') + "\n"
            f"        ShaderEffectSource {{ id: {tid}; sourceItem: {tid}_i; wrapMode: ShaderEffectSource.Repeat; hideSource: true; visible: false }}\n")
        return f"property var {nome}: {tid}"

    def res_textura(self, nome, amostras, w, h):
        i = int(re.match(r"g_Texture(\d+)Resolution", nome).group(1))
        a = amostras.get(i)
        if a and a[0] == "tex":
            t = self.textura(a[1])
            if t and t["w"]:
                return [t["w"], t["h"], t["w"], t["h"]]
        return [w, h, w, h]

    def prop_uniform(self, nome, tipo, meta, consts, amostras, w, h):
        qt = shaders.TIPOS_QML.get(tipo)
        if qt is None:
            return ""
        # sistema
        if nome == "g_Time":
            self.usa_tempo = True
            return "property real g_Time: cena.tempo"
        if nome == "g_Daytime":
            return "property real g_Daytime: cena.diaHora"
        if nome == "g_Frametime":
            return "property real g_Frametime: cena.dt"
        if nome in ("g_PointerPosition", "g_PointerPositionLast"):
            self.usa_mouse = True
            return f"property point {nome}: cena.mouse"
        if nome in ("g_TexelSize", "g_TexelSizeHalf"):
            k = 0.5 if nome.endswith("Half") else 1
            return f"property point {nome}: Qt.point({num(k / w)}, {num(k / h)})"
        if nome == "g_Screen":
            return f"property vector3d g_Screen: Qt.vector3d({self.cw}, {self.ch}, {num(self.cw / self.ch)})"
        if re.match(r"g_Texture\d+Resolution$", nome):
            r = self.res_textura(nome, amostras, w, h)
            return f"property vector4d {nome}: Qt.vector4d({', '.join(num(x) for x in r)})"
        if re.match(r"g_Texture\d+Rotation$", nome):
            return f"property vector4d {nome}: Qt.vector4d(1, 0, 0, 1)"
        m = re.match(r"g_AudioSpectrum(16|32|64)(Left|Right)_v(\d+)$", nome)
        if m:
            self.usa_audio = True
            return f"property vector4d {nome}: cena.aud({m.group(1)}, {0 if m.group(2) == 'Left' else 1}, {m.group(3)})"
        # material / padrão
        v = None
        chave = str(meta.get("material", "")).lower()
        if chave and chave in consts:
            v = val(consts[chave])
        if v is None:
            v = meta.get("default")
        if tipo == "mat4":
            return f"property matrix4x4 {nome}: Qt.matrix4x4()"
        if tipo in ("float", "int", "uint", "bool"):
            try:
                x = float(vec(v, 1)[0]) if v is not None else 0.0
            except Exception:
                x = 0.0
            if tipo == "bool":
                return f"property bool {nome}: {'true' if x else 'false'}"
            if tipo in ("int", "uint"):
                return f"property int {nome}: {int(x)}"
            return f"property real {nome}: {num(x)}"
        n = {"vec2": 2, "vec3": 3, "vec4": 4}[tipo]
        try:
            p = vec(v, n, 0.0) if v is not None else [0.0] * n
        except Exception:
            p = [0.0] * n
        if tipo == "vec2":
            return f"property point {nome}: Qt.point({num(p[0])}, {num(p[1])})"
        if tipo == "vec3":
            return f"property vector3d {nome}: Qt.vector3d({', '.join(num(x) for x in p)})"
        return f"property vector4d {nome}: Qt.vector4d({', '.join(num(x) for x in p)})"

    # ------------------------------------------------------------ texto
    def camada_texto(self, o):
        qid = self.novo_id("o")
        tam = vec(o.get("size"), 2) if o.get("size") is not None else [500, 100]
        w, h = tam
        cor = vec(o.get("color"), 3, 1.0)
        brilho = float(val(o.get("brightness"), 1.0) or 1.0)
        fonte = self.fonte(val(o.get("font"), "") or "")
        pt = vec(o.get("pointsize"), 1, 32.0)[0] or 32.0
        ha = str(val(o.get("horizontalalign"), "center"))
        va = str(val(o.get("verticalalign"), "center"))
        hmap = {"left": "Text.AlignLeft", "right": "Text.AlignRight"}.get(ha, "Text.AlignHCenter")
        vmap = {"top": "Text.AlignTop", "bottom": "Text.AlignBottom"}.get(va, "Text.AlignVCenter")
        texto = val(o.get("text"), "") or ""
        pad = vec(o.get("padding"), 1, 0.0)[0]
        c = [min(1.0, x * brilho) for x in cor]
        fam = f"font.family: {fonte}.name; " if fonte else ""
        t = self.transformacao(o, qid, w, h)
        base = (f"        Text {{ id: {qid}_b; anchors.fill: parent; anchors.margins: {num(pad / 2)}; text: {qid}.texto; {fam}"
                f"font.pixelSize: {max(1, round(pt * 1.3333))}; color: Qt.rgba({num(c[0])}, {num(c[1])}, {num(c[2])}, 1); "
                f"horizontalAlignment: {hmap}; verticalAlignment: {vmap}; textFormat: Text.PlainText; "
                f"wrapMode: Text.NoWrap; renderType: Text.QtRendering }}\n")
        if val(o.get("opaquebackground"), False):
            bc = vec(o.get("backgroundcolor"), 3, 0)
            base = f"        Rectangle {{ anchors.fill: parent; color: Qt.rgba({num(bc[0])}, {num(bc[1])}, {num(bc[2])}, 1) }}\n" + base
        efeitos, _ = self.efeitos(o, qid, f"{qid}_b", w, h)
        return (f"    Item {{\n        id: {qid}\n        property string texto: {qstr(texto)}{t}\n{base}{efeitos}    }}\n")

    def fonte(self, nome):
        if not nome or nome.startswith("systemfont"):
            return None
        if nome in self.fontes:
            return self.fontes[nome]
        b = self.p.ler(nome)
        if b is None:
            self.fontes[nome] = None
            return None
        (self.out / "fontes").mkdir(exist_ok=True)
        arq = "fontes/" + re.sub(r"[^\w.\-]+", "_", Path(nome).name)
        (self.out / arq).write_bytes(b)
        fid = self.novo_id("f")
        self.inits_fontes = getattr(self, "inits_fontes", [])
        self.qml_fontes = getattr(self, "qml_fontes", "")
        self.qml_fontes += f"    FontLoader {{ id: {fid}; source: {qstr(arq)} }}\n"
        self.fontes[nome] = fid
        return fid

    # ------------------------------------------------------------ scripts
    PROPS_SCRIPT = {"origin": "vec3", "scale": "vec3", "angles": "vec3", "alpha": "num", "visible": "bool",
                    "text": "str", "color": "vec3"}

    def scripts_de(self, o, qid):
        for prop, tipo in self.PROPS_SCRIPT.items():
            v = o.get(prop)
            if not (isinstance(v, dict) and isinstance(v.get("script"), str)):
                continue
            sp = {k: (val(x) if isinstance(x, dict) else x) for k, x in (v.get("scriptproperties") or {}).items()}
            mid = self.modulo_script(v["script"], sp)
            props_js = json.dumps(sp, ensure_ascii=False)
            if not mid:
                continue
            ini = v.get("value")
            if tipo == "vec3":
                ini_js = f"WE.vec3({qstr(ini if ini is not None else '0 0 0')})"
            elif tipo == "num":
                ini_js = num(val(ini, 1.0) or 0)
            elif tipo == "bool":
                ini_js = "true" if val(ini, True) else "false"
            else:
                ini_js = qstr(val(ini, "") or "")
            var = f"{qid}_{prop}"
            self.inits.append(f"WE.ligar({qstr(mid)}, (c) => {mid}.criar(c, {props_js}), WE.camadaDe({qid}), {qstr(prop)}, {ini_js});")
            self.ticks.append(f"WE.atualizar({qstr(mid)});")

    def modulo_script(self, codigo, props_cena):
        (self.out / "s").mkdir(exist_ok=True)
        mid = f"S{len(self.scripts) + 1}"
        arq = f"s/{mid}.mjs"
        codigo = re.sub(r"^\s*'use strict';?", "", codigo)
        # imports de módulos do WE → runtime
        codigo = re.sub(r"""^\s*import\s+\*\s+as\s+(\w+)\s+from\s+['"](WE\w+)['"];?""",
                        lambda m: "" if m.group(1) == m.group(2) else f"const {m.group(1)} = RT.{m.group(2)};", codigo, flags=re.M)
        codigo = re.sub(r"""^\s*import\s+\{([^}]*)\}\s+from\s+['"](WE\w+)['"];?""",
                        r"const {\1} = RT.\2;", codigo, flags=re.M)
        codigo = re.sub(r"""^\s*import\s+.*?from\s+['"][^'"]+['"];?""", "", codigo, flags=re.M)
        # exports viram locais; o corpo roda dentro de criar() (erro no topo não derruba a cena)
        corpo = re.sub(r"^(\s*)export\s+default\s+", r"\1const __padrao = ", codigo, flags=re.M)
        corpo = re.sub(r"^(\s*)export\s+(function|var|let|const|class|async)\b", r"\1\2", corpo, flags=re.M)
        cab = ('import * as RT from "../rt/we.mjs";\n'
               "export function criar(thisLayer, __props) {\n"
               "const thisObject = thisLayer;\n"
               "const engine = RT.engine, thisScene = RT.thisScene, shared = RT.shared, input = RT.input, "
               "localStorage = RT.localStorage, console = RT.cons, Vec2 = RT.Vec2, Vec3 = RT.Vec3, Mat4 = RT.Mat4, "
               "WEMath = RT.WEMath, WEColor = RT.WEColor, WEVector = RT.WEVector, MediaPlaybackEvent = RT.MediaPlaybackEvent;\n"
               "const createScriptProperties = () => RT.createScriptProperties(__props || {});\n")
        fim = ("\nreturn { init: typeof init === 'function' ? init : null, "
               "update: typeof update === 'function' ? update : null };\n}\n")
        texto = cab + corpo + fim
        if shutil.which("node"):
            r = subprocess.run(["node", "--check", "--input-type=module"], input=texto, capture_output=True, text=True)
            if r.returncode != 0:
                self.aviso("script com erro de sintaxe ignorado")
                return None
        (self.out / arq).write_text(texto, "utf-8")
        self.scripts.append((mid, arq))
        return mid

    # ------------------------------------------------------------ som
    def som(self, o):
        sons = o.get("sound") or []
        if not sons:
            return ""
        (self.out / "sons").mkdir(exist_ok=True)
        arqs = []
        for s in sons:
            b = self.p.ler(s)
            if b is None:
                continue
            arq = "sons/" + re.sub(r"[^\w.\-]+", "_", Path(s).name)
            (self.out / arq).write_bytes(b)
            arqs.append(arq)
        if not arqs:
            return ""
        vol = float(val(o.get("volume"), 1.0) or 1.0)
        qid = self.novo_id("som")
        self.registrar(o, qid)
        lista = "[" + ", ".join(qstr(a) for a in arqs) + "]"
        return f"""    Item {{
        id: {qid}
        property var lista: {lista}
        property int atual: 0
        property bool vis: {"true" if val(o.get("visible"), True) else "false"}
        MediaPlayer {{
            id: {qid}_p
            source: {qid}.lista[{qid}.atual]
            loops: {qid}.lista.length > 1 ? 1 : MediaPlayer.Infinite
            audioOutput: AudioOutput {{ volume: {num(vol)} * cena.volume; muted: cena.mudo || !{qid}.vis }}
            onMediaStatusChanged: if (mediaStatus === MediaPlayer.EndOfMedia && {qid}.lista.length > 1) {{ {qid}.atual = ({qid}.atual + 1) % {qid}.lista.length; play(); }}
            Component.onCompleted: if (cena.rodando) play()
        }}
        Connections {{ target: cena; function onRodandoChanged() {{ cena.rodando ? {qid}_p.play() : {qid}_p.pause(); }} }}
    }}
"""

    # ------------------------------------------------------------ partículas
    def particulas(self, o):
        from . import particulas
        return particulas.gerar(self, o)


def converter_projeto(pasta, forcar=False):
    pasta = Path(pasta)
    if not pasta.exists() and (WORKSHOP / str(pasta)).exists():
        pasta = WORKSHOP / str(pasta)
    proj = Projeto(pasta)
    tipo = str(proj.projeto.get("type", "")).lower()
    if tipo != "scene":
        raise ValueError(f"tipo {tipo or '?'} não é cena")
    out = CACHE / pasta.name
    marca = out / "info.json"
    fonte_mtime = max((p.stat().st_mtime for p in pasta.iterdir() if p.is_file()), default=0)
    aj = AJUSTES / f"{pasta.name}.json"
    if aj.exists():
        fonte_mtime = max(fonte_mtime, aj.stat().st_mtime)
    if marca.exists() and not forcar:
        try:
            i = json.loads(marca.read_text())
            if i.get("versao") == VERSAO and marca.stat().st_mtime >= fonte_mtime:
                return i
        except Exception:
            pass
    tmp = CACHE / (pasta.name + ".tmp")
    shutil.rmtree(tmp, ignore_errors=True)
    tmp.mkdir(parents=True)
    shutil.copytree(RUNTIME, tmp / "rt")
    carregar_props(proj)
    c = Conversor(proj, tmp)
    info = c.converter()
    # fontes vão no topo do arquivo
    if getattr(c, "qml_fontes", ""):
        q = (tmp / "cena.qml").read_text("utf-8")
        q = q.replace("    Rectangle { anchors.fill: parent; color:", c.qml_fontes + "    Rectangle { anchors.fill: parent; color:", 1)
        (tmp / "cena.qml").write_text(q, "utf-8")
    shutil.rmtree(out, ignore_errors=True)
    tmp.rename(out)
    return info


def main():
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    forcar = "--forcar" in sys.argv
    alvos = args or [str(p) for p in sorted(WORKSHOP.iterdir())]
    for a in alvos:
        try:
            i = converter_projeto(a, forcar)
            ss = i.get("semSuporte") or []
            print(f"✓ {Path(a).name} {i['titulo'][:40]!r}: {len(i['avisos'])} avisos, {len(ss)} sem suporte")
            for s in ss[:6]:
                print("    ✗", s)
            if os.environ.get("WENATIVO_DEBUG"):
                for s in i["avisos"][:10]:
                    print("    !", s)
        except ValueError as e:
            if args:
                print(f"- {Path(a).name}: {e}")
        except Exception as e:
            print(f"✗ {Path(a).name}: {e}")
            if os.environ.get("WENATIVO_DEBUG"):
                traceback.print_exc()


if __name__ == "__main__":
    main()
