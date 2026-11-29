import subprocess
import sys

from . import plugins, system
from .i18n import tr

USAGE = """usage: python3 -m eclipse_central [command]

    (none)            open the window
    list              plugins and what each one does
    validate          check the plugin.json files
    plan [ids…]       what would be installed (no ids = defaults)
    script [ids…]     the script the install runs
    install [ids…]    install (--here: in this terminal)
    copy ids…         copy the plugin files (used by the script)
    state ids…        save the install state (used by the script)
"""

ALIASES = {
    "listar": "list", "validar": "validate", "plano": "plan", "instalar": "install",
    "copiar": "copy", "estado": "state",
}


def _ids(args):
    ids = [a for a in args if not a.startswith("--")]
    if not ids:
        ids = [p.id for p in plugins.all_plugins().values() if p.default]
    return ids


def _print_plan(pl):
    print(tr("Plugins: {list}", list=", ".join(p.name for p in pl.plugins)))
    if pl.build_package:
        print(tr("Builds and installs the eclipse-git package (asks for sudo)"))
    if pl.migrate:
        print(tr("Brings over the Caelestia install (~/.config/caelestia → ~/.config/eclipse)"))
    for rel, status in pl.files:
        print(f"  [{tr(status)}] ~/{rel}")
    for _p, rel in pl.etc:
        print(f"  [sudo] /etc/{rel}")
    if pl.packages:
        print(tr("Packages: {list}", list=" ".join(pl.packages)))
    if pl.services:
        print(tr("Services: {list}", list=" ".join(pl.services)))
    for p in pl.post:
        print(tr("Extra steps: {name}", name=p.name) + (f" — {p.extra}" if p.extra else ""))
    if pl.disabled:
        print(tr("Shell plugins turned off: {list}", list=", ".join(pl.disabled)))


def main(argv):
    args = argv[1:]
    if not args or args[0].startswith("--"):
        from .ui import main as ui_main
        return ui_main(argv)
    cmd, rest = ALIASES.get(args[0], args[0]), args[1:]
    if cmd == "list":
        for p in plugins.all_plugins().values():
            tag = tr("required") if p.required else tr("default") if p.default else tr("optional")
            print(f"{p.id:15} {p.kind:8} {tag:12} {p.name} — {p.description}")
        return 0
    if cmd == "validate":
        errors = plugins.validate()
        for e in errors:
            print(e)
        print(tr("{plugins} plugins, {errors} problem(s)", plugins=len(plugins.all_plugins()), errors=len(errors)))
        return 1 if errors else 0
    if cmd == "plan":
        _print_plan(plugins.plan(_ids(rest)))
        return 0
    if cmd == "script":
        sys.stdout.write(plugins.script(plugins.plan(_ids(rest))))
        return 0
    if cmd == "install":
        run = plugins.script(plugins.plan(_ids(rest)))
        if "--here" in rest or "--aqui" in rest:
            return subprocess.run(["bash", "-c", run]).returncode
        status = system.in_terminal(tr("Installing Eclipse"), run)
        return 1 if status is None else status
    if cmd == "copy":
        plugins.copy(rest)
        return 0
    if cmd == "state":
        plugins.finish(rest)
        return 0
    print(USAGE)
    return 2
