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
        if ftype not in ("integer", "fixed_octstring", "fixed_bitstring", "presence_guard", "schema",
                         "variable_octstring", "variable_bitstring", "seq_of", "ie_container"):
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
        elif ftype == "variable_octstring":
            if fld.get("optional", False):
                raise SystemExit(f"{schema['name']} field {i}: optional variable octstring is unsupported")
            if not fld.get("unbounded", False):
                lb = int(fld.get("lb", 0))
                ub = int(fld.get("ub", 0))
                if lb < 0 or ub < lb or ub >= 65536:
                    raise SystemExit(f"{schema['name']} field {i}: invalid bounded octstring range [{lb}, {ub}]")
        elif ftype == "variable_bitstring":
            if fld.get("optional", False):
                raise SystemExit(f"{schema['name']} field {i}: optional variable bitstring is unsupported")
            unbounded = bool(fld.get("unbounded", False))
            if unbounded and fld.get("aligned", False):
                raise SystemExit(f"{schema['name']} field {i}: aligned unbounded bitstring is unsupported")
            if fld.get("has_ext", False) and unbounded:
                raise SystemExit(f"{schema['name']} field {i}: extensible unbounded bitstring is unsupported")
            if not unbounded:
                lb = int(fld.get("lb", 0))
                ub = int(fld.get("ub", 0))
                if lb < 0 or ub <= lb or ub >= 65536:
                    raise SystemExit(f"{schema['name']} field {i}: invalid bounded bitstring range [{lb}, {ub}]")
        elif ftype == "seq_of":
            lb = int(fld.get("lb", 0))
            ub = int(fld.get("ub", 0))
            if lb < 0 or ub < lb:
                raise SystemExit(f"{schema['name']} field {i}: invalid seq_of bounds [{lb}, {ub}]")
            item = fld.get("item")
            if not isinstance(item, dict):
                raise SystemExit(f"{schema['name']} field {i}: seq_of item spec missing")
            itype = item.get("type", "integer")
            if itype == "integer":
                ilb = int(item.get("lb", 0))
                iub = int(item.get("ub", 0))
                if ilb < 0 or iub < ilb or iub > (1 << 62):
                    raise SystemExit(f"{schema['name']} field {i}: invalid seq_of integer range [{ilb}, {iub}]")
            elif itype == "schema":
                if not item.get("schema"):
                    raise SystemExit(f"{schema['name']} field {i}: seq_of nested schema missing")
            else:
                raise SystemExit(f"{schema['name']} field {i}: unsupported seq_of item type {itype}")
        elif ftype == "ie_container":
            items = fld.get("items")
            if not isinstance(items, list) or not items:
                raise SystemExit(f"{schema['name']} field {i}: ie_container items missing")
            for j, item in enumerate(items):
                if not (0 <= int(item.get("id", -1)) <= 65535):
                    raise SystemExit(f"{schema['name']} field {i} item {j}: invalid id")
                if not (0 <= int(item.get("crit", -1)) <= 2):
                    raise SystemExit(f"{schema['name']} field {i} item {j}: invalid crit")
                vt = item.get("value", {}).get("type")
                if vt not in ("integer", "fixed_octstring", "fixed_bitstring"):
                    raise SystemExit(f"{schema['name']} field {i} item {j}: unsupported value type {vt}")


