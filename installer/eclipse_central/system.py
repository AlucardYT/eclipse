import json
import os
import shlex
import shutil
import subprocess
import tempfile
from dataclasses import dataclass

from .i18n import tr

HOME = os.path.expanduser("~")
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PACKAGES_SH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "packages.sh")


class Error(Exception):
    pass


GH = ["-c", "credential.helper=", "-c", "credential.helper=!gh auth git-credential"] \
    if shutil.which("gh") else []


def git(*args, cwd, env=None, check=True):
    p = subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True,
                       env={**os.environ, "GIT_TERMINAL_PROMPT": "0", "LC_ALL": "C", **(env or {})})
    if check and p.returncode != 0:
        raise Error((p.stderr or p.stdout).strip() or f"git {args[0]} failed")
    return p.stdout


def missing(packages):
    if not packages or not shutil.which("pacman"):
        return []
    return subprocess.run(["pacman", "-T", *packages], capture_output=True, text=True).stdout.split()


def _terminal():
    for name, args in (("foot", ["foot", "-T"]), ("kitty", ["kitty", "-T"]),
                       ("alacritty", ["alacritty", "-e", "-T"])):
        if shutil.which(name):
            return args
    return None


def in_terminal(title, script):
    term = _terminal()
    if term is None:
        raise Error(tr("No terminal found (foot, kitty or alacritty)"))
    fd, status = tempfile.mkstemp(prefix="eclipse-central-")
    os.close(fd)
    done = shlex.quote(tr("Done."))
    failed = shlex.quote(tr("Failed (exit code {code}).", code="%s") + "\n")
    close = shlex.quote(tr("Press Enter to close "))
    body = (f"{script}\nst=$?\necho $st > {shlex.quote(status)}\necho\n"
            f"if [ $st = 0 ]; then echo {done}; else printf {failed} \"$st\"; fi\n"
            f"read -rp {close} _\n")
    if term[0] == "alacritty":
        cmd = ["alacritty", "-T", title, "-e", "bash", "-c", body]
    else:
        cmd = [*term, title, "bash", "-c", body]
    subprocess.run(cmd)
    try:
        with open(status) as f:
            return int(f.read().strip())
    except (OSError, ValueError):
        return None
    finally:
        os.unlink(status)


def shell_running():
    return subprocess.run(["pgrep", "-f", "qs -c eclipse"], capture_output=True).returncode == 0


def restart_shell():
    subprocess.run(["qs", "-c", "eclipse", "kill"], capture_output=True)
    for _ in range(20):
        if not shell_running():
            break
        subprocess.run(["sleep", "0.1"])
    for _ in range(2):
        subprocess.run(["hyprctl", "dispatch", 'hl.dsp.exec_cmd("eclipse shell -d")'],
                       capture_output=True)
        subprocess.run(["sleep", "5"])
        if shell_running():
            return True
    return False


@dataclass
class Commit:
    sha: str
    title: str
    author: str
    date: int
    files: list


def fetch_eclipse():
    git(*GH, "fetch", "-q", "origin", cwd=REPO)


def has_remote():
    return bool(git("remote", cwd=REPO, check=False).strip())


def new_commits():
    if not git("rev-parse", "--abbrev-ref", "@{u}", cwd=REPO, check=False).strip():
        return []
    out = git("log", "--format=%x1e%H%x1f%s%x1f%an%x1f%ct", "--name-only", "HEAD..@{u}", cwd=REPO)
    commits = []
    for block in out.split("\x1e")[1:]:
        head, *files = block.strip("\n").split("\n")
        sha, title, author, date = head.split("\x1f")
        commits.append(Commit(sha, title, author, int(date), [f for f in files if f]))
    return commits


def needs_rebuild(commits):
    return any(f.startswith(("plugin/", "extras/", "cli/", "CMakeLists.txt", "pkg/"))
               for c in commits for f in c.files)


def pull_eclipse():
    git("checkout", "--", "pkg/PKGBUILD", cwd=REPO, check=False)
    try:
        git(*GH, "pull", "-q", "--ff-only", cwd=REPO)
    except Error as e:
        raise Error(tr("The Eclipse repo has local changes that don't match GitHub ({error})", error=e)) from e
    update_dots_branch()


