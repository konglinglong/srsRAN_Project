#!/usr/bin/env bash
# M17 P68 self-test for archived B210 preflight/attempt-archive/stability scripts (no RF execution).
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
bash -n "$ROOT/scripts/b210_preflight.sh"
bash -n "$ROOT/scripts/archive_b210_attempt.sh"
bash -n "$ROOT/scripts/run_b210_stability.sh"

tmp="$(mktemp -d /tmp/opencode/b210_tooling_selftest.XXXXXX)"
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/results_b210_selftest_final"
echo "marker" > "$tmp/results_b210_selftest_final/status.txt"

if "$ROOT/scripts/archive_b210_attempt.sh" "$tmp/missing" busy >/dev/null 2>&1; then
  echo "archive_b210_attempt accepted missing directory" >&2
  exit 1
fi
"$ROOT/scripts/archive_b210_attempt.sh" "$tmp/results_b210_selftest_final" busy >/dev/null
archived="$(find "$tmp" -maxdepth 1 -type d -name 'results_b210_selftest_attempt*_busy' | head -n1)"
[[ -n "$archived" && -f "$archived/status.txt" ]]

# Deterministic negative preflight check: max-load 0 can never be satisfied.
if "$ROOT/scripts/b210_preflight.sh" --wait 0 --max-load 0.0 >/dev/null 2>&1; then
  echo "b210_preflight should reject max-load 0.0" >&2
  exit 1
fi
echo "B210 tooling selftest OK"
