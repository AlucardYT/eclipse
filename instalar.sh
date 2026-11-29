#!/usr/bin/env bash
set -e
echo ":: Installer packages"
sudo pacman -S --needed --noconfirm git github-cli python-gobject libadwaita foot

repo="$HOME/Projetos/eclipse"
here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd || true)"
if [ -n "$here" ] && [ -f "$here/installer/eclipse_central/__init__.py" ]; then
    repo="$here"
elif [ ! -d "$repo/.git" ]; then
    mkdir -p "$(dirname "$repo")"
    echo ":: Downloading Eclipse"
    if ! GIT_TERMINAL_PROMPT=0 git clone "${ECLIPSE_REPO:-https://github.com/AlucardYT/eclipse.git}" "$repo"; then
        echo ":: Repo isn't public: signing in with gh"
        gh auth status >/dev/null 2>&1 || gh auth login
        gh repo clone AlucardYT/eclipse "$repo"
    fi
    git -C "$repo" branch -q eclipse-dots origin/eclipse-dots 2>/dev/null || true
fi
PYTHONPATH="$repo/installer" exec python3 -m eclipse_central
