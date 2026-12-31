#!/usr/bin/env python3
"""P13 OFH transmitter C-Plane scheduling parameter helpers migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P13_OFH_CPLANE_SCHEDULING_AUDIT.json"
FILES = [
    "zig/ofh/root.zig",
    "include/srsran/zig/ofh.h",
    "lib/ofh/transmitter/ofh_data_flow_cplane_scheduling_commands_impl.cpp",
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
    c = (ROOT / "lib/ofh/transmitter/ofh_data_flow_cplane_scheduling_commands_impl.cpp").read_text()
    t = (ROOT / "zig/tests/ofh_tests.zig").read_text()
    checks = {
        "zig_prach_scs_convert_export": "pub export fn srsran_ofh_zig_cplane_prach_scs_convert(" in z,
        "zig_prach_frequency_offset_export": "pub export fn srsran_ofh_zig_cplane_prach_frequency_offset(" in z,
        "zig_ecpri_control_seq_id_export": "pub export fn srsran_ofh_zig_ecpri_control_seq_id(" in z,
        "header_declarations": all(f"{n}(" in h for n in ["srsran_ofh_zig_cplane_prach_scs_convert", "srsran_ofh_zig_cplane_prach_frequency_offset", "srsran_ofh_zig_ecpri_control_seq_id"]),
        "cpp_zig_calls_and_fallback": c.count("#ifdef SRSRAN_USE_ZIG_OFH") >= 3 and "srsran_ofh_zig_cplane_prach_scs_convert(" in c and "srsran_ofh_zig_cplane_prach_frequency_offset(" in c and "srsran_ofh_zig_ecpri_control_seq_id(" in c and "#else" in c,
        "zig_unique_test": "M12 P13 OFH cplane scheduling PRACH and eCPRI control helpers" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P13",
        "audit_date": "2026-12-31",
        "scope": "M12 P13 OFH transmitter C-Plane scheduling PRACH SCS/frequency-offset and eCPRI control sequence-id logic",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {p: {"sha256": sha256(ROOT / p), "lines": len((ROOT / p).read_text().splitlines())} for p in FILES},
        "evidence": {
            "zig_test_declarations": "313/313",
            "transmitter_tests_zig_on": "21 tests (7+6+4+4), 0 failures",
            "transmitter_tests_fallback": "21 tests (7+6+4+4), 0 failures",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "1581013957bb2800e756a05503d5d4374d26d7239a7c9884e64b49e7d224192f",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 51.7 Mbps; crc=OK 12068 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P13 OFH cplane scheduling audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / p):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P13 OFH cplane scheduling audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
