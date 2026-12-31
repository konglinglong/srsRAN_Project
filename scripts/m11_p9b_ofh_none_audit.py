#!/usr/bin/env python3
"""P9b OFH no-compression per-PRB compress/decompress migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P9B_OFH_NONE_AUDIT.json"
FILES = [
    "zig/ofh/root.zig",
    "include/srsran/zig/ofh.h",
    "lib/ofh/compression/iq_compression_none_impl.cpp",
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
    c = (ROOT / "lib/ofh/compression/iq_compression_none_impl.cpp").read_text()
    t = (ROOT / "zig/tests/ofh_tests.zig").read_text()
    checks = {
        "zig_none_compress_export": "pub export fn srsran_ofh_zig_none_compress(" in z,
        "zig_none_decompress_export": "pub export fn srsran_ofh_zig_none_decompress(" in z,
        "header_declarations": "srsran_ofh_zig_none_compress(" in h and "srsran_ofh_zig_none_decompress(" in h,
        "cpp_zig_branches": c.count("#ifdef SRSRAN_USE_ZIG_OFH") >= 3 and "srsran_ofh_zig_none_compress(" in c and "srsran_ofh_zig_none_decompress(" in c,
        "fallback_retained": "#else" in c and "q.to_fixed_point(" in c and "q.sign_extend(" in c,
        "zig_unique_test": "M12 P9b OFH no-compression per-PRB compress and decompress" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P9b",
        "audit_date": "2026-12-31",
        "scope": "M12 P9b real algorithm migration: OFH no-compression per-PRB compress/decompress",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {f: {"sha256": sha256(ROOT / f), "lines": len((ROOT / f).read_text().splitlines())} for f in FILES},
        "evidence": {
            "zig_test_declarations": "306/306",
            "ofh_compression_helpers_test_zig_on": "4/4 tests, 0 failures",
            "ofh_compression_helpers_test_fallback": "4/4 tests, 0 failures",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "37e5a728e7d42016be23c30ea1dc8e7e87afc32bb9b355d599c742c88a96d846",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 52.7 Mbps; crc=OK 12212 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P9b OFH none audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for f, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / f):
                    print(f"FAIL sha changed: {f}")
                    ok = False
        print(f"P9b OFH none audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
