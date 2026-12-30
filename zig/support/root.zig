// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of support primitives migrated in M3.

const std = @import("std");

const prime_numbers = [_]u32{
    2,    3,    5,    7,    11,   13,   17,   19,   23,   29,   31,   37,   41,   43,   47,   53,
    59,   61,   67,   71,   73,   79,   83,   89,   97,   101,  103,  107,  109,  113,  127,  131,
    137,  139,  149,  151,  157,  163,  167,  173,  179,  181,  191,  193,  197,  199,  211,  223,
    227,  229,  233,  239,  241,  251,  257,  263,  269,  271,  277,  281,  283,  293,  307,  311,
    313,  317,  331,  337,  347,  349,  353,  359,  367,  373,  379,  383,  389,  397,  401,  409,
    419,  421,  431,  433,  439,  443,  449,  457,  461,  463,  467,  479,  487,  491,  499,  503,
    509,  521,  523,  541,  547,  557,  563,  569,  571,  577,  587,  593,  599,  601,  607,  613,
    617,  619,  631,  641,  643,  647,  653,  659,  661,  673,  677,  683,  691,  701,  709,  719,
    727,  733,  739,  743,  751,  757,  761,  769,  773,  787,  797,  809,  811,  821,  823,  827,
    829,  839,  853,  857,  859,  863,  877,  881,  883,  887,  907,  911,  919,  929,  937,  941,
    947,  953,  967,  971,  977,  983,  991,  997,  1009, 1013, 1019, 1021, 1031, 1033, 1039, 1049,
    1051, 1061, 1063, 1069, 1087, 1091, 1093, 1097, 1103, 1109, 1117, 1123, 1129, 1151, 1153, 1163,
    1171, 1181, 1187, 1193, 1201, 1213, 1217, 1223, 1229, 1231, 1237, 1249, 1259, 1277, 1279, 1283,
    1289, 1291, 1297, 1301, 1303, 1307, 1319, 1321, 1327, 1361, 1367, 1373, 1381, 1399, 1409, 1423,
    1427, 1429, 1433, 1439, 1447, 1451, 1453, 1459, 1471, 1481, 1483, 1487, 1489, 1493, 1499, 1511,
    1523, 1531, 1543, 1549, 1553, 1559, 1567, 1571, 1579, 1583, 1597, 1601, 1607, 1609, 1613, 1619,
    1621, 1627, 1637, 1657, 1663, 1667, 1669, 1693, 1697, 1699, 1709, 1721, 1723, 1733, 1741, 1747,
    1753, 1759, 1777, 1783, 1787, 1789, 1801, 1811, 1823, 1831, 1847, 1861, 1867, 1871, 1873, 1877,
    1879, 1889, 1901, 1907, 1913, 1931, 1933, 1949, 1951, 1973, 1979, 1987, 1993, 1997, 1999, 2003,
    2011, 2017, 2027, 2029, 2039, 2053, 2063, 2069, 2081, 2083, 2087, 2089, 2099, 2111, 2113, 2129,
    2131, 2137, 2141, 2143, 2153, 2161, 2179, 2203, 2207, 2213, 2221, 2237, 2239, 2243, 2251, 2267,
    2269, 2273, 2281, 2287, 2293, 2297, 2309, 2311, 2333, 2339, 2341, 2347, 2351, 2357, 2371, 2377,
    2381, 2383, 2389, 2393, 2399, 2411, 2417, 2423, 2437, 2441, 2447, 2459, 2467, 2473, 2477, 2503,
    2521, 2531, 2539, 2543, 2549, 2551, 2557, 2579, 2591, 2593, 2609, 2617, 2621, 2633, 2647, 2657,
    2659, 2663, 2671, 2677, 2683, 2687, 2689, 2693, 2699, 2707, 2711, 2713, 2719, 2729, 2731, 2741,
    2749, 2753, 2767, 2777, 2789, 2791, 2797, 2801, 2803, 2819, 2833, 2837, 2843, 2851, 2857, 2861,
    2879, 2887, 2897, 2903, 2909, 2917, 2927, 2939, 2953, 2957, 2963, 2969, 2971, 2999, 3001, 3011,
    3019, 3023, 3037, 3041, 3049, 3061, 3067, 3079, 3083, 3089, 3109, 3119, 3121, 3137, 3163, 3167,
    3169, 3181, 3187, 3191, 3203, 3209, 3217, 3221, 3229, 3251, 3253, 3257, 3259, 3271, 3299,
};

pub fn primeGreaterThan(n: u32) ?u32 {
    for (prime_numbers) |p| {
        if (p > n) return p;
    }
    return null;
}

pub fn primeLowerThan(n: u32) ?u32 {
    if (n >= prime_numbers[prime_numbers.len - 1]) return null;
    var i: usize = prime_numbers.len;
    while (i > 0) {
        i -= 1;
        if (prime_numbers[i] < n) return prime_numbers[i];
    }
    return 2;
}

pub export fn srsran_support_zig_prime_greater_than(n: c_uint, out: ?*c_uint) callconv(.c) c_int {
    const result = primeGreaterThan(@intCast(n)) orelse return -2;
    const dst = out orelse return -1;
    dst.* = @intCast(result);
    return 0;
}

