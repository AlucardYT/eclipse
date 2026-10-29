"""Commits que podem entrar no shell: Midnight (dim-ghub/midnight-shell) e os
repos do Alucard (caelestia-shell + caelestia-alucard) vindos do GitHub.
Também os outros projetos do Alucard (aba Projetos) e os pacotes que faltam."""

import json
import os
import re
import shlex
import shutil
import subprocess
import tempfile
from dataclasses import dataclass, field

HOME = os.path.expanduser("~")
SHELL = os.path.join(HOME, ".config/quickshell/caelestia")
ESTADO_ALUCARD = os.path.join(HOME, ".local/state/caelestia-alucard")


def _repo_alucard():
    """Onde o install.sh rodou (ele grava o caminho); padrão ~/Projetos/caelestia-alucard."""
    try:
        with open(os.path.join(ESTADO_ALUCARD, "repo")) as f:
            caminho = f.read().strip()
        if caminho and os.path.isdir(caminho):
            return caminho
    except OSError:
        pass
    return os.path.join(HOME, "Projetos/caelestia-alucard")


ALUCARD = _repo_alucard()
# Só no PC de quem mantém as mods (não vai pro repo): aba do Midnight + o que falta enviar
DONO = os.path.exists(os.path.join(HOME, ".config/caelestia-update/dono"))
CACHE = os.path.join(HOME, ".cache/caelestia-update")
MIDNIGHT = os.path.join(CACHE, "midnight.git")
MIDNIGHT_URL = "https://github.com/dim-ghub/midnight-shell.git"
MIDNIGHT_WEB = "https://github.com/dim-ghub/midnight-shell/commit/"
STATE = os.path.join(HOME, ".local/state/caelestia-update/state.json")
TRAILER = "Midnight-Commit"

# No repo do Midnight só isso é QML (vai pra ~/.config/quickshell/caelestia);
# plugin/extras/CMake são C++ e chegam pelo pacote midnight-shell-git.
QML = ("assets", "components", "daemons", "modules", "services", "utils", "shell.qml")
PLUGIN = ("plugin", "extras", "CMakeLists.txt")

DIFF_LIMITE = 400_000


class ErroGit(Exception):
    def __init__(self, msg, arquivos=()):
        super().__init__(msg)
        self.arquivos = list(arquivos)


def git(*args, cwd, env=None, check=True):
    p = subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True,
                       env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "LC_ALL": "C", **(env or {})})
    if check and p.returncode != 0:
        raise ErroGit((p.stderr or p.stdout).strip() or f"git {args[0]} falhou")
    return p.stdout


@dataclass
class Arquivo:
    status: str     # A, M, D, R…
    caminho: str
    tipo: str       # shell | pacote | nada (Midnight) / modulo | etc | repo (Alucard)


@dataclass
class Commit:
    fonte: str      # midnight | shell | alucard
    sha: str
    autor: str
    data: int
    titulo: str
    corpo: str
    arquivos: list = field(default_factory=list)
    estado: str = "novo"        # novo | aplicado | ignorado
    pacote_ok: bool = True      # parte em C++ já está no pacote instalado

    @property
    def curto(self):
        return self.sha[:8]

    @property
    def tipo(self):
        """shell | misto | pacote | nada"""
        tipos = {a.tipo for a in self.arquivos}
        if self.fonte != "midnight":
            return "shell"
        if "shell" in tipos:
            return "misto" if "pacote" in tipos else "shell"
        return "pacote" if "pacote" in tipos else "nada"

    @property
    def aplicavel(self):
        return self.estado == "novo" and self.tipo in ("shell", "misto")


# -- estado ------------------------------------------------------------------

def _ler_estado():
    try:
        with open(STATE) as f:
            return json.load(f)
    except (OSError, ValueError):
        return {}


def _salvar_estado(estado):
    os.makedirs(os.path.dirname(STATE), exist_ok=True)
    with open(STATE, "w") as f:
        json.dump(estado, f, indent=1)


def ignorar(commit, sim=True):
    estado = _ler_estado()
    ign = set(estado.get("ignorados", []))
    (ign.add if sim else ign.discard)(commit.sha)
    estado["ignorados"] = sorted(ign)
    _salvar_estado(estado)
    commit.estado = "ignorado" if sim else "novo"


# -- leitura de log ----------------------------------------------------------

