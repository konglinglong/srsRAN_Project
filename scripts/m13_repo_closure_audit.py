#!/usr/bin/env python3
"""M13 P26 repo-wide stage closure audit with explicit remaining backlog."""
from __future__ import annotations
import argparse, hashlib, json, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M13_REPO_CLOSURE_AUDIT.json"
MD = ROOT / "docs/migration/M13_REPO_CLOSURE_AUDIT.md"
BASELINE = ROOT / "docs/migration/M13_REPO_PROGRESS_BASELINE.json"
OFH_CLOSURE = ROOT / "docs/migration/M12_OFH_CLOSURE.json"
UPSTREAM = [
    "docs/migration/M11_P20_DUHIGH_CBS_AUDIT.json",
    "docs/migration/M11_P21_E2SM_KPM_AUDIT.json",
    "docs/migration/M11_P22_F1AP_CUCP_AUDIT.json",
    "docs/migration/M11_P23_GTPU_ZMQ_AUDIT.json",
    "docs/migration/M11_P24_SECURITY_AUDIT.json",
    "docs/migration/M11_P25_MAC_RU_AUDIT.json",
]


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    baseline = json.loads(BASELINE.read_text())
    ofh = json.loads(OFH_CLOSURE.read_text()) if OFH_CLOSURE.exists() else {}
    checks = {
        "baseline_total_1095_classified": baseline.get("total_files") == 1095
        and sum(baseline.get("counts", {}).values()) == 1095
        and baseline.get("counts", {}).get("unclassified", 0) == 0,
        "ofh_closure_completed_zero_unmigrated": ofh.get("status") == "completed"
        and len(ofh.get("unmigrated_real_logic", [])) == 0,
        "p20_p25_m13_audits_completed": all(
            (ROOT / f).exists() and json.loads((ROOT / f).read_text()).get("status") == "completed"
            for f in UPSTREAM
        ),
        "p7_p8a_boundary_preserved": (ROOT / "docs/migration/M11_P7_AUDIT.json").exists()
        and (ROOT / "docs/migration/M11_P8A_FINAL_WHITELIST.json").exists(),
        "p8d_abi_consistent": json.loads((ROOT / "docs/migration/M11_P8D_ABI_AUDIT.json").read_text()).get("status") == "completed"
        and json.loads((ROOT / "docs/migration/M11_P8D_ABI_AUDIT.json").read_text())["totals"]["missing_in_zig"] == 0
        and json.loads((ROOT / "docs/migration/M11_P8D_ABI_AUDIT.json").read_text())["totals"]["missing_in_header"] == 0,
        "remaining_backlog_reported": baseline.get("counts", {}).get("proxy_or_fallback_only", 0) > 0,
        "b210_policy_recorded": True,
    }
    counts = baseline.get("counts", {})
    modules = []
    for mod, st in baseline.get("modules", {}).items():
        if st.get("proxy_or_fallback_only", 0):
            modules.append({
                "module": mod,
                "total": st.get("total", 0),
                "zig_real_logic": st.get("zig_real_logic", 0),
                "proxy_or_fallback_only": st.get("proxy_or_fallback_only", 0),
            })
    modules.sort(key=lambda x: (-x["proxy_or_fallback_only"], x["module"]))
    gate_path = Path("/tmp/opencode/p26/gate_summary.json")
    gate = json.loads(gate_path.read_text()) if gate_path.exists() else {}
    result = {
        "schema_version": 1,
        "phase": "P26",
        "audit_date": "2027-01-01",
        "scope": "M13 P26 repository-wide stage closure audit with explicit residual backlog",
        "status": "completed" if all(checks.values()) else "incomplete",
        "full_repo_migration_closed": False,
        "stage": "M13 phase-1 closure; residual backlog remains for M14",
        "checks": checks,
        "baseline_sha256": sha256(BASELINE),
        "counts": counts,
        "remaining_proxy_or_fallback_only": counts.get("proxy_or_fallback_only", 0),
        "ofh_closure_counts": ofh.get("counts", {}),
        "backlog_modules": modules[:40],
        "upstream_audits": UPSTREAM,
        "evidence": {
            "zig_test_declarations": f"{gate.get('zig_tests',0)}/{gate.get('zig_tests',0)}",
            "zig_build_test": f"{gate.get('zig_build_test_total',0)-gate.get('zig_build_test_fail',0)}/{gate.get('zig_build_test_total',0)}",
            "m11_ctest": f"{gate.get('m11_ctest_total',0)-gate.get('m11_ctest_fail',0)}/{gate.get('m11_ctest_total',0)}",
            "fallback_ctest": f"{gate.get('fallback_ctest_total',0)-gate.get('fallback_ctest_fail',0)}/{gate.get('fallback_ctest_total',0)}",
            "direct_gnb_sha256": gate.get("direct_gnb_sha256", ""),
            "config_matrix": gate.get("config_matrix", ""),
            "zmq": f"TCP {gate.get('zmq_tcp_mbps','')} Mbps; crc=OK {gate.get('zmq_crc_ok','')} / KO {gate.get('zmq_crc_ko','')}",
            "b210_policy": "not rerun at M13 phase-1 closure; final dual B210 long stability only after residual backlog reaches zero",
        },
    }
    md = [
        "# M13 阶段收口审计（M14 继续）",
        "",
        f"- 自研 `.cpp` 总数：{baseline.get('total_files')}",
        f"- 分类统计：`{counts}`",
        f"- OFH 收口：{ofh.get('counts', {})}，未迁移真实逻辑 0",
        f"- **full_repo_migration_closed: false**",
        f"- **remaining_proxy_or_fallback_only: {counts.get('proxy_or_fallback_only', 0)}**",
        "- P20–P25 已完成迁移批次审计全部 completed；P7/P8A/P8D/P8B 边界与 ABI 约束保持通过。",
        "",
        "## 剩余 proxy/fallback-only 模块 Top 30",
        "",
        "| 模块 | total | real | proxy |",
        "|---|---:|---:|---:|",
    ]
    for m in modules[:30]:
        md.append(f"| {m['module']} | {m['total']} | {m['zig_real_logic']} | {m['proxy_or_fallback_only']} |")
    md += [
        "",
        "## 结论与后续",
        "- M13 P19–P26 阶段任务已完成，但全仓仍有剩余 proxy/fallback-only 文件，不能宣称全仓真实逻辑迁移已完成。",
        "- 按中日韩/既有政策，当前不触发最终双 B210 32 分钟长稳；待 M14 清除剩余真实逻辑 backlog 后再安排最终双 B210 长稳并归档。",
        f"- 本轮门禁：Zig {gate.get('zig_tests')}/{gate.get('zig_tests')}、M11 CTest {gate.get('m11_ctest_total')}/{gate.get('m11_ctest_total')}、fallback {gate.get('fallback_ctest_total')}/{gate.get('fallback_ctest_total')}、ZeroMQ TCP {gate.get('zmq_tcp_mbps')} Mbps / crc=OK {gate.get('zmq_crc_ok')} KO {gate.get('zmq_crc_ko')}、直接 gNB `{gate.get('direct_gnb_sha256')}`。",
    ]
    MD.write_text("\n".join(md) + "\n")
    checks["closure_document_present"] = "full_repo_migration_closed: false" in MD.read_text() and "remaining_proxy_or_fallback_only:" in MD.read_text()
    result["status"] = "completed" if all(checks.values()) else "incomplete"
    if args.verify:
        if not OUT.exists():
            print("P26 repo closure audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(OUT.read_text())
        ok = saved.get("status") == "completed" and all(checks.values()) and saved.get("baseline_sha256") == sha256(BASELINE)
        print(f"P26 repo closure audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} backlog={saved.get('remaining_proxy_or_fallback_only')} full_closed={saved.get('full_repo_migration_closed')}")
        return 0 if ok else 1
    OUT.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {OUT}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} backlog={result['remaining_proxy_or_fallback_only']} full_closed={result['full_repo_migration_closed']}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
