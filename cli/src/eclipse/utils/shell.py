from pathlib import Path

from eclipse.utils.dots.packages import PackageInstaller

CLI_PKG_NAMES = ("eclipse-git",)
SHELL_PKG_NAMES = ("eclipse-git",)


def detect_shell_management_source(installer: PackageInstaller) -> str | None:
    if any(installer.is_installed(name) for name in SHELL_PKG_NAMES):
        return "shell"

    if any(installer.is_installed(name) for name in CLI_PKG_NAMES):
        return "cli"

    marker = Path.home() / ".local" / "state" / "eclipse" / "shell-managed"
    if marker.exists():
        return "manual"

    return None


def shell_package_matching_cli(installer: PackageInstaller) -> str:
    return SHELL_PKG_NAMES[0]
