#!/usr/bin/env python3
"""Extract/fingerprint/verify numeric C++ tables migrated into Zig arrays."""
from __future__ import annotations

import argparse
import hashlib
import json
import re
import sys
from pathlib import Path

NUM_RE = re.compile(r"(?<![A-Za-z0-9_])(-?(?:0[xX][0-9a-fA-F]+|\d+))(?:[uUlL]+)?(?![A-Za-z0-9_])")


def strip_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    text = re.sub(r"//[^\n]*", "", text)
    return text


def parse_numbers(body: str) -> list[int]:
    return [int(tok, 0) for tok in NUM_RE.findall(strip_comments(body))]


def extract_cpp(path: Path, symbol: str) -> list[int]:
    text = path.read_text()
    pat = re.compile(
        r"static\s+constexpr\s+auto\s+"
        + re.escape(symbol)
        + r"\s*=\s*to_array\s*<[^>]+>\s*\(\s*\{(.*?)\}\s*\)\s*;",
        re.S,
    )
    m = pat.search(text)
    if not m:
        raise RuntimeError(f"C++ table {symbol} not found in {path}")
    return parse_numbers(m.group(1))


def extract_zig(path: Path, symbol: str) -> list[int]:
    text = path.read_text()
    pat = re.compile(
        r"const\s+"
        + re.escape(symbol)
        + r"\s*=\s*\[_\]\s*[A-Za-z0-9_\[\]]+\s*\{(.*?)\}\s*;",
        re.S,
    )
    m = pat.search(text)
    if not m:
        raise RuntimeError(f"Zig table {symbol} not found in {path}")
    return parse_numbers(m.group(1))


def fingerprint(values: list[int]) -> str:
    payload = ",".join(str(v) for v in values).encode()
    return hashlib.sha256(payload).hexdigest()


def cmd_extract(args: argparse.Namespace) -> int:
    vals = extract_cpp(Path(args.cpp), args.symbol)
    fp = fingerprint(vals)
    if args.emit_zig:
        print(f"pub const {args.symbol} = [_]{args.zig_type}{{")
        line = "    "
        for i, v in enumerate(vals):
            piece = f"{v}, "
            if len(line) + len(piece) > 100:
                print(line.rstrip())
                line = "    "
            line += piece
        print(line.rstrip())
        print("};")
    print(json.dumps({"cpp_source": str(args.cpp), "cpp_symbol": args.symbol,
                      "count": len(vals), "sha256": fp}, sort_keys=True))
    return 0


def cmd_verify(args: argparse.Namespace) -> int:
    manifest = json.loads(Path(args.manifest).read_text())
    ok = True
    for entry in manifest["tables"]:
        cpp_vals = extract_cpp(Path(entry["cpp_source"]), entry["cpp_symbol"])
        zig_vals = extract_zig(Path(entry["zig_source"]), entry["zig_symbol"])
        cpp_fp = fingerprint(cpp_vals)
        zig_fp = fingerprint(zig_vals)
        matched = cpp_vals == zig_vals
        hashed = zig_fp == entry["sha256"] and cpp_fp == entry["sha256"]
        status = "OK" if (matched and hashed) else "FAIL"
        print(f"{status} {entry['cpp_symbol']} count={len(cpp_vals)} sha256={cpp_fp}"
              f" zig_count={len(zig_vals)} zig_sha256={zig_fp}")
        ok = ok and matched and hashed
    return 0 if ok else 1


def main() -> int:
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest="cmd", required=True)
    ex = sub.add_parser("extract")
    ex.add_argument("--cpp", required=True)
    ex.add_argument("--symbol", required=True)
    ex.add_argument("--emit-zig", action="store_true")
    ex.add_argument("--zig-type", default="u32")
    ex.set_defaults(func=cmd_extract)
    vf = sub.add_parser("verify")
    vf.add_argument("--manifest", required=True)
    vf.set_defaults(func=cmd_verify)
    args = ap.parse_args()
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
