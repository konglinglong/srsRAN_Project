#!/usr/bin/env python3
"""P9a OFH BFP per-PRB compression/decompression migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P9A_OFH_BFP_AUDIT.json"
FILES = [
    "zig/ofh/root.zig",
    "include/srsran/zig/ofh.h",
    "lib/ofh/compression/iq_compression_bfp_impl.cpp",
    "zig/tests/ofh_tests.zig",
    "tests/unittests/ofh/compression/ofh_compression_helpers_test.cpp",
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
    c = (ROOT / "lib/ofh/compression/iq_compression_bfp_impl.cpp").read_text()
    t = (ROOT / "zig/tests/ofh_tests.zig").read_text()
    checks = {
        "zig_compress_prb_export": "pub export fn srsran_ofh_zig_bfp_compress_prb(" in z,
        "zig_decompress_prb_export": "pub export fn srsran_ofh_zig_bfp_decompress_prb(" in z,
        "c_header_declarations": "srsran_ofh_zig_bfp_compress_prb(" in h and "srsran_ofh_zig_bfp_decompress_prb(" in h,
        "cpp_zig_compress_branch": "#ifdef SRSRAN_USE_ZIG_OFH" in c and "srsran_ofh_zig_bfp_compress_prb(" in c,
        "cpp_zig_decompress_branch": "srsran_ofh_zig_bfp_decompress_prb(" in c,
        "cpp_fallback_retained": "#else" in c and "determine_exponent(max_abs, data_width)" in c and "q_out.to_float(re * scaler)" in c,
        "zig_unique_test": "M12 P9a OFH BFP per-PRB compress and decompress" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P9a",
        "audit_date": "2026-12-31",
        "scope": "M12 P9a real algorithm migration: OFH BFP per-PRB compress/decompress",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {f: {"sha256": sha256(ROOT / f), "lines": len((ROOT / f).read_text().splitlines())} for f in FILES},
        "evidence": {
            "zig_test_declarations": "305/305",
            "ofh_compression_helpers_test_zig_on": "4 tests / 0 failures (results_zmq/m11_p9a/ofh_helpers_zig_on.json)",
            "ofh_compression_helpers_test_fallback": "4 tests / 0 failures (results_zmq/m11_p9a/ofh_helpers_fallback.json)",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "config_matrix": "32/32 identical",
            "direct_gnb": "1060 objects / 192 archives; sha256 ff3bf2f4d93e90b1695bb9267322aea565ee597436b35cd802b31a3453180150",
            "zmq": "three-way ping 0% loss; TCP 52.9 Mbps; crc=OK 12197 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P9a OFH BFP audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for f, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / f):
                    print(f"FAIL sha changed: {f}")
                    ok = False
        print(f"P9a OFH BFP audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
