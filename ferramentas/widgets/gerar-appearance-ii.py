#!/usr/bin/env python3
"""Gera shell/modules/widgets/ii/Appearance.qml a partir do Appearance do ii, com as cores
vindas da paleta do Eclipse (Colours) e sem os efeitos colaterais do ii (hyprctl, quantizador)."""
import re
from pathlib import Path

II = Path.home() / "Projetos/ii-p3drovfx/dots/.config/quickshell/ii/modules/common/Appearance.qml"
DEST = Path(__file__).resolve().parent.parent.parent / "shell/modules/widgets/ii/Appearance.qml"
s = II.read_text()

def tirar_bloco(texto, inicio_regex):
    m = re.search(inicio_regex, texto, re.M)
    if not m:
        return texto
    i = texto.index("{", m.start())
    n = 0
    for j in range(i, len(texto)):
        if texto[j] == "{": n += 1
        elif texto[j] == "}":
            n -= 1
            if n == 0:
                return texto[:m.start()] + texto[j + 1:]
    return texto

s = s.replace('import "HyprlandBlur.js" as HyprlandBlur\n', "")
s = re.sub(r"^import qs\.modules\.common\.functions\n", "", s, flags=re.M)
# Eclipse.Config traz um "Config" próprio: a camada vem depois para o Config do ii ganhar
s = re.sub(r"^import qs\.services\n", "import qs.services\nimport qs.modules.widgets.ii\n", s, flags=re.M)
s = re.sub(r"HyprlandConfig\.\w+", "undefined", s)
s = tirar_bloco(s, r"^    Connections \{\n        target: HyprlandConfig")
s = re.sub(r"PanelFamily\.\w+", "undefined", s)
s = tirar_bloco(s, r"^    onWindowRoundingChanged:")
s = tirar_bloco(s, r"^    ColorQuantizer \{")
s = re.sub(r"wallColorQuant\.colors\[0\]", '"#888888"', s)
s = re.sub(r"HyprlandBlur\.\w+\([^)]*\)", "\"\"", s)

# cores: paleta do Eclipse
def cor(m):
    ind, nome, padrao = m.groups()
    return f'{ind}property color {nome}: Colours.palette.{nome}'
bloco_ini = s.index("    m3colors: QtObject {")
bloco_fim = s.index("\n    }\n", bloco_ini)
bloco = s[bloco_ini:bloco_fim]
bloco = re.sub(r'^(\s+)property color ((?:m3|term)\w+):\s*("[^"]*")', cor, bloco, flags=re.M)
bloco = re.sub(r"^(\s+)property bool darkmode:.*$", r"\1property bool darkmode: !Colours.light", bloco, flags=re.M)
s = s[:bloco_ini] + bloco + s[bloco_fim:]

# fontes do Eclipse (Nexus › Interface) no lugar das do ii
s = s.replace("property string main: Config.options.appearance.fonts.main", "property string main: FontesEclipse.corpo || Config.options.appearance.fonts.main")
s = s.replace("property string title: Config.options.appearance.fonts.title", "property string title: FontesEclipse.titulo || Config.options.appearance.fonts.title")
s = s.replace("property string monospace: Config.options.appearance.fonts.monospace", "property string monospace: FontesEclipse.mono || Config.options.appearance.fonts.monospace")
s = s.replace("property string numbers: Config.options.appearance.fonts.numbers", "property string numbers: FontesEclipse.relogio || Config.options.appearance.fonts.numbers")
# nada de mexer no Hyprland: o Eclipse cuida de bordas, blur, cantos e gaps
s = s.replace("Quickshell.execDetached(", "root._semEfeito(")
s = re.sub(r"(\w+Process)\.running\s*=\s*true", r"void 0 /* \1 desligado na camada Eclipse */", s)
s = s.replace("Singleton {\n    id: root", "Singleton {\n    id: root\n\n    function _semEfeito(args: var): void {}", 1)
s = s.replace("Singleton {\n    id: root", "// camada Eclipse — gerado por ferramentas/gerar-appearance-ii.py, não edite à mão.\n// O Appearance do ii com as cores da paleta do Eclipse, para os widgets portados.\nSingleton {\n    id: root", 1)
DEST.write_text(s)
print(DEST, len(s.splitlines()), "linhas;", bloco.count("Colours.palette"), "cores ligadas ao Eclipse")
