#!/usr/bin/env python3
import re
from pathlib import Path

II = Path.home() / "Projetos/ii-p3drovfx/dots/.config/quickshell/ii/modules/common/Config.qml"
DEST = Path(__file__).resolve().parent.parent.parent / "shell/modules/widgets/ii/Config.qml"

lines = II.read_text().split("\n")
start = next(i for i, l in enumerate(lines) if re.match(r"\s*JsonAdapter\s*\{", l) and i > 2290)
depth = 0
body = []
for l in lines[start:]:
    depth += l.count("{") - l.count("}")
    body.append(l)
    if depth == 0:
        break

DEFAULT = {"bool": "false", "int": "0", "real": "0", "string": '""', "var": "undefined", "list<var>": "[]", "color": '"transparent"', "list<string>": "[]", "list<int>": "[]", "list<real>": "[]"}
RE_PROP = re.compile(r"^(\s*)property\s+([\w<>]+)\s+(\w+)\s*:\s*(.*)$")
LITERAL = re.compile(r'''^(?:-?\d+(\.\d+)?|true|false|"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|\[[^\]]*\]|\(\{.*\}\)|\{\s*\})\s*(//.*)?$''')

out = []
i = 0
while i < len(body):
    l = body[i]
    s = l.strip()
    if s.startswith("//") or not s:
        i += 1
        continue
    m = RE_PROP.match(l)
    if m:
        ind, kind, name, value = m.groups()
        if value.startswith("JsonObject"):
            if value.count("{") == value.count("}"):
                inner = value[value.index("{") + 1:value.rindex("}")]
                out.append(f"{ind}property JsonObject {name}: JsonObject {{{inner}}}" if "root." not in inner else f"{ind}property JsonObject {name}: JsonObject {{}}")
                i += 1
                continue
            out.append(f"{ind}property JsonObject {name}: JsonObject {{")
            i += 1
            continue
        if value.count("[") > value.count("]") or value.count("{") > value.count("}") or value.count("(") > value.count(")"):
            j = i
            joined = value
            while (joined.count("[") > joined.count("]") or joined.count("{") > joined.count("}") or joined.count("(") > joined.count(")")) and j + 1 < len(body):
                j += 1
                joined += "\n" + body[j]
            i = j + 1
            clean = re.sub(r"//[^\n]*", "", joined)
            if re.search(r"\b(root|Directories|Translation|Appearance|Qt\.|Quickshell)\b", clean):
                out.append(f"{ind}property {kind} {name}: {DEFAULT.get(kind, 'undefined')}")
            else:
                joined = "\n".join(x for x in joined.split("\n") if not x.strip().startswith("//"))
                out.append(f"{ind}property {kind} {name}: {joined}")
            continue
        v = re.sub(r"\s*//.*$", "", value).rstrip(";")
        if LITERAL.match(v):
            out.append(f"{ind}property {kind} {name}: {v}")
        else:
            out.append(f"{ind}property {kind} {name}: {DEFAULT.get(kind, 'undefined')}")
        i += 1
        continue
    if s.startswith("}"):
        out.append(l[:len(l) - len(l.lstrip())] + "}")
    elif s.startswith("JsonAdapter"):
        out.append(l.replace("JsonAdapter {", "JsonAdapter {\n            id: adapter"))
    i += 1

DEST.write_text('''pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property alias options: adapter
    property bool ready: false

    function removeWidgetFromDesktop(widgetId: string): void {
        Widgets.removerTipo(widgetId);
    }

    function updateWidgetImagePath(instanceId: string, path: string): void {
        Widgets.definirOpcao(instanceId, "imagePath", path);
    }

    Timer {
        id: saveTimer

        interval: 300
        onTriggered: configFile.writeAdapter()
    }

    FileView {
        id: configFile

        path: `${Quickshell.env("HOME")}/.config/eclipse/widgets-ii.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.ready = true
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
            root.ready = true;
        }
        onAdapterUpdated: saveTimer.restart()

''' + "\n".join("    " + l if l.strip() else l for l in out) + '''
    }
}
''')
print(f"{DEST}: {len(out)} lines")
