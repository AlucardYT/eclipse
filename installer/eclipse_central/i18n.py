import json
import os

_CONFIG = os.path.expanduser("~/.config/eclipse/i18n.json")


def _language():
    try:
        with open(_CONFIG) as f:
            lang = json.load(f).get("language") or ""
    except (OSError, ValueError, AttributeError):
        lang = ""
    if not lang or lang == "system":
        for var in ("LC_ALL", "LC_MESSAGES", "LANG"):
            if os.environ.get(var):
                lang = os.environ[var]
                break
    return lang.split(".")[0]


def _load():
    lang = _language()
    for name in (lang, lang.split("_")[0]):
        path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "i18n", f"{name}.json")
        if name and os.path.isfile(path):
            with open(path) as f:
                return json.load(f)
    return {}


_catalog = _load()


def tr(text, **args):
    text = _catalog.get(text, text)
    return text.format(**args) if args else text
