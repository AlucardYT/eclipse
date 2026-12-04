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

for e in errors:
    print(f"FEATURE {e}")
print(f"FEATURES {len(ids)} ERRORS {len(errors)}")
sys.exit(1 if errors else 0)
