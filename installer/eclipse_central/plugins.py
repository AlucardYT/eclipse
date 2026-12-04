import json
import os
import shlex
import shutil
import subprocess
import time
import tomllib
from dataclasses import dataclass, field

from .i18n import tr
from .system import HOME, PACKAGES_SH, REPO, missing

PLUGINS = os.path.join(REPO, "plugins")
STATE = os.path.join(HOME, ".local/state/eclipse/instalado.json")
FEATURES_JSON = os.path.join(HOME, ".config/eclipse/features.json")
SHELL_LINK = os.path.join(HOME, ".config/quickshell/eclipse")
BACKUP = os.path.join(HOME, ".cache/eclipse")
DOTS_MANIFEST = os.path.join(REPO, "dots/manifest.toml")
MIGRATE = os.path.join(REPO, "tools/migrate-from-caelestia.sh")
INSTALL_PACKAGE = ("(cd pkg && makepkg -sf --noconfirm --needed && "
                   "sudo pacman -U --noconfirm --ask 4 $(makepkg --packagelist))")

SHELL, SYSTEM = "shell", "sistema"
NEW, KEPT, REPLACED = "new", "kept", "replaced"

FIELDS = {
    "nome": "name", "descricao": "description", "tipo": "kind", "padrao": "default",
    "obrigatorio": "required", "deps": "deps", "pacotes": "packages", "servicos": "services",
    "home": "home", "etc": "etc", "shell": "shell", "preservar": "keep", "extra": "extra",
}


class PluginError(Exception):
    pass


@dataclass
class Plugin:
    id: str
    name: str
    description: str
    kind: str = SYSTEM
    default: bool = True
    required: bool = False
    deps: list = field(default_factory=list)
    packages: list = field(default_factory=list)
    services: list = field(default_factory=list)
    home: list = field(default_factory=list)
    etc: list = field(default_factory=list)
    shell: list = field(default_factory=list)
    keep: list = field(default_factory=list)
    extra: str = ""

    @property
    def dir(self):
        return os.path.join(PLUGINS, self.id)

    @property
    def post(self):
        path = os.path.join(self.dir, "pos.sh")
        return path if os.path.isfile(path) else None


def all_plugins():
    found = {}
    for pid in os.listdir(PLUGINS):
        path = os.path.join(PLUGINS, pid, "plugin.json")
        if os.path.isfile(path):
            with open(path) as f:
                data = json.load(f)
            found[pid] = Plugin(id=pid, **{FIELDS[k]: v for k, v in data.items()})
    order = sorted(found.values(), key=lambda p: (not p.required, p.kind != SHELL, p.name.lower()))
    return {p.id: p for p in order}


def resolve(ids, plugins=None):
    plugins = plugins or all_plugins()
    seen, order = set(), []

    def visit(pid, chain=()):
        if pid in seen:
            return
        if pid not in plugins:
            raise PluginError(tr("Unknown plugin: {id}", id=pid))
        if pid in chain:
            raise PluginError(tr("Circular dependency: {chain}", chain=" → ".join((*chain, pid))))
        for dep in plugins[pid].deps:
            visit(dep, (*chain, pid))
        seen.add(pid)
        order.append(pid)

    for p in plugins.values():
        if p.required:
            visit(p.id)
    for pid in ids:
        visit(pid)
    return [plugins[pid] for pid in order]


def validate():
    plugins = all_plugins()
    errors = []
    for p in plugins.values():
        try:
            resolve([p.id], plugins)
        except PluginError as e:
            errors.append(f"{p.id}: {e}")
        if p.kind not in (SHELL, SYSTEM):
            errors.append(f"{p.id}: kind {p.kind!r}")
        for rel in p.home:
            if not os.path.lexists(os.path.join(p.dir, "home", rel)):
                errors.append(f"{p.id}: missing home/{rel}")
        for rel in p.etc:
            if not os.path.exists(os.path.join(p.dir, "etc", rel)):
                errors.append(f"{p.id}: missing etc/{rel}")
        for rel in p.keep:
            if not any(rel == h or rel.startswith(h + "/") for h in p.home):
                errors.append(f"{p.id}: kept path {rel} is not in home")
        if p.kind == SHELL and not p.shell:
            errors.append(f"{p.id}: shell plugin without a key")
    return errors


def _read_json(path, default):
    try:
        with open(path) as f:
            return json.load(f)
    except (OSError, ValueError):
        return default


def _write_json(path, data):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + ".tmp"
    with open(tmp, "w") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
        f.write("\n")
    os.replace(tmp, path)


def installed():
    state = _read_json(STATE, None)
    return None if state is None else set(state.get("plugins", []))


def disabled():
    return {k for k, v in _read_json(FEATURES_JSON, {}).items() if v is False}


