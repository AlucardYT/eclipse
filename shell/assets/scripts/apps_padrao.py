#!/usr/bin/env python3
"""Apps padrão por tipo de arquivo (xdg mimeapps.list) para o Nexus › Apps.

  apps_padrao.py listar             -> JSON {categoria: {"padrao": id, "suportam": [ids]}}
  apps_padrao.py definir CAT ID     -> grava ID.desktop como padrão de todos os tipos de CAT

Os ids são os dos DesktopEntry do Quickshell (nome do .desktop sem a extensão)."""
import json, os, sys
from pathlib import Path

HOME = Path.home()
CONFIG = Path(os.environ.get("XDG_CONFIG_HOME") or HOME / ".config")
DATA_HOME = Path(os.environ.get("XDG_DATA_HOME") or HOME / ".local/share")
DATA_DIRS = [DATA_HOME] + [Path(d) for d in (os.environ.get("XDG_DATA_DIRS") or "/usr/local/share:/usr/share").split(":") if d]
USER_LIST = CONFIG / "mimeapps.list"


def mime_db():
    for d in DATA_DIRS:
        f = d / "mime/types"
        if f.is_file():
            return f.read_text().split()
    return []


ALL = mime_db()


def prefix(p, excluir=()):
    return [m for m in ALL if m.startswith(p) and m not in excluir]


TEXTO = ["text/plain", "text/markdown", "text/x-markdown", "text/x-log", "text/csv", "text/tab-separated-values",
         "text/x-readme", "text/x-changelog", "text/x-copying", "text/x-authors", "text/x-install", "text/rtf",
         "application/x-zerosize"]

CODIGO = ["application/x-shellscript", "text/html", "application/xhtml+xml", "text/css", "text/x-scss", "text/x-sass", "text/x-less",
          "text/javascript", "application/javascript", "application/x-javascript", "text/x-typescript",
          "application/x-typescript", "text/jsx", "text/x-tsx", "application/json", "application/x-ndjson",
          "application/xml", "text/xml", "application/x-yaml", "application/yaml", "text/x-yaml", "application/toml",
          "text/x-toml", "text/x-shellscript", "application/x-fishscript", "text/x-sh",
          "text/x-python", "text/x-python3", "application/x-python", "application/x-python-code", "text/x-csrc",
          "text/x-chdr", "text/x-c++src", "text/x-c++hdr", "text/x-c", "text/x-c++", "text/x-csharp", "text/x-java",
          "text/x-kotlin", "text/x-rust", "text/rust", "text/x-go", "text/x-lua", "text/x-php", "application/x-php",
          "application/x-ruby", "text/x-ruby", "text/x-perl", "application/x-perl", "text/x-sql", "application/sql",
          "text/x-qml", "text/x-makefile", "text/x-cmake", "text/x-meson", "text/x-patch", "text/x-diff",
          "application/x-desktop", "text/x-ini", "text/x-dosini", "application/x-wine-extension-ini",
          "text/x-systemd-unit", "text/x-dart", "text/x-swift", "text/x-haskell", "text/x-gradle", "text/x-groovy",
          "text/x-svelte", "text/x-vue", "application/x-powershell", "text/x-batch", "application/x-bat",
          "application/x-msdos-program", "text/vnd.qt.linguist", "application/x-gettext-translation", "text/x-gettext-translation",
          "text/x-tex", "text/x-bibtex", "text/x-nix", "text/x-dockerfile", "text/x-zig", "text/x-asm"]

COMPACTADOS = ["application/zip", "application/x-zip-compressed", "application/x-7z-compressed", "application/vnd.rar",
               "application/x-rar", "application/x-rar-compressed", "application/x-tar", "application/x-compressed-tar",
               "application/x-xz-compressed-tar", "application/x-zstd-compressed-tar", "application/x-bzip2-compressed-tar",
               "application/x-bzip-compressed-tar", "application/x-lzma-compressed-tar", "application/x-lz4-compressed-tar",
               "application/gzip", "application/x-gzip", "application/x-xz", "application/x-bzip2", "application/x-bzip",
               "application/zstd", "application/x-zstd", "application/x-lzma", "application/x-lz4", "application/x-lzip",
               "application/x-cpio", "application/x-archive", "application/vnd.ms-cab-compressed", "application/x-cd-image",
               "application/x-iso9660-image", "application/x-arj", "application/x-lha", "application/x-ace",
               "application/x-java-archive", "application/vnd.debian.binary-package", "application/x-rpm"]

PDF = ["application/pdf", "application/x-pdf", "application/epub+zip", "image/vnd.djvu", "application/x-cbz",
       "application/x-cbr", "application/vnd.comicbook+zip", "application/vnd.comicbook-rar", "application/postscript"]

OFFICE = ["application/vnd.oasis.opendocument.text", "application/vnd.oasis.opendocument.spreadsheet",
          "application/vnd.oasis.opendocument.presentation", "application/msword", "application/vnd.ms-excel",
          "application/vnd.ms-powerpoint", "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
          "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet",
          "application/vnd.openxmlformats-officedocument.presentationml.presentation"]

# a primeira mime de cada lista é a que define o app mostrado como padrão atual
CATEGORIAS = {
    "navegador": ["x-scheme-handler/http", "x-scheme-handler/https", "x-scheme-handler/about",
                  "x-scheme-handler/unknown"],
    "imagem": ["image/png"] + prefix("image/", ("image/png", "image/vnd.djvu", "image/vnd.djvu+multipage")),
    "video": ["video/mp4"] + prefix("video/", ("video/mp4",)),
    "musica": ["audio/mpeg"] + prefix("audio/", ("audio/mpeg",)),
    "texto": TEXTO,
    "codigo": CODIGO,
    "pdf": PDF,
    "office": OFFICE,
    "compactados": COMPACTADOS,
    "torrent": ["x-scheme-handler/magnet", "application/x-bittorrent"],
    "email": ["x-scheme-handler/mailto", "message/rfc822"],
}


