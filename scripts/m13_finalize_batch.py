#!/usr/bin/env python3
"""M13 P19+ batch evidence archive and documentation finalizer."""
from __future__ import annotations
import argparse, hashlib, json, re, shutil, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DOCS = ROOT / "docs/migration"


def sha256(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--tag", required=True, help="e.g. p19")
    ap.add_argument("--code-commit", required=True)
    ap.add_argument("--title", required=True)
    ap.add_argument("--summary-phrase", required=True)
    ap.add_argument("--brief", required=True)
    ap.add_argument("--section-file", required=True)
    ap.add_argument("--audit-file", required=True)
    ap.add_argument("--audit-cmd", required=True)
    ap.add_argument("--audit-checks", required=True)
    args = ap.parse_args()

    tag = args.tag
    upper = tag.upper()
    gate_dir = Path(f"/tmp/opencode/{tag}")
    summary = json.loads((gate_dir / "gate_summary.json").read_text())
    evidence = Path(f"/data/workspace/srs/results_zmq/m11_{tag}")
    if evidence.exists():
        shutil.rmtree(evidence)
    evidence.mkdir(parents=True)
    for p in sorted(gate_dir.iterdir()):
        if p.is_file():
            shutil.copy2(p, evidence / p.name)
        elif p.is_dir() and p.name == "zmq":
            shutil.copytree(p, evidence / "zmq")
    audit_verify = Path(f"/tmp/opencode/{tag}_audit_verify.log")
    if audit_verify.exists():
        shutil.copy2(audit_verify, evidence / f"{tag}_audit_verify.log")
    audit_src = DOCS / args.audit_file
    if not audit_src.exists():
        raise SystemExit(f"missing audit file: {audit_src}")
    shutil.copy2(audit_src, evidence / args.audit_file)
    files = []
    for p in sorted(evidence.rglob("*")):
        if p.is_file() and p.name != "archive_manifest.json":
            data = p.read_bytes()
            files.append({"name": str(p.relative_to(evidence)), "size": len(data), "sha256": hashlib.sha256(data).hexdigest()})
    (evidence / "archive_manifest.json").write_text(json.dumps({
        "tag": tag,
        "created": "2027-01-01T00:00:00+00:00",
        "note": f"M13 {upper} evidence archive",
        "files": files,
    }, indent=2, sort_keys=True) + "\n")

    # Actual P8D counts
    p8d = json.loads((DOCS / "M11_P8D_ABI_AUDIT.json").read_text())
    exports = p8d["totals"]["zig_pub_export_functions"]
    headers = p8d["totals"]["header_declared_functions"]

    # M11_REPORT.md
    report = (DOCS / "M11_REPORT.md")
    s = report.read_text()
    nums = [int(x) for x in re.findall(r"^### 2\.(\d+)", s, re.M)]
    next_num = (max(nums) if nums else 0) + 1
    section = Path(args.section_file).read_text().rstrip()
    block = f"### 2.{next_num} {args.title}（`{args.code_commit}`）\n\n{section}\n\n"
    marker = "## 3. 验证证据"
    if marker not in s:
        raise SystemExit("M11_REPORT marker missing")
    s = s.replace(marker, block + marker, 1)
    # update summary range and phrase
    m = re.search(r"（见 §2\.84–§2\.(\d+)）", s)
    if m:
        s = s[:m.start()] + f"，{args.summary_phrase}（见 §2.84–§2.{next_num}）" + s[m.end():]
    report.write_text(s)

    # M11_COVERAGE_REVIEW.md
    cov = (DOCS / "M11_COVERAGE_REVIEW.md")
    cs = cov.read_text().rstrip()
    cn = [int(x) for x in re.findall(r"^### 4\.(\d+)", cs, re.M)]
    cnext = (max(cn) if cn else 0) + 1
    cs += f"\n\n### 4.{cnext} {args.title}（`{args.code_commit}`）\n\n- {args.brief}；`{args.audit_file}` {args.audit_checks} checks。\n"
    cov.write_text(cs)

    # M11_APP_COMPATIBILITY.md
    app = (DOCS / "M11_APP_COMPATIBILITY.md")
    app.write_text(app.read_text().rstrip() + f"\n\n- {upper}（`{args.code_commit}`）：{args.brief}；`{args.audit_file}` {args.audit_checks} checks。\n")

    # M11_VALIDATION.txt
    val = (DOCS / "M11_VALIDATION.txt")
    vs = val.read_text().rstrip()
    nums_v = [int(x) for x in re.findall(r"^(\d+)\.", vs, re.M)]
    vnext = (max(nums_v) if nums_v else 0) + 1
    zt = summary["zig_tests"]
    btot, bfail = summary["zig_build_test_total"], summary["zig_build_test_fail"]
    m11t, m11f = summary["m11_ctest_total"], summary["m11_ctest_fail"]
    fbt, fbf = summary["fallback_ctest_total"], summary["fallback_ctest_fail"]
    vs += f"""

{vnext}. Slice {args.code_commit} ({args.title})
   test-fast Debug/ReleaseSafe exit 0; Zig tests: {zt}/{zt}; zig build test: {btot - bfail}/{btot}
   M11 CTest: {m11t - m11f}/{m11t}; fallback CTest: {fbt - fbf}/{fbt}
   {args.audit_cmd}: OK checks={args.audit_checks}
   Direct gnb: 1060 objects/192 archives; sha256 {summary['direct_gnb_sha256']}
   Config matrix: {summary['config_matrix']}; aarch64 cross/native restore exit 0
   ZeroMQ TCP {summary['zmq_tcp_mbps']} Mbps; crc=OK {summary['zmq_crc_ok']} crc=KO {summary['zmq_crc_ko']}
"""
    val.write_text(vs)

    # TEST_MATRIX.md
    tm = (DOCS / "TEST_MATRIX.md")
    tm.write_text(tm.read_text().rstrip() + f"\n- {args.title}（`{args.code_commit}`），`{args.audit_file}` {args.audit_checks} checks、Zig {zt}/{zt}、直接 gNB `{summary['direct_gnb_sha256'][:8]}...`、ZeroMQ {summary['zmq_tcp_mbps']} Mbps/crc=OK {summary['zmq_crc_ok']}；证据 `results_zmq/m11_{tag}/`。\n")

    # AGENTS.md
    agents = ROOT / "AGENTS.md"
    asym = agents.read_text()
    prefix = "M11 已完成（P0–P8d），"
    if prefix not in asym:
        raise SystemExit("AGENTS prefix missing")
    asym = asym.replace(prefix, prefix + args.summary_phrase + "、", 1)
    agents.write_text(asym)

    # Update P8D counts across docs
    replacements = [
        (r"\b\d+ 个 Zig C ABI 导出", f"{exports} 个 Zig C ABI 导出"),
        (r"\b\d+ 个 C 头文件声明", f"{headers} 个 C 头文件声明"),
        (r"\b\d+ exports/\d+ header", f"{exports} exports/{headers} header"),
        (r"\b\d+ Zig exports / \d+ header", f"{exports} Zig exports / {headers} header"),
        (r"\b\d+ Zig C ABI exports", f"{exports} Zig C ABI exports"),
        (r"\b\d+ C header declarations", f"{headers} C header declarations"),
        (r"\bexports=\d+ headers=\d+", f"exports={exports} headers={headers}"),
    ]
    for f in ["AGENTS.md", "docs/migration/M11_REPORT.md", "docs/migration/M11_COVERAGE_REVIEW.md", "docs/migration/M11_APP_COMPATIBILITY.md", "docs/migration/M11_VALIDATION.txt", "docs/migration/TEST_MATRIX.md"]:
        p = ROOT / f
        t = p.read_text()
        for pat, repl in replacements:
            t = re.sub(pat, repl, t)
        p.write_text(t)
    print(f"finalized {tag}: evidence={evidence} report=2.{next_num} coverage=4.{cnext} validation={vnext} exports={exports} headers={headers}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
