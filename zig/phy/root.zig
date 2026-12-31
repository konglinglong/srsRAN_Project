// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");
const prach_thresholds = @import("prach_thresholds.zig");

const llr_max: i32 = 120;
const llr_inf: i32 = 127;

fn llrIsInf(v: i32) bool {
    return v < -llr_max or v > llr_max;
}

fn llrSaturatedSum(a: i8, b: i8) i8 {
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

fn llrPromotionSum(a: i8, b: i8) i8 {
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

pub export fn srsran_phy_zig_llr_saturated_sum(a: i8, b: i8) callconv(.c) i8 {
    return llrSaturatedSum(a, b);
}

pub export fn srsran_phy_zig_llr_promotion_sum(a: i8, b: i8) callconv(.c) i8 {
    return llrPromotionSum(a, b);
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

const prg_x1_taps = [_]u8{3};
const prg_x2_taps = [_]u8{ 1, 2, 3 };

fn prgStepOne(v: u32, comptime taps: []const u8) u32 {
    var f: u32 = v;
    inline for (taps) |t| f ^= (v << @intCast(t));
    return (v << 1) ^ ((f & 0x80000000) >> 30);
}

fn prgApplyMap(map: [32]u32, v: u32) u32 {
    var res: u32 = 0;
    for (0..32) |i| {
        if (((v >> @intCast(i)) & 1) != 0) res ^= map[i];
    }
    return res;
}

fn prgBuildPowers(comptime taps: []const u8) [32][32]u32 {
    @setEvalBranchQuota(1_000_000);
    var powers: [32][32]u32 = undefined;
    for (0..32) |i| powers[0][i] = prgStepOne(@as(u32, 1) << @intCast(i), taps);
    for (1..32) |k| {
        for (0..32) |i| powers[k][i] = prgApplyMap(powers[k - 1], powers[k - 1][i]);
    }
    return powers;
}

const prg_pow_x1 = prgBuildPowers(&prg_x1_taps);
const prg_pow_x2 = prgBuildPowers(&prg_x2_taps);

fn prgAdvanceState(comptime powers: [32][32]u32, state: u32, count: u32) u32 {
    var res = state;
    var c = count;
    var k: usize = 0;
    while (c != 0) : ({
        c >>= 1;
        k += 1;
    }) {
        if ((c & 1) != 0) res = prgApplyMap(powers[k], res);
    }
    return res;
}

fn prgStepX1(v: u32, step_size: u32) u32 {
    const f = v ^ (v << 3);
    const mask = ((@as(u32, 1) << @intCast(step_size)) - 1) << @intCast(32 - step_size);
    const feedback = (f & mask) >> @intCast(31 - step_size);
    return (v << @intCast(step_size)) ^ feedback;
}

fn prgStepX2(v: u32, step_size: u32) u32 {
    const f = v ^ (v << 1) ^ (v << 2) ^ (v << 3);
    const mask = ((@as(u32, 1) << @intCast(step_size)) - 1) << @intCast(32 - step_size);
    const feedback = (f & mask) >> @intCast(31 - step_size);
    return (v << @intCast(step_size)) ^ feedback;
}

fn prgStepPair(x1: *u32, x2: *u32, step_size: u32) u32 {
    const a = x1.*;
    const b = x2.*;
    const c = a ^ b;
    x1.* = prgStepX1(a, step_size);
    x2.* = prgStepX2(b, step_size);
    return c;
}

pub export fn srsran_phy_zig_prg_init(c_init: u32, x1: ?*u32, x2: ?*u32) callconv(.c) u32 {
    if (x1 == null or x2 == null) return 0;
    var x2_seed: u32 = 0;
    for (0..31) |i| {
        if (((c_init >> @intCast(i)) & 1) != 0) {
            x2_seed |= @as(u32, 1) << @intCast(31 - i);
        }
    }
    x1.?.* = prgAdvanceState(prg_pow_x1, 0x80000000, 1600);
    x2.?.* = prgAdvanceState(prg_pow_x2, x2_seed, 1600);
    return 1;
}

pub export fn srsran_phy_zig_prg_advance(x1: ?*u32, x2: ?*u32, count: u32) callconv(.c) u32 {
    if (x1 == null or x2 == null) return 0;
    x1.?.* = prgAdvanceState(prg_pow_x1, x1.?.*, count);
    x2.?.* = prgAdvanceState(prg_pow_x2, x2.?.*, count);
    return 1;
}

pub export fn srsran_phy_zig_prg_step(x1: ?*u32, x2: ?*u32, step_size: u32) callconv(.c) u32 {
    if (x1 == null or x2 == null or step_size == 0 or step_size > 28) return 0;
    return prgStepPair(x1.?, x2.?, step_size);
}

pub export fn srsran_phy_zig_prg_step64(x1: ?*u32, x2: ?*u32) callconv(.c) u64 {
    if (x1 == null or x2 == null) return 0;
    var result: u64 = @as(u64, prgStepPair(x1.?, x2.?, 28)) << 32;
    result |= @as(u64, prgStepPair(x1.?, x2.?, 28)) << 4;
    result |= @as(u64, prgStepPair(x1.?, x2.?, 8)) >> 24;
    return result;
}

const low_papr_phi_6 = [_][6]i32{
    .{ -3, -1, 3, 3, -1, -3 },
    .{ -3, 3, -1, -1, 3, -3 },
    .{ -3, -3, -3, 3, 1, -3 },
    .{ 1, 1, 1, 3, -1, -3 },
    .{ 1, 1, 1, -3, -1, 3 },
    .{ -3, 1, -1, -3, -3, -3 },
    .{ -3, 1, 3, -3, -3, -3 },
    .{ -3, -1, 1, -3, 1, -1 },
    .{ -3, -1, -3, 1, -3, -3 },
    .{ -3, -3, 1, -3, 3, -3 },
    .{ -3, 1, 3, 1, -3, -3 },
    .{ -3, -1, -3, 1, 1, -3 },
    .{ 1, 1, 3, -1, -3, 3 },
    .{ 1, 1, 3, 3, -1, 3 },
    .{ 1, 1, 1, -3, 3, -1 },
    .{ 1, 1, 1, -1, 3, -3 },
    .{ -3, -1, -1, -1, 3, -1 },
    .{ -3, -3, -1, 1, -1, -3 },
    .{ -3, -3, -3, 1, -3, -1 },
    .{ -3, 1, 1, -3, -1, -3 },
    .{ -3, 3, -3, 1, 1, -3 },
    .{ -3, 1, -3, -3, -3, -1 },
    .{ 1, 1, -3, 3, 1, 3 },
    .{ 1, 1, -3, -3, 1, -3 },
    .{ 1, 1, 3, -1, 3, 3 },
    .{ 1, 1, -3, 1, 3, 3 },
    .{ 1, 1, -1, -1, 3, -1 },
    .{ 1, 1, -1, 3, -1, -1 },
    .{ 1, 1, -1, 3, -3, -1 },
    .{ 1, 1, -3, 1, -1, -1 },
};

const low_papr_phi_12 = [_][12]i32{
    .{ -3, 1, -3, -3, -3, 3, -3, -1, 1, 1, 1, -3 },
    .{ -3, 3, 1, -3, 1, 3, -1, -1, 1, 3, 3, 3 },
    .{ -3, 3, 3, 1, -3, 3, -1, 1, 3, -3, 3, -3 },
    .{ -3, -3, -1, 3, 3, 3, -3, 3, -3, 1, -1, -3 },
    .{ -3, -1, -1, 1, 3, 1, 1, -1, 1, -1, -3, 1 },
    .{ -3, -3, 3, 1, -3, -3, -3, -1, 3, -1, 1, 3 },
    .{ 1, -1, 3, -1, -1, -1, -3, -1, 1, 1, 1, -3 },
    .{ -1, -3, 3, -1, -3, -3, -3, -1, 1, -1, 1, -3 },
    .{ -3, -1, 3, 1, -3, -1, -3, 3, 1, 3, 3, 1 },
    .{ -3, -1, -1, -3, -3, -1, -3, 3, 1, 3, -1, -3 },
    .{ -3, 3, -3, 3, 3, -3, -1, -1, 3, 3, 1, -3 },
    .{ -3, -1, -3, -1, -1, -3, 3, 3, -1, -1, 1, -3 },
    .{ -3, -1, 3, -3, -3, -1, -3, 1, -1, -3, 3, 3 },
    .{ -3, 1, -1, -1, 3, 3, -3, -1, -1, -3, -1, -3 },
    .{ 1, 3, -3, 1, 3, 3, 3, 1, -1, 1, -1, 3 },
    .{ -3, 1, 3, -1, -1, -3, -3, -1, -1, 3, 1, -3 },
    .{ -1, -1, -1, -1, 1, -3, -1, 3, 3, -1, -3, 1 },
    .{ -1, 1, 1, -1, 1, 3, 3, -1, -1, -3, 1, -3 },
    .{ -3, 1, 3, 3, -1, -1, -3, 3, 3, -3, 3, -3 },
    .{ -3, -3, 3, -3, -1, 3, 3, 3, -1, -3, 1, -3 },
    .{ 3, 1, 3, 1, 3, -3, -1, 1, 3, 1, -1, -3 },
    .{ -3, 3, 1, 3, -3, 1, 1, 1, 1, 3, -3, 3 },
    .{ -3, 3, 3, 3, -1, -3, -3, -1, -3, 1, 3, -3 },
    .{ 3, -1, -3, 3, -3, -1, 3, 3, 3, -3, -1, -3 },
    .{ -3, -1, 1, -3, 1, 3, 3, 3, -1, -3, 3, 3 },
    .{ -3, 3, 1, -1, 3, 3, -3, 1, -1, 1, -1, 1 },
    .{ -1, 1, 3, -3, 1, -1, 1, -1, -1, -3, 1, -1 },
    .{ -3, -3, 3, 3, 3, -3, -1, 1, -3, 3, 1, -3 },
    .{ 1, -1, 3, 1, 1, -1, -1, -1, 1, 3, -3, 1 },
    .{ -3, 3, -3, 3, -3, -3, 3, -1, -1, 1, 3, -3 },
};

const low_papr_phi_18 = [_][18]i32{
    .{ -1, 3, -1, -3, 3, 1, -3, -1, 3, -3, -1, -1, 1, 1, 1, -1, -1, -1 },
    .{ 3, -3, 3, -1, 1, 3, -3, -1, -3, -3, -1, -3, 3, 1, -1, 3, -3, 3 },
    .{ -3, 3, 1, -1, -1, 3, -3, -1, 1, 1, 1, 1, 1, -1, 3, -1, -3, -1 },
    .{ -3, -3, 3, 3, 3, 1, -3, 1, 3, 3, 1, -3, -3, 3, -1, -3, -1, 1 },
    .{ 1, 1, -1, -1, -3, -1, 1, -3, -3, -3, 1, -3, -1, -1, 1, -1, 3, 1 },
    .{ 3, -3, 1, 1, 3, -1, 1, -1, -1, -3, 1, 1, -1, 3, 3, -3, 3, -1 },
    .{ -3, 3, -1, 1, 3, 1, -3, -1, 1, 1, -3, 1, 3, 3, -1, -3, -3, -3 },
    .{ 1, 1, -3, 3, 3, 1, 3, -3, 3, -1, 1, 1, -1, 1, -3, -3, -1, 3 },
    .{ -3, 1, -3, -3, 1, -3, -3, 3, 1, -3, -1, -3, -3, -3, -1, 1, 1, 3 },
    .{ 3, -1, 3, 1, -3, -3, -1, 1, -3, -3, 3, 3, 3, 1, 3, -3, 3, -3 },
    .{ -3, -3, -3, 1, -3, 3, 1, 1, 3, -3, -3, 1, 3, -1, 3, -3, -3, 3 },
    .{ -3, -3, 3, 3, 3, -1, -1, -3, -1, -1, -1, 3, 1, -3, -3, -1, 3, -1 },
    .{ -3, -1, -3, -3, 1, 1, -1, -3, -1, -3, -1, -1, 3, 3, -1, 3, 1, 3 },
    .{ 1, 1, -3, -3, -3, -3, 1, 3, -3, 3, 3, 1, -3, -1, 3, -1, -3, 1 },
    .{ -3, 3, -1, -3, -1, -3, 1, 1, -3, -3, -1, -1, 3, -3, 1, 3, 1, 1 },
    .{ 3, 1, -3, 1, -3, 3, 3, -1, -3, -3, -1, -3, -3, 3, -3, -1, 1, 3 },
    .{ -3, -1, -3, -1, -3, 1, 3, -3, -1, 3, 3, 3, 1, -1, -3, 3, -1, -3 },
    .{ -3, -1, 3, 3, -1, 3, -1, -3, -1, 1, -1, -3, -1, -1, -1, 3, 3, 1 },
    .{ -3, 1, -3, -1, -1, 3, 1, -3, -3, -3, -1, -3, -3, 1, 1, 1, -1, -1 },
    .{ 3, 3, 3, -3, -1, -3, -1, 3, -1, 1, -1, -3, 1, -3, -3, -1, 3, 3 },
    .{ -3, 1, 1, -3, 1, 1, 3, -3, -1, -3, -1, 3, -3, 3, -1, -1, -1, -3 },
    .{ 1, -3, -1, -3, 3, 3, -1, -3, 1, -3, -3, -1, -3, -1, 1, 3, 3, 3 },
    .{ -3, -3, 1, -1, -1, 1, 1, -3, -1, 3, 3, 3, 3, -1, 3, 1, 3, 1 },
    .{ 3, -1, -3, 1, -3, -3, -3, 3, 3, -1, 1, -3, -1, 3, 1, 1, 3, 3 },
    .{ 3, -1, -1, 1, -3, -1, -3, -1, -3, -3, -1, -3, 1, 1, 1, -3, -3, 3 },
    .{ -3, -3, 1, -3, 3, 3, 3, -1, 3, 1, 1, -3, -3, -3, 3, -3, -1, -1 },
    .{ -3, -1, -1, -3, 1, -3, 3, -1, -1, -3, 3, 3, -3, -1, 3, -1, -1, -1 },
    .{ -3, -3, 3, 3, -3, 1, 3, -1, -3, 1, -1, -3, 3, -3, -1, -1, -1, 3 },
    .{ -1, -3, 1, -3, -3, -3, 1, 1, 3, 3, -3, 3, 3, -3, -1, 3, -3, 1 },
    .{ -3, 3, 1, -1, -1, -1, -1, 1, -1, 3, 3, -3, -1, 1, 3, -1, 3, -1 },
};

const low_papr_phi_24 = [_][24]i32{
    .{ -1, -3, 3, -1, 3, 1, 3, -1, 1, -3, -1, -3, -1, 1, 3, -3, -1, -3, 3, 3, 3, -3, -3, -3 },
    .{ -1, -3, 3, 1, 1, -3, 1, -3, -3, 1, -3, -1, -1, 3, -3, 3, 3, 3, -3, 1, 3, 3, -3, -3 },
    .{ -1, -3, -3, 1, -1, -1, -3, 1, 3, -1, -3, -1, -1, -3, 1, 1, 3, 1, -3, -1, -1, 3, -3, -3 },
    .{ 1, -3, 3, -1, -3, -1, 3, 3, 1, -1, 1, 1, 3, -3, -1, -3, -3, -3, -1, 3, -3, -1, -3, -3 },
    .{ -1, 3, -3, -3, -1, 3, -1, -1, 1, 3, 1, 3, -1, -1, -3, 1, 3, 1, -1, -3, 1, -1, -3, -3 },
    .{ -3, -1, 1, -3, -3, 1, 1, -3, 3, -1, -1, -3, 1, 3, 1, -1, -3, -1, -3, 1, -3, -3, -3, -3 },
    .{ -3, 3, 1, 3, -1, 1, -3, 1, -3, 1, -1, -3, -1, -3, -3, -3, -3, -1, -1, -1, 1, 1, -3, -3 },
    .{ -3, 1, 3, -1, 1, -1, 3, -3, 3, -1, -3, -1, -3, 3, -1, -1, -1, -3, -1, -1, -3, 3, 3, -3 },
    .{ -3, 1, -3, 3, -1, -1, -1, -3, 3, 1, -1, -3, -1, 1, 3, -1, 1, -1, 1, -3, -3, -3, -3, -3 },
    .{ 1, 1, -1, -3, -1, 1, 1, -3, 1, -1, 1, -3, 3, -3, -3, 3, -1, -3, 1, 3, -3, 1, -3, -3 },
    .{ -3, -3, -3, -1, 3, -3, 3, 1, 3, 1, -3, -1, -1, -3, 1, 1, 3, 1, -1, -3, 3, 1, 3, -3 },
    .{ -3, 3, -1, 3, 1, -1, -1, -1, 3, 3, 1, 1, 1, 3, 3, 1, -3, -3, -1, 1, -3, 1, 3, -3 },
    .{ 3, -3, 3, -1, -3, 1, 3, 1, -1, -1, -3, -1, 3, -3, 3, -1, -1, 3, 3, -3, -3, 3, -3, -3 },
    .{ -3, 3, -1, 3, -1, 3, 3, 1, 1, -3, 1, 3, -3, 3, -3, -3, -1, 1, 3, -3, -1, -1, -3, -3 },
    .{ -3, 1, -3, -1, -1, 3, 1, 3, -3, 1, -1, 3, 3, -1, -3, 3, -3, -1, -1, -3, -3, -3, 3, -3 },
    .{ -3, -1, -1, -3, 1, -3, -3, -1, -1, 3, -1, 1, -1, 3, 1, -3, -1, 3, 1, 1, -1, -1, -3, -3 },
    .{ -3, -3, 1, -1, 3, 3, -3, -1, 1, -1, -1, 1, 1, -1, -1, 3, -3, 1, -3, 1, -1, -1, -1, -3 },
    .{ 3, -1, 3, -1, 1, -3, 1, 1, -3, -3, 3, -3, -1, -1, -1, -1, -1, -3, -3, -1, 1, 1, -3, -3 },
    .{ -3, 1, -3, 1, -3, -3, 1, -3, 1, -3, -3, -3, -3, -3, 1, -3, -3, 1, 1, -3, 1, 1, -3, -3 },
    .{ -3, -3, 3, 3, 1, -1, -1, -1, 1, -3, -1, 1, -1, 3, -3, -1, -3, -1, -1, 1, -3, 3, -1, -3 },
    .{ -3, -3, -1, -1, -1, -3, 1, -1, -3, -1, 3, -3, 1, -3, 3, -3, 3, 3, 1, -1, -1, 1, -3, -3 },
    .{ 3, -1, 1, -1, 3, -3, 1, 1, 3, -1, -3, 3, 1, -3, 3, -1, -1, -1, -1, 1, -3, -3, -3, -3 },
    .{ -3, 1, -3, 3, -3, 1, -3, 3, 1, -1, -3, -1, -3, -3, -3, -3, 1, 3, -1, 1, 3, 3, 3, -3 },
    .{ -3, -1, 1, -3, -1, -1, 1, 1, 1, 3, 3, -1, 1, -1, 1, -1, -1, -3, -3, -3, 3, 1, -1, -3 },
    .{ -3, 3, -1, -3, -1, -1, -1, 3, -1, -1, 3, -3, -1, 3, -3, 3, -3, -1, 3, 1, 1, -1, -3, -3 },
    .{ -3, 1, -1, -3, -3, -1, 1, -3, -1, -3, 1, 1, -1, 1, 1, 3, 3, 3, -1, 1, -1, 1, -1, -3 },
    .{ -1, 3, -1, -1, 3, 3, -1, -1, -1, 3, -1, -3, 1, 3, 1, 1, -3, -3, -3, -1, -3, -1, -3, -3 },
    .{ 3, -3, -3, -1, 3, 3, -3, -1, 3, 1, 1, 1, 3, -1, 3, -3, -1, 3, -1, 3, 1, -1, -3, -3 },
    .{ -3, 1, -3, 1, -3, 1, 1, 3, 1, -3, -3, -1, 1, 3, -1, -3, 3, 1, -1, -3, -3, -3, -3, -3 },
    .{ 3, -3, -1, 1, 3, -1, -1, -3, -1, 3, -1, -3, -1, -3, 3, -1, 3, 1, 1, -3, 3, -3, -3, -3 },
};

fn lowPaprIsPrime(n: u32) bool {
    if (n < 2) return false;
    var d: u32 = 2;
    while (d * d <= n) : (d += 1) {
        if (n % d == 0) return false;
    }
    return true;
}

fn lowPaprPrimeLower(n: u32) u32 {
    if (n <= 2) return 2;
    var p: u32 = n - 1;
    while (p > 2 and !lowPaprIsPrime(p)) : (p -= 1) {}
    return p;
}

fn lowPaprGetNZc(m_zc: u32) u32 {
    if (m_zc >= 36) return lowPaprPrimeLower(m_zc);
    if (m_zc == 30) return 31;
    return 4;
}

fn lowPaprZcQ(u: u32, v: u32, n_zc: u32) i32 {
    const n_sz: f32 = @floatFromInt(n_zc);
    const q_hat: f32 = n_sz * @as(f32, @floatFromInt(u + 1)) / 31.0;
    const two_q: u32 = @intFromFloat(2.0 * q_hat);
    var q_d: f64 = @as(f64, q_hat) + 0.5;
    if ((two_q % 2) == 0) {
        q_d += @floatFromInt(v);
    } else {
        q_d -= @floatFromInt(v);
    }
    const q_f: f32 = @floatCast(q_d);
    return @intFromFloat(q_f);
}

pub export fn srsran_phy_zig_low_papr_arg(
    m_zc: u32,
    u: u32,
    v: u32,
    out: ?[*]i32,
    out_len: u32,
) callconv(.c) i32 {
    if (out == null or out_len < m_zc) return 0;
    const o = out.?;
    if (m_zc == 6) {
        if (u >= low_papr_phi_6.len) return 0;
        for (low_papr_phi_6[u], 0..) |val, i| o[i] = val;
        return 1;
    }
    if (m_zc == 12) {
        if (u >= low_papr_phi_12.len) return 0;
        for (low_papr_phi_12[u], 0..) |val, i| o[i] = val;
        return 1;
    }
    if (m_zc == 18) {
        if (u >= low_papr_phi_18.len) return 0;
        for (low_papr_phi_18[u], 0..) |val, i| o[i] = val;
        return 1;
    }
    if (m_zc == 24) {
        if (u >= low_papr_phi_24.len) return 0;
        for (low_papr_phi_24[u], 0..) |val, i| o[i] = val;
        return 1;
    }
    if (m_zc == 30) {
        if (u >= 30) return 0;
        var n: u32 = 0;
        while (n < 30) : (n += 1) {
            const val: u64 = (@as(u64, u + 1) * @as(u64, n + 1) * @as(u64, n + 2)) % 62;
            o[n] = -@as(i32, @intCast(val));
        }
        return 1;
    }
    if (m_zc >= 36) {
        if (u >= 30 or v > 1) return 0;
        const n_zc = lowPaprGetNZc(m_zc);
        const q_i32 = lowPaprZcQ(u, v, n_zc);
        if (q_i32 < 0) return 0;
        const q: u64 = @intCast(q_i32);
        const mod_base: u64 = 2 * @as(u64, n_zc);
        var n: u32 = 0;
        while (n < m_zc) : (n += 1) {
            const m: u64 = n % n_zc;
            const val: u64 = (q * m * (m + 1)) % mod_base;
            o[n] = -@as(i32, @intCast(val));
        }
        return 1;
    }
    return 0;
}

pub const PdschValidatorParams = extern struct {
    dmrs_symbol_mask: u64,
    reserved_symbol_mask: u64,
    bwp_start_rb: u32,
    bwp_size_rb: u32,
    freq_alloc_bwp_valid: u32,
    vrb_mask_contiguous: u32,
    cp_extended: u32,
    dmrs_symbol_mask_size: u32,
    dmrs_is_type1: u32,
    nof_cdm_groups_without_data: u32,
    start_symbol_index: u32,
    nof_symbols: u32,
    nof_codewords: u32,
    tbs_lbrm_bytes: u32,
};

pub export fn srsran_phy_zig_pdsch_validate(params: ?*const PdschValidatorParams) callconv(.c) i32 {
    const p = params orelse return 1;
    const nof_symbols_slot: u32 = if (p.cp_extended != 0) 12 else 14;
    if (p.freq_alloc_bwp_valid == 0) return 1;
    if (p.dmrs_symbol_mask_size != nof_symbols_slot) return 2;
    if (p.dmrs_symbol_mask == 0) return 3;
    const first_dmrs: u32 = @intCast(@ctz(p.dmrs_symbol_mask));
    if (first_dmrs < p.start_symbol_index) return 4;
    const last_dmrs: u32 = 63 - @as(u32, @intCast(@clz(p.dmrs_symbol_mask)));
    if (last_dmrs >= p.start_symbol_index + p.nof_symbols) return 5;
    if (nof_symbols_slot < p.start_symbol_index + p.nof_symbols) return 6;
    if (p.dmrs_is_type1 == 0) return 7;
    if (p.nof_cdm_groups_without_data > 2) return 8;
    if (p.vrb_mask_contiguous == 0) return 9;
    if (p.nof_codewords != 1) return 10;
    if (p.tbs_lbrm_bytes == 0) return 11;
    if ((p.reserved_symbol_mask & p.dmrs_symbol_mask) != 0) return 12;
    return 0;
}

pub const PdcchValidatorParams = extern struct {
    duration: u32,
    cp_extended: u32,
    start_symbol_index: u32,
    cce_to_reg_interleaved: u32,
    reg_bundle_size: u32,
    interleaver_size: u32,
    aggregation_level: u32,
    nof_freq_resources: u32,
    cce_index: u32,
    payload_empty: u32,
    nof_layers: u32,
};

pub export fn srsran_phy_zig_pdcch_validate(params: ?*const PdcchValidatorParams) callconv(.c) i32 {
    const p = params orelse return 1;
    if (p.duration < 1 or p.duration > 3) return 1;
    const slot_duration: u32 = if (p.cp_extended != 0) 12 else 14;
    if (p.start_symbol_index + p.duration > slot_duration) return 2;
    const interleaved = p.cce_to_reg_interleaved != 0;
    const duration3 = p.duration == 3;
    if (interleaved and
        ((duration3 and p.reg_bundle_size != 3) or (!duration3 and p.reg_bundle_size != 2)) and
        p.reg_bundle_size != 6) return 3;
    if (interleaved and p.interleaver_size != 2 and p.interleaver_size != 3 and p.interleaver_size != 6) return 4;
    if (p.aggregation_level != 1 and p.aggregation_level != 2 and p.aggregation_level != 4 and
        p.aggregation_level != 8 and p.aggregation_level != 16) return 5;
    const nof_coreset_cce = p.nof_freq_resources * p.duration;
    if (p.cce_index + p.aggregation_level > nof_coreset_cce) return 6;
    if (p.payload_empty != 0) return 7;
    if (p.nof_layers != 1) return 8;
    return 0;
}

pub const PuschValidatorParams = extern struct {
    dmrs_symbol_mask: u64,
    bwp_start_rb: u32,
    bwp_size_rb: u32,
    ce_nof_prb: u32,
    nof_tx_layers: u32,
    ce_nof_tx_layers: u32,
    rx_ports_count: u32,
    ce_nof_rx_ports: u32,
    harq_ack_bits: u32,
    csi_part1_bits: u32,
    tbs_lbrm_bytes: u32,
    cp_extended: u32,
    dmrs_symbol_mask_size: u32,
    start_symbol_index: u32,
    nof_symbols: u32,
    has_dmrs_configuration: u32,
    dmrs_is_type1: u32,
    nof_cdm_groups_without_data: u32,
    freq_alloc_bwp_valid: u32,
    freq_alloc_contiguous: u32,
    transform_nof_prbs_valid: u32,
    csi_part2_size_valid: u32,
    dc_position_present: u32,
    dc_position: u32,
};

pub export fn srsran_phy_zig_pusch_validate(params: ?*const PuschValidatorParams) callconv(.c) i32 {
    const p = params orelse return 1;
    const nof_symbols_slot: u32 = if (p.cp_extended != 0) 12 else 14;
    if (p.bwp_start_rb + p.bwp_size_rb > p.ce_nof_prb) return 1;
    if (p.nof_tx_layers > p.ce_nof_tx_layers) return 2;
    if (p.rx_ports_count > p.ce_nof_rx_ports) return 3;
    if (p.freq_alloc_bwp_valid == 0) return 4;
    if (p.harq_ack_bits > 11 or p.csi_part1_bits > 11) return 5;
    if (p.csi_part2_size_valid == 0) return 6;
    if (p.tbs_lbrm_bytes == 0) return 7;
    if (p.dmrs_symbol_mask_size != nof_symbols_slot) return 8;
    if (p.dmrs_symbol_mask == 0) return 9;
    const first_dmrs: u32 = @intCast(@ctz(p.dmrs_symbol_mask));
    if (first_dmrs < p.start_symbol_index) return 10;
    const last_dmrs: u32 = 63 - @as(u32, @intCast(@clz(p.dmrs_symbol_mask)));
    if (last_dmrs >= p.start_symbol_index + p.nof_symbols) return 11;
    if (nof_symbols_slot < p.start_symbol_index + p.nof_symbols) return 12;
    if (p.has_dmrs_configuration != 0) {
        if (p.dmrs_is_type1 == 0) return 13;
        if (p.nof_cdm_groups_without_data != 2) return 14;
    } else {
        if (p.nof_tx_layers != 1) return 15;
        if (p.freq_alloc_contiguous == 0) return 16;
        if (p.transform_nof_prbs_valid == 0) return 17;
    }
    if (p.dc_position_present != 0 and p.dc_position >= p.ce_nof_prb * 12) return 18;
    return 0;
}

const mod_scheme_pi2_bpsk: u32 = 0;
const mod_scheme_bpsk: u32 = 1;
const mod_scheme_qpsk: u32 = 2;
const mod_scheme_qam16: u32 = 4;
const mod_scheme_qam64: u32 = 6;
const mod_scheme_qam256: u32 = 8;

fn modulationBitsPerSymbol(scheme: u32) u32 {
    return if (scheme == mod_scheme_pi2_bpsk) 1 else scheme;
}

fn modulationTableEntries(scheme: u32) u32 {
    return switch (scheme) {
        mod_scheme_qpsk => 4,
        mod_scheme_qam16 => 16,
        mod_scheme_qam64 => 64,
        mod_scheme_qam256 => 256,
        else => 0,
    };
}

fn bitBufferExtractPacked(input: [*]const u8, start: u32, count: u32) u32 {
    const byte_idx: usize = start / 8;
    const bit_mod: u32 = start % 8;
    const b0: u32 = input[byte_idx];
    const mask: u32 = (@as(u32, 1) << @intCast(count)) - 1;
    if (bit_mod + count <= 8) {
        const shift: u5 = @intCast(8 - bit_mod - count);
        return (b0 >> shift) & mask;
    }
    const b1: u32 = input[byte_idx + 1];
    const word: u32 = (b0 << 8) | b1;
    const shift: u5 = @intCast(16 - bit_mod - count);
    return (word >> shift) & mask;
}

const mod_inv_sqrt2: f32 = 0.70710678118654752440;

fn modulationMapSpecial(out: [*]f32, nof_symbols: u32, input: [*]const u8, scheme: u32) void {
    if (scheme == mod_scheme_bpsk) {
        var i: u32 = 0;
        while (i < nof_symbols) : (i += 1) {
            const bit = bitBufferExtractPacked(input, i, 1);
            const s: f32 = if (bit == 0) mod_inv_sqrt2 else -mod_inv_sqrt2;
            out[2 * i] = s;
            out[2 * i + 1] = s;
        }
    } else {
        var i: u32 = 0;
        while (i < nof_symbols) : (i += 1) {
            const bit = bitBufferExtractPacked(input, i, 1);
            if ((i & 1) == 0) {
                const s: f32 = if (bit == 0) mod_inv_sqrt2 else -mod_inv_sqrt2;
                out[2 * i] = s;
                out[2 * i + 1] = s;
            } else {
                if (bit == 0) {
                    out[2 * i] = -mod_inv_sqrt2;
                    out[2 * i + 1] = mod_inv_sqrt2;
                } else {
                    out[2 * i] = mod_inv_sqrt2;
                    out[2 * i + 1] = -mod_inv_sqrt2;
                }
            }
        }
    }
}

fn modulationMapSpecialCi8(out: [*]i8, nof_symbols: u32, input: [*]const u8, scheme: u32) void {
    if (scheme == mod_scheme_bpsk) {
        var i: u32 = 0;
        while (i < nof_symbols) : (i += 1) {
            const bit = bitBufferExtractPacked(input, i, 1);
            const v: i8 = if (bit == 0) 1 else -1;
            out[2 * i] = v;
            out[2 * i + 1] = v;
        }
    } else {
        var i: u32 = 0;
        while (i < nof_symbols) : (i += 1) {
            const bit = bitBufferExtractPacked(input, i, 1);
            if ((i & 1) == 0) {
                const v: i8 = if (bit == 0) 1 else -1;
                out[2 * i] = v;
                out[2 * i + 1] = v;
            } else {
                if (bit == 0) {
                    out[2 * i] = -1;
                    out[2 * i + 1] = 1;
                } else {
                    out[2 * i] = 1;
                    out[2 * i + 1] = -1;
                }
            }
        }
    }
}

fn modulationMapCf(
    out: [*]f32,
    nof_symbols: u32,
    input: [*]const u8,
    scheme: u32,
    table: [*]const f32,
) void {
    const bps = modulationBitsPerSymbol(scheme);
    var i_symbol: u32 = 0;
    if (scheme == mod_scheme_qpsk) {
        var i_byte: u32 = 0;
        const full = (nof_symbols / 4) * 4;
        while (i_symbol < full) {
            const byte = input[i_byte];
            i_byte += 1;
            const idx = [_]u32{ (byte >> 6) & 3, (byte >> 4) & 3, (byte >> 2) & 3, byte & 3 };
            for (idx) |v| {
                out[2 * i_symbol] = table[2 * v];
                out[2 * i_symbol + 1] = table[2 * v + 1];
                i_symbol += 1;
            }
        }
    } else if (scheme == mod_scheme_qam16) {
        var i_byte: u32 = 0;
        const full = (nof_symbols / 2) * 2;
        while (i_symbol < full) {
            const byte = input[i_byte];
            i_byte += 1;
            const idx = [_]u32{ byte >> 4, byte & 0b1111 };
            for (idx) |v| {
                out[2 * i_symbol] = table[2 * v];
                out[2 * i_symbol + 1] = table[2 * v + 1];
                i_symbol += 1;
            }
        }
    } else if (scheme == mod_scheme_qam64) {
        var i_byte: u32 = 0;
        const full = (nof_symbols / 4) * 4;
        while (i_symbol < full) {
            const byte0 = input[i_byte];
            const byte1 = input[i_byte + 1];
            const byte2 = input[i_byte + 2];
            i_byte += 3;
            const idx = [_]u32{
                byte0 >> 2,
                ((@as(u32, byte0 & 0b11) << 4) | (byte1 >> 4)),
                ((@as(u32, byte1 & 0b1111) << 2) | (byte2 >> 6)),
                byte2 & 0b111111,
            };
            for (idx) |v| {
                out[2 * i_symbol] = table[2 * v];
                out[2 * i_symbol + 1] = table[2 * v + 1];
                i_symbol += 1;
            }
        }
    } else if (scheme == mod_scheme_qam256) {
        while (i_symbol < nof_symbols) : (i_symbol += 1) {
            const v: u32 = input[i_symbol];
            out[2 * i_symbol] = table[2 * v];
            out[2 * i_symbol + 1] = table[2 * v + 1];
        }
        return;
    }
    while (i_symbol < nof_symbols) : (i_symbol += 1) {
        const v = bitBufferExtractPacked(input, bps * i_symbol, bps);
        out[2 * i_symbol] = table[2 * v];
        out[2 * i_symbol + 1] = table[2 * v + 1];
    }
}

fn modulationMapCi8(
    out: [*]i8,
    nof_symbols: u32,
    input: [*]const u8,
    scheme: u32,
    table: [*]const i8,
) void {
    const bps = modulationBitsPerSymbol(scheme);
    var i_symbol: u32 = 0;
    if (scheme == mod_scheme_qpsk) {
        var i_byte: u32 = 0;
        const full = (nof_symbols / 4) * 4;
        while (i_symbol < full) {
            const byte = input[i_byte];
            i_byte += 1;
            const idx = [_]u32{ (byte >> 6) & 3, (byte >> 4) & 3, (byte >> 2) & 3, byte & 3 };
            for (idx) |v| {
                out[2 * i_symbol] = table[2 * v];
                out[2 * i_symbol + 1] = table[2 * v + 1];
                i_symbol += 1;
            }
        }
    } else if (scheme == mod_scheme_qam16) {
        var i_byte: u32 = 0;
        const full = (nof_symbols / 2) * 2;
        while (i_symbol < full) {
            const byte = input[i_byte];
            i_byte += 1;
            const idx = [_]u32{ byte >> 4, byte & 0b1111 };
            for (idx) |v| {
                out[2 * i_symbol] = table[2 * v];
                out[2 * i_symbol + 1] = table[2 * v + 1];
                i_symbol += 1;
            }
        }
    } else if (scheme == mod_scheme_qam64) {
        var i_byte: u32 = 0;
        const full = (nof_symbols / 4) * 4;
        while (i_symbol < full) {
            const byte0 = input[i_byte];
            const byte1 = input[i_byte + 1];
            const byte2 = input[i_byte + 2];
            i_byte += 3;
            const idx = [_]u32{
                byte0 >> 2,
                ((@as(u32, byte0 & 0b11) << 4) | (byte1 >> 4)),
                ((@as(u32, byte1 & 0b1111) << 2) | (byte2 >> 6)),
                byte2 & 0b111111,
            };
            for (idx) |v| {
                out[2 * i_symbol] = table[2 * v];
                out[2 * i_symbol + 1] = table[2 * v + 1];
                i_symbol += 1;
            }
        }
    } else if (scheme == mod_scheme_qam256) {
        while (i_symbol < nof_symbols) : (i_symbol += 1) {
            const v: u32 = input[i_symbol];
            out[2 * i_symbol] = table[2 * v];
            out[2 * i_symbol + 1] = table[2 * v + 1];
        }
        return;
    }
    while (i_symbol < nof_symbols) : (i_symbol += 1) {
        const v = bitBufferExtractPacked(input, bps * i_symbol, bps);
        out[2 * i_symbol] = table[2 * v];
        out[2 * i_symbol + 1] = table[2 * v + 1];
    }
}

fn modulationMapF32Validate(
    out: ?[*]f32,
    nof_symbols: u32,
    input: ?[*]const u8,
    input_bits: u32,
    scheme: u32,
    table: ?[*]const f32,
    table_entries: u32,
) bool {
    if (scheme != mod_scheme_pi2_bpsk and scheme != mod_scheme_bpsk and
        scheme != mod_scheme_qpsk and scheme != mod_scheme_qam16 and
        scheme != mod_scheme_qam64 and scheme != mod_scheme_qam256) return false;
    const bps = modulationBitsPerSymbol(scheme);
    if (nof_symbols > input_bits / bps or input_bits != nof_symbols * bps) return false;
    if (nof_symbols > 0 and (out == null or input == null)) return false;
    const req_entries = modulationTableEntries(scheme);
    if (req_entries != 0 and (table == null or table_entries < req_entries)) return false;
    return true;
}

pub export fn srsran_phy_zig_modulation_map_cf(
    out: ?[*]f32,
    nof_symbols: u32,
    input: ?[*]const u8,
    input_bits: u32,
    scheme: u32,
    table: ?[*]const f32,
    table_entries: u32,
) callconv(.c) i32 {
    if (!modulationMapF32Validate(out, nof_symbols, input, input_bits, scheme, table, table_entries)) return 0;
    if (nof_symbols == 0) return 1;
    const o = out.?;
    const inp = input.?;
    if (scheme == mod_scheme_pi2_bpsk or scheme == mod_scheme_bpsk) {
        modulationMapSpecial(o, nof_symbols, inp, scheme);
    } else {
        modulationMapCf(o, nof_symbols, inp, scheme, table.?);
    }
    return 1;
}

pub export fn srsran_phy_zig_modulation_map_ci8(
    out: ?[*]i8,
    nof_symbols: u32,
    input: ?[*]const u8,
    input_bits: u32,
    scheme: u32,
    table: ?[*]const i8,
    table_entries: u32,
) callconv(.c) i32 {
    // Validate scheme/bit counts/output/table using the same rules.
    if (scheme != mod_scheme_pi2_bpsk and scheme != mod_scheme_bpsk and
        scheme != mod_scheme_qpsk and scheme != mod_scheme_qam16 and
        scheme != mod_scheme_qam64 and scheme != mod_scheme_qam256) return 0;
    const bps = modulationBitsPerSymbol(scheme);
    if (input_bits != nof_symbols * bps) return 0;
    if (nof_symbols > 0 and (out == null or input == null)) return 0;
    const req_entries = modulationTableEntries(scheme);
    if (req_entries != 0 and (table == null or table_entries < req_entries)) return 0;
    if (nof_symbols == 0) return 1;
    const o = out.?;
    const inp = input.?;
    if (scheme == mod_scheme_pi2_bpsk or scheme == mod_scheme_bpsk) {
        modulationMapSpecialCi8(o, nof_symbols, inp, scheme);
    } else {
        modulationMapCi8(o, nof_symbols, inp, scheme, table.?);
    }
    return 1;
}

pub export fn srsran_phy_zig_prach_threshold_flag(
    nof_rx_ports: u32,
    scs: u32,
    format: u32,
    zero_correlation_zone: u32,
    combine_symbols: c_int,
) callconv(.c) i32 {
    return @intCast(prach_thresholds.thresholdFlag(
        nof_rx_ports,
        scs,
        format,
        zero_correlation_zone,
        combine_symbols != 0,
    ));
}

pub const PucchValidatorParams = extern struct {
    bwp_start_rb: u32,
    bwp_size_rb: u32,
    starting_prb: u32,
    second_hop_present: u32,
    second_hop_prb: u32,
    nof_prb: u32,
    start_symbol_index: u32,
    nof_symbols: u32,
    cp_extended: u32,
    ce_nof_prb: u32,
    ce_nof_symbols: u32,
    ce_nof_rx_ports: u32,
    ports_count: u32,
    nof_harq_ack: u32,
    sr_opportunity: u32,
    initial_cyclic_shift: u32,
    n_id: u32,
    nof_sr: u32,
    nof_csi_part1: u32,
    nof_csi_part2: u32,
    occ_length: u32,
    effective_code_rate: f32,
};

fn pucchSlotSymbols(cp_extended: u32) u32 {
    return if (cp_extended != 0) 12 else 14;
}

fn pucchUciBits(p: *const PucchValidatorParams) u32 {
    return p.nof_harq_ack + p.nof_sr + p.nof_csi_part1 + p.nof_csi_part2;
}

pub export fn srsran_phy_zig_pucch_validate_format0(params: ?*const PucchValidatorParams) callconv(.c) i32 {
    const p = params orelse return 1;
    if (p.bwp_start_rb + p.bwp_size_rb > 275) return 1;
    if (p.starting_prb >= p.bwp_size_rb) return 2;
    if (p.second_hop_present != 0 and p.second_hop_prb >= p.bwp_size_rb) return 3;
    if (p.nof_symbols < 1 or p.nof_symbols > 2) return 4;
    if (p.start_symbol_index + p.nof_symbols > pucchSlotSymbols(p.cp_extended)) return 5;
    if (p.initial_cyclic_shift >= 12) return 6;
    if (p.n_id >= 1024) return 7;
    if (p.nof_harq_ack == 0 and p.sr_opportunity == 0) return 8;
    if (p.nof_harq_ack > 2) return 9;
    if (p.ports_count == 0) return 10;
    return 0;
}

pub export fn srsran_phy_zig_pucch_validate_format1(params: ?*const PucchValidatorParams) callconv(.c) i32 {
    const p = params orelse return 1;
    if (p.bwp_start_rb + p.bwp_size_rb > p.ce_nof_prb) return 1;
    if (p.starting_prb >= p.bwp_size_rb) return 2;
    if (p.second_hop_present != 0 and p.second_hop_prb >= p.bwp_size_rb) return 3;
    if (p.start_symbol_index + p.nof_symbols > pucchSlotSymbols(p.cp_extended)) return 4;
    if (p.start_symbol_index + p.nof_symbols > p.ce_nof_symbols) return 5;
    if (p.ports_count == 0) return 6;
    if (p.ports_count > p.ce_nof_rx_ports) return 7;
    return 0;
}

pub export fn srsran_phy_zig_pucch_validate_format2(params: ?*const PucchValidatorParams) callconv(.c) i32 {
    const p = params orelse return 1;
    if (p.bwp_start_rb + p.bwp_size_rb > p.ce_nof_prb) return 1;
    if (p.starting_prb + p.nof_prb > p.bwp_size_rb) return 2;
    if (p.start_symbol_index + p.nof_symbols > pucchSlotSymbols(p.cp_extended)) return 3;
    if (p.start_symbol_index + p.nof_symbols > p.ce_nof_symbols) return 4;
    if (p.ports_count == 0) return 5;
    if (p.ports_count > p.ce_nof_rx_ports) return 6;
    if (p.nof_csi_part2 != 0) return 7;
    if (p.effective_code_rate > @as(f32, 0.80)) return 8;
    const uci = pucchUciBits(p);
    if (uci < 3 or uci > 1706) return 9;
    return 0;
}

pub export fn srsran_phy_zig_pucch_validate_format3(params: ?*const PucchValidatorParams) callconv(.c) i32 {
    const p = params orelse return 1;
    if (p.bwp_start_rb + p.bwp_size_rb > p.ce_nof_prb) return 1;
    if (p.starting_prb + p.nof_prb > p.bwp_size_rb) return 2;
    if (p.start_symbol_index + p.nof_symbols > pucchSlotSymbols(p.cp_extended)) return 3;
    if (p.start_symbol_index + p.nof_symbols > p.ce_nof_symbols) return 4;
    if (p.ports_count == 0) return 5;
    if (p.ports_count > p.ce_nof_rx_ports) return 6;
    if (p.nof_csi_part2 != 0) return 7;
    if (p.effective_code_rate > @as(f32, 0.80)) return 8;
    const uci = pucchUciBits(p);
    if (uci < 3 or uci > 1706) return 9;
    if (p.nof_prb < 1 or p.nof_prb > 16) return 10;
    return 0;
}

pub export fn srsran_phy_zig_pucch_validate_format4(params: ?*const PucchValidatorParams) callconv(.c) i32 {
    const p = params orelse return 1;
    if (p.bwp_start_rb + p.bwp_size_rb > p.ce_nof_prb) return 1;
    if (p.starting_prb + 1 > p.bwp_size_rb) return 2;
    if (p.start_symbol_index + p.nof_symbols > pucchSlotSymbols(p.cp_extended)) return 3;
    if (p.start_symbol_index + p.nof_symbols > p.ce_nof_symbols) return 4;
    if (p.ports_count == 0) return 5;
    if (p.ports_count > p.ce_nof_rx_ports) return 6;
    if (p.nof_csi_part2 != 0) return 7;
    if (p.effective_code_rate > @as(f32, 0.80)) return 8;
    const uci = pucchUciBits(p);
    if (uci < 3 or uci > 1706) return 9;
    if (p.occ_length != 2 and p.occ_length != 4) return 10;
    return 0;
}

const polar_nmax: u32 = 1024;
const polar_emax: u32 = 8192;

pub export fn srsran_phy_zig_polar_encode(
    out: ?[*]u8,
    out_len: u32,
    input: ?[*]const u8,
    code_size_log: u32,
) callconv(.c) u32 {
    if (out == null or input == null or code_size_log == 0 or code_size_log > 10) return 0;
    const n: u32 = @as(u32, 1) << @intCast(code_size_log);
    if (out_len < n) return 0;
    const o = out.?;
    const inp = input.?;
    var i: u32 = 0;
    while (i < n) : (i += 1) o[i] = inp[i];
    var half: u32 = 1;
    while (half < n) : (half <<= 1) {
        var base: u32 = 0;
        while (base < n) : (base += 2 * half) {
            var j: u32 = 0;
            while (j < half) : (j += 1) {
                const dst = base + j;
                o[dst] = o[dst] ^ o[dst + half];
            }
        }
    }
    return 1;
}

fn polarChInterleaveTx(src: []const u8, dst: []u8, e: u32) void {
    var s: u32 = 1;
    var t: u32 = 1;
    while (s < e) {
        t += 1;
        s += t;
    }
    var i_out: u32 = 0;
    var r: u32 = 0;
    while (r < t) : (r += 1) {
        var i_in: u32 = r;
        var c: u32 = 0;
        while (c < t - r) : (c += 1) {
            if (i_in < e) {
                dst[i_out] = src[i_in];
                i_out += 1;
                i_in += t - c;
            } else {
                break;
            }
        }
    }
}

pub export fn srsran_phy_zig_polar_rate_match(
    out: ?[*]u8,
    out_len: u32,
    input: ?[*]const u8,
    input_len: u32,
    n: u32,
    interleaver: ?[*]const u16,
    e: u32,
    k: u32,
    ibil_present: c_int,
) callconv(.c) u32 {
    if (out == null or input == null or interleaver == null) return 0;
    if (n == 0 or n > polar_nmax or e > polar_emax or out_len < e or input_len < n) return 0;
    var buf: [8192]u8 = undefined;
    const inp = input.?;
    const inter = interleaver.?;
    var j: u32 = 0;
    while (j < n) : (j += 1) {
        const idx = inter[j];
        if (idx >= n) return 0;
        buf[j] = inp[idx];
    }

    const src_start: u32 = if (e >= n) blk: {
        var idx: u32 = n;
        while (idx < e) : (idx += 1) {
            const target = idx % n;
            if (target >= n) return 0;
            buf[idx] = buf[target];
        }
        break :blk 0;
    } else if (16 * @as(u64, k) <= 7 * @as(u64, e)) n - e else 0;

    const o = out.?;
    if (ibil_present != 0) {
        polarChInterleaveTx(buf[src_start .. src_start + e], o[0..e], e);
    } else {
        var idx2: u32 = 0;
        while (idx2 < e) : (idx2 += 1) o[idx2] = buf[src_start + idx2];
    }
    return 1;
}

fn polarChInterleaveRx(src: []const i8, dst: []i8, e: u32) void {
    var s: u32 = 1;
    var t: u32 = 1;
    while (s < e) {
        t += 1;
        s += t;
    }
    var i_out: u32 = 0;
    var r: u32 = 0;
    while (r < t) : (r += 1) {
        var i_in: u32 = r;
        var c: u32 = 0;
        while (c < t - r) : (c += 1) {
            if (i_in < e) {
                dst[i_in] = src[i_out];
                i_out += 1;
                i_in += t - c;
            } else {
                break;
            }
        }
    }
}

pub export fn srsran_phy_zig_polar_rate_dematch(
    out: ?[*]i8,
    out_len: u32,
    input: ?[*]const i8,
    input_len: u32,
    n: u32,
    e: u32,
    k: u32,
    interleaver: ?[*]const u16,
    ibil_present: c_int,
) callconv(.c) u32 {
    if (out == null or input == null or interleaver == null) return 0;
    if (n == 0 or n > polar_nmax or e > polar_emax or out_len < n or input_len < e) return 0;
    var work: [9216]i8 = undefined;
    const e_off: u32 = polar_nmax;
    const inp = input.?;
    const inter = interleaver.?;

    if (ibil_present != 0) {
        polarChInterleaveRx(inp[0..e], work[e_off .. e_off + e], e);
    } else {
        var i: u32 = 0;
        while (i < e) : (i += 1) work[e_off + i] = inp[i];
    }

    var y_off: u32 = e_off;
    if (e >= n) {
        var idx: u32 = n;
        while (idx < e) : (idx += 1) {
            const target = idx % n;
            work[e_off + target] = llrPromotionSum(work[e_off + target], work[e_off + idx]);
        }
    } else if (16 * @as(u64, k) <= 7 * @as(u64, e)) {
        y_off = e_off - (n - e);
        var idx2: u32 = 0;
        while (idx2 < n - e) : (idx2 += 1) work[y_off + idx2] = 0;
    } else {
        var idx3: u32 = e;
        while (idx3 < n) : (idx3 += 1) work[e_off + idx3] = llr_inf;
    }

    const o = out.?;
    var j: u32 = 0;
    while (j < n) : (j += 1) {
        const idx = inter[j];
        if (idx >= n) return 0;
        o[idx] = work[y_off + j];
    }
    return 1;
}

fn shortBlockRateDematch(dst: []i8, input: []const i8) void {
    const nof_copy = @min(input.len, dst.len);
    var i: usize = 0;
    while (i < nof_copy) : (i += 1) dst[i] = input[i];
    if (input.len <= dst.len) {
        while (i < dst.len) : (i += 1) dst[i] = 0;
        return;
    }
    var rest = input[dst.len..];
    while (rest.len > 0) {
        const block_size = @min(dst.len, rest.len);
        var j: usize = 0;
        while (j < block_size) : (j += 1) dst[j] = llrSaturatedSum(dst[j], rest[j]);
        rest = rest[block_size..];
    }
}

fn shortBlockDotI32(a: []const i32, b: []const i32) i32 {
    var sum: i32 = 0;
    for (a, b) |av, bv| sum += av * bv;
    return sum;
}

fn shortBlockDetect2(output: []u8, input: []const i8) f64 {
    const nof_bits = 3;
    var llr_as_int: [nof_bits]i32 = undefined;
    if (input.len == nof_bits) {
        for (0..nof_bits) |i| llr_as_int[i] = input[i];
    } else {
        const step = input.len / 3 - 2;
        llr_as_int[0] = @as(i32, input[0]) + @as(i32, input[step + 3]);
        llr_as_int[1] = @as(i32, input[1]) + @as(i32, input[2 * step + 4]);
        llr_as_int[2] = @as(i32, input[step + 2]) + @as(i32, input[2 * step + 5]);
    }
    const table2 = [4][3]i32{
        .{ 1, 1, 1 },
        .{ -1, 1, -1 },
        .{ 1, -1, -1 },
        .{ -1, -1, 1 },
    };
    var max_idx: u32 = 0;
    var max_metric: f64 = 2.2250738585072014e-308;
    for (table2, 0..) |row, cdwd_idx| {
        const metric = shortBlockDotI32(&llr_as_int, &row);
        if (@as(f64, @floatFromInt(metric)) > max_metric) {
            max_metric = @floatFromInt(metric);
            max_idx = @intCast(cdwd_idx);
        }
    }
    output[0] = @intCast(max_idx & 1);
    output[1] = @intCast((max_idx >> 1) & 1);
    max_metric *= max_metric;
    var in_norm_sqr: i32 = 0;
    for (llr_as_int) |v| in_norm_sqr += v * v;
    return 2.0 * max_metric / (3.0 * @as(f64, @floatFromInt(in_norm_sqr)) - max_metric);
}

fn shortBlockDetect3To11(output: []u8, input: []const i8, detect_table: []const i8) f64 {
    const out_size = output.len;
    const nof_codewords: u32 = @as(u32, 1) << @intCast(out_size - 1);
    var max_idx: u32 = 0;
    var max_metric: f64 = 2.2250738585072014e-308;
    var bit0: u8 = 0;
    var cdwd_idx: u32 = 0;
    while (cdwd_idx < nof_codewords) : (cdwd_idx += 1) {
        var metric: i32 = 0;
        const row = detect_table[cdwd_idx * 32 .. cdwd_idx * 32 + 32];
        for (input, 0..32) |x, i| {
            metric += @as(i32, x) * @as(i32, row[i]);
        }
        const metric_abs = if (metric < 0) -metric else metric;
        if (@as(f64, @floatFromInt(metric_abs)) > max_metric) {
            max_metric = @floatFromInt(metric_abs);
            max_idx = cdwd_idx;
            bit0 = if (metric < 0) 1 else 0;
        }
    }
    const value: u32 = 2 * max_idx + bit0;
    for (0..out_size) |i| {
        output[i] = @intCast((value >> @intCast(i)) & 1);
    }
    max_metric *= max_metric;
    var in_norm_sqr: i32 = 0;
    for (input) |x| {
        const xi: i32 = x;
        in_norm_sqr += xi * xi;
    }
    return 31.0 * max_metric / (32.0 * @as(f64, @floatFromInt(in_norm_sqr)) - max_metric);
}

pub export fn srsran_phy_zig_short_block_detect(
    output: ?[*]u8,
    output_len: u32,
    input: ?[*]const i8,
    input_len: u32,
    bits_per_symbol: u32,
    detect_table: ?[*]const i8,
) callconv(.c) u32 {
    if (output_len > 0 and output == null) return 0;
    if (input_len > 0 and input == null) {
        if (output) |o| {
            var j: u32 = 0;
            while (j < output_len) : (j += 1) o[j] = 1;
        }
        return 0;
    }
    if (output_len == 0 or output_len > 11 or bits_per_symbol == 0) return 0;
    const o = output orelse return 0;
    const out_slice = o[0..output_len];

    const inp: []const i8 = if (input_len == 0) &[_]i8{} else (input.?)[0..input_len];
    const min_bits = [11]u32{ 2, 3, 9, 10, 11, 12, 13, 14, 14, 15, 17 };
    var nonzero: u32 = 0;
    for (inp) |v| {
        if (v != 0) nonzero += 1;
    }
    var valid = nonzero >= min_bits[output_len - 1];
    if (output_len <= 2 and input_len < bits_per_symbol) valid = false;
    if (!valid) {
        for (out_slice) |*v| v.* = 1;
        return 0;
    }

    var tmp: [32]i8 = undefined;
    var max_metric: f64 = 0;
    if (output_len == 1) {
        const tmp_len = bits_per_symbol;
        shortBlockRateDematch(tmp[0..tmp_len], inp);
        out_slice[0] = if (tmp[0] > 0) 0 else 1;
        max_metric = 1;
    } else if (output_len == 2) {
        const tmp_len = 3 * bits_per_symbol;
        shortBlockRateDematch(tmp[0..tmp_len], inp);
        max_metric = shortBlockDetect2(out_slice[0..2], tmp[0..tmp_len]);
    } else {
        const table = detect_table orelse return 0;
        shortBlockRateDematch(tmp[0..32], inp);
        max_metric = shortBlockDetect3To11(out_slice, tmp[0..32], table[0 .. 1024 * 32]);
    }
    const thresholds = [11]f64{ 0, 0, 12, 14, 16, 18, 20, 22, 24, 26, 29 };
    return if (max_metric > thresholds[output_len - 1]) 1 else 0;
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
pub const srsran_phy_zig_p4_eq_f64 = @import("p4.zig").srsran_phy_zig_p4_eq_f64;
pub const srsran_phy_zig_p4_ne_f64 = @import("p4.zig").srsran_phy_zig_p4_ne_f64;
pub const srsran_phy_zig_p4_lt_f64 = @import("p4.zig").srsran_phy_zig_p4_lt_f64;
pub const srsran_phy_zig_p4_le_f64 = @import("p4.zig").srsran_phy_zig_p4_le_f64;
pub const srsran_phy_zig_p4_gt_f64 = @import("p4.zig").srsran_phy_zig_p4_gt_f64;
pub const srsran_phy_zig_p4_ge_f64 = @import("p4.zig").srsran_phy_zig_p4_ge_f64;
pub const srsran_phy_zig_p4_bool_identity = @import("p4.zig").srsran_phy_zig_p4_bool_identity;
pub const srsran_phy_zig_p4_factory_enabled = @import("p4.zig").srsran_phy_zig_p4_factory_enabled;
pub const srsran_phy_zig_p4_anchor = @import("p4.zig").srsran_phy_zig_p4_anchor;

comptime {
    _ = @import("p4.zig");
}
