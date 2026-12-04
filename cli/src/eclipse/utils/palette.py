import json
import re
import shutil
import unicodedata
from types import SimpleNamespace

from eclipse.utils.paths import atomic_dump, atomic_write, scheme_data_dir, user_scheme_dir

SEEDS = ("primary", "secondary", "tertiary", "neutral")


def parse_hex(value: str) -> str:
    value = value.strip().removeprefix("#").upper()
    if len(value) == 3:
        value = "".join(c * 2 for c in value)
    if not re.fullmatch(r"[0-9A-F]{6}", value):
        raise ValueError(f"Invalid colour: {value}")
    return value


def slugify(name: str) -> str:
    ascii_name = unicodedata.normalize("NFKD", name).encode("ascii", "ignore").decode()
    slug = re.sub(r"[^a-z0-9]+", "-", ascii_name.lower()).strip("-") or "palette"
    if (scheme_data_dir / slug).is_dir() or slug == "dynamic":
        slug += "-custom"
    unique, n = slug, 2
    while (user_scheme_dir / unique).exists():
        unique, n = f"{slug}-{n}", n + 1
    return unique


def build(seeds: dict[str, str]) -> dict[str, dict[str, str]]:
    from materialyoucolor.palettes.tonal_palette import TonalPalette

    from eclipse.utils.material.generator import gen_scheme, hex_to_hct

    primary = hex_to_hct(seeds["primary"])
    secondary = seeds.get("secondary")
    tertiary = seeds.get("tertiary")
    neutral = hex_to_hct(seeds["neutral"]) if seeds.get("neutral") else None
    base = neutral or primary

    palettes = {
        "primary_palette": TonalPalette.from_hct(primary),
        "secondary_palette": TonalPalette.from_hct(hex_to_hct(secondary))
        if secondary
        else TonalPalette.from_hue_and_chroma(primary.hue, 16),
        "tertiary_palette": TonalPalette.from_hct(hex_to_hct(tertiary))
        if tertiary
        else TonalPalette.from_hue_and_chroma((primary.hue + 60) % 360, 24),
        "neutral_palette": TonalPalette.from_hue_and_chroma(base.hue, min(base.chroma, 16) if neutral else 6),
        "neutral_variant_palette": TonalPalette.from_hue_and_chroma(
            base.hue, min(base.chroma * 1.5, 24) if neutral else 8
        ),
    }

    return {
        mode: gen_scheme(SimpleNamespace(mode=mode, variant="tonalspot", flavour="default"), primary, palettes)
        for mode in ("dark", "light")
    }


def save(name: str, seeds: dict[str, str], slug: str | None = None, tint: bool = True) -> str:
    slug = slug or slugify(name)
    root = user_scheme_dir / slug
    for mode, colours in build(seeds).items():
        atomic_write(root / "default" / f"{mode}.txt", "".join(f"{k} {v}\n" for k, v in colours.items()))
    atomic_dump(root / "palette.json", {"name": name, **seeds, "tint": tint})
    return slug


def remove(slug: str) -> None:
    root = user_scheme_dir / slug
    if not (root / "palette.json").is_file():
        raise ValueError(f"No custom palette named {slug}")
    shutil.rmtree(root)


def load_all() -> dict[str, dict[str, str]]:
    if not user_scheme_dir.is_dir():
        return {}
    palettes = {}
    for f in sorted(user_scheme_dir.glob("*/palette.json")):
        try:
            palettes[f.parent.name] = json.loads(f.read_text())
        except (OSError, json.JSONDecodeError):
            pass
    return palettes