def update_dots_branch():
    remote = "refs/remotes/origin/eclipse-dots"
    if not git("rev-parse", "--verify", "-q", remote, cwd=REPO, check=False).strip():
        return
    local = git("rev-parse", "--verify", "-q", "refs/heads/eclipse-dots", cwd=REPO, check=False).strip()
    if local and subprocess.run(["git", "merge-base", "--is-ancestor", local, remote],
                                cwd=REPO, capture_output=True).returncode != 0:
        return
    git("branch", "-f", "eclipse-dots", remote, cwd=REPO, check=False)


def package_script():
    return (f"cd {shlex.quote(os.path.join(REPO, 'pkg'))} && makepkg -sf --noconfirm --needed && "
            "sudo pacman -U --noconfirm --ask 4 $(makepkg --packagelist)")


GH_OWNER = "AlucardYT"
PROJECTS = os.path.join(HOME, "Projetos")
HIDDEN_PROJECTS = {"eclipse", "caelestia-alucard", "caelestia-shell", "dotfiles", GH_OWNER}
INSTALLERS = ("instalar.sh", "install.sh", "linux/install.sh")


@dataclass
class Project:
    name: str
    description: str
    url: str
    pushed: str
    path: str = ""
    cloned: bool = False
    behind: int = 0

    @property
    def installer(self):
        for rel in INSTALLERS:
            path = os.path.join(self.path, rel)
            if os.path.isfile(path):
                return path
        return None

    @property
    def packages(self):
        try:
            with open(os.path.join(self.path, "pacotes.txt")) as f:
                return [p for line in f for p in line.split("#", 1)[0].split()]
        except OSError:
            return []


def list_projects(fetch=True):
    if not shutil.which("gh"):
        raise Error(tr("Needs gh (github-cli) signed in with gh auth login"))
    p = subprocess.run(
        ["gh", "api", "--paginate", "user/repos?affiliation=owner,collaborator&per_page=100",
         "--jq", f'.[] | select(.owner.login == "{GH_OWNER}") '
                 '| {name, description, html_url, pushed_at}'],
        capture_output=True, text=True)
    if p.returncode != 0:
        raise Error(tr("Couldn't list projects: {error} (run gh auth login and accept the invites)",
                       error=p.stderr.strip() or "gh api failed"))
    projects = []
    for line in p.stdout.splitlines():
        r = json.loads(line)
        if r["name"] in HIDDEN_PROJECTS:
            continue
        pr = Project(r["name"], r.get("description") or "", r["html_url"], r.get("pushed_at") or "",
                     os.path.join(PROJECTS, r["name"]))
        pr.cloned = os.path.isdir(os.path.join(pr.path, ".git"))
        if pr.cloned:
            if fetch:
                git(*GH, "fetch", "-q", "origin", cwd=pr.path, check=False)
            n = git("rev-list", "--count", "HEAD..@{u}", cwd=pr.path, check=False).strip()
            pr.behind = int(n) if n.isdigit() else 0
        projects.append(pr)
    projects.sort(key=lambda x: x.pushed, reverse=True)
    return projects


def sync_project(pr):
    if not pr.cloned:
        os.makedirs(PROJECTS, exist_ok=True)
        git(*GH, "clone", "-q", pr.url + ".git", pr.path, cwd=PROJECTS)
        pr.cloned = True
    elif pr.behind:
        try:
            git(*GH, "pull", "-q", "--ff-only", cwd=pr.path)
        except Error as e:
            raise Error(tr("{name} has local changes that don't match GitHub ({error})",
                           name=pr.name, error=e)) from e
    pr.behind = 0


def install_project(pr):
    sync_project(pr)
    steps = []
    packages = missing(pr.packages)
    if packages:
        steps.append(" ".join(["bash", shlex.quote(PACKAGES_SH), *map(shlex.quote, packages)]))
    installer = pr.installer
    if installer:
        steps.append(f"cd {shlex.quote(os.path.dirname(installer))} && bash {shlex.quote(installer)}")
    if not steps:
        return None
    return in_terminal(tr("Installing {name}", name=pr.name), " && ".join(steps))