def _log(cwd, intervalo, fonte, tipo_arquivo):
    sep_c, sep_f = "\x1e", "\x1f"
    out = git("log", "--no-merges", "--name-status", "--no-renames",
              f"--format={sep_c}%H{sep_f}%an{sep_f}%at{sep_f}%s{sep_f}%b{sep_f}",
              intervalo, cwd=cwd)
    commits = []
    for bloco in out.split(sep_c)[1:]:
        sha, autor, data, titulo, corpo, resto = bloco.split(sep_f, 5)
        arquivos = []
        for linha in resto.strip().splitlines():
            partes = linha.split("\t")
            if len(partes) >= 2:
                arquivos.append(Arquivo(partes[0][0], partes[-1], tipo_arquivo(partes[-1])))
        commits.append(Commit(fonte, sha, autor, int(data), titulo, corpo.strip(), arquivos))
    return commits


def _tipo_midnight(caminho):
    topo = caminho.split("/", 1)[0]
    if topo in QML:
        return "shell"
    if topo in PLUGIN:
        return "pacote"
    return "nada"


def _tipo_alucard(caminho):
    if re.match(r"modulos/[^/]+/home/", caminho):
        return "modulo"
    if re.match(r"modulos/[^/]+/etc/", caminho):
        return "etc"
    return "repo"


# -- Midnight ----------------------------------------------------------------

def base_midnight():
    """Commit do Midnight de onde o nosso shell saiu (branch upstream = snapshot
    'upstream: midnight-shell-git r3277.4bf39b4-1')."""
    estado = _ler_estado()
    if estado.get("base_midnight"):
        return estado["base_midnight"]
    msg = git("log", "-1", "--format=%s", "upstream", cwd=SHELL)
    m = re.search(r"r\d+\.([0-9a-f]{7,})", msg)
    if not m:
        raise ErroGit("não achei o commit base do Midnight na branch upstream do shell")
    return m.group(1)


def pacote_midnight():
    try:
        v = subprocess.run(["pacman", "-Q", "midnight-shell-git"], capture_output=True,
                           text=True).stdout.split()[1]
    except (IndexError, OSError):
        return None
    m = re.search(r"r\d+\.([0-9a-f]{7,})", v)
    return m.group(1) if m else None


def buscar_midnight():
    os.makedirs(CACHE, exist_ok=True)
    if not os.path.isdir(MIDNIGHT):
        git("clone", "-q", "--bare", MIDNIGHT_URL, MIDNIGHT, cwd=CACHE)
    else:
        git("fetch", "-q", "--prune", "origin", "+refs/heads/*:refs/heads/*", cwd=MIDNIGHT)


def listar_midnight():
    base = git("rev-parse", base_midnight(), cwd=MIDNIGHT).strip()
    commits = _log(MIDNIGHT, f"{base}..HEAD", "midnight", _tipo_midnight)
    aplicados = set(git("log", f"--format=%(trailers:key={TRAILER},valueonly)",
                        cwd=SHELL).split())
    ignorados = set(_ler_estado().get("ignorados", []))
    pacote = pacote_midnight()
    for c in commits:
        if c.sha in aplicados:
            c.estado = "aplicado"
        elif c.sha in ignorados:
            c.estado = "ignorado"
        if c.tipo in ("misto", "pacote") and pacote:
            c.pacote_ok = subprocess.run(
                ["git", "merge-base", "--is-ancestor", c.sha, pacote], cwd=MIDNIGHT).returncode == 0
        elif c.tipo in ("misto", "pacote"):
            c.pacote_ok = False
    return commits


def aplicar_midnight(commit):
    """Aplica só a parte QML do commit no shell, com merge de 3 vias.
    Os blobs do Midnight entram como objetos alternativos pra o 3-way achar a base."""
    patch = git("format-patch", "-1", "--stdout", "--binary", commit.sha, "--", *QML, cwd=MIDNIGHT)
    if not patch.strip():
        raise ErroGit("esse commit não mexe em nada do shell")
    env = {"GIT_ALTERNATE_OBJECT_DIRECTORIES": os.path.join(MIDNIGHT, "objects")}
    p = subprocess.run(["git", "am", "-q", "-3"], input=patch, cwd=SHELL, capture_output=True,
                       text=True, env={**os.environ, "LC_ALL": "C", **env})
    if p.returncode != 0:
        conflitos = git("diff", "--name-only", "--diff-filter=U", cwd=SHELL).split()
        git("am", "--abort", cwd=SHELL, check=False)
        if conflitos:
            raise ErroGit("conflito com as suas mudanças", conflitos)
        raise ErroGit((p.stderr or p.stdout).strip().splitlines()[-1] if (p.stderr or p.stdout).strip()
                      else "git am falhou")
    git("-c", "core.editor=true", "commit", "-q", "--amend", "--no-edit",
        "--trailer", f"{TRAILER}: {commit.sha}", cwd=SHELL)
    commit.estado = "aplicado"


