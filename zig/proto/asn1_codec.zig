// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig ASN.1 PER codec core (bit reader/writer and common X.691 primitives).
//! This is the P47 conformance framework foundation for replacing lib/asn1
//! codec usage without rewriting generated binding code.

const BitWriter = extern struct {
    data: ?[*]u8,
    cap: u32,
    len: u32,
    offset: u8,
};

const BitReader = extern struct {
    data: ?[*]const u8,
    len: u32,
    pos: u32,
    offset: u8,
};

fn ceilLog2(v: u64) u32 {
    if (v <= 1) return 0;
    var x = v - 1;
    var bits: u32 = 0;
    while (x > 0) : (x >>= 1) bits += 1;
    return bits;
}

pub export fn srsran_proto_zig_asn1_bit_writer_init(
    state_opt: ?*anyopaque,
    buf_opt: ?[*]u8,
    cap: u32,
) callconv(.c) void {
    const state: *BitWriter = @ptrCast(@alignCast(state_opt orelse return));
    state.data = buf_opt;
    state.cap = cap;
    state.len = 0;
    state.offset = 0;
}

pub export fn srsran_proto_zig_asn1_bit_writer_pack(
    state_opt: ?*anyopaque,
    val_in: u64,
    n_bits: u32,
) callconv(.c) c_int {
    const state: *BitWriter = @ptrCast(@alignCast(state_opt orelse return -1));
    const data = state.data orelse return -1;
    if (n_bits > 64) return -1;
    var val = val_in;
    var remaining = n_bits;
    while (remaining > 0) {
        if (state.offset == 0) {
            if (state.len >= state.cap) return -1;
            data[state.len] = 0;
            state.len += 1;
        }
        const mask: u64 = if (remaining == 64) 0xffffffffffffffff else (@as(u64, 1) << @as(u6, @intCast(remaining))) - 1;
        val &= mask;
        const room: u32 = 8 - state.offset;
        const idx = state.len - 1;
        if (room > remaining) {
            const shifted: u8 = @truncate(val << @as(u6, @intCast(8 - state.offset - remaining)));
            data[idx] = data[idx] +% shifted;
            state.offset += @intCast(remaining);
            remaining = 0;
        } else {
            const shifted: u8 = @truncate(val >> @as(u6, @intCast(remaining + state.offset - 8)));
            data[idx] = data[idx] +% shifted;
            remaining -= room;
            state.offset = 0;
        }
    }
    return 0;
}

pub export fn srsran_proto_zig_asn1_bit_writer_pack_bytes(
    state_opt: ?*anyopaque,
    bytes_opt: ?[*]const u8,
    len: u32,
) callconv(.c) c_int {
    const state: *BitWriter = @ptrCast(@alignCast(state_opt orelse return -1));
    if (len == 0) return 0;
    const bytes = bytes_opt orelse return -1;
    const data = state.data orelse return -1;
    if (state.offset == 0) {
        if (state.len + len > state.cap) return -1;
        var i: u32 = 0;
        while (i < len) : (i += 1) data[state.len + i] = bytes[i];
        state.len += len;
        return 0;
    }
    var i: u32 = 0;
    while (i < len) : (i += 1) {
        if (srsran_proto_zig_asn1_bit_writer_pack(state, bytes[i], 8) != 0) return -1;
    }
    return 0;
}

pub export fn srsran_proto_zig_asn1_bit_writer_align(state_opt: ?*anyopaque) callconv(.c) c_int {
    const state: *BitWriter = @ptrCast(@alignCast(state_opt orelse return -1));
    state.offset = 0;
    return 0;
}

pub export fn srsran_proto_zig_asn1_bit_writer_distance_bytes(state_opt: ?*anyopaque) callconv(.c) u32 {
    const state: *BitWriter = @ptrCast(@alignCast(state_opt orelse return 0));
    return state.len;
}

pub export fn srsran_proto_zig_asn1_bit_writer_distance_bits(state_opt: ?*anyopaque) callconv(.c) u32 {
    const state: *BitWriter = @ptrCast(@alignCast(state_opt orelse return 0));
    const base: u32 = if (state.offset == 0) state.len else state.len - 1;
    return base * 8 + state.offset;
}

