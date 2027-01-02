#!/usr/bin/env bash
# Archive an unsuccessful or interrupted B210 stability evidence directory without deleting logs.
# Usage: scripts/archive_b210_attempt.sh <results_dir> <label>
set -euo pipefail
src="${1:?usage: archive_b210_attempt.sh <results_dir> <label>}"
label="${2:?missing attempt label}"
[[ -d "$src" ]] || { echo "missing results dir: $src" >&2; exit 1; }
base="${src%_final}"
dst="${base}_attempt$(date -u +%Y%m%dT%H%M%SZ)_${label}"
mv "$src" "$dst"
echo "[b210-archive] $src -> $dst"
