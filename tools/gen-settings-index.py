#!/usr/bin/env python3
import json
import re
import unicodedata
from pathlib import Path

shell = Path(__file__).resolve().parent.parent / "shell"
sections = json.loads((shell / "settings/sections.json").read_text())
schema = set()
for f in json.loads((shell / "features.json").read_text()):
    if f.get("settings"):
        for e in json.loads((shell / f["settings"]).read_text()):
            schema.update(e.get(k) for k in ("label", "description") if e.get(k))

pattern = re.compile(r'Tr\.tr(?:Ctx)?\("((?:[^"\\]|\\.)*)"')


def fold(text):
    return "".join(c for c in unicodedata.normalize("NFD", text.lower()) if unicodedata.category(c) != "Mn")


out = []
for s in sections:
    base = f"{s['category']}/{s['id']}"
    pages = ([(base, s["component"], s["title"])] if s.get("component") else []) + [(f"{base}/{p['id']}", p["component"], p["title"]) for p in s.get("subpages", [])]
    for route, component, title in pages:
        path = shell / component
        if not path.exists():
            continue
        seen = {title}
        for text in pattern.findall(path.read_text()):
            text = text.replace('\\"', '"')
            if text in seen or text in schema:
                continue
            seen.add(text)
            if "%" in text or len(re.sub(r"[^A-Za-zÀ-ÿ]", "", text)) < 3:
                continue
            out.append({"route": route, "t": text, "n": fold(text)})

target = shell / "settings/search-index.json"
target.write_text(json.dumps(out, ensure_ascii=False, indent=1) + "\n")
print(f"{len(out)} texts from {len(sections)} sections")
