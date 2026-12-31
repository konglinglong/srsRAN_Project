#!/usr/bin/env python3
"""Validate the P6 final gate evidence bundle and print a summary."""
from __future__ import annotations
import argparse, json, re, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
EVID = ROOT.parent / "results_zmq" / "m11_p6"
B210 = ROOT.parent / "results_b210_m11_stability_p6"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    args = ap.parse_args()
    checks = {
        "fast_debug": (EVID / "m11_fast_debug.log").exists(),
        "fast_releasesafe": (EVID / "m11_fast_releasesafe.log").exists(),
        "zig_build_test_196": "196/196" in (EVID / "zig_build_test.log").read_text(errors="ignore") if (EVID / "zig_build_test.log").exists() else False,
        "m11_ctest_307": "307/307" in (EVID / "m11_ctest.log").read_text(errors="ignore") if (EVID / "m11_ctest.log").exists() else False,
        "psup_6": "6/6" in (EVID / "psup.log").read_text(errors="ignore") if (EVID / "psup.log").exists() else False,
        "fallback_ctest_153": "153/153" in (EVID / "fallback_ctest.log").read_text(errors="ignore") if (EVID / "fallback_ctest.log").exists() else False,
        "config_matrix_32": "PARSE_EXIT_MATCH 32/32 SAME_OUT_NORM 32/32" in (EVID / "config_matrix.txt").read_text(errors="ignore") if (EVID / "config_matrix.txt").exists() else False,
        "zmq_dir": (EVID / "zmq").is_dir(),
    }
    b210_summary = None
    if B210.exists():
        st = (B210 / "stability_summary.txt").read_text(errors="ignore") if (B210 / "stability_summary.txt").exists() else ""
        requires = [
            "stability_seconds=1920",
            "rf_failures=0",
            "ue_to_gw_stability:",
            "host_to_ue_stability:",
        ]
        ok = all(r in st for r in requires) and "0% packet loss" in st
        checks["b210_32min"] = ok
        b210_summary = st.strip().splitlines()[:8]
    else:
        checks["b210_32min"] = False
    print(json.dumps({"checks": checks, "b210_summary": b210_summary}, indent=2))
    return 0 if all(checks.values()) else 1


if __name__ == "__main__":
    sys.exit(main())