pub export fn srsran_proto_zig_asn1_bit_reader_init(
    state_opt: ?*anyopaque,
    buf_opt: ?[*]const u8,
    len: u32,
) callconv(.c) void {
    const state: *BitReader = @ptrCast(@alignCast(state_opt orelse return));
    state.data = buf_opt;
    state.len = len;
    state.pos = 0;
    state.offset = 0;
}

pub export fn srsran_proto_zig_asn1_bit_reader_unpack(
    state_opt: ?*anyopaque,
    out_opt: ?*u64,
    n_bits: u32,
) callconv(.c) c_int {
    const state: *BitReader = @ptrCast(@alignCast(state_opt orelse return -1));
    const out = out_opt orelse return -1;
    const data = state.data orelse return -1;
    out.* = 0;
    if (n_bits > 64) return -1;
    var remaining = n_bits;
    while (remaining > 0) {
        if (state.pos >= state.len) return -1;
        const byte = data[state.pos];
        const room: u32 = 8 - state.offset;
        if (room > remaining) {
            const mask: u8 = @truncate(((@as(u16, 1) << @as(u4, @intCast(room))) - 1) ^
                ((@as(u16, 1) << @as(u4, @intCast(room - remaining))) - 1));
            const part: u64 = (byte & mask) >> @as(u3, @intCast(room - remaining));
            out.* += part;
            state.offset += @intCast(remaining);
            remaining = 0;
        } else {
            const mask: u8 = @truncate((@as(u16, 1) << @as(u4, @intCast(room))) - 1);
            const part: u64 = @as(u64, byte & mask) << @as(u6, @intCast(remaining - room));
            out.* += part;
            remaining -= room;
            state.offset = 0;
            state.pos += 1;
        }
    }
    return 0;
}

pub export fn srsran_proto_zig_asn1_bit_reader_unpack_bytes(
    state_opt: ?*anyopaque,
    out_opt: ?[*]u8,
    len: u32,
) callconv(.c) c_int {
    const state: *BitReader = @ptrCast(@alignCast(state_opt orelse return -1));
    if (len == 0) return 0;
    const out = out_opt orelse return -1;
    const data = state.data orelse return -1;
    if (state.offset == 0) {
        if (state.pos + len > state.len) return -1;
        var i: u32 = 0;
        while (i < len) : (i += 1) out[i] = data[state.pos + i];
        state.pos += len;
        return 0;
    }
    var i: u32 = 0;
    while (i < len) : (i += 1) {
        var v: u64 = 0;
        if (srsran_proto_zig_asn1_bit_reader_unpack(state, &v, 8) != 0) return -1;
        out[i] = @truncate(v);
    }
    return 0;
}

pub export fn srsran_proto_zig_asn1_bit_reader_align(state_opt: ?*anyopaque) callconv(.c) c_int {
    const state: *BitReader = @ptrCast(@alignCast(state_opt orelse return -1));
    if (state.offset != 0) {
        if (state.pos >= state.len) return -1;
        state.pos += 1;
        state.offset = 0;
    }
    return 0;
}

pub export fn srsran_proto_zig_asn1_bit_reader_advance_bits(
    state_opt: ?*anyopaque,
    n_bits: u32,
) callconv(.c) c_int {
    const state: *BitReader = @ptrCast(@alignCast(state_opt orelse return -1));
    const total: u64 = @as(u64, state.offset) + n_bits;
    const bytes_req: u64 = (total + 7) / 8;
    const bytes_off: u64 = total / 8;
    if (@as(u64, state.pos) + bytes_req > state.len) return -1;
    state.pos += @intCast(bytes_off);
    state.offset = @intCast(total % 8);
    return 0;
}

pub export fn srsran_proto_zig_asn1_bit_reader_advance_bytes(
    state_opt: ?*anyopaque,
    bytes: u32,
) callconv(.c) c_int {
    const state: *BitReader = @ptrCast(@alignCast(state_opt orelse return -1));
    const extra: u64 = if (state.offset != 0) 1 else 0;
    if (@as(u64, bytes) + extra + state.pos > state.len) return -1;
    state.pos += bytes;
    return 0;
}

pub export fn srsran_proto_zig_asn1_bit_reader_distance(state_opt: ?*anyopaque) callconv(.c) u32 {
    const state: *BitReader = @ptrCast(@alignCast(state_opt orelse return 0));
    return state.pos * 8 + state.offset;
}

