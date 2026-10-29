#!/usr/bin/env python3
"""Renomeia Caelestia → Eclipse (conteúdo e nomes de arquivo) nos arquivos versionados.

Mantém o que é de fora ou precisa continuar com o nome antigo para funcionar:
URLs dos projetos originais, a extensão CaelestiaFox, temas de apps de terceiros
(nvim, btop, spicetify, zed, vscode, discord…), e arquivos que ainda pertencem aos
plugins (caelestia-rgb, caelestia-hooks…), que mudam junto com eles.

    ferramentas/renomear.py --simular   # só lista o que mudaria
    ferramentas/renomear.py             # aplica (use git diff para revisar)
"""

import os
import re
import subprocess
import sys

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

ESCOPO = ["shell", "cli", "plugin", "extras", "CMakeLists.txt", "dots"]
FORA = (
    "dots/firefox/",
    "dots/packages/",
    "dots/vscode/caelestia-vscode-integration/",
    "dots/nvim/",
    "dots/README.md",
    "cli/README.md",
)

ANTES = [
    ("AlucardYT/caelestia-shell", "AlucardYT/eclipse"),
    ("AlucardYT/caelestia-alucard", "AlucardYT/eclipse"),
]

PROTEGER = re.compile("|".join([
    r"https?://[^\s\"'`)<>\]]*",
    r"[Cc]aelestia[Ff]ox[\w@.]*",
    r"caelestia-(?:firefox-theme|firefox-integration|vscode-integration|tailscale|chromium|espaco|xsetup"
    r"|rgb|hooks|sync|we-capas|we-pronto|update|enviar|alucard|repaint|nexus)",
    r"caelestia_(?:tweaks|update)",
    r"Caelestia-Live-Wallpapers-Integration",
    r"caelestia-dots",
    r"[Tt]hemes/caelestia",
    r"caelestia\.(?:theme|colors|yaml)\b",
    r"colors/caelestia",
    r"plugins/caelestia\.lua",
    r"(?:color_theme|current_theme|color_scheme)\s*=?\s*\"?caelestia",
    r"\"workbench\.colorTheme\":\s*\"Caelestia\"",
    r"policy_dir / \"caelestia\.json\"",
    r"sddm\.conf\.d/caelestia\.conf",
    r"caelestia\.org",
    r"system24-caelestia",
    r"io\.github\.alucky\.Caelestia\w*",
]))

GERAL = [("CAELESTIA", "ECLIPSE"), ("Caelestia", "Eclipse"), ("caelestia", "eclipse")]


def renomear(texto):
    for a, b in ANTES:
        texto = texto.replace(a, b)
    guardados = []

    def guardar(m):
        guardados.append(m.group(0))
        return f"\0{len(guardados) - 1}\0"

    texto = PROTEGER.sub(guardar, texto)
    for a, b in GERAL:
        texto = texto.replace(a, b)
    return re.sub(r"\0(\d+)\0", lambda m: guardados[int(m.group(1))], texto)


def arquivos():
    saida = subprocess.run(["git", "ls-files", "-z", "--", *ESCOPO], cwd=RAIZ,
                           capture_output=True, check=True).stdout
    for f in saida.decode().split("\0"):
        if f and not f.startswith(FORA) and not os.path.islink(os.path.join(RAIZ, f)):
            yield f


def main():
    simular = "--simular" in sys.argv
    conteudo, nomes = 0, []
    for f in arquivos():
        caminho = os.path.join(RAIZ, f)
        with open(caminho, "rb") as fh:
            dados = fh.read()
        if b"\0" not in dados[:8192]:
            try:
                texto = dados.decode()
            except UnicodeDecodeError:
                texto = None
            if texto is not None:
                novo = renomear(texto)
                if novo != texto:
                    conteudo += 1
                    if not simular:
                        with open(caminho, "w") as fh:
                            fh.write(novo)
        destino = renomear(f)
        if destino != f:
            nomes.append((f, destino))

    for origem, destino in nomes:
        print(f"{origem} → {destino}")
        if not simular:
            os.makedirs(os.path.dirname(os.path.join(RAIZ, destino)), exist_ok=True)
            subprocess.run(["git", "mv", origem, destino], cwd=RAIZ, check=True)
    print(f"{conteudo} arquivos com conteúdo alterado, {len(nomes)} renomeados")


if __name__ == "__main__":
    main()
