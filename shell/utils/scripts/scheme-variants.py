import json
import sys
from types import SimpleNamespace

from eclipse.utils.material import get_colours_for_image
from eclipse.utils.paths import wallpaper_thumbnail_path

VARIANTS = ["tonalspot", "vibrant", "expressive", "fidelity", "content", "fruitsalad", "rainbow", "neutral", "monochrome"]
KEYS = ("primary", "secondary", "tertiary", "surface")

mode = sys.argv[1] if len(sys.argv) > 1 else "dark"
out = {}
for variant in VARIANTS:
    colours = get_colours_for_image(wallpaper_thumbnail_path, SimpleNamespace(variant=variant, flavour="default", mode=mode))
    out[variant] = {k: f"#{colours[k]}" for k in KEYS}
print(json.dumps(out))