pub export fn srsran_proto_zig_asn1_pack_constrained_whole_number(
    state_opt: ?*anyopaque,
    val: u64,
    lb: u64,
    ub: u64,
    aligned: c_int,
) callconv(.c) c_int {
    if (ub < lb or val < lb or val > ub) return -1;
    const ra: u64 = ub - lb + 1;
    if (ra == 1) return 0;
    const n_bits: u32 = ceilLog2(ra);
    const toencode: u64 = val - lb;
    if (aligned == 0) {
        return srsran_proto_zig_asn1_bit_writer_pack(state_opt, toencode, n_bits);
    }
    if (ra < 256) {
        return srsran_proto_zig_asn1_bit_writer_pack(state_opt, toencode, n_bits);
    }
    if (ra <= 65536) {
        const n_octets: u32 = (n_bits + 7) / 8;
        if (srsran_proto_zig_asn1_bit_writer_align(state_opt) != 0) return -1;
        if (srsran_proto_zig_asn1_bit_writer_pack(state_opt, 0, n_octets * 8 - n_bits) != 0) return -1;
        if (srsran_proto_zig_asn1_bit_writer_pack(state_opt, toencode, n_bits) != 0) return -1;
        return srsran_proto_zig_asn1_bit_writer_align(state_opt);
    }
    const n_octets_bits = (n_bits + 7) / 8;
    const n_bits_len = ceilLog2(n_octets_bits);
    const effective_bits: u32 = if (toencode == 0) 1 else ceilLog2(toencode + 1);
    const n_octets: u32 = (effective_bits + 7) / 8;
    if (srsran_proto_zig_asn1_bit_writer_pack(state_opt, n_octets - 1, n_bits_len) != 0) return -1;
    if (srsran_proto_zig_asn1_bit_writer_align(state_opt) != 0) return -1;
    return srsran_proto_zig_asn1_bit_writer_pack(state_opt, toencode, n_octets * 8);
}

pub export fn srsran_proto_zig_asn1_unpack_constrained_whole_number(
    state_opt: ?*anyopaque,
    lb: u64,
    ub: u64,
    aligned: c_int,
    out_opt: ?*u64,
) callconv(.c) c_int {
    const out = out_opt orelse return -1;
    if (ub < lb) return -1;
    const ra: u64 = ub - lb + 1;
    if (ra == 1) {
        out.* = lb;
        return 0;
    }
    const n_bits: u32 = ceilLog2(ra);
    var val: u64 = 0;
    if (aligned == 0) {
        if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &val, n_bits) != 0) return -1;
        val += lb;
    } else if (ra < 256) {
        if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &val, n_bits) != 0) return -1;
        val += lb;
    } else if (ra <= 65536) {
        const n_octets: u32 = (n_bits + 7) / 8;
        if (srsran_proto_zig_asn1_bit_reader_align(state_opt) != 0) return -1;
        if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &val, n_octets * 8) != 0) return -1;
        if (srsran_proto_zig_asn1_bit_reader_align(state_opt) != 0) return -1;
        val += lb;
    } else {
        const n_octets_bits = (n_bits + 7) / 8;
        const n_bits_len = ceilLog2(n_octets_bits);
        var n_octets_m1: u64 = 0;
        if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &n_octets_m1, n_bits_len) != 0) return -1;
        const n_octets: u32 = @intCast(n_octets_m1 + 1);
        if (srsran_proto_zig_asn1_bit_reader_align(state_opt) != 0) return -1;
        if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &val, n_octets * 8) != 0) return -1;
        val += lb;
    }
    if (val > ub) return -1;
    out.* = val;
    return 0;
}

pub export fn srsran_proto_zig_asn1_pack_norm_small_non_neg_whole_number(
    state_opt: ?*anyopaque,
    val: u64,
) callconv(.c) c_int {
    if (val <= 63) {
        return srsran_proto_zig_asn1_bit_writer_pack(state_opt, val, 7);
    }
    if (srsran_proto_zig_asn1_bit_writer_pack(state_opt, 1, 1) != 0) return -1;
    return -1;
}

pub export fn srsran_proto_zig_asn1_unpack_norm_small_non_neg_whole_number(
    state_opt: ?*anyopaque,
    out_opt: ?*u64,
) callconv(.c) c_int {
    const out = out_opt orelse return -1;
    var ext: u64 = 0;
    if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &ext, 1) != 0) return -1;
    if (ext != 0) return -1;
    return srsran_proto_zig_asn1_bit_reader_unpack(state_opt, out, 6);
}

