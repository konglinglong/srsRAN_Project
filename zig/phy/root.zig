// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");

const llr_max: i32 = 120;
const llr_inf: i32 = 127;

fn llrIsInf(v: i32) bool {
    return v < -llr_max or v > llr_max;
}

pub export fn srsran_phy_zig_llr_saturated_sum(a: i8, b: i8) callconv(.c) i8 {
    const av: i32 = a;
    const bv: i32 = b;
    if (av == -bv) return 0;
    if (llrIsInf(av)) return a;
    if (llrIsInf(bv)) return b;
    const sum = av + bv;
    if (sum > llr_max) return @intCast(llr_max);
    if (sum < -llr_max) return @intCast(-llr_max);
    return @intCast(sum);
}

pub export fn srsran_phy_zig_llr_promotion_sum(a: i8, b: i8) callconv(.c) i8 {
    const av: i32 = a;
    const bv: i32 = b;
    if (av == -bv) return 0;
    if (llrIsInf(av)) return a;
    if (llrIsInf(bv)) return b;
    const sum = av + bv;
    if (sum > llr_max) return @intCast(llr_inf);
    if (sum < -llr_max) return @intCast(-llr_inf);
    return @intCast(sum);
}

pub export fn srsran_phy_zig_llr_quantize(value: f32, range_limit: f32) callconv(.c) i8 {
    if (!(range_limit > 0)) return 0;
    var clipped = value;
    if (@abs(value) > range_limit) {
        clipped = if (value < 0) -range_limit else range_limit;
    }
    const scaled = clipped / range_limit * 120.0;
    const rounded = @round(scaled);
    if (rounded > 120.0) return 120;
    if (rounded < -120.0) return -120;
    return @intFromFloat(rounded);
}

const polar_pattern = [_]u8{
    0,   2,   4,   7,   9,   14,  19,  20,  24,  25,  26,  28,  31,  34,  42,  45,
    49,  50,  51,  53,  54,  56,  58,  59,  61,  62,  65,  66,  67,  69,  70,  71,
    72,  76,  77,  81,  82,  83,  87,  88,  89,  91,  93,  95,  98,  101, 104, 106,
    108, 110, 111, 113, 115, 118, 119, 120, 122, 123, 126, 127, 129, 132, 134, 138,
    139, 140, 1,   3,   5,   8,   10,  15,  21,  27,  29,  32,  35,  43,  46,  52,
    55,  57,  60,  63,  68,  73,  78,  84,  90,  92,  94,  96,  99,  102, 105, 107,
    109, 112, 114, 116, 121, 124, 128, 130, 133, 135, 141, 6,   11,  16,  22,  30,
    33,  36,  44,  47,  64,  74,  79,  85,  97,  100, 103, 117, 125, 131, 136, 142,
    12,  17,  23,  37,  48,  75,  80,  86,  137, 143, 13,  18,  38,  144, 39,  145,
    40,  146, 41,  147, 148, 149, 150, 151, 152, 153, 154, 155, 156, 157, 158, 159,
    160, 161, 162, 163,
};

pub export fn srsran_phy_zig_polar_interleave(
    out: ?[*]u8,
    input: ?[*]const u8,
    len: u32,
    direction_tx: c_int,
) callconv(.c) u32 {
    if (out == null or input == null or len > polar_pattern.len) return 0;
    const k_max: u32 = @intCast(polar_pattern.len);
    const shift = k_max - len;
    var k: u32 = 0;
    for (polar_pattern) |p| {
        if (p >= shift) {
            const pi_k = p - shift;
            if (direction_tx != 0) {
                out.?[k] = input.?[pi_k];
            } else {
                out.?[pi_k] = input.?[k];
            }
            k += 1;
        }
    }
    return 1;
}

