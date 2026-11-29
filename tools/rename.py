#!/usr/bin/env python3
import os
import re
import subprocess
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

SCOPE = ["shell", "cli", "plugin", "extras", "CMakeLists.txt", "dots", "plugins"]
SKIP = (
    "dots/firefox/",
    "dots/packages/",
    "dots/vscode/caelestia-vscode-integration/",
    "dots/nvim/",
    "dots/README.md",
    "cli/README.md",
)

FIRST = [
    ("AlucardYT/caelestia-shell", "AlucardYT/eclipse"),
    ("AlucardYT/caelestia-alucard", "AlucardYT/eclipse"),
]

PROTECT = re.compile("|".join([
    r"https?://[^\s\"'`)<>\]]*",
    r"[Cc]aelestia[Ff]ox[\w@.]*",
    r"caelestia-(?:firefox-theme|firefox-integration|vscode-integration|tailscale|chromium|update|enviar|alucard)",
    r"caelestia_(?:tweaks|update)",
    r"Caelestia-Live-Wallpapers-Integration",
    r"caelestia-dots",
    r"op-caelestia-shell",
    r"[Tt]hemes/caelestia",
    r"caelestia\.(?:theme|colors|yaml)\b",
    r"colors/caelestia",
    r"plugins/caelestia\.lua",
    r"(?:color_theme|current_theme|color_scheme)\s*=?\s*\"?caelestia",
    r"\"workbench\.colorTheme\":\s*\"Caelestia\"",
    r"policy_dir / \"caelestia\.json\"",
    r"caelestia\.org",
    r"system24-caelestia",
    r"io\.github\.alucky\.Caelestia\w*",
]))

GENERAL = [("CAELESTIA", "ECLIPSE"), ("Caelestia", "Eclipse"), ("caelestia", "eclipse")]


def rename(text):
    for a, b in FIRST:
        text = text.replace(a, b)
    saved = []

    def save(m):
        saved.append(m.group(0))
        return f"\0{len(saved) - 1}\0"

    text = PROTECT.sub(save, text)
    for a, b in GENERAL:
        text = text.replace(a, b)
    return re.sub(r"\0(\d+)\0", lambda m: saved[int(m.group(1))], text)


def files():
    out = subprocess.run(["git", "ls-files", "-z", "--", *SCOPE], cwd=ROOT,
                         capture_output=True, check=True).stdout
    for f in out.decode().split("\0"):
        if f and not f.startswith(SKIP) and not os.path.islink(os.path.join(ROOT, f)):
            yield f


def main():
    dry_run = "--dry-run" in sys.argv
    changed, renames = 0, []
    for f in files():
        path = os.path.join(ROOT, f)
        with open(path, "rb") as fh:
            data = fh.read()
        if b"\0" not in data[:8192]:
            try:
                text = data.decode()
            except UnicodeDecodeError:
                text = None
            if text is not None:
                new = rename(text)
                if new != text:
                    changed += 1
                    if not dry_run:
                        with open(path, "w") as fh:
                            fh.write(new)
        dest = rename(f)
        if dest != f:
            renames.append((f, dest))

    for src, dest in renames:
        print(f"{src} → {dest}")
        if not dry_run:
            os.makedirs(os.path.dirname(os.path.join(ROOT, dest)), exist_ok=True)
            subprocess.run(["git", "mv", src, dest], cwd=ROOT, check=True)
    print(f"{changed} files changed, {len(renames)} renamed")


if __name__ == "__main__":
    main()
