#!/usr/bin/env bash
# M17 P66 host preflight for B210 stability runs.
# Usage: scripts/b210_preflight.sh [--wait SECONDS] [--max-load LOAD]
set -euo pipefail
wait_seconds=0
max_load="2.0"
while [[ $# -gt 0 ]]; do
  case "$1" in
    --wait) wait_seconds="${2:?missing seconds}"; shift 2 ;;
    --max-load) max_load="${2:?missing load}"; shift 2 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
deadline=$(( $(date +%s) + wait_seconds ))
while true; do
  zig_n=$(pgrep -x zig | wc -l)
  cc_n=$(pgrep -x cc1plus | wc -l)
  load=$(awk '{print $1}' /proc/loadavg)
  if [[ "$zig_n" -eq 0 && "$cc_n" -eq 0 ]] && awk -v l="$load" -v m="$max_load" 'BEGIN{exit !(l < m)}'; then
    echo "[b210-preflight] idle: zig=0 cc1plus=0 load1=$load (< $max_load)"
    exit 0
  fi
  echo "[b210-preflight] busy: zig=$zig_n cc1plus=$cc_n load1=$load (need 0/0 and < $max_load)"
  if [[ $(date +%s) -ge "$deadline" ]]; then
    exit 1
  fi
  sleep 5
done
