"""Git, pacotes, terminal e shell: o que o instalador e o Eclipse Central usam por baixo.
Também os outros projetos do Alucard (aba Projetos)."""

import json
import os
import shlex
import shutil
import subprocess
import tempfile
from dataclasses import dataclass

HOME = os.path.expanduser("~")
# Raiz do repo do Eclipse (este arquivo fica em <repo>/instalador/eclipse_central/)
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PACOTES_SH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "pacotes.sh")


class Erro(Exception):
    pass


GH = ["-c", "credential.helper=", "-c", "credential.helper=!gh auth git-credential"] \
    if shutil.which("gh") else []


def git(*args, cwd, env=None, check=True):
    p = subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True,
                       env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "LC_ALL": "C", **(env or {})})
    if check and p.returncode != 0:
        raise Erro((p.stderr or p.stdout).strip() or f"git {args[0]} falhou")
    return p.stdout


# -- pacotes e terminal ---------------------------------------------------------

def faltando(pacotes):
    """Os que não estão instalados (pacman -T)."""
    if not pacotes or not shutil.which("pacman"):
        return []
    return subprocess.run(["pacman", "-T", *pacotes], capture_output=True, text=True).stdout.split()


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
        raise Erro("nenhum terminal (foot, kitty ou alacritty) pra rodar a instalação")
    fd, status = tempfile.mkstemp(prefix="eclipse-central-")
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


# -- shell -------------------------------------------------------------------------

def shell_rodando():
    return subprocess.run(["pgrep", "-f", "qs -c eclipse"], capture_output=True).returncode == 0


def reiniciar_shell():
    subprocess.run(["qs", "-c", "eclipse", "kill"], capture_output=True)
    for _ in range(20):
        if not shell_rodando():
            break
        subprocess.run(["sleep", "0.1"])
    for _ in range(2):
        subprocess.run(["hyprctl", "dispatch", 'hl.dsp.exec_cmd("eclipse shell -d")'],
                       capture_output=True)
        subprocess.run(["sleep", "5"])
        if shell_rodando():
            return True
    return False


# -- atualizações do próprio Eclipse ---------------------------------------------

@dataclass
class Commit:
    sha: str
    titulo: str
    autor: str
    data: int
    arquivos: list


def buscar_eclipse():
    git(*GH, "fetch", "-q", "origin", cwd=REPO)


def tem_remoto():
    return bool(git("remote", cwd=REPO, check=False).strip())


def commits_novos():
    """Commits do GitHub que ainda não estão aqui (vazio sem remoto ou sem upstream)."""
    if not git("rev-parse", "--abbrev-ref", "@{u}", cwd=REPO, check=False).strip():
        return []
    out = git("log", "--format=%x1e%H%x1f%s%x1f%an%x1f%ct", "--name-only", "HEAD..@{u}", cwd=REPO)
    commits = []
    for bloco in out.split("\x1e")[1:]:
        cab, *arquivos = bloco.strip("\n").split("\n")
        sha, titulo, autor, data = cab.split("\x1f")
        commits.append(Commit(sha, titulo, autor, int(data), [a for a in arquivos if a]))
    return commits


def precisa_recompilar(commits):
    """Mudou o plugin em C++ ou a CLI: o pacote eclipse-git precisa ser refeito."""
    return any(a.startswith(("plugin/", "extras/", "cli/", "CMakeLists.txt", "pkg/"))
               for c in commits for a in c.arquivos)


def trazer_eclipse():
    # o makepkg reescreve o pkgver= do PKGBUILD a cada compilação: descarta antes de puxar
    git("checkout", "--", "pkg/PKGBUILD", cwd=REPO, check=False)
    try:
        git(*GH, "pull", "-q", "--ff-only", cwd=REPO)
    except Erro as e:
        raise Erro(f"o repo do Eclipse tem mudanças locais que não batem com o GitHub ({e})") from e
    atualizar_branch_dots()


def atualizar_branch_dots():
    """A CLI pega os dots da branch local eclipse-dots: anda com ela junto da origin (só fast-forward)."""
    remoto = "refs/remotes/origin/eclipse-dots"
    if not git("rev-parse", "--verify", "-q", remoto, cwd=REPO, check=False).strip():
        return
    local = git("rev-parse", "--verify", "-q", "refs/heads/eclipse-dots", cwd=REPO, check=False).strip()
    if local and subprocess.run(["git", "merge-base", "--is-ancestor", local, remoto],
                                cwd=REPO, capture_output=True).returncode != 0:
        return  # a local tem commits que a origin não tem: não mexe
    git("branch", "-f", "eclipse-dots", remoto, cwd=REPO, check=False)


def script_pacote():
    """Compila e instala o pacote eclipse-git (plugin em C++ + CLI)."""
    return (f"cd {shlex.quote(os.path.join(REPO, 'pkg'))} && makepkg -sf --noconfirm --needed && "
            "sudo pacman -U --noconfirm --ask 4 $(makepkg --packagelist)")


# -- outros projetos do Alucard ------------------------------------------------

DONO_GH = "AlucardYT"
PROJETOS = os.path.join(HOME, "Projetos")
# já têm aba própria (ou não são pra instalar)
FORA_PROJETOS = {"eclipse", "caelestia-alucard", "caelestia-shell", "dotfiles", DONO_GH}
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
        raise Erro("precisa do gh (pacote github-cli) com gh auth login")
    p = subprocess.run(
        ["gh", "api", "--paginate", "user/repos?affiliation=owner,collaborator&per_page=100",
         "--jq", f'.[] | select(.owner.login == "{DONO_GH}") '
                 '| {name, description, html_url, pushed_at}'],
        capture_output=True, text=True)
    if p.returncode != 0:
        raise Erro("não deu pra listar os projetos: " + (p.stderr.strip() or "gh api falhou")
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
        except Erro as e:
            raise Erro(f"{pr.nome} tem mudanças locais que não batem com o GitHub ({e})") from e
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
