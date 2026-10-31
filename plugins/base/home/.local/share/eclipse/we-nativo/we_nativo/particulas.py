"""Sistemas de partículas do Wallpaper Engine → ShaderEffect com GridMesh e o shader sem
estado rt/particula.vert (tudo calculado na GPU a partir do tempo; nada roda na CPU).
O sistema fica num Item de tamanho zero na origem do objeto; y do WE (pra cima) vira
y do Qt (pra baixo)."""
from .converter import val, vec, num, qstr

MAX_PARTICULAS = 4000


def _mm(r, n=1, padrao=0.0):
    a = vec(r.get("min", padrao), n, padrao)
    b = vec(r.get("max", r.get("min", padrao)), n, padrao)
    return a, b


def _v4(x):
    x = list(x) + [0.0] * (4 - len(x))
    return f"Qt.vector4d({', '.join(num(v) for v in x[:4])})"


def _f(x, padrao=0.0):
    try:
        return float(vec(x, 1, padrao)[0])
    except Exception:
        return padrao


def gerar(conv, o):
    defn = conv.p.json(o["particle"])
    if defn is None:
        conv.sem_suporte.append(f"partícula não encontrada: {o['particle']}")
        return ""
    io = o.get("instanceoverride") or {}
    qid = conv.novo_id("o")
    t = conv.transformacao(o, qid, 0, 0)
    corpo = gerar_sistema(conv, qid, defn, io, [1, 1, 1], [0, 0, 0])
    for filho in defn.get("children") or []:
        if filho.get("type") in ("eventfollow", "eventspawn", "eventdeath"):
            continue
        d = conv.p.json(filho.get("name", ""))
        if d is not None:
            corpo += gerar_sistema(conv, qid, d, {}, vec(filho.get("scale"), 3, 1.0), vec(filho.get("origin"), 3))
    return f"    Item {{\n        id: {qid}{t}\n{corpo}    }}\n"