pub export fn srsran_phy_zig_crc_byte(
    poly: u32,
    order: u32,
    data: ?[*]const u8,
    len: u32,
) callconv(.c) u32 {
    if ((data == null and len != 0) or order == 0 or order > 31) return 0;
    const highbit: u64 = @as(u64, 1) << @intCast(order);
    var remainder: u64 = 0;
    if (data) |ptr| {
        var idx: u32 = 0;
        while (idx < len) : (idx += 1) {
            const v = ptr[idx];
            var bit_idx: u32 = 0;
            while (bit_idx < 8) : (bit_idx += 1) {
                const shift: u3 = @intCast(7 - bit_idx);
                const bit: u64 = (@as(u64, v) >> shift) & 1;
                remainder = (remainder << 1) | bit;
                if ((remainder & highbit) != 0) remainder ^= @as(u64, poly);
            }
        }
    }
    var final_idx: u32 = 0;
    while (final_idx < order) : (final_idx += 1) {
        remainder <<= 1;
        if ((remainder & highbit) != 0) remainder ^= @as(u64, poly);
    }
    return @intCast(remainder & (highbit - 1));
}

pub export fn srsran_phy_zig_crc_bit(
    poly: u32,
    order: u32,
    data: ?[*]const u8,
    len: u32,
) callconv(.c) u32 {
    if ((data == null and len != 0) or order == 0 or order > 31) return 0;
    const highbit: u64 = @as(u64, 1) << @intCast(order);
    var remainder: u64 = 0;
    if (data) |ptr| {
        var idx: u32 = 0;
        while (idx < len) : (idx += 1) {
            remainder = (remainder << 1) | (ptr[idx] & 1);
            if ((remainder & highbit) != 0) remainder ^= @as(u64, poly);
        }
    }
    var final_idx: u32 = 0;
    while (final_idx < order) : (final_idx += 1) {
        remainder <<= 1;
        if ((remainder & highbit) != 0) remainder ^= @as(u64, poly);
    }
    return @intCast(remainder & (highbit - 1));
}

const basis_sequences = [_][32]u8{
    .{ 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1 },
    .{ 1, 1, 0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 0, 1, 0, 1, 1, 0, 1, 0, 0, 1, 0, 1, 1, 1, 0, 1, 0, 0, 1, 0 },
    .{ 0, 1, 0, 1, 1, 0, 1, 0, 0, 1, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 1, 1, 0, 1, 1, 1, 1, 1, 0 },
    .{ 0, 0, 1, 1, 1, 0, 0, 1, 1, 1, 0, 0, 1, 1, 0, 0, 0, 1, 1, 0, 0, 1, 0, 0, 1, 0, 1, 1, 0, 1, 1, 0 },
    .{ 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1, 1, 0, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 1, 0 },
    .{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 0, 1, 1, 1, 1, 1, 1, 0 },
    .{ 0, 0, 1, 0, 0, 1, 1, 0, 0, 1, 1, 1, 0, 0, 0, 1, 1, 0, 1, 1, 1, 0, 0, 0, 1, 1, 0, 0, 1, 1, 1, 0 },
    .{ 0, 0, 0, 0, 1, 1, 0, 1, 1, 0, 1, 0, 1, 1, 1, 1, 0, 0, 1, 0, 0, 0, 1, 0, 1, 1, 0, 1, 0, 1, 1, 0 },
    .{ 0, 0, 1, 1, 0, 1, 1, 1, 0, 0, 0, 1, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1, 1, 1, 0, 1, 1, 1, 1, 1, 0 },
    .{ 0, 1, 1, 0, 0, 0, 1, 0, 1, 1, 1, 0, 1, 1, 0, 1, 1, 0, 0, 0, 0, 1, 0, 1, 1, 0, 1, 1, 0, 0, 1, 0 },
    .{ 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0, 0, 0, 0, 1, 1, 1, 1, 0, 1, 0, 0, 0, 0, 1, 0 },
};

