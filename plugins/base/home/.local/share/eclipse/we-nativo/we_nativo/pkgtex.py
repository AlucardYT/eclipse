#!/usr/bin/env python3
"""Extrai projetos do Wallpaper Engine (scene.pkg → arquivos, .tex → png/jpg/gif/mp4).

Uso:
  we-extrair.py [PROJETO_OU_PKG ...] [-o SAIDA] [--sem-tex]
Sem argumentos extrai todos os projetos da Oficina com .pkg.
"""
import argparse, io, json, os, re, shutil, struct, sys
from pathlib import Path

import lz4.block
from PIL import Image

WORKSHOP = Path.home() / ".local/share/Steam/steamapps/workshop/content/431960"
SAIDA = Path.home() / "Projetos/we-extraidos"

# ---------------------------------------------------------------- PKG

def ler_pkg(caminho):
    d = Path(caminho).read_bytes()
    p = 0
    def i32():
        nonlocal p
        v = struct.unpack_from("<i", d, p)[0]; p += 4; return v
    def s():
        nonlocal p
        n = i32(); v = d[p:p + n].decode("utf-8", "replace"); p += n; return v
    magic = s()
    if not magic.startswith("PKGV"):
        raise ValueError(f"não é PKG ({magic!r})")
    entradas = [(s(), i32(), i32()) for _ in range(i32())]
    base = p
    for nome, off, tam in entradas:
        yield nome, d[base + off: base + off + tam]

# ---------------------------------------------------------------- TEX

FMT_RGBA8888, FMT_DXT5, FMT_DXT3, FMT_DXT1, FMT_RG88, FMT_R8 = 0, 4, 6, 7, 8, 9
FIF_EXT = {0: "bmp", 2: "jpg", 13: "png", 25: "gif", 18: "tga", 24: "webp", 17: "tif"}
FLAG_GIF = 4
ULTIMA_FOLHA = None


class Leitor:
    def __init__(self, d): self.d, self.p = d, 0
    def i32(self):
        v = struct.unpack_from("<i", self.d, self.p)[0]; self.p += 4; return v
    def f32(self):
        v = struct.unpack_from("<f", self.d, self.p)[0]; self.p += 4; return v
    def cstr(self):
        e = self.d.index(b"\0", self.p); v = self.d[self.p:e].decode(); self.p = e + 1; return v
    def bytes(self, n):
        v = self.d[self.p:self.p + n]; self.p += n; return v


def decodificar_raw(fmt, w, h, dados):
    if fmt == FMT_DXT1:
        return Image.frombytes("RGBA", (w, h), dados, "bcn", 1)
    if fmt == FMT_DXT3:
        return Image.frombytes("RGBA", (w, h), dados, "bcn", 2)
    if fmt == FMT_DXT5:
        return Image.frombytes("RGBA", (w, h), dados, "bcn", 3)
    if fmt == FMT_RGBA8888:
        return Image.frombytes("RGBA", (w, h), dados[:w * h * 4])
    if fmt == FMT_R8:
        return Image.frombytes("L", (w, h), dados[:w * h])
    if fmt == FMT_RG88:
        rg = Image.frombytes("LA", (w, h), dados[:w * h * 2])
        r, g = rg.split()
        return Image.merge("RGB", (r, g, Image.new("L", (w, h), 0)))
    raise ValueError(f"formato tex {fmt} desconhecido")


def _para_la(im, fmt, fif):
    if fif != -1:
        return im
    if fmt == FMT_RG88:
        r_, g_, _ = im.convert("RGB").split()
        return Image.merge("RGBA", (r_, r_, r_, g_))
    if fmt == FMT_R8:
        l_ = im.convert("L")
        w = Image.new("L", im.size, 255)
        return Image.merge("RGBA", (w, w, w, l_))
    return im


def converter_tex(dados):
    """Devolve lista de (sufixo_ext, bytes) para salvar."""
    r = Leitor(dados)
    if not r.cstr().startswith("TEXV"):
        raise ValueError("não é TEX")
    r.cstr()  # TEXI0001
    fmt, flags = r.i32(), r.i32()
    tex_w, tex_h, img_w, img_h = r.i32(), r.i32(), r.i32(), r.i32()
    r.i32()
    cont = r.cstr()  # TEXB000x
    versao = int(cont[4:])
    n_imagens = r.i32()
    fif, mp4 = -1, False
    if versao >= 3:
        fif = r.i32()
    if versao >= 4:
        mp4 = r.i32() == 1

    imagens = []
    for _ in range(n_imagens):
        mips = []
        for _ in range(r.i32()):
            if versao >= 4 and mp4:
                r.i32(); r.i32()  # campos extras do mp4
            w, h = r.i32(), r.i32()
            lz4c, tam_desc = (r.i32(), r.i32()) if versao >= 2 else (0, 0)
            b = r.bytes(r.i32())
            if lz4c == 1:
                b = lz4.block.decompress(b, uncompressed_size=tam_desc)
            mips.append((w, h, b))
        imagens.append(mips[0])  # maior mip

    saidas = []
    if mp4:
        return [("mp4", imagens[0][2])]
    quadros = []
    for w, h, b in imagens:
        if b[4:8] == b"ftyp":  # textura de vídeo (flag 0x20): o mip é um mp4
            saidas.append(("mp4", b)); continue
        if fif != -1:
            if not (flags & FLAG_GIF):
                saidas.append((FIF_EXT.get(fif, f"fif{fif}"), b))
                continue
            im = Image.open(io.BytesIO(b)); im.load()
        else:
            im = decodificar_raw(fmt, w, h, b)
        if (img_w, img_h) != (0, 0) and im.size == (tex_w, tex_h) and (img_w, img_h) != im.size:
            im = im.crop((0, 0, img_w, img_h))
        quadros.append(im)

    if flags & FLAG_GIF and quadros:
        global ULTIMA_FOLHA
        ULTIMA_FOLHA = None
        gif = ler_gif(r, quadros)
        if gif:
            saidas.append(("gif", gif))
            if ULTIMA_FOLHA:
                buf = io.BytesIO(); _para_la(quadros[0], fmt, fif).save(buf, "PNG")
                saidas.append(("folha", (json.dumps(ULTIMA_FOLHA).encode(), buf.getvalue())))
    for i, im in enumerate(quadros):
        buf = io.BytesIO(); im.save(buf, "PNG")
        saidas.append(("png" if len(quadros) == 1 else f"{i}.png", buf.getvalue()))
    # RG88/R8 em imagem/partícula: o WE amostra como luminância+alfa / alfa; efeitos usam o cru
    if fmt in (FMT_RG88, FMT_R8) and fif == -1 and quadros:
        buf = io.BytesIO(); _para_la(quadros[0], fmt, fif).save(buf, "PNG")
        saidas.append(("la", buf.getvalue()))
    return saidas


