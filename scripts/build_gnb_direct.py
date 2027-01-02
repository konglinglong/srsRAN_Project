#!/usr/bin/env python3
"""Direct gNB build driver used by `zig build gnb`.

Compiles the remaining C++ translation units directly with the system compiler (ccache-backed) and links the
final gnb with the Zig static libraries, without invoking CMake.
"""
import concurrent.futures
import hashlib
import os
import pathlib
import re
import shlex
import subprocess
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
MANIFEST = ROOT / "zig" / "apps" / "cpp_build_manifest.txt"
OUT = ROOT / "zig-out" / "gnb-cpp"
GEN = OUT / "gen"
OBJ = OUT / "obj"
LIB = OUT / "libgnb_cpp.a"
BIN = ROOT / "zig-out" / "bin" / "gnb"

ZIG_LIBS = [
    "libsrslog_zig.a",
    "libsrsran_apps_zig.a",
    "libsrsran_config_zig.a",
    "libsrsran_fapi_zig.a",
    "libsrsran_mac_zig.a",
    "libsrsran_ofh_zig.a",
    "libsrsran_pcap_zig.a",
    "libsrsran_phy_zig.a",
    "libsrsran_proto_zig.a",
    "libsrsran_radio_zig.a",
    "libsrsran_ran_zig.a",
    "libsrsran_support_zig.a",
    "libsrsran_up_zig.a",
    "libsrsvec_zig.a",
]

# Linker wrap flags for the Zig PER codec bridge (must match lib/asn1/CMakeLists.txt).
ZIG_ASN1_WRAP_FLAGS = [
    "-Wl,--wrap=_ZN4asn17bit_ref4packEmj",
    "-Wl,--wrap=_ZN4asn111pack_lengthERNS_7bit_refEjb",
    "-Wl,--wrap=_ZN4asn113unpack_lengthERjRNS_8cbit_refEb",
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIbEENS_11SRSASN_CODEERT_j",
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIhEENS_11SRSASN_CODEERT_j",
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackItEENS_11SRSASN_CODEERT_j",
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIjEENS_11SRSASN_CODEERT_j",
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackImEENS_11SRSASN_CODEERT_j",
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIaEENS_11SRSASN_CODEERT_j",
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIsEENS_11SRSASN_CODEERT_j",
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIiEENS_11SRSASN_CODEERT_j",
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIlEENS_11SRSASN_CODEERT_j",
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIaEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b",
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIhEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b",
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIsEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b",
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberItEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b",
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIiEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b",
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIjEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b",
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIlEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b",
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberImEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b",
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIaEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b",
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIhEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b",
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIsEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b",
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberItEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b",
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIiEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b",
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIjEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b",
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIlEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b",
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberImEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b",
    "-Wl,--wrap=_ZN4asn136pack_norm_small_non_neg_whole_numberIhEENS_11SRSASN_CODEERNS_7bit_refET_",
    "-Wl,--wrap=_ZN4asn136pack_norm_small_non_neg_whole_numberItEENS_11SRSASN_CODEERNS_7bit_refET_",
    "-Wl,--wrap=_ZN4asn136pack_norm_small_non_neg_whole_numberIjEENS_11SRSASN_CODEERNS_7bit_refET_",
    "-Wl,--wrap=_ZN4asn136pack_norm_small_non_neg_whole_numberImEENS_11SRSASN_CODEERNS_7bit_refET_",
    "-Wl,--wrap=_ZN4asn138unpack_norm_small_non_neg_whole_numberIhEENS_11SRSASN_CODEERT_RNS_8cbit_refE",
    "-Wl,--wrap=_ZN4asn138unpack_norm_small_non_neg_whole_numberItEENS_11SRSASN_CODEERT_RNS_8cbit_refE",
    "-Wl,--wrap=_ZN4asn138unpack_norm_small_non_neg_whole_numberIjEENS_11SRSASN_CODEERT_RNS_8cbit_refE",
    "-Wl,--wrap=_ZN4asn138unpack_norm_small_non_neg_whole_numberImEENS_11SRSASN_CODEERT_RNS_8cbit_refE",
    "-Wl,--wrap=_ZN4asn19pack_enumERNS_7bit_refEjj",
    "-Wl,--wrap=_ZN4asn19pack_enumERNS_7bit_refEjjj",
    "-Wl,--wrap=_ZN4asn19pack_enumERNS_7bit_refEjjjb",
    "-Wl,--wrap=_ZN4asn111unpack_enumEjjbRNS_8cbit_refE",
]

