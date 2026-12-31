#!/usr/bin/env python3
"""P8b final M11 closeout: validate frozen whitelist, final gate logs and B210 stability evidence."""
from __future__ import annotations
import argparse, hashlib, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRS = ROOT.parent
EVID = SRS / "results_zmq" / "m11_p7"
B210 = SRS / "results_b210_m11_stability_p6"
OUT = ROOT / "docs/migration/M11_P8B_CLOSURE.json"
EXPECTED_SHA = "7324fba6b12b3024bd1eb115ef15b14cc9c782db8a3770d70f20bda0b0986f04"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    checks = {}
    wl = json.loads((ROOT / "docs/migration/M11_P8A_FINAL_WHITELIST.json").read_text())
    totals = wl["totals"]
    checks["whitelist_totals"] = (
        totals["total_cpp_lib_apps"] == 1143
        and totals["zig_migrated_with_fallback"] == 1095
        and totals["third_party_binding_whitelist"] == 48
        and totals["unbranched_self_developed"] == 0
        and totals["migrated_without_zig_calls"] == 0
    )
    p7 = json.loads((ROOT / "docs/migration/M11_P7_AUDIT.json").read_text())
    checks["p7_audit_totals"] = len(p7["migrated_files"]) == 1095 and len(p7["thin_adapters"]) == 0 and len(p7["third_party_binding_whitelist"]) == 48
    checks["zig_build_test_196"] = "196/196" in (EVID / "zig_build_test.log").read_text(errors="ignore")
    checks["m11_ctest_307"] = "307/307" in (EVID / "m11_ctest.log").read_text(errors="ignore")
    checks["psup_6"] = "6/6" in (EVID / "psup.log").read_text(errors="ignore")
    checks["fallback_153"] = "153/153" in (EVID / "fallback_ctest.log").read_text(errors="ignore")
    checks["config_matrix_32"] = "PARSE_EXIT_MATCH 32/32 SAME_OUT_NORM 32/32" in (EVID / "config_matrix.txt").read_text(errors="ignore")
    zmq_crc = (EVID / "zmq" / "gnb_pusch_crc_summary.txt").read_text(errors="ignore") if (EVID / "zmq" / "gnb_pusch_crc_summary.txt").exists() else ""
    checks["zmq_crc"] = "crc=OK" in zmq_crc and "crc=KO 0" in zmq_crc
    bin_path = ROOT / "build/apps/gnb/gnb"
    bin_sha = hashlib.sha256(bin_path.read_bytes()).hexdigest() if bin_path.exists() else ""
    checks["binary_sha"] = bin_sha == EXPECTED_SHA
    st_path = B210 / "stability_summary.txt"
    st = st_path.read_text(errors="ignore") if st_path.exists() else ""
    checks["b210_32min"] = (
        "stability_seconds=1920" in st
        and "rf_failures=0" in st
        and bool(re.search(r"ue_to_gw_stability: .*0% packet loss", st))
        and bool(re.search(r"host_to_ue_stability: .*0% packet loss", st))
        and bool(re.search(r"ue_to_gw_final: .*0% packet loss", st))
        and bool(re.search(r"host_to_ue_final: .*0% packet loss", st))
    )
    status = (B210 / "stability_status.log").read_text(errors="ignore") if (B210 / "stability_status.log").exists() else ""
    checks["b210_zero_rf_failures"] = bool(status) and "rf_failures=0" in status and "gnb_alive=1" in status and "ue_alive=1" in status
    psu = (B210 / "ue_summary.log").read_text(errors="ignore") if (B210 / "ue_summary.log").exists() else ""
    checks["b210_pdu_session"] = "PDU Session Establishment successful" in psu and "RRC NR reconfiguration successful" in psu
    result = {
        "schema_version": 1,
        "phase": "P8b",
        "audit_date": "2026-12-31",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "totals": totals,
        "binary_sha256": bin_sha,
        "b210_stability_summary": st.strip().splitlines(),
        "evidence": {
            "p7_p8a": "results_zmq/m11_p7/",
            "b210": "results_b210_m11_stability_p6/",
            "p7_audit": "docs/migration/M11_P7_AUDIT.json",
            "p8a_whitelist": "docs/migration/M11_P8A_FINAL_WHITELIST.json",
        },
    }
    if args.verify:
        if not args.out.exists():
            print("P8b closeout verify: FAIL (missing output)")
            return 1
        saved = json.loads(args.out.read_text())
        ok = (
            saved.get("status") == "completed"
            and saved.get("binary_sha256") == EXPECTED_SHA
            and all(saved.get("checks", {}).values())
            and len(saved.get("checks", {})) == 12
        )
        print(f"P8b closeout verify: {'OK' if ok else 'FAIL'} checks={len(saved.get('checks', {}))} passed={sum(bool(v) for v in saved.get('checks', {}).values())}")
        return 0 if ok else 1
    args.out.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {args.out}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
