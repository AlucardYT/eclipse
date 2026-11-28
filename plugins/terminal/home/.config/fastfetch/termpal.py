"""Cores do tema como entradas da paleta de 256 cores do terminal.

Texto que usa cor indexada (ESC[38;5;Nm) muda de cor sozinho quando a paleta é
redefinida por OSC 4 — inclusive o que já está na tela/rolagem. Então o
planeta congelado, o painel e o prompt do starship usam estes índices, e o hook
~/.config/eclipse/hooks.d/foot manda a paleta nova para todos os terminais.

Faixa reservada: 205–255 (sobrescreve um pedaço do cubo 6×6×6 e os cinzas).
"""

ROLES = {  # papel → (índice, chave do scheme)
    "text": (232, "onSurface"), "muted": (233, "onSurfaceVariant"),
    "border": (234, "outline"), "faint": (235, "outlineVariant"),
    "base": (236, "primary"), "accent": (237, "tertiary"),
    "light": (238, "primaryFixed"), "error": (239, "error"),
    "spot": (240, "secondary"), "deep": (241, "primaryContainer"),
}
PILL = {"pill": 242, "onPill": 243, "dir": 244, "onDir": 245, "ok": 246}

# "receitas" do planeta: fonte (mistura de papéis) × brilho. O quadro congelado
# troca cada pixel pela receita mais próxima; com outro tema a receita é
# recalculada, então o desenho continua coerente.
FONTES = [
    ("deep", None, 0), ("deep", "base", .5), ("base", None, 0), ("base", "accent", .4),
    ("base", "accent", .8), ("light", None, 0), ("spot", None, 0), ("text", "accent", .5),
    ("text", None, 0),
]
BRILHOS = [.3, .55, .8, 1.0]
RECEITA_IDX = list(range(205, 232)) + list(range(247, 256))


def _rgb(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def _mix(a, b, t):
    return tuple(a[i] + (b[i] - a[i]) * t for i in range(3))


def _scale(c, k):
    return tuple(min(255, max(0, v * k)) for v in c)


def roles_rgb(cores):
    return {r: _rgb(cores.get(k, "808080")) for r, (_, k) in ROLES.items()}


def receitas(roles):
    """Lista [(índice, rgb)] das receitas do planeta para estes papéis."""
    out = []
    i = 0
    for a, b, t in FONTES:
        base = roles[a] if b is None else _mix(roles[a], roles[b], t)
        for k in BRILHOS:
            out.append((RECEITA_IDX[i], _scale(base, k)))
            i += 1
    return out


def pills(cores, modo):
    """Mesmas cores das pílulas que o hook do starship calculava (HCT)."""
    from materialyoucolor.hct import Hct
    dark = modo != "light"

    def hct(key):
        return Hct.from_int(0xFF000000 | int(cores[key].lstrip("#"), 16))

    def tone(key, t, chroma=None):
        h = hct(key)
        out = Hct.from_hct(h.hue, h.chroma if chroma is None else chroma, t)
        return "%06x" % (out.to_int() & 0xFFFFFF)

    LOW, HIGH = 6.0, 30.0
    f = min(max((hct("primaryPaletteKeyColor").chroma - LOW) / (HIGH - LOW), 0.0), 1.0)

    def pill(key, strong):
        k = hct(key)
        boost = lambda target: k.chroma + (max(k.chroma, target) - k.chroma) * f
        t = 82 if strong else 88
        if dark:
            return tone(key, t, boost(30 if strong else 18)), tone(key, 15)
        return (tone(key, t - 4, boost(max(k.chroma * 1.6, 56 if strong else 32))),
                tone(key, 15, boost(40 if strong else 24)))

    p_bg, p_fg = pill("primaryPaletteKeyColor", True)
    d_bg, d_fg = pill("secondaryPaletteKeyColor", False)
    return {"pill": p_bg, "onPill": p_fg, "dir": d_bg, "onDir": d_fg,
            "ok": p_bg if dark else cores["primary"].lstrip("#")}


def paleta(scheme):
    """{índice: 'rrggbb'} com tudo o que é reservado aqui."""
    cores = scheme["colours"]
    roles = roles_rgb(cores)
    out = {i: "%02x%02x%02x" % roles[r] for r, (i, _) in ROLES.items()}
    for i, c in receitas(roles):
        out[i] = "%02x%02x%02x" % tuple(int(v) for v in c)
    try:
        for k, v in pills(cores, scheme.get("mode")).items():
            out[PILL[k]] = v
    except Exception:
        for k in PILL:
            out[PILL[k]] = cores.get("primary", "808080").lstrip("#")
    return out


def osc(scheme):
    return "".join(f"\x1b]4;{i};rgb:{c[0:2]}/{c[2:4]}/{c[4:6]}\x1b\\"
                   for i, c in sorted(paleta(scheme).items()))
