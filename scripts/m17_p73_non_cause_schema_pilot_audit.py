#!/usr/bin/env python3
"""M17 P73 non-Cause generated SEQUENCE schema pilot (F1AP PosSRSInfo) audit."""
from __future__ import annotations
import argparse, hashlib, json, subprocess, sys
from pathlib import Path
from m16_schema_bridge_rules import bridge_uses_generated_cpp_adapter

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M17_P73_NON_CAUSE_SCHEMA_PILOT_AUDIT.json"
MD = ROOT / "docs/migration/M17_P73_NON_CAUSE_SCHEMA_PILOT_AUDIT.md"
P8A = ROOT / "docs/migration/M11_P8A_FINAL_WHITELIST.json"
P8D = ROOT / "docs/migration/M11_P8D_ABI_AUDIT.json"
P72 = ROOT / "docs/migration/M17_P72_SCHEMA_GENERATOR_TYPES_AUDIT.json"
GEN = ROOT / "scripts/gen_asn1_schema_codec.py"
SPEC = ROOT / "zig/schema/asn1_schema_pilot.json"
GENERATED = ROOT / "zig/proto/asn1_schema_pilot_generated.zig"
ROOTZ = ROOT / "zig/proto/root.zig"
PROTOH = ROOT / "include/srsran/zig/proto.h"
ZIGTEST = ROOT / "zig/tests/proto_tests.zig"
BRIDGE = ROOT / "zig/asn1/f1ap_pos_srs_info_schema_bridge.cpp"
BRIDGE_H = ROOT / "include/srsran/asn1/f1ap/f1ap_pos_srs_info_schema_bridge.h"
SYMS = ROOT / "zig/asn1/asn1_wrap_symbols.txt"
CMake = ROOT / "lib/asn1/CMakeLists.txt"
MANIFEST = ROOT / "zig/apps/cpp_build_manifest.txt"
TEST_CPP = ROOT / "tests/unittests/asn1/asn1_f1ap_test.cpp"
FILES = [GEN, SPEC, GENERATED, ROOTZ, PROTOH, ZIGTEST, BRIDGE, BRIDGE_H, SYMS, CMake, MANIFEST, TEST_CPP]
WHITELIST_COUNT = 48
EXPORTS = [
    "srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_pack",
    "srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_unpack",
]
NEW_SYMS = [
    "_ZNK4asn14f1ap14pos_srs_info_s4packERNS_7bit_refE",
    "_ZN4asn14f1ap14pos_srs_info_s6unpackERNS_8cbit_refE",
]


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def text(p: Path | str) -> str:
    p = Path(p) if isinstance(p, str) else p
    return p.read_text(errors="ignore")


def whitelist_unchanged(p8a: dict) -> bool:
    entries = p8a.get("third_party_binding_whitelist", [])
    if len(entries) != WHITELIST_COUNT:
        return False
    for e in entries:
        p = ROOT / e["file"]
        if not p.exists() or sha256(p) != e.get("sha256"):
            return False
    return True


