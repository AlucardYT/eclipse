"""Plugins do Eclipse (plugins/<id>/plugin.json): listar, resolver dependências, montar
o plano de instalação e o script que a executa, copiar os arquivos e guardar o estado.

O script roda num terminal (o sudo pede a senha lá); a parte sem sudo (copiar arquivos,
backup, plugins.json, estado) é este mesmo módulo, chamado pelo script com
`python3 -m eclipse_central copiar <ids>`.
"""

import json
import os
import shlex
import shutil
import subprocess
import time
import tomllib
from dataclasses import dataclass, field

from .sistema import HOME, PACOTES_SH, REPO, faltando

PLUGINS = os.path.join(REPO, "plugins")
ESTADO = os.path.join(HOME, ".local/state/eclipse/instalado.json")
PLUGINS_JSON = os.path.join(HOME, ".config/eclipse/plugins.json")
SHELL_LINK = os.path.join(HOME, ".config/quickshell/eclipse")
BACKUP = os.path.join(HOME, ".cache/eclipse")
MANIFESTO_DOTS = os.path.join(REPO, "dots/manifest.toml")
MIGRAR = os.path.join(REPO, "ferramentas/migrar-de-caelestia.sh")
# Compila e instala numa transação só. O eclipse-git conflita com os midnight-*/caelestia-*:
# com --noconfirm o pacman responde "não" para remover o conflitante, então --ask 4 diz sim.
INSTALAR_PACOTE = ("(cd pkg && makepkg -sf --noconfirm --needed && "
                   "sudo pacman -U --noconfirm --ask 4 $(makepkg --packagelist))")


class ErroPlugin(Exception):
    pass


@dataclass
class Plugin:
    id: str
    nome: str
    descricao: str
    tipo: str = "sistema"           # shell | sistema
    padrao: bool = True
    obrigatorio: bool = False
    deps: list = field(default_factory=list)
    pacotes: list = field(default_factory=list)
    servicos: list = field(default_factory=list)
    home: list = field(default_factory=list)
    etc: list = field(default_factory=list)
    shell: list = field(default_factory=list)   # chaves do services/Plugins.qml
    preservar: list = field(default_factory=list)  # configs que não são sobrescritas
    extra: str = ""

    @property
    def pasta(self):
        return os.path.join(PLUGINS, self.id)

    @property
    def pos(self):
        caminho = os.path.join(self.pasta, "pos.sh")
        return caminho if os.path.isfile(caminho) else None


def listar():
    """Todos os plugins, na ordem de exibição: obrigatórios, shell, sistema (por nome)."""
    todos = {}
    for pid in os.listdir(PLUGINS):
        arq = os.path.join(PLUGINS, pid, "plugin.json")
        if os.path.isfile(arq):
            with open(arq) as f:
                todos[pid] = Plugin(id=pid, **json.load(f))
    ordem = sorted(todos.values(), key=lambda p: (not p.obrigatorio, p.tipo != "shell", p.nome.lower()))
    return {p.id: p for p in ordem}


def resolver(ids, todos=None):
    """Os escolhidos + obrigatórios + dependências, em ordem de instalação."""
    todos = todos or listar()
    feitos, ordem = set(), []

    def visitar(pid, caminho=()):
        if pid in feitos:
            return
        if pid not in todos:
            raise ErroPlugin(f"plugin desconhecido: {pid}")
        if pid in caminho:
            raise ErroPlugin("dependência circular: " + " → ".join((*caminho, pid)))
        for dep in todos[pid].deps:
            visitar(dep, (*caminho, pid))
        feitos.add(pid)
        ordem.append(pid)

    for p in todos.values():
        if p.obrigatorio:
            visitar(p.id)
    for pid in ids:
        visitar(pid)
    return [todos[pid] for pid in ordem]