fn unconstrainedLengthBytes(n: u64) u32 {
    if (n == 0) return 0;
    var x = n;
    var bits: u32 = 0;
    while (x > 0) : (x >>= 1) bits += 1;
    return (bits + 7) / 8;
}

pub export fn srsran_proto_zig_asn1_pack_unconstrained_whole_number(
    state_opt: ?*anyopaque,
    val: u64,
    aligned: c_int,
) callconv(.c) c_int {
    const len_bytes = unconstrainedLengthBytes(val);
    if (aligned != 0) {
        if (srsran_proto_zig_asn1_bit_writer_align(state_opt) != 0) return -1;
    }
    return srsran_proto_zig_asn1_bit_writer_pack(state_opt, val, len_bytes * 8);
}

pub export fn srsran_proto_zig_asn1_unpack_unconstrained_whole_number(
    state_opt: ?*anyopaque,
    len_bytes: u32,
    aligned: c_int,
    out_opt: ?*u64,
) callconv(.c) c_int {
    const out = out_opt orelse return -1;
    if (aligned != 0) {
        if (srsran_proto_zig_asn1_bit_reader_align(state_opt) != 0) return -1;
    }
    return srsran_proto_zig_asn1_bit_reader_unpack(state_opt, out, len_bytes * 8);
}

pub export fn srsran_proto_zig_asn1_pack_length_determinant(
    state_opt: ?*anyopaque,
    val: u32,
    aligned: c_int,
) callconv(.c) c_int {
    if (aligned == 0) {
        if (val < 128) return srsran_proto_zig_asn1_bit_writer_pack(state_opt, val, 8);
        if (val < 16384) {
            if (srsran_proto_zig_asn1_bit_writer_pack(state_opt, 0b10, 2) != 0) return -1;
            return srsran_proto_zig_asn1_bit_writer_pack(state_opt, val, 14);
        }
        return -1;
    }
    if (val > 65536) return -1;
    if (srsran_proto_zig_asn1_bit_writer_align(state_opt) != 0) return -1;
    if (val < 128) return srsran_proto_zig_asn1_bit_writer_pack(state_opt, val, 8);
    if (val < 16384) {
        if (srsran_proto_zig_asn1_bit_writer_pack(state_opt, 0b10, 2) != 0) return -1;
        return srsran_proto_zig_asn1_bit_writer_pack(state_opt, val, 14);
    }
    if (srsran_proto_zig_asn1_bit_writer_pack(state_opt, 0b11, 2) != 0) return -1;
    const m = val / 16384;
    if (srsran_proto_zig_asn1_bit_writer_pack(state_opt, m, 6) != 0) return -1;
    return srsran_proto_zig_asn1_bit_writer_pack(state_opt, val - m * 16384, 16);
}

pub export fn srsran_proto_zig_asn1_unpack_length_determinant(
    state_opt: ?*anyopaque,
    aligned: c_int,
    out_opt: ?*u32,
) callconv(.c) c_int {
    const out = out_opt orelse return -1;
    if (aligned == 0) {
        var ext: u64 = 0;
        if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &ext, 1) != 0) return -1;
        if (ext == 0) {
            var v: u64 = 0;
            if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &v, 7) != 0) return -1;
            out.* = @intCast(v);
            return 0;
        }
        var ext2: u64 = 0;
        if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &ext2, 1) != 0) return -1;
        if (ext2 != 0) return -1;
        var v: u64 = 0;
        if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &v, 14) != 0) return -1;
        out.* = @intCast(v);
        return 0;
    }
    if (srsran_proto_zig_asn1_bit_reader_align(state_opt) != 0) return -1;
    var first: u64 = 0;
    if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &first, 8) != 0) return -1;
    if (first < 128) {
        out.* = @intCast(first);
        return 0;
    }
    const rem = first - 128;
    if (rem < 64) {
        var second: u64 = 0;
        if (srsran_proto_zig_asn1_bit_reader_unpack(state_opt, &second, 8) != 0) return -1;
        out.* = @intCast((rem << 8) + second);
        return 0;
    }
    return -1;
}