pub export fn srsran_phy_zig_short_block_encode(
    out: ?[*]u8,
    out_len: u32,
    input: ?[*]const u8,
    in_len: u32,
    bits_per_symbol: u32,
) callconv(.c) u32 {
    if (out == null or input == null or out_len == 0 or in_len == 0 or in_len > 11 or bits_per_symbol == 0) return 0;
    if (in_len > 2 and out_len <= in_len) return 0;
    if (in_len <= 2 and out_len < bits_per_symbol) return 0;

    var tmp: [32]u8 = undefined;
    @memset(&tmp, 0);
    var tmp_len: u32 = 32;

    if (in_len == 1) {
        tmp_len = bits_per_symbol;
        if (tmp_len > 32) return 0;
        for (0..tmp_len) |i| tmp[i] = 255;
        tmp[0] = input.?[0];
        if (tmp_len > 1) tmp[1] = 254;
    } else if (in_len == 2) {
        tmp_len = 3 * bits_per_symbol;
        if (tmp_len > 32) return 0;
        for (0..tmp_len) |i| tmp[i] = 255;
        const c0 = input.?[0];
        const c1 = input.?[1];
        const c2 = c0 ^ c1;
        tmp[0] = c0;
        tmp[1] = c1;
        if (tmp_len == 3) {
            tmp[2] = c2;
        } else {
            const step = tmp_len / 3;
            tmp[step] = c2;
            tmp[step + 1] = c0;
            tmp[2 * step] = c1;
            tmp[2 * step + 1] = c2;
        }
    } else {
        var c_i: u32 = 0;
        while (c_i < in_len) : (c_i += 1) {
            if (input.?[c_i] == 1) {
                for (0..32) |i| tmp[i] ^= basis_sequences[c_i][i];
            }
        }
    }

    var idx: u32 = 0;
    while (idx < out_len) : (idx += 1) {
        out.?[idx] = tmp[idx % tmp_len];
    }
    return 1;
}

pub export fn srsran_phy_zig_interpolate_linear(
    out: ?[*]f32,
    out_len: u32,
    input: ?[*]const f32,
    in_len: u32,
    offset: u32,
    stride: u32,
) callconv(.c) u32 {
    if (out == null or input == null or in_len == 0 or stride == 0) return 0;
    const needed: u64 = (@as(u64, in_len - 1) * @as(u64, stride)) + 1 + @as(u64, offset);
    if (out_len < needed) return 0;
    const o = out.?;
    const inp = input.?;

    if (out_len == in_len) {
        var i: u32 = 0;
        while (i < in_len) : (i += 1) {
            o[2 * i] = inp[2 * i];
            o[2 * i + 1] = inp[2 * i + 1];
        }
        return 1;
    }
    if (in_len == 1) {
        var i: u32 = 0;
        while (i < out_len) : (i += 1) {
            o[2 * i] = inp[0];
            o[2 * i + 1] = inp[1];
        }
        return 1;
    }

    var i: u32 = 0;
    while (i <= offset) : (i += 1) {
        o[2 * i] = inp[0];
        o[2 * i + 1] = inp[1];
    }

    var out_idx: u32 = offset;
    var in_idx: u32 = 0;
    var next: u32 = out_idx + stride;
    const fstride: f32 = @floatFromInt(stride);
    while (next < out_len) : ({
        out_idx = next;
        in_idx += 1;
        next += stride;
    }) {
        const jump_re = (inp[2 * (in_idx + 1)] - inp[2 * in_idx]) / fstride;
        const jump_im = (inp[2 * (in_idx + 1) + 1] - inp[2 * in_idx + 1]) / fstride;
        var val_re = o[2 * out_idx];
        var val_im = o[2 * out_idx + 1];
        var k: u32 = 0;
        while (k < stride) : (k += 1) {
            val_re += jump_re;
            val_im += jump_im;
            const dst = 2 * (out_idx + 1 + k);
            o[dst] = val_re;
            o[dst + 1] = val_im;
        }
    }

    i = out_idx + 1;
    while (i < out_len) : (i += 1) {
        o[2 * i] = inp[2 * in_idx];
        o[2 * i + 1] = inp[2 * in_idx + 1];
    }
    return 1;
}
