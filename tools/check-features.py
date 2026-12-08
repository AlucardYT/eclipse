#!/usr/bin/env python3
import json
import re
import sys
from pathlib import Path

shell = Path(__file__).resolve().parent.parent / "shell"
registry = json.loads((shell / "features.json").read_text())
ids = {f["id"] for f in registry}
errors = []

for f in registry:
    for dep in f.get("requires", []):
        if dep not in ids:
            errors.append(f"{f['id']}: unknown requirement {dep}")

used = set()
pattern = re.compile(r'Features\.(?:on|set)\("([a-z0-9]+)"|feature: "([a-z0-9]+)"')
for path in shell.rglob("*.qml"):
    for match in pattern.finditer(path.read_text(errors="ignore")):
        fid = match.group(1) or match.group(2)
        used.add(fid)
        if fid not in ids:
            errors.append(f"{path.relative_to(shell)}: unknown feature {fid}")

slots = {s for f in registry for key in ("bar", "toggles") for s in f.get(key, [])}
for f in registry:
    if not f.get("core") and f["id"] not in used and not any(s in slots for s in f.get("bar", []) + f.get("toggles", [])):
        errors.append(f"{f['id']}: never gated in the shell")

types = {"bool", "int", "real", "choice", "text", "color", "list"}
stores = {"own", "feature", "shell", "tokens", "extras", "sunrice", "dock", "pauser", "wallpapers"}
pt = json.loads((shell / "i18n/pt_BR.json").read_text())
settings = 0
for f in registry:
    texts = [f["name"], f["description"]]
    if f.get("settings"):
        path = shell / f["settings"]
        if not path.exists():
            errors.append(f"{f['id']}: missing schema {f['settings']}")
            continue
        entries = json.loads(path.read_text())
        keys = {e.get("key") for e in entries}
        if len(keys) != len(entries):
            errors.append(f"{f['id']}: duplicated or missing keys")
        for e in entries:
            settings += 1
            sid = f"{f['id']}.{e.get('key')}"
            if e.get("type") not in types:
                errors.append(f"{sid}: unknown type {e.get('type')}")
            store = e.get("source", "own:").split(":")[0]
            if store not in stores:
                errors.append(f"{sid}: unknown store {store}")
            if store == "own" and "default" not in e:
                errors.append(f"{sid}: own setting without default")
            if e.get("type") == "choice":
                values = [o["value"] for o in e.get("options", [])]
                if not values:
                    errors.append(f"{sid}: choice without options")
                elif "default" in e and e["default"] not in values:
                    errors.append(f"{sid}: default not among options")
            req, _, wanted = e.get("requires", "").lstrip("!").partition("=")
            dep = next((x for x in entries if x.get("key") == req), None)
            if req and wanted:
                if dep is None or dep.get("type") != "choice" or wanted not in [o["value"] for o in dep.get("options", [])]:
                    errors.append(f"{sid}: requires unknown choice value {req}={wanted}")
            elif req and (dep is None or dep.get("type") != "bool"):
                errors.append(f"{sid}: requires unknown bool {req}")
            texts += [e.get(k) for k in ("label", "description", "group") if e.get(k)]
            texts += [o["label"] for o in e.get("options", [])]
    for t in texts:
        if t not in pt:
            errors.append(f"{f['id']}: no pt_BR translation for {t!r}")

categories = {"home", "appearance", "desktop", "bar", "panels", "network", "bluetooth", "displays", "media", "phone", "apps", "hyprland", "system", "modules"}
sections = json.loads((shell / "settings/sections.json").read_text())
keys = set()
legacy = set()
for s in sections:
    key = f"{s.get('category')}/{s.get('id')}"
    if s.get("id") in {x.split("/")[1] for x in keys}:
        errors.append(f"section {key}: duplicated id")
    keys.add(key)
    if s.get("category") not in categories:
        errors.append(f"section {key}: unknown category")
    if s.get("feature") and s["feature"] not in ids:
        errors.append(f"section {key}: unknown feature {s['feature']}")
    for page in [s] + s.get("subpages", []):
        if (page is not s or page.get("component")) and not (shell / page.get("component", "")).is_file():
            errors.append(f"section {key}: missing component {page.get('component')}")
        if page.get("title") not in pt:
            errors.append(f"section {key}: no pt_BR translation for {page.get('title')!r}")
        if page.get("legacy"):
            pair = tuple(page["legacy"])
            if pair in legacy:
                errors.append(f"section {key}: legacy page {pair} used twice")
            legacy.add(pair)
    if s.get("description") and s["description"] not in pt:
        errors.append(f"section {key}: no pt_BR translation for {s['description']!r}")
    if not s.get("component") and not any(e.get("section") == s.get("id") for f in registry if f.get("settings") and (shell / f["settings"]).exists() for e in json.loads((shell / f["settings"]).read_text())):
        errors.append(f"section {key}: no component and no settings")
    if len({p["id"] for p in s.get("subpages", [])}) != len(s.get("subpages", [])):
        errors.append(f"section {key}: duplicated subpage id")

for e in errors:
    print(f"FEATURE {e}")
print(f"FEATURES {len(ids)} SETTINGS {settings} SECTIONS {len(sections)} ERRORS {len(errors)}")
sys.exit(1 if errors else 0)