# -- Alucard (GitHub) --------------------------------------------------------

REPOS_ALUCARD = {"shell": SHELL, "alucard": ALUCARD}
# Repos privados: o login do gh (gh auth login) serve de senha pro git
GH = ["-c", "credential.helper=", "-c", "credential.helper=!gh auth git-credential"] \
    if shutil.which("gh") else []


def repos_git():
    return {f: c for f, c in REPOS_ALUCARD.items() if os.path.isdir(os.path.join(c, ".git"))}


def buscar_alucard():
    faltando = [f for f in REPOS_ALUCARD if f not in repos_git()]
    if faltando:
        raise ErroGit("instalado sem git (" + ", ".join(faltando) + "): instale de novo com "
                      "gh repo clone AlucardYT/caelestia-alucard + install.sh pra receber atualizações")
    for cwd in repos_git().values():
        try:
            git(*GH, "fetch", "-q", "origin", cwd=cwd)
        except ErroGit as e:
            if re.search(r"Authentication|Username|not found|403|denied", str(e), re.I):
                raise ErroGit("sem acesso ao GitHub do Alucard: rode gh auth login e aceite o "
                              "convite dos repos caelestia-alucard e caelestia-shell") from e
            raise


def listar_alucard():
    commits = []
    for fonte, cwd in repos_git().items():
        tipo = (lambda _c: "shell") if fonte == "shell" else _tipo_alucard
        commits += _log(cwd, "HEAD..origin/main", fonte, tipo)
    commits.sort(key=lambda c: c.data, reverse=True)
    return commits


def pendentes_envio():
    """O que o caelestia-enviar ainda vai mandar: commits locais + arquivos mexidos."""
    res = {}
    for fonte, cwd in repos_git().items():
        commits = int(git("rev-list", "--count", "origin/main..HEAD", cwd=cwd, check=False).strip() or 0)
        sujos = len(git("status", "--porcelain", cwd=cwd).splitlines())
        res[fonte] = (commits, sujos)
    return res


def aplicar_alucard(commit):
    """Traz do GitHub até esse commit (e os anteriores), mantendo os commits locais
    por cima. No caelestia-alucard também copia os arquivos das mods pra home."""
    cwd = REPOS_ALUCARD[commit.fonte]
    antes = git("rev-parse", "HEAD", cwd=cwd).strip()
    p = subprocess.run(["git", "-c", "rebase.autoStash=true", "rebase", "-q", commit.sha],
                       cwd=cwd, capture_output=True, text=True, env={**os.environ, "LC_ALL": "C"})
    if p.returncode != 0:
        conflitos = git("diff", "--name-only", "--diff-filter=U", cwd=cwd).split()
        git("rebase", "--abort", cwd=cwd, check=False)
        raise ErroGit("conflito com as suas mudanças locais", conflitos)
    avisos = []
    if commit.fonte == "alucard":
        base = git("merge-base", antes, commit.sha, cwd=cwd).strip()
        mudados = git("diff", "--name-only", base, commit.sha, cwd=cwd).split()
        instalados = modulos_instalados()
        etc, novos = set(), set()
        for caminho in mudados:
            m = re.match(r"modulos/([^/]+)/(home|etc)/(.+)", caminho)
            if not m or not os.path.exists(os.path.join(cwd, caminho)):
                continue
            mod = m.group(1)
            if mod not in instalados:
                novos.add(mod)
            elif m.group(2) == "etc":
                etc.add(mod)
            else:
                _instalar(os.path.join(cwd, caminho), os.path.join(HOME, m.group(3)))
        if etc:
            avisos.append("arquivos de sistema: rode install.sh --so " + ",".join(sorted(etc)))
        if "modulos.sh" in mudados:
            avisos.append("se tiver serviço novo, rode o install.sh de novo")
        if novos:
            avisos.append("módulos que você não instalou foram pulados: " + ", ".join(sorted(novos)))
    return avisos


def modulos_instalados():
    """Os que o install.sh marcou + os que já têm algum arquivo na home."""
    try:
        with open(os.path.join(ESTADO_ALUCARD, "modulos")) as f:
            marcados = set(f.read().split())
    except OSError:
        marcados = set()
    out = subprocess.run(
        ["bash", "-c", 'source modulos.sh; for id in "${MODULOS[@]}"; do echo "$id ${MOD_HOME[$id]}"; done'],
        cwd=ALUCARD, capture_output=True, text=True).stdout
    for linha in out.splitlines():
        mod, *caminhos = linha.split()
        if any(os.path.lexists(os.path.join(HOME, c)) for c in caminhos):
            marcados.add(mod)
    return marcados


