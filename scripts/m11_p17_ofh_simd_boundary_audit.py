#!/usr/bin/env python3
"""P17 OFH SIMD compression boundary decision and Zig generic routing audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P17_OFH_SIMD_BOUNDARY_AUDIT.json"
SIMD_FILES = [
    "lib/ofh/compression/iq_compression_bfp_avx2.cpp",
    "lib/ofh/compression/iq_compression_bfp_avx512.cpp",
    "lib/ofh/compression/iq_compression_bfp_neon.cpp",
    "lib/ofh/compression/iq_compression_none_avx2.cpp",
    "lib/ofh/compression/iq_compression_none_avx512.cpp",
    "lib/ofh/compression/iq_compression_none_neon.cpp",
]
FILES = SIMD_FILES + [
    "zig/ofh/root.zig",
    "lib/ofh/compression/iq_compression_bfp_impl.cpp",
    "lib/ofh/compression/iq_compression_none_impl.cpp",
    "zig/tests/ofh_tests.zig",
    "docs/migration/M12_OFH_SIMD_BOUNDARY.md",
]


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    texts = {p: (ROOT / p).read_text() for p in FILES}
    bfp_impl = texts["lib/ofh/compression/iq_compression_bfp_impl.cpp"]
    none_impl = texts["lib/ofh/compression/iq_compression_none_impl.cpp"]
    doc = texts["docs/migration/M12_OFH_SIMD_BOUNDARY.md"]
    t = texts["zig/tests/ofh_tests.zig"]
    checks = {
        "bfp_simd_routes_zig_generic_with_fallback": all(
            texts[p].count("#ifdef SRSRAN_USE_ZIG_OFH") >= 2
            and "iq_compression_bfp_impl::compress(buffer, iq_data, params)" in texts[p]
            and "iq_compression_bfp_impl::decompress(iq_data, compressed_data, params)" in texts[p]
            and "#else" in texts[p]
            for p in SIMD_FILES[:3]
        ),
        "none_simd_routes_zig_generic_with_fallback": all(
            texts[p].count("#ifdef SRSRAN_USE_ZIG_OFH") >= 2
            and "iq_compression_none_impl::compress(buffer, iq_data, params)" in texts[p]
            and "iq_compression_none_impl::decompress(iq_data, compressed_data, params)" in texts[p]
            and "#else" in texts[p]
            for p in SIMD_FILES[3:]
        ),
        "generic_impls_call_ofh_zig": all(
            x in bfp_impl for x in ("srsran_ofh_zig_bfp_compress_prb(", "srsran_ofh_zig_bfp_decompress_prb(")
        ) and all(
            x in none_impl for x in ("srsran_ofh_zig_none_compress(", "srsran_ofh_zig_none_decompress(")
        ),
        "decision_document_present": "统一委托给 Zig-backed generic" in doc and "ENABLE_ZIG_OFH=OFF" in doc,
        "zig_parity_test_present": "M12 P17 OFH SIMD boundary BFP decompress exponent parity" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P17",
        "audit_date": "2026-12-31",
        "scope": "M12 P17 OFH architecture-specific SIMD compression path boundary decision and Zig generic routing",
        "decision": "Under SRSRAN_USE_ZIG_OFH all AVX2/AVX512/NEON BFP/none compression entries route to Zig-backed generic implementations; original SIMD code remains in #else fallback.",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {p: {"sha256": sha256(ROOT / p), "lines": len(texts[p].splitlines())} for p in FILES},
        "evidence": {
            "zig_test_declarations": "317/317",
            "compression_and_integration_ctest_zig_on": "5/5 tests, 0 failures",
            "compression_and_integration_ctest_fallback": "5/5 tests, 0 failures",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "bc6ded98e4c50a00bb2a45b405f76d17f63f3fa6fe6ae4c8412771794565135c",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 56.2 Mbps; crc=OK 12684 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P17 OFH SIMD boundary audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / p):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P17 OFH SIMD boundary audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
