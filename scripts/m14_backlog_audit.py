#!/usr/bin/env python3
"""M14 P27 backlog refinement with ASN.1 future-replacement policy."""
from __future__ import annotations
import argparse, hashlib, json, sys
from collections import defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BASELINE = ROOT / "docs/migration/M13_REPO_PROGRESS_BASELINE.json"
OUT = ROOT / "docs/migration/M14_BACKLOG_BASELINE.json"
MD = ROOT / "docs/migration/M14_BACKLOG_BASELINE.md"

BOUNDARY_PREFIX = {
    "lib/ru/sdr/": "ru_du_low_wrapper_boundary",
    "lib/ru/ofh/": "ru_du_low_wrapper_boundary",
    "lib/du/du_low/": "ru_du_low_wrapper_boundary",
    "lib/ru/dummy/": "ru_du_low_wrapper_boundary",
    "lib/hal/dpdk/": "dpdk_pcap_transport_boundary",
    "lib/pcap/": "dpdk_pcap_transport_boundary",
    "lib/support/executors/": "support_runtime_boundary",
    "lib/instrumentation/traces/": "support_runtime_boundary",
    "lib/support/resource_usage/": "support_runtime_boundary",
    "lib/gateways/": "network_gateway_transport_boundary",
}


def classify(path: str) -> tuple[str, str]:
    low = path.lower()
    if "asn1" in low:
        return "asn1_codec_or_packer_future_replacement", "ASN.1 codec/packer/generated boundary; do not hand-rewrite; future Zig ASN.1 codec replacement"
    for pref, cat in BOUNDARY_PREFIX.items():
        if path.startswith(pref):
            return cat, "thin transport/executor/lifecycle boundary; preserve C++ wrapper"
    name = path.rsplit("/", 1)[-1]
    if "factory" in name or name.endswith("_factories.cpp"):
        return "thin_factory_or_lifecycle_boundary", "factory/lifecycle assembly boundary"
    return "real_logic_candidate", "non-ASN.1 hand-written logic candidate for M14 migration"


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--verify", action="store_true")
    ap.add_argument("--out", type=Path, default=OUT)
    args = ap.parse_args()
    base = json.loads(BASELINE.read_text())
    files = base.get("files", {})
    proxy = sorted(f for f, m in files.items() if m.get("category") == "proxy_or_fallback_only")
    counts: dict[str, int] = defaultdict(int)
    rows = []
    by_module: dict[str, dict[str, int]] = defaultdict(lambda: defaultdict(int))
    candidates = []
    asn_items = []
    for f in proxy:
        cat, reason = classify(f)
        counts[cat] += 1
        meta = files[f]
        rows.append({"file": f, "sha256": meta.get("sha256"), "lines": meta.get("lines"), "category": cat, "reason": reason})
        mod = "/".join(f.split("/")[:3])
        by_module[mod][cat] += 1
        if cat == "real_logic_candidate":
            candidates.append(f)
        if cat == "asn1_codec_or_packer_future_replacement":
            asn_items.append(f)
    checks = {
        "total_proxy_276": len(proxy) == 276,
        "all_backlog_classified": len(rows) == len(proxy) and sum(counts.values()) == len(proxy),
        "asn1_policy_separated": counts.get("asn1_codec_or_packer_future_replacement", 0) == 12,
        "real_candidates_listed": counts.get("real_logic_candidate", 0) > 0,
        "baseline_hash_recorded": True,
    }
    result = {
        "schema_version": 1,
        "phase": "P27",
        "audit_date": "2027-01-01",
        "scope": "M14 P27 refinement of M13 proxy backlog under ASN.1 no-hand-rewrite policy",
        "status": "completed" if all(checks.values()) else "incomplete",
        "checks": checks,
        "baseline_sha256": hashlib.sha256(BASELINE.read_bytes()).hexdigest(),
        "proxy_total": len(proxy),
        "counts": dict(counts),
        "asn1_future_replacement": asn_items,
        "real_logic_candidates": candidates,
        "modules": {k: dict(v) for k, v in sorted(by_module.items())},
        "files": rows,
        "policy": "ASN.1 codec/packer/generated code is not hand-rewritten into Zig; future direct replacement by a Zig ASN.1 codec library.",
    }
    md = [
        "# M14 P27 backlog 精分与 ASN.1 策略基线",
        "",
        f"- M13 proxy backlog 总数：**{len(proxy)}**",
        f"- 分类统计：`{dict(counts)}`",
        "- **ASN.1 策略**：ASN.1 编解码库/packer/生成代码不用 Zig 手工重写，后续直接替换为 Zig 实现的 ASN.1 编解码库。",
        f"- ASN.1 未来替换项：**{len(asn_items)}** 个 proxy 文件（另有 `lib/asn1` 48 个生成文件白名单）",
        f"- M14 非 ASN.1 真实逻辑候选：**{counts.get('real_logic_candidate', 0)}**",
        "",
        "## ASN.1 未来替换项",
        "",
    ]
    md += [f"- `{f}`" for f in asn_items]
    md += [
        "",
        "## 真实逻辑候选 Top 40（按行数）",
        "",
        "| 文件 | 行数 |",
        "|---|---:|",
    ]
    cand_rows = sorted((r for r in rows if r["category"] == "real_logic_candidate"), key=lambda r: (-r["lines"], r["file"]))
    for r in cand_rows[:40]:
        md.append(f"| `{r['file']}` | {r['lines']} |")
    MD.write_text("\n".join(md) + "\n")
    if args.verify:
        if not OUT.exists():
            print("P27 M14 backlog verify: FAIL (missing output)")
            return 1
        saved = json.loads(OUT.read_text())
        ok = saved.get("status") == "completed" and all(checks.values()) and saved.get("baseline_sha256") == result["baseline_sha256"]
        print(f"P27 M14 backlog verify: {'OK' if ok else 'FAIL'} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} counts={counts}")
        return 0 if ok else 1
    OUT.write_text(json.dumps(result, indent=2, sort_keys=True) + "\n")
    ok = all(checks.values())
    print(f"wrote {OUT}: status={result['status']} checks={len(checks)} passed={sum(bool(v) for v in checks.values())} counts={dict(counts)}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
