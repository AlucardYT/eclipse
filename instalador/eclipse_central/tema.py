"""Cores do papel de parede (scheme.json do Eclipse), igual aos outros apps (Attack Shark, AULA)."""

import json
import os

SCHEME_FILE = os.path.expanduser("~/.local/state/eclipse/scheme.json")
SCHEME_FALLBACK = {
    "surface": "141218", "surfaceContainer": "211f26", "surfaceContainerLow": "1d1b20",
    "surfaceContainerHigh": "2b2930", "onSurface": "e6e0e9", "onSurfaceVariant": "cac4d0",
    "primary": "d0bcff", "onPrimary": "381e72", "primaryContainer": "4f378b",
    "onPrimaryContainer": "eaddff", "tertiary": "efb8c8", "tertiaryContainer": "633b48",
    "secondary": "ccc2dc", "error": "f2b8b5", "onError": "601410", "outline": "938f99",
}

# variável do libadwaita -> cor do esquema Material You
THEME_VARS = {
    "accent-bg-color": "primary", "accent-fg-color": "onPrimary", "accent-color": "primary",
    "destructive-bg-color": "error", "destructive-fg-color": "onError",
    "destructive-color": "error",
    "window-bg-color": "surface", "window-fg-color": "onSurface",
    "view-bg-color": "surfaceContainerLow", "view-fg-color": "onSurface",
    "headerbar-bg-color": "surfaceContainer", "headerbar-fg-color": "onSurface",
    "headerbar-backdrop-color": "surface",
    "card-bg-color": "surfaceContainerHigh", "card-fg-color": "onSurface",
    "popover-bg-color": "surfaceContainerHigh", "popover-fg-color": "onSurface",
    "dialog-bg-color": "surfaceContainer", "dialog-fg-color": "onSurface",
    "sidebar-bg-color": "surfaceContainer", "sidebar-fg-color": "onSurface",
}

_cache = (None, SCHEME_FALLBACK)


# gtk.css gerado pela CLI do Eclipse: o GTK só lê no início, então recarregamos
GTK_CSS = os.path.expanduser("~/.config/gtk-4.0/gtk.css")


def _mtime(path):
    try:
        return os.stat(path).st_mtime_ns
    except OSError:
        return None


def version():
    return (_mtime(SCHEME_FILE), _mtime(GTK_CSS))


def apply(old, extra=""):
    """Troca os providers do tema. O gtk.css novo entra acima do que o GTK
    carregou no início (USER) e as cores do app por cima de tudo."""
    import gi
    gi.require_version("Gtk", "4.0")
    from gi.repository import Gdk, Gio, Gtk
    display = Gdk.Display.get_default()
    for provider in old or ():
        Gtk.StyleContext.remove_provider_for_display(display, provider)
    providers = []
    if os.path.exists(GTK_CSS):
        user = Gtk.CssProvider()
        user.load_from_file(Gio.File.new_for_path(GTK_CSS))
        providers.append((user, Gtk.STYLE_PROVIDER_PRIORITY_USER + 1))
    own = Gtk.CssProvider()
    own.load_from_string(css() + extra)
    providers.append((own, Gtk.STYLE_PROVIDER_PRIORITY_USER + 2))
    for provider, prio in providers:
        Gtk.StyleContext.add_provider_for_display(display, provider, prio)
    return [p for p, _ in providers]


def scheme():
    global _cache
    v = version()
    if v != _cache[0]:
        try:
            with open(SCHEME_FILE) as f:
                data = json.load(f)
            colours = dict(data["colours"], mode=data.get("mode", "dark"))
        except (OSError, ValueError, KeyError, TypeError):
            colours = {}
        _cache = (v, {**SCHEME_FALLBACK, **colours})
    return _cache[1]


def rgb(name):
    h = scheme().get(name, "ffffff")
    return tuple(int(h[i:i + 2], 16) for i in (0, 2, 4))


def css():
    c = scheme()
    lines = [f"  --{var}: #{c[key]};" for var, key in THEME_VARS.items() if key in c]
    return ":root {\n" + "\n".join(lines) + "\n}\n"
