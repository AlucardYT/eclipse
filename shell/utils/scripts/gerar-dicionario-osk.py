#!/usr/bin/env python3
"""Gera os dicionários de sugestão do teclado virtual (assets/osk/<lingua>.json).

Fonte: listas de frequência do OpenSubtitles (github.com/hermitdave/FrequencyWords,
CC-BY-SA 4.0), por exemplo content/2018/pt_br/pt_br_50k.txt.

    gerar-dicionario-osk.py pt_br_50k.txt pt   [máximo de palavras]

Saída: {"n": [chave sem acento, ordenada], "w": [palavra], "r": [posição na frequência]}
O teclado faz busca binária no prefixo em "n" e mostra as de menor "r".
"""
import json
import os
import re
import sys
import unicodedata

src, lang = sys.argv[1], sys.argv[2]
limit = int(sys.argv[3]) if len(sys.argv) > 3 else 40000
ok = re.compile(r"^[^\W\d_]+(?:['-][^\W\d_]+)*$")
singles = {"pt": {"a", "e", "o", "é", "à", "ó", "ô"}, "en": {"a", "i"}}.get(lang, set())


def norm(w):
    return "".join(c for c in unicodedata.normalize("NFD", w.lower()) if unicodedata.category(c) != "Mn")


seen = set()
items = []
with open(src, encoding="utf-8") as f:
    for line in f:
        parts = line.split()
        if len(parts) != 2:
            continue
        w = parts[0].lower()
        if not ok.match(w) or (len(w) < 2 and w not in singles) or w in seen:
            continue
        if lang == "en" and w == "i":
            w = "I"
        seen.add(w)
        items.append((norm(w), w, len(items)))
        if len(items) >= limit:
            break

# Variantes raras da mesma palavra sem acento são erro de digitação da legenda ("nâo" ao lado
# de "não"); as boas ficam ("esta"/"está", "pais"/"país")
best = {}
for k, w, r in items:
    best[k] = min(best.get(k, r), r)
items = [t for t in items if t[2] == best[t[0]] or t[2] < best[t[0]] * 8 + 200]

items.sort(key=lambda t: (t[0], t[2]))
out = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "osk", f"{lang}.json")
with open(out, "w", encoding="utf-8") as f:
    json.dump({"n": [t[0] for t in items], "w": [t[1] for t in items], "r": [t[2] for t in items]}, f, ensure_ascii=False, separators=(",", ":"))
print(out, len(items))