SYSTEM_LIBS = [
    "/usr/lib/x86_64-linux-gnu/libdw.so",
    "-ldl",
    "/usr/lib/x86_64-linux-gnu/libuhd.so",
    "/usr/lib/x86_64-linux-gnu/libzmq.so",
    "/usr/lib/x86_64-linux-gnu/libmbedcrypto.so",
    "/usr/lib/x86_64-linux-gnu/libfftw3f.so",
    "/usr/lib/x86_64-linux-gnu/libsctp.so",
    "-latomic",
    "-lyaml-cpp",
    "/usr/lib/x86_64-linux-gnu/libdw.so",
]


def generate_headers() -> None:
    GEN.mkdir(parents=True, exist_ok=True)
    version_dir = GEN / "lib" / "support" / "versioning"
    version_dir.mkdir(parents=True, exist_ok=True)

    def write_if_changed(path: pathlib.Path, content: str) -> None:
        if path.exists() and path.read_text() == content:
            return
        path.write_text(content)

    version_tpl = (ROOT / "lib/support/versioning/version_info.h.in").read_text()
    write_if_changed(
        version_dir / "version_info.h",
        version_tpl.replace("@SRSRAN_VERSION_STRING@", "25.10.0"),
    )

    hashes_tpl = (ROOT / "lib/support/versioning/hashes.h.in").read_text()
    branch = subprocess.check_output(
        ["git", "rev-parse", "--abbrev-ref", "HEAD"], cwd=ROOT, text=True
    ).strip()
    commit = subprocess.check_output(
        ["git", "log", "-1", "--format=%h"], cwd=ROOT, text=True
    ).strip()
    write_if_changed(
        GEN / "hashes.h",
        hashes_tpl.replace("@GIT_COMMIT_HASH@", commit).replace("@GIT_BRANCH@", branch),
    )


def parse_manifest():
    combos = {}
    target_sources = {}
    archives = []
    for line in MANIFEST.read_text().splitlines():
        if not line or line.startswith("#"):
            continue
        parts = line.split()
        if parts[0] == "COMBO":
            combos[int(parts[1])] = shlex.split(line.split(None, 2)[2])
        elif parts[0] == "SRC":
            target, rel, idx = parts[1], parts[2], int(parts[3])
            target_sources.setdefault(target, []).append((rel, idx))
        elif parts[0] == "ARCHIVE":
            archives.append(parts[1])
    return combos, target_sources, archives