def validar():
    """Problemas nos plugin.json (para ferramentas e testes)."""
    todos = listar()
    erros = []
    for p in todos.values():
        try:
            resolver([p.id], todos)
        except ErroPlugin as e:
            erros.append(f"{p.id}: {e}")
        if p.tipo not in ("shell", "sistema"):
            erros.append(f"{p.id}: tipo {p.tipo!r}")
        for rel in p.home:
            if not os.path.lexists(os.path.join(p.pasta, "home", rel)):
                erros.append(f"{p.id}: falta home/{rel}")
        for rel in p.etc:
            if not os.path.exists(os.path.join(p.pasta, "etc", rel)):
                erros.append(f"{p.id}: falta etc/{rel}")
        for rel in p.preservar:
            if not any(rel == h or rel.startswith(h + "/") for h in p.home):
                erros.append(f"{p.id}: preservar {rel} não está em home")
        if p.tipo == "shell" and not p.shell:
            erros.append(f"{p.id}: plugin de shell sem chave")
    return erros


# -- estado ------------------------------------------------------------------------

def _ler_json(caminho, padrao):
    try:
        with open(caminho) as f:
            return json.load(f)
    except (OSError, ValueError):
        return padrao


def _gravar_json(caminho, dados):
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    tmp = caminho + ".tmp"
    with open(tmp, "w") as f:
        json.dump(dados, f, ensure_ascii=False, indent=2)
        f.write("\n")
    os.replace(tmp, caminho)


def instalados():
    """Ids instalados, ou None se o Eclipse ainda não foi instalado aqui."""
    estado = _ler_json(ESTADO, None)
    return None if estado is None else set(estado.get("plugins", []))


def desligados():
    return set(_ler_json(PLUGINS_JSON, {}).get("desligados", []))


def gravar_desligados(chaves):
    _gravar_json(PLUGINS_JSON, {"desligados": sorted(chaves)})


def gravar_estado(ids):
    estado = _ler_json(ESTADO, {})
    estado.update(plugins=sorted(ids), repo=REPO, atualizado=int(time.time()))
    _gravar_json(ESTADO, estado)


def ligar_shell(plugin, ligado):
    """Liga/desliga um plugin de shell sem reinstalar nada (o shell vigia o plugins.json)."""
    atual = desligados()
    atual = (atual - set(plugin.shell)) if ligado else (atual | set(plugin.shell))
    gravar_desligados(atual)


# -- dots (Hyprland, fish, foot… pelo `eclipse install`) ----------------------------

@dataclass
class ComponenteDots:
    id: str
    padrao: bool
    pacotes: list


def componentes_dots():
    with open(MANIFESTO_DOTS, "rb") as f:
        dados = tomllib.load(f)
    return [ComponenteDots(c["name"], c.get("default", False), c.get("packages", []))
            for c in dados.get("components", [])]


def dots_instalados():
    """Componentes já aplicados por `eclipse install` (None se nunca rodou)."""
    estado = _ler_json(os.path.join(HOME, ".local/state/eclipse/dots-state.json"), None)
    return None if estado is None else estado.get("enabled_components", [])


# -- plano ------------------------------------------------------------------------

@dataclass
class Plano:
    plugins: list
    arquivos: list            # (destino relativo à home, "novo" | "substitui" | "mantém")
    etc: list                 # (plugin, caminho relativo a /etc)
    pacotes: list             # só os que faltam
    servicos: list
    pos: list                 # plugins com pos.sh
    desligados: list          # chaves de shell desligadas (plugins de shell não escolhidos)
    pacote_eclipse: bool      # precisa compilar/instalar o eclipse-git
    migrar: bool              # tem instalação antiga do Caelestia pra trazer
    dots: list = None         # componentes dos dots a aplicar (None = não mexe)
    dots_fora: list = None

    @property
    def sudo(self):
        return bool(self.etc or self.pacotes or self.pacote_eclipse or self.migrar
                    or any(p.id in ("rgb-openrgb", "sddm") for p in self.plugins))


def _arquivos(p):
    for rel in p.home:
        origem = os.path.join(p.pasta, "home", rel)
        if os.path.isdir(origem) and not os.path.islink(origem):
            for raiz, _dirs, nomes in os.walk(origem):
                for n in nomes:
                    yield os.path.relpath(os.path.join(raiz, n), os.path.join(p.pasta, "home"))
        else:
            yield rel


def _preservado(p, rel):
    return any(rel == x or rel.startswith(x + "/") for x in p.preservar)


def migracao_pendente():
    antigo = os.path.join(HOME, ".config/caelestia")
    return os.path.isdir(antigo) and not os.path.islink(antigo) \
        and not os.path.exists(os.path.join(HOME, ".config/eclipse"))


