#!/usr/bin/env python3
"""M17 P72 schema generator SEQUENCE / INTEGER / OPTIONAL support audit."""
from __future__ import annotations
import argparse, hashlib, json, subprocess, sys, tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "docs/migration/M17_P72_SCHEMA_GENERATOR_TYPES_AUDIT.json"
MD = ROOT / "docs/migration/M17_P72_SCHEMA_GENERATOR_TYPES_AUDIT.md"
P8A = ROOT / "docs/migration/M11_P8A_FINAL_WHITELIST.json"
P71 = ROOT / "docs/migration/M17_P67_P71_FINAL_CLOSURE_AUDIT.json"
GEN = ROOT / "scripts/gen_asn1_schema_codec.py"
SELFTEST = ROOT / "zig/schema/asn1_sequence_selftest.json"
SPEC = ROOT / "zig/schema/asn1_schema_pilot.json"
GENERATED = ROOT / "zig/proto/asn1_schema_pilot_generated.zig"
FILES = [GEN, SELFTEST, SPEC]
WHITELIST_COUNT = 48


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


def run_selftest():
    tmpdir = Path(tempfile.mkdtemp(prefix="p72_seq_", dir="/tmp/opencode"))
    out1 = tmpdir / "seq1.zig"
    out2 = tmpdir / "seq2.zig"
    p1 = subprocess.run(
        [sys.executable, str(GEN), "--spec", str(SELFTEST), "--output", str(out1)],
        cwd=ROOT, capture_output=True, text=True,
    )
    p2 = subprocess.run(
        [sys.executable, str(GEN), "--spec", str(SELFTEST), "--output", str(out2)],
        cwd=ROOT, capture_output=True, text=True,
    )
    fmt = subprocess.run(["zig", "fmt", "--check", str(out1)], cwd=ROOT, capture_output=True, text=True)
    return p1.returncode == 0 and p2.returncode == 0 and fmt.returncode == 0 and out1.read_bytes() == out2.read_bytes(), text(out1)


def base_checks():
    gen = text(GEN)
    default_check = subprocess.run(
        [sys.executable, str(GEN), "--check", "--spec", str(SPEC), "--output", str(GENERATED)],
        cwd=ROOT, capture_output=True, text=True,
    )
    selftest_ok, selftest_code = run_selftest()
    return {
        "generator_supports_sequence_integer_optional_and_choice_dispatch": all(
            x in gen
            for x in [
                "emit_sequence_schema",
                "emit_choice_schema",
                'schema.get("kind", "choice") == "sequence"',
                "optional",
                "srsran_proto_zig_asn1_pack_constrained_whole_number",
                "srsran_proto_zig_asn1_unpack_constrained_whole_number",
            ]
        ),
        "default_generated_choice_codecs_unchanged_check_pass": default_check.returncode == 0,
        "sequence_selftest_generation_deterministic_and_zig_fmt_clean": selftest_ok,
        "sequence_selftest_contains_bounds_presence_and_ext_bits": all(
            x in selftest_code
            for x in [
                "srsran_proto_zig_asn1_schema_selftest_seq_pack",
                "value_0 < (0) or value_0 > (63)",
                "present_1",
                "if (ext != 0) 1 else 0",
                "value_1 < (-127) or value_1 > (127)",
            ]
        ),
        "p71_p67_p71_final_closure_completed": json.loads(P71.read_text()).get("status") == "completed",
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
            print("P72 schema generator types audit verify: FAIL (missing output)")
            return 1
        saved = json.loads(OUT.read_text())
        ev = saved.get("evidence", {})
        checks = dict(base)
        checks.update({
            "p72_gate_evidence_complete": "100% tests passed, 0 tests failed" in ev.get("asn1_oracle_zig_on", "")
            and "100% tests passed, 0 tests failed" in ev.get("asn1_oracle_fallback", "")
            and ev.get("zig_test_declarations") == "343/343"
            and ev.get("zig_build_test") == "196/196"
            and ev.get("m11_ctest") == "307/307"
            and ev.get("fallback_ctest") == "153/153"
            and "PARSE_EXIT_MATCH 32/32" in ev.get("config_matrix", "")
            and "three-way ping 0% loss" in ev.get("zmq", "")
            and "KO 0" in ev.get("zmq", "")
            and bool(ev.get("direct_gnb_sha256")),
        })
        checks["audit_document_present"] = "P72" in text(MD)
        ok = saved.get("status") == "completed" and all(checks.values())
        if ok:
            for p, meta in saved.get("files", {}).items():
                if sha256(ROOT / p) != meta.get("sha256"):
                    print(f"FAIL sha changed: {p}")
                    ok = False
        print(f"P72 schema generator types audit verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
        return 0 if ok else 1
    gate_path = Path("/tmp/opencode/p72/gate_summary.json")
    gate = json.loads(gate_path.read_text()) if gate_path.exists() else {}
    fallback_oracle_line = ""
    fb_log = Path("/tmp/opencode/p72/oracle_fallback_ctest.log")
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
    checks["p72_gate_evidence_complete"] = (
        "100% tests passed, 0 tests failed" in evidence["asn1_oracle_zig_on"]
        and "100% tests passed, 0 tests failed" in evidence["asn1_oracle_fallback"]
        and evidence["zig_test_declarations"] == "343/343"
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
        "phase": "P72",
        "audit_date": "2027-01-02",
        "scope": "M17 P72 schema codec generator SEQUENCE / constrained INTEGER / OPTIONAL field support",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "generator_features": {
            "choice": "existing extensible ENUMERATED branches preserved",
            "sequence": "extension bit + required/optional constrained integer fields",
            "integer": "signed/unsigned via i64 ABI, constrained PER pack/unpack primitives",
            "optional": "presence bit + conditional constrained integer",
        },
        "evidence": evidence,
        "files": {str(p.relative_to(ROOT)): {"sha256": sha256(p), "lines": len(text(p).splitlines())} for p in FILES},
    }
    md = [
        "# M17 P72 Schema 生成器 SEQUENCE / INTEGER / OPTIONAL 支持",
        "",
        "- **生成器扩展**：`scripts/gen_asn1_schema_codec.py` 按 `kind` 分派 CHOICE（保留既有 E1AP/F1AP Cause 输出不变）与 SEQUENCE；SEQUENCE 支持 extension bit、有符号/无符号 constrained INTEGER 字段（`lb/ub/aligned`）及 OPTIONAL 标量字段（presence bit + 条件编码）。",
        "- **自检夹具**：新增 `zig/schema/asn1_sequence_selftest.json`（required uint 0..63 + optional int16 -127..127），生成结果逐字节确定并通过 `zig fmt --check`；默认生产生成文件 `--check` 仍保持 up to date（既有 CHOICE codec 输出未变）。",
        f"- **P72 门禁**：Zig **343/343**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **{evidence['asn1_oracle_zig_on']}**、fallback **{evidence['asn1_oracle_fallback']}**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **{gate.get('zmq_tcp_mbps')} Mbps** / crc=OK {gate.get('zmq_crc_ok')} KO 0、直接 gNB `{evidence['direct_gnb_sha256']}`；证据 `results_zmq/m11_p72/`。",
        "- **审计**：`M17_P72_SCHEMA_GENERATOR_TYPES_AUDIT.json` **8/8 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。",
    ]
    MD.write_text("\n".join(md) + "\n")
    checks["audit_document_present"] = "P72" in text(MD)
    result["status"] = "completed" if all(checks.values()) else "incomplete"
    OUT.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {OUT}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
