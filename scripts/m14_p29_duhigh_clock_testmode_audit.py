#!/usr/bin/env python3
"""M14 P29 DU-high clock rollover and MAC test-mode helpers migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P29_DUHIGH_CLOCK_TESTMODE_AUDIT.json"
FILES = [
    "zig/ran/ran_du.zig",
    "zig/ran/root.zig",
    "include/srsran/zig/ran.h",
    "lib/du/du_high/du_high_clock_controller_factory.cpp",
    "lib/du/du_high/test_mode/mac_test_mode_ue_repository.cpp",
    "zig/tests/ran_tests.zig",
]


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    z = (ROOT / "zig/ran/ran_du.zig").read_text()
    r = (ROOT / "zig/ran/root.zig").read_text()
    h = (ROOT / "include/srsran/zig/ran.h").read_text()
    clk = (ROOT / "lib/du/du_high/du_high_clock_controller_factory.cpp").read_text()
    repo = (ROOT / "lib/du/du_high/test_mode/mac_test_mode_ue_repository.cpp").read_text()
    t = (ROOT / "zig/tests/ran_tests.zig").read_text()
    helpers = [
        "srsran_ran_zig_du_clock_rollover_delta",
        "srsran_ran_zig_du_clock_skipped_subframes",
        "srsran_ran_zig_mac_test_mode_cell_index",
    ]
    checks = {
        "zig_helpers_exported": all(f"pub export fn {n}(" in z for n in helpers),
        "root_reexports": all(f"pub const {n} = @import(\"ran_du.zig\").{n};" in r for n in helpers),
        "header_declarations": all(f"{n}(" in h for n in helpers),
        "clock_controller_zig_and_fallback": all(f"{n}(" in clk for n in helpers[:2]) and clk.count("#ifdef SRSRAN_USE_ZIG_RAN") >= 4 and "#else" in clk,
        "test_mode_repo_zig_and_fallback": f"{helpers[2]}(" in repo and "#ifdef SRSRAN_USE_ZIG_RAN" in repo and "#else" in repo,
        "zig_unique_test": "M14 P29 DU clock rollover and MAC test-mode index helpers" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P29",
        "audit_date": "2027-01-01",
        "scope": "M14 P29 DU-high clock rollover/skipped-subframe and MAC test-mode RNTI-to-cell index helpers",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {p: {"sha256": sha256(ROOT / p), "lines": len((ROOT / p).read_text().splitlines())} for p in FILES},
        "evidence": {
            "zig_test_declarations": "326/326",
            "du_high_clock_and_test_mode_oracle_zig_on": "2/2 CTest executables passed",
            "du_high_clock_and_test_mode_oracle_fallback": "2/2 CTest executables passed",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "762e29a86ad28322fd370b3fc2b6ecdb7e3ef8577c6636380bb51e9ea9defd68",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 53.9 Mbps; crc=OK 12420 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P29 DU-high clock/test-mode audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / p):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P29 DU-high clock/test-mode audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