def pacote_instalado():
    return shutil.which("pacman") is not None and \
        subprocess.run(["pacman", "-Q", "eclipse-git"], capture_output=True).returncode == 0


# Pastas que a migração renomeia (o plano é calculado antes dela rodar)
_MIGRADAS = (".config/eclipse/", ".local/state/eclipse/", ".cache/eclipse/", ".local/share/eclipse/")


def _existe(rel, migrar):
    if os.path.lexists(os.path.join(HOME, rel)):
        return True
    if migrar and rel.startswith(_MIGRADAS):
        return os.path.lexists(os.path.join(HOME, rel.replace("/eclipse/", "/caelestia/", 1)))
    return False


def plano(ids, dots=None):
    escolhidos = resolver(ids)
    migrar = migracao_pendente()
    arquivos = []
    for p in escolhidos:
        for rel in _arquivos(p):
            existe = _existe(rel, migrar)
            estado = "novo" if not existe else "mantém" if _preservado(p, rel) else "substitui"
            arquivos.append((rel, estado))
    shell_ids = {p.id for p in escolhidos}
    deslig = sorted(k for p in listar().values() if p.tipo == "shell" and p.id not in shell_ids
                    for k in p.shell)
    dots_fora = None
    if dots is not None:
        dots_fora = [c.id for c in componentes_dots() if c.id not in dots]
    return Plano(
        plugins=escolhidos,
        arquivos=arquivos,
        etc=[(p, rel) for p in escolhidos for rel in p.etc],
        pacotes=faltando(sorted({x for p in escolhidos for x in p.pacotes})),
        servicos=[s for p in escolhidos for s in p.servicos],
        pos=[p for p in escolhidos if p.pos],
        desligados=deslig,
        pacote_eclipse=not pacote_instalado(),
        migrar=migrar,
        dots=dots,
        dots_fora=dots_fora,
    )


def deps_pacote():
    """depends + makedepends do PKGBUILD (os do AUR, como quickshell-git, o makepkg não instala)."""
    out = subprocess.run(["bash", "-c", 'source PKGBUILD; echo "${depends[@]} ${makedepends[@]}"'],
                         cwd=os.path.join(REPO, "pkg"), capture_output=True, text=True).stdout
    return out.split()


def script(pl):
    """Script bash que executa o plano (roda num terminal)."""
    q = shlex.quote
    py = f"PYTHONPATH={q(os.path.join(REPO, 'instalador'))} python3 -m eclipse_central"
    linhas = ["set -e", f"cd {q(REPO)}"]

    def passo(titulo):
        linhas.append(("passo", titulo))

    if pl.migrar:
        passo("Guardando um pacote de volta para o Caelestia (voltar-para-caelestia.sh)")
        linhas.append(f"bash {q(MIGRAR)} --preparar")
    if pl.pacote_eclipse:
        passo("Pacote eclipse-git (plugin do shell + CLI)")
        linhas.append(f"bash {q(PACOTES_SH)} base-devel {' '.join(map(q, deps_pacote()))}")
        linhas.append(INSTALAR_PACOTE)
    if pl.migrar:
        passo("Trazendo a instalação antiga do Caelestia")
        linhas.append(f"bash {q(MIGRAR)}")
    if pl.pacotes:
        passo("Pacotes dos plugins")
        linhas.append(f"bash {q(PACOTES_SH)} {' '.join(map(q, pl.pacotes))}")
    passo("Arquivos dos plugins")
    linhas.append(f"{py} copiar {' '.join(q(p.id) for p in pl.plugins)}")
    for p, rel in pl.etc:
        linhas.append(f"sudo install -Dm{'755' if os.access(os.path.join(p.pasta, 'etc', rel), os.X_OK) else '644'} "
                      f"{q(os.path.join(p.pasta, 'etc', rel))} {q('/etc/' + rel)}")
    if pl.dots is not None:
        passo("Configuração do sistema (Hyprland, fish, foot…)")
        args = ["eclipse", "install", "--noconfirm"]
        if pl.dots:
            args += ["--enable-components", ",".join(pl.dots)]
        if pl.dots_fora:
            args += ["--disable-components", ",".join(pl.dots_fora)]
        linhas.append(" ".join(map(q, args)))
    for p in pl.pos:
        passo(f"{p.nome}: passos extras")
        linhas.append(f"bash {q(p.pos)}")
    if pl.servicos:
        passo("Serviços")
        linhas.append("systemctl --user daemon-reload")
        linhas.append(f"systemctl --user enable --now {' '.join(map(q, pl.servicos))}")
    linhas.append(f"{py} estado {' '.join(q(p.id) for p in pl.plugins)}")
    if pl.migrar:
        passo("Iniciando o Eclipse")
        linhas.append("hyprctl reload >/dev/null 2>&1 || true")
        linhas.append("setsid -f eclipse shell -d >/dev/null 2>&1 || true")
    # Passos numerados e coloridos: "[2/6] Pacote eclipse-git…"
    total = sum(1 for x in linhas if isinstance(x, tuple))
    saida, n = [], 0
    for x in linhas:
        if isinstance(x, tuple):
            n += 1
            saida.append(f"printf '\\n\\033[1;35m[%s/%s]\\033[0;1m %s\\033[0m\\n' {n} {total} {q(x[1])}")
        else:
            saida.append(x)
    saida.append("printf '\\n\\033[1;32mTudo pronto.\\033[0m\\n'")
    return "\n".join(saida) + "\n"