def _instalar(origem, destino):
    os.makedirs(os.path.dirname(destino), exist_ok=True)
    try:
        with open(origem, encoding="utf-8") as f:
            texto = f.read()
    except (UnicodeDecodeError, OSError):
        shutil.copy2(origem, destino)
        return
    with open(destino, "w", encoding="utf-8") as f:
        f.write(texto.replace("@HOME@", HOME))
    shutil.copymode(origem, destino)


# -- diff ---------------------------------------------------------------------

def diff(commit):
    cwd = MIDNIGHT if commit.fonte == "midnight" else REPOS_ALUCARD[commit.fonte]
    out = git("show", "--format=", "--no-color", "--no-renames", commit.sha, cwd=cwd)
    if len(out) > DIFF_LIMITE:
        out = out[:DIFF_LIMITE] + "\n… (diff cortado, grande demais pra mostrar)\n"
    return out


def link(commit):
    if commit.fonte == "midnight":
        return MIDNIGHT_WEB + commit.sha
    repo = "caelestia-shell" if commit.fonte == "shell" else "caelestia-alucard"
    return f"https://github.com/AlucardYT/{repo}/commit/{commit.sha}"


def reiniciar_shell():
    subprocess.run(["qs", "-c", "caelestia", "kill"], capture_output=True)
    for _ in range(20):
        if subprocess.run(["pgrep", "-f", "qs -c caelestia"], capture_output=True).returncode:
            break
        subprocess.run(["sleep", "0.1"])
    for _ in range(2):
        subprocess.run(["hyprctl", "dispatch", 'hl.dsp.exec_cmd("caelestia shell -d")'],
                       capture_output=True)
        subprocess.run(["sleep", "5"])
        if subprocess.run(["pgrep", "-f", "qs -c caelestia"], capture_output=True).returncode == 0:
            return True
    return False


def atualizar_tudo(commits):
    """Traz tudo que veio do GitHub: o commit mais novo de cada repo puxa os anteriores."""
    avisos = []
    for fonte in REPOS_ALUCARD:
        do_repo = [c for c in commits if c.fonte == fonte and c.estado == "novo"]
        if do_repo:
            avisos += aplicar_alucard(max(do_repo, key=lambda c: c.data))
    return avisos


# -- pacotes e terminal ---------------------------------------------------------

PACOTES_SH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "pacotes.sh")


def faltando(pacotes):
    """Os que não estão instalados (pacman -T)."""
    if not pacotes or not shutil.which("pacman"):
        return []
    return subprocess.run(["pacman", "-T", *pacotes], capture_output=True, text=True).stdout.split()


def pacotes_modulos():
    """Pacotes que faltam dos módulos instalados (MOD_PACOTES do modulos.sh)."""
    if not os.path.isfile(os.path.join(ALUCARD, "modulos.sh")):
        return []
    out = subprocess.run(
        ["bash", "-c", 'source modulos.sh; for id in "${MODULOS[@]}"; do echo "$id ${MOD_PACOTES[$id]}"; done'],
        cwd=ALUCARD, capture_output=True, text=True).stdout
    instalados = modulos_instalados()
    pacotes = set()
    for linha in out.splitlines():
        mod, *ps = linha.split()
        if mod in instalados:
            pacotes.update(ps)
    return faltando(sorted(pacotes))


def _terminal():
    for nome, args in (("foot", ["foot", "-T"]), ("kitty", ["kitty", "-T"]),
                       ("alacritty", ["alacritty", "-e", "-T"])):
        if shutil.which(nome):
            return args
    return None


def no_terminal(titulo, script):
    """Roda o script num terminal (o sudo precisa de um pra pedir a senha) e espera fechar.
    Devolve o código de saída, ou None se fecharam o terminal antes do fim."""
    term = _terminal()
    if term is None:
        raise ErroGit("nenhum terminal (foot, kitty ou alacritty) pra rodar a instalação")
    fd, status = tempfile.mkstemp(prefix="caelestia-update-")
    os.close(fd)
    corpo = (f"{script}\nst=$?\necho $st > {shlex.quote(status)}\necho\n"
             "if [ $st = 0 ]; then echo 'Pronto.'; else echo \"Deu erro (código $st).\"; fi\n"
             "read -rp 'Enter pra fechar ' _\n")
    if term[0] == "alacritty":
        cmd = ["alacritty", "-T", titulo, "-e", "bash", "-c", corpo]
    else:
        cmd = [*term, titulo, "bash", "-c", corpo]
    subprocess.run(cmd)
    try:
        with open(status) as f:
            return int(f.read().strip())
    except (OSError, ValueError):
        return None
    finally:
        os.unlink(status)


