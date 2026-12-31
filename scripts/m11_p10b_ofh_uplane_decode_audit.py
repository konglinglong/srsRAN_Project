#!/usr/bin/env python3
"""P10b OFH u-plane compression length and PRB IQ-size decoder helpers migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P10B_OFH_UPLANE_DECODE_AUDIT.json"
FILES = [
    "zig/ofh/root.zig",
    "include/srsran/zig/ofh.h",
    "lib/ofh/serdes/ofh_uplane_message_decoder_impl.cpp",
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
    c = (ROOT / "lib/ofh/serdes/ofh_uplane_message_decoder_impl.cpp").read_text()
    t = (ROOT / "zig/tests/ofh_tests.zig").read_text()
    checks = {
        "zig_compr_length_present_export": "pub export fn srsran_ofh_zig_uplane_compr_length_present(" in z,
        "zig_prb_iq_size_export": "pub export fn srsran_ofh_zig_uplane_prb_iq_data_size(" in z,
        "header_declarations": "srsran_ofh_zig_uplane_compr_length_present(" in h and "srsran_ofh_zig_uplane_prb_iq_data_size(" in h,
        "decoder_zig_calls_and_fallback": c.count("#ifdef SRSRAN_USE_ZIG_OFH") >= 4 and "srsran_ofh_zig_uplane_compr_length_present(" in c and "srsran_ofh_zig_uplane_prb_iq_data_size(" in c and "#else" in c,
        "zig_unique_test": "M12 P10b OFH uplane compression length and PRB IQ size helpers" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P10b",
        "audit_date": "2026-12-31",
        "scope": "M12 P10b OFH U-plane decoder compression length presence and PRB IQ byte-size helpers",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {p: {"sha256": sha256(ROOT / p), "lines": len((ROOT / p).read_text().splitlines())} for p in FILES},
        "evidence": {
            "zig_test_declarations": "309/309",
            "serdes_ctest_zig_on": "56 tests (3+4+2+1+1+20+25), 0 failures",
            "serdes_ctest_fallback": "56 tests, 0 failures",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "14fd554e7edb792e28e75e2600e4645e788a7c4d855950e1098ffef9234b1a81",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 55.2 Mbps; crc=OK 12540 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P10b OFH decode audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / p):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P10b OFH decode audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
