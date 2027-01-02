#!/usr/bin/env python3
"""Generate Zig schema-level PER codecs from a compact JSON schema specification."""
from __future__ import annotations
import argparse
import json
import pathlib
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
DEFAULT_SPEC = ROOT / "zig" / "schema" / "asn1_schema_pilot.json"
DEFAULT_OUTPUT = ROOT / "zig" / "proto" / "asn1_schema_pilot_generated.zig"
DEFAULT_CPP_OUTPUT = ROOT / "include" / "srsran" / "asn1" / "generated_schema_adapters.h"


def camel(name: str) -> str:
    return "".join(p[:1].upper() + p[1:] for p in name.split("_") if p)


def ceil_log2(v: int) -> int:
    if v <= 1:
        return 0
    return (v - 1).bit_length()


def validate_choice_schema(schema: dict) -> None:
    if not schema.get("name"):
        raise SystemExit("schema entry missing name")
    choice_nof_types = int(schema["choice_nof_types"])
    branches = schema.get("branches", [])
    if choice_nof_types <= len(branches):
        raise SystemExit(f"{schema['name']}: choice_nof_types must exceed supported branch count")
    for i, br in enumerate(branches):
        nof_types = int(br["nof_types"])
        nof_exts = int(br["nof_exts"])
        if nof_types <= nof_exts or nof_exts < 0:
            raise SystemExit(f"{schema['name']} branch {i}: invalid nof_types/nof_exts")


def emit_choice_schema(schema: dict) -> list[str]:
    validate_choice_schema(schema)
    name = schema["name"]
    tname = camel(name)
    fname = tname[:1].lower() + tname[1:]
    prefix = f"srsran_proto_zig_asn1_schema_{name}"
    choice_bits = ceil_log2(int(schema["choice_nof_types"]))
    branches = schema["branches"]
    lines: list[str] = []
    lines += [
        f"const {tname}Branch = struct {{",
        "    nof_types: u32,",
        "    nof_exts: u32,",
        "};",
        "",
        f"fn {fname}Branch(choice: u32) ?{tname}Branch {{",
        "    return switch (choice) {",
    ]
    for idx, br in enumerate(branches):
        lines.append(
            f"        {idx} => .{{ .nof_types = {int(br['nof_types'])}, .nof_exts = {int(br['nof_exts'])} }},"
        )
    lines += [
        "        else => null,",
        "    };",
        "}",
        "",
        f"fn pack{tname}Enum(state: ?*anyopaque, value: u32, spec: {tname}Branch) c_int {{",
        "    const nof_noext = spec.nof_types - spec.nof_exts;",
        "    if (value >= spec.nof_types) return -1;",
        "    if (value < nof_noext) {",
        "        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(state, 0, 1) != 0) return -1;",
        "        return asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(state, value, ceilLog2(nof_noext));",
        "    }",
        "    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(state, 1, 1) != 0) return -1;",
        "    return asn1_codec.srsran_proto_zig_asn1_pack_norm_small_non_neg_whole_number(state, value - nof_noext);",
        "}",
        "",
        f"fn unpack{tname}Enum(state: ?*anyopaque, spec: {tname}Branch, out: *u32) c_int {{",
        "    const nof_noext = spec.nof_types - spec.nof_exts;",
        "    var ext: u64 = 0;",
        "    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(state, &ext, 1) != 0) return -1;",
        "    var value: u64 = 0;",
        "    if (ext == 0) {",
        "        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(state, &value, ceilLog2(nof_noext)) != 0) return -1;",
        "        if (value >= nof_noext) return -1;",
        "    } else {",
        "        if (asn1_codec.srsran_proto_zig_asn1_unpack_norm_small_non_neg_whole_number(state, &value) != 0) return -1;",
        "        value += nof_noext;",
        "        if (value >= spec.nof_types) return -1;",
        "    }",
        "    out.* = @intCast(value);",
        "    return 0;",
        "}",
        "",
        f"fn pack{tname}Into(state: ?*anyopaque, choice: u32, value: u32) c_int {{",
        f"    const spec = {fname}Branch(choice) orelse return -1;",
        "    if (value >= spec.nof_types) return -1;",
        f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(state, choice, {choice_bits}) != 0) return -1;",
        f"    return pack{tname}Enum(state, value, spec);",
        "}",
        "",
        f"fn unpack{tname}From(state: ?*anyopaque, choice_out: *u32, value_out: *u32) c_int {{",
        "    var choice: u64 = 0;",
        f"    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(state, &choice, {choice_bits}) != 0) return -1;",
        f"    if (choice >= {len(branches)}) return -1;",
        f"    const spec = {fname}Branch(@intCast(choice)) orelse return -1;",
        "    var value: u32 = 0;",
        f"    if (unpack{tname}Enum(state, spec, &value) != 0) return -1;",
        "    choice_out.* = @intCast(choice);",
        "    value_out.* = value;",
        "    return 0;",
        "}",
        "",
        f"pub export fn {prefix}_pack(",
        "    out_opt: ?[*]u8,",
        "    cap: u32,",
        "    choice: u32,",
        "    value: u32,",
        "    out_len_opt: ?*u32,",
        ") callconv(.c) c_int {",
        "    const out = out_opt orelse return -1;",
        "    const out_len = out_len_opt orelse return -1;",
        f"    const spec = {fname}Branch(choice) orelse return -1;",
        "    if (value >= spec.nof_types) return -1;",
        "    var state = BitWriter{ .data = out, .cap = cap, .len = 0, .offset = 0 };",
        "    const st: *anyopaque = @ptrCast(&state);",
        f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, choice, {choice_bits}) != 0) return -1;",
        f"    if (pack{tname}Enum(st, value, spec) != 0) return -1;",
        "    out_len.* = state.len;",
        "    return 0;",
        "}",
        "",
        f"pub export fn {prefix}_unpack(",
        "    in_opt: ?[*]const u8,",
        "    len: u32,",
        "    choice_opt: ?*u32,",
        "    value_opt: ?*u32,",
        ") callconv(.c) c_int {",
        "    const in = in_opt orelse return -1;",
        "    const out_choice = choice_opt orelse return -1;",
        "    const out_value = value_opt orelse return -1;",
        "    var state = BitReader{ .data = in, .len = len, .pos = 0, .offset = 0 };",
        "    const st: *anyopaque = @ptrCast(&state);",
        "    var choice: u64 = 0;",
        f"    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &choice, {choice_bits}) != 0) return -1;",
        f"    if (choice >= {len(branches)}) return -1;",
        f"    const spec = {fname}Branch(@intCast(choice)) orelse return -1;",
        "    var value: u32 = 0;",
        f"    if (unpack{tname}Enum(st, spec, &value) != 0) return -1;",
        "    out_choice.* = @intCast(choice);",
        "    out_value.* = value;",
        "    return 0;",
        "}",
        "",
    ]
    return lines