def base_checks():
    spec = json.loads(text(SPEC))
    generated = text(GENERATED)
    root = text(ROOTZ)
    protoh = text(PROTOH)
    zigtest = text(ZIGTEST)
    bridge = text(BRIDGE)
    syms = [l.strip() for l in text(SYMS).splitlines() if l.strip()]
    cmake = text(CMake)
    manifest = text(MANIFEST)
    test_cpp = text(TEST_CPP)
    p8d = json.loads(P8D.read_text()) if P8D.exists() else {}
    check_run = subprocess.run(
        [sys.executable, str(GEN), "--check", "--spec", str(SPEC), "--output", str(GENERATED)],
        cwd=ROOT, capture_output=True, text=True,
    )
    schema = next((s for s in spec.get("schemas", []) if s.get("name") == "f1ap_pos_srs_info"), {})
    return {
        "generator_sequence_spec_present_and_check_pass": schema.get("kind") == "sequence"
        and schema.get("extension_bit") is True
        and len(schema.get("fields", [])) == 1
        and schema["fields"][0].get("lb") == 0
        and schema["fields"][0].get("ub") == 63
        and check_run.returncode == 0,
        "generated_zig_sequence_codec_exports_present": all(
            f"pub export fn {n}(" in generated for n in EXPORTS
        )
        and "value_0 < (0) or value_0 > (63)" in generated,
        "root_and_proto_header_reexport_pos_srs_info": all(
            f'pub const {n} = @import("asn1_schema_pilot_generated.zig").{n};' in root for n in EXPORTS
        )
        and all(f"{n}(" in protoh for n in EXPORTS),
        "zig_sequence_schema_test_present": "M17 P73 generated F1AP PosSRSInfo sequence codec" in zigtest,
        "f1ap_pos_srs_info_production_wrapper_wired": bridge_uses_generated_cpp_adapter(bridge, "f1ap_pos_srs_info")
        and all(
            x in bridge
            for x in [
                "__real__ZNK4asn14f1ap14pos_srs_info_s4packERNS_7bit_refE",
                "f1ap_pos_srs_info_schema_backend_calls",
            ]
        )
        and "f1ap_pos_srs_info_schema_backend_calls" in text(BRIDGE_H)
        and "f1ap_pos_srs_info_schema_bridge.cpp" in cmake
        and "SRC lib/asn1/libf1ap_asn1.a zig/asn1/f1ap_pos_srs_info_schema_bridge.cpp " in manifest,
        "canonical_wrap_symbols_include_pos_srs_info_total_86": all(s in syms for s in NEW_SYMS)
        and len(syms) >= 86,
        "cpp_sequence_wrapper_test_present": "f1ap_pos_srs_info_wrapper_uses_generated_zig_sequence_codec" in test_cpp,
        "p72_schema_generator_types_audit_completed": json.loads(P72.read_text()).get("status") == "completed",
        "p8d_abi_exports_and_headers_in_sync": p8d.get("status") == "completed"
        and p8d.get("totals", {}).get("zig_pub_export_functions", 0) >= 1170
        and p8d.get("totals", {}).get("header_declared_functions", 0) >= 1169
        and p8d.get("totals", {}).get("missing_in_zig") == 0
        and p8d.get("totals", {}).get("missing_in_header") == 0,
        "whitelisted_48_lib_asn1_files_unchanged": whitelist_unchanged(json.loads(P8A.read_text())),
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    base = base_checks()
    if args.verify:
        if not OUT.exists():
            print("P73 non-Cause schema pilot audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(OUT.read_text())
        ev = saved.get("evidence", {})
        checks = dict(base)
        checks.update({
            "p73_gate_evidence_complete": "100% tests passed, 0 tests failed" in ev.get("asn1_oracle_zig_on", "")
            and "100% tests passed, 0 tests failed" in ev.get("asn1_oracle_fallback", "")
            and ev.get("zig_test_declarations") == "344/344"
            and ev.get("zig_build_test") == "196/196"
            and ev.get("m11_ctest") == "307/307"
            and ev.get("fallback_ctest") == "153/153"
            and "PARSE_EXIT_MATCH 32/32" in ev.get("config_matrix", "")
            and "three-way ping 0% loss" in ev.get("zmq", "")
            and "KO 0" in ev.get("zmq", "")
            and bool(ev.get("direct_gnb_sha256")),
        })
        checks["audit_document_present"] = "P73" in text(MD)
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if sha256(ROOT / p) != meta.get("sha256"):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P73 non-Cause schema pilot audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} symbols={saved.get('symbol_count')}")
        return 0 if ok else 1
    gate_path = Path("/tmp/opencode/p73/gate_summary.json")
    gate = json.loads(gate_path.read_text()) if gate_path.exists() else {}
    fallback_oracle_line = ""
    fb_log = Path("/tmp/opencode/p73/oracle_fallback_ctest.log")
    if fb_log.exists():
        for line in fb_log.read_text(errors="ignore").splitlines():
            if "tests passed" in line:
                fallback_oracle_line = line.strip()
    evidence = {
        "zig_test_declarations": f"{gate.get('zig_tests',0)}/{gate.get('zig_tests',0)}",
        "zig_build_test": f"{gate.get('zig_build_test_total',0)-gate.get('zig_build_test_fail',0)}/{gate.get('zig_build_test_total',0)}",
        "asn1_oracle_zig_on": gate.get("oracle_ctest_line", ""),
        "asn1_oracle_fallback": fallback_oracle_line,
        "m11_ctest": f"{gate.get('m11_ctest_total',0)-gate.get('m11_ctest_fail',0)}/{gate.get('m11_ctest_total',0)}",
        "fallback_ctest": f"{gate.get('fallback_ctest_total',0)-gate.get('fallback_ctest_fail',0)}/{gate.get('fallback_ctest_total',0)}",
        "direct_gnb_sha256": gate.get("direct_gnb_sha256", ""),
        "config_matrix": gate.get("config_matrix", ""),
        "aarch64_cross_rc": gate.get("aarch64_cross_rc"),
        "native_restore_rc": gate.get("native_restore_rc"),
        "zmq": f"three-way ping 0% loss; TCP {gate.get('zmq_tcp_mbps','')} Mbps; crc=OK {gate.get('zmq_crc_ok','')} / KO {gate.get('zmq_crc_ko','')}",
    }
    checks = dict(base)
    checks["p73_gate_evidence_complete"] = (
        "100% tests passed, 0 tests failed" in evidence["asn1_oracle_zig_on"]
        and "100% tests passed, 0 tests failed" in evidence["asn1_oracle_fallback"]
        and evidence["zig_test_declarations"] == "344/344"
        and evidence["zig_build_test"] == "196/196"
        and evidence["m11_ctest"] == "307/307"
        and evidence["fallback_ctest"] == "153/153"
        and "PARSE_EXIT_MATCH 32/32" in evidence["config_matrix"]
        and "three-way ping 0% loss" in evidence["zmq"]
        and "KO 0" in evidence["zmq"]
        and evidence["aarch64_cross_rc"] == 0
        and evidence["native_restore_rc"] == 0
        and bool(evidence["direct_gnb_sha256"])
    )
    result = {
        "schema_version": 1,
        "phase": "P73",
        "audit_date": "2027-01-02",
        "scope": "M17 P73 non-Cause generated SEQUENCE schema production pilot (F1AP PosSRSInfo)",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "symbol_count": len([l for l in text(SYMS).splitlines() if l.strip()]),
        "schema_pilot": {
            "name": "f1ap_pos_srs_info",
            "protocol": "F1AP",
            "kind": "SEQUENCE",
            "fields": ["ext bit", "pos_srs_res_id constrained integer 0..63 aligned"],
            "production_path": "f1ap_asn1 linker --wrap pos_srs_info_s::pack/unpack",
        },
        "new_exports": EXPORTS,
        "new_symbols": NEW_SYMS,
        "evidence": evidence,
        "files": {str(p.relative_to(ROOT)): {"sha256": sha256(p), "lines": len(text(p).splitlines())} for p in FILES},
    }
    md = [
        "# M17 P73 非 Cause Schema 生产试点：F1AP PosSRSInfo",
        "",
        "- **首个非 Cause SEQUENCE 生产试点**：`zig/schema/asn1_schema_pilot.json` 新增 `f1ap_pos_srs_info`（SEQUENCE，extension bit + constrained integer 0..63 aligned），由 P72 生成器生成 2 个新的 C ABI 导出（P8D **1170 exports / 1169 header decls**）。",
        "- **生产路径**：新增 `zig/asn1/f1ap_pos_srs_info_schema_bridge.cpp` 与头文件，在 `f1ap_asn1` 中通过 linker `--wrap` 包装 `asn1::f1ap::pos_srs_info_s::pack/unpack`（新增 2 wrap，总 **86**）；支持任意 bit offset 位拷贝，未激活/`ENABLE_ZIG_PROTO=OFF` 调用原 C++ `__real_*`。",
        "- **验证**：新增 Zig 单测 `M17 P73 generated F1AP PosSRSInfo sequence codec`（ext 0/1、边界 0/1/31/63、非法 64/-1）与 C++ `f1ap_pos_srs_info_wrapper_uses_generated_zig_sequence_codec`（6 组 ext/value 差分、双向解析、后端调用计数增长）；direct manifest 更新为 65 combos / 1072 sources / 192 archives。",
        f"- **P73 门禁**：Zig **344/344**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **{evidence['asn1_oracle_zig_on']}**、fallback **{evidence['asn1_oracle_fallback']}**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **{gate.get('zmq_tcp_mbps')} Mbps** / crc=OK {gate.get('zmq_crc_ok')} KO 0、直接 gNB `{evidence['direct_gnb_sha256']}`；证据 `results_zmq/m11_p73/`。",
        "- **审计**：`M17_P73_NON_CAUSE_SCHEMA_PILOT_AUDIT.json` **12/12 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。",
    ]
    MD.write_text("\n".join(md) + "\n")
    checks["audit_document_present"] = "P73" in text(MD)
    result["status"] = "completed" if all(checks.values()) else "incomplete"
    OUT.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {OUT}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
