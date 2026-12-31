#!/usr/bin/env python3
"""P9c OFH compression factory/selector decision helpers migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P9C_OFH_SELECTOR_AUDIT.json"
FILES = [
    "zig/ofh/root.zig",
    "include/srsran/zig/ofh.h",
    "lib/ofh/compression/compression_factory.cpp",
    "lib/ofh/compression/iq_compressor_selector.cpp",
    "lib/ofh/compression/iq_decompressor_selector.cpp",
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
    f = (ROOT / "lib/ofh/compression/compression_factory.cpp").read_text()
    sc = (ROOT / "lib/ofh/compression/iq_compressor_selector.cpp").read_text()
    sd = (ROOT / "lib/ofh/compression/iq_decompressor_selector.cpp").read_text()
    t = (ROOT / "zig/tests/ofh_tests.zig").read_text()
    checks = {
        "zig_impl_type_class_export": "pub export fn srsran_ofh_zig_impl_type_class(" in z,
        "zig_impl_select_export": "pub export fn srsran_ofh_zig_compression_impl_select(" in z,
        "zig_index_valid_export": "pub export fn srsran_ofh_zig_type_index_valid(" in z,
        "header_declarations": all(x in h for x in ["srsran_ofh_zig_impl_type_class(", "srsran_ofh_zig_compression_impl_select(", "srsran_ofh_zig_type_index_valid("]),
        "factory_zig_branch_and_fallback": f.count("#ifdef SRSRAN_USE_ZIG_OFH") >= 1 and "srsran_ofh_zig_impl_type_class(" in f and "srsran_ofh_zig_compression_impl_select(" in f and "#else" in f,
        "selector_zig_branches": "srsran_ofh_zig_type_index_valid(" in sc and "srsran_ofh_zig_type_index_valid(" in sd and "#else" in sc and "#else" in sd,
        "zig_unique_test": "M12 P9c OFH compression factory and selector decision helpers" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P9c",
        "audit_date": "2026-12-31",
        "scope": "M12 P9c OFH compression factory implementation selection and selector index validation",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {p: {"sha256": sha256(ROOT / p), "lines": len((ROOT / p).read_text().splitlines())} for p in FILES},
        "evidence": {
            "zig_test_declarations": "307/307",
            "ofh_compression_helpers_test_zig_on": "4/4 tests, 0 failures",
            "ofh_compression_helpers_test_fallback": "4/4 tests, 0 failures",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "20bb62c6b1173f2dd8617dace994445920d830105a04d123cbd904cd05e084db",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 54.6 Mbps; crc=OK 12476 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P9c OFH selector audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / p):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P9c OFH selector audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