def desktop_files():
    """id -> (caminho, mimes) do primeiro .desktop visível de cada id (ordem XDG)."""
    vistos = {}
    for d in DATA_DIRS:
        apps = d / "applications"
        if not apps.is_dir():
            continue
        for f in apps.rglob("*.desktop"):
            did = str(f.relative_to(apps))[:-8].replace("/", "-")
            if did in vistos:
                continue
            mimes, oculto, na_secao = [], False, False
            try:
                for line in f.read_text(errors="replace").splitlines():
                    line = line.strip()
                    if line.startswith("["):
                        na_secao = line == "[Desktop Entry]"
                    elif na_secao and "=" in line:
                        k, v = line.split("=", 1)
                        k, v = k.strip(), v.strip()
                        if k == "MimeType":
                            mimes = [m for m in v.split(";") if m]
                        elif k in ("Hidden", "NoDisplay") and v.lower() == "true":
                            oculto = True
            except OSError:
                continue
            vistos[did] = (f, set(mimes), oculto)
    return vistos


def ler_lista(path):
    """mimeapps.list -> lista de [secao, [linhas]] preservando ordem."""
    secoes = [[None, []]]
    if path.is_file():
        for line in path.read_text(errors="replace").splitlines():
            s = line.strip()
            if s.startswith("[") and s.endswith("]"):
                secoes.append([s[1:-1], []])
            else:
                secoes[-1][1].append(line)
    return secoes


def entradas(secoes, nome):
    out = {}
    for sec, linhas in secoes:
        if sec == nome:
            for l in linhas:
                if "=" in l and not l.lstrip().startswith("#"):
                    k, v = l.split("=", 1)
                    out[k.strip()] = [x for x in v.strip().split(";") if x]
    return out


def padrao(mime, apps):
    listas = [CONFIG / "mimeapps.list"]
    listas += [Path(d) / "mimeapps.list" for d in (os.environ.get("XDG_CONFIG_DIRS") or "/etc/xdg").split(":") if d]
    listas += [d / "applications/mimeapps.list" for d in DATA_DIRS]
    removidos = set()
    for l in listas:
        s = ler_lista(l)
        removidos |= set(entradas(s, "Removed Associations").get(mime, []))
        for app in entradas(s, "Default Applications").get(mime, []):
            if app[:-8] in apps and app not in removidos:
                return app[:-8]
    for d in DATA_DIRS:
        cache = d / "applications/mimeinfo.cache"
        for app in entradas(ler_lista(cache), "MIME Cache").get(mime, []):
            if app[:-8] in apps and app not in removidos:
                return app[:-8]
    return ""


def listar():
    apps = desktop_files()
    out = {}
    for cat, mimes in CATEGORIAS.items():
        ms = set(mimes)
        if cat == "codigo":
            ms.add("text/plain")  # qualquer editor de texto abre código
        suportam = sorted(did for did, (_, am, oculto) in apps.items()
                          if not oculto and (am & ms or any(m.endswith("/*") and any(x.startswith(m[:-1]) for x in ms) for m in am)))
        out[cat] = {"padrao": padrao(mimes[0], apps), "suportam": suportam}
    print(json.dumps(out))


def definir(cat, did):
    mimes = CATEGORIAS[cat]
    app = did if did.endswith(".desktop") else did + ".desktop"
    secoes = ler_lista(USER_LIST)
    if not any(s == "Default Applications" for s, _ in secoes):
        secoes.insert(1, ["Default Applications", []])
    ms = set(mimes)
    feitos = set()
    for sec, linhas in secoes:
        if sec == "Default Applications":
            for i, l in enumerate(linhas):
                k = l.split("=", 1)[0].strip() if "=" in l else None
                if k in ms:
                    linhas[i] = f"{k}={app}"
                    feitos.add(k)
        elif sec == "Removed Associations":
            for i, l in enumerate(linhas):
                if "=" in l:
                    k, v = l.split("=", 1)
                    if k.strip() in ms and app in v:
                        resto = [x for x in v.strip().split(";") if x and x != app]
                        linhas[i] = f"{k.strip()}={';'.join(resto)};" if resto else None
            linhas[:] = [l for l in linhas if l is not None]
    for sec, linhas in secoes:
        if sec == "Default Applications":
            # novas linhas antes das linhas em branco do fim da seção
            fim = len(linhas)
            while fim and not linhas[fim - 1].strip():
                fim -= 1
            linhas[fim:fim] = [f"{m}={app}" for m in mimes if m not in feitos]
            break
    texto = []
    for sec, linhas in secoes:
        if sec is not None:
            if texto and texto[-1].strip():
                texto.append("")
            texto.append(f"[{sec}]")
        texto += linhas
    USER_LIST.parent.mkdir(parents=True, exist_ok=True)
    tmp = USER_LIST.with_suffix(".list.tmp")
    tmp.write_text("\n".join(texto).strip("\n") + "\n")
    tmp.replace(USER_LIST)
    print(json.dumps({"ok": True, "tipos": len(mimes)}))


if __name__ == "__main__":
    if len(sys.argv) >= 2 and sys.argv[1] == "listar":
        listar()
    elif len(sys.argv) == 4 and sys.argv[1] == "definir" and sys.argv[2] in CATEGORIAS:
        definir(sys.argv[2], sys.argv[3])
    else:
        sys.exit(__doc__)