def validate_sequence_schema(schema: dict) -> None:
    if not schema.get("name"):
        raise SystemExit("sequence schema entry missing name")
    fields = schema.get("fields", [])
    if not fields:
        raise SystemExit(f"{schema['name']}: sequence requires at least one field")
    for i, fld in enumerate(fields):
        ftype = fld.get("type", "integer")
        if ftype not in ("integer", "fixed_octstring", "fixed_bitstring", "presence_guard", "schema"):
            raise SystemExit(f"{schema['name']} field {i}: unsupported sequence field type {ftype}")
        if ftype == "integer":
            lb = int(fld["lb"])
            ub = int(fld["ub"])
            if lb > ub:
                raise SystemExit(f"{schema['name']} field {i}: lb must be <= ub")
        elif ftype in ("fixed_octstring", "fixed_bitstring"):
            if int(fld.get("size", 0)) <= 0:
                raise SystemExit(f"{schema['name']} field {i}: size must be > 0")
            if fld.get("optional", False):
                raise SystemExit(f"{schema['name']} field {i}: optional fixed data is unsupported")
        elif ftype == "schema":
            if not fld.get("schema"):
                raise SystemExit(f"{schema['name']} field {i}: nested schema name missing")


def emit_sequence_schema(schema: dict) -> list[str]:
    validate_sequence_schema(schema)
    name = schema["name"]
    tname = camel(name)
    prefix = f"srsran_proto_zig_asn1_schema_{name}"
    ext_bit = bool(schema.get("extension_bit", False))
    fields = schema["fields"]
    lines: list[str] = []

    def field_type(fld: dict) -> str:
        return fld.get("type", "integer")

    def pack_params() -> list[str]:
        args = []
        if ext_bit:
            args.append("ext: u32")
        for i, fld in enumerate(fields):
            ft = field_type(fld)
            if ft == "integer":
                if fld.get("optional", False):
                    args.append(f"present_{i}: u32")
                args.append(f"value_{i}: i64")
            elif ft in ("fixed_octstring", "fixed_bitstring"):
                args.append(f"data_{i}: ?[*]const u8")
            elif ft == "schema":
                args.append(f"choice_{i}: u32")
                args.append(f"value_{i}: u32")
            else:
                args.append(f"present_{i}: u32")
        return args

    def unpack_params() -> list[str]:
        args = []
        if ext_bit:
            args.append("ext_opt: ?*u32")
        for i, fld in enumerate(fields):
            ft = field_type(fld)
            if ft == "integer":
                if fld.get("optional", False):
                    args.append(f"present_{i}_opt: ?*u32")
                args.append(f"value_{i}_opt: ?*i64")
            elif ft in ("fixed_octstring", "fixed_bitstring"):
                args.append(f"data_{i}_opt: ?[*]u8")
            elif ft == "schema":
                args.append(f"choice_{i}_opt: ?*u32")
                args.append(f"value_{i}_opt: ?*u32")
            else:
                args.append(f"present_{i}_opt: ?*u32")
        return args

    lines += [
        f"pub export fn {prefix}_pack(",
        "    out_opt: ?[*]u8,",
        "    cap: u32,",
    ]
    for arg in pack_params():
        lines.append(f"    {arg},")
    lines += [
        "    out_len_opt: ?*u32,",
        ") callconv(.c) c_int {",
        "    const out = out_opt orelse return -1;",
        "    const out_len = out_len_opt orelse return -1;",
        "    var state = BitWriter{ .data = out, .cap = cap, .len = 0, .offset = 0 };",
        "    const st: *anyopaque = @ptrCast(&state);",
    ]
    if ext_bit:
        lines.append("    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, if (ext != 0) 1 else 0, 1) != 0) return -1;")

    for i, fld in enumerate(fields):
        ft = field_type(fld)
        if ft == "integer":
            lb = int(fld["lb"])
            ub = int(fld["ub"])
            aligned = 1 if fld.get("aligned", False) else 0
            ripple = ub - lb
            optional = bool(fld.get("optional", False))
            has_ext = bool(fld.get("has_ext", False))
            indent = "    "
            if optional:
                lines.append(f"    if (present_{i} != 0) {{")
                indent = "        "
                lines.append(f"{indent}if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, 1, 1) != 0) return -1;")
            if has_ext:
                lines.append(f"{indent}if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, 0, 1) != 0) return -1;")
            lines += [
                f"{indent}if (value_{i} < ({lb}) or value_{i} > ({ub})) return -1;",
                f"{indent}if (asn1_codec.srsran_proto_zig_asn1_pack_constrained_whole_number(st, @intCast(value_{i} - ({lb})), 0, {ripple}, {aligned}) != 0) return -1;",
            ]
            if optional:
                lines += [
                    "    } else {",
                    "        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, 0, 1) != 0) return -1;",
                    "    }",
                ]
        elif ft == "fixed_octstring":
            size = int(fld["size"])
            aligned = bool(fld.get("aligned", False))
            lines.append(f"    const data_{i}_ptr = data_{i} orelse return -1;")
            if aligned and size > 2:
                lines.append("    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_align(st) != 0) return -1;")
            lines += [
                f"    for (0..{size}) |j| {{",
                f"        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, data_{i}_ptr[j], 8) != 0) return -1;",
                "    }",
            ]
        elif ft == "fixed_bitstring":
            size = int(fld["size"])
            aligned = bool(fld.get("aligned", False))
            n_octs = (size + 7) // 8
            last_bits = ((size - 1) % 8) + 1
            lines.append(f"    const data_{i}_ptr = data_{i} orelse return -1;")
            if aligned and size > 16:
                lines.append("    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_align(st) != 0) return -1;")
            lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, data_{i}_ptr[{n_octs - 1}], {last_bits}) != 0) return -1;")
            if n_octs > 1:
                lines += [
                    f"    for (1..{n_octs}) |j| {{",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, data_{i}_ptr[{n_octs - 1} - j], 8) != 0) return -1;",
                    "    }",
                ]
        elif ft == "schema":
            nested = camel(fld["schema"])
            lines += [
                f"    if (pack{nested}Into(st, choice_{i}, value_{i}) != 0) return -1;",
            ]
        else:  # presence_guard
            lines += [
                f"    if (present_{i} != 0) return -1;",
                "    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, 0, 1) != 0) return -1;",
            ]

    lines += [
        "    out_len.* = state.len;",
        "    return 0;",
        "}",
        "",
        f"pub export fn {prefix}_unpack(",
        "    in_opt: ?[*]const u8,",
        "    len: u32,",
    ]
    for arg in unpack_params():
        lines.append(f"    {arg},")
    lines += [
        ") callconv(.c) c_int {",
        "    const in = in_opt orelse return -1;",
        "    var state = BitReader{ .data = in, .len = len, .pos = 0, .offset = 0 };",
        "    const st: *anyopaque = @ptrCast(&state);",
    ]
    if ext_bit:
        lines += [
            "    var ext: u64 = 0;",
            "    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &ext, 1) != 0) return -1;",
            "    const ext_out = ext_opt orelse return -1;",
            "    ext_out.* = @intCast(ext);",
        ]

    for i, fld in enumerate(fields):
        ft = field_type(fld)
        if ft == "integer":
            lb = int(fld["lb"])
            ub = int(fld["ub"])
            aligned = 1 if fld.get("aligned", False) else 0
            ripple = ub - lb
            optional = bool(fld.get("optional", False))
            has_ext = bool(fld.get("has_ext", False))
            lines.append(f"    const value_{i}_out = value_{i}_opt orelse return -1;")
            if optional:
                lines += [
                    f"    const present_{i}_out = present_{i}_opt orelse return -1;",
                    f"    var present_{i}: u64 = 0;",
                    f"    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &present_{i}, 1) != 0) return -1;",
                    f"    present_{i}_out.* = @intCast(present_{i});",
                    f"    if (present_{i} != 0) {{",
                ]
                if has_ext:
                    lines += [
                        "        var ext_flag: u64 = 0;",
                        "        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &ext_flag, 1) != 0) return -1;",
                        "        if (ext_flag != 0) return -1;",
                    ]
                lines += [
                    f"        var delta_{i}: u64 = 0;",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(st, 0, {ripple}, {aligned}, &delta_{i}) != 0) return -1;",
                    f"        value_{i}_out.* = ({lb}) + @as(i64, @intCast(delta_{i}));",
                    "    } else {",
                    f"        value_{i}_out.* = 0;",
                    "    }",
                ]
            else:
                if has_ext:
                    lines += [
                        "    var ext_flag: u64 = 0;",
                        "    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &ext_flag, 1) != 0) return -1;",
                        "    if (ext_flag != 0) return -1;",
                    ]
                lines += [
                    f"    var delta_{i}: u64 = 0;",
                    f"    if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(st, 0, {ripple}, {aligned}, &delta_{i}) != 0) return -1;",
                    f"    value_{i}_out.* = ({lb}) + @as(i64, @intCast(delta_{i}));",
                ]
        elif ft == "fixed_octstring":
            size = int(fld["size"])
            aligned = bool(fld.get("aligned", False))
            lines.append(f"    const data_{i}_out = data_{i}_opt orelse return -1;")
            if aligned and size > 2:
                lines.append("    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_align(st) != 0) return -1;")
            lines += [
                f"    for (0..{size}) |j| {{",
                "        var v: u64 = 0;",
                "        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &v, 8) != 0) return -1;",
                f"        data_{i}_out[j] = @intCast(v);",
                "    }",
            ]
        elif ft == "fixed_bitstring":
            size = int(fld["size"])
            aligned = bool(fld.get("aligned", False))
            n_octs = (size + 7) // 8
            last_bits = ((size - 1) % 8) + 1
            lines.append(f"    const data_{i}_out = data_{i}_opt orelse return -1;")
            if aligned and size > 16:
                lines.append("    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_align(st) != 0) return -1;")
            lines += [
                "    var last: u64 = 0;",
                f"    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &last, {last_bits}) != 0) return -1;",
                f"    data_{i}_out[{n_octs - 1}] = @intCast(last);",
            ]
            if n_octs > 1:
                lines += [
                    f"    for (1..{n_octs}) |j| {{",
                    "        var v: u64 = 0;",
                    "        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &v, 8) != 0) return -1;",
                    f"        data_{i}_out[{n_octs - 1} - j] = @intCast(v);",
                    "    }",
                ]
        elif ft == "schema":
            nested = camel(fld["schema"])
            lines += [
                f"    const choice_{i}_out = choice_{i}_opt orelse return -1;",
                f"    const value_{i}_out = value_{i}_opt orelse return -1;",
                f"    var nested_choice_{i}: u32 = 0;",
                f"    var nested_value_{i}: u32 = 0;",
                f"    if (unpack{nested}From(st, &nested_choice_{i}, &nested_value_{i}) != 0) return -1;",
                f"    choice_{i}_out.* = nested_choice_{i};",
                f"    value_{i}_out.* = nested_value_{i};",
            ]
        else:  # presence_guard
            lines += [
                f"    const present_{i}_out = present_{i}_opt orelse return -1;",
                f"    var present_{i}: u64 = 0;",
                f"    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &present_{i}, 1) != 0) return -1;",
                f"    if (present_{i} != 0) return -1;",
                f"    present_{i}_out.* = 0;",
            ]

    lines += [
        "    return 0;",
        "}",
        "",
    ]
    return lines


