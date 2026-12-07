#!/usr/bin/env python3
import configparser
import json
import os
import re
import subprocess
import sys
from pathlib import Path

HOME = Path.home()
EXTS = (".svg", ".png")


def data_dirs() -> list[Path]:
    home = Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share")
    sys_dirs = os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"
    return [HOME / ".icons", home / "icons"] + [Path(d) / "icons" for d in sys_dirs.split(":") if d]


def theme_dirs(name: str) -> list[Path]:
    return [d / name for d in data_dirs() if (d / name / "index.theme").is_file()]


def read_index(name: str) -> configparser.SectionProxy | None:
    for d in theme_dirs(name):
        cp = configparser.ConfigParser(interpolation=None, strict=False)
        try:
            cp.read(d / "index.theme", encoding="utf-8")
        except (configparser.Error, UnicodeDecodeError):
            continue
        if cp.has_section("Icon Theme"):
            return cp["Icon Theme"]
    return None


def has_apps(section: configparser.SectionProxy) -> bool:
    dirs = section.get("Directories", "") + "," + section.get("ScaledDirectories", "")
    return any("apps" in d for d in dirs.split(","))


def family_of(name: str) -> tuple[str, str]:
    m = re.match(r"^(.*?)[-_ ]?(light|dark)$", name, re.IGNORECASE)
    if m and m.group(1):
        return m.group(1), m.group(2).lower()
    return name, ""


def list_themes() -> None:
    seen: set[str] = set()
    families: dict[str, dict] = {}
    for base in data_dirs():
        if not base.is_dir():
            continue
        for d in sorted(base.iterdir()):
            name = d.name
            if name in seen or name in ("hicolor", "locolor", "default") or not (d / "index.theme").is_file():
                continue
            seen.add(name)
            section = read_index(name)
            if section is None or section.getboolean("Hidden", False) or not has_apps(section):
                continue
            fam, variant = family_of(name)
            entry = families.setdefault(fam, {"family": fam, "light": "", "dark": "", "plain": ""})
            entry[variant or "plain"] = name
    out = []
    for f in families.values():
        if f["plain"] and not (f["light"] or f["dark"]):
            label = f["plain"]
        else:
            label = f["family"]
        out.append({"id": label, "light": f["light"] or f["plain"] or f["dark"], "dark": f["dark"] or f["plain"] or f["light"]})
    themes = sorted(out, key=lambda x: x["id"].lower())
    try:
        theme_cfg = json.loads((HOME / ".config/eclipse/cli.json").read_text()).get("theme", {})
    except (FileNotFoundError, json.JSONDecodeError):
        theme_cfg = {}
    current = theme_cfg.get("iconThemeLight") or theme_cfg.get("iconTheme") or current_theme()
    active = next((t["id"] for t in themes if current in (t["light"], t["dark"])), "")
    print(json.dumps({"themes": themes, "active": active}))


def current_theme() -> str:
    try:
        qt = json.loads((HOME / ".config/qtengine/config.json").read_text())
        return qt.get("theme", {}).get("iconTheme") or qt.get("iconTheme") or ""
    except (FileNotFoundError, json.JSONDecodeError):
        return ""


def size_rank(rel: str) -> int:
    if "scalable" in rel or "symbolic" in rel:
        return 10000
    m = re.search(r"(\d+)", rel)
    return int(m.group(1)) if m else 0


def app_dirs(name: str):
    queue, visited = [name], set()
    while queue:
        t = queue.pop(0)
        if t in visited:
            continue
        visited.add(t)
        section = read_index(t)
        if section is None:
            continue
        rels = [r.strip() for r in section.get("Directories", "").split(",") if "apps" in r]
        rels.sort(key=size_rank, reverse=True)
        yield [base / rel for base in theme_dirs(t) for rel in rels if (base / rel).is_dir()]
        queue += [i.strip() for i in section.get("Inherits", "").split(",") if i.strip()]


def index_theme(name: str) -> None:
    icons: dict[str, str] = {}
    for dirs in app_dirs(name):
        found: dict[str, str] = {}
        for d in dirs:
            for f in d.iterdir():
                if f.suffix in EXTS and f.stem not in found:
                    found[f.stem] = str(f)
        for k, v in found.items():
            icons.setdefault(k, v)
    print(json.dumps(icons))


def preview_themes(themes: list[str], names: list[str]) -> None:
    out: dict[str, dict[str, str]] = {}
    for theme in themes:
        icons: dict[str, str] = {}
        for dirs in app_dirs(theme):
            if len(icons) == len(names):
                break
            for name in names:
                if name in icons:
                    continue
                for d in dirs:
                    hit = next((d / f"{name}{e}" for e in EXTS if (d / f"{name}{e}").is_file()), None)
                    if hit:
                        icons[name] = str(hit)
                        break
        out[theme] = icons
    print(json.dumps(out))


def apply_theme(light: str, dark: str, current: str) -> None:
    cfg_path = HOME / ".config/eclipse/cli.json"
    try:
        cfg = json.loads(cfg_path.read_text())
    except (FileNotFoundError, json.JSONDecodeError):
        cfg = {}
    theme = cfg.setdefault("theme", {})
    theme.pop("iconTheme", None)
    theme["iconThemeLight"] = light
    theme["iconThemeDark"] = dark
    cfg_path.write_text(json.dumps(cfg, indent=4) + "\n")

    subprocess.run(["dconf", "write", "/org/gnome/desktop/interface/icon-theme", f"'{current}'"], check=False)

    qt_path = HOME / ".config/qtengine/config.json"
    try:
        qt = json.loads(qt_path.read_text())
    except (FileNotFoundError, json.JSONDecodeError):
        return
    if "theme" in qt and isinstance(qt["theme"], dict):
        qt["theme"]["iconTheme"] = current
    else:
        qt["iconTheme"] = current
    qt_path.write_text(json.dumps(qt, indent=4) + "\n")


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    if cmd == "list":
        list_themes()
    elif cmd == "index" and len(sys.argv) > 2:
        index_theme(sys.argv[2])
    elif cmd == "apply" and len(sys.argv) > 4:
        apply_theme(sys.argv[2], sys.argv[3], sys.argv[4])
    elif cmd == "preview" and len(sys.argv) > 3:
        preview_themes(sys.argv[2].split(","), sys.argv[3].split(","))
    else:
        sys.exit("usage: icon_themes.py list | index THEME | apply LIGHT DARK CURRENT | preview THEMES NAMES")
