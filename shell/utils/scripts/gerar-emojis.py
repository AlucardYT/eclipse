#!/usr/bin/env python3
"""Gera assets/emojis.json pro teclado de emojis (Super+.) a partir do emojibase.

Nomes/tags em português + inglês pra busca. Rodar de novo só quando quiser emojis novos.
"""
import json
import os

from fontTools.ttLib import TTFont
from urllib.request import urlopen

BASE = "https://raw.githubusercontent.com/milesj/emojibase/refs/heads/master/packages/data/{}/compact.raw.json"
TONS = ("1F3FB", "1F3FC", "1F3FD", "1F3FE", "1F3FF")
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "emojis.json")


def baixar(lang):
    with urlopen(BASE.format(lang)) as f:
        return json.load(f)


# Some com os emojis que a fonte instalada ainda não desenha (viram quadrado vazio)
FONTE = "/usr/share/fonts/noto/NotoColorEmoji.ttf"
cmap = TTFont(FONTE, lazy=True).getBestCmap() if os.path.exists(FONTE) else None
IGNORAR = {0x200D, 0xFE0F, 0xFE0E}


def desenha(texto):
    return cmap is None or all(ord(ch) in cmap or ord(ch) in IGNORAR for ch in texto)


pt = baixar("pt")
en = {e["hexcode"]: e for e in baixar("en")}

lista = []
for e in sorted(pt, key=lambda e: e.get("order", 1e9)):
    g = e.get("group")
    if g is None or g == 2 or not desenha(e["unicode"]):  # 2 = componentes (tons de pele soltos, cabelos)
        continue
    i = en.get(e["hexcode"], {})
    termos = [e.get("label", ""), *e.get("tags", []), i.get("label", ""), *i.get("tags", [])]
    item = {"c": e["unicode"], "g": g if g < 2 else g - 1, "n": e.get("label", ""), "t": " ".join(dict.fromkeys(t.lower() for t in termos if t))}
    if e.get("skins"):
        # só os 5 tons simples (variantes com dois tons ficam de fora)
        item["s"] = [s["unicode"] for s in e["skins"] if sum(t in s["hexcode"] for t in TONS) == 1][:5]
    lista.append(item)

with open(OUT, "w") as f:
    json.dump(lista, f, ensure_ascii=False, separators=(",", ":"))
print(len(lista), "emojis ->", os.path.abspath(OUT))