def emit_schema(schema: dict) -> list[str]:
    if schema.get("kind", "choice") == "sequence":
        return emit_sequence_schema(schema)
    return emit_choice_schema(schema)


def generate(spec: dict, spec_label: str = "zig/schema/asn1_schema_pilot.json") -> str:
    lines = [
        "// Copyright 2021-2026 Software Radio Systems Limited",
        "// SPDX-License-Identifier: AGPL-3.0-or-later",
        "//",
        f"// GENERATED by scripts/gen_asn1_schema_codec.py from {spec_label}.",
        "// Do not edit by hand; regenerate and commit both the generator inputs and output.",
        "",
        'const asn1_codec = @import("asn1_codec.zig");',
        "",
        "const BitWriter = extern struct {",
        "    data: ?[*]u8,",
        "    cap: u32,",
        "    len: u32,",
        "    offset: u8,",
        "};",
        "",
        "const BitReader = extern struct {",
        "    data: ?[*]const u8,",
        "    len: u32,",
        "    pos: u32,",
        "    offset: u8,",
        "};",
        "",
        "fn ceilLog2(v: u32) u32 {",
        "    if (v <= 1) return 0;",
        "    var x = v - 1;",
        "    var bits: u32 = 0;",
        "    while (x > 0) : (x >>= 1) bits += 1;",
        "    return bits;",
        "}",
        "",
    ]
    for schema in spec.get("schemas", []):
        lines.extend(emit_schema(schema))
    return "\n".join(lines).rstrip() + "\n"


