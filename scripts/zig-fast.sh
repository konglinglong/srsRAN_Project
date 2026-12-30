#!/usr/bin/env bash
# Run Zig with per-user caches on tmpfs to avoid slow XFS metadata operations on this host.
#
# Usage:
#   ./scripts/zig-fast.sh build test-fast
#   ./scripts/zig-fast.sh build test
#   ./scripts/zig-fast.sh build gnb
set -euo pipefail

if [[ -d /dev/shm && -w /dev/shm ]]; then
  export ZIG_LOCAL_CACHE_DIR="${ZIG_LOCAL_CACHE_DIR:-/dev/shm/srsran-zig-cache}"
  export ZIG_GLOBAL_CACHE_DIR="${ZIG_GLOBAL_CACHE_DIR:-/dev/shm/srsran-zig-global}"
  mkdir -p "$ZIG_LOCAL_CACHE_DIR" "$ZIG_GLOBAL_CACHE_DIR"
fi

exec zig "$@"
