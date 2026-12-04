import argparse
import sys

from eclipse.subcommands import (
    clipboard,
    emoji,
    install,
    record,
    resizer,
    scheme,
    screenshot,
    search,
    shell,
    toggle,
    update,
    wallpaper,
)
from eclipse.utils.dots.manifest import Manifest
from eclipse.utils.dots.packages import AUR_HELPERS
from eclipse.utils.dots.source import DotsSource
from eclipse.utils.io import warn
from eclipse.utils.paths import wallpapers_dir
from eclipse.utils.scheme import get_scheme_names, scheme_variants
from eclipse.utils.wallpaper import get_wallpaper


def add_seed_args(p: argparse.ArgumentParser) -> None:
    p.add_argument("-p", "--primary", required=True, metavar="HEX", help="the primary colour")
    p.add_argument("-s", "--secondary", metavar="HEX", help="the secondary colour")
    p.add_argument("-t", "--tertiary", metavar="HEX", help="the tertiary colour")
    p.add_argument("-b", "--neutral", metavar="HEX", help="the background tint")


def parse_args() -> tuple[argparse.ArgumentParser, argparse.Namespace]:
    parser = argparse.ArgumentParser(prog="eclipse", description="Main control script for the Eclipse dotfiles")
    parser.add_argument("-v", "--version", action="store_true", help="print the current version")

    command_parser = parser.add_subparsers(
        title="subcommands", description="valid subcommands", metavar="COMMAND", help="the subcommand to run"
    )

    shell_parser = command_parser.add_parser("shell", help="start or message the shell")
    shell_parser.set_defaults(cls=shell.Command)
    shell_parser.add_argument("message", nargs="*", help="a message to send to the shell")
    shell_parser.add_argument("-d", "--daemon", action="store_true", help="start the shell detached")
    shell_parser.add_argument("-r", "--restart", action="store_true", help="kill and restart the shell")
    shell_parser.add_argument("-s", "--show", action="store_true", help="print all shell IPC commands")
    shell_parser.add_argument("-l", "--log", action="store_true", help="print the shell log")
    shell_parser.add_argument("-k", "--kill", action="store_true", help="kill the shell")
    shell_parser.add_argument("--log-rules", metavar="RULES", help="log rules to apply")

    toggle_parser = command_parser.add_parser("toggle", help="toggle a special workspace")
    toggle_parser.set_defaults(cls=toggle.Command)
    toggle_parser.add_argument("workspace", help="the workspace to toggle")

    scheme_parser = command_parser.add_parser("scheme", help="manage the colour scheme")
    scheme_command_parser = scheme_parser.add_subparsers(title="subcommands")

    list_parser = scheme_command_parser.add_parser("list", help="list available schemes")
    list_parser.set_defaults(cls=scheme.List)
    list_parser.add_argument("-n", "--names", action="store_true", help="list scheme names")
    list_parser.add_argument("-f", "--flavours", action="store_true", help="list scheme flavours")
    list_parser.add_argument("-m", "--modes", action="store_true", help="list scheme modes")
    list_parser.add_argument("-v", "--variants", action="store_true", help="list scheme variants")

    get_parser = scheme_command_parser.add_parser("get", help="get scheme properties")
    get_parser.set_defaults(cls=scheme.Get)
    get_parser.add_argument("-n", "--name", action="store_true", help="print the current scheme name")
    get_parser.add_argument("-f", "--flavour", action="store_true", help="print the current scheme flavour")
    get_parser.add_argument("-m", "--mode", action="store_true", help="print the current scheme mode")
    get_parser.add_argument("-v", "--variant", action="store_true", help="print the current scheme variant")

    set_parser = scheme_command_parser.add_parser("set", help="set the current scheme")
    set_parser.set_defaults(cls=scheme.Set)
    set_parser.add_argument("--notify", action="store_true", help="send a notification on error")
    set_parser.add_argument("-r", "--random", action="store_true", help="switch to a random scheme")
    set_parser.add_argument("-n", "--name", choices=get_scheme_names(), help="the name of the scheme to switch to")
    set_parser.add_argument("-f", "--flavour", help="the flavour to switch to")
    set_parser.add_argument("-m", "--mode", choices=["dark", "light"], help="the mode to switch to")
    set_parser.add_argument("-v", "--variant", choices=scheme_variants, help="the variant to switch to")

    save_parser = scheme_command_parser.add_parser("save", help="create or update a custom palette")
    save_parser.set_defaults(cls=scheme.Save)
    save_parser.add_argument("title", help="the palette name")
    save_parser.add_argument("--id", help="the palette to overwrite")
    save_parser.add_argument("-a", "--apply", action="store_true", help="switch to the palette")
    save_parser.add_argument("--no-tint", action="store_true", help="keep the wallpaper untinted")
    add_seed_args(save_parser)

    remove_parser = scheme_command_parser.add_parser("remove", help="delete a custom palette")
    remove_parser.set_defaults(cls=scheme.Remove)
    remove_parser.add_argument("id", help="the palette to delete")

    palettes_parser = scheme_command_parser.add_parser("palettes", help="list custom palettes as JSON")
    palettes_parser.set_defaults(cls=scheme.Palettes)

    preview_parser = scheme_command_parser.add_parser("preview", help="print the colours a palette would produce")
    preview_parser.set_defaults(cls=scheme.Preview)
    add_seed_args(preview_parser)

    search_parser = command_parser.add_parser("search", help="search using a screen region")
    search_parser.set_defaults(cls=search.Command)

    screenshot_parser = command_parser.add_parser("screenshot", help="take a screenshot")
    screenshot_parser.set_defaults(cls=screenshot.Command)
    screenshot_parser.add_argument("-r", "--region", nargs="?", const="slurp", help="take a screenshot of a region")
    screenshot_parser.add_argument(
        "-f", "--freeze", action="store_true", help="freeze the screen while selecting a region"
    )
    screenshot_parser.add_argument(
        "-c", "--copy", "--clipboard", action="store_true", help="copy screenshot to clipboard without opening an app"
    )
    screenshot_parser.add_argument(
        "-s", "--save", action="store_true", help="save screenshot to disk without opening an app"
    )
    screenshot_parser.add_argument(
        "-e", "--edit", "--open", action="store_true", help="open screenshot in editor application"
    )
    screenshot_parser.add_argument(
        "-n", "--notify", action="store_true", help="show notification with open/save actions"
    )
    screenshot_parser.add_argument(
        "-a", "--app", metavar="APP", help="application command/template to open screenshot with"
    )
    screenshot_parser.add_argument(
        "--action",
        choices=["edit", "open", "save", "copy", "clipboard", "notify"],
        help="action to perform on screenshot",
    )
    screenshot_parser.add_argument("-F", "--file", help="path to an existing screenshot image to process")

    record_parser = command_parser.add_parser("record", help="start a screen recording")
    record_parser.set_defaults(cls=record.Command)
    record_parser.add_argument("-r", "--region", nargs="?", const="slurp", help="record a region")
    record_parser.add_argument("-s", "--sound", action="store_true", help="record audio")
    record_parser.add_argument("-p", "--pause", action="store_true", help="pause/resume the recording")
    record_parser.add_argument("-c", "--clipboard", action="store_true", help="copy recording path to clipboard")
    record_parser.add_argument(
        "-f", "--fps", type=int, help="the recording frame rate (defaults to the monitor's refresh rate)"
    )

    clipboard_parser = command_parser.add_parser("clipboard", help="open clipboard history")
    clipboard_parser.set_defaults(cls=clipboard.Command)
    clipboard_parser.add_argument("-d", "--delete", action="store_true", help="delete from clipboard history")

    emoji_parser = command_parser.add_parser("emoji", help="emoji/glyph utilities")
    emoji_parser.set_defaults(cls=emoji.Command)
    emoji_parser.add_argument("-p", "--print", action="store_true", help="print the emoji/glyph list")
    emoji_parser.add_argument("-f", "--fetch", action="store_true", help="fetch emoji/glyph data from remote")

    wallpaper_parser = command_parser.add_parser("wallpaper", help="manage the wallpaper")
    wallpaper_parser.set_defaults(cls=wallpaper.Command)
    wallpaper_parser.add_argument(
        "-p", "--print", nargs="?", const=get_wallpaper(), metavar="PATH", help="print the scheme for a wallpaper"
    )
    wallpaper_parser.add_argument(
        "-r", "--random", nargs="?", const=wallpapers_dir, metavar="DIR", help="switch to a random wallpaper"
    )
    wallpaper_parser.add_argument("-f", "--file", help="the path to the wallpaper to switch to")
    wallpaper_parser.add_argument("-n", "--no-filter", action="store_true", help="do not filter by size")
    wallpaper_parser.add_argument(
        "-t",
        "--threshold",
        default=0.8,
        help="the minimum percentage of the largest monitor size the image must be greater than to be selected",
    )
    wallpaper_parser.add_argument(
        "-N",
        "--no-smart",
        action="store_true",
        help="do not automatically change the scheme mode based on wallpaper colour",
    )
    wallpaper_parser.add_argument(
        "--extract-thumbs",
        action="store_true",
        help="extract thumbnails for all videos in wallpapers directory",
    )

    resizer_parser = command_parser.add_parser("resizer", help="window resizer daemon")
    resizer_parser.set_defaults(cls=resizer.Command)
    resizer_parser.add_argument("-d", "--daemon", action="store_true", help="start the resizer daemon")
    resizer_parser.add_argument(
        "pattern",
        nargs="?",
        help="pattern to match against windows ('active' for current window only, 'pip' for quick pip mode)",
    )
    resizer_parser.add_argument(
        "match_type",
        nargs="?",
        metavar="match_type",
        choices=["titleContains", "titleExact", "titleRegex", "initialTitle"],
        help="type of pattern matching (titleContains,titleExact,titleRegex,initialTitle)",
    )
    resizer_parser.add_argument("width", nargs="?", help="width to resize to")
    resizer_parser.add_argument("height", nargs="?", help="height to resize to")
    resizer_parser.add_argument("actions", nargs="?", help="comma-separated actions to apply (float,center,pip)")

    install_parser = command_parser.add_parser(
        "install",
        help="install the Eclipse dotfiles",
        formatter_class=argparse.RawDescriptionHelpFormatter,
    )
    install_parser.set_defaults(cls=install.Command)
    install_parser.add_argument("--aur-helper", choices=AUR_HELPERS, help="the AUR helper to use")
    install_parser.add_argument(
        "--enable-components", metavar="LIST", help="comma-separated list of components to enable"
    )
    install_parser.add_argument(
        "--disable-components", metavar="LIST", help="comma-separated list of components to disable"
    )
    install_parser.add_argument("--noconfirm", action="store_true", help="use defaults for all prompts")
    _set_install_epilog(install_parser)

    update_parser = command_parser.add_parser("update", help="update the Eclipse dotfiles")
    update_parser.set_defaults(cls=update.Command)
    update_parser.add_argument("--aur-helper", choices=AUR_HELPERS, help="the AUR helper to use")
    update_parser.add_argument("--noconfirm", action="store_true", help="use defaults for all prompts")

    return parser, parser.parse_args()


def _set_install_epilog(install_parser: argparse.ArgumentParser) -> None:
    if len(sys.argv) > 1 and sys.argv[1] == "install":
        manifest = _load_install_manifest()
        if manifest is not None and manifest.components:
            install_parser.epilog = _components_epilog(manifest)


def _load_install_manifest() -> Manifest | None:
    source = DotsSource()
    try:
        source.ensure()
        return source.manifest_at(source.remote_ref)
    except Exception as e:
        warn(f"failed to load manifest from dots repo ({e})\n", prefix=False)
        return None


def _components_epilog(manifest: Manifest) -> str:
    def e(*v: int) -> str:
        return f"\033[{';'.join(str(c) for c in v)}m"

    def b(c: int) -> str:
        return e(1, c)

    reset = e(0)

    width = max(len(name) for name in manifest.components)
    lines = [f"{b(34)}available components (for --enable-components / --disable-components):{reset}"]
    for name, comp in manifest.components.items():
        lines.append(f"  {b(32)}{name:<{width}}{reset}\t{'(default)' if comp.default else '(off)'}")
    return "\n".join(lines)