def instalar_pacotes(pacotes, titulo="Instalando dependências"):
    if not pacotes:
        return 0
    return no_terminal(titulo, " ".join(["bash", shlex.quote(PACOTES_SH), *map(shlex.quote, pacotes)]))


# -- outros projetos do Alucard ------------------------------------------------

DONO_GH = "AlucardYT"
PROJETOS = os.path.join(HOME, "Projetos")
# já têm aba própria (ou não são pra instalar)
FORA_PROJETOS = {"caelestia-alucard", "caelestia-shell", "dotfiles", DONO_GH}
INSTALADORES = ("instalar.sh", "install.sh", "linux/install.sh")


@dataclass
class Projeto:
    nome: str
    descricao: str
    url: str
    atualizado: str
    pasta: str = ""
    baixado: bool = False
    atras: int = 0

    @property
    def instalador(self):
        for rel in INSTALADORES:
            caminho = os.path.join(self.pasta, rel)
            if os.path.isfile(caminho):
                return caminho
        return None

    @property
    def pacotes(self):
        """pacotes.txt na raiz do projeto: pacotes do pacman/AUR, # comenta."""
        try:
            with open(os.path.join(self.pasta, "pacotes.txt")) as f:
                return [p for linha in f for p in linha.split("#", 1)[0].split()]
        except OSError:
            return []


def listar_projetos(buscar=True):
    """Repos do Alucard que este login do gh enxerga (dono ou colaborador)."""
    if not shutil.which("gh"):
        raise ErroGit("precisa do gh (pacote github-cli) com gh auth login")
    p = subprocess.run(
        ["gh", "api", "--paginate", "user/repos?affiliation=owner,collaborator&per_page=100",
         "--jq", f'.[] | select(.owner.login == "{DONO_GH}") '
                 '| {name, description, html_url, pushed_at}'],
        capture_output=True, text=True)
    if p.returncode != 0:
        raise ErroGit("não deu pra listar os projetos: " + (p.stderr.strip() or "gh api falhou")
                      + " (rode gh auth login e aceite os convites do Alucard)")
    projetos = []
    for linha in p.stdout.splitlines():
        r = json.loads(linha)
        if r["name"] in FORA_PROJETOS:
            continue
        pr = Projeto(r["name"], r.get("description") or "", r["html_url"], r.get("pushed_at") or "",
                     os.path.join(PROJETOS, r["name"]))
        pr.baixado = os.path.isdir(os.path.join(pr.pasta, ".git"))
        if pr.baixado:
            if buscar:
                git(*GH, "fetch", "-q", "origin", cwd=pr.pasta, check=False)
            n = git("rev-list", "--count", "HEAD..@{u}", cwd=pr.pasta, check=False).strip()
            pr.atras = int(n) if n.isdigit() else 0
        projetos.append(pr)
    projetos.sort(key=lambda x: x.atualizado, reverse=True)
    return projetos


def baixar_projeto(pr):
    """Clona em ~/Projetos ou traz o que é novo (só avança, nunca mistura)."""
    if not pr.baixado:
        os.makedirs(PROJETOS, exist_ok=True)
        git(*GH, "clone", "-q", pr.url + ".git", pr.pasta, cwd=PROJETOS)
        pr.baixado = True
    elif pr.atras:
        try:
            git(*GH, "pull", "-q", "--ff-only", cwd=pr.pasta)
        except ErroGit as e:
            raise ErroGit(f"{pr.nome} tem mudanças locais que não batem com o GitHub ({e})") from e
    pr.atras = 0


def instalar_projeto(pr):
    """Baixa/atualiza, instala os pacotes do pacotes.txt e roda o instalador do projeto
    num terminal. Devolve o código de saída (None = sem nada pra rodar ou terminal fechado)."""
    baixar_projeto(pr)
    passos = []
    pacs = faltando(pr.pacotes)
    if pacs:
        passos.append(" ".join(["bash", shlex.quote(PACOTES_SH), *map(shlex.quote, pacs)]))
    inst = pr.instalador
    if inst:
        passos.append(f"cd {shlex.quote(os.path.dirname(inst))} && bash {shlex.quote(inst)}")
    if not passos:
        return None
    return no_terminal(f"Instalando {pr.nome}", " && ".join(passos))
