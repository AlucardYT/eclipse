#!/usr/bin/env python3
"""Extrai os textos traduzíveis (Tr.tr/trCtx/trN/trCtxN/mark*) do shell e atualiza i18n/<lang>.json.

O português é o idioma-fonte: as chaves do catálogo são os textos em pt, os valores a tradução.
Formato: "texto" ou "contexto\\u0004texto" -> "tradução"; plurais -> [singular, plural].
Traduções existentes são mantidas; chaves que sumiram do código são removidas.

    python utils/scripts/i18n-extract.py            # atualiza i18n/pt_BR.json e lista o que falta
    python utils/scripts/i18n-extract.py --check    # só confere (faltando, placeholders), sai 1 se tiver erro
"""
import json, re, sys
from pathlib import Path

root = Path(__file__).resolve().parents[2]
CTX = "\u0004"

FUNCS = {
    "tr": (0, None, None), "trCtx": (0, None, 1), "trN": (0, 1, None), "trCtxN": (0, 1, 3),
    "mark": (0, None, None), "markCtx": (0, None, 1), "markN": (0, 1, None), "markCtxN": (0, 1, 3),
}
CALL = re.compile(r"\bTr\.(" + "|".join(FUNCS) + r")\(")


def read_string(src, i):
    """Lê um literal JS em src[i] (aspas simples/duplas). Devolve (texto, fim) ou (None, i)."""
    q = src[i]
    if q not in "\"'":
        return None, i
    out, j = [], i + 1
    esc = {"n": "\n", "t": "\t", "\\": "\\", '"': '"', "'": "'", "r": "\r", "0": "\0"}
    while j < len(src) and src[j] != q:
        if src[j] == "\\":
            c = src[j + 1]
            if c == "u":
                out.append(chr(int(src[j + 2:j + 6], 16)))
                j += 6
                continue
            out.append(esc.get(c, c))
            j += 2
            continue
        out.append(src[j])
        j += 1
    return "".join(out), j + 1


def split_args(src, i):
    """Separa os argumentos de uma chamada a partir de src[i] (logo depois do '(')."""
    args, depth, start, j = [], 0, i, i
    while j < len(src):
        c = src[j]
        if c in "\"'`":
            s, end = read_string(src, j) if c != "`" else (None, src.index("`", j + 1) + 1)
            j = end
            continue
        if c in "([{":
            depth += 1
        elif c in ")]}":
            if depth == 0:
                args.append(src[start:j].strip())
                return args
            depth -= 1
        elif c == "," and depth == 0:
            args.append(src[start:j].strip())
            start = j + 1
        j += 1
    return args


def literal(arg):
    if arg and arg[0] in "\"'":
        s, end = read_string(arg, 0)
        if end == len(arg):
            return s
    return None


def extract():
    found = {}
    files = [p for p in root.rglob("*") if p.suffix in (".qml", ".js") and p.is_file()
             and not any(part.startswith(".") for part in p.relative_to(root).parts)]
    for path in sorted(files):
        src = path.read_text(errors="replace")
        for m in CALL.finditer(src):
            ti, pi, ci = FUNCS[m.group(1)]
            args = split_args(src, m.end())
            text = literal(args[ti]) if len(args) > ti else None
            if not text:
                continue
            ctx = literal(args[ci]) if ci is not None and len(args) > ci else None
            key = f"{ctx}{CTX}{text}" if ctx else text
            plural = literal(args[pi]) if pi is not None and len(args) > pi else None
            line = src.count("\n", 0, m.start()) + 1
            found.setdefault(key, (plural, f"{path.relative_to(root)}:{line}"))
    for name in ("catalog.json", "catalog-full.json"):
        for t in json.loads((root / "modules/widgets" / name).read_text()):
            found.setdefault(t["nome"], (None, f"modules/widgets/{name}"))
    for f in json.loads((root / "features.json").read_text()):
        for text in filter(None, (f.get("name"), f.get("description"))):
            found.setdefault(text, (None, "features.json"))
    for path in sorted((root / "settings").glob("*.json")) + sorted((root / "modules/background/options").glob("*.json")):
        for e in json.loads(path.read_text()):
            texts = [e.get("label"), e.get("description"), e.get("group")]
            texts += [o.get("label") for o in e.get("options", []) if isinstance(o, dict)]
            for text in filter(None, texts):
                found.setdefault(text, (None, str(path.relative_to(root))))
    return found


def placeholders(s):
    return sorted(set(re.findall(r"%L?(?:[1-9]|n)", s)))


def main():
    check = "--check" in sys.argv
    lang = next((a for a in sys.argv[1:] if not a.startswith("-")), "pt_BR")
    cat_path = root / "i18n" / f"{lang}.json"
    old = json.loads(cat_path.read_text()) if cat_path.exists() else {}
    found = extract()

    errors, missing = [], []
    new = {}
    for key, (plural, where) in sorted(found.items()):
        val = old.get(key)
        text = key.split(CTX)[-1]
        if val is None or val == "" or val == []:
            missing.append((key, where))
            continue
        forms = val if isinstance(val, list) else [val]
        if plural is not None and not isinstance(val, list):
            errors.append(f"{where}: plural sem lista: {text!r}")
        want = placeholders(text + (plural or ""))
        for f in forms:
            got = placeholders(f)
            if [p for p in got if p not in want]:
                errors.append(f"{where}: placeholder a mais em {f!r} (fonte {text!r})")
            if not plural and [p for p in want if p not in got]:
                errors.append(f"{where}: placeholder faltando em {f!r} (fonte {text!r})")
        new[key] = val

    for key, where in missing:
        print(f"falta: {where}: {key.replace(CTX, ' | ')!r}")
    for e in errors:
        print("erro:", e)
    removed = [k for k in old if k not in found]
    print(f"{len(found)} textos, {len(new)} traduzidos, {len(missing)} faltando, "
          f"{len(removed)} removidos, {len(errors)} erros")

    if check:
        sys.exit(1 if missing or errors else 0)
    cat_path.write_text(json.dumps(new, ensure_ascii=False, indent=1, sort_keys=True) + "\n")


if __name__ == "__main__":
    main()
