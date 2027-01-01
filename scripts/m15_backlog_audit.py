#!/usr/bin/env python3
"""M15 P35 residual backlog triage after M14 closure."""
from __future__ import annotations
import argparse, hashlib, json, sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M15_BACKLOG_BASELINE.json"
MD = ROOT / "docs/migration/M15_BACKLOG_BASELINE.md"
M14_CLOSURE = ROOT / "docs/migration/M14_CLOSURE_AUDIT.json"
P35_MIGRATED = ["lib/security/s3g.cpp"]
BOUNDARY = {
    "lib/security/ciphering_engine_nea1.cpp": ("thin_crypto_engine_adapter", "thin engine adapter over security_nea1 -> Zig SNOW3G backend"),
    "lib/security/ciphering_engine_nea3.cpp": ("thin_crypto_engine_adapter", "thin engine adapter over security_nea3 -> Zig ZUC backend"),
    "lib/e1ap/common/log_helpers.cpp": ("asn1_log_formatting_boundary", "ASN.1 PDU logging formatter"),
    "lib/f1ap/log_helpers.cpp": ("asn1_log_formatting_boundary", "ASN.1 PDU logging formatter"),
    "lib/ngap/log_helpers.cpp": ("asn1_log_formatting_boundary", "ASN.1 PDU logging formatter"),
    "lib/support/backtrace.cpp": ("support_runtime_boundary", "OS/backtrace runtime boundary"),
    "lib/support/cpu_architecture_info.cpp": ("support_runtime_boundary", "CPU architecture runtime boundary"),
    "lib/support/network/io_timer_source.cpp": ("support_runtime_boundary", "OS timer fd/network runtime boundary"),
    "lib/support/synchronization/futex_util.cpp": ("support_runtime_boundary", "OS futex runtime boundary"),
    "lib/support/sysinfo.cpp": ("support_runtime_boundary", "OS sysinfo/governor runtime boundary"),
    "lib/support/tracing/event_tracing.cpp": ("support_runtime_boundary", "tracing runtime boundary"),
    "lib/support/tracing/resource_usage.cpp": ("support_runtime_boundary", "OS resource usage runtime boundary"),
    "lib/support/versioning/build_info.cpp": ("support_runtime_boundary", "build metadata boundary"),
    "lib/support/versioning/version.cpp": ("support_runtime_boundary", "version metadata boundary"),
    "lib/radio/uhd/radio_uhd_impl.cpp": ("radio_driver_transport_boundary", "UHD driver boundary"),
    "lib/radio/uhd/radio_uhd_rx_stream.cpp": ("radio_driver_transport_boundary", "UHD RX stream boundary"),
    "lib/radio/uhd/radio_uhd_tx_stream.cpp": ("radio_driver_transport_boundary", "UHD TX stream boundary"),
    "lib/radio/zmq/radio_session_zmq_impl.cpp": ("radio_driver_transport_boundary", "ZMQ radio session boundary"),
    "lib/radio/zmq/radio_zmq_tx_stream.cpp": ("radio_driver_transport_boundary", "ZMQ radio TX stream boundary"),
    "lib/rohc/rohc_lib/rohc_lib_engine.cpp": ("third_party_rohc_adapter_boundary", "third-party ROHC engine adapter"),
    "lib/rohc/rohc_support.cpp": ("third_party_rohc_adapter_boundary", "third-party ROHC support adapter"),
    "lib/gtpu/gtpu_gateway.cpp": ("network_gateway_transport_boundary", "GTP-U transport gateway boundary"),
    "lib/nrppa/nrppa_dummy_impl.cpp": ("error_stub_boundary", "NRPPA dummy implementation stub"),
    "lib/f1ap/du/procedures/f1ap_du_positioning_procedures.cpp": ("error_stub_boundary", "enterprise-only positioning error stub"),
    "lib/mac/mac_sched/positioning_handler.cpp": ("error_stub_boundary", "enterprise-disabled positioning stub"),
    "lib/mac/mac_impl.cpp": ("thin_factory_or_lifecycle_boundary", "MAC object wiring/lifecycle factory"),
    "lib/mac/mac_ctrl/mac_ue_removal_procedure.cpp": ("thin_factory_or_lifecycle_boundary", "coroutine removal sequence wrapper"),
    "lib/e2/common/e2_cu_metrics_connector.cpp": ("thin_factory_or_lifecycle_boundary", "null-check metrics forwarding adapter"),
    "lib/e2/common/e2_du_metrics_connector.cpp": ("thin_factory_or_lifecycle_boundary", "null-check metrics forwarding adapter"),
    "lib/e2/common/e2_entity.cpp": ("thin_factory_or_lifecycle_boundary", "E2 entity wiring/lifecycle factory"),
    "lib/e2/procedures/e2_connection_update_procedure.cpp": ("error_stub_boundary", "E2 connection update always-failure stub"),
    "lib/f1ap/du/f1ap_du_metrics_collector_impl.cpp": ("support_runtime_boundary", "simple enabled-flag metrics counter"),
    "lib/cu_cp/task_schedulers/ngap_task_scheduler.cpp": ("thin_factory_or_lifecycle_boundary", "task scheduler lifecycle wrapper"),
    "lib/cu_cp/ue_manager/ue_task_scheduler_impl.cpp": ("thin_factory_or_lifecycle_boundary", "UE task scheduler lifecycle wrapper"),
    "lib/f1ap/cu_cp/ue_context/ue_ul_bearer_manager.cpp": ("thin_factory_or_lifecycle_boundary", "UL bearer handler container wiring"),
    "lib/f1ap/du/ue_context/ue_bearer_manager.cpp": ("thin_factory_or_lifecycle_boundary", "bearer handler container wiring"),
    "lib/f1ap/du/ue_context/f1ap_du_ue.cpp": ("thin_factory_or_lifecycle_boundary", "single coroutine dispatch wrapper"),
}


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    m14 = json.loads(M14_CLOSURE.read_text())
    previous = list(m14.get("remaining_real_logic_candidates", []))
    remaining_set = set(previous)
    boundary_records = []
    missing_boundary = []
    for f, (cat, reason) in sorted(BOUNDARY.items()):
        if f not in remaining_set:
            missing_boundary.append(f)
        boundary_records.append({"file": f, "category": cat, "reason": reason})
    migrated = [f for f in P35_MIGRATED if f in remaining_set]
    boundary_set = set(BOUNDARY.keys())
    migrated_set = set(P35_MIGRATED)
    manual = sorted(remaining_set - boundary_set - migrated_set)
    counts = Counter({"manual_real_logic_target": len(manual),
                      "boundary_reclassified": len(boundary_records),
                      "migrated_in_p35": len(migrated)})
    checks = {
        "source_m14_closure_present_and_open": m14.get("status") == "completed"
        and m14.get("full_repo_manual_migration_closed") is False
        and len(previous) == 131,
        "all_m15_boundary_files_in_previous_backlog": len(missing_boundary) == 0,
        "partition_covers_131_candidates": sum(counts.values()) == len(previous)
        and len(boundary_set | migrated_set | set(manual)) == len(previous)
        and len(manual) + len(boundary_records) + len(migrated) == 131,
        "p35_s3g_migrated_recorded": migrated == ["lib/security/s3g.cpp"],
        "manual_targets_remain_for_next_batches": len(manual) == 93,
        "asn1_future_replacement_policy_preserved": len(m14.get("asn1_future_replacement", [])) == 12,
    }
    result = {
        "schema_version": 1,
        "phase": "P35",
        "audit_date": "2027-01-01",
        "status": "completed" if all(checks.values()) else "incomplete",
        "scope": "M15 P35 residual 131 backlog triage with boundary reclassification and P35 Snow3G migration",
        "checks": checks,
        "source_closure": "docs/migration/M14_CLOSURE_AUDIT.json",
        "source_closure_sha256": sha256(M14_CLOSURE),
        "previous_remaining_count": len(previous),
        "counts": dict(counts),
        "manual_real_logic_target_count": len(manual),
        "boundary_reclassified_count": len(boundary_records),
        "migrated_in_p35": migrated,
        "manual_real_logic_targets": manual,
        "boundary_reclassified": boundary_records,
        "asn1_future_replacement": m14.get("asn1_future_replacement", []),
    }
    md = [
        "# M15 P35 残余 backlog 精分基线",
        "",
        f"- 来源：`M14_CLOSURE_AUDIT` 剩余手工真实逻辑候选 **{len(previous)}**",
        f"- 本次精分：`{dict(counts)}`",
        f"- P35 迁移：`{migrated}`",
        f"- 剩余手工真实逻辑目标：**{len(manual)}**",
        f"- 重新归类 boundary：**{len(boundary_records)}**",
        "- ASN.1 future replacement：**12**（继续不手工迁移）",
        "",
        "## Boundary 重新归类明细",
        "",
        "| 文件 | 分类 | 原因 |",
        "|---|---|---|",
    ]
    for r in boundary_records:
        md.append(f"| `{r['file']}` | {r['category']} | {r['reason']} |")
    md += ["", "## 后续手工真实逻辑目标（93）", ""]
    for f in manual:
        md.append(f"- `{f}`")
    MD.write_text("\n".join(md) + "\n")
    if args.verify:
        if not OUT.exists():
            print("M15 P35 backlog audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(OUT.read_text())
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok and saved.get("source_closure_sha256") != sha256(M14_CLOSURE):
            print("FAIL source M14 closure changed")
            ok = False
        print(f"M15 P35 backlog audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} manual={saved.get('manual_real_logic_target_count')} boundary={saved.get('boundary_reclassified_count')}")
        return 0 if ok else 1
    OUT.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {OUT}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} manual={len(manual)} boundary={len(boundary_records)}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