// M17 P65 schema codec pilot: NGAP Cause (CHOICE of extensible ENUMERATEDs) generated Zig codec.
const NgapCauseEnumSpec = struct {
    nof_types: u32,
    nof_exts: u32,
};

fn ngapCauseEnumSpec(choice: u32) ?NgapCauseEnumSpec {
    return switch (choice) {
        0 => .{ .nof_types = 57, .nof_exts = 12 }, // CauseRadioNetwork
        1 => .{ .nof_types = 2, .nof_exts = 0 }, // CauseTransport
        2 => .{ .nof_types = 5, .nof_exts = 1 }, // CauseNas
        3 => .{ .nof_types = 7, .nof_exts = 0 }, // CauseProtocol
        4 => .{ .nof_types = 6, .nof_exts = 0 }, // CauseMisc
        else => null, // choice-Extensions not covered by this pilot
    };
}

fn packNgapCauseEnum(state: ?*anyopaque, value: u32, spec: NgapCauseEnumSpec) c_int {
    const nof_noext = spec.nof_types - spec.nof_exts;
    if (value >= spec.nof_types) return -1;
    if (value < nof_noext) {
        if (srsran_proto_zig_asn1_bit_writer_pack(state, 0, 1) != 0) return -1;
        return srsran_proto_zig_asn1_bit_writer_pack(state, value, ceilLog2(nof_noext));
    }
    if (srsran_proto_zig_asn1_bit_writer_pack(state, 1, 1) != 0) return -1;
    return srsran_proto_zig_asn1_pack_norm_small_non_neg_whole_number(state, value - nof_noext);
}

fn unpackNgapCauseEnum(state: ?*anyopaque, spec: NgapCauseEnumSpec, out: *u32) c_int {
    const nof_noext = spec.nof_types - spec.nof_exts;
    var ext: u64 = 0;
    if (srsran_proto_zig_asn1_bit_reader_unpack(state, &ext, 1) != 0) return -1;
    var value: u64 = 0;
    if (ext == 0) {
        if (srsran_proto_zig_asn1_bit_reader_unpack(state, &value, ceilLog2(nof_noext)) != 0) return -1;
        if (value >= nof_noext) return -1;
    } else {
        if (srsran_proto_zig_asn1_unpack_norm_small_non_neg_whole_number(state, &value) != 0) return -1;
        value += nof_noext;
        if (value >= spec.nof_types) return -1;
    }
    out.* = @intCast(value);
    return 0;
}

pub export fn srsran_proto_zig_asn1_schema_ngap_cause_pack(
    out_opt: ?[*]u8,
    cap: u32,
    choice: u32,
    value: u32,
    out_len_opt: ?*u32,
) callconv(.c) c_int {
    const out = out_opt orelse return -1;
    const out_len = out_len_opt orelse return -1;
    const spec = ngapCauseEnumSpec(choice) orelse return -1;
    if (value >= spec.nof_types) return -1;
    var state = BitWriter{ .data = out, .cap = cap, .len = 0, .offset = 0 };
    const st: *anyopaque = @ptrCast(&state);
    if (srsran_proto_zig_asn1_bit_writer_pack(st, choice, 3) != 0) return -1;
    if (packNgapCauseEnum(st, value, spec) != 0) return -1;
    out_len.* = state.len;
    return 0;
}

pub export fn srsran_proto_zig_asn1_schema_ngap_cause_unpack(
    in_opt: ?[*]const u8,
    len: u32,
    choice_opt: ?*u32,
    value_opt: ?*u32,
) callconv(.c) c_int {
    const in = in_opt orelse return -1;
    const out_choice = choice_opt orelse return -1;
    const out_value = value_opt orelse return -1;
    var state = BitReader{ .data = in, .len = len, .pos = 0, .offset = 0 };
    const st: *anyopaque = @ptrCast(&state);
    var choice: u64 = 0;
    if (srsran_proto_zig_asn1_bit_reader_unpack(st, &choice, 3) != 0) return -1;
    if (choice > 4) return -1;
    const spec = ngapCauseEnumSpec(@intCast(choice)) orelse return -1;
    var value: u32 = 0;
    if (unpackNgapCauseEnum(st, spec, &value) != 0) return -1;
    out_choice.* = @intCast(choice);
    out_value.* = value;
    return 0;
}