def gerar_sistema(conv, qid, d, io, ef, of):
    k_rate = _f(io.get("rate"), 1.0) if io.get("rate") is not None else 1.0
    k_count = _f(io.get("count"), 1.0) if io.get("count") is not None else 1.0
    k_size = _f(io.get("size"), 1.0) if io.get("size") is not None else 1.0
    k_life = _f(io.get("lifetime"), 1.0) if io.get("lifetime") is not None else 1.0
    k_speed = _f(io.get("speed"), 1.0) if io.get("speed") is not None else 1.0
    k_alpha = _f(io.get("alpha"), 1.0) if io.get("alpha") is not None else 1.0
    cor_io = vec(io.get("colorn"), 3, 1.0) if io.get("colorn") is not None else None

    mat = conv.p.json(d.get("material", "")) or {}
    passe = (mat.get("passes") or [{}])[0]
    texs = passe.get("textures") or []
    tex = conv.textura(texs[0]) if texs and texs[0] else None
    if tex is None:
        conv.aviso(f"partícula sem textura: {d.get('material')}")
        return ""
    aditivo = passe.get("blending") == "additive"
    if int(val((passe.get("combos") or {}).get("REFRACT"), 0) or 0):
        # gotas que refratam o fundo (textura branca + normal map): sem isso viram quadrados
        conv.aviso("partículas com refração ficam de fora")
        return ""

    ini = {r.get("name"): r for r in d.get("initializer") or []}
    ops = {r.get("name"): r for r in d.get("operator") or []}
    rend = (d.get("renderer") or [{"name": "sprite"}])[0]

    va, vb = _mm(ini.get("lifetimerandom", {"min": 1, "max": 1}), padrao=1.0)
    vida = (va[0] * k_life, vb[0] * k_life)
    sa, sb = _mm(ini.get("sizerandom", {"min": 20, "max": 20}), padrao=20.0)
    tam = (sa[0] * k_size * ef[0], sb[0] * k_size * ef[0], _f(ini.get("sizerandom", {}).get("exponent"), 1.0) or 1.0)

    cmin, cmax = _mm(ini.get("colorrandom", {"min": "255 255 255"}), n=3, padrao=255.0)
    cmin = [c / 255 for c in cmin]
    cmax = [c / 255 for c in cmax]
    if cor_io:
        cmin = [a * b for a, b in zip(cmin, cor_io)]
        cmax = [a * b for a, b in zip(cmax, cor_io)]
    amin, amax = _mm(ini.get("alpharandom", {"min": 1, "max": 1}), padrao=1.0)
    rmin, rmax = _mm(ini.get("rotationrandom", {"min": 0, "max": 0}), n=3)
    wmin, wmax = _mm(ini.get("angularvelocityrandom", {"min": 0, "max": 0}), n=3)
    am = ops.get("angularmovement")
    if am:
        f = vec(am.get("force"), 3)
        wmin = [a + b for a, b in zip(wmin, f)]
        wmax = [a + b for a, b in zip(wmax, f)]

    fade = ops.get("alphafade")
    fin = _f(fade.get("fadeintime"), 0.5) if fade else 0.0
    fout = _f(fade.get("fadeouttime"), 0.5) if fade else 1.0
    oa = ops.get("oscillatealpha")
    osc = [0, 0, 1, 1]
    if oa:
        fm = _f(oa.get("frequencymin"), 0)
        osc = [fm, _f(oa.get("frequencymax"), fm) or fm, _f(oa.get("scalemin"), 0), _f(oa.get("scalemax"), 1)]
    sc = ops.get("sizechange")
    tm = [1, 1, 0, 1]
    if sc:
        tm = [_f(sc.get("startvalue"), 1), _f(sc.get("endvalue"), 1), _f(sc.get("starttime"), 0), _f(sc.get("endtime"), 1)]
    cc = ops.get("colorchange")
    cm0, cm1 = [1, 1, 1, 0], [1, 1, 1, 0]
    if cc:
        cm0 = vec(cc.get("startvalue"), 3, 1.0) + [1]
        cm1 = vec(cc.get("endvalue"), 3, 1.0) + [0]
    osz = ops.get("oscillatesize")
    ot = [0, 1, 1, 0]
    if osz:
        ot = [_f(osz.get("frequencymin"), 1), _f(osz.get("scalemin"), 1), _f(osz.get("scalemax"), 1), 1]
    op = ops.get("oscillateposition")
    opos = [0, 0, 0, 0]
    if op:
        fm = _f(op.get("frequencymin"), 0)
        opos = [fm, _f(op.get("frequencymax"), fm) or fm, _f(op.get("scalemin"), 0), _f(op.get("scalemax"), 0)]

    trilha = [0, 0, 0, 0]
    nome_r = rend.get("name", "sprite")
    if nome_r in ("spritetrail", "ropetrail", "rope"):
        trilha = [_f(rend.get("length"), 0.05) or 0.05, _f(rend.get("maxlength"), 1e6) or 1e6, _f(rend.get("minlength"), 0), 1]

    mov = ops.get("movement") or {}
    grav = vec(mov.get("gravity"), 3)
    drag = _f(mov.get("drag"), 0)
    vel_a, vel_b = _mm(ini.get("velocityrandom", {"min": "0 0 0", "max": "0 0 0"}), n=3)
    kx, ky = k_speed * ef[0], k_speed * ef[1]
    vel = [vel_a[0] * kx, -vel_a[1] * ky, vel_b[0] * kx, -vel_b[1] * ky]
    turb = [drag, 0, 1, 0]
    tv = ini.get("turbulentvelocityrandom")
    tb = ops.get("turbulence")
    if tb:
        turb = [drag, (_f(tb.get("speedmin"), 50) + _f(tb.get("speedmax"), 100)) / 2 * k_speed,
                max(0.05, _f(tb.get("timescale"), 1) * 2), 0]

    folha = tex.get("folha")
    url = qstr(folha["url"] if folha else tex.get("la", tex["url"]))
    quadros = [1, 1, 1, 0]
    if folha:
        quadros = [folha["cols"], folha["rows"], folha["count"], 0 if d.get("animationmode") == "sequence" else folha["fps"] * _f(d.get("sequencemultiplier"), 1.0)]

    saida = ""
    for ie, e in enumerate(d.get("emitter") or []):
        nome = e.get("name")
        rate = _f(e.get("rate"), 10) * k_rate
        dmax = vec(e.get("distancemax"), 3, 0.0)
        dmin = vec(e.get("distancemin"), 3, 0.0)
        dirs = vec(e.get("directions"), 3, 1.0) if e.get("directions") is not None else [1, 1, 1]
        org = vec(e.get("origin"), 3)
        cx, cy = (org[0] + of[0]) * ef[0], -(org[1] + of[1]) * ef[1]
        if nome == "boxrandom":
            forma = [cx, cy, dmax[0] * ef[0], dmax[1] * ef[1]]
            forma2 = [0, 0]
        else:
            forma = [cx, cy, dmax[0] * dirs[0] * ef[0], dmax[0] * dirs[1] * ef[1]]
            forma2 = [1, (dmin[0] / dmax[0]) if dmax[0] else 0]
        inst = int(_f(e.get("instantaneous"), 0))
        maxc = int(_f(d.get("maxcount"), 1000) * k_count)
        if inst > 0 and rate <= 0:
            n = min(maxc, inst)
            rajada = 1
        else:
            # quantas existem ao mesmo tempo no máximo
            n = min(maxc, int(rate * vida[1]) + 1)
            rajada = 0
        n = max(1, min(n, MAX_PARTICULAS))
        if rate <= 0 and not rajada:
            continue
        smin, smax = _f(e.get("speedmin"), 0) * k_speed, _f(e.get("speedmax"), 0) * k_speed
        if tv and not ini.get("velocityrandom"):
            smin = _f(tv.get("speedmin"), 0) * k_speed
            smax = _f(tv.get("speedmax"), smin) * k_speed
        cols = n * 4 - 1
        pid = conv.novo_id(qid + "_p")
        conv.usa_tempo = True
        saida += f"""        Image {{ id: {pid}_tex; source: {url}; visible: false; smooth: true }}
        ShaderEffect {{
            id: {pid}
            width: 1; height: 1
            mesh: GridMesh {{ resolution: Qt.size({cols}, 1) }}
            property var source: {pid}_tex
            property real tempo: cena.tempo
            property real colunas: {cols}
            property vector4d emissao: {_v4([n, rate if not rajada else 1, vida[0], vida[1]])}
            property vector4d forma: {_v4(forma)}
            property vector4d forma2: {_v4(forma2 + [rajada, 0])}
            property vector4d vel: {_v4(vel)}
            property vector4d vel2: {_v4([smin, smax, grav[0] * ef[0], -grav[1] * ef[1]])}
            property vector4d vel3: {_v4(turb)}
            property vector4d tam: {_v4(list(tam) + [0])}
            property vector4d tamMuda: {_v4(tm)}
            property vector4d oscTam: {_v4(ot)}
            property vector4d corMin: {_v4(cmin + [0])}
            property vector4d corMax: {_v4(cmax + [0])}
            property vector4d corMuda0: {_v4(cm0)}
            property vector4d corMuda1: {_v4(cm1)}
            property vector4d alfa: {_v4([amin[0] * k_alpha, amax[0] * k_alpha, fin, fout])}
            property vector4d oscAlfa: {_v4(osc)}
            property vector4d oscPos: {_v4(opos)}
            property vector4d rot: {_v4([-rmin[2], -rmax[2], -wmin[2], -wmax[2]])}
            property vector4d trilha: {_v4(trilha)}
            property vector4d quadros: {_v4(quadros)}
            property real aditivo: {1 if aditivo else 0}
            vertexShader: "rt/particula.vert.qsb"
            fragmentShader: "rt/particula.frag.qsb"
        }}
"""
    if ops.get("controlpointattract") or ops.get("vortex"):
        conv.aviso("partículas: atração/vórtice ficam de fora")
    return saida