# -- execução (sem sudo) -----------------------------------------------------------

def _texto(caminho):
    with open(caminho, "rb") as f:
        bloco = f.read(8192)
    if b"\0" in bloco:
        return False
    try:
        with open(caminho, "rb") as f:
            f.read().decode()
        return True
    except UnicodeDecodeError:
        return False


def copiar(ids, log=print):
    """Copia os arquivos dos plugins para a home (backup do que for substituído) e liga o
    shell em ~/.config/quickshell/eclipse."""
    backup = os.path.join(BACKUP, time.strftime("backup-%Y%m%d-%H%M%S"))
    usados = False
    for p in resolver(ids):
        for rel in _arquivos(p):
            origem = os.path.join(p.pasta, "home", rel)
            destino = os.path.join(HOME, rel)
            if os.path.lexists(destino):
                if _preservado(p, rel):
                    continue
                os.makedirs(os.path.dirname(os.path.join(backup, rel)), exist_ok=True)
                shutil.move(destino, os.path.join(backup, rel))
                usados = True
            os.makedirs(os.path.dirname(destino), exist_ok=True)
            if os.path.islink(origem):
                os.symlink(os.readlink(origem), destino)
                continue
            shutil.copy2(origem, destino)
            if _texto(destino):
                with open(destino) as f:
                    conteudo = f.read()
                if "@HOME@" in conteudo:
                    with open(destino, "w") as f:
                        f.write(conteudo.replace("@HOME@", HOME))
        log(f"   {p.nome}")
    ligar_shell_config(backup, log)
    if usados:
        log(f"   o que foi substituído está em {backup}")


def ligar_shell_config(backup, log=print):
    alvo = os.path.join(REPO, "shell")
    if os.path.islink(SHELL_LINK) and os.path.realpath(SHELL_LINK) == os.path.realpath(alvo):
        return
    if os.path.lexists(SHELL_LINK):
        os.makedirs(backup, exist_ok=True)
        shutil.move(SHELL_LINK, os.path.join(backup, "quickshell-eclipse"))
    os.makedirs(os.path.dirname(SHELL_LINK), exist_ok=True)
    os.symlink(alvo, SHELL_LINK)
    log(f"   shell: {SHELL_LINK} → {alvo}")


def finalizar(ids):
    """Grava o estado e quais plugins de shell ficam desligados."""
    escolhidos = {p.id for p in resolver(ids)}
    gravar_estado(escolhidos)
    gravar_desligados({k for p in listar().values() if p.tipo == "shell" and p.id not in escolhidos
                       for k in p.shell})


def desinstalar(plugin):
    """Tira o plugin da lista: desliga no shell e para os serviços. Os arquivos ficam."""
    if plugin.obrigatorio:
        raise ErroPlugin(f"{plugin.nome} é obrigatório")
    if plugin.shell:
        ligar_shell(plugin, False)
    if plugin.servicos:
        subprocess.run(["systemctl", "--user", "disable", "--now", *plugin.servicos], capture_output=True)
    atuais = instalados() or set()
    gravar_estado(atuais - {plugin.id})
