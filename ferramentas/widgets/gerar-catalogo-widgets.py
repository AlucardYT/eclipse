#!/usr/bin/env python3
"""Gera shell/modules/widgets/catalogo.json a partir do WidgetsRegistry do ii:
[{id, nome, categoria, arquivo (relativo a modules/widgets/tipos), icone, descricao, config}]
Só entram os que têm o arquivo portado."""
import json
import re
from pathlib import Path

II = Path.home() / "Projetos/ii-p3drovfx/dots/.config/quickshell/ii/modules/ii/background/widgets/WidgetsRegistry.qml"
SHELL = Path(__file__).resolve().parent.parent.parent / "shell"
# dependem de partes grandes do ii que não vieram (overlay de notas, editor do EasyEffects)
SEM_SUPORTE = {"NotesWidget", "NotesWidget2x1", "EasyEffectsPresetWidget",
               # serviços do ii que o Eclipse não tem (e-mail, casa inteligente, prateleira de
               # arquivos, tempo de tela, LocalSend, tradutor, painel de busca/IA do ii)
               "EmailWidget", "EmailWidget2x1", "HomeDevicesWidget", "AtAGlanceWidget",
               "ShelfWidget1x1", "ShelfWidget2x1", "ShelfWidget1x2", "TranslatorWidget", "SendDropWidget",
               "ScreenTimeRingWidget", "ScreenTimeLimitsWidget", "BedtimeWidget", "BreakWidget",
               "DayBalanceWidget", "AiChatWidget", "QuickActionsWidget"}
s = II.read_text()
s = s[s.index("builtinWidgets"):]
s = s[:s.index("\n    ]")]
saida = []
for bloco in re.findall(r"\{(.*?)\n\s*\}", s, re.S):
    def campo(nome):
        m = re.search(r'"' + nome + r'"\s*:\s*(?:Translation\.tr\()?"((?:[^"\\]|\\.)*)"', bloco)
        return json.loads('"' + m.group(1) + '"') if m else ""
    m = re.search(r'Qt\.resolvedUrl\("([^"]+)"\)', bloco)
    if not m:
        continue
    arq = m.group(1)
    if not (SHELL / "modules/widgets/tipos" / arq).exists() or Path(arq).stem in SEM_SUPORTE:
        continue
    cfg = re.search(r'configEntryName:\s*"(\w+)"', (SHELL / "modules/widgets/tipos" / arq).read_text())
    saida.append({
        "id": campo("widgetId"),
        "nome": campo("name"),
        "categoria": campo("category"),
        "arquivo": arq,
        "icone": campo("icon") or "widgets",
        "descricao": campo("description"),
        "config": cfg.group(1) if cfg else campo("widgetId"),
    })
dest = SHELL / "modules/widgets/catalogo.json"
dest.write_text(json.dumps(saida, ensure_ascii=False, indent=1) + "\n")
cats = {}
for w in saida:
    cats[w["categoria"]] = cats.get(w["categoria"], 0) + 1
print(len(saida), "widgets:", cats)
