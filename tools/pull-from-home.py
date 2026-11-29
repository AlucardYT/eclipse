#!/usr/bin/env python3
import os
import shutil
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "installer"))
from eclipse_central import plugins  # noqa: E402

HOME = os.path.expanduser("~")
SKIP = ("__pycache__", ".venv", "logs")


def skipped(name):
    return name in SKIP or name.endswith(".log") or ".bak" in name


def pull(src, dest):
    if os.path.islink(src):
        if os.path.realpath(src) == os.path.realpath(dest):
            return
        if os.path.lexists(dest):
            os.remove(dest)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        os.symlink(os.readlink(src), dest)
        return
    if os.path.isdir(src):
        for name in os.listdir(src):
            if not skipped(name):
                pull(os.path.join(src, name), os.path.join(dest, name))
        return
    os.makedirs(os.path.dirname(dest), exist_ok=True)
    shutil.copy2(src, dest)
    if plugins.is_text(dest):
        with open(dest) as f:
            text = f.read()
        if HOME in text:
            with open(dest, "w") as f:
                f.write(text.replace(HOME, "@HOME@"))


def main():
    installed = plugins.installed()
    if installed is None:
        print("Eclipse isn't installed here (no ~/.local/state/eclipse/instalado.json)")
        return 1
    found = plugins.all_plugins()
    for pid in sorted(installed):
        p = found.get(pid)
        if not p:
            continue
        for rel in p.home:
            src = os.path.join(HOME, rel)
            if os.path.lexists(src):
                pull(src, os.path.join(p.dir, "home", rel))
            else:
                print(f"{pid}: ~/{rel} doesn't exist in home")
    return 0


if __name__ == "__main__":
    sys.exit(main())
