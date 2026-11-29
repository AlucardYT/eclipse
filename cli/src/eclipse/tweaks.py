import importlib.abc
import importlib.machinery
import sys

TARGET = "eclipse.utils.material.generator"
THEME = "eclipse.utils.theme"
CAVA_STOPS = ("primaryDim", "primary", "primaryPaletteKeyColor", "secondaryPaletteKeyColor", "secondary")
GRADIENT = ("green", "teal", "sky", "sapphire", "blue", "lavender", "mauve", "maroon")
OTHER_NAMED = ("rosewater", "flamingo", "pink", "red", "peach", "yellow")
LOW, HIGH = 6.0, 30.0
TERM_KEEP = 0.3


def _patch(gen):
    from materialyoucolor.hct import Hct
    from materialyoucolor.utils.math_utils import (
        difference_degrees,
        rotation_direction,
        sanitize_degrees_double,
    )

    original = gen.gen_scheme

    def harmonize(base, target, tone_boost, f, keep):
        rot = min(difference_degrees(base.hue, target.hue) * 0.8, 100) * f
        hue = sanitize_degrees_double(base.hue + rot * rotation_direction(base.hue, target.hue))
        return Hct.from_hct(hue, base.chroma * (f + (1 - f) * keep), base.tone * (1 + tone_boost))

    def gen_scheme(scheme, primary):
        colours = original(scheme, primary)
        if scheme.variant == "monochrome":
            return colours
        f = min(max((primary.chroma - LOW) / (HIGH - LOW), 0.0), 1.0)
        if f >= 1.0:
            return colours

        light = scheme.mode == "light"
        neutral = scheme.variant == "neutral"
        key = gen.hex_to_hct(colours["primaryPaletteKeyColor"])
        hexof = lambda h: "%06x" % (h.to_int() & 0xFFFFFF)

        def finish(h):
            if neutral:
                h.chroma = max(h.chroma - 15, 0)
            return hexof(h)

        for i, base in enumerate(gen.light_gruvbox if light else gen.dark_gruvbox):
            if i in (0, 7, 8, 15):
                continue
            boost = (0.35 if i < 8 else 0.2) * (-1 if light else 1)
            colours[f"term{i}"] = finish(harmonize(base, key, boost, f, TERM_KEEP))

        cat = gen.light_catppuccin if light else gen.dark_catppuccin
        boost = -0.2 if light else 0.05
        start = gen.hex_to_hct(colours["outline"]).tone
        end = gen.hex_to_hct(colours["onSurface"]).tone
        for i, name in enumerate(gen.colour_names):
            h = harmonize(cat[i], key, boost, f, 0.0)
            if name in GRADIENT:
                t = GRADIENT.index(name) / (len(GRADIENT) - 1)
                ramp = start + (end - start) * t
                h = Hct.from_hct(h.hue, h.chroma, h.tone * f + ramp * (1 - f))
            colours[name] = finish(h)
        return colours

    gen.gen_scheme = gen_scheme


def _patch_theme(theme):
    original = theme.apply_cava

    def apply_cava(colours):
        stops = [colours[k] for k in CAVA_STOPS if k in colours]
        if len(stops) < 2:
            return original(colours)
        rgb = [tuple(int(c[i : i + 2], 16) for i in (0, 2, 4)) for c in stops]
        colours = dict(colours)
        for i, name in enumerate(GRADIENT):
            pos = i / (len(GRADIENT) - 1) * (len(rgb) - 1)
            a = min(int(pos), len(rgb) - 2)
            t = pos - a
            colours[name] = "".join(
                "%02x" % round(x + (y - x) * t) for x, y in zip(rgb[a], rgb[a + 1])
            )
        return original(colours)

    theme.apply_cava = apply_cava

    original_qt = theme.apply_qt

    def apply_qt(*args, **kwargs):
        original_qt(*args, **kwargs)
        import json
        from pathlib import Path

        path = Path.home() / ".config/qtengine/config.json"
        try:
            cfg = json.loads(path.read_text())
            cfg["theme"]["font"] = {"family": "Noto Sans", "size": 10, "weight": -1}
            cfg["theme"]["fontFixed"] = {"family": "JetBrainsMono Nerd Font", "size": 11, "weight": -1}
            tmp = path.with_suffix(".json.tmp")
            tmp.write_text(json.dumps(cfg, indent=4))
            tmp.replace(path)
        except Exception:
            pass

    theme.apply_qt = apply_qt


def _patch_record(rec):
    import os

    audio = os.environ.get("ECLIPSE_RECORD_AUDIO", "").strip()
    if not audio:
        return
    real = rec.subprocess

    class _Sub:
        def __getattr__(self, name):
            return getattr(real, name)

        @staticmethod
        def Popen(cmd, *a, **kw):
            cmd = list(cmd)
            for i in range(len(cmd) - 1):
                if cmd[i] == "-a" and cmd[i + 1] == "default_output":
                    cmd[i + 1] = audio
            return real.Popen(cmd, *a, **kw)

    rec.subprocess = _Sub()


def _patch_shell(sh):
    import ctypes
    import os

    original = sh.Command.start_shell

    def start_shell(self, *a, **kw):
        if os.environ.get("ECLIPSE_SHELL_THP") != "1":
            try:
                ctypes.CDLL(None, use_errno=True).prctl(41, 1, 0, 0, 0)
            except Exception:
                pass
            os.environ.setdefault("MALLOC_ARENA_MAX", "2")
            os.environ.setdefault(
                "MALLOC_CONF", "narenas:4,background_thread:true,dirty_decay_ms:5000,muzzy_decay_ms:5000"
            )
        return original(self, *a, **kw)

    sh.Command.start_shell = start_shell


PATCHES = {TARGET: _patch, THEME: _patch_theme, "eclipse.subcommands.record": _patch_record,
           "eclipse.subcommands.shell": _patch_shell}


class _Loader(importlib.abc.Loader):
    def __init__(self, inner, patch):
        self.inner = inner
        self.patch = patch

    def create_module(self, spec):
        return self.inner.create_module(spec)

    def exec_module(self, module):
        self.inner.exec_module(module)
        try:
            self.patch(module)
        except Exception as e:
            print(f"tweaks: {e}", file=sys.stderr)


class _Finder(importlib.abc.MetaPathFinder):
    def find_spec(self, name, path, target=None):
        if name not in PATCHES:
            return None
        spec = importlib.machinery.PathFinder.find_spec(name, path)
        if spec and spec.loader:
            spec.loader = _Loader(spec.loader, PATCHES[name])
        return spec


def install():
    if not any(isinstance(f, _Finder) for f in sys.meta_path):
        sys.meta_path.insert(0, _Finder())