def emit_sequence_schema(schema: dict, schemas: dict) -> list[str]:
    validate_sequence_schema(schema)
    name = schema["name"]
    tname = camel(name)
    prefix = f"srsran_proto_zig_asn1_schema_{name}"
    ext_bit = bool(schema.get("extension_bit", False))
    fields = schema["fields"]
    lines: list[str] = []

    def field_type(fld: dict) -> str:
        return fld.get("type", "integer")

    def nested_sequence_target(fld: dict):
        target = schemas.get(fld.get("schema"))
        if target is None:
            raise SystemExit(f"{name}: nested schema {fld.get('schema')} not defined")
        if target.get("kind", "choice") != "sequence":
            return None
        return target

    def flatten_nested_pack(prefix: str, target: dict):
        decls: list[str] = []
        args: list[str] = []
        if target.get("extension_bit", False):
            decls.append(f"{prefix}_ext: u32")
            args.append(f"{prefix}_ext")
        for j, cf in enumerate(target.get("fields", [])):
            ft = cf.get("type", "integer")
            cp = f"{prefix}_{j}"
            if ft == "integer":
                if cf.get("optional", False) or cf.get("has_ext", False):
                    raise SystemExit(f"{name}: nested sequence integer {cp} optional/has_ext unsupported")
                decls.append(f"{cp}_value: i64")
                args.append(f"{cp}_value")
            elif ft == "schema":
                t2 = schemas.get(cf.get("schema"))
                if t2 is None:
                    raise SystemExit(f"{name}: nested schema {cf.get('schema')} not defined")
                kind = t2.get("kind", "choice")
                if kind == "choice":
                    decls += [f"{cp}_choice: u32", f"{cp}_value: u32"]
                    args += [f"{cp}_choice", f"{cp}_value"]
                elif kind == "sequence":
                    d, a = flatten_nested_pack(cp, t2)
                    decls += d
                    args += a
                else:
                    raise SystemExit(f"{name}: unsupported nested schema kind {kind} at {cp}")
            else:
                raise SystemExit(f"{name}: nested sequence field type {ft} unsupported at {cp}")
        return decls, args

    def flatten_nested_unpack(prefix: str, target: dict):
        decls: list[str] = []
        args: list[str] = []
        if target.get("extension_bit", False):
            decls.append(f"{prefix}_ext_opt: ?*u32")
            args.append(f"{prefix}_ext_opt")
        for j, cf in enumerate(target.get("fields", [])):
            ft = cf.get("type", "integer")
            cp = f"{prefix}_{j}"
            if ft == "integer":
                if cf.get("optional", False) or cf.get("has_ext", False):
                    raise SystemExit(f"{name}: nested sequence integer {cp} optional/has_ext unsupported")
                decls.append(f"{cp}_value_opt: ?*i64")
                args.append(f"{cp}_value_opt")
            elif ft == "schema":
                t2 = schemas.get(cf.get("schema"))
                if t2 is None:
                    raise SystemExit(f"{name}: nested schema {cf.get('schema')} not defined")
                kind = t2.get("kind", "choice")
                if kind == "choice":
                    decls += [f"{cp}_choice_opt: ?*u32", f"{cp}_value_opt: ?*u32"]
                    args += [f"{cp}_choice_opt", f"{cp}_value_opt"]
                elif kind == "sequence":
                    d, a = flatten_nested_unpack(cp, t2)
                    decls += d
                    args += a
                else:
                    raise SystemExit(f"{name}: unsupported nested schema kind {kind} at {cp}")
            else:
                raise SystemExit(f"{name}: nested sequence field type {ft} unsupported at {cp}")
        return decls, args

    def emit_nested_pack(prefix: str, target: dict) -> list[str]:
        out: list[str] = []
        if target.get("extension_bit", False):
            out.append(f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, if ({prefix}_ext != 0) 1 else 0, 1) != 0) return -1;")
        for j, cf in enumerate(target.get("fields", [])):
            ft = cf.get("type", "integer")
            cp = f"{prefix}_{j}"
            if ft == "integer":
                lb = int(cf["lb"])
                ub = int(cf["ub"])
                aligned = 1 if cf.get("aligned", False) else 0
                ripple = ub - lb
                out += [
                    f"    if ({cp}_value < ({lb}) or {cp}_value > ({ub})) return -1;",
                    f"    if (asn1_codec.srsran_proto_zig_asn1_pack_constrained_whole_number(st, @intCast({cp}_value - ({lb})), 0, {ripple}, {aligned}) != 0) return -1;",
                ]
            elif ft == "schema":
                t2 = schemas.get(cf.get("schema"))
                kind = t2.get("kind", "choice")
                if kind == "choice":
                    nested = camel(cf["schema"])
                    out.append(f"    if (pack{nested}Into(st, {cp}_choice, {cp}_value) != 0) return -1;")
                elif kind == "sequence":
                    out.extend(emit_nested_pack(cp, t2))
        return out

    def emit_nested_unpack(prefix: str, target: dict) -> list[str]:
        out: list[str] = []
        if target.get("extension_bit", False):
            out += [
                f"    const {prefix}_ext_out = {prefix}_ext_opt orelse return -1;",
                f"    var {prefix}_ext_val: u64 = 0;",
                f"    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &{prefix}_ext_val, 1) != 0) return -1;",
                f"    {prefix}_ext_out.* = @intCast({prefix}_ext_val);",
            ]
        for j, cf in enumerate(target.get("fields", [])):
            ft = cf.get("type", "integer")
            cp = f"{prefix}_{j}"
            if ft == "integer":
                lb = int(cf["lb"])
                ub = int(cf["ub"])
                aligned = 1 if cf.get("aligned", False) else 0
                ripple = ub - lb
                out += [
                    f"    const {cp}_value_out = {cp}_value_opt orelse return -1;",
                    f"    var {cp}_delta: u64 = 0;",
                    f"    if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(st, 0, {ripple}, {aligned}, &{cp}_delta) != 0) return -1;",
                    f"    {cp}_value_out.* = ({lb}) + @as(i64, @intCast({cp}_delta));",
                ]
            elif ft == "schema":
                t2 = schemas.get(cf.get("schema"))
                kind = t2.get("kind", "choice")
                if kind == "choice":
                    nested = camel(cf["schema"])
                    out += [
                        f"    const {cp}_choice_out = {cp}_choice_opt orelse return -1;",
                        f"    const {cp}_value_out = {cp}_value_opt orelse return -1;",
                        f"    var {cp}_choice_val: u32 = 0;",
                        f"    var {cp}_value_val: u32 = 0;",
                        f"    if (unpack{nested}From(st, &{cp}_choice_val, &{cp}_value_val) != 0) return -1;",
                        f"    {cp}_choice_out.* = {cp}_choice_val;",
                        f"    {cp}_value_out.* = {cp}_value_val;",
                    ]
                elif kind == "sequence":
                    out.extend(emit_nested_unpack(cp, t2))
        return out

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
                target = nested_sequence_target(fld)
                if target is None:
                    args.append(f"choice_{i}: u32")
                    args.append(f"value_{i}: u32")
                else:
                    decls, _ = flatten_nested_pack(f"nested_{i}", target)
                    args.extend(decls)
            elif ft in ("variable_octstring", "variable_bitstring"):
                args.append(f"data_{i}: ?[*]const u8")
                args.append(f"len_{i}: u32")
            elif ft == "seq_of":
                itype = fld["item"].get("type", "integer")
                if itype == "integer":
                    args.append(f"items_{i}: ?[*]const i64")
                    args.append(f"count_{i}: u32")
                else:
                    args.append(f"choice_{i}: ?[*]const u32")
                    args.append(f"value_{i}: ?[*]const u32")
                    args.append(f"count_{i}: u32")
            elif ft == "ie_container":
                for j, item in enumerate(fld["items"]):
                    vt = item["value"]["type"]
                    if vt == "integer":
                        args.append(f"ie_{i}_{j}_value: i64")
                    else:
                        args.append(f"ie_{i}_{j}_data: ?[*]const u8")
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
                target = nested_sequence_target(fld)
                if target is None:
                    args.append(f"choice_{i}_opt: ?*u32")
                    args.append(f"value_{i}_opt: ?*u32")
                else:
                    decls, _ = flatten_nested_unpack(f"nested_{i}", target)
                    args.extend(decls)
            elif ft in ("variable_octstring", "variable_bitstring"):
                args.append(f"data_{i}_opt: ?[*]u8")
                args.append(f"cap_{i}: u32")
                args.append(f"len_{i}_opt: ?*u32")
            elif ft == "seq_of":
                itype = fld["item"].get("type", "integer")
                if itype == "integer":
                    args.append(f"items_{i}_opt: ?[*]i64")
                    args.append(f"cap_{i}: u32")
                    args.append(f"count_{i}_opt: ?*u32")
                else:
                    args.append(f"choice_{i}_opt: ?[*]u32")
                    args.append(f"value_{i}_opt: ?[*]u32")
                    args.append(f"cap_{i}: u32")
                    args.append(f"count_{i}_opt: ?*u32")
            elif ft == "ie_container":
                for j, item in enumerate(fld["items"]):
                    vt = item["value"]["type"]
                    if vt == "integer":
                        args.append(f"ie_{i}_{j}_value_opt: ?*i64")
                    else:
                        args.append(f"ie_{i}_{j}_data_opt: ?[*]u8")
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
            target = nested_sequence_target(fld)
            if target is None:
                nested = camel(fld["schema"])
                lines += [
                    f"    if (pack{nested}Into(st, choice_{i}, value_{i}) != 0) return -1;",
                ]
            else:
                lines.extend(emit_nested_pack(f"nested_{i}", target))
        elif ft == "variable_octstring":
            unbounded = bool(fld.get("unbounded", False))
            aligned = 1 if fld.get("aligned", False) else 0
            lines += [f"    const data_{i}_ptr = data_{i} orelse return -1;"]
            if unbounded:
                lines += [
                    f"    if (asn1_codec.srsran_proto_zig_asn1_pack_length_determinant(st, len_{i}, {aligned}) != 0) return -1;",
                ]
            else:
                lb = int(fld.get("lb", 0))
                ub = int(fld.get("ub", 0))
                lines += [
                    f"    if (len_{i} < ({lb}) or len_{i} > ({ub})) return -1;",
                    f"    if (asn1_codec.srsran_proto_zig_asn1_pack_constrained_whole_number(st, len_{i}, {lb}, {ub}, {aligned}) != 0) return -1;",
                ]
            if aligned:
                lines.append("    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_align(st) != 0) return -1;")
            lines += [
                f"    for (0..len_{i}) |j| {{",
                f"        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, data_{i}_ptr[j], 8) != 0) return -1;",
                "    }",
            ]
        elif ft == "variable_bitstring":
            unbounded = bool(fld.get("unbounded", False))
            aligned = bool(fld.get("aligned", False))
            has_ext = bool(fld.get("has_ext", False))
            lb = int(fld.get("lb", 0))
            ub = int(fld.get("ub", 0))
            lines += [f"    const data_{i}_ptr = data_{i} orelse return -1;"]
            if has_ext:
                lines += [
                    f"    const within_{i} = len_{i} >= ({lb}) and len_{i} <= ({ub});",
                    f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, if (within_{i}) @as(u64, 0) else @as(u64, 1), 1) != 0) return -1;",
                ]
            else:
                lines.append(f"    if (len_{i} < ({lb}) or len_{i} > ({ub})) return -1;")
            lines.append(f"    if (len_{i} == 0) return -1;")
            if unbounded:
                lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_pack_length_determinant(st, len_{i}, 0) != 0) return -1;")
            else:
                len_bits = ceil_log2(ub - lb)
                indent = "        " if has_ext else "    "
                if has_ext:
                    lines.append(f"    if (within_{i}) {{")
                if len_bits > 0:
                    lines.append(f"{indent}if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, len_{i} - ({lb}), {len_bits}) != 0) return -1;")
                if aligned:
                    lines.append(f"{indent}if (asn1_codec.srsran_proto_zig_asn1_bit_writer_align(st) != 0) return -1;")
                if has_ext:
                    lines.append("    } else {")
                    lines.append(f"        if (asn1_codec.srsran_proto_zig_asn1_pack_length_determinant(st, len_{i}, 0) != 0) return -1;")
                    lines.append("    }")
            if aligned and (lb != ub or ub > 16):
                lines.append("    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_align(st) != 0) return -1;")
            lines += [
                f"    const n_octs_{i}: u32 = (len_{i} + 7) / 8;",
                f"    const last_bits_{i}: u32 = ((len_{i} - 1) % 8) + 1;",
                f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, data_{i}_ptr[n_octs_{i} - 1], last_bits_{i}) != 0) return -1;",
                f"    for (1..n_octs_{i}) |j| {{",
                f"        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, data_{i}_ptr[n_octs_{i} - 1 - j], 8) != 0) return -1;",
                "    }",
            ]
        elif ft == "seq_of":
            lb = int(fld.get("lb", 0))
            ub = int(fld.get("ub", 0))
            aligned = 1 if fld.get("aligned", False) else 0
            item = fld["item"]
            itype = item.get("type", "integer")
            lines.append(f"    if (count_{i} < ({lb}) or count_{i} > ({ub})) return -1;")
            if ub >= 65536:
                lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_pack_length_determinant(st, count_{i}, {aligned}) != 0) return -1;")
            else:
                lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_pack_constrained_whole_number(st, count_{i}, {lb}, {ub}, {aligned}) != 0) return -1;")
            if itype == "integer":
                ilb = int(item.get("lb", 0))
                iub = int(item.get("ub", 0))
                ialigned = 1 if item.get("aligned", False) else 0
                lines += [
                    f"    if (count_{i} != 0) {{",
                    f"        const items_{i}_ptr = items_{i} orelse return -1;",
                    f"        for (0..count_{i}) |j| {{",
                    f"            if (items_{i}_ptr[j] < 0) return -1;",
                    f"            const item_val: u64 = @intCast(items_{i}_ptr[j]);",
                    f"            if (item_val < ({ilb}) or item_val > ({iub})) return -1;",
                    f"            if (asn1_codec.srsran_proto_zig_asn1_pack_constrained_whole_number(st, item_val, {ilb}, {iub}, {ialigned}) != 0) return -1;",
                    "        }",
                    "    }",
                ]
            else:
                nested = camel(item["schema"])
                lines += [
                    f"    if (count_{i} != 0) {{",
                    f"        const choice_{i}_ptr = choice_{i} orelse return -1;",
                    f"        const value_{i}_ptr = value_{i} orelse return -1;",
                    f"        for (0..count_{i}) |j| {{",
                    f"            if (pack{nested}Into(st, choice_{i}_ptr[j], value_{i}_ptr[j]) != 0) return -1;",
                    "        }",
                    "    }",
                ]
        elif ft == "ie_container":
            items = fld["items"]
            lines += [
                f"    var ie_buf_{i}: [128]u8 = @splat(0);",
                f"    var ie_writer_{i} = BitWriter{{ .data = &ie_buf_{i}, .cap = ie_buf_{i}.len, .len = 0, .offset = 0 }};",
                f"    const ie_st_{i}: *anyopaque = @ptrCast(&ie_writer_{i});",
                f"    if (asn1_codec.srsran_proto_zig_asn1_pack_constrained_whole_number(st, {len(items)}, 0, 65535, 1) != 0) return -1;",
            ]
            for j, item in enumerate(items):
                iid = int(item["id"])
                crit = int(item["crit"])
                v = item["value"]
                vt = v["type"]
                lines += [
                    f"    if (asn1_codec.srsran_proto_zig_asn1_pack_constrained_whole_number(st, {iid}, 0, 65535, 1) != 0) return -1;",
                    f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, {crit}, 2) != 0) return -1;",
                    f"    ie_writer_{i}.len = 0;",
                    f"    ie_writer_{i}.offset = 0;",
                ]
                if vt == "integer":
                    lb = int(v["lb"])
                    ub = int(v["ub"])
                    aligned = 1 if v.get("aligned", False) else 0
                    lines += [
                        f"    if (ie_{i}_{j}_value < ({lb}) or ie_{i}_{j}_value > ({ub})) return -1;",
                        f"    if (asn1_codec.srsran_proto_zig_asn1_pack_constrained_whole_number(ie_st_{i}, @intCast(ie_{i}_{j}_value), {lb}, {ub}, {aligned}) != 0) return -1;",
                    ]
                elif vt == "fixed_octstring":
                    size = int(v["size"])
                    aligned = bool(v.get("aligned", False))
                    lines.append(f"    const ie_data_{i}_{j} = ie_{i}_{j}_data orelse return -1;")
                    if aligned and size > 2:
                        lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_align(ie_st_{i}) != 0) return -1;")
                    lines += [
                        f"    for (0..{size}) |k| {{",
                        f"        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(ie_st_{i}, ie_data_{i}_{j}[k], 8) != 0) return -1;",
                        "    }",
                    ]
                else:
                    size = int(v["size"])
                    aligned = bool(v.get("aligned", False))
                    n_octs = (size + 7) // 8
                    last_bits = ((size - 1) % 8) + 1
                    lines.append(f"    const ie_data_{i}_{j} = ie_{i}_{j}_data orelse return -1;")
                    if aligned and size > 16:
                        lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_align(ie_st_{i}) != 0) return -1;")
                    lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(ie_st_{i}, ie_data_{i}_{j}[{n_octs - 1}], {last_bits}) != 0) return -1;")
                    if n_octs > 1:
                        lines += [
                            f"    for (1..{n_octs}) |k| {{",
                            f"        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(ie_st_{i}, ie_data_{i}_{j}[{n_octs - 1} - k], 8) != 0) return -1;",
                            "    }",
                        ]
                lines += [
                    f"    if (ie_writer_{i}.offset != 0) {{",
                    f"        const ie_pad_{i}_{j}: u32 = 8 - ie_writer_{i}.offset;",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(ie_st_{i}, 0, ie_pad_{i}_{j}) != 0) return -1;",
                    "    }",
                    f"    const ie_len_{i}_{j}: u32 = ie_writer_{i}.len;",
                    f"    if (asn1_codec.srsran_proto_zig_asn1_pack_length_determinant(st, ie_len_{i}_{j}, 1) != 0) return -1;",
                    f"    for (0..ie_len_{i}_{j}) |k| {{",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_bit_writer_pack(st, ie_buf_{i}[k], 8) != 0) return -1;",
                    "    }",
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
            target = nested_sequence_target(fld)
            if target is None:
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
            else:
                lines.extend(emit_nested_unpack(f"nested_{i}", target))
        elif ft == "variable_octstring":
            unbounded = bool(fld.get("unbounded", False))
            aligned = 1 if fld.get("aligned", False) else 0
            lines += [
                f"    const data_{i}_out = data_{i}_opt orelse return -1;",
                f"    const len_{i}_out = len_{i}_opt orelse return -1;",
                f"    var len_{i}_val: u64 = 0;",
            ]
            if unbounded:
                lines += [
                    "    {",
                    f"        var len_{i}_det: u32 = 0;",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_unpack_length_determinant(st, {aligned}, &len_{i}_det) != 0) return -1;",
                    f"        len_{i}_val = len_{i}_det;",
                    "    }",
                ]
            else:
                lb = int(fld.get("lb", 0))
                ub = int(fld.get("ub", 0))
                lines += [
                    f"    if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(st, {lb}, {ub}, {aligned}, &len_{i}_val) != 0) return -1;",
                ]
            if aligned:
                lines.append("    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_align(st) != 0) return -1;")
            lines += [
                f"    if (len_{i}_val > cap_{i}) return -1;",
                f"    const len_{i}_actual: u32 = @intCast(len_{i}_val);",
                f"    for (0..len_{i}_actual) |j| {{",
                "        var v: u64 = 0;",
                "        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &v, 8) != 0) return -1;",
                f"        data_{i}_out[j] = @intCast(v);",
                "    }",
                f"    len_{i}_out.* = len_{i}_actual;",
            ]
        elif ft == "variable_bitstring":
            unbounded = bool(fld.get("unbounded", False))
            aligned = bool(fld.get("aligned", False))
            has_ext = bool(fld.get("has_ext", False))
            lb = int(fld.get("lb", 0))
            ub = int(fld.get("ub", 0))
            lines += [
                f"    const data_{i}_out = data_{i}_opt orelse return -1;",
                f"    const len_{i}_out = len_{i}_opt orelse return -1;",
                f"    var len_{i}_val: u64 = 0;",
            ]

            def emit_bounded_len(indent: str):
                if lb == ub:
                    lines.append(f"{indent}len_{i}_val = {lb};")
                elif ub >= 65536:
                    lines.extend([
                        f"{indent}{{",
                        f"{indent}    var len_{i}_det: u32 = 0;",
                        f"{indent}    if (asn1_codec.srsran_proto_zig_asn1_unpack_length_determinant(st, {1 if aligned else 0}, &len_{i}_det) != 0) return -1;",
                        f"{indent}    len_{i}_val = len_{i}_det;",
                        f"{indent}}}",
                    ])
                else:
                    lines.append(f"{indent}if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(st, {lb}, {ub}, {1 if aligned else 0}, &len_{i}_val) != 0) return -1;")

            if has_ext:
                lines += [
                    f"    var ext_{i}: u64 = 0;",
                    "    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &ext_{i}, 1) != 0) return -1;".replace("{i}", str(i)),
                    f"    if (ext_{i} != 0) {{",
                    "        var len_det: u32 = 0;",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_unpack_length_determinant(st, {1 if aligned else 0}, &len_det) != 0) return -1;",
                    f"        len_{i}_val = len_det;",
                    "    } else {",
                ]
                emit_bounded_len("        ")
                lines.append("    }")
            elif unbounded:
                lines += [
                    "    {",
                    f"        var len_{i}_det: u32 = 0;",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_unpack_length_determinant(st, 0, &len_{i}_det) != 0) return -1;",
                    f"        len_{i}_val = len_{i}_det;",
                    "    }",
                ]
            else:
                emit_bounded_len("    ")
            lines.append(f"    if (len_{i}_val > cap_{i}) return -1;")
            if aligned and (lb != ub or ub > 16):
                lines.append("    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_align(st) != 0) return -1;")
            lines += [
                f"    const len_{i}_actual: u32 = @intCast(len_{i}_val);",
                f"    const n_octs_{i}: u32 = (len_{i}_actual + 7) / 8;",
                f"    if (n_octs_{i} != 0) {{",
                f"        for (0..n_octs_{i}) |j| data_{i}_out[j] = 0;",
                f"        const last_bits_{i}: u32 = ((len_{i}_actual - 1) % 8) + 1;",
                f"        var last_{i}: u64 = 0;",
                f"        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &last_{i}, last_bits_{i}) != 0) return -1;",
                f"        data_{i}_out[n_octs_{i} - 1] = @intCast(last_{i});",
                f"        if (n_octs_{i} > 1) {{",
                f"            for (1..n_octs_{i}) |j| {{",
                "                var v: u64 = 0;",
                "                if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &v, 8) != 0) return -1;",
                f"                data_{i}_out[n_octs_{i} - 1 - j] = @intCast(v);",
                "            }",
                "        }",
                "    }",
                f"    len_{i}_out.* = len_{i}_actual;",
            ]
        elif ft == "seq_of":
            lb = int(fld.get("lb", 0))
            ub = int(fld.get("ub", 0))
            aligned = 1 if fld.get("aligned", False) else 0
            item = fld["item"]
            itype = item.get("type", "integer")
            lines += [
                f"    const count_{i}_out = count_{i}_opt orelse return -1;",
                f"    var count_{i}_val: u64 = 0;",
            ]
            if ub >= 65536:
                lines += [
                    "    {",
                    f"        var count_{i}_det: u32 = 0;",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_unpack_length_determinant(st, {aligned}, &count_{i}_det) != 0) return -1;",
                    f"        count_{i}_val = count_{i}_det;",
                    "    }",
                ]
            else:
                lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(st, {lb}, {ub}, {aligned}, &count_{i}_val) != 0) return -1;")
            lines += [
                f"    if (count_{i}_val > cap_{i}) return -1;",
                f"    const count_{i}_actual: u32 = @intCast(count_{i}_val);",
            ]
            if itype == "integer":
                ilb = int(item.get("lb", 0))
                iub = int(item.get("ub", 0))
                ialigned = 1 if item.get("aligned", False) else 0
                lines += [
                    f"    const items_{i}_out = items_{i}_opt orelse return -1;",
                    f"    for (0..count_{i}_actual) |j| {{",
                    f"        var v: u64 = 0;",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(st, {ilb}, {iub}, {ialigned}, &v) != 0) return -1;",
                    f"        items_{i}_out[j] = @intCast(v);",
                    "    }",
                ]
            else:
                nested = camel(item["schema"])
                lines += [
                    f"    const choice_{i}_out = choice_{i}_opt orelse return -1;",
                    f"    const value_{i}_out = value_{i}_opt orelse return -1;",
                    f"    for (0..count_{i}_actual) |j| {{",
                    "        var c: u32 = 0;",
                    "        var v: u32 = 0;",
                    f"        if (unpack{nested}From(st, &c, &v) != 0) return -1;",
                    f"        choice_{i}_out[j] = c;",
                    f"        value_{i}_out[j] = v;",
                    "    }",
                ]
            lines.append(f"    count_{i}_out.* = count_{i}_actual;")
        elif ft == "ie_container":
            items = fld["items"]
            lines += [
                f"    var ie_buf_{i}: [128]u8 = @splat(0);",
                f"    var ie_count_{i}: u64 = 0;",
                f"    if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(st, 0, 65535, 1, &ie_count_{i}) != 0) return -1;",
                f"    if (ie_count_{i} != {len(items)}) return -1;",
            ]
            for j, item in enumerate(items):
                iid = int(item["id"])
                crit = int(item["crit"])
                v = item["value"]
                vt = v["type"]
                lines += [
                    "    {",
                    f"        var ie_id_{i}_{j}: u64 = 0;",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(st, 0, 65535, 1, &ie_id_{i}_{j}) != 0 or ie_id_{i}_{j} != {iid}) return -1;",
                    "    }",
                    "    {",
                    f"        var ie_crit_{i}_{j}: u64 = 0;",
                    f"        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &ie_crit_{i}_{j}, 2) != 0 or ie_crit_{i}_{j} != {crit}) return -1;",
                    "    }",
                    f"    var ie_len_{i}_{j}: u32 = 0;",
                    f"    if (asn1_codec.srsran_proto_zig_asn1_unpack_length_determinant(st, 1, &ie_len_{i}_{j}) != 0) return -1;",
                    f"    if (ie_len_{i}_{j} > ie_buf_{i}.len) return -1;",
                    f"    for (0..ie_len_{i}_{j}) |k| {{",
                    "        var bv: u64 = 0;",
                    "        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(st, &bv, 8) != 0) return -1;",
                    f"        ie_buf_{i}[k] = @intCast(bv);",
                    "    }",
                    f"    var ie_reader_{i}_{j} = BitReader{{ .data = &ie_buf_{i}, .len = ie_len_{i}_{j}, .pos = 0, .offset = 0 }};",
                    f"    const ie_rs_{i}_{j}: *anyopaque = @ptrCast(&ie_reader_{i}_{j});",
                ]
                if vt == "integer":
                    lb = int(v["lb"])
                    ub = int(v["ub"])
                    aligned = 1 if v.get("aligned", False) else 0
                    lines += [
                        f"    const ie_out_{i}_{j} = ie_{i}_{j}_value_opt orelse return -1;",
                        f"    var ie_val_{i}_{j}: u64 = 0;",
                        f"    if (asn1_codec.srsran_proto_zig_asn1_unpack_constrained_whole_number(ie_rs_{i}_{j}, {lb}, {ub}, {aligned}, &ie_val_{i}_{j}) != 0) return -1;",
                        f"    ie_out_{i}_{j}.* = @intCast(ie_val_{i}_{j});",
                    ]
                elif vt == "fixed_octstring":
                    size = int(v["size"])
                    aligned = bool(v.get("aligned", False))
                    lines.append(f"    const ie_out_{i}_{j} = ie_{i}_{j}_data_opt orelse return -1;")
                    if aligned and size > 2:
                        lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_align(ie_rs_{i}_{j}) != 0) return -1;")
                    lines += [
                        f"    for (0..{size}) |k| {{",
                        "        var bv: u64 = 0;",
                        f"        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(ie_rs_{i}_{j}, &bv, 8) != 0) return -1;",
                        f"        ie_out_{i}_{j}[k] = @intCast(bv);",
                        "    }",
                    ]
                else:
                    size = int(v["size"])
                    aligned = bool(v.get("aligned", False))
                    n_octs = (size + 7) // 8
                    last_bits = ((size - 1) % 8) + 1
                    lines.append(f"    const ie_out_{i}_{j} = ie_{i}_{j}_data_opt orelse return -1;")
                    if aligned and size > 16:
                        lines.append(f"    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_align(ie_rs_{i}_{j}) != 0) return -1;")
                    lines += [
                        f"    var ie_last_{i}_{j}: u64 = 0;",
                        f"    if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(ie_rs_{i}_{j}, &ie_last_{i}_{j}, {last_bits}) != 0) return -1;",
                        f"    ie_out_{i}_{j}[{n_octs - 1}] = @intCast(ie_last_{i}_{j});",
                    ]
                    if n_octs > 1:
                        lines += [
                            f"    for (1..{n_octs}) |k| {{",
                            "        var bv: u64 = 0;",
                            f"        if (asn1_codec.srsran_proto_zig_asn1_bit_reader_unpack(ie_rs_{i}_{j}, &bv, 8) != 0) return -1;",
                            f"        ie_out_{i}_{j}[{n_octs - 1} - k] = @intCast(bv);",
                            "    }",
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


def emit_schema(schema: dict, schemas: dict) -> list[str]:
    if schema.get("kind", "choice") == "sequence":
        return emit_sequence_schema(schema, schemas)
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
    schemas = {s["name"]: s for s in spec.get("schemas", [])}
    for schema in spec.get("schemas", []):
        lines.extend(emit_schema(schema, schemas))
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

    schemas = {s["name"]: s for s in spec.get("schemas", [])}

    def flatten_nested_cpp(prefix: str, target: dict, unpack: bool, decls: list, args: list):
        ptr = "*" if unpack else ""
        if target.get("extension_bit", False):
            decls.append(f"uint32_t{ptr} {prefix}_ext")
            args.append(f"{prefix}_ext")
        for j, cf in enumerate(target.get("fields", [])):
            ft = cf.get("type", "integer")
            cp = f"{prefix}_{j}"
            if ft == "integer":
                if cf.get("optional", False) or cf.get("has_ext", False):
                    raise SystemExit(f"nested sequence integer {cp} optional/has_ext unsupported")
                decls.append(f"int64_t{ptr} {cp}_value")
                args.append(f"{cp}_value")
            elif ft == "schema":
                t2 = schemas.get(cf.get("schema"))
                if t2 is None:
                    raise SystemExit(f"nested schema {cf.get('schema')} not defined")
                kind = t2.get("kind", "choice")
                if kind == "choice":
                    decls += [f"uint32_t{ptr} {cp}_choice", f"uint32_t{ptr} {cp}_value"]
                    args += [f"{cp}_choice", f"{cp}_value"]
                elif kind == "sequence":
                    flatten_nested_cpp(cp, t2, unpack, decls, args)
                else:
                    raise SystemExit(f"unsupported nested schema kind {kind}")
            else:
                raise SystemExit(f"nested sequence field type {ft} unsupported")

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
                target = schemas.get(fld.get("schema"))
                if target is not None and target.get("kind", "choice") == "sequence":
                    flatten_nested_cpp(f"nested_{i}", target, False, pack_decls, pack_args)
                    flatten_nested_cpp(f"nested_{i}", target, True, unpack_decls, unpack_args)
                else:
                    pack_decls += [f"uint32_t choice_{i}", f"uint32_t value_{i}"]
                    pack_args += [f"choice_{i}", f"value_{i}"]
                    unpack_decls += [f"uint32_t* choice_{i}", f"uint32_t* value_{i}"]
                    unpack_args += [f"choice_{i}", f"value_{i}"]
            elif ft in ("variable_octstring", "variable_bitstring"):
                pack_decls += [f"const uint8_t* data_{i}", f"uint32_t len_{i}"]
                pack_args += [f"data_{i}", f"len_{i}"]
                unpack_decls += [f"uint8_t* data_{i}", f"uint32_t cap_{i}", f"uint32_t* len_{i}"]
                unpack_args += [f"data_{i}", f"cap_{i}", f"len_{i}"]
            elif ft == "seq_of":
                itype = fld["item"].get("type", "integer")
                if itype == "integer":
                    pack_decls += [f"const int64_t* items_{i}", f"uint32_t count_{i}"]
                    pack_args += [f"items_{i}", f"count_{i}"]
                    unpack_decls += [f"int64_t* items_{i}", f"uint32_t cap_{i}", f"uint32_t* count_{i}"]
                    unpack_args += [f"items_{i}", f"cap_{i}", f"count_{i}"]
                else:
                    pack_decls += [f"const uint32_t* choice_{i}", f"const uint32_t* value_{i}", f"uint32_t count_{i}"]
                    pack_args += [f"choice_{i}", f"value_{i}", f"count_{i}"]
                    unpack_decls += [f"uint32_t* choice_{i}", f"uint32_t* value_{i}", f"uint32_t cap_{i}", f"uint32_t* count_{i}"]
                    unpack_args += [f"choice_{i}", f"value_{i}", f"cap_{i}", f"count_{i}"]
            elif ft == "ie_container":
                for j, item in enumerate(fld["items"]):
                    vt = item["value"]["type"]
                    if vt == "integer":
                        pack_decls.append(f"int64_t ie_{i}_{j}_value")
                        pack_args.append(f"ie_{i}_{j}_value")
                        unpack_decls.append(f"int64_t* ie_{i}_{j}_value")
                        unpack_args.append(f"ie_{i}_{j}_value")
                    else:
                        pack_decls.append(f"const uint8_t* ie_{i}_{j}_data")
                        pack_args.append(f"ie_{i}_{j}_data")
                        unpack_decls.append(f"uint8_t* ie_{i}_{j}_data")
                        unpack_args.append(f"ie_{i}_{j}_data")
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
