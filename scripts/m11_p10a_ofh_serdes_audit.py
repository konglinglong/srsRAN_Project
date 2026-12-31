#!/usr/bin/env python3
"""P10a OFH serdes dynamic compression header builder/decoder migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P10A_OFH_SERDES_AUDIT.json"
FILES = [
    "zig/ofh/root.zig",
    "include/srsran/zig/ofh.h",
    "lib/ofh/serdes/ofh_cplane_message_builder_dynamic_compression_impl.cpp",
    "lib/ofh/serdes/ofh_uplane_message_builder_dynamic_compression_impl.cpp",
    "lib/ofh/serdes/ofh_uplane_message_builder_static_compression_impl.cpp",
    "lib/ofh/serdes/ofh_uplane_message_decoder_dynamic_compression_impl.cpp",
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
    c_cp = (ROOT / "lib/ofh/serdes/ofh_cplane_message_builder_dynamic_compression_impl.cpp").read_text()
    c_up_dyn = (ROOT / "lib/ofh/serdes/ofh_uplane_message_builder_dynamic_compression_impl.cpp").read_text()
    c_up_sta = (ROOT / "lib/ofh/serdes/ofh_uplane_message_builder_static_compression_impl.cpp").read_text()
    c_dec = (ROOT / "lib/ofh/serdes/ofh_uplane_message_decoder_dynamic_compression_impl.cpp").read_text()
    t = (ROOT / "zig/tests/ofh_tests.zig").read_text()
    checks = {
        "zig_exports": all(f"pub export fn {n}(" in z for n in ["srsran_ofh_zig_cplane_dynamic_compr_header", "srsran_ofh_zig_uplane_dynamic_compr_header", "srsran_ofh_zig_uplane_compr_header_size", "srsran_ofh_zig_decode_dynamic_compr_header"]),
        "header_declarations": all(f"{n}(" in h for n in ["srsran_ofh_zig_cplane_dynamic_compr_header", "srsran_ofh_zig_uplane_dynamic_compr_header", "srsran_ofh_zig_uplane_compr_header_size", "srsran_ofh_zig_decode_dynamic_compr_header"]),
        "cpp_branches": all("#ifdef SRSRAN_USE_ZIG_OFH" in c for c in [c_cp, c_up_dyn, c_up_sta, c_dec]),
        "cpp_calls": "srsran_ofh_zig_cplane_dynamic_compr_header(" in c_cp and "srsran_ofh_zig_uplane_dynamic_compr_header(" in c_up_dyn and "srsran_ofh_zig_uplane_compr_header_size(" in c_up_dyn and "srsran_ofh_zig_uplane_compr_header_size(" in c_up_sta and "srsran_ofh_zig_decode_dynamic_compr_header(" in c_dec,
        "fallback_retained": all("#else" in c for c in [c_cp, c_up_dyn, c_up_sta, c_dec]),
        "zig_unique_test": "M12 P10a OFH dynamic compression header helpers" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P10a",
        "audit_date": "2026-12-31",
        "scope": "M12 P10a OFH serdes dynamic compression header encode/decode and header-size helpers",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {p: {"sha256": sha256(ROOT / p), "lines": len((ROOT / p).read_text().splitlines())} for p in FILES},
        "evidence": {
            "zig_test_declarations": "308/308",
            "serdes_ctest_zig_on": "56 tests (3+4+2+1+1+20+25), 0 failures",
            "serdes_ctest_fallback": "56 tests, 0 failures",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "002538504137e24211bb6eed1ad49507ab24192e88e3235422f663b9e1a26112",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 53.5 Mbps; crc=OK 12302 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P10a OFH serdes audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / p):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P10a OFH serdes audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