def compile_one(item):
    rel, combo_idx, combo_flags, gen_mtime, manifest_mtime = item
    src = ROOT / rel
    if not src.exists():
        return (rel, "missing", "")
    ext = src.suffix
    obj_name = hashlib.sha1(f"{rel}:{combo_idx}".encode()).hexdigest()[:20] + ".o"
    obj = OBJ / obj_name
    if obj.exists():
        obj_mtime = obj.stat().st_mtime
        if obj_mtime >= max(src.stat().st_mtime, gen_mtime, manifest_mtime):
            return (rel, "skip", "")

    flags = []
    for tok in combo_flags:
        tok = tok.replace("@ROOT@", str(ROOT)).replace("@GEN@", str(GEN))
        flags.append(tok)
    if ext == ".c":
        compiler = ["/usr/bin/ccache", "/usr/bin/cc"]
    else:
        compiler = ["/usr/bin/ccache", "/usr/bin/c++"]
    cmd = compiler + flags + ["-o", str(obj), "-c", str(src)]
    proc = subprocess.run(cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if proc.returncode != 0:
        return (rel, "fail", proc.stdout)
    return (rel, "compile", "")


def main() -> int:
    zig_lib_overrides = {}
    args = sys.argv[1:]
    idx = 0
    while idx < len(args):
        arg = args[idx]
        if arg.startswith("--zig-lib="):
            path = arg.split("=", 1)[1]
        elif arg == "--zig-lib" and idx + 1 < len(args):
            idx += 1
            path = args[idx]
        else:
            idx += 1
            continue
        zig_lib_overrides[os.path.basename(path)] = path
        idx += 1
    generate_headers()
    combos, target_sources, archives = parse_manifest()
    OBJ.mkdir(parents=True, exist_ok=True)
    LIB_DIR = OUT / "lib"
    LIB_DIR.mkdir(parents=True, exist_ok=True)
    gen_mtime = max(
        (GEN / "hashes.h").stat().st_mtime,
        (GEN / "lib/support/versioning/version_info.h").stat().st_mtime,
    )
    manifest_mtime = MANIFEST.stat().st_mtime
    unique_sources = list(dict.fromkeys(source for entries in target_sources.values() for source in entries))
    tasks = [
        (rel, idx, combos[idx], gen_mtime, manifest_mtime) for rel, idx in unique_sources
    ]
    workers = min(8, os.cpu_count() or 4)
    failed = []
    counts = {"compile": 0, "skip": 0, "fail": 0, "missing": 0}
    with concurrent.futures.ThreadPoolExecutor(max_workers=workers) as pool:
        for rel, status, out in pool.map(compile_one, tasks):
            counts[status] += 1
            if status == "fail":
                failed.append((rel, out))
    if failed:
        for rel, out in failed[:5]:
            print(f"COMPILE FAILED {rel}\n{out}\n", file=sys.stderr)
        print(f"compile failures: {len(failed)}, counts={counts}", file=sys.stderr)
        return 1
    if counts["missing"]:
        print("missing source files", file=sys.stderr)
        return 1

    def obj_path(rel, idx):
        return OBJ / (hashlib.sha1(f"{rel}:{idx}".encode()).hexdigest()[:20] + ".o")

    archive_paths = []
    for target in archives:
        entries = target_sources.get(target, [])
        if not entries:
            print(f"empty archive target {target}", file=sys.stderr)
            return 1
        archive = LIB_DIR / (hashlib.sha1(target.encode()).hexdigest()[:16] + ".a")
        objs = sorted({str(obj_path(rel, idx)) for rel, idx in entries})
        need = not archive.exists() or archive.stat().st_mtime < manifest_mtime
        if not need:
            am = archive.stat().st_mtime
            need = any(pathlib.Path(o).stat().st_mtime > am for o in objs)
        if need:
            if archive.exists():
                archive.unlink()
            subprocess.run(["/usr/bin/ar", "rcs", str(archive)] + objs, cwd=ROOT, check=True)
        archive_paths.append(str(archive))

    zig_libs = [
        zig_lib_overrides.get(name, str(ROOT / "zig-out" / "lib" / name)) for name in ZIG_LIBS
    ]
    for path in zig_libs:
        if not pathlib.Path(path).exists():
            print(f"missing Zig library: {path}", file=sys.stderr)
            return 1

    main_obj = OUT / "gnb_main.o"
    zig_exe = "zig"
    subprocess.run(
        [zig_exe, "build-obj", "-OReleaseFast", "-fPIC", "-fno-entry", "-lc",
         "-femit-bin=" + str(main_obj),
         str(ROOT / "zig" / "apps" / "gnb_main.zig")],
        cwd=ROOT, check=True,
    )

    BIN.parent.mkdir(parents=True, exist_ok=True)
    link_cmd = (
        ["/usr/bin/c++", "-o", str(BIN), str(main_obj)]
        + ZIG_ASN1_WRAP_FLAGS
        + ["-Wl,--start-group"]
        + archive_paths
        + zig_libs
        + ["-Wl,--end-group"]
        + SYSTEM_LIBS
    )
    proc = subprocess.run(link_cmd, cwd=ROOT, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    if proc.returncode != 0:
        print(proc.stdout, file=sys.stderr)
        return proc.returncode
    compat_bin = ROOT / "build" / "apps" / "gnb" / "gnb"
    compat_bin.parent.mkdir(parents=True, exist_ok=True)
    compat_bin.write_bytes(BIN.read_bytes())
    compat_bin.chmod(0o755)
    print(
        f"built {BIN} ({counts['compile']} compiled, {counts['skip']} cached, "
        f"{len(unique_sources)} objects, {len(archives)} archives)"
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
