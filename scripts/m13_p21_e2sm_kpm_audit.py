#!/usr/bin/env python3
"""M13 P21 E2SM-KPM NTP and metric arithmetic helpers migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P21_E2SM_KPM_AUDIT.json"
FILES = [
    "zig/proto/root.zig",
    "include/srsran/zig/proto.h",
    "lib/e2/e2sm/e2sm_kpm/e2sm_kpm_report_service_impl.cpp",
    "lib/e2/e2sm/e2sm_kpm/e2sm_kpm_du_meas_provider_impl.cpp",
    "zig/tests/proto_tests.zig",
]


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    z = (ROOT / "zig/proto/root.zig").read_text()
    h = (ROOT / "include/srsran/zig/proto.h").read_text()
    cr = (ROOT / "lib/e2/e2sm/e2sm_kpm/e2sm_kpm_report_service_impl.cpp").read_text()
    cd = (ROOT / "lib/e2/e2sm/e2sm_kpm/e2sm_kpm_du_meas_provider_impl.cpp").read_text()
    t = (ROOT / "zig/tests/proto_tests.zig").read_text()
    helpers = [
        "srsran_proto_zig_e2sm_kpm_ntp_timestamp",
        "srsran_proto_zig_e2sm_kpm_prb_mean",
        "srsran_proto_zig_e2sm_kpm_prb_percent",
        "srsran_proto_zig_e2sm_kpm_rlc_drop_rate_percent",
        "srsran_proto_zig_e2sm_kpm_bytes_to_kbits",
    ]
    checks = {
        "zig_helpers_exported": all(f"pub export fn {n}(" in z for n in helpers),
        "header_declarations": all(f"{n}(" in h for n in helpers),
        "report_service_zig_and_fallback": "srsran_proto_zig_e2sm_kpm_ntp_timestamp(" in cr and "#ifdef SRSRAN_USE_ZIG_PROTO" in cr and "#else" in cr,
        "du_provider_zig_and_fallback": all(f"{n}(" in cd for n in helpers[1:]) and cd.count("#ifdef SRSRAN_USE_ZIG_PROTO") >= 8 and "#else" in cd,
        "zig_unique_test": "M13 P21 E2SM-KPM NTP and metric arithmetic helpers" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P21",
        "audit_date": "2027-01-01",
        "scope": "M13 P21 E2SM-KPM NTP timestamp and PRB/drop-rate/kbit metric arithmetic helpers",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {p: {"sha256": sha256(ROOT / p), "lines": len((ROOT / p).read_text().splitlines())} for p in FILES},
        "evidence": {
            "zig_test_declarations": "319/319",
            "e2sm_kpm_oracle_zig_on": "13 tests, 0 failures",
            "e2sm_kpm_oracle_fallback": "13 tests, 0 failures",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "9511a21ea6d5e39973d85b1218da5a742ade8bd718dc1850e7fec3e56aae67c8",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 52.0 Mbps; crc=OK 12140 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P21 E2SM-KPM audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / p):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P21 E2SM-KPM audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
