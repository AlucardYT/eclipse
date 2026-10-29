#!/usr/bin/env python3
"""Gera a config estática do fastfetch (config.jsonc + planet-logo.txt) com o
mesmo visual do planet.py: planeta parado, caixa arredondada, aba "caelestia
shell" e as cores do wallpaper.

Roda pelo hook ~/.config/caelestia/hooks.d/fastfetch quando o scheme muda.
Não edite config.jsonc à mão: edite aqui.
"""
import json
import re
import os
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import planet  # noqa: E402

HERE = planet.HERE
IW = planet.INFO_MAX  # mesma largura interna do painel animado
RST = "\x1b[0m"
# coluna da borda direita: logo + espaço + caixa (IW + 2 bordas). Campos de
# largura variável pulam direto para ela, então a borda sempre fecha alinhada.
RIGHT = planet.W + planet.GAP + IW + 2
BOLD = "\x1b[1m"


def sgr(c):
    return "38;2;%d;%d;%d" % tuple(int(v) for v in c)


def packages_format():
    """Só os gerenciadores com pacotes, como no animado (maior primeiro)."""
    try:
        raw = subprocess.run(["fastfetch", "-c", planet.INFO_CFG, "--format", "json"],
                             capture_output=True, text=True, timeout=10).stdout
        p = next(m["result"] for m in json.loads(raw) if m["type"] == "Packages")
    except Exception:
        return "{all}"
    groups = {}
    for k, v in p.items():
        if k == "all" or not isinstance(v, int) or v <= 0:
            continue
        name = re.sub(r"(System|User)$", "", k)
        var = f"{name}-all" if name in ("flatpak", "snap", "brew", "nix") else name
        groups[name] = (groups.get(name, (0, var))[0] + v, var)
    order = sorted(groups.items(), key=lambda kv: -kv[1][0])
    return " · ".join(f"{{{var}}} {name}" for name, (_, var) in order) or "{all}"


def main():
    P = planet.Palette()
    B, M, T, A, F, HB = (planet.fg(c) for c in (P.border, P.muted, P.text, P.accent, P.faint, P.base))

    with open(os.path.join(HERE, "planet-logo.txt"), "w") as f:
        f.write("\n".join(planet.render_logo(P, 0.0)) + "\n")

    def custom(text):
        return {"type": "custom", "format": text + RST}

    def header(left, right, title):
        lab = f" ✦ {title} "
        fill = IW - 1 - len(lab)
        return custom(f"{B}{left}─{A}{BOLD}{lab}{RST}{B}{'─' * fill}{right}")

    # prefixo " ICON  key    ✦ " = 13 colunas; o valor ocupa o resto menos 1
    room = IW - 13 - 1

    def row(mtype, icon, key, fmt, **extra):
        return {
            "type": mtype,
            "key": f"{B}│{RST} {HB}{icon}{RST}  {M}{key:<6}{RST} {A}✦{RST} {T}",
            "keyColor": "",
            "format": fmt + f"{RST}\x1b[{RIGHT}G{B}│{RST}",
            **extra,
        }

    def text(var):
        return f"{{{var}<-{room}}}"

    def usage(used, total, pct, bar):
        # " 6.57 GiB / 15.40 GiB      ▰▰▰▱▱▱▱▱ 43%", barra junto da borda
        left = f"{{{used}>9}} / {{{total}<-10}}"
        pad = room - 22 - 8 - 1 - 3
        return f"{left}{' ' * pad}{{{bar}}}{M} {{{pct}}}"

    # mesmo truque do animado: aba à direita, "system" alinhado com os demais
    tab = f" {A}✦ {T}{BOLD}caelestia{RST} {M}shell{RST} "
    tw = len(" ✦ caelestia shell ")
    lab = " ✦ system "
    fill = IW - 4 - len(lab) - tw
    indent = " " * (2 + len(lab) + fill)

    modules = [
        custom(f"{indent}{B}╭{'─' * tw}╮"),
        custom(f"{indent}{B}│{RST}{tab}{B}│"),
        custom(f"{B}╭─{A}{BOLD}{lab}{RST}{B}{'─' * fill}┴{'─' * tw}┴─╮"),
        row("os", "", "os", "{pretty-name} {arch}"),
        row("kernel", "", "kernel", text("release")),
        row("uptime", "\U000f0150", "uptime",
            "{?days}{days}d {?}{?hours}{hours}h {?}{minutes}m"),
        row("packages", "\U000f03d6", "pkgs", packages_format()),
        header("├", "┤", "desktop"),
        row("de", "", "de", "{pretty-name} {version}"),
        row("wm", "", "wm", "{pretty-name} {version} ({protocol-name})"),
        row("terminal", "", "term", "{pretty-name} {version}"),
        row("shell", "", "shell", "{pretty-name} {version}"),
        header("├", "┤", "hardware"),
        row("cpu", "", "cpu", "{name} ({cores-physical})"),
        row("gpu", "\U000f08ae", "gpu", text("name")),
        row("memory", "\U000f035b", "mem",
            usage("used", "total", "percentage", "percentage-bar")),
        row("disk", "\U000f02ca", "disk",
            usage("size-used", "size-total", "size-percentage", "size-percentage-bar"),
            folders="/"),
        custom(f"{B}╰─ " + " ".join(planet.fg(c) + "●" for c in P.terms)
               + f"{B} {'─' * (IW - 1 - 17)}╯"),
    ]
    config = {
        "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
        "logo": {
            "type": "file-raw",
            "source": os.path.join(HERE, "planet-logo.txt"),
            "padding": {"top": 0, "right": planet.GAP},
        },
        "display": {
            "separator": "",
            "bar": {
                "char": {"elapsed": "▰", "total": "▱"},
                "border": {"left": "", "right": ""},
                "width": 8,
                "color": {"elapsed": sgr(P.base), "total": sgr(P.faint)},
            },
            "percent": {
                "type": ["num", "bar"],
                "green": 85, "yellow": 85,
                "color": {"green": sgr(P.muted), "yellow": sgr(P.muted), "red": sgr(P.error)},
            },
        },
        "modules": modules,
    }
    with open(os.path.join(HERE, "config.jsonc"), "w") as f:
        f.write("// Gerado por ~/.config/fastfetch/static.py — edite lá, não aqui.\n")
        json.dump(config, f, ensure_ascii=False, indent=2)
        f.write("\n")


if __name__ == "__main__":
    main()
