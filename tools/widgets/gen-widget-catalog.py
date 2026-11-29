#!/usr/bin/env python3
import json
import re
from pathlib import Path

II = Path.home() / "Projetos/ii-p3drovfx/dots/.config/quickshell/ii/modules/ii/background/widgets/WidgetsRegistry.qml"
SHELL = Path(__file__).resolve().parent.parent.parent / "shell"
UNSUPPORTED = {"NotesWidget", "NotesWidget2x1", "EasyEffectsPresetWidget",
               "EmailWidget", "EmailWidget2x1", "HomeDevicesWidget", "AtAGlanceWidget",
               "ShelfWidget1x1", "ShelfWidget2x1", "ShelfWidget1x2", "TranslatorWidget", "SendDropWidget",
               "ScreenTimeRingWidget", "ScreenTimeLimitsWidget", "BedtimeWidget", "BreakWidget",
               "DayBalanceWidget", "AiChatWidget", "QuickActionsWidget"}
s = II.read_text()
s = s[s.index("builtinWidgets"):]
s = s[:s.index("\n    ]")]
out = []
for block in re.findall(r"\{(.*?)\n\s*\}", s, re.S):
    def field(name):
        m = re.search(r'"' + name + r'"\s*:\s*(?:Translation\.tr\()?"((?:[^"\\]|\\.)*)"', block)
        return json.loads('"' + m.group(1) + '"') if m else ""
    m = re.search(r'Qt\.resolvedUrl\("([^"]+)"\)', block)
    if not m:
        continue
    path = m.group(1)
    if not (SHELL / "modules/widgets/types" / path).exists() or Path(path).stem in UNSUPPORTED:
        continue
    cfg = re.search(r'configEntryName:\s*"(\w+)"', (SHELL / "modules/widgets/types" / path).read_text())
    out.append({
        "id": field("widgetId"),
        "nome": field("name"),
        "categoria": field("category"),
        "arquivo": path,
        "icone": field("icon") or "widgets",
        "descricao": field("description"),
        "config": cfg.group(1) if cfg else field("widgetId"),
    })
dest = SHELL / "modules/widgets/catalog.json"
dest.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
counts = {}
for w in out:
    counts[w["categoria"]] = counts.get(w["categoria"], 0) + 1
print(len(out), "widgets:", counts)