def save_disabled(keys):
    state = _read_json(FEATURES_JSON, {})
    for key in {k for p in all_plugins().values() for k in p.shell}:
        if key in keys:
            state[key] = False
        elif state.get(key) is False:
            del state[key]
    _write_json(FEATURES_JSON, state)


def save_state(ids):
    state = _read_json(STATE, {})
    state.update(plugins=sorted(ids), repo=REPO, atualizado=int(time.time()))
    _write_json(STATE, state)


def set_shell_enabled(plugin, enabled):
    current = disabled()
    current = (current - set(plugin.shell)) if enabled else (current | set(plugin.shell))
    save_disabled(current)


@dataclass
class DotsComponent:
    id: str
    default: bool
    packages: list


def dots_components():
    with open(DOTS_MANIFEST, "rb") as f:
        data = tomllib.load(f)
    return [DotsComponent(c["name"], c.get("default", False), c.get("packages", []))
            for c in data.get("components", [])]


def installed_dots():
    state = _read_json(os.path.join(HOME, ".local/state/eclipse/dots-state.json"), None)
    return None if state is None else state.get("enabled_components", [])


@dataclass
class Plan:
    plugins: list
    files: list
    etc: list
    packages: list
    services: list
    post: list
    disabled: list
    build_package: bool
    migrate: bool
    dots: list = None
    dots_off: list = None


def _files(p):
    for rel in p.home:
        src = os.path.join(p.dir, "home", rel)
        if os.path.isdir(src) and not os.path.islink(src):
            for root, _dirs, names in os.walk(src):
                for n in names:
                    yield os.path.relpath(os.path.join(root, n), os.path.join(p.dir, "home"))
        else:
            yield rel


def _kept(p, rel):
    return any(rel == x or rel.startswith(x + "/") for x in p.keep)


def migration_pending():
    old = os.path.join(HOME, ".config/caelestia")
    return os.path.isdir(old) and not os.path.islink(old) \
        and not os.path.exists(os.path.join(HOME, ".config/eclipse"))


def package_installed():
    return shutil.which("pacman") is not None and \
        subprocess.run(["pacman", "-Q", "eclipse-git"], capture_output=True).returncode == 0


_MIGRATED = (".config/eclipse/", ".local/state/eclipse/", ".cache/eclipse/", ".local/share/eclipse/")


def _exists(rel, migrate):
    if os.path.lexists(os.path.join(HOME, rel)):
        return True
    if migrate and rel.startswith(_MIGRATED):
        return os.path.lexists(os.path.join(HOME, rel.replace("/eclipse/", "/caelestia/", 1)))
    return False


def plan(ids, dots=None):
    chosen = resolve(ids)
    migrate = migration_pending()
    files = []
    for p in chosen:
        for rel in _files(p):
            status = NEW if not _exists(rel, migrate) else KEPT if _kept(p, rel) else REPLACED
            files.append((rel, status))
    chosen_ids = {p.id for p in chosen}
    off = sorted(k for p in all_plugins().values() if p.kind == SHELL and p.id not in chosen_ids
                 for k in p.shell)
    dots_off = None
    if dots is not None:
        dots_off = [c.id for c in dots_components() if c.id not in dots]
    return Plan(
        plugins=chosen,
        files=files,
        etc=[(p, rel) for p in chosen for rel in p.etc],
        packages=missing(sorted({x for p in chosen for x in p.packages})),
        services=[s for p in chosen for s in p.services],
        post=[p for p in chosen if p.post],
        disabled=off,
        build_package=not package_installed(),
        migrate=migrate,
        dots=dots,
        dots_off=dots_off,
    )


def package_deps():
    out = subprocess.run(["bash", "-c", 'source PKGBUILD; echo "${depends[@]} ${makedepends[@]}"'],
                         cwd=os.path.join(REPO, "pkg"), capture_output=True, text=True).stdout
    return out.split()


