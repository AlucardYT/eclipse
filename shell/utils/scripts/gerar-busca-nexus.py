#!/usr/bin/env python3
"""Gera modules/nexus/SearchIndex.js: todos os textos (qsTr/Tr.tr) de cada página do Nexus,
com o índice da página e da subpágina, para a busca das configurações.
Rode de novo depois de adicionar/editar páginas: python utils/scripts/gerar-busca-nexus.py"""
import json, re, unicodedata
from pathlib import Path

root = Path(__file__).resolve().parents[2]
nexus = root / "modules/nexus"

# subpáginas que dependem de estado (dispositivo/rede/app selecionado): o resultado abre a página raiz
NEEDS_STATE = {"AppInfo", "BtDeviceInfo", "BluetoothPairing", "NetworkDetailPage", "EthernetDetailPage",
               "AddVpnPage", "WallpaperCategory", "GameModeTargetsPage", "WorkspaceRulePage"}

files = {p.stem: p for p in (root / "modules").rglob("*.qml")}
strings = re.compile(r'(?:qsTr|Tr\.tr)\(\s*"((?:[^"\\]|\\.)+)"')


def norm(s):
    s = unicodedata.normalize("NFD", s.lower())
    return "".join(ch for ch in s if unicodedata.category(ch) != "Mn")


# PageCompRegistry: cada "Component {" no nível 0 é uma página; dentro dele, cada "Component { Nome {}" é uma subpágina
reg = (nexus / "PageCompRegistry.qml").read_text()
reg = reg[reg.index("pageComps"):reg.index("placeholderComp")]
pages, depth = [], 0
for line in reg.splitlines():
    s = line.split("//")[0].strip()
    if s.startswith("Component {"):
        if depth == 0:
            pages.append([])
        elif depth == 2:
            pages[-1].append(None)
    m = re.match(r"([A-Z]\w*)\s*\{\s*\}", s)
    if m and depth == 3:
        pages[-1][-1] = m.group(1)
    depth += s.count("{") - s.count("}")

entries, seen = [], set()
for p, subs in enumerate(pages):
    for sub, name in enumerate(subs):
        f = files.get(name)
        if not f:
            continue
        target = 0 if name in NEEDS_STATE else sub
        for t in strings.findall(f.read_text()):
            t = t.replace('\\"', '"').replace("%1", "").strip(" :.")
            if len(t) < 3 or len(t) > 90 or (p, t) in seen:
                continue
            seen.add((p, t))
            entries.append({"p": p, "s": target, "t": t, "n": norm(t)})

out = nexus / "SearchIndex.js"
out.write_text(".pragma library\n\n// Gerado por utils/scripts/gerar-busca-nexus.py — não edite à mão.\n"
               f"var entries = {json.dumps(entries, ensure_ascii=False, separators=(',', ':'))};\n")
print(f"{len(entries)} textos em {len(pages)} páginas -> {out}")