def generate_cpp_adapters(spec: dict, spec_label: str = "zig/schema/asn1_schema_pilot.json") -> str:
    lines = [
        "/*",
        " * Copyright 2021-2026 Software Radio Systems Limited",
        " * SPDX-License-Identifier: AGPL-3.0-or-later",
        " *",
        f" * GENERATED by scripts/gen_asn1_schema_codec.py from {spec_label}.",
        " * Do not edit by hand; regenerate and commit both the generator inputs and output.",
        " */",
        "",
        "#pragma once",
        "",
        '#include "srsran/zig/proto.h"',
        "#include <cstdint>",
        "",
        "namespace srsran::asn1_schema_adapters {",
        "",
    ]

    for schema in spec.get("schemas", []):
        name = schema["name"]
        kind = schema.get("kind", "choice")
        if kind == "choice":
            lines += [
                f"inline int pack_{name}(uint8_t* out, uint32_t cap, uint32_t choice, uint32_t value, uint32_t* out_len)",
                "{",
                f"  return srsran_proto_zig_asn1_schema_{name}_pack(out, cap, choice, value, out_len);",
                "}",
                "",
                f"inline int unpack_{name}(const uint8_t* in, uint32_t len, uint32_t* choice, uint32_t* value)",
                "{",
                f"  return srsran_proto_zig_asn1_schema_{name}_unpack(in, len, choice, value);",
                "}",
                "",
            ]
            continue
        ext_bit = bool(schema.get("extension_bit", False))
        fields = schema.get("fields", [])
        pack_decls, pack_args = ["uint8_t* out", "uint32_t cap"], ["out", "cap"]
        unpack_decls, unpack_args = ["const uint8_t* in", "uint32_t len"], ["in", "len"]
        if ext_bit:
            pack_decls.append("uint32_t ext")
            pack_args.append("ext")
            unpack_decls.append("uint32_t* ext")
            unpack_args.append("ext")
        for i, fld in enumerate(fields):
            ft = fld.get("type", "integer")
            if ft == "integer":
                if fld.get("optional", False):
                    pack_decls += [f"uint32_t present_{i}", f"int64_t value_{i}"]
                    pack_args += [f"present_{i}", f"value_{i}"]
                    unpack_decls += [f"uint32_t* present_{i}", f"int64_t* value_{i}"]
                    unpack_args += [f"present_{i}", f"value_{i}"]
                else:
                    pack_decls.append(f"int64_t value_{i}")
                    pack_args.append(f"value_{i}")
                    unpack_decls.append(f"int64_t* value_{i}")
                    unpack_args.append(f"value_{i}")
            elif ft in ("fixed_octstring", "fixed_bitstring"):
                pack_decls.append(f"const uint8_t* data_{i}")
                pack_args.append(f"data_{i}")
                unpack_decls.append(f"uint8_t* data_{i}")
                unpack_args.append(f"data_{i}")
            elif ft == "schema":
                pack_decls += [f"uint32_t choice_{i}", f"uint32_t value_{i}"]
                pack_args += [f"choice_{i}", f"value_{i}"]
                unpack_decls += [f"uint32_t* choice_{i}", f"uint32_t* value_{i}"]
                unpack_args += [f"choice_{i}", f"value_{i}"]
            else:  # presence_guard
                pack_decls.append(f"uint32_t present_{i}")
                pack_args.append(f"present_{i}")
                unpack_decls.append(f"uint32_t* present_{i}")
                unpack_args.append(f"present_{i}")
        pack_decls.append("uint32_t* out_len")
        pack_args.append("out_len")
        lines += [
            f"inline int pack_{name}(" + ", ".join(pack_decls) + ")",
            "{",
            f"  return srsran_proto_zig_asn1_schema_{name}_pack({', '.join(pack_args)});",
            "}",
            "",
            f"inline int unpack_{name}(" + ", ".join(unpack_decls) + ")",
            "{",
            f"  return srsran_proto_zig_asn1_schema_{name}_unpack({', '.join(unpack_args)});",
            "}",
            "",
        ]

    for extra in spec.get("external_schema_adapters", []):
        name = extra["name"] if isinstance(extra, dict) else extra
        lines += [
            f"inline int pack_{name}(uint8_t* out, uint32_t cap, uint32_t choice, uint32_t value, uint32_t* out_len)",
            "{",
            f"  return srsran_proto_zig_asn1_schema_{name}_pack(out, cap, choice, value, out_len);",
            "}",
            "",
            f"inline int unpack_{name}(const uint8_t* in, uint32_t len, uint32_t* choice, uint32_t* value)",
            "{",
            f"  return srsran_proto_zig_asn1_schema_{name}_unpack(in, len, choice, value);",
            "}",
            "",
        ]

    lines += [
        "} // namespace srsran::asn1_schema_adapters",
        "",
    ]
    return "\n".join(lines)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--spec", type=pathlib.Path, default=DEFAULT_SPEC)
    ap.add_argument("--output", type=pathlib.Path, default=DEFAULT_OUTPUT)
    ap.add_argument("--check", action="store_true")
    ap.add_argument("--cpp-output", type=pathlib.Path, default=None)
    ap.add_argument("--cpp-check", action="store_true")
    args = ap.parse_args()
    spec = json.loads(args.spec.read_text())
    try:
        label = str(args.spec.resolve().relative_to(ROOT))
    except ValueError:
        label = str(args.spec)
    content = generate(spec, label)
    is_default_spec = args.spec.resolve() == DEFAULT_SPEC.resolve()
    emit_cpp = args.cpp_output is not None or is_default_spec or args.cpp_check
    cpp_output = args.cpp_output if args.cpp_output is not None else DEFAULT_CPP_OUTPUT
    cpp_content = generate_cpp_adapters(spec, label) if emit_cpp else ""

    if args.check or args.cpp_check:
        drift = False
        if args.check:
            if args.output.exists() and args.output.read_text() == content:
                print(f"schema codec generated file up to date: {args.output}")
            else:
                print(f"schema codec generated file drift: {args.output}", file=sys.stderr)
                drift = True
        if emit_cpp:
            if cpp_output.exists() and cpp_output.read_text() == cpp_content:
                print(f"schema cpp adapters up to date: {cpp_output}")
            else:
                print(f"schema cpp adapter drift: {cpp_output}", file=sys.stderr)
                drift = True
        return 1 if drift else 0

    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(content)
    print(f"wrote {args.output}: {len(spec.get('schemas', []))} schema(s)")
    if emit_cpp:
        cpp_output.parent.mkdir(parents=True, exist_ok=True)
        cpp_output.write_text(cpp_content)
        print(f"wrote {cpp_output}: {len(spec.get('schemas', []))} schema(s)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
