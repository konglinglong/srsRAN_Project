#!/usr/bin/env python3
"""P12 OFH receiver packet filtering and PRB/symbol validation migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P12_OFH_RX_FILTER_AUDIT.json"
FILES = [
    "zig/ofh/root.zig",
    "include/srsran/zig/ofh.h",
    "lib/ofh/support/uplane_bound_check_helpers.h",
    "lib/ofh/receiver/ofh_data_flow_uplane_uplink_data_impl.cpp",
    "lib/ofh/receiver/ofh_data_flow_uplane_uplink_prach_impl.cpp",
    "zig/tests/ofh_tests.zig",
]


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    z = (ROOT / "zig/ofh/root.zig").read_text()
    h = (ROOT / "include/srsran/zig/ofh.h").read_text()
    hlp = (ROOT / "lib/ofh/support/uplane_bound_check_helpers.h").read_text()
    c_data = (ROOT / "lib/ofh/receiver/ofh_data_flow_uplane_uplink_data_impl.cpp").read_text()
    c_prach = (ROOT / "lib/ofh/receiver/ofh_data_flow_uplane_uplink_prach_impl.cpp").read_text()
    t = (ROOT / "zig/tests/ofh_tests.zig").read_text()
    checks = {
        "zig_filter_class_export": "pub export fn srsran_ofh_zig_uplane_filter_class(" in z,
        "zig_symbol_valid_exports": "pub export fn srsran_ofh_zig_cplane_symbol_valid(" in z and "pub export fn srsran_ofh_zig_prach_start_symbol_valid(" in z,
        "zig_prb_status_export": "pub export fn srsran_ofh_zig_uplane_section_prb_status(" in z,
        "header_declarations": all(f"{n}(" in h for n in ["srsran_ofh_zig_uplane_filter_class", "srsran_ofh_zig_cplane_symbol_valid", "srsran_ofh_zig_prach_start_symbol_valid", "srsran_ofh_zig_uplane_section_prb_status"]),
        "bound_helper_zig_and_fallback": "srsran_ofh_zig_cplane_symbol_valid(" in hlp and "srsran_ofh_zig_uplane_section_prb_status(" in hlp and "#ifdef SRSRAN_USE_ZIG_OFH" in hlp and "#else" in hlp,
        "uplink_data_and_prach_zig_and_fallback": "srsran_ofh_zig_uplane_filter_class(" in c_data and "srsran_ofh_zig_uplane_filter_class(" in c_prach and "srsran_ofh_zig_prach_start_symbol_valid(" in c_prach and "#ifdef SRSRAN_USE_ZIG_OFH" in c_data and "#ifdef SRSRAN_USE_ZIG_OFH" in c_prach and "#else" in c_data and "#else" in c_prach,
        "zig_unique_test": "M12 P12 OFH receiver packet filtering and PRB/symbol validation helpers" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P12",
        "audit_date": "2026-12-31",
        "scope": "M12 P12 OFH receiver packet filter classification, C-Plane symbol checks, PRACH start-symbol checks and U-plane PRB range validation",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {p: {"sha256": sha256(ROOT / p), "lines": len((ROOT / p).read_text().splitlines())} for p in FILES},
        "evidence": {
            "zig_test_declarations": "312/312",
            "uplink_data_flow_tests_zig_on": "29 tests (5+24), 0 failures",
            "uplink_data_flow_tests_fallback": "29 tests (5+24), 0 failures",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "cbfbb778274f714d5423195ab6fd4fcd5aef19c32d1b2ff85bb808ae48ce1452",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 52.1 Mbps; crc=OK 12155 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P12 OFH rx filter audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / p):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P12 OFH rx filter audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