pub export fn srsran_support_zig_prime_lower_than(n: c_uint, out: ?*c_uint) callconv(.c) c_int {
    const result = primeLowerThan(@intCast(n)) orelse return -1;
    const dst = out orelse return -1;
    dst.* = @intCast(result);
    return 0;
}

pub const BitWriter = extern struct {
    ctx: ?*anyopaque,
    append_zero_byte: ?*const fn (?*anyopaque) callconv(.c) c_int,
    add_last_byte: ?*const fn (?*anyopaque, u8) callconv(.c) c_int,
};

pub const BitReader = extern struct {
    ctx: ?*anyopaque,
    is_end: ?*const fn (?*anyopaque) callconv(.c) c_int,
    current_byte: ?*const fn (?*anyopaque) callconv(.c) u8,
    advance_byte: ?*const fn (?*anyopaque) callconv(.c) void,
};

pub export fn srsran_support_zig_bit_encode_pack(
    writer: ?*const BitWriter,
    offset: ?*u8,
    val_in: u64,
    n_bits_in: u32,
) callconv(.c) c_int {
    const w = writer orelse return 0;
    const off_ptr = offset orelse return 0;
    const append_zero = w.append_zero_byte orelse return 0;
    const add_last = w.add_last_byte orelse return 0;
    if (n_bits_in > 64) return 0;

    var val = val_in;
    var n_bits = @as(u32, @intCast(n_bits_in));
    var off = off_ptr.*;
    while (n_bits > 0) {
        if (off == 0) {
            if (append_zero(w.ctx) == 0) return 0;
        }
        if (n_bits < 64) {
            const shift: u6 = @intCast(n_bits);
            const mask = (@as(u64, 1) << shift) - 1;
            val &= mask;
        }
        if (8 - @as(u32, off) > n_bits) {
            const shift: u6 = @intCast(8 - @as(u32, off) - n_bits);
            const shifted: u8 = @truncate(val << shift);
            if (add_last(w.ctx, shifted) == 0) return 0;
            off += @intCast(n_bits);
            n_bits = 0;
            continue;
        }
        const shift: u6 = @intCast(n_bits - 8 + @as(u32, off));
        const shifted: u8 = @truncate(val >> shift);
        if (add_last(w.ctx, shifted) == 0) return 0;
        n_bits -= 8 - @as(u32, off);
        off = 0;
    }
    off_ptr.* = off;
    return 1;
}

pub export fn srsran_support_zig_bit_decode_advance(
    offset: ?*u8,
    remaining_bytes: usize,
    n_bits: u32,
    bytes_to_advance: ?*usize,
) callconv(.c) c_int {
    const off_ptr = offset orelse return 0;
    const out = bytes_to_advance orelse return 0;
    const total: u64 = @as(u64, off_ptr.*) + @as(u64, n_bits);
    const bytes_required: u64 = (total + 7) / 8;
    if (bytes_required > @as(u64, remaining_bytes)) return 0;
    out.* = @intCast(total / 8);
    off_ptr.* = @intCast(total % 8);
    return 1;
}

pub export fn srsran_support_zig_bit_decode_bits(
    reader: ?*const BitReader,
    offset: ?*u8,
    n_bits_in: u32,
    out: ?*u64,
) callconv(.c) c_int {
    const r = reader orelse return 0;
    const off_ptr = offset orelse return 0;
    const dst = out orelse return 0;
    const is_end = r.is_end orelse return 0;
    const current_byte = r.current_byte orelse return 0;
    const advance_byte = r.advance_byte orelse return 0;

    var val: u64 = 0;
    var n_bits: u32 = @intCast(n_bits_in);
    var off = off_ptr.*;
    while (n_bits > 0) {
        if (is_end(r.ctx) != 0) {
            off_ptr.* = off;
            dst.* = val;
            return 0;
        }
        const space: u32 = 8 - @as(u32, off);
        if (space > n_bits) {
            const shift_l: u5 = @intCast(space);
            const shift_r: u5 = @intCast(space - n_bits);
            const mask: u8 = @truncate((@as(u32, 1) << shift_l) - (@as(u32, 1) << shift_r));
            const b: u8 = current_byte(r.ctx) & mask;
            const b_shift: u3 = @intCast(space - n_bits);
            val += @as(u64, b >> b_shift);
            off += @intCast(n_bits);
            n_bits = 0;
            continue;
        }
        const shift: u5 = @intCast(space);
        const mask: u8 = @truncate((@as(u32, 1) << shift) - 1);
        const b: u8 = current_byte(r.ctx) & mask;
        const out_shift: u6 = @intCast(n_bits - 8 + @as(u32, off));
        val += @as(u64, b) << out_shift;
        n_bits -= space;
        off = 0;
        advance_byte(r.ctx);
    }
    off_ptr.* = off;
    dst.* = val;
    return 1;
}

pub export fn srsran_support_zig_bit_decode_bytes(
    reader: ?*const BitReader,
    offset: ?*u8,
    out: ?[*]u8,
    len: usize,
    remaining_bytes: usize,
) callconv(.c) c_int {
    if (len == 0) return 1;
    if (len > remaining_bytes) return 0;
    const dst = out orelse return 0;
    for (0..len) |i| {
        var value: u64 = 0;
        if (srsran_support_zig_bit_decode_bits(reader, offset, 8, &value) == 0) return 0;
        dst[i] = @truncate(value);
    }
    return 1;
}
