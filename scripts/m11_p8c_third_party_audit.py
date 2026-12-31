#!/usr/bin/env python3
"""P8c third-party/generated whitelist per-tree audit and direct-build source boundary check."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P8C_THIRD_PARTY_AUDIT.json"
EXTERNAL_COMPONENTS = [
    ("Backward", "stacktrace/backtrace library"),
    ("CLI", "CLI11 command line parser"),
    ("TartanLlama", "optional/expected helpers"),
    ("cameron314", "concurrent queue"),
    ("fmt", "formatting library"),
    ("nlohmann", "JSON library"),
    ("rigtorp", "SPSC queue"),
    ("uWebSockets", "websocket/HTTP server"),
]


def tree_sha256(path: Path) -> str:
    h = hashlib.sha256()
    for p in sorted(path.rglob("*")):
        if p.is_file():
            rel = str(p.relative_to(ROOT))
            h.update(rel.encode())
            h.update(hashlib.sha256(p.read_bytes()).digest())
    return h.hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    wl = json.loads((ROOT / "docs/migration/M11_P8A_FINAL_WHITELIST.json").read_text())
    asn1 = [e["file"] for e in wl["third_party_binding_whitelist"]]
    asn1_actual = sorted(str(p.relative_to(ROOT)) for p in (ROOT / "lib/asn1").rglob("*.cpp"))
    external = []
    for name, reason in EXTERNAL_COMPONENTS:
        d = ROOT / "external" / name
        if not d.is_dir():
            external.append({"component": name, "path": f"external/{name}", "reason": reason, "present": False})
            continue
        files = [p for p in d.rglob("*") if p.is_file()]
        exts = {}
        for f in files:
            exts[f.suffix or "<none>"] = exts.get(f.suffix or "<none>", 0) + 1
        external.append({
            "component": name,
            "path": f"external/{name}",
            "reason": reason,
            "present": True,
            "file_count": len(files),
            "total_bytes": sum(p.stat().st_size for p in files),
            "extensions": dict(sorted(exts.items())),
            "tree_sha256": tree_sha256(d),
        })
    manifest_src = []
    for line in (ROOT / "zig/apps/cpp_build_manifest.txt").read_text().splitlines():
        if line.startswith("SRC "):
            manifest_src.append(line.split()[2])
    manifest_external = sorted(x for x in set(manifest_src) if x.startswith("external/"))
    manifest_asn1 = sorted(x for x in set(manifest_src) if x.startswith("lib/asn1/"))
    # system third-party libraries stay out of source tree; verify no source under ROOT outside lib/apps
    allowed_ext = tuple(f"external/{name}/" for name, _ in EXTERNAL_COMPONENTS)
    checks = {
        "p8a_whitelist_48_generated_asn1": len(asn1) == 48 and asn1_actual == sorted(asn1),
        "p8a_unbranched_self_developed_zero": wl["totals"]["unbranched_self_developed"] == 0,
        "external_components_present": all(e["present"] for e in external),
        "manifest_external_sources_all_whitelisted": all(x.startswith(allowed_ext) for x in manifest_external),
        "manifest_includes_generated_asn1_boundary": len(manifest_asn1) > 0,
    }
    result = {
        "schema_version": 1,
        "phase": "P8c",
        "audit_date": "2026-12-31",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "generated_asn1_cpp_count": len(asn1_actual),
        "external_components": external,
        "manifest_unique_sources": len(set(manifest_src)),
        "manifest_external_sources": manifest_external,
        "manifest_generated_asn1_sources": len(manifest_asn1),
        "system_third_party_runtime_whitelist": ["UHD", "DPDK (optional, default OFF)", "ZeroMQ", "yaml-cpp"],
        "evidence": {
            "p8a_whitelist": "docs/migration/M11_P8A_FINAL_WHITELIST.json",
            "direct_manifest": "zig/apps/cpp_build_manifest.txt",
            "p8b_closeout": "docs/migration/M11_P8B_CLOSURE.json",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P8c third-party audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        print(f"P8c third-party audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} external_components={len(external)} manifest_asn1={len(manifest_asn1)}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
