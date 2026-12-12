#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
WORKDIR="${1:-$ROOT/GhostESP-src}"
PATCH_DIR="${2:-$ROOT/patches}"

shopt -s nullglob
for patch in "$PATCH_DIR"/*.patch; do
    echo "applying $patch"
    git -C "$WORKDIR" apply --check "$patch"
    git -C "$WORKDIR" apply "$patch"
done
echo "patches applied: $(ls "$PATCH_DIR"/*.patch 2>/dev/null | wc -l)"
