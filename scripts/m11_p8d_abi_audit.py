#!/usr/bin/env python3
"""P8d final Zig C ABI export/header consistency audit."""
from __future__ import annotations
import argparse, hashlib, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P8D_ABI_AUDIT.json"
EXPECTED_NO_HEADER = {"main"}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    exports = {}
    for p in sorted((ROOT / "zig").rglob("*.zig")):
        text = p.read_text(errors="ignore")
        for m in re.finditer(r"pub export fn (\w+)\s*\(", text):
            exports.setdefault(m.group(1), []).append(str(p.relative_to(ROOT)))
    header_decls = {}
    for p in sorted((ROOT / "include/srsran/zig").glob("*.h")):
        text = p.read_text(errors="ignore")
        names = set(re.findall(r"\b([A-Za-z0-9_]*_zig_[A-Za-z0-9_]+)\s*\(", text))
        header_decls[str(p.relative_to(ROOT))] = sorted(names)
    all_headers = set()
    for names in header_decls.values():
        all_headers.update(names)
    export_names = set(exports)
    missing_in_zig = sorted(all_headers - export_names)
    missing_in_header = sorted((export_names - all_headers) - EXPECTED_NO_HEADER)
    unexpected_no_header = sorted(export_names - all_headers)
    checks = {
        "all_header_decls_have_zig_export": len(missing_in_zig) == 0,
        "all_nonruntime_exports_have_header_decl": len(missing_in_header) == 0,
        "only_main_has_no_header": unexpected_no_header == ["main"],
        "layout_smoke_source_present": (ROOT / "zig/tests/cpp_abi_layout_smoke.cpp").exists(),
        "build_zig_present": (ROOT / "build.zig").exists(),
    }
    result = {
        "schema_version": 1,
        "phase": "P8d",
        "audit_date": "2026-12-31",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "totals": {
            "zig_pub_export_functions": len(export_names),
            "header_declared_functions": len(all_headers),
            "headers": len(header_decls),
            "expected_runtime_export_without_header": sorted(EXPECTED_NO_HEADER),
            "missing_in_zig": len(missing_in_zig),
            "missing_in_header": len(missing_in_header),
        },
        "header_counts": {k: len(v) for k, v in header_decls.items()},
        "missing_in_zig": missing_in_zig,
        "missing_in_header": missing_in_header,
        "unexpected_no_header": unexpected_no_header,
        "zig_exports_sha256": hashlib.sha256("\n".join(sorted(export_names)).encode()).hexdigest(),
        "header_decls_sha256": hashlib.sha256("\n".join(sorted(all_headers)).encode()).hexdigest(),
        "evidence": {
            "cpp_abi_layout_smoke": "zig/tests/cpp_abi_layout_smoke.cpp",
            "zig_tests": "zig/tests/*.zig",
            "c_headers": "include/srsran/zig/*.h",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P8d ABI audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        print(f"P8d ABI audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} exports={len(export_names)} headers={len(all_headers)}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} exports={len(export_names)} headers={len(all_headers)} missing_in_zig={len(missing_in_zig)} missing_in_header={len(missing_in_header)}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
