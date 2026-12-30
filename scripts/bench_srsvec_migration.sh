#!/usr/bin/env bash
# Compare the Zig srsvec implementation against the original C++ build.
# Usage:
#   ./scripts/bench_srsvec_migration.sh
#   BENCH_CPU=12 BENCH_RUNS=5 ./scripts/bench_srsvec_migration.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

BENCH_CPU="${BENCH_CPU:-}"
BENCH_RUNS="${BENCH_RUNS:-5}"
MAX_RATIO="${MAX_RATIO:-1.05}"
ZIG_FAST="$ROOT/scripts/zig-fast.sh"
BENCH_SRC="$ROOT/tests/benchmarks/srsvec_migration_bench.cpp"
CPP_BUILD="$ROOT/build-zig/cmake-baseline"
ZIG_BUILD="$ROOT/build-zig/cmake-bench-zig"
ZIG_LIB="$ROOT/zig-out/lib/libsrsvec_zig.a"

mkdir -p "$ROOT/zig-out/bin" "$ROOT/build-zig"

cmake -S "$ROOT" -B "$CPP_BUILD" -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF -DENABLE_ZIG_SRSVEC=OFF >/dev/null
cmake --build "$CPP_BUILD" --target srsvec --parallel 8 >/dev/null

"$ZIG_FAST" build -Dcmake=false >/dev/null
cmake -S "$ROOT" -B "$ZIG_BUILD" -DCMAKE_BUILD_TYPE=Release -DBUILD_TESTING=OFF \
  -DENABLE_ZIG_SRSVEC=ON -DSRSRAN_ZIG_SRSVEC_LIB="$ZIG_LIB" >/dev/null
cmake --build "$ZIG_BUILD" --target srsvec --parallel 8 >/dev/null

CXX_BASE=(g++ -O3 -DNDEBUG -std=c++17 -Iinclude -Iexternal/fmt/include -Iexternal "$BENCH_SRC")
"${CXX_BASE[@]}" \
  "$CPP_BUILD/lib/srsvec/libsrsvec.a" \
  "$CPP_BUILD/lib/srslog/libsrslog.a" \
  "$CPP_BUILD/external/fmt/libfmt.a" \
  -o "$ROOT/zig-out/bin/srsvec_migration_bench_cpp"
"${CXX_BASE[@]}" \
  "$ZIG_BUILD/lib/srsvec/libsrsvec.a" \
  "$ZIG_BUILD/lib/srslog/libsrslog.a" \
  "$ZIG_BUILD/external/fmt/libfmt.a" \
  "$ZIG_LIB" \
  -o "$ROOT/zig-out/bin/srsvec_migration_bench_zig"

run_bench() {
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

run_bench "$ROOT/zig-out/bin/srsvec_migration_bench_cpp" "$ROOT/zig-out/bin/srsvec_bench_cpp.txt"
run_bench "$ROOT/zig-out/bin/srsvec_migration_bench_zig" "$ROOT/zig-out/bin/srsvec_bench_zig.txt"

python3 - "$ROOT/zig-out/bin/srsvec_bench_cpp.txt" "$ROOT/zig-out/bin/srsvec_bench_zig.txt" "$MAX_RATIO" <<'PY'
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
print(f"{'benchmark':<24} {'cpp_ns':>10} {'zig_ns':>10} {'ratio':>8} {'gate':>10}")
status = 0
for key in cpp:
    ratio = zig[key] / cpp[key]
    gate = "OK" if ratio <= limit else "REGRESSION"
    if gate != "OK":
        status = 1
    print(f"{key:<24} {cpp[key]:10.2f} {zig[key]:10.2f} {ratio:8.2f} {gate:>10}")
print(f"\nlimit: ratio <= {limit:.2f}; result: {'PASS' if status == 0 else 'FAIL'}")
sys.exit(status)
PY
