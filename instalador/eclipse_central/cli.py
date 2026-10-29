"""Linha de comando do Eclipse Central (sem argumentos abre a janela).

    python3 -m eclipse_central listar            plugins e o que cada um faz
    python3 -m eclipse_central validar           confere os plugin.json
    python3 -m eclipse_central plano [ids…]      o que seria instalado (ids vazios = padrão)
    python3 -m eclipse_central script [ids…]     o script que a instalação roda
    python3 -m eclipse_central instalar [ids…]   instala (--aqui: neste terminal)
    python3 -m eclipse_central copiar ids…       só a parte dos arquivos (usado pelo script)
    python3 -m eclipse_central estado ids…       grava o estado (usado pelo script)
"""

import subprocess
import sys

from . import plugins, sistema


def _ids(args):
    ids = [a for a in args if not a.startswith("--")]
    if not ids:
        ids = [p.id for p in plugins.listar().values() if p.padrao]
    return ids


def _mostrar_plano(pl):
    print("Plugins: " + ", ".join(p.nome for p in pl.plugins))
    if pl.pacote_eclipse:
        print("Compila e instala o pacote eclipse-git (pede sudo)")
    if pl.migrar:
        print("Traz a instalação antiga do Caelestia (~/.config/caelestia → ~/.config/eclipse)")
    for rel, estado in pl.arquivos:
        print(f"  [{estado}] ~/{rel}")
    for p, rel in pl.etc:
        print(f"  [sudo] /etc/{rel}")
    if pl.pacotes:
        print("Pacotes: " + " ".join(pl.pacotes))
    if pl.servicos:
        print("Serviços: " + " ".join(pl.servicos))
    for p in pl.pos:
        print(f"Passos extras: {p.nome}" + (f" — {p.extra}" if p.extra else ""))
    if pl.desligados:
        print("Plugins do shell desligados: " + ", ".join(pl.desligados))


def main(argv):
    args = argv[1:]
    if not args or args[0].startswith("--"):
        from .ui import main as ui_main
        return ui_main(argv)
    cmd, resto = args[0], args[1:]
    if cmd == "listar":
        for p in plugins.listar().values():
            marca = "obrigatório" if p.obrigatorio else ("padrão" if p.padrao else "opcional")
            print(f"{p.id:15} {p.tipo:8} {marca:12} {p.nome} — {p.descricao}")
        return 0
    if cmd == "validar":
        erros = plugins.validar()
        for e in erros:
            print(e)
        print(f"{len(plugins.listar())} plugins, {len(erros)} problema(s)")
        return 1 if erros else 0
    if cmd == "plano":
        _mostrar_plano(plugins.plano(_ids(resto)))
        return 0
    if cmd == "script":
        sys.stdout.write(plugins.script(plugins.plano(_ids(resto))))
        return 0
    if cmd == "instalar":
        roteiro = plugins.script(plugins.plano(_ids(resto)))
        if "--aqui" in resto:
            return subprocess.run(["bash", "-c", roteiro]).returncode
        st = sistema.no_terminal("Instalando o Eclipse", roteiro)
        return 1 if st is None else st
    if cmd == "copiar":
        plugins.copiar(resto)
        return 0
    if cmd == "estado":
        plugins.finalizar(resto)
        return 0
    print(__doc__)
    return 2
