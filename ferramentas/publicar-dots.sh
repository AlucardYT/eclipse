#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
git subtree split --quiet --prefix=dots -b eclipse-dots main >/dev/null
git rev-parse --short eclipse-dots
