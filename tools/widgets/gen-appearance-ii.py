#!/usr/bin/env python3
import re
from pathlib import Path

II = Path.home() / "Projetos/ii-p3drovfx/dots/.config/quickshell/ii/modules/common/Appearance.qml"
DEST = Path(__file__).resolve().parent.parent.parent / "shell/modules/widgets/ii/Appearance.qml"
s = II.read_text()

def drop_block(text, start_regex):
    m = re.search(start_regex, text, re.M)
    if not m:
        return text
    i = text.index("{", m.start())
    n = 0
    for j in range(i, len(text)):
        if text[j] == "{": n += 1
        elif text[j] == "}":
            n -= 1
            if n == 0:
                return text[:m.start()] + text[j + 1:]
    return text

s = s.replace('import "HyprlandBlur.js" as HyprlandBlur\n', "")
s = re.sub(r"^import qs\.modules\.common\.functions\n", "", s, flags=re.M)
s = re.sub(r"^import qs\.services\n", "import qs.services\nimport qs.modules.widgets.ii\n", s, flags=re.M)
s = re.sub(r"HyprlandConfig\.\w+", "undefined", s)
s = drop_block(s, r"^    Connections \{\n        target: HyprlandConfig")
s = re.sub(r"PanelFamily\.\w+", "undefined", s)
s = drop_block(s, r"^    onWindowRoundingChanged:")
s = drop_block(s, r"^    ColorQuantizer \{")
s = re.sub(r"wallColorQuant\.colors\[0\]", '"#888888"', s)
s = re.sub(r"HyprlandBlur\.\w+\([^)]*\)", "\"\"", s)

def colour(m):
    ind, name, _default = m.groups()
    return f'{ind}property color {name}: Colours.palette.{name}'
block_start = s.index("    m3colors: QtObject {")
block_end = s.index("\n    }\n", block_start)
block = s[block_start:block_end]
block = re.sub(r'^(\s+)property color ((?:m3|term)\w+):\s*("[^"]*")', colour, block, flags=re.M)
block = re.sub(r"^(\s+)property bool darkmode:.*$", r"\1property bool darkmode: !Colours.light", block, flags=re.M)
s = s[:block_start] + block + s[block_end:]

s = s.replace("property string main: Config.options.appearance.fonts.main", "property string main: EclipseFonts.corpo || Config.options.appearance.fonts.main")
s = s.replace("property string title: Config.options.appearance.fonts.title", "property string title: EclipseFonts.titulo || Config.options.appearance.fonts.title")
s = s.replace("property string monospace: Config.options.appearance.fonts.monospace", "property string monospace: EclipseFonts.mono || Config.options.appearance.fonts.monospace")
s = s.replace("property string numbers: Config.options.appearance.fonts.numbers", "property string numbers: EclipseFonts.relogio || Config.options.appearance.fonts.numbers")
s = s.replace("property string reading: Config.options.appearance.fonts.reading", "property string reading: EclipseFonts.corpo || Config.options.appearance.fonts.reading")
s = s.replace("property string expressive: Config.options.appearance.fonts.expressive", "property string expressive: EclipseFonts.titulo || Config.options.appearance.fonts.expressive")
s = s.replace("Quickshell.execDetached(", "root._noop(")
s = re.sub(r"(\w+Process)\.running\s*=\s*true", "void 0", s)
s = s.replace("Singleton {\n    id: root", "Singleton {\n    id: root\n\n    function _noop(args: var): void {}", 1)
DEST.write_text(s)
print(DEST, len(s.splitlines()), "lines,", block.count("Colours.palette"), "colours bound to Eclipse")