def ler_gif(r, folhas):
    """Monta um GIF animado a partir do bloco TEXS (spritesheet)."""
    try:
        cab = r.cstr()
        v = int(cab[4:])
        n = r.i32()
        if v >= 3:
            r.i32(); r.i32()
        frames = []
        for _ in range(n):
            idx = r.i32(); dur = r.f32()
            if v == 1:
                x, y, w, uw, uh, h = (r.i32() for _ in range(6))
            else:
                x, y, w, uw, uh, h = (r.f32() for _ in range(6))
            ww, hh = (w or uw), (h or uh)
            box = (int(min(x, x + ww)), int(min(y, y + hh)), int(max(x, x + ww)), int(max(y, y + hh)))
            frames.append((folhas[idx].crop(box).convert("RGBA"), max(20, int(dur * 1000))))
        if not frames:
            return None
        global ULTIMA_FOLHA
        fw, fh = frames[0][0].size
        sw, sh = folhas[0].size
        ULTIMA_FOLHA = {"cols": max(1, round(sw / max(fw, 1))), "rows": max(1, round(sh / max(fh, 1))),
                        "count": sum(1 for f in frames), "fps": 1000.0 / max(20, frames[0][1])}
        buf = io.BytesIO()
        frames[0][0].save(buf, "GIF", save_all=True, append_images=[f for f, _ in frames[1:]],
                          duration=[d for _, d in frames], loop=0, disposal=2)
        return buf.getvalue()
    except Exception:
        return None

# ---------------------------------------------------------------- projeto

def nome_pasta(proj_dir):
    titulo = ""
    try:
        titulo = json.loads((proj_dir / "project.json").read_text("utf-8", "replace")).get("title", "")
    except Exception:
        pass
    titulo = re.sub(r"[^\w\- .()]+", "", titulo).strip()[:60]
    return f"{proj_dir.name} - {titulo}" if titulo else proj_dir.name


def extrair_projeto(proj_dir, saida_raiz, tex=True):
    pkgs = list(proj_dir.glob("*.pkg"))
    if not pkgs:
        return None
    destino = saida_raiz / nome_pasta(proj_dir)
    destino.mkdir(parents=True, exist_ok=True)
    # arquivos soltos (project.json, preview…)
    for f in proj_dir.iterdir():
        if f.is_file() and f.suffix != ".pkg":
            shutil.copy2(f, destino / f.name)
    stats = {"arquivos": 0, "tex": 0, "falhas": []}
    for pkg in pkgs:
        for nome, dados in ler_pkg(pkg):
            alvo = (destino / nome).resolve()
            if destino.resolve() not in alvo.parents:
                stats["falhas"].append(f"{nome}: caminho inválido"); continue
            alvo.parent.mkdir(parents=True, exist_ok=True)
            alvo.write_bytes(dados)
            stats["arquivos"] += 1
            if tex and nome.endswith(".tex"):
                try:
                    for ext, b in converter_tex(dados):
                        if ext in ("folha", "la"):
                            continue
                        alvo.with_suffix("." + ext).write_bytes(b)
                    stats["tex"] += 1
                except Exception as e:
                    stats["falhas"].append(f"{nome}: {e}")
    return destino, stats


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("alvos", nargs="*", help="pasta do projeto, id da Oficina ou arquivo .pkg")
    ap.add_argument("-o", "--saida", type=Path, default=SAIDA)
    ap.add_argument("--sem-tex", action="store_true", help="não converter .tex")
    a = ap.parse_args()

    dirs = []
    for alvo in a.alvos or [str(p) for p in sorted(WORKSHOP.iterdir())]:
        p = Path(alvo)
        if not p.exists() and (WORKSHOP / alvo).exists():
            p = WORKSHOP / alvo
        dirs.append(p.parent if p.suffix == ".pkg" else p)

    total = 0
    for d in dirs:
        r = extrair_projeto(d, a.saida, tex=not a.sem_tex)
        if not r:
            continue
        total += 1
        destino, s = r
        print(f"✓ {destino.name}: {s['arquivos']} arquivos, {s['tex']} tex convertidos"
              + (f", {len(s['falhas'])} falhas" if s["falhas"] else ""))
        for f in s["falhas"][:5]:
            print("    ✗", f)
    print(f"\n{total} projetos extraídos em {a.saida}")


if __name__ == "__main__":
    main()
