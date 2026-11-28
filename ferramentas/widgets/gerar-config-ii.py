#!/usr/bin/env python3
"""Gera shell/modules/widgets/ii/Config.qml: só a árvore de opções do Config do ii (os padrões),
guardada em ~/.config/eclipse/widgets-ii.json. Valores que não são literais (dependem de outros
singletons do ii) viram o padrão do tipo. Rodar de novo regenera."""
import re
from pathlib import Path

II = Path.home() / "Projetos/ii-p3drovfx/dots/.config/quickshell/ii/modules/common/Config.qml"
DEST = Path(__file__).resolve().parent.parent.parent / "shell/modules/widgets/ii/Config.qml"

linhas = II.read_text().split("\n")
# o JsonAdapter das opções: "property JsonObject ..." dentro do segundo FileView (path: root.filePath)
ini = next(i for i, l in enumerate(linhas) if re.match(r"\s*JsonAdapter\s*\{", l) and i > 2290)
nivel = 0
corpo = []
for l in linhas[ini:]:
    nivel += l.count("{") - l.count("}")
    corpo.append(l)
    if nivel == 0:
        break

PADRAO = {"bool": "false", "int": "0", "real": "0", "string": '""', "var": "undefined", "list<var>": "[]", "color": '"transparent"', "list<string>": "[]", "list<int>": "[]", "list<real>": "[]"}
RE_PROP = re.compile(r"^(\s*)property\s+([\w<>]+)\s+(\w+)\s*:\s*(.*)$")
LITERAL = re.compile(r'''^(?:-?\d+(\.\d+)?|true|false|"(?:[^"\\]|\\.)*"|'(?:[^'\\]|\\.)*'|\[[^\]]*\]|\(\{.*\}\)|\{\s*\})\s*(//.*)?$''')

saida = []
pular = 0  # dentro de valor multilinha não literal
i = 0
while i < len(corpo):
    l = corpo[i]
    s = l.strip()
    if s.startswith("//") or not s:
        i += 1
        continue
    m = RE_PROP.match(l)
    if m:
        ind, tipo, nome, valor = m.groups()
        if valor.startswith("JsonObject"):
            if valor.count("{") == valor.count("}"):
                # JsonObject numa linha só: o conteúdo vai inteiro se for literal, senão vazio
                dentro = valor[valor.index("{") + 1:valor.rindex("}")]
                saida.append(f"{ind}property JsonObject {nome}: JsonObject {{{dentro}}}" if "root." not in dentro else f"{ind}property JsonObject {nome}: JsonObject {{}}")
                i += 1
                continue
            saida.append(f"{ind}property JsonObject {nome}: JsonObject {{")
            i += 1
            continue
        # valor multilinha ([ ... ] ou ({ ... })): junta até fechar
        if valor.count("[") > valor.count("]") or valor.count("{") > valor.count("}") or valor.count("(") > valor.count(")"):
            j = i
            junto = valor
            while (junto.count("[") > junto.count("]") or junto.count("{") > junto.count("}") or junto.count("(") > junto.count(")")) and j + 1 < len(corpo):
                j += 1
                junto += "\n" + corpo[j]
            i = j + 1
            limpo = re.sub(r"//[^\n]*", "", junto)
            if re.search(r"\b(root|Directories|Translation|Appearance|Qt\.|Quickshell)\b", limpo):
                saida.append(f"{ind}property {tipo} {nome}: {PADRAO.get(tipo, 'undefined')}")
            else:
                saida.append(f"{ind}property {tipo} {nome}: {junto}")
            continue
        v = re.sub(r"\s*//.*$", "", valor).rstrip(";")
        if LITERAL.match(v):
            saida.append(f"{ind}property {tipo} {nome}: {v}")
        else:
            saida.append(f"{ind}property {tipo} {nome}: {PADRAO.get(tipo, 'undefined')}")
        i += 1
        continue
    if s.startswith("}"):
        saida.append(l[:len(l) - len(l.lstrip())] + "}")
    elif s.startswith("JsonAdapter"):
        saida.append(l.replace("JsonAdapter {", "JsonAdapter {\n            id: adaptador"))
    i += 1

DEST.write_text('''pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// camada Eclipse — gerado por ferramentas/gerar-config-ii.py, não edite à mão.
// A árvore de opções do ii (só os padrões) para os widgets portados; as mudanças ficam em
// ~/.config/eclipse/widgets-ii.json.
Singleton {
    id: root

    readonly property alias options: adaptador
    property bool ready: false

    function removeWidgetFromDesktop(widgetId: string): void {
        Widgets.removerTipo(widgetId);
    }

    function updateWidgetImagePath(instanceId: string, path: string): void {
        Widgets.definirOpcao(instanceId, "imagePath", path);
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.config/eclipse/widgets-ii.json`
        watchChanges: true
        onFileChanged: reload()
        onLoaded: root.ready = true
        onLoadFailed: error => {
            if (error === FileViewError.FileNotFound)
                writeAdapter();
            root.ready = true;
        }
        onAdapterUpdated: writeAdapter()

''' + "\n".join("    " + l if l.strip() else l for l in saida) + '''
    }
}
''')
print(f"{DEST}: {len(saida)} linhas")
