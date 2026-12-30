#!/usr/bin/env bash
# Compare the Zig srsvec implementation against the original C++ build on
# non-native x86_64 targets (AVX2/Haswell and baseline SSE2).
#
# Usage:
#   ./scripts/bench_srsvec_migration_arch.sh
#   BENCH_CPU=12 BENCH_RUNS=5 ./scripts/bench_srsvec_migration_arch.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

BENCH_CPU="${BENCH_CPU:-}"
BENCH_RUNS="${BENCH_RUNS:-5}"
MAX_RATIO="${MAX_RATIO:-1.05}"
ZIG_FAST="$ROOT/scripts/zig-fast.sh"
BENCH_SRC="$ROOT/tests/benchmarks/srsvec_migration_bench.cpp"

mkdir -p "$ROOT/zig-out/bin" "$ROOT/build-zig"

run_benchmark() {
  local bin="$1"
  local out="$2"
  : > "$out"
  for _ in $(seq 1 "$BENCH_RUNS"); do
    if [[ -n "$BENCH_CPU" ]] && command -v taskset >/dev/null 2>&1; then
      taskset -c "$BENCH_CPU" "$bin" >> "$out"
    else
      "$bin" >> "$out"
    fi
  done
}

compare() {
  local mode="$1"
  python3 - "$ROOT/zig-out/bin/bench_${mode}_cpp.txt" "$ROOT/zig-out/bin/bench_${mode}_zig.txt" "$MAX_RATIO" <<'PY'
import sys

def mins(path):
    result = {}
    with open(path) as f:
        for line in f:
            parts = line.split()
            if len(parts) == 2:
                result[parts[0]] = min(result.get(parts[0], float("inf")), float(parts[1]))
    return result

cpp = mins(sys.argv[1])
zig = mins(sys.argv[2])
limit = float(sys.argv[3])
print(f"=== {sys.argv[1].split('bench_')[1].split('_cpp')[0]} ===")
print(f"{'benchmark':<24} {'cpp_ns':>10} {'zig_ns':>10} {'ratio':>8} {'gate':>10}")
status = 0
for key in cpp:
    ratio = zig[key] / cpp[key]
    gate = "OK" if ratio <= limit else "REGRESSION"
    if gate != "OK":
        status = 1
    print(f"{key:<24} {cpp[key]:10.2f} {zig[key]:10.2f} {ratio:8.2f} {gate:>10}")
sys.exit(status)
PY
}

run_mode() {
  local mode="$1"
  local march="$2"
  local cpu="$3"
  local zig_prefix="$ROOT/zig-out/bench-${mode}-zig-lib"
  local cpp_build="$ROOT/build-zig/cmake-bench-${mode}-cpp"
  local zig_build="$ROOT/build-zig/cmake-bench-${mode}-zig"

  "$ZIG_FAST" build -Dtarget=x86_64-linux-gnu -Dcpu="$cpu" -Dcmake=false --prefix "$zig_prefix" >/dev/null
  cmake -S "$ROOT" -B "$cpp_build" -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF \
    -DENABLE_ZIG_SRSVEC=OFF -DMARCH="$march" -DMTUNE=generic >/dev/null 2>&1
  cmake --build "$cpp_build" --target srsvec --parallel 8 >/dev/null 2>&1
  cmake -S "$ROOT" -B "$zig_build" -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF \
    -DENABLE_ZIG_SRSVEC=ON -DSRSRAN_ZIG_SRSVEC_LIB="$zig_prefix/lib/libsrsvec_zig.a" \
    -DMARCH="$march" -DMTUNE=generic >/dev/null 2>&1
  cmake --build "$zig_build" --target srsvec --parallel 8 >/dev/null 2>&1

  local cxx=(-O3 -DNDEBUG -std=c++17 -Iinclude -Iexternal/fmt/include -Iexternal "$BENCH_SRC")
  g++ "${cxx[@]}" \
    "$cpp_build/lib/srsvec/libsrsvec.a" \
    "$cpp_build/lib/srslog/libsrslog.a" \
    "$cpp_build/external/fmt/libfmt.a" \
    -o "$ROOT/zig-out/bin/bench_${mode}_cpp"
  g++ "${cxx[@]}" \
    "$zig_build/lib/srsvec/libsrsvec.a" \
    "$zig_build/lib/srslog/libsrslog.a" \
    "$zig_build/external/fmt/libfmt.a" \
    "$zig_prefix/lib/libsrsvec_zig.a" \
    -o "$ROOT/zig-out/bin/bench_${mode}_zig"

  run_benchmark "$ROOT/zig-out/bin/bench_${mode}_cpp" "$ROOT/zig-out/bin/bench_${mode}_cpp.txt"
  run_benchmark "$ROOT/zig-out/bin/bench_${mode}_zig" "$ROOT/zig-out/bin/bench_${mode}_zig.txt"
  compare "$mode"
}

run_mode avx2 haswell haswell
run_mode generic x86-64 baseline