def script(pl):
    q = shlex.quote
    py = f"PYTHONPATH={q(os.path.join(REPO, 'installer'))} python3 -m eclipse_central"
    lines = ["set -e", f"cd {q(REPO)}"]

    def step(title):
        lines.append(("step", title))

    if pl.migrate:
        step(tr("Saving a package to go back to Caelestia"))
        lines.append(f"bash {q(MIGRATE)} --prepare")
    if pl.build_package:
        step(tr("eclipse-git package (shell plugin and CLI)"))
        lines.append(f"bash {q(PACKAGES_SH)} base-devel {' '.join(map(q, package_deps()))}")
        lines.append(INSTALL_PACKAGE)
    if pl.migrate:
        step(tr("Bringing over the Caelestia install"))
        lines.append(f"bash {q(MIGRATE)}")
    if pl.packages:
        step(tr("Plugin packages"))
        lines.append(f"bash {q(PACKAGES_SH)} {' '.join(map(q, pl.packages))}")
    step(tr("Plugin files"))
    lines.append(f"{py} copy {' '.join(q(p.id) for p in pl.plugins)}")
    for p, rel in pl.etc:
        lines.append(f"sudo install -Dm{'755' if os.access(os.path.join(p.dir, 'etc', rel), os.X_OK) else '644'} "
                     f"{q(os.path.join(p.dir, 'etc', rel))} {q('/etc/' + rel)}")
    if pl.dots is not None:
        step(tr("System config (Hyprland, fish, foot…)"))
        args = ["eclipse", "install", "--noconfirm"]
        if pl.dots:
            args += ["--enable-components", ",".join(pl.dots)]
        if pl.dots_off:
            args += ["--disable-components", ",".join(pl.dots_off)]
        lines.append(" ".join(map(q, args)))
    for p in pl.post:
        step(tr("{name}: extra steps", name=p.name))
        lines.append(f"bash {q(p.post)}")
    if pl.services:
        step(tr("Services"))
        lines.append("systemctl --user daemon-reload")
        lines.append(f"systemctl --user enable --now {' '.join(map(q, pl.services))}")
    lines.append(f"{py} state {' '.join(q(p.id) for p in pl.plugins)}")
    if pl.migrate:
        step(tr("Starting Eclipse"))
        lines.append("hyprctl reload >/dev/null 2>&1 || true")
        lines.append("setsid -f eclipse shell -d >/dev/null 2>&1 || true")
    total = sum(1 for x in lines if isinstance(x, tuple))
    out, n = [], 0
    for x in lines:
        if isinstance(x, tuple):
            n += 1
            out.append(f"printf '\\n\\033[1;35m[%s/%s]\\033[0;1m %s\\033[0m\\n' {n} {total} {q(x[1])}")
        else:
            out.append(x)
    out.append(f"printf '\\n\\033[1;32m%s\\033[0m\\n' {q(tr('All set.'))}")
    return "\n".join(out) + "\n"


def is_text(path):
    with open(path, "rb") as f:
        head = f.read(8192)
    if b"\0" in head:
        return False
    try:
        with open(path, "rb") as f:
            f.read().decode()
        return True
    except UnicodeDecodeError:
        return False


def copy(ids, log=print):
    backup = os.path.join(BACKUP, time.strftime("backup-%Y%m%d-%H%M%S"))
    backed_up = False
    for p in resolve(ids):
        for rel in _files(p):
            src = os.path.join(p.dir, "home", rel)
            dest = os.path.join(HOME, rel)
            if os.path.lexists(dest):
                if _kept(p, rel):
                    continue
                os.makedirs(os.path.dirname(os.path.join(backup, rel)), exist_ok=True)
                shutil.move(dest, os.path.join(backup, rel))
                backed_up = True
            os.makedirs(os.path.dirname(dest), exist_ok=True)
            if os.path.islink(src):
                os.symlink(os.readlink(src), dest)
                continue
            shutil.copy2(src, dest)
            if is_text(dest):
                with open(dest) as f:
                    content = f.read()
                if "@HOME@" in content:
                    with open(dest, "w") as f:
                        f.write(content.replace("@HOME@", HOME))
        log(f"   {p.name}")
    link_shell_config(backup, log)
    if backed_up:
        log("   " + tr("Replaced files are in {path}", path=backup))


def link_shell_config(backup, log=print):
    target = os.path.join(REPO, "shell")
    if os.path.islink(SHELL_LINK) and os.path.realpath(SHELL_LINK) == os.path.realpath(target):
        return
    if os.path.lexists(SHELL_LINK):
        os.makedirs(backup, exist_ok=True)
        shutil.move(SHELL_LINK, os.path.join(backup, "quickshell-eclipse"))
    os.makedirs(os.path.dirname(SHELL_LINK), exist_ok=True)
    os.symlink(target, SHELL_LINK)
    log(f"   shell: {SHELL_LINK} → {target}")


def finish(ids):
    chosen = {p.id for p in resolve(ids)}
    save_state(chosen)
    save_disabled({k for p in all_plugins().values() if p.kind == SHELL and p.id not in chosen
                   for k in p.shell})


def uninstall(plugin):
    if plugin.required:
        raise PluginError(tr("{name} is required", name=plugin.name))
    if plugin.shell:
        set_shell_enabled(plugin, False)
    if plugin.services:
        subprocess.run(["systemctl", "--user", "disable", "--now", *plugin.services], capture_output=True)
    save_state((installed() or set()) - {plugin.id})
