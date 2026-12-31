#!/usr/bin/env python3
"""Generate zig/apps/cpp_build_manifest.txt from a CMake build tree.

The manifest captures the remaining C++ translation units, their compiler flag groups and the
static-archive layout needed by the direct gNB link. It is a build-input snapshot only; the build
driver (scripts/build_gnb_direct.py) invokes the system compiler directly and never runs CMake.
"""
import argparse
import collections
import json
import os
import pathlib
import re
import shlex
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEFAULT_BUILD = ROOT / "build-zig" / "cmake"
DEFAULT_OUTPUT = ROOT / "zig" / "apps" / "cpp_build_manifest.txt"


def normalize_flag(token: str, build_dir: pathlib.Path) -> str:
    token = token.replace(
        str(build_dir / "lib" / "support" / "versioning"), "@GEN@/lib/support/versioning"
    )
    token = token.replace(str(build_dir), "@GEN@")
    token = token.replace(str(ROOT), "@ROOT@")
    return token


def parse_compile_commands(build_dir: pathlib.Path):
    commands_path = build_dir / "compile_commands.json"
    if not commands_path.exists():
        raise SystemExit(f"missing {commands_path}")
    entries = json.loads(commands_path.read_text())
    object_info = {}
    source_combos = {}
    combos = {}
    combo_to_idx = {}

    def combo_index(flags):
        key = tuple(flags)
        idx = combo_to_idx.get(key)
        if idx is None:
            idx = len(combos)
            combos[idx] = flags
            combo_to_idx[key] = idx
        return idx

    for entry in entries:
        toks = shlex.split(entry["command"])
        out = None
        for i, tok in enumerate(toks):
            if tok == "-o" and i + 1 < len(toks):
                out = toks[i + 1]
                break
        if out is None:
            continue
        src = pathlib.Path(entry["file"]).resolve()
        rel = os.path.relpath(src, ROOT)
        if rel.startswith(".."):
            continue
        obj_abs = os.path.normpath(os.path.join(entry["directory"], out))
        flags = []
        i = 1
        while i < len(toks):
            tok = toks[i]
            if tok == "-o":
                i += 2
                continue
            if tok == "-c" or tok == entry["file"]:
                i += 1
                continue
            flags.append(normalize_flag(tok, build_dir))
            i += 1
        idx = combo_index(flags)
        object_info[obj_abs] = (rel, idx)
        source_combos.setdefault(rel, idx)
    return combos, object_info, source_combos


def linked_archives(build_dir: pathlib.Path):
    link_path = build_dir / "apps" / "gnb" / "CMakeFiles" / "gnb.dir" / "link.txt"
    if not link_path.exists():
        raise SystemExit(f"missing {link_path}")
    toks = shlex.split(link_path.read_text())
    try:
        out_idx = toks.index("-o")
    except ValueError:
        raise SystemExit("unexpected gnb link.txt: missing -o")
    archive_tokens = []
    seen = set()
    link_base = build_dir / "apps" / "gnb"
    for tok in toks[out_idx + 2 :]:
        if not tok.endswith(".a") or "/dev/shm/" in tok:
            continue
        path = os.path.normpath(os.path.join(link_base, tok))
        if not path.startswith(str(build_dir) + os.sep):
            continue
        key = os.path.relpath(path, build_dir)
        if key in seen:
            continue
        seen.add(key)
        archive_tokens.append((key, path))
    return archive_tokens


def archive_sources(archive_path: str, object_info):
    parent = os.path.dirname(archive_path)
    stem = os.path.basename(archive_path)[3:-2]
    link_txt = os.path.join(parent, "CMakeFiles", stem + ".dir", "link.txt")
    if not os.path.exists(link_txt):
        raise SystemExit(f"missing archive link.txt: {link_txt}")
    content = pathlib.Path(link_txt).read_text().strip()
    toks = shlex.split(content)
    if not toks or "ar" not in os.path.basename(toks[0]):
        raise SystemExit(f"unexpected archive link command in {link_txt}: {content[:120]}")
    sources = []
    seen = set()
    for tok in toks:
        if not tok.endswith(".o"):
            continue
        obj_abs = os.path.normpath(os.path.join(parent, tok))
        info = object_info.get(obj_abs)
        if info is None:
            raise SystemExit(f"object not present in compile_commands.json: {obj_abs}")
        if info in seen:
            continue
        seen.add(info)
        sources.append(info)
    if not sources:
        raise SystemExit(f"archive has no objects: {archive_path}")
    return sources


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--build-dir", type=pathlib.Path, default=DEFAULT_BUILD)
    parser.add_argument("--output", type=pathlib.Path, default=DEFAULT_OUTPUT)
    args = parser.parse_args()
    build_dir = args.build_dir.resolve()
    output = args.output.resolve()

    combos, object_info, source_combos = parse_compile_commands(build_dir)
    archives = linked_archives(build_dir)
    archive_sources_map = {}
    for key, path in archives:
        archive_sources_map[key] = archive_sources(path, object_info)

    gnb_source = "apps/gnb/gnb.cpp"
    if gnb_source not in source_combos:
        raise SystemExit(f"missing gnb source in compile_commands.json: {gnb_source}")

    lines = []
    total_sources = sum(len(v) for v in archive_sources_map.values()) + 1
    lines.append(
        f"# generated direct-build manifest: {len(combos)} combos, "
        f"{total_sources} target-sources, {len(archives) + 1} archives"
    )
    for idx in sorted(combos):
        lines.append(f"COMBO {idx} {shlex.join(combos[idx])}")
    for key, _ in archives:
        for rel, idx in archive_sources_map[key]:
            lines.append(f"SRC {key} {rel} {idx}")
    lines.append(f"SRC @EXE@ {gnb_source} {source_combos[gnb_source]}")
    for key, _ in archives:
        lines.append(f"ARCHIVE {key}")
    lines.append("ARCHIVE @EXE@")

    output.parent.mkdir(parents=True, exist_ok=True)
    output.write_text("\n".join(lines) + "\n")
    print(
        f"wrote {output}: {len(combos)} combos, {total_sources} target-sources, "
        f"{len(archives) + 1} archives"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
