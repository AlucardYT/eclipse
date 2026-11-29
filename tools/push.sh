#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")/.."
python3 -B tools/pull-from-home.py
tools/publish-dots.sh >/dev/null
git add -A
if ! git diff --cached --quiet; then
    changed=$(git diff --cached --name-only | cut -d/ -f1-2 | sort -u | tr '\n' ' ')
    git commit -q -m "Update $(date '+%Y-%m-%d %H:%M'): ${changed% }"
    echo "commit: $(git log --oneline -1)"
fi
if git remote | grep -q .; then
    git push -q origin main eclipse-dots
    echo "pushed"
else
    echo "no remote: local commit only (git remote add origin …)"
fi
