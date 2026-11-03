#!/usr/bin/env python3
"""Traz da home para plugins/<id>/home os arquivos dos plugins instalados (o caminho da
home vira @HOME@ nos arquivos de texto). É o caminho de volta do `eclipse_central copiar`:
quem mantém o Eclipse edita no sistema e roda isto (o enviar.sh já roda) antes de commitar."""

import os
import shutil
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "instalador"))
from eclipse_central import plugins  # noqa: E402

HOME = os.path.expanduser("~")
FORA = ("__pycache__", ".venv", "logs")


def ignorar(nome):
    return nome in FORA or nome.endswith(".log") or ".bak" in nome


def trazer(origem, destino):
    if os.path.islink(origem):
        # link da home apontando pro próprio repo (pasta de desenvolvimento): já está aqui
        if os.path.realpath(origem) == os.path.realpath(destino):
            return
        if os.path.lexists(destino):
            os.remove(destino)
        os.makedirs(os.path.dirname(destino), exist_ok=True)
        os.symlink(os.readlink(origem), destino)
        return
    if os.path.isdir(origem):
        for nome in os.listdir(origem):
            if not ignorar(nome):
                trazer(os.path.join(origem, nome), os.path.join(destino, nome))
        return
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    shutil.copy2(origem, destino)
    if plugins._texto(destino):
        with open(destino) as f:
            texto = f.read()
        if HOME in texto:
            with open(destino, "w") as f:
                f.write(texto.replace(HOME, "@HOME@"))


def main():
    inst = plugins.instalados()
    if inst is None:
        print("O Eclipse não está instalado aqui (falta ~/.local/state/eclipse/instalado.json)")
        return 1
    todos = plugins.listar()
    for pid in sorted(inst):
        p = todos.get(pid)
        if not p:
            continue
        for rel in p.home:
            origem = os.path.join(HOME, rel)
            if os.path.lexists(origem):
                trazer(origem, os.path.join(p.pasta, "home", rel))
            else:
                print(f"{pid}: ~/{rel} não existe na home")
    return 0


if __name__ == "__main__":
    sys.exit(main())
