from pathlib import Path

from eclipse.utils.dots.packages import PackageInstaller

# O plugin do shell e a CLI vêm juntos no pacote eclipse-git (pkg/PKGBUILD do repo)
CLI_PKG_NAMES = ("eclipse-git",)
SHELL_PKG_NAMES = ("eclipse-git",)


def detect_shell_management_source(installer: PackageInstaller) -> str | None:
    """Work out how the shell should be managed.

    Priority follows the advised "install CLI, then run `eclipse install`" flow:
    1. "shell"  - shell AUR package already installed directly.
    2. "cli"    - shell isn't installed yet, but the CLI was installed via AUR;
                  install the shell from the same source.
    3. "manual" - manual-install marker present.
    4. None     - nothing detected; fall back to pkgit.
    """
    if any(installer.is_installed(name) for name in SHELL_PKG_NAMES):
        return "shell"

    if any(installer.is_installed(name) for name in CLI_PKG_NAMES):
        return "cli"

    marker = Path.home() / ".local" / "state" / "eclipse" / "shell-managed"
    if marker.exists():
        return "manual"

    return None


def shell_package_matching_cli(installer: PackageInstaller) -> str:
    """Pick the shell package variant matching whichever CLI variant is installed."""
    return SHELL_PKG_NAMES[0]
