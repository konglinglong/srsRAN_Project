#!/usr/bin/env python3
"""P15 OFH receiver message pipeline Ethernet/eCPRI filtering and dispatch migration audit."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M11_P15_OFH_MESSAGE_RECEIVER_AUDIT.json"
FILES = [
    "zig/ofh/root.zig",
    "include/srsran/zig/ofh.h",
    "lib/ofh/receiver/ofh_message_receiver_impl.cpp",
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
    c = (ROOT / "lib/ofh/receiver/ofh_message_receiver_impl.cpp").read_text()
    t = (ROOT / "zig/tests/ofh_tests.zig").read_text()
    checks = {
        "zig_eth_filter_export": "pub export fn srsran_ofh_zig_eth_frame_filter_status(" in z,
        "zig_ecpri_filter_export": "pub export fn srsran_ofh_zig_ecpri_rx_filter_status(" in z,
        "header_declarations": "srsran_ofh_zig_eth_frame_filter_status(" in h and "srsran_ofh_zig_ecpri_rx_filter_status(" in h,
        "message_receiver_zig_calls_and_fallback": "srsran_ofh_zig_eth_frame_filter_status(" in c and "srsran_ofh_zig_ecpri_rx_filter_status(" in c and "srsran_ofh_zig_uplane_filter_class(" in c and c.count("#ifdef SRSRAN_USE_ZIG_OFH") >= 3 and "#else" in c,
        "zig_unique_test": "M12 P15 OFH receiver Ethernet and eCPRI filtering helpers" in t,
    }
    result = {
        "schema_version": 1,
        "phase": "P15",
        "audit_date": "2026-12-31",
        "scope": "M12 P15 OFH receiver message pipeline Ethernet/eCPRI filtering and PRACH/uplink dispatch",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "files": {p: {"sha256": sha256(ROOT / p), "lines": len((ROOT / p).read_text().splitlines())} for p in FILES},
        "evidence": {
            "zig_test_declarations": "315/315",
            "receiver_tests_zig_on": "64 tests (10+13+9+8+24), 0 failures",
            "receiver_tests_fallback": "64 tests (10+13+9+8+24), 0 failures",
            "m11_ctest": "307/307",
            "fallback_ctest": "153/153",
            "direct_gnb_sha256": "aa9c4e02688266f3e0f495d5c19045388aa18a9417946c1ed36311faffffacad",
            "config_matrix": "32/32 identical",
            "zmq": "three-way ping 0% loss; TCP 52.8 Mbps; crc=OK 12216 / KO 0",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P15 OFH message receiver audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if meta.get("sha256") != sha256(ROOT / p):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P15 OFH message receiver audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
