// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of RAN domain calculations migrated in M5.

const std = @import("std");

const tbs_valid_table = [_]u16{
    24,   24,   24,   24,   32,   40,   48,   56,   64,   72,   80,   88,   96,   104,  112,  120,
    128,  136,  144,  152,  160,  168,  176,  184,  192,  208,  208,  224,  224,  240,  240,  256,
    256,  272,  272,  288,  288,  304,  304,  320,  320,  336,  336,  352,  352,  368,  368,  384,
    384,  408,  408,  408,  432,  432,  432,  456,  456,  456,  480,  480,  480,  504,  504,  504,
    528,  528,  528,  552,  552,  552,  576,  576,  576,  608,  608,  608,  608,  640,  640,  640,
    640,  672,  672,  672,  672,  704,  704,  704,  704,  736,  736,  736,  736,  768,  768,  768,
    768,  808,  808,  808,  808,  808,  848,  848,  848,  848,  848,  888,  888,  888,  888,  888,
    928,  928,  928,  928,  928,  984,  984,  984,  984,  984,  984,  984,  1032, 1032, 1032, 1032,
    1032, 1032, 1064, 1064, 1064, 1064, 1128, 1128, 1128, 1128, 1128, 1128, 1128, 1128, 1160, 1160,
    1160, 1160, 1192, 1192, 1192, 1192, 1224, 1224, 1224, 1224, 1256, 1256, 1256, 1256, 1288, 1288,
    1288, 1288, 1320, 1320, 1320, 1320, 1352, 1352, 1352, 1352, 1416, 1416, 1416, 1416, 1416, 1416,
    1416, 1416, 1480, 1480, 1480, 1480, 1480, 1480, 1480, 1480, 1544, 1544, 1544, 1544, 1544, 1544,
    1544, 1544, 1608, 1608, 1608, 1608, 1608, 1608, 1608, 1608, 1672, 1672, 1672, 1672, 1672, 1672,
    1672, 1672, 1736, 1736, 1736, 1736, 1736, 1736, 1736, 1736, 1800, 1800, 1800, 1800, 1800, 1800,
    1800, 1800, 1864, 1864, 1864, 1864, 1864, 1864, 1864, 1864, 1928, 1928, 1928, 1928, 1928, 1928,
    1928, 1928, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2088, 2088,
    2088, 2088, 2088, 2088, 2088, 2088, 2152, 2152, 2152, 2152, 2152, 2152, 2152, 2152, 2216, 2216,
    2216, 2216, 2216, 2216, 2216, 2216, 2280, 2280, 2280, 2280, 2280, 2280, 2280, 2280, 2408, 2408,
    2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2472, 2472,
    2472, 2472, 2472, 2472, 2472, 2472, 2536, 2536, 2536, 2536, 2536, 2536, 2536, 2536, 2600, 2600,
    2600, 2600, 2600, 2600, 2600, 2600, 2664, 2664, 2664, 2664, 2664, 2664, 2664, 2664, 2728, 2728,
    2728, 2728, 2728, 2728, 2728, 2728, 2792, 2792, 2792, 2792, 2792, 2792, 2792, 2792, 2856, 2856,
    2856, 2856, 2856, 2856, 2856, 2856, 2976, 2976, 2976, 2976, 2976, 2976, 2976, 2976, 2976, 2976,
    2976, 2976, 2976, 2976, 2976, 3104, 3104, 3104, 3104, 3104, 3104, 3104, 3104, 3104, 3104, 3104,
    3104, 3104, 3104, 3104, 3104, 3240, 3240, 3240, 3240, 3240, 3240, 3240, 3240, 3240, 3240, 3240,
    3240, 3240, 3240, 3240, 3240, 3240, 3368, 3368, 3368, 3368, 3368, 3368, 3368, 3368, 3368, 3368,
    3368, 3368, 3368, 3368, 3368, 3368, 3496, 3496, 3496, 3496, 3496, 3496, 3496, 3496, 3496, 3496,
    3496, 3496, 3496, 3496, 3496, 3496, 3624, 3624, 3624, 3624, 3624, 3624, 3624, 3624, 3624, 3624,
    3624, 3624, 3624, 3624, 3624, 3624, 3752, 3752, 3752, 3752, 3752, 3752, 3752, 3752, 3752, 3752,
    3752, 3752, 3752, 3752, 3752, 3752, 3824, 3824, 3824, 3824, 3824, 3824, 3824, 3824, 3824,
};

fn pow2(shift: u32) u32 {
    return @as(u32, 1) << @intCast(shift);
}

fn divideCeil(a: u32, b: u32) u32 {
    return (a + b - 1) / b;
}

pub export fn srsran_ran_zig_tbs_scaling_factor(scaling: c_uint) callconv(.c) f32 {
    return 1.0 / @as(f32, @floatFromInt(pow2(scaling)));
}

pub export fn srsran_ran_zig_tbs_table_find(nof_info_prime: c_uint) callconv(.c) c_uint {
    const index = divideCeil(nof_info_prime, 8);
    if (index >= tbs_valid_table.len) return 0;
    return tbs_valid_table[index];
}

fn tbsStep3(nof_info: f32) u32 {
    var n: u32 = 3;
    if (nof_info > 512.0) {
        const l: i32 = @intFromFloat(@floor(@log2(nof_info)));
        n = @intCast(l - 6);
    }
    const p = pow2(n);
    const scaled: u32 = @intFromFloat(@floor(nof_info / @as(f32, @floatFromInt(p))));
    const nof_info_prime = @max(@as(u32, 24), p * scaled);
    return srsran_ran_zig_tbs_table_find(nof_info_prime);
}

fn tbsStep4(nof_info: f32, tcr: f32) u32 {
    const l: i32 = @intFromFloat(@floor(@log2(nof_info - 24.0)) - 5.0);
    const n: u32 = @intCast(l);
    const p = pow2(n);
    const rounded: u32 = @intFromFloat(@round((nof_info - 24.0) / @as(f32, @floatFromInt(p))));
    const nof_info_prime = @max(@as(u32, 3840), p * rounded);

    var c: u32 = 1;
    if (tcr <= 0.25) {
        c = divideCeil(nof_info_prime + 24, 3816);
    } else if (nof_info_prime > 8424) {
        c = divideCeil(nof_info_prime + 24, 8424);
    }
    return 8 * c * divideCeil(nof_info_prime + 24, 8 * c) - 24;
}

fn tbsStep2(scaling: f32, nof_re: u32, tcr: f32, mod_order: u32, nof_layers: u32) u32 {
    const nof_info = scaling * @as(f32, @floatFromInt(nof_re)) * tcr *
        @as(f32, @floatFromInt(mod_order)) * @as(f32, @floatFromInt(nof_layers));
    if (nof_info <= 3824.0) return tbsStep3(nof_info);
    return tbsStep4(nof_info, tcr);
}

pub export fn srsran_ran_zig_tbs_calculate(
    nof_symb_sh: c_uint,
    nof_dmrs_prb: c_uint,
    nof_oh_prb: c_uint,
    modulation_order: c_uint,
    target_code_rate: f32,
    nof_layers: c_uint,
    tb_scaling_field: c_uint,
    n_prb: c_uint,
) callconv(.c) c_uint {
    const nof_re_prime = 12 * nof_symb_sh - nof_dmrs_prb - nof_oh_prb;
    const nof_re = @min(nof_re_prime, 156) * n_prb;
    const scaling = srsran_ran_zig_tbs_scaling_factor(tb_scaling_field);
    const tcr = target_code_rate * (1.0 / 1024.0);
    return tbsStep2(scaling, nof_re, tcr, modulation_order, nof_layers);
}

pub export fn srsran_ran_zig_sliv_from_s_and_l(N: c_uint, S: c_uint, L: c_uint) callconv(.c) c_uint {
    if ((L - 1) <= N / 2) return N * (L - 1) + S;
    return N * (N - L + 1) + (N - 1 - S);
}

pub export fn srsran_ran_zig_sliv_to_s_and_l(N: c_uint, sliv: c_uint, S: ?*c_uint, L: ?*c_uint) callconv(.c) void {
    const low = sliv % N;
    const high = sliv / N;
    var s: c_uint = undefined;
    var l: c_uint = undefined;
    if (high + 1 + low <= N) {
        s = low;
        l = high + 1;
    } else {
        s = N - 1 - low;
        l = N - high + 1;
    }
    if (S) |p| p.* = s;
    if (L) |p| p.* = l;
}

pub export fn srsran_ran_zig_ra_frequency_type1_get_riv(N: c_uint, start: c_uint, length: c_uint) callconv(.c) c_uint {
    return srsran_ran_zig_sliv_from_s_and_l(N, start, length);
}

pub export fn srsran_ran_zig_ra_frequency_type1_from_riv(
    N: c_uint,
    riv: c_uint,
    start: ?*c_uint,
    length: ?*c_uint,
) callconv(.c) void {
    srsran_ran_zig_sliv_to_s_and_l(N, riv, start, length);
}

pub export fn srsran_ran_zig_ra_frequency_type1_special_get_riv(
    N_initial: c_uint,
    N_active: c_uint,
    start: c_uint,
    length: c_uint,
) callconv(.c) c_uint {
    var k: c_uint = 8;
    while (k > 1) {
        if (k <= N_active / N_initial) break;
        k /= 2;
    }
    return srsran_ran_zig_sliv_from_s_and_l(N_initial, start / k, length / k);
}

fn prachPuschScs() struct { nof_rb_ra: u32, k_bar: u32 } {
    return .{ .nof_rb_ra = 0, .k_bar = 0 };
}

// prach_scs: 0=15k,1=30k,2=60k,3=120k,4=1.25k,5=5k,6=invalid
// pusch_scs: 0=15k,1=30k,2=60k,3=120k,4=240k,5=invalid
pub export fn srsran_ran_zig_prach_frequency_mapping(
    prach_scs: c_uint,
    pusch_scs: c_uint,
    nof_rb_ra: ?*c_uint,
    k_bar: ?*c_uint,
) callconv(.c) void {
    var out = prachPuschScs();
    switch (prach_scs) {
        4 => switch (pusch_scs) {
            0 => out = .{ .nof_rb_ra = 6, .k_bar = 7 },
            1 => out = .{ .nof_rb_ra = 3, .k_bar = 1 },
            2 => out = .{ .nof_rb_ra = 2, .k_bar = 133 },
            else => {},
        },
        5 => switch (pusch_scs) {
            0 => out = .{ .nof_rb_ra = 24, .k_bar = 12 },
            1 => out = .{ .nof_rb_ra = 12, .k_bar = 10 },
            2 => out = .{ .nof_rb_ra = 6, .k_bar = 7 },
            else => {},
        },
        0 => switch (pusch_scs) {
            0 => out = .{ .nof_rb_ra = 12, .k_bar = 2 },
            1 => out = .{ .nof_rb_ra = 6, .k_bar = 2 },
            2 => out = .{ .nof_rb_ra = 3, .k_bar = 2 },
            else => {},
        },
        1 => switch (pusch_scs) {
            0 => out = .{ .nof_rb_ra = 24, .k_bar = 2 },
            1 => out = .{ .nof_rb_ra = 12, .k_bar = 2 },
            2 => out = .{ .nof_rb_ra = 6, .k_bar = 2 },
            else => {},
        },
        2 => switch (pusch_scs) {
            2 => out = .{ .nof_rb_ra = 12, .k_bar = 2 },
            3 => out = .{ .nof_rb_ra = 6, .k_bar = 2 },
            else => {},
        },
        3 => switch (pusch_scs) {
            2 => out = .{ .nof_rb_ra = 24, .k_bar = 2 },
            3 => out = .{ .nof_rb_ra = 12, .k_bar = 2 },
            else => {},
        },
        else => {},
    }
    if (nof_rb_ra) |p| p.* = out.nof_rb_ra;
    if (k_bar) |p| p.* = out.k_bar;
}

const RESERVED_CYCLIC_SHIFTS: u16 = 430;
const cs_1_25_unrestricted = [_]u16{ 0, 13, 15, 18, 22, 26, 32, 38, 46, 59, 76, 93, 119, 167, 279, 419 };
const cs_1_25_type_a = [_]u16{ 15, 18, 22, 26, 32, 38, 46, 55, 68, 82, 100, 128, 158, 202, 237, RESERVED_CYCLIC_SHIFTS };
const cs_1_25_type_b = [_]u16{ 15, 18, 22, 26, 32, 38, 46, 55, 68, 82, 100, 118, 137, RESERVED_CYCLIC_SHIFTS, RESERVED_CYCLIC_SHIFTS, RESERVED_CYCLIC_SHIFTS };
const cs_5_unrestricted = [_]u16{ 0, 13, 26, 33, 38, 41, 49, 55, 64, 76, 93, 119, 139, 209, 279, 419 };
const cs_5_type_a = [_]u16{ 36, 57, 72, 81, 89, 94, 103, 112, 121, 132, 137, 152, 173, 195, 216, 237 };
const cs_5_type_b = [_]u16{ 36, 57, 60, 63, 65, 68, 71, 77, 81, 85, 97, 109, 122, 137, RESERVED_CYCLIC_SHIFTS, RESERVED_CYCLIC_SHIFTS };
const cs_other_unrestricted = [_]u16{ 0, 2, 4, 6, 8, 10, 12, 13, 15, 17, 19, 23, 27, 34, 46, 69 };

pub export fn srsran_ran_zig_prach_cyclic_shifts(
    prach_scs: c_uint,
    restricted_set: c_uint,
    zero_correlation_zone: c_uint,
) callconv(.c) u16 {
    const table: ?[]const u16 = if (prach_scs == 4)
        (if (restricted_set == 0) &cs_1_25_unrestricted else if (restricted_set == 1) &cs_1_25_type_a else if (restricted_set == 2) &cs_1_25_type_b else null)
    else if (prach_scs == 5)
        (if (restricted_set == 0) &cs_5_unrestricted else if (restricted_set == 1) &cs_5_type_a else if (restricted_set == 2) &cs_5_type_b else null)
    else if (restricted_set == 0)
        &cs_other_unrestricted
    else
        null;
    const t = table orelse return RESERVED_CYCLIC_SHIFTS;
    if (zero_correlation_zone >= t.len) return RESERVED_CYCLIC_SHIFTS;
    return t[zero_correlation_zone];
}

const beta_harq_ack_values = [_]f32{ 1.0, 2.0, 2.5, 3.125, 4.0, 5.0, 6.25, 8.0, 10.0, 12.625, 15.875, 20.0, 31.0, 50.0, 80.0, 126.0 };
const beta_csi_values = [_]f32{ 1.125, 1.25, 1.375, 1.625, 1.75, 2.0, 2.25, 2.5, 2.875, 3.125, 3.5, 4.0, 5.0, 6.25, 8.0, 10.0, 12.625, 15.875, 20.0 };

pub export fn srsran_ran_zig_beta_harq_ack(idx: c_uint) callconv(.c) f32 {
    return beta_harq_ack_values[idx];
}

pub export fn srsran_ran_zig_beta_csi(idx: c_uint) callconv(.c) f32 {
    return beta_csi_values[idx];
}

const QosEntry = struct {
    five_qi: u16,
    res_type: c_int,
    priority: u8,
    pdb: u32,
    per_scalar: u8,
    per_exp: u8,
    avg: ?u32,
    max_burst: ?u16,
};

const qos_entries = [_]QosEntry{
    .{ .five_qi = 1, .res_type = 0, .priority = 20, .pdb = 100, .per_scalar = 1, .per_exp = 2, .avg = 2000, .max_burst = null },
    .{ .five_qi = 2, .res_type = 0, .priority = 40, .pdb = 150, .per_scalar = 1, .per_exp = 3, .avg = 2000, .max_burst = null },
    .{ .five_qi = 3, .res_type = 0, .priority = 30, .pdb = 50, .per_scalar = 1, .per_exp = 3, .avg = 2000, .max_burst = null },
    .{ .five_qi = 4, .res_type = 0, .priority = 50, .pdb = 300, .per_scalar = 1, .per_exp = 6, .avg = 2000, .max_burst = null },
    .{ .five_qi = 65, .res_type = 0, .priority = 7, .pdb = 75, .per_scalar = 1, .per_exp = 2, .avg = 2000, .max_burst = null },
    .{ .five_qi = 66, .res_type = 0, .priority = 20, .pdb = 100, .per_scalar = 1, .per_exp = 2, .avg = 2000, .max_burst = null },
    .{ .five_qi = 67, .res_type = 0, .priority = 15, .pdb = 100, .per_scalar = 1, .per_exp = 3, .avg = 2000, .max_burst = null },
    .{ .five_qi = 5, .res_type = 1, .priority = 10, .pdb = 100, .per_scalar = 1, .per_exp = 6, .avg = null, .max_burst = null },
    .{ .five_qi = 6, .res_type = 1, .priority = 60, .pdb = 300, .per_scalar = 1, .per_exp = 6, .avg = null, .max_burst = null },
    .{ .five_qi = 7, .res_type = 1, .priority = 70, .pdb = 100, .per_scalar = 1, .per_exp = 3, .avg = null, .max_burst = null },
    .{ .five_qi = 8, .res_type = 1, .priority = 80, .pdb = 300, .per_scalar = 1, .per_exp = 6, .avg = null, .max_burst = null },
    .{ .five_qi = 9, .res_type = 1, .priority = 90, .pdb = 300, .per_scalar = 1, .per_exp = 6, .avg = null, .max_burst = null },
    .{ .five_qi = 69, .res_type = 1, .priority = 5, .pdb = 60, .per_scalar = 1, .per_exp = 6, .avg = null, .max_burst = null },
    .{ .five_qi = 70, .res_type = 1, .priority = 55, .pdb = 200, .per_scalar = 1, .per_exp = 6, .avg = null, .max_burst = null },
    .{ .five_qi = 79, .res_type = 1, .priority = 65, .pdb = 50, .per_scalar = 1, .per_exp = 2, .avg = null, .max_burst = null },
    .{ .five_qi = 80, .res_type = 1, .priority = 68, .pdb = 10, .per_scalar = 1, .per_exp = 6, .avg = null, .max_burst = null },
    .{ .five_qi = 82, .res_type = 2, .priority = 19, .pdb = 10, .per_scalar = 1, .per_exp = 4, .avg = 2000, .max_burst = 255 },
    .{ .five_qi = 83, .res_type = 2, .priority = 22, .pdb = 10, .per_scalar = 1, .per_exp = 4, .avg = 2000, .max_burst = 1354 },
    .{ .five_qi = 84, .res_type = 2, .priority = 24, .pdb = 30, .per_scalar = 1, .per_exp = 5, .avg = 2000, .max_burst = 1354 },
    .{ .five_qi = 85, .res_type = 2, .priority = 21, .pdb = 5, .per_scalar = 1, .per_exp = 5, .avg = 2000, .max_burst = 255 },
};

pub const QosMapping = extern struct {
    res_type: c_int,
    priority: u8,
    packet_delay_budget_ms: u32,
    per_scalar: u8,
    per_exponent: u8,
    has_average_window: u8,
    average_window_ms: u32,
    has_max_data_burst_volume: u8,
    max_data_burst_volume: u16,
};

fn fillQos(entry: QosEntry, out: ?*QosMapping) void {
    const dst = out orelse return;
    dst.* = .{
        .res_type = entry.res_type,
        .priority = entry.priority,
        .packet_delay_budget_ms = entry.pdb,
        .per_scalar = entry.per_scalar,
        .per_exponent = entry.per_exp,
        .has_average_window = if (entry.avg != null) 1 else 0,
        .average_window_ms = entry.avg orelse 0,
        .has_max_data_burst_volume = if (entry.max_burst != null) 1 else 0,
        .max_data_burst_volume = entry.max_burst orelse 0,
    };
}

pub export fn srsran_ran_zig_five_qi_count() callconv(.c) u32 {
    return qos_entries.len;
}

pub export fn srsran_ran_zig_five_qi_get(index: u32, five_qi: ?*u16, out: ?*QosMapping) callconv(.c) c_int {
    if (index >= qos_entries.len) return 0;
    const e = qos_entries[index];
    if (five_qi) |p| p.* = e.five_qi;
    fillQos(e, out);
    return 1;
}

pub export fn srsran_ran_zig_five_qi_lookup(five_qi: u16, out: ?*QosMapping) callconv(.c) c_int {
    for (qos_entries) |e| {
        if (e.five_qi == five_qi) {
            fillQos(e, out);
            return 1;
        }
    }
    return 0;
}

fn uciNofCodeblocks(message_length: u32, codeword_length: u32) u32 {
    if (((message_length >= 360) and (codeword_length >= 1088)) or (message_length >= 1013)) return 2;
    return 1;
}

fn uciCrcSize(payload_size: u32) u32 {
    if (payload_size < 12) return 0;
    if (payload_size < 20) return 6;
    return 11;
}

fn uciNofCrcBits(message_length: u32, codeword_length: u32) u32 {
    return uciNofCodeblocks(message_length, codeword_length) * uciCrcSize(message_length);
}

pub export fn srsran_ran_zig_pucch_format2_max_nof_prbs(
    nof_payload_bits: c_uint,
    nof_symbols: c_uint,
    max_code_rate: f32,
) callconv(.c) c_uint {
    if (nof_payload_bits == 0 or nof_symbols == 0) return 0;
    const e_uci = 8 * nof_symbols * 16;
    const payload_plus_crc = nof_payload_bits + uciNofCrcBits(nof_payload_bits, e_uci);
    const denom = @as(f32, @floatFromInt(8 * nof_symbols * 2)) * max_code_rate;
    const result: u32 = @intFromFloat(@ceil(@as(f32, @floatFromInt(payload_plus_crc)) / denom));
    return result;
}

pub export fn srsran_ran_zig_pucch_format2_nof_prbs(
    nof_payload_bits: c_uint,
    max_nof_prbs: c_uint,
    nof_symbols: c_uint,
    max_code_rate: f32,
) callconv(.c) c_uint {
    if (nof_payload_bits == 0 or nof_symbols == 0) return 0;
    if (max_nof_prbs == 1) return 1;
    const estimated = srsran_ran_zig_pucch_format2_max_nof_prbs(nof_payload_bits, nof_symbols, max_code_rate);
    return @min(estimated, max_nof_prbs);
}

pub export fn srsran_ran_zig_pucch_format2_max_payload(
    max_nof_prbs: c_uint,
    nof_symbols: c_uint,
    max_code_rate: f32,
) callconv(.c) c_uint {
    const capacity: u32 = @intFromFloat(@floor(
        @as(f32, @floatFromInt(8 * nof_symbols * 2 * max_nof_prbs)) * max_code_rate,
    ));
    if (capacity < 18) return @min(capacity, 11);
    if (capacity < 31) return @min(capacity - 6, 19);
    return capacity - 11;
}

pub export fn srsran_ran_zig_pdcch_candidates_lowest_cce(
    out: ?[*]u8,
    out_cap: usize,
    Y_p: c_uint,
    n_ci: c_uint,
    L: c_uint,
    nof_candidates: c_uint,
    nof_cce_coreset: c_uint,
) callconv(.c) usize {
    const dst = out orelse return 0;
    const count = @min(@as(usize, nof_candidates), out_cap);
    const n_per_candidate = L * nof_candidates;
    var candidate: usize = 0;
    while (candidate < count) : (candidate += 1) {
        const term = Y_p + @as(u32, @intCast((candidate * nof_cce_coreset) / n_per_candidate)) + n_ci;
        const n_cce = L * (term % (nof_cce_coreset / L));
        dst[candidate] = @intCast(n_cce);
    }
    return count;
}

fn pdcchUeY(A_p: u32, D: u32, rnti: u32, n: u32) u32 {
    var y: u64 = rnti % D;
    var step: u32 = 0;
    while (step < n + 1) : (step += 1) {
        y = (@as(u64, A_p) * y) % D;
    }
    return @intCast(y);
}

pub export fn srsran_ran_zig_pdcch_candidates_common_ss(
    out: ?[*]u8,
    out_cap: usize,
    L: c_uint,
    nof_candidates: c_uint,
    nof_cce_coreset: c_uint,
) callconv(.c) usize {
    return srsran_ran_zig_pdcch_candidates_lowest_cce(out, out_cap, 0, 0, L, nof_candidates, nof_cce_coreset);
}

pub export fn srsran_ran_zig_pdcch_candidates_ue_ss(
    out: ?[*]u8,
    out_cap: usize,
    L: c_uint,
    nof_candidates: c_uint,
    nof_cce_coreset: c_uint,
    cs_id: c_uint,
    rnti: c_uint,
    slot_index: c_uint,
) callconv(.c) usize {
    const A_values = [_]u32{ 39827, 39829, 39839 };
    const A_p = A_values[cs_id % A_values.len];
    const D: u32 = 65537;
    const Y_p = pdcchUeY(A_p, D, rnti, slot_index);
    return srsran_ran_zig_pdcch_candidates_lowest_cce(out, out_cap, Y_p, 0, L, nof_candidates, nof_cce_coreset);
}

const McsEntry = struct { mod: u8, rate: f32 };
pub const McsConfig = extern struct { modulation: u8, _pad: [3]u8 = .{ 0, 0, 0 }, target_code_rate: f32 };
const pdsch_mcs_table1 = [_]McsEntry{
    .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 157.000000 }, .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 },
    .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 }, .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 },
    .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 2, .rate = 679.000000 }, .{ .mod = 4, .rate = 340.000000 }, .{ .mod = 4, .rate = 378.000000 },
    .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 }, .{ .mod = 4, .rate = 616.000000 },
    .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 6, .rate = 438.000000 }, .{ .mod = 6, .rate = 466.000000 }, .{ .mod = 6, .rate = 517.000000 },
    .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 719.000000 },
    .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 6, .rate = 822.000000 }, .{ .mod = 6, .rate = 873.000000 }, .{ .mod = 6, .rate = 910.000000 },
    .{ .mod = 6, .rate = 948.000000 }, .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
    .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 449.000000 },
    .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 },
    .{ .mod = 4, .rate = 553.000000 }, .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 6, .rate = 466.000000 },
    .{ .mod = 6, .rate = 517.000000 }, .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 },
    .{ .mod = 6, .rate = 719.000000 }, .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 6, .rate = 822.000000 }, .{ .mod = 6, .rate = 873.000000 },
    .{ .mod = 8, .rate = 682.500000 }, .{ .mod = 8, .rate = 711.000000 }, .{ .mod = 8, .rate = 754.000000 }, .{ .mod = 8, .rate = 797.000000 },
    .{ .mod = 8, .rate = 841.000000 }, .{ .mod = 8, .rate = 885.000000 }, .{ .mod = 8, .rate = 916.500000 }, .{ .mod = 8, .rate = 948.000000 },
    .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },   .{ .mod = 8, .rate = 0.000000 },
    .{ .mod = 2, .rate = 30.000000 },  .{ .mod = 2, .rate = 40.000000 },  .{ .mod = 2, .rate = 50.000000 },  .{ .mod = 2, .rate = 64.000000 },
    .{ .mod = 2, .rate = 78.000000 },  .{ .mod = 2, .rate = 99.000000 },  .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 157.000000 },
    .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 },
    .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 }, .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 4, .rate = 340.000000 },
    .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 },
    .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 6, .rate = 438.000000 }, .{ .mod = 6, .rate = 466.000000 }, .{ .mod = 6, .rate = 517.000000 },
    .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 719.000000 },
    .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
};
const pdsch_mcs_table2 = [_]McsEntry{
    .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 449.000000 },
    .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 },
    .{ .mod = 4, .rate = 553.000000 }, .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 6, .rate = 466.000000 },
    .{ .mod = 6, .rate = 517.000000 }, .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 },
    .{ .mod = 6, .rate = 719.000000 }, .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 6, .rate = 822.000000 }, .{ .mod = 6, .rate = 873.000000 },
    .{ .mod = 8, .rate = 682.500000 }, .{ .mod = 8, .rate = 711.000000 }, .{ .mod = 8, .rate = 754.000000 }, .{ .mod = 8, .rate = 797.000000 },
    .{ .mod = 8, .rate = 841.000000 }, .{ .mod = 8, .rate = 885.000000 }, .{ .mod = 8, .rate = 916.500000 }, .{ .mod = 8, .rate = 948.000000 },
    .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },   .{ .mod = 8, .rate = 0.000000 },
};
const pdsch_mcs_table3 = [_]McsEntry{
    .{ .mod = 2, .rate = 30.000000 },  .{ .mod = 2, .rate = 40.000000 },  .{ .mod = 2, .rate = 50.000000 },  .{ .mod = 2, .rate = 64.000000 },
    .{ .mod = 2, .rate = 78.000000 },  .{ .mod = 2, .rate = 99.000000 },  .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 157.000000 },
    .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 },
    .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 }, .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 4, .rate = 340.000000 },
    .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 },
    .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 6, .rate = 438.000000 }, .{ .mod = 6, .rate = 466.000000 }, .{ .mod = 6, .rate = 517.000000 },
    .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 719.000000 },
    .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
};
const pusch_mcs_table1_tp = [_]McsEntry{
    .{ .mod = 0, .rate = 240.000000 }, .{ .mod = 0, .rate = 314.000000 }, .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 },
    .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 }, .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 },
    .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 2, .rate = 679.000000 }, .{ .mod = 4, .rate = 340.000000 }, .{ .mod = 4, .rate = 378.000000 },
    .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 }, .{ .mod = 4, .rate = 616.000000 },
    .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 6, .rate = 466.000000 }, .{ .mod = 6, .rate = 517.000000 }, .{ .mod = 6, .rate = 567.000000 },
    .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 719.000000 }, .{ .mod = 6, .rate = 772.000000 },
    .{ .mod = 6, .rate = 822.000000 }, .{ .mod = 6, .rate = 873.000000 }, .{ .mod = 6, .rate = 910.000000 }, .{ .mod = 6, .rate = 948.000000 },
    .{ .mod = 0, .rate = 0.000000 },   .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
};
const pusch_mcs_table2_tp = [_]McsEntry{
    .{ .mod = 0, .rate = 60.000000 },  .{ .mod = 0, .rate = 80.000000 },  .{ .mod = 0, .rate = 100.000000 }, .{ .mod = 0, .rate = 128.000000 },
    .{ .mod = 0, .rate = 156.000000 }, .{ .mod = 0, .rate = 198.000000 }, .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 157.000000 },
    .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 },
    .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 }, .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 2, .rate = 679.000000 },
    .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 },
    .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 4, .rate = 699.000000 }, .{ .mod = 4, .rate = 772.000000 },
    .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 772.000000 },
    .{ .mod = 0, .rate = 0.000000 },   .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
};
const CsiMappingEntry = struct { row: u8, ports: u8, density: u8, cdm: u8 };
const csi_mapping_table = [_]CsiMappingEntry{
    .{ .row = 1, .ports = 1, .density = 3, .cdm = 0 },   .{ .row = 2, .ports = 1, .density = 2, .cdm = 0 },   .{ .row = 2, .ports = 1, .density = 0, .cdm = 0 },
    .{ .row = 2, .ports = 1, .density = 1, .cdm = 0 },   .{ .row = 3, .ports = 2, .density = 2, .cdm = 1 },   .{ .row = 3, .ports = 2, .density = 0, .cdm = 1 },
    .{ .row = 3, .ports = 2, .density = 1, .cdm = 1 },   .{ .row = 4, .ports = 4, .density = 2, .cdm = 1 },   .{ .row = 5, .ports = 4, .density = 2, .cdm = 1 },
    .{ .row = 6, .ports = 8, .density = 2, .cdm = 1 },   .{ .row = 7, .ports = 8, .density = 2, .cdm = 1 },   .{ .row = 8, .ports = 8, .density = 2, .cdm = 2 },
    .{ .row = 9, .ports = 12, .density = 2, .cdm = 1 },  .{ .row = 10, .ports = 12, .density = 2, .cdm = 2 }, .{ .row = 11, .ports = 16, .density = 2, .cdm = 1 },
    .{ .row = 11, .ports = 16, .density = 0, .cdm = 1 }, .{ .row = 11, .ports = 16, .density = 1, .cdm = 1 }, .{ .row = 12, .ports = 16, .density = 2, .cdm = 2 },
    .{ .row = 12, .ports = 16, .density = 0, .cdm = 2 }, .{ .row = 12, .ports = 16, .density = 1, .cdm = 2 }, .{ .row = 13, .ports = 24, .density = 2, .cdm = 1 },
    .{ .row = 13, .ports = 24, .density = 0, .cdm = 1 }, .{ .row = 13, .ports = 24, .density = 1, .cdm = 1 }, .{ .row = 14, .ports = 24, .density = 2, .cdm = 2 },
    .{ .row = 14, .ports = 24, .density = 0, .cdm = 2 }, .{ .row = 14, .ports = 24, .density = 1, .cdm = 2 }, .{ .row = 15, .ports = 24, .density = 2, .cdm = 3 },
    .{ .row = 15, .ports = 24, .density = 0, .cdm = 3 }, .{ .row = 15, .ports = 24, .density = 1, .cdm = 3 }, .{ .row = 16, .ports = 32, .density = 2, .cdm = 1 },
    .{ .row = 16, .ports = 32, .density = 0, .cdm = 1 }, .{ .row = 16, .ports = 32, .density = 1, .cdm = 1 }, .{ .row = 17, .ports = 32, .density = 2, .cdm = 2 },
    .{ .row = 17, .ports = 32, .density = 0, .cdm = 2 }, .{ .row = 17, .ports = 32, .density = 1, .cdm = 2 }, .{ .row = 18, .ports = 32, .density = 2, .cdm = 3 },
    .{ .row = 18, .ports = 32, .density = 0, .cdm = 3 }, .{ .row = 18, .ports = 32, .density = 1, .cdm = 3 },
};

fn mcsToOut(e: McsEntry, out: ?*McsConfig) void {
    if (out) |o| o.* = .{ .modulation = e.mod, .target_code_rate = e.rate };
}

pub export fn srsran_ran_zig_pdsch_mcs_config(table: c_uint, index: c_uint, out: ?*McsConfig) callconv(.c) void {
    const table_arr = switch (table) {
        0 => &pdsch_mcs_table1,
        1 => &pdsch_mcs_table2,
        else => &pdsch_mcs_table3,
    };
    if (index >= table_arr.len) return;
    mcsToOut(table_arr[index], out);
}

pub export fn srsran_ran_zig_pusch_mcs_config(
    table: c_uint,
    index: c_uint,
    use_transform_precoder: c_int,
    tp_pi2bpsk_present: c_int,
    out: ?*McsConfig,
) callconv(.c) void {
    if (use_transform_precoder == 0 or table == 1) {
        srsran_ran_zig_pdsch_mcs_config(table, index, out);
        return;
    }
    const arr = if (table == 0) &pusch_mcs_table1_tp else if (table == 2) &pusch_mcs_table2_tp else null;
    const table_arr = arr orelse return;
    if (index >= table_arr.len) return;
    var e = table_arr[index];
    if (e.mod == 0 and tp_pi2bpsk_present == 0) {
        e.mod = 2;
        e.rate /= 2.0;
    }
    mcsToOut(e, out);
}

pub export fn srsran_ran_zig_pbch_timing_pack(
    sfn: u32,
    hrf: c_int,
    ssb_block_index: u8,
    subcarrier_offset: u8,
    L_max: c_uint,
) callconv(.c) u8 {
    var payload: u8 = 0;
    payload |= @intCast((sfn & 0xf) << 4);
    payload |= @intCast((hrf & 1) << 3);
    if (L_max == 64) {
        payload |= @intCast((ssb_block_index >> 3) & 7);
    } else {
        payload |= @intCast(((subcarrier_offset >> 4) & 1) << 2);
    }
    return payload;
}

pub export fn srsran_ran_zig_pbch_mib_pack(
    sfn: u32,
    scs_common_flag: c_int,
    subcarrier_offset: u8,
    dmrs_typeA_pos: u8,
    pdcch_config_sib1: u8,
    cell_barred: c_int,
    intrafreq_reselection: c_int,
) callconv(.c) u32 {
    var payload: u32 = 0;
    payload |= ((sfn >> 4) & 0x3f) << 25;
    payload |= @as(u32, @intCast(scs_common_flag & 1)) << 24;
    payload |= @as(u32, subcarrier_offset & 0xf) << 20;
    payload |= @as(u32, dmrs_typeA_pos & 1) << 19;
    payload |= @as(u32, pdcch_config_sib1) << 11;
    payload |= @as(u32, if (cell_barred != 0) 0 else 1) << 10;
    payload |= @as(u32, if (intrafreq_reselection != 0) 0 else 1) << 9;
    return payload;
}

pub export fn srsran_ran_zig_pbch_mib_and_timing_pack(
    sfn: u32,
    hrf: c_int,
    ssb_block_index: u8,
    subcarrier_offset: u8,
    L_max: c_uint,
    scs_common_flag: c_int,
    dmrs_typeA_pos: u8,
    pdcch_config_sib1: u8,
    cell_barred: c_int,
    intrafreq_reselection: c_int,
) callconv(.c) u32 {
    return srsran_ran_zig_pbch_mib_pack(sfn, scs_common_flag, subcarrier_offset, dmrs_typeA_pos, pdcch_config_sib1, cell_barred, intrafreq_reselection) |
        srsran_ran_zig_pbch_timing_pack(sfn, hrf, ssb_block_index, subcarrier_offset, L_max);
}

pub export fn srsran_ran_zig_csi_rs_resource_mapping_row_number(
    nof_ports: u8,
    density: c_uint,
    cdm_type: c_uint,
    fd_alloc_size: c_uint,
    fd_alloc_count: c_uint,
) callconv(.c) c_uint {
    for (csi_mapping_table) |info| {
        if (info.ports == nof_ports and info.cdm == cdm_type and info.density == density) {
            if (info.row == 6 or info.row == 7) {
                if (fd_alloc_count == 2) return 7;
                if (fd_alloc_count == 4) return 6;
                continue;
            }
            if (info.row == 4 or info.row == 5) {
                if (fd_alloc_size == 3) return 4;
                if (fd_alloc_size == 6) return 5;
                continue;
            }
            return info.row;
        }
    }
    return 0;
}

pub export fn srsran_ran_zig_csi_rs_nof_ports(row_id: c_uint) callconv(.c) c_uint {
    return switch (row_id) {
        1, 2 => 1,
        3 => 2,
        4, 5 => 4,
        6, 7, 8 => 8,
        9, 10 => 12,
        11, 12 => 16,
        13, 14, 15 => 24,
        16, 17, 18 => 32,
        else => 0,
    };
}

pub export fn srsran_ran_zig_csi_rs_bitpos_scale(row: c_uint) callconv(.c) c_uint {
    if (row == 1 or row == 2) return 1;
    if (row == 4) return 4;
    return 2;
}

pub const DlschResult = extern struct { nof_dl_sch_bits: u32, nof_dc_overlap_bits: u32 };

pub export fn srsran_ran_zig_dlsch_calculate(
    nof_rb: c_uint,
    nof_symbols: c_uint,
    nof_symbols_dmrs: c_uint,
    nof_cdm_groups_without_data: c_uint,
    nof_re_per_prb_dmrs: c_uint,
    nof_layers: c_uint,
    modulation_order: c_uint,
    contains_dc: c_int,
    out: ?*DlschResult,
) callconv(.c) void {
    const nof_re_dmrs_per_rb = nof_symbols_dmrs * nof_cdm_groups_without_data * nof_re_per_prb_dmrs;
    const nof_re_dl_sch = nof_rb * (nof_symbols * 12 - nof_re_dmrs_per_rb);
    const dst = out orelse return;
    dst.* = .{
        .nof_dl_sch_bits = nof_re_dl_sch * nof_layers * modulation_order,
        .nof_dc_overlap_bits = if (contains_dc != 0) nof_symbols * modulation_order else 0,
    };
}

pub const UlschResult = extern struct {
    nof_ul_sch_bits: u32,
    nof_harq_ack_bits: u32,
    nof_harq_ack_rvd: u32,
    nof_csi_part1_bits: u32,
    nof_csi_part2_bits: u32,
    nof_harq_ack_re: u32,
    nof_csi_part1_re: u32,
    nof_csi_part2_re: u32,
    nof_dc_overlap_bits: u32,
};

fn ceilF32(v: f32) u32 {
    const c: f32 = @ceil(v);
    if (c <= 0) return 0;
    return @intFromFloat(c);
}

pub export fn srsran_ran_zig_ulsch_calculate(
    has_sch: c_int,
    sum_nof_cb_size: c_uint,
    nof_harq_ack_bits: c_uint,
    nof_csi_part1_bits: c_uint,
    nof_csi_part2_bits: c_uint,
    alpha_scaling: f32,
    beta_offset_harq_ack: f32,
    beta_offset_csi_part1: f32,
    beta_offset_csi_part2: f32,
    nof_rb: c_uint,
    start_symbol_index: c_uint,
    nof_symbols: c_uint,
    dmrs_mask: c_uint,
    nof_cdm_groups_without_data: c_uint,
    nof_re_per_prb_dmrs: c_uint,
    nof_layers: c_uint,
    modulation_order: c_uint,
    target_code_rate: f32,
    contains_dc: c_int,
    out: ?*UlschResult,
) callconv(.c) void {
    const dst = out orelse return;
    var nof_symbols_dmrs: u32 = 0;
    var sym: u5 = 0;
    while (sym < 14) : (sym += 1) {
        if ((dmrs_mask & (@as(u32, 1) << sym)) != 0) nof_symbols_dmrs += 1;
    }
    const nof_re_dmrs_per_rb = nof_symbols_dmrs * nof_cdm_groups_without_data * nof_re_per_prb_dmrs;
    const nof_re_total = nof_rb * (nof_symbols * 12 - nof_re_dmrs_per_rb);
    const nof_re_uci = (nof_symbols - nof_symbols_dmrs) * nof_rb * 12;

    var nof_re_uci_l0: u32 = 0;
    var lowest: u32 = 0;
    while (lowest < 32 and (dmrs_mask & (@as(u32, 1) << @intCast(lowest))) == 0) : (lowest += 1) {}
    const end_sym = start_symbol_index + nof_symbols;
    var i_sym: u32 = lowest;
    while (i_sym < end_sym) : (i_sym += 1) {
        if (i_sym < 32 and (dmrs_mask & (@as(u32, 1) << @intCast(i_sym))) != 0) continue;
        nof_re_uci_l0 += nof_rb * 12;
    }

    const sch_present = has_sch != 0;
    const cb_size_f: f32 = if (sum_nof_cb_size == 0) 1.0 else @floatFromInt(sum_nof_cb_size);
    var nof_harq_ack_re: u32 = 0;
    if (nof_harq_ack_bits != 0) {
        const crc = uciCrcSize(nof_harq_ack_bits);
        var left: u32 = 0;
        if (sch_present) {
            left = ceilF32(@as(f32, @floatFromInt(nof_harq_ack_bits + crc)) * beta_offset_harq_ack *
                @as(f32, @floatFromInt(nof_re_uci)) / cb_size_f);
        } else {
            left = ceilF32(@as(f32, @floatFromInt(nof_harq_ack_bits + crc)) * beta_offset_harq_ack /
                (target_code_rate * @as(f32, @floatFromInt(modulation_order))));
        }
        const right = ceilF32(alpha_scaling * @as(f32, @floatFromInt(nof_re_uci_l0)));
        nof_harq_ack_re = @min(left, right);
    }

    var nof_harq_ack_rvd_re: u32 = 0;
    if (nof_harq_ack_bits < 2) {
        var crc2 = uciCrcSize(2);
        var left2: u32 = 0;
        if (sch_present) {
            left2 = ceilF32(2.0 * beta_offset_harq_ack * @as(f32, @floatFromInt(nof_re_uci)) / cb_size_f);
        } else {
            left2 = ceilF32((@as(f32, @floatFromInt(2 + crc2))) * beta_offset_harq_ack /
                (target_code_rate * @as(f32, @floatFromInt(modulation_order))));
        }
        const right2 = ceilF32(alpha_scaling * @as(f32, @floatFromInt(nof_re_uci_l0)));
        nof_harq_ack_rvd_re = @min(left2, right2);
        _ = &crc2;
    } else if (nof_harq_ack_bits == 2) {
        nof_harq_ack_rvd_re = nof_harq_ack_re;
    }

    const nof_harq_ack_re_csi1 = if (nof_harq_ack_bits <= 2) nof_harq_ack_rvd_re else nof_harq_ack_re;
    var nof_csi1_re: u32 = 0;
    if (nof_csi_part1_bits != 0) {
        if (sch_present) {
            const crc = uciCrcSize(nof_csi_part1_bits);
            const left = ceilF32(@as(f32, @floatFromInt(nof_csi_part1_bits + crc)) * beta_offset_csi_part1 *
                @as(f32, @floatFromInt(nof_re_uci)) / cb_size_f);
            const right = ceilF32(alpha_scaling * @as(f32, @floatFromInt(nof_re_uci))) -| nof_harq_ack_re_csi1;
            nof_csi1_re = @min(left, right);
        } else if (nof_csi_part2_bits == 0) {
            nof_csi1_re = nof_re_uci -| nof_harq_ack_re_csi1;
        } else {
            const crc = uciCrcSize(nof_csi_part1_bits);
            const left = ceilF32(@as(f32, @floatFromInt(nof_csi_part1_bits + crc)) * beta_offset_csi_part1 /
                (target_code_rate * @as(f32, @floatFromInt(modulation_order))));
            const right = nof_re_uci -| nof_harq_ack_re_csi1;
            nof_csi1_re = @min(left, right);
        }
    }

    const nof_harq_ack_re_csi2 = if (nof_harq_ack_bits <= 2) 0 else nof_harq_ack_re;
    var nof_csi2_re: u32 = 0;
    if (nof_csi_part2_bits != 0) {
        if (sch_present) {
            const crc = uciCrcSize(nof_csi_part2_bits);
            const left = ceilF32(@as(f32, @floatFromInt(nof_csi_part2_bits + crc)) * beta_offset_csi_part2 *
                @as(f32, @floatFromInt(nof_re_uci)) / cb_size_f);
            const right = ceilF32(alpha_scaling * @as(f32, @floatFromInt(nof_re_uci))) -| nof_harq_ack_re_csi2 -| nof_csi1_re;
            nof_csi2_re = @min(left, right);
        } else {
            nof_csi2_re = nof_re_uci -| nof_harq_ack_re_csi2 -| nof_csi1_re;
        }
    }

    const actual_harq_ack_re = if (nof_harq_ack_bits > 2) nof_harq_ack_re else 0;
    const nof_re_ul_sch = if (sch_present) nof_re_total -| actual_harq_ack_re -| nof_csi1_re -| nof_csi2_re else 0;
    dst.* = .{
        .nof_ul_sch_bits = nof_re_ul_sch * nof_layers * modulation_order,
        .nof_harq_ack_bits = nof_harq_ack_re * nof_layers * modulation_order,
        .nof_harq_ack_rvd = nof_harq_ack_rvd_re * nof_layers * modulation_order,
        .nof_csi_part1_bits = nof_csi1_re * nof_layers * modulation_order,
        .nof_csi_part2_bits = nof_csi2_re * nof_layers * modulation_order,
        .nof_harq_ack_re = nof_harq_ack_re,
        .nof_csi_part1_re = nof_csi1_re,
        .nof_csi_part2_re = nof_csi2_re,
        .nof_dc_overlap_bits = if (contains_dc != 0) nof_symbols * modulation_order else 0,
    };
}

pub const CsiRsPatternConfig = extern struct {
    start_rb: u32,
    nof_rb: u32,
    row: u32,
    symbol_l0: u32,
    k_ref_count: u32,
    k_ref: [8]u32,
    cdm: u32,
    density: u32,
};

pub const CsiRsPatternResult = extern struct {
    rb_begin: u32,
    rb_end: u32,
    rb_stride: u32,
    nof_ports: u32,
    re_mask: [32]u16,
    symbol_mask: [32]u16,
};

comptime {
    if (@sizeOf(CsiRsPatternConfig) != 60) @compileError("unexpected CsiRsPatternConfig size");
    if (@sizeOf(CsiRsPatternResult) != 144) @compileError("unexpected CsiRsPatternResult size");
}

fn csiCdmGroupSize(cdm: u32) u32 {
    return switch (cdm) {
        0 => 1,
        1 => 2,
        2 => 4,
        3 => 8,
        else => 0,
    };
}

pub export fn srsran_ran_zig_csi_rs_pattern(
    in_opt: ?*const CsiRsPatternConfig,
    out_opt: ?*CsiRsPatternResult,
) callconv(.c) c_int {
    const cfg = in_opt orelse return 0;
    const out = out_opt orelse return 0;
    const row = cfg.row;
    if (row == 0 or row > 12) return 0;
    const nof_ports: usize = switch (row) {
        1, 2 => 1,
        3 => 2,
        4, 5 => 4,
        6, 7, 8 => 8,
        9, 10 => 12,
        11, 12 => 16,
        else => return 0,
    };
    const k_ref = cfg.k_ref[0..8];
    var k_bar: [32]u32 = @splat(0);
    var l_bar: [32]u32 = @splat(0);

    switch (row) {
        1 => {
            if (cfg.k_ref_count != 1 or k_ref[0] > 3) return 0;
            if (cfg.density != 3 or cfg.cdm != 0) return 0;
            k_bar[0] = k_ref[0];
            l_bar[0] = cfg.symbol_l0;
        },
        2 => {
            if (cfg.k_ref_count != 1 or k_ref[0] >= 12) return 0;
            if (cfg.density != 2 and cfg.density != 0 and cfg.density != 1) return 0;
            if (cfg.cdm != 0) return 0;
            k_bar[0] = k_ref[0];
            l_bar[0] = cfg.symbol_l0;
        },
        3 => {
            if (cfg.k_ref_count != 1 or k_ref[0] >= 11) return 0;
            if (cfg.density != 2 and cfg.density != 0 and cfg.density != 1) return 0;
            if (cfg.cdm != 1) return 0;
            k_bar[0] = k_ref[0];
            k_bar[1] = k_ref[0];
            l_bar[0] = cfg.symbol_l0;
            l_bar[1] = cfg.symbol_l0;
        },
        4 => {
            if (cfg.k_ref_count != 1 or k_ref[0] >= 9) return 0;
            if (cfg.density != 2 or cfg.cdm != 1) return 0;
            for (0..4) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[0] + 2 * @as(u32, @intCast(p / 2));
            }
        },
        5 => {
            if (cfg.k_ref_count != 1 or k_ref[0] >= 11) return 0;
            if (cfg.density != 2 or cfg.cdm != 1) return 0;
            for (0..4) |p| {
                l_bar[p] = cfg.symbol_l0 + @as(u32, @intCast(p / 2));
                k_bar[p] = k_ref[0];
            }
        },
        6 => {
            if (cfg.k_ref_count != 4 or cfg.density != 2 or cfg.cdm != 1) return 0;
            for (k_ref[0..4]) |k| if (k >= 11) return 0;
            for (0..8) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 2];
            }
        },
        7 => {
            if (cfg.k_ref_count != 2 or cfg.density != 2 or cfg.cdm != 1) return 0;
            for (k_ref[0..2]) |k| if (k >= 11) return 0;
            var port: usize = 0;
            for (0..4) |group| {
                for (0..2) |_| {
                    l_bar[port] = cfg.symbol_l0 + @as(u32, @intCast(group / 2));
                    k_bar[port] = k_ref[group % 2];
                    port += 1;
                }
            }
        },
        8 => {
            if (cfg.k_ref_count != 2 or cfg.density != 2 or cfg.cdm != 2) return 0;
            for (k_ref[0..2]) |k| if (k >= 11) return 0;
            for (0..8) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 4];
            }
        },
        9 => {
            if (cfg.k_ref_count != 6 or cfg.density != 2 or cfg.cdm != 1) return 0;
            for (k_ref[0..6]) |k| if (k >= 11) return 0;
            for (0..12) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 2];
            }
        },
        10 => {
            if (cfg.k_ref_count != 3 or cfg.density != 2 or cfg.cdm != 2) return 0;
            for (k_ref[0..3]) |k| if (k >= 11) return 0;
            for (0..12) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 4];
            }
        },
        11 => {
            if (cfg.k_ref_count != 4) return 0;
            if (cfg.density != 2 and cfg.density != 0 and cfg.density != 1) return 0;
            if (cfg.cdm != 1) return 0;
            for (k_ref[0..4]) |k| if (k >= 11) return 0;
            var port: usize = 0;
            for (0..8) |group| {
                for (0..2) |_| {
                    l_bar[port] = cfg.symbol_l0 + @as(u32, @intCast(group / 4));
                    k_bar[port] = k_ref[group % 4];
                    port += 1;
                }
            }
        },
        12 => {
            if (cfg.k_ref_count != 4 or cfg.cdm != 2) return 0;
            if (cfg.density != 2 and cfg.density != 0 and cfg.density != 1) return 0;
            for (k_ref[0..4]) |k| if (k >= 11) return 0;
            for (0..16) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 4];
            }
        },
        else => return 0,
    }

    out.* = .{
        .rb_begin = cfg.start_rb,
        .rb_end = cfg.start_rb + cfg.nof_rb,
        .rb_stride = 1,
        .nof_ports = @intCast(nof_ports),
        .re_mask = @splat(0),
        .symbol_mask = @splat(0),
    };
    if (cfg.density == 0 or cfg.density == 1) {
        out.rb_stride = 2;
        const start_odd = (cfg.start_rb % 2) != 0;
        if ((start_odd and cfg.density == 0) or (!start_odd and cfg.density == 1)) {
            out.rb_begin +%= 1;
        }
    }
    for (0..nof_ports) |p| {
        var re: u16 = 0;
        var sym: u16 = 0;
        const k = k_bar[p];
        const l = l_bar[p];
        if (row == 1) {
            sym |= @as(u16, 1) << @intCast(l);
            re |= (@as(u16, 1) << @intCast(k)) | (@as(u16, 1) << @intCast(k + 4)) | (@as(u16, 1) << @intCast(k + 8));
        } else if (cfg.cdm == 0) {
            sym |= @as(u16, 1) << @intCast(l);
            re |= @as(u16, 1) << @intCast(k);
        } else if (cfg.cdm == 1) {
            sym |= @as(u16, 1) << @intCast(l);
            re |= (@as(u16, 1) << @intCast(k)) | (@as(u16, 1) << @intCast(k + 1));
        } else if (cfg.cdm == 2) {
            sym |= (@as(u16, 1) << @intCast(l)) | (@as(u16, 1) << @intCast(l + 1));
            re |= (@as(u16, 1) << @intCast(k)) | (@as(u16, 1) << @intCast(k + 1));
        } else {
            sym |= (@as(u16, 1) << @intCast(l)) | (@as(u16, 1) << @intCast(l + 1)) |
                (@as(u16, 1) << @intCast(l + 2)) | (@as(u16, 1) << @intCast(l + 3));
            re |= (@as(u16, 1) << @intCast(k)) | (@as(u16, 1) << @intCast(k + 1));
        }
        out.re_mask[p] = re;
        out.symbol_mask[p] = sym;
    }
    return 1;
}

const GscnRaster = struct { band: u8, scs: u8, first: u32, step: u32, last: u32 };
const gscn_raster_fr1 = [_]GscnRaster{
    .{ .band = 1, .scs = 0, .first = 5279, .step = 1, .last = 5419 },
    .{ .band = 2, .scs = 0, .first = 4829, .step = 1, .last = 4969 },
    .{ .band = 3, .scs = 0, .first = 4517, .step = 1, .last = 4693 },
    .{ .band = 5, .scs = 0, .first = 2177, .step = 1, .last = 2230 },
    .{ .band = 5, .scs = 1, .first = 2183, .step = 1, .last = 2224 },
    .{ .band = 7, .scs = 0, .first = 6554, .step = 1, .last = 6718 },
    .{ .band = 8, .scs = 0, .first = 2318, .step = 1, .last = 2395 },
    .{ .band = 12, .scs = 0, .first = 1828, .step = 1, .last = 1858 },
    .{ .band = 13, .scs = 0, .first = 1871, .step = 1, .last = 1885 },
    .{ .band = 14, .scs = 1, .first = 1901, .step = 1, .last = 1915 },
    .{ .band = 18, .scs = 0, .first = 2156, .step = 1, .last = 2182 },
    .{ .band = 20, .scs = 0, .first = 1982, .step = 1, .last = 2047 },
    .{ .band = 24, .scs = 0, .first = 3818, .step = 1, .last = 3892 },
    .{ .band = 24, .scs = 1, .first = 3824, .step = 1, .last = 3886 },
    .{ .band = 25, .scs = 0, .first = 4829, .step = 1, .last = 4981 },
    .{ .band = 26, .scs = 0, .first = 2153, .step = 1, .last = 2230 },
    .{ .band = 28, .scs = 0, .first = 1901, .step = 1, .last = 2002 },
    .{ .band = 29, .scs = 0, .first = 1798, .step = 1, .last = 1813 },
    .{ .band = 30, .scs = 0, .first = 5879, .step = 1, .last = 5893 },
    .{ .band = 34, .scs = 1, .first = 5036, .step = 1, .last = 5050 },
    .{ .band = 38, .scs = 1, .first = 6437, .step = 1, .last = 6538 },
    .{ .band = 39, .scs = 1, .first = 4712, .step = 1, .last = 4789 },
    .{ .band = 40, .scs = 1, .first = 5762, .step = 1, .last = 5989 },
    .{ .band = 41, .scs = 0, .first = 6246, .step = 3, .last = 6717 },
    .{ .band = 41, .scs = 1, .first = 6252, .step = 3, .last = 6714 },
    .{ .band = 48, .scs = 1, .first = 7884, .step = 1, .last = 7982 },
    .{ .band = 50, .scs = 1, .first = 3590, .step = 1, .last = 3781 },
    .{ .band = 51, .scs = 0, .first = 3572, .step = 1, .last = 3574 },
    .{ .band = 53, .scs = 0, .first = 6215, .step = 1, .last = 6232 },
    .{ .band = 65, .scs = 0, .first = 5279, .step = 1, .last = 5494 },
    .{ .band = 66, .scs = 0, .first = 5279, .step = 1, .last = 5494 },
    .{ .band = 66, .scs = 1, .first = 5285, .step = 1, .last = 5488 },
    .{ .band = 67, .scs = 0, .first = 1850, .step = 1, .last = 1888 },
    .{ .band = 70, .scs = 0, .first = 4993, .step = 1, .last = 5044 },
    .{ .band = 71, .scs = 0, .first = 1547, .step = 1, .last = 1624 },
    .{ .band = 74, .scs = 0, .first = 3692, .step = 1, .last = 3790 },
    .{ .band = 75, .scs = 0, .first = 3584, .step = 1, .last = 3787 },
    .{ .band = 76, .scs = 0, .first = 3572, .step = 1, .last = 3574 },
    .{ .band = 77, .scs = 1, .first = 7711, .step = 1, .last = 8329 },
    .{ .band = 78, .scs = 1, .first = 7711, .step = 1, .last = 8051 },
    .{ .band = 85, .scs = 0, .first = 1826, .step = 1, .last = 1858 },
    .{ .band = 90, .scs = 1, .first = 6252, .step = 1, .last = 6714 },
    .{ .band = 91, .scs = 0, .first = 3572, .step = 1, .last = 3574 },
    .{ .band = 92, .scs = 0, .first = 3584, .step = 1, .last = 3787 },
    .{ .band = 93, .scs = 0, .first = 3572, .step = 1, .last = 3574 },
    .{ .band = 94, .scs = 0, .first = 3584, .step = 1, .last = 3787 },
    .{ .band = 100, .scs = 0, .first = 2303, .step = 1, .last = 2307 },
    .{ .band = 101, .scs = 0, .first = 4754, .step = 1, .last = 4768 },
    .{ .band = 101, .scs = 1, .first = 4760, .step = 1, .last = 4764 },
    .{ .band = 104, .scs = 1, .first = 9882, .step = 7, .last = 10358 },
};
const gscn_n34 = [_]u32{ 5032, 5043, 5054 };
const gscn_n38 = [_]u32{ 6432, 6443, 6457, 6468, 6479, 6493, 6507, 6518, 6532, 6543 };
const gscn_n39 = [_]u32{ 4707, 4715, 4718, 4729, 4732, 4743, 4747, 4754, 4761, 4768, 4772, 4782, 4786, 4793 };
const gscn_n46 = [_]u32{ 8996, 9010, 9024, 9038, 9051, 9065, 9079, 9093, 9107, 9121, 9218, 9232, 9246, 9260, 9274, 9288, 9301, 9315, 9329, 9343, 9357, 9371, 9385, 9402, 9416, 9430, 9444, 9458, 9472, 9485, 9499, 9513 };
const gscn_n96 = [_]u32{ 9548, 9562, 9576, 9590, 9603, 9617, 9631, 9645, 9659, 9673, 9687, 9701, 9714, 9728, 9742, 9756, 9770, 9784, 9798, 9812, 9826, 9840, 9853, 9867, 9881, 9895, 9909, 9923, 9937, 9951, 9964, 9978, 9992, 10006, 10020, 10034, 10048, 10062, 10076, 10090, 10103, 10117, 10131, 10145, 10159, 10173, 10187, 10201, 10214, 10228, 10242, 10256, 10270, 10284, 10298, 10312, 10325, 10339, 10353 };
const gscn_n102 = [_]u32{ 9535, 9548, 9562, 9576, 9590, 9603, 9617, 9631, 9645, 9659, 9673, 9687, 9701, 9714, 9728, 9742, 9756, 9770, 9784, 9798, 9812, 9826, 9840, 9853, 9867 };

fn containsU32(arr: []const u32, v: u32) bool {
    for (arr) |x| if (x == v) return true;
    return false;
}

fn irregularGscnValid(gscn: u32, band: u32, ssb_scs: u32, bw_mhz: u32) bool {
    if (band == 34 and ssb_scs == 0) return containsU32(&gscn_n34, gscn);
    if (band == 38 and ssb_scs == 0) return containsU32(&gscn_n38, gscn);
    if (band == 39 and ssb_scs == 0) return containsU32(&gscn_n39, gscn);
    if (band == 46) return containsU32(&gscn_n46, gscn);
    if (band == 79) {
        if (bw_mhz < 40) return gscn >= 8475 and gscn <= 8884;
        return gscn >= 8480 and gscn <= 8880 and (gscn - 8480) % 16 == 0;
    }
    if (band == 90 and ssb_scs == 0) {
        if (bw_mhz < 10) return gscn >= 6245 and gscn <= 6718;
        return gscn >= 6246 and gscn <= 6717;
    }
    if (band == 96) return containsU32(&gscn_n96, gscn);
    if (band == 102) return containsU32(&gscn_n102, gscn);
    return false;
}

pub export fn srsran_ran_zig_gscn_band_check(
    gscn: c_uint,
    band: c_uint,
    ssb_scs: c_uint,
    bw_mhz: c_uint,
    out_first: ?*c_uint,
    out_last: ?*c_uint,
    out_step: ?*c_uint,
) callconv(.c) c_int {
    for (gscn_raster_fr1) |r| {
        if (r.band == band and r.scs == ssb_scs) {
            if (gscn >= r.first and gscn <= r.last and ((gscn - r.first) % r.step) == 0) return 0;
            if (out_first) |p| p.* = r.first;
            if (out_last) |p| p.* = r.last;
            if (out_step) |p| p.* = r.step;
            return 1;
        }
    }
    return if (irregularGscnValid(gscn, band, ssb_scs, bw_mhz)) 0 else 2;
}

pub export fn srsran_ran_zig_ss_ref_from_gscn(gscn: c_uint) callconv(.c) f64 {
    if (gscn >= 2 and gscn < 7499) {
        const g: i32 = @intCast(gscn);
        var m: i32 = 1;
        while (@mod(g - @divTrunc(m - 3, 2), 3) != 0) {
            m += 2;
            if (m > 5) return 0;
        }
        const n = @divTrunc(g - @divTrunc(m - 3, 2), 3);
        return @as(f64, @floatFromInt(n)) * 1200000.0 + @as(f64, @floatFromInt(m)) * 50000.0;
    }
    if (gscn < 22256) {
        const n: f64 = @floatFromInt(gscn - 7499);
        return (3000000.0 + n * 1440.0) * 1e3;
    }
    if (gscn < 26639) {
        const n: f64 = @floatFromInt(gscn - 22256);
        return (24250080.0 + n * 17280.0) * 1e3;
    }
    return 0;
}

pub export fn srsran_ran_zig_gscn_from_ss_ref(ss_ref_hz: f64, out_gscn: ?*c_uint) callconv(.c) c_int {
    if (ss_ref_hz < 3e9) {
        for ([_]i32{ 1, 3, 5 }) |m| {
            const est = (ss_ref_hz - @as(f64, @floatFromInt(m)) * 50e3) / 1200e3;
            if (est < 0) continue;
            const cast_val: u32 = @intFromFloat(est);
            if (@as(f64, @floatFromInt(cast_val)) == est) {
                const gscn: i32 = 3 * @as(i32, @intCast(cast_val)) + @divTrunc(m - 3, 2);
                if (out_gscn) |p| p.* = @intCast(gscn);
                return 1;
            }
        }
    } else if (ss_ref_hz < 24.25e9) {
        const est = (ss_ref_hz - 3e9) / 1440e3;
        if (est >= 0) {
            const cast_val: u32 = @intFromFloat(est);
            if (@as(f64, @floatFromInt(cast_val)) == est) {
                if (out_gscn) |p| p.* = 7499 + cast_val;
                return 1;
            }
        }
    } else if (ss_ref_hz <= 100e9) {
        const est = (ss_ref_hz - 24250.08e6) / 17280e3;
        if (est >= 0) {
            const cast_val: u32 = @intFromFloat(est);
            if (@as(f64, @floatFromInt(cast_val)) == est) {
                if (out_gscn) |p| p.* = 22256 + cast_val;
                return 1;
            }
        }
    }
    return 0;
}

pub export fn srsran_ran_zig_gscn_special_raster(band: c_uint, ssb_scs: c_uint, out_len: ?*usize) callconv(.c) ?[*]const c_uint {
    const arr: ?[]const u32 = switch (band) {
        34 => if (ssb_scs == 0) &gscn_n34 else null,
        38 => if (ssb_scs == 0) &gscn_n38 else null,
        39 => if (ssb_scs == 0) &gscn_n39 else null,
        46 => &gscn_n46,
        96 => &gscn_n96,
        102 => &gscn_n102,
        else => null,
    };
    const a = arr orelse {
        if (out_len) |p| p.* = 0;
        return null;
    };
    if (out_len) |p| p.* = a.len;
    return a.ptr;
}

pub export fn srsran_ran_zig_ssb_crbs_start(scs_common: c_uint, offset_to_pA: c_uint) callconv(.c) c_uint {
    return if (scs_common == 0) offset_to_pA else offset_to_pA / 2;
}

pub export fn srsran_ran_zig_ssb_l_max(ssb_case: c_uint, dl_arfcn: c_uint, paired_spectrum: c_int) callconv(.c) u8 {
    return switch (ssb_case) {
        0, 1 => if (dl_arfcn < 600000) 4 else 8,
        2 => blk: {
            const cutoff: u32 = if (paired_spectrum != 0) 600000 else 376000;
            break :blk if (dl_arfcn < cutoff) 4 else 8;
        },
        3, 4 => 64,
        else => 0,
    };
}

pub const SsbLocationResult = extern struct {
    valid: u8,
    pad: [7]u8 = .{ 0, 0, 0, 0, 0, 0, 0 },
    ss_ref_hz: f64,
    offset_to_point_a: u32,
    k_ssb: u32,
};

comptime {
    if (@sizeOf(SsbLocationResult) != 24) @compileError("unexpected SsbLocationResult size");
}

fn scsKhz(scs: u32) u32 {
    return @as(u32, 15) << @as(u5, @intCast(scs));
}

fn ssbRefScs(scs: u32) u32 {
    return if (scs >= 2) 2 else 0;
}

fn ssbF0(ss_ref: f64, scs_ssb: u32) f64 {
    return ss_ref - @as(f64, @floatFromInt(scsKhz(scs_ssb) * 1000 * 240 / 2));
}

fn ssbUb(ss_ref: f64, scs_ssb: u32) f64 {
    return ss_ref + @as(f64, @floatFromInt(scsKhz(scs_ssb) * 1000 * 240 / 2 - 1));
}

fn ssRefFromNM(dl_arfcn: u32, n: u32, m: u32) f64 {
    if (dl_arfcn >= 2016667) {
        return 24250.08e6 + @as(f64, @floatFromInt(n)) * 17280e3;
    }
    if (dl_arfcn >= 600000) {
        return 3e9 + @as(f64, @floatFromInt(n)) * 1440e3;
    }
    return @as(f64, @floatFromInt(n)) * 1200e3 + @as(f64, @floatFromInt(m)) * 50e3;
}

fn findMRaster(dl_arfcn: u32, scs_common: u32, scs_ssb: u32, point_a_hz: f64, bw_ub_hz: f64, n_raster: u32, m_raster: *u32) u32 {
    if (dl_arfcn >= 600000) return 0;
    if (m_raster.* > 0) return m_raster.*;
    for ([_]u32{ 1, 3, 5 }) |m| {
        const f0 = ssbF0(ssRefFromNM(dl_arfcn, n_raster, m), scs_ssb);
        const fub = ssbUb(ssRefFromNM(dl_arfcn, n_raster, m), scs_ssb);
        if (f0 >= point_a_hz and fub <= bw_ub_hz) {
            const diff: u32 = @intFromFloat(f0 - point_a_hz);
            const modv: u32 = if (scs_common == 1 and scs_ssb == 1) 30 * 1000 else 15 * 1000;
            if ((diff % modv) == 0) {
                m_raster.* = m;
                return m;
            }
        }
    }
    return 0;
}

fn isBand40MhzOrAbove(scs_common: u32, n_rbs: u32) bool {
    return (scs_common == 0 and n_rbs >= 216) or (scs_common == 1 and n_rbs >= 106) or (scs_common == 2 and n_rbs >= 51);
}

fn increaseNRaster(n_raster: *u32, band: u32, scs_common: u32, n_rbs: u32) void {
    if (band == 79 and isBand40MhzOrAbove(scs_common, n_rbs)) {
        n_raster.* += 16;
    } else if (band == 104) {
        n_raster.* += 7;
    } else {
        n_raster.* += 1;
    }
}

fn computeOffsetToPointA(f0: f64, point_a_hz: f64, scs_common: u32) u32 {
    const ref = ssbRefScs(scs_common);
    const ratio: u64 = @as(u64, 1) << @intCast(scs_common - ref);
    const diff_khz = (f0 - point_a_hz) * 1e-3;
    if (diff_khz <= 0) return 0;
    const diff: u64 = @intFromFloat(diff_khz);
    return @intCast(ratio * (diff / (ratio * 12 * scsKhz(ref))));
}

fn computeKssb(f0: f64, point_a_hz: f64, offset_to_pa: u32, scs_ssb: u32) u32 {
    const ref = ssbRefScs(scs_ssb);
    const f_crb_khz = point_a_hz * 1e-3 + @as(f64, @floatFromInt(12 * scsKhz(ref) * offset_to_pa));
    const diff = f0 * 1e-3 - f_crb_khz;
    if (diff <= 0) return 0;
    const val: u64 = @intFromFloat(diff);
    return @intCast(val / scsKhz(ref));
}

pub export fn srsran_ran_zig_ssb_next_location(
    dl_arfcn: u32,
    band: u32,
    n_rbs: u32,
    scs_common: u32,
    scs_ssb: u32,
    ssb_case: u32,
    point_a_hz: f64,
    bw_ub_hz: f64,
    n_raster_in: ?*u32,
    m_raster_in: ?*u32,
    gscn_idx_in: ?*usize,
    out_opt: ?*SsbLocationResult,
) callconv(.c) c_int {
    const n_raster = n_raster_in orelse return 0;
    const m_raster = m_raster_in orelse return 0;
    const gscn_idx = gscn_idx_in orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{ .valid = 0, .ss_ref_hz = 0, .offset_to_point_a = 0, .k_ssb = 0 };

    const is_special = band == 46 or band == 96 or band == 102 or
        (ssb_case == 0 and (band == 34 or band == 38 or band == 39));

    if (is_special) {
        var len: usize = 0;
        const arr = srsran_ran_zig_gscn_special_raster(band, scs_ssb, &len) orelse return 0;
        while (gscn_idx.* < len) : (gscn_idx.* += 1) {
            const gscn = arr[gscn_idx.*];
            const ss_ref = srsran_ran_zig_ss_ref_from_gscn(gscn);
            const f0 = ssbF0(ss_ref, scs_ssb);
            const fub = ssbUb(ss_ref, scs_ssb);
            if (f0 >= point_a_hz and fub <= bw_ub_hz) {
                const modv: u32 = if (scs_common == 1 and scs_ssb == 1) 30 * 1000 else 15 * 1000;
                const diff_f = f0 - point_a_hz;
                if (@mod(diff_f, @as(f64, @floatFromInt(modv))) == 0.0) {
                    const off = computeOffsetToPointA(f0, point_a_hz, scs_common);
                    out.* = .{
                        .valid = 1,
                        .ss_ref_hz = ss_ref,
                        .offset_to_point_a = off,
                        .k_ssb = computeKssb(f0, point_a_hz, off, scs_ssb),
                    };
                    gscn_idx.* += 1;
                    return 1;
                }
            }
        }
        return 0;
    }

    var n_max: u32 = 2500;
    if (dl_arfcn >= 2016667) {
        n_max = 4383;
    } else if (dl_arfcn >= 600000) {
        n_max = 14757;
    }
    while (n_raster.* < n_max) {
        if (m_raster.* == 0) {
            m_raster.* = findMRaster(dl_arfcn, scs_common, scs_ssb, point_a_hz, bw_ub_hz, n_raster.*, m_raster);
        }
        const ss_ref = ssRefFromNM(dl_arfcn, n_raster.*, m_raster.*);
        const f0 = ssbF0(ss_ref, scs_ssb);
        const fub = ssbUb(ss_ref, scs_ssb);
        if (f0 >= point_a_hz and fub <= bw_ub_hz) {
            const ref_scs = if (scs_common == scs_ssb) scs_ssb else ssbRefScs(scs_ssb);
            const modv = @as(f64, @floatFromInt(scsKhz(ref_scs) * 1000));
            if (@mod(f0 - point_a_hz, modv) == 0.0) {
                const off = computeOffsetToPointA(f0, point_a_hz, scs_common);
                out.* = .{
                    .valid = 1,
                    .ss_ref_hz = ss_ref,
                    .offset_to_point_a = off,
                    .k_ssb = computeKssb(f0, point_a_hz, off, scs_ssb),
                };
                increaseNRaster(n_raster, band, scs_common, n_rbs);
                return 1;
            }
        }
        increaseNRaster(n_raster, band, scs_common, n_rbs);
    }
    return 0;
}

const BandRaster = struct { band: u16, delta: u8, ul_first: u32, ul_step: u32, ul_last: u32, dl_first: u32, dl_step: u32, dl_last: u32 };
const band_rasters = [_]BandRaster{
    .{ .band = 1, .delta = 4, .ul_first = 384000, .ul_step = 20, .ul_last = 396000, .dl_first = 422000, .dl_step = 20, .dl_last = 434000 },
    .{ .band = 2, .delta = 4, .ul_first = 370000, .ul_step = 20, .ul_last = 382000, .dl_first = 386000, .dl_step = 20, .dl_last = 398000 },
    .{ .band = 3, .delta = 4, .ul_first = 342000, .ul_step = 20, .ul_last = 357000, .dl_first = 361000, .dl_step = 20, .dl_last = 376000 },
    .{ .band = 5, .delta = 4, .ul_first = 164800, .ul_step = 20, .ul_last = 169800, .dl_first = 173800, .dl_step = 20, .dl_last = 178800 },
    .{ .band = 7, .delta = 4, .ul_first = 500000, .ul_step = 20, .ul_last = 514000, .dl_first = 524000, .dl_step = 20, .dl_last = 538000 },
    .{ .band = 8, .delta = 4, .ul_first = 176000, .ul_step = 20, .ul_last = 183000, .dl_first = 185000, .dl_step = 20, .dl_last = 192000 },
    .{ .band = 12, .delta = 4, .ul_first = 139800, .ul_step = 20, .ul_last = 143200, .dl_first = 145800, .dl_step = 20, .dl_last = 149200 },
    .{ .band = 13, .delta = 4, .ul_first = 155400, .ul_step = 20, .ul_last = 157400, .dl_first = 149200, .dl_step = 20, .dl_last = 151200 },
    .{ .band = 14, .delta = 4, .ul_first = 157600, .ul_step = 20, .ul_last = 159600, .dl_first = 151600, .dl_step = 20, .dl_last = 153600 },
    .{ .band = 18, .delta = 4, .ul_first = 163000, .ul_step = 20, .ul_last = 166000, .dl_first = 172000, .dl_step = 20, .dl_last = 175000 },
    .{ .band = 20, .delta = 4, .ul_first = 166400, .ul_step = 20, .ul_last = 172400, .dl_first = 158200, .dl_step = 20, .dl_last = 164200 },
    .{ .band = 25, .delta = 4, .ul_first = 370000, .ul_step = 20, .ul_last = 383000, .dl_first = 386000, .dl_step = 20, .dl_last = 399000 },
    .{ .band = 24, .delta = 4, .ul_first = 325300, .ul_step = 20, .ul_last = 332100, .dl_first = 305000, .dl_step = 20, .dl_last = 311800 },
    .{ .band = 26, .delta = 4, .ul_first = 162800, .ul_step = 20, .ul_last = 169800, .dl_first = 171800, .dl_step = 20, .dl_last = 178800 },
    .{ .band = 28, .delta = 4, .ul_first = 140600, .ul_step = 20, .ul_last = 149600, .dl_first = 151600, .dl_step = 20, .dl_last = 160600 },
    .{ .band = 28, .delta = 4, .ul_first = 144608, .ul_step = 0, .ul_last = 144608, .dl_first = 155608, .dl_step = 0, .dl_last = 155608 },
    .{ .band = 29, .delta = 4, .ul_first = 0, .ul_step = 0, .ul_last = 0, .dl_first = 143400, .dl_step = 20, .dl_last = 145600 },
    .{ .band = 30, .delta = 4, .ul_first = 461000, .ul_step = 20, .ul_last = 463000, .dl_first = 470000, .dl_step = 20, .dl_last = 472000 },
    .{ .band = 34, .delta = 4, .ul_first = 402000, .ul_step = 20, .ul_last = 405000, .dl_first = 402000, .dl_step = 20, .dl_last = 405000 },
    .{ .band = 38, .delta = 4, .ul_first = 514000, .ul_step = 20, .ul_last = 524000, .dl_first = 514000, .dl_step = 20, .dl_last = 524000 },
    .{ .band = 39, .delta = 4, .ul_first = 376000, .ul_step = 20, .ul_last = 384000, .dl_first = 376000, .dl_step = 20, .dl_last = 384000 },
    .{ .band = 40, .delta = 4, .ul_first = 460000, .ul_step = 20, .ul_last = 480000, .dl_first = 460000, .dl_step = 20, .dl_last = 480000 },
    .{ .band = 41, .delta = 1, .ul_first = 499200, .ul_step = 3, .ul_last = 537999, .dl_first = 499200, .dl_step = 3, .dl_last = 537999 },
    .{ .band = 41, .delta = 2, .ul_first = 499200, .ul_step = 6, .ul_last = 537996, .dl_first = 499200, .dl_step = 6, .dl_last = 537996 },
    .{ .band = 46, .delta = 1, .ul_first = 743334, .ul_step = 1, .ul_last = 795000, .dl_first = 743334, .dl_step = 1, .dl_last = 795000 },
    .{ .band = 48, .delta = 1, .ul_first = 636667, .ul_step = 1, .ul_last = 646666, .dl_first = 636667, .dl_step = 1, .dl_last = 646666 },
    .{ .band = 48, .delta = 2, .ul_first = 636668, .ul_step = 2, .ul_last = 646666, .dl_first = 636668, .dl_step = 2, .dl_last = 646666 },
    .{ .band = 50, .delta = 4, .ul_first = 286400, .ul_step = 20, .ul_last = 303400, .dl_first = 286400, .dl_step = 20, .dl_last = 303400 },
    .{ .band = 51, .delta = 4, .ul_first = 285400, .ul_step = 20, .ul_last = 286400, .dl_first = 285400, .dl_step = 20, .dl_last = 286400 },
    .{ .band = 53, .delta = 4, .ul_first = 496700, .ul_step = 20, .ul_last = 499000, .dl_first = 496700, .dl_step = 20, .dl_last = 499000 },
    .{ .band = 65, .delta = 4, .ul_first = 384000, .ul_step = 20, .ul_last = 402000, .dl_first = 422000, .dl_step = 20, .dl_last = 440000 },
    .{ .band = 66, .delta = 4, .ul_first = 342000, .ul_step = 20, .ul_last = 356000, .dl_first = 422000, .dl_step = 20, .dl_last = 440000 },
    .{ .band = 67, .delta = 4, .ul_first = 0, .ul_step = 0, .ul_last = 0, .dl_first = 147600, .dl_step = 20, .dl_last = 151600 },
    .{ .band = 70, .delta = 4, .ul_first = 339000, .ul_step = 20, .ul_last = 342000, .dl_first = 399000, .dl_step = 20, .dl_last = 404000 },
    .{ .band = 71, .delta = 4, .ul_first = 132600, .ul_step = 20, .ul_last = 139600, .dl_first = 123400, .dl_step = 20, .dl_last = 130400 },
    .{ .band = 74, .delta = 4, .ul_first = 285400, .ul_step = 20, .ul_last = 294000, .dl_first = 295000, .dl_step = 20, .dl_last = 303600 },
    .{ .band = 75, .delta = 4, .ul_first = 0, .ul_step = 0, .ul_last = 0, .dl_first = 286400, .dl_step = 20, .dl_last = 303400 },
    .{ .band = 76, .delta = 4, .ul_first = 0, .ul_step = 0, .ul_last = 0, .dl_first = 285400, .dl_step = 20, .dl_last = 286400 },
    .{ .band = 77, .delta = 1, .ul_first = 620000, .ul_step = 1, .ul_last = 680000, .dl_first = 620000, .dl_step = 1, .dl_last = 680000 },
    .{ .band = 77, .delta = 2, .ul_first = 620000, .ul_step = 2, .ul_last = 680000, .dl_first = 620000, .dl_step = 2, .dl_last = 680000 },
    .{ .band = 78, .delta = 1, .ul_first = 620000, .ul_step = 1, .ul_last = 653333, .dl_first = 620000, .dl_step = 1, .dl_last = 653333 },
    .{ .band = 78, .delta = 2, .ul_first = 620000, .ul_step = 2, .ul_last = 653332, .dl_first = 620000, .dl_step = 2, .dl_last = 653332 },
    .{ .band = 79, .delta = 1, .ul_first = 693334, .ul_step = 1, .ul_last = 733333, .dl_first = 693334, .dl_step = 1, .dl_last = 733333 },
    .{ .band = 79, .delta = 2, .ul_first = 693334, .ul_step = 2, .ul_last = 733332, .dl_first = 693334, .dl_step = 2, .dl_last = 733332 },
    .{ .band = 80, .delta = 4, .ul_first = 342000, .ul_step = 20, .ul_last = 357000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 81, .delta = 4, .ul_first = 176000, .ul_step = 20, .ul_last = 183000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 82, .delta = 4, .ul_first = 166400, .ul_step = 20, .ul_last = 172400, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 83, .delta = 4, .ul_first = 140600, .ul_step = 20, .ul_last = 149600, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 84, .delta = 4, .ul_first = 384000, .ul_step = 20, .ul_last = 396000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 85, .delta = 4, .ul_first = 139600, .ul_step = 20, .ul_last = 143200, .dl_first = 145600, .dl_step = 20, .dl_last = 149200 },
    .{ .band = 86, .delta = 4, .ul_first = 342000, .ul_step = 20, .ul_last = 356000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 89, .delta = 4, .ul_first = 164800, .ul_step = 20, .ul_last = 169800, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 90, .delta = 1, .ul_first = 499200, .ul_step = 3, .ul_last = 537999, .dl_first = 499200, .dl_step = 3, .dl_last = 537999 },
    .{ .band = 90, .delta = 2, .ul_first = 499200, .ul_step = 6, .ul_last = 537996, .dl_first = 499200, .dl_step = 6, .dl_last = 537996 },
    .{ .band = 90, .delta = 4, .ul_first = 499200, .ul_step = 20, .ul_last = 538000, .dl_first = 499200, .dl_step = 20, .dl_last = 538000 },
    .{ .band = 91, .delta = 4, .ul_first = 166400, .ul_step = 20, .ul_last = 172400, .dl_first = 285400, .dl_step = 20, .dl_last = 286400 },
    .{ .band = 92, .delta = 4, .ul_first = 166400, .ul_step = 20, .ul_last = 172400, .dl_first = 286400, .dl_step = 20, .dl_last = 303400 },
    .{ .band = 93, .delta = 4, .ul_first = 176000, .ul_step = 20, .ul_last = 183000, .dl_first = 285400, .dl_step = 20, .dl_last = 286400 },
    .{ .band = 94, .delta = 4, .ul_first = 176000, .ul_step = 20, .ul_last = 183000, .dl_first = 286400, .dl_step = 20, .dl_last = 303400 },
    .{ .band = 95, .delta = 4, .ul_first = 402000, .ul_step = 20, .ul_last = 405000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 96, .delta = 1, .ul_first = 795000, .ul_step = 1, .ul_last = 875000, .dl_first = 795000, .dl_step = 1, .dl_last = 875000 },
    .{ .band = 97, .delta = 4, .ul_first = 460000, .ul_step = 20, .ul_last = 480000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 98, .delta = 4, .ul_first = 376000, .ul_step = 20, .ul_last = 384000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 99, .delta = 4, .ul_first = 325300, .ul_step = 20, .ul_last = 332100, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 100, .delta = 4, .ul_first = 174880, .ul_step = 20, .ul_last = 176000, .dl_first = 183880, .dl_step = 20, .dl_last = 185000 },
    .{ .band = 101, .delta = 4, .ul_first = 380000, .ul_step = 20, .ul_last = 382000, .dl_first = 380000, .dl_step = 20, .dl_last = 382000 },
    .{ .band = 102, .delta = 1, .ul_first = 796334, .ul_step = 1, .ul_last = 828333, .dl_first = 796334, .dl_step = 1, .dl_last = 828333 },
    .{ .band = 104, .delta = 1, .ul_first = 828334, .ul_step = 1, .ul_last = 875000, .dl_first = 828334, .dl_step = 1, .dl_last = 875000 },
    .{ .band = 104, .delta = 2, .ul_first = 828334, .ul_step = 2, .ul_last = 875000, .dl_first = 828334, .dl_step = 2, .dl_last = 875000 },
    .{ .band = 254, .delta = 4, .ul_first = 322000, .ul_step = 20, .ul_last = 325300, .dl_first = 496700, .dl_step = 20, .dl_last = 500000 },
    .{ .band = 255, .delta = 4, .ul_first = 325300, .ul_step = 20, .ul_last = 332100, .dl_first = 305000, .dl_step = 20, .dl_last = 311800 },
    .{ .band = 256, .delta = 4, .ul_first = 396000, .ul_step = 20, .ul_last = 402000, .dl_first = 434000, .dl_step = 20, .dl_last = 440000 },
    .{ .band = 257, .delta = 3, .ul_first = 2054166, .ul_step = 1, .ul_last = 2104165, .dl_first = 2054166, .dl_step = 1, .dl_last = 2104165 },
    .{ .band = 257, .delta = 5, .ul_first = 2054167, .ul_step = 2, .ul_last = 2104165, .dl_first = 2054167, .dl_step = 2, .dl_last = 2104165 },
    .{ .band = 258, .delta = 3, .ul_first = 2016667, .ul_step = 1, .ul_last = 2070832, .dl_first = 2016667, .dl_step = 1, .dl_last = 2070832 },
    .{ .band = 258, .delta = 5, .ul_first = 2016667, .ul_step = 2, .ul_last = 2070831, .dl_first = 2016667, .dl_step = 2, .dl_last = 2070831 },
    .{ .band = 259, .delta = 3, .ul_first = 2270833, .ul_step = 1, .ul_last = 2337499, .dl_first = 2270833, .dl_step = 1, .dl_last = 2337499 },
    .{ .band = 259, .delta = 5, .ul_first = 2270833, .ul_step = 2, .ul_last = 2337499, .dl_first = 2270833, .dl_step = 2, .dl_last = 2337499 },
    .{ .band = 260, .delta = 3, .ul_first = 2229166, .ul_step = 1, .ul_last = 2279165, .dl_first = 2229166, .dl_step = 1, .dl_last = 2279165 },
    .{ .band = 260, .delta = 5, .ul_first = 2229167, .ul_step = 2, .ul_last = 2279165, .dl_first = 2229167, .dl_step = 2, .dl_last = 2279165 },
    .{ .band = 261, .delta = 3, .ul_first = 2070833, .ul_step = 1, .ul_last = 2084999, .dl_first = 2070833, .dl_step = 1, .dl_last = 2084999 },
    .{ .band = 261, .delta = 5, .ul_first = 2070833, .ul_step = 2, .ul_last = 2084999, .dl_first = 2070833, .dl_step = 2, .dl_last = 2084999 },
    .{ .band = 262, .delta = 3, .ul_first = 2399166, .ul_step = 1, .ul_last = 2415832, .dl_first = 2399166, .dl_step = 1, .dl_last = 2415832 },
    .{ .band = 262, .delta = 5, .ul_first = 2399167, .ul_step = 2, .ul_last = 2415831, .dl_first = 2399167, .dl_step = 2, .dl_last = 2415831 },
};
const BandDuplex = struct { band: u16, duplex: u8 };
const band_duplex_table = [_]BandDuplex{
    .{ .band = 1, .duplex = 0 },
    .{ .band = 2, .duplex = 0 },
    .{ .band = 3, .duplex = 0 },
    .{ .band = 5, .duplex = 0 },
    .{ .band = 7, .duplex = 0 },
    .{ .band = 8, .duplex = 0 },
    .{ .band = 12, .duplex = 0 },
    .{ .band = 13, .duplex = 0 },
    .{ .band = 14, .duplex = 0 },
    .{ .band = 18, .duplex = 0 },
    .{ .band = 20, .duplex = 0 },
    .{ .band = 24, .duplex = 0 },
    .{ .band = 25, .duplex = 0 },
    .{ .band = 26, .duplex = 0 },
    .{ .band = 28, .duplex = 0 },
    .{ .band = 29, .duplex = 2 },
    .{ .band = 30, .duplex = 0 },
    .{ .band = 34, .duplex = 1 },
    .{ .band = 38, .duplex = 1 },
    .{ .band = 39, .duplex = 1 },
    .{ .band = 40, .duplex = 1 },
    .{ .band = 41, .duplex = 1 },
    .{ .band = 46, .duplex = 1 },
    .{ .band = 48, .duplex = 1 },
    .{ .band = 50, .duplex = 1 },
    .{ .band = 51, .duplex = 1 },
    .{ .band = 53, .duplex = 1 },
    .{ .band = 65, .duplex = 0 },
    .{ .band = 66, .duplex = 0 },
    .{ .band = 67, .duplex = 2 },
    .{ .band = 70, .duplex = 0 },
    .{ .band = 71, .duplex = 0 },
    .{ .band = 74, .duplex = 0 },
    .{ .band = 75, .duplex = 2 },
    .{ .band = 76, .duplex = 2 },
    .{ .band = 77, .duplex = 1 },
    .{ .band = 78, .duplex = 1 },
    .{ .band = 79, .duplex = 1 },
    .{ .band = 80, .duplex = 3 },
    .{ .band = 81, .duplex = 3 },
    .{ .band = 82, .duplex = 3 },
    .{ .band = 83, .duplex = 3 },
    .{ .band = 84, .duplex = 3 },
    .{ .band = 85, .duplex = 0 },
    .{ .band = 86, .duplex = 3 },
    .{ .band = 89, .duplex = 3 },
    .{ .band = 90, .duplex = 1 },
    .{ .band = 91, .duplex = 0 },
    .{ .band = 92, .duplex = 0 },
    .{ .band = 93, .duplex = 0 },
    .{ .band = 94, .duplex = 0 },
    .{ .band = 95, .duplex = 3 },
    .{ .band = 96, .duplex = 1 },
    .{ .band = 97, .duplex = 3 },
    .{ .band = 98, .duplex = 3 },
    .{ .band = 99, .duplex = 3 },
    .{ .band = 100, .duplex = 0 },
    .{ .band = 101, .duplex = 1 },
    .{ .band = 102, .duplex = 1 },
    .{ .band = 104, .duplex = 1 },
    .{ .band = 255, .duplex = 0 },
    .{ .band = 256, .duplex = 0 },
    .{ .band = 257, .duplex = 1 },
    .{ .band = 258, .duplex = 1 },
    .{ .band = 259, .duplex = 1 },
    .{ .band = 260, .duplex = 1 },
    .{ .band = 261, .duplex = 1 },
    .{ .band = 262, .duplex = 1 },
};
const BandSsb = struct { band: u16, scs: u8, pattern: u8 };
const band_ssb_table = [_]BandSsb{
    .{ .band = 1, .scs = 0, .pattern = 0 },
    .{ .band = 2, .scs = 0, .pattern = 0 },
    .{ .band = 3, .scs = 0, .pattern = 0 },
    .{ .band = 5, .scs = 0, .pattern = 0 },
    .{ .band = 5, .scs = 1, .pattern = 1 },
    .{ .band = 7, .scs = 0, .pattern = 0 },
    .{ .band = 8, .scs = 0, .pattern = 0 },
    .{ .band = 12, .scs = 0, .pattern = 0 },
    .{ .band = 13, .scs = 0, .pattern = 0 },
    .{ .band = 14, .scs = 0, .pattern = 0 },
    .{ .band = 18, .scs = 0, .pattern = 0 },
    .{ .band = 20, .scs = 0, .pattern = 0 },
    .{ .band = 24, .scs = 0, .pattern = 0 },
    .{ .band = 24, .scs = 1, .pattern = 1 },
    .{ .band = 25, .scs = 0, .pattern = 0 },
    .{ .band = 26, .scs = 0, .pattern = 0 },
    .{ .band = 28, .scs = 0, .pattern = 0 },
    .{ .band = 29, .scs = 0, .pattern = 0 },
    .{ .band = 30, .scs = 0, .pattern = 0 },
    .{ .band = 34, .scs = 0, .pattern = 0 },
    .{ .band = 34, .scs = 1, .pattern = 2 },
    .{ .band = 38, .scs = 0, .pattern = 0 },
    .{ .band = 38, .scs = 1, .pattern = 2 },
    .{ .band = 39, .scs = 0, .pattern = 0 },
    .{ .band = 39, .scs = 1, .pattern = 2 },
    .{ .band = 40, .scs = 1, .pattern = 2 },
    .{ .band = 41, .scs = 0, .pattern = 0 },
    .{ .band = 41, .scs = 1, .pattern = 2 },
    .{ .band = 46, .scs = 1, .pattern = 2 },
    .{ .band = 48, .scs = 1, .pattern = 2 },
    .{ .band = 50, .scs = 1, .pattern = 2 },
    .{ .band = 51, .scs = 0, .pattern = 0 },
    .{ .band = 53, .scs = 0, .pattern = 0 },
    .{ .band = 65, .scs = 0, .pattern = 0 },
    .{ .band = 66, .scs = 0, .pattern = 0 },
    .{ .band = 66, .scs = 1, .pattern = 1 },
    .{ .band = 67, .scs = 0, .pattern = 0 },
    .{ .band = 70, .scs = 0, .pattern = 0 },
    .{ .band = 71, .scs = 0, .pattern = 0 },
    .{ .band = 74, .scs = 0, .pattern = 0 },
    .{ .band = 75, .scs = 0, .pattern = 0 },
    .{ .band = 76, .scs = 0, .pattern = 0 },
    .{ .band = 77, .scs = 1, .pattern = 2 },
    .{ .band = 78, .scs = 1, .pattern = 2 },
    .{ .band = 79, .scs = 1, .pattern = 2 },
    .{ .band = 85, .scs = 0, .pattern = 0 },
    .{ .band = 90, .scs = 0, .pattern = 0 },
    .{ .band = 90, .scs = 1, .pattern = 2 },
    .{ .band = 91, .scs = 0, .pattern = 0 },
    .{ .band = 92, .scs = 0, .pattern = 0 },
    .{ .band = 93, .scs = 0, .pattern = 0 },
    .{ .band = 94, .scs = 0, .pattern = 0 },
    .{ .band = 96, .scs = 1, .pattern = 2 },
    .{ .band = 100, .scs = 0, .pattern = 0 },
    .{ .band = 101, .scs = 0, .pattern = 0 },
    .{ .band = 101, .scs = 1, .pattern = 2 },
    .{ .band = 102, .scs = 1, .pattern = 2 },
    .{ .band = 104, .scs = 1, .pattern = 2 },
    .{ .band = 255, .scs = 0, .pattern = 0 },
    .{ .band = 255, .scs = 1, .pattern = 1 },
    .{ .band = 256, .scs = 0, .pattern = 0 },
    .{ .band = 256, .scs = 1, .pattern = 1 },
    .{ .band = 257, .scs = 3, .pattern = 3 },
    .{ .band = 257, .scs = 4, .pattern = 4 },
    .{ .band = 258, .scs = 3, .pattern = 3 },
    .{ .band = 258, .scs = 4, .pattern = 4 },
    .{ .band = 259, .scs = 3, .pattern = 3 },
    .{ .band = 259, .scs = 4, .pattern = 4 },
    .{ .band = 260, .scs = 3, .pattern = 3 },
    .{ .band = 260, .scs = 4, .pattern = 4 },
    .{ .band = 261, .scs = 3, .pattern = 3 },
    .{ .band = 261, .scs = 4, .pattern = 4 },
    .{ .band = 262, .scs = 3, .pattern = 3 },
    .{ .band = 262, .scs = 4, .pattern = 4 },
};
const BwFr1 = struct { bw: u16, n15: u32, n30: u32, n60: u32 };
const bw_fr1 = [_]BwFr1{
    .{ .bw = 5, .n15 = 25, .n30 = 11, .n60 = 0 },
    .{ .bw = 10, .n15 = 52, .n30 = 24, .n60 = 11 },
    .{ .bw = 15, .n15 = 79, .n30 = 38, .n60 = 18 },
    .{ .bw = 20, .n15 = 106, .n30 = 51, .n60 = 24 },
    .{ .bw = 25, .n15 = 133, .n30 = 65, .n60 = 31 },
    .{ .bw = 30, .n15 = 160, .n30 = 78, .n60 = 38 },
    .{ .bw = 35, .n15 = 188, .n30 = 92, .n60 = 44 },
    .{ .bw = 40, .n15 = 216, .n30 = 106, .n60 = 51 },
    .{ .bw = 45, .n15 = 242, .n30 = 119, .n60 = 58 },
    .{ .bw = 50, .n15 = 270, .n30 = 133, .n60 = 65 },
    .{ .bw = 60, .n15 = 0, .n30 = 162, .n60 = 79 },
    .{ .bw = 70, .n15 = 0, .n30 = 189, .n60 = 93 },
    .{ .bw = 80, .n15 = 0, .n30 = 217, .n60 = 107 },
    .{ .bw = 90, .n15 = 0, .n30 = 245, .n60 = 121 },
    .{ .bw = 100, .n15 = 0, .n30 = 273, .n60 = 135 },
};
const BwFr2 = struct { bw: u16, n60: u32, n120: u32 };
const bw_fr2 = [_]BwFr2{
    .{ .bw = 50, .n60 = 66, .n120 = 32 },
    .{ .bw = 100, .n60 = 132, .n120 = 66 },
    .{ .bw = 200, .n60 = 264, .n120 = 132 },
    .{ .bw = 400, .n60 = 0, .n120 = 264 },
};

pub export fn srsran_ran_zig_band_duplex(band: c_uint) callconv(.c) c_int {
    for (band_duplex_table) |b| if (b.band == band) return b.duplex;
    return 4;
}

pub export fn srsran_ran_zig_band_freq_range(band: c_uint) callconv(.c) c_int {
    if (band == 0) return 0;
    return if (band <= 104 or band == 255 or band == 256) 0 else 1;
}

pub export fn srsran_ran_zig_band_is_paired(band: c_uint) callconv(.c) c_int {
    return if (srsran_ran_zig_band_duplex(band) == 0) 1 else 0;
}

pub export fn srsran_ran_zig_band_ssb_pattern(band: c_uint, scs: c_uint) callconv(.c) c_int {
    for (band_ssb_table) |b| {
        if (b.band > band) return 5;
        if (b.band == band and b.scs == scs) return b.pattern;
    }
    return 5;
}

pub export fn srsran_ran_zig_band_ssb_l_max(band: c_uint, scs: c_uint, arfcn: c_uint) callconv(.c) u32 {
    const pattern = srsran_ran_zig_band_ssb_pattern(band, scs);
    switch (pattern) {
        0, 2 => {
            const cutoff: u32 = if (srsran_ran_zig_band_is_paired(band) != 0) 600000 else 376000;
            return if (arfcn <= cutoff) 4 else 8;
        },
        1 => return 8,
        3, 4 => return 64,
        else => return 0,
    }
}

pub export fn srsran_ran_zig_band_arfcn_to_freq(arfcn: c_uint) callconv(.c) f64 {
    if (arfcn <= 599999) return 5.0 * @as(f64, @floatFromInt(arfcn)) * 1e3;
    if (arfcn <= 2016666) return 3000.0 * 1e6 + 15.0 * @as(f64, @floatFromInt(arfcn - 600000)) * 1e3;
    if (arfcn <= 3279165) return 24250.08 * 1e6 + 60.0 * @as(f64, @floatFromInt(arfcn - 2016667)) * 1e3;
    return 0;
}

pub export fn srsran_ran_zig_band_freq_to_arfcn(freq_hz: f64) callconv(.c) c_uint {
    if (freq_hz < 0) return 0;
    if (freq_hz <= 3000.0e6) {
        const v = (freq_hz / 1e3) / 5.0;
        if (v < 0) return 0;
        return @intFromFloat(v);
    }
    if (freq_hz <= 24250.0e6) {
        const v = ((freq_hz - 3000.0e6) / 1e3 / 15.0) + 600000.0;
        if (v < 0) return 0;
        return @intFromFloat(v);
    }
    if (freq_hz <= 100000.0e6) {
        const v = ((freq_hz - 24250.08e6) / 1e3 / 60.0) + 2016667.0;
        if (v < 0) return 0;
        return @intFromFloat(v);
    }
    return 0;
}

pub export fn srsran_ran_zig_band_abs_point_a(f_ref_hz: f64, nof_rbs: c_uint, scs: c_uint, offset_to_carrier: c_uint) callconv(.c) f64 {
    const delta = nof_rbs * 6 + offset_to_carrier * 12;
    return f_ref_hz - @as(f64, @floatFromInt(delta * scsKhz(scs) * 1000));
}

pub export fn srsran_ran_zig_band_f_ref_from_point_a(abs_point_a: f64, nof_rbs: c_uint, scs: c_uint, offset_to_carrier: c_uint) callconv(.c) f64 {
    const delta = nof_rbs * 6 + offset_to_carrier * 12;
    return abs_point_a + @as(f64, @floatFromInt(delta * scsKhz(scs) * 1000));
}

pub export fn srsran_ran_zig_band_n_rbs_from_bw(bw_mhz: c_uint, scs: c_uint, freq_range: c_uint) callconv(.c) c_uint {
    if (freq_range == 1) {
        if (scs < 2 or scs > 3) return 0;
        for (bw_fr2) |row| if (row.bw == bw_mhz) return if (scs == 2) row.n60 else row.n120;
        return 0;
    }
    if (scs > 2) return 0;
    for (bw_fr1) |row| {
        if (row.bw == bw_mhz) return switch (scs) {
            0 => row.n15,
            1 => row.n30,
            else => row.n60,
        };
    }
    return 0;
}

pub export fn srsran_ran_zig_band_from_dl_arfcn(arfcn: c_uint) callconv(.c) c_uint {
    if (arfcn == 155608) return 28;
    for (band_rasters) |b| {
        if (b.dl_step != 0 and arfcn >= b.dl_first and arfcn <= b.dl_last and ((arfcn - b.dl_first) % b.dl_step) == 0) return b.band;
    }
    return 0;
}

pub export fn srsran_ran_zig_band_ul_arfcn_from_dl(dl_arfcn: c_uint, band_in: c_uint) callconv(.c) c_uint {
    const band = if (band_in != 0) band_in else srsran_ran_zig_band_from_dl_arfcn(dl_arfcn);
    if (srsran_ran_zig_band_duplex(band) == 1) return dl_arfcn;
    if (band == 28 and dl_arfcn == 155608) return 144608;
    for (band_rasters) |b| {
        if (b.band == band) {
            if (b.dl_step == 0) return 0;
            const offset = (dl_arfcn - b.dl_first) / b.dl_step;
            const candidate = b.ul_first + offset * b.ul_step;
            return if (candidate >= b.ul_first and candidate <= b.ul_last) candidate else 0;
        }
    }
    return 0;
}

pub export fn srsran_ran_zig_band_for_shared_spectrum(band: c_uint) callconv(.c) c_int {
    return if (band == 46 or band == 96 or band == 102) 1 else 0;
}

pub export fn srsran_ran_zig_band_40mhz_min_bw(band: c_uint) callconv(.c) c_int {
    return if (band == 79 or band == 104) 1 else 0;
}

pub export fn srsran_ran_zig_band_is_ntn(band: c_uint) callconv(.c) c_int {
    return if (band == 254 or band == 255 or band == 256) 1 else 0;
}

fn putBits(out: [*]u8, pos: *usize, value: u32, width: u32) void {
    var j: u32 = 0;
    while (j < width) : (j += 1) {
        const bit: u8 = @intCast((value >> @as(u5, @intCast(width - 1 - j))) & 1);
        const abs_pos = pos.* + j;
        const byte_idx = abs_pos / 8;
        const bit_idx: u3 = @intCast(7 - (abs_pos % 8));
        if (bit != 0) {
            out[byte_idx] |= @as(u8, 1) << bit_idx;
        } else {
            out[byte_idx] &= ~(@as(u8, 1) << bit_idx);
        }
    }
    pos.* += width;
}

fn clearOut(out: [*]u8) void {
    for (0..32) |i| out[i] = 0;
}

pub export fn srsran_ran_zig_log2_ceil(value: c_uint) callconv(.c) c_uint {
    if (value <= 1) return 0;
    var x: u32 = value - 1;
    var bits: u32 = 0;
    while (x != 0) : (x >>= 1) bits += 1;
    return bits;
}

pub export fn srsran_ran_zig_dci_rar_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    frequency_hopping_flag: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    modulation_coding_scheme: c_uint,
    tpc: c_uint,
    csi_request: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, frequency_hopping_flag, 1);
    putBits(o, &pos, frequency_resource, 14);
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, modulation_coding_scheme, 4);
    putBits(o, &pos, tpc, 3);
    putBits(o, &pos, csi_request, 1);
    if (out_bits) |p| p.* = pos;
}

fn dciFreqBits(N_rb: u32) u32 {
    return srsran_ran_zig_log2_ceil((N_rb * (N_rb + 1)) / 2);
}

pub export fn srsran_ran_zig_dci_1_0_si_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    N_rb_dl_bwp: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    redundancy_version: c_uint,
    system_information_indicator: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, frequency_resource, dciFreqBits(N_rb_dl_bwp));
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, system_information_indicator, 1);
    putBits(o, &pos, 0, 15);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_1_0_ra_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    N_rb_dl_bwp: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    tb_scaling: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, frequency_resource, dciFreqBits(N_rb_dl_bwp));
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, tb_scaling, 2);
    putBits(o, &pos, 0, 16);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_1_0_tc_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    N_rb_dl_bwp: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    new_data_indicator: c_uint,
    redundancy_version: c_uint,
    harq_process_number: c_uint,
    tpc_command: c_uint,
    pucch_resource_indicator: c_uint,
    pdsch_harq_fb_timing_indicator: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, 1, 1);
    putBits(o, &pos, frequency_resource, dciFreqBits(N_rb_dl_bwp));
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, new_data_indicator, 1);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, harq_process_number, 4);
    putBits(o, &pos, 0, 2);
    putBits(o, &pos, tpc_command, 2);
    putBits(o, &pos, pucch_resource_indicator, 3);
    putBits(o, &pos, pdsch_harq_fb_timing_indicator, 3);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_1_0_c_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    frequency_resource_bits: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    new_data_indicator: c_uint,
    redundancy_version: c_uint,
    harq_process_number: c_uint,
    dl_assignment_index: c_uint,
    tpc_command: c_uint,
    pucch_resource_indicator: c_uint,
    pdsch_harq_fb_timing_indicator: c_uint,
    padding_bits: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, 1, 1);
    putBits(o, &pos, frequency_resource, frequency_resource_bits);
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, new_data_indicator, 1);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, harq_process_number, 4);
    putBits(o, &pos, dl_assignment_index, 2);
    putBits(o, &pos, tpc_command, 2);
    putBits(o, &pos, pucch_resource_indicator, 3);
    putBits(o, &pos, pdsch_harq_fb_timing_indicator, 3);
    putBits(o, &pos, 0, padding_bits);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_1_0_p_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    N_rb_dl_bwp: c_uint,
    short_messages_indicator: c_uint,
    short_messages: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    tb_scaling: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    const fi = short_messages_indicator;
    putBits(o, &pos, fi, 2);
    if (fi == 1) {
        putBits(o, &pos, 0, 8);
    } else {
        putBits(o, &pos, short_messages, 8);
    }
    if (fi == 2) {
        putBits(o, &pos, 0, dciFreqBits(N_rb_dl_bwp) + 12);
    } else {
        putBits(o, &pos, frequency_resource, dciFreqBits(N_rb_dl_bwp));
        putBits(o, &pos, time_resource, 4);
        putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
        putBits(o, &pos, modulation_coding_scheme, 5);
        putBits(o, &pos, tb_scaling, 2);
    }
    putBits(o, &pos, 0, 6);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_0_0_c_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    frequency_resource_bits: c_uint,
    N_ul_hop: c_uint,
    hopping_offset: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    frequency_hopping_flag: c_uint,
    modulation_coding_scheme: c_uint,
    new_data_indicator: c_uint,
    redundancy_version: c_uint,
    harq_process_number: c_uint,
    tpc_command: c_uint,
    has_ul_sul: c_int,
    ul_sul_indicator: c_uint,
    padding_incl_ul_sul: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    var freq_bits = frequency_resource_bits;
    putBits(o, &pos, 0, 1);
    if (frequency_hopping_flag != 0) {
        putBits(o, &pos, hopping_offset, N_ul_hop);
        freq_bits -= N_ul_hop;
    }
    putBits(o, &pos, frequency_resource, freq_bits);
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, frequency_hopping_flag, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, new_data_indicator, 1);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, harq_process_number, 4);
    putBits(o, &pos, tpc_command, 2);
    if (padding_incl_ul_sul > 0) {
        if (has_ul_sul != 0) {
            putBits(o, &pos, 0, padding_incl_ul_sul - 1);
            putBits(o, &pos, ul_sul_indicator, 1);
        } else {
            putBits(o, &pos, 0, padding_incl_ul_sul);
        }
    }
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_0_0_tc_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    frequency_resource_bits: c_uint,
    N_ul_hop: c_uint,
    hopping_offset: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    frequency_hopping_flag: c_uint,
    modulation_coding_scheme: c_uint,
    redundancy_version: c_uint,
    tpc_command: c_uint,
    padding_incl_ul_sul: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, 0, 1);
    var freq_payload = frequency_resource;
    if (frequency_hopping_flag != 0) {
        const lsb = frequency_resource_bits - N_ul_hop;
        const mask = (@as(u32, 1) << @as(u5, @intCast(lsb))) - 1;
        freq_payload = (frequency_resource & mask) + (hopping_offset << @as(u5, @intCast(lsb)));
    }
    putBits(o, &pos, freq_payload, frequency_resource_bits);
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, frequency_hopping_flag, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, 0, 1);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, 0, 4);
    putBits(o, &pos, tpc_command, 2);
    if (padding_incl_ul_sul > 0) putBits(o, &pos, 0, padding_incl_ul_sul);
    if (out_bits) |p| p.* = pos;
}

pub const DciField = extern struct { value: u32, width: u32, present: u32 };
comptime {
    if (@sizeOf(DciField) != 12) @compileError("unexpected DciField size");
}
pub export fn srsran_ran_zig_dci_pack_fields(
    fields_in: ?[*]const DciField,
    count: usize,
    out: ?[*]u8,
    out_bits: ?*usize,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    const fields = fields_in orelse return;
    var pos: usize = 0;
    for (0..count) |i| {
        if (fields[i].present != 0 and fields[i].width != 0) {
            putBits(o, &pos, fields[i].value, fields[i].width);
        }
    }
    if (out_bits) |p| p.* = pos;
}

fn containsArfcn(arr: []const u32, arfcn: u32) bool {
    for (arr) |x| if (x == arfcn) return true;
    return false;
}
const n46_bw10 = [_]u32{ 782000, 788668 };
const n46_bw20 = [_]u32{ 744000, 745332, 746668, 748000, 749332, 750668, 752000, 753332, 754668, 756000, 765332, 766668, 768000, 769332, 770668, 772000, 773332, 774668, 776000, 777332, 778668, 780000, 781332, 783000, 784332, 785668, 787000, 788332, 789668, 791000, 792332, 793668 };
const n46_bw40 = [_]u32{ 744668, 746000, 748668, 751332, 754000, 755332, 766000, 767332, 770000, 772668, 775332, 778000, 780668, 783668, 786332, 787668, 790332, 793000 };
const n46_bw60 = [_]u32{ 745332, 746668, 748000, 752000, 753332, 754668, 766668, 768000, 769332, 773332, 774668, 778668, 780000, 784332, 785668, 791000, 792332 };
const n46_bw80 = [_]u32{ 746000, 747332, 752668, 754000, 767332, 768668, 774000, 779332, 785000, 791668 };
const n46_bw100 = [_]u32{ 746668, 753332, 768000, 791000 };
const n96_bw20 = [_]u32{ 797000, 798332, 799668, 801000, 802332, 803668, 805000, 806332, 807668, 809000, 810332, 811668, 813000, 814332, 815668, 817000, 818332, 819668, 821000, 822332, 823668, 825000, 826332, 827668, 829000, 830332, 831668, 833000, 834332, 835668, 837000, 838332, 839668, 841000, 842332, 843668, 845000, 846332, 847668, 849000, 850332, 851668, 853000, 854332, 855668, 857000, 858332, 859668, 861000, 862332, 863668, 865000, 866332, 867668, 869000, 870332, 871668, 873000, 874332 };
const n96_bw40 = [_]u32{ 797668, 800332, 803000, 805668, 808332, 811000, 813668, 816332, 819000, 821668, 824332, 827000, 829668, 832332, 835000, 837668, 840332, 843000, 845668, 848332, 851000, 853668, 856332, 859000, 861668, 864332, 867000, 869668, 872332 };
const n96_bw60 = [_]u32{ 798332, 799668, 803668, 805000, 809000, 810332, 814332, 815668, 819668, 821000, 825000, 826332, 830332, 831668, 835668, 837000, 841000, 842332, 846332, 847668, 851668, 853000, 857000, 858332, 862332, 863668, 867668, 869000, 873000 };
const n96_bw80 = [_]u32{ 799000, 804332, 809668, 815000, 820332, 825668, 831000, 836332, 841668, 847000, 852332, 857668, 863000, 868332 };
const n96_bw100 = [_]u32{ 799668, 803668, 810332, 814332, 821000, 825000, 831668, 835668, 842332, 846332, 853000, 857000, 863668, 867668, 869000, 870332, 871668 };
const n102_bw20 = [_]u32{ 797000, 798332, 799668, 801000, 802332, 803668, 805000, 806332, 807668, 809000, 810332, 811668, 813000, 814332, 815668, 817000, 818332, 819668, 821000, 822332, 823668, 825000, 826332, 827668 };
const n102_bw40 = [_]u32{ 797668, 800332, 803000, 805668, 808332, 811000, 813668, 816332, 819000, 821668, 824332, 827000 };
const n102_bw60 = [_]u32{ 798332, 799668, 803668, 805000, 809000, 810332, 814332, 815668, 819668, 821000, 825000, 826332 };
const n102_bw80 = [_]u32{ 799000, 804332, 809668, 815000, 820332, 825668 };
const n102_bw100 = [_]u32{ 799668, 803668, 810332, 814332, 821000, 825000 };

pub export fn srsran_ran_zig_band_validate_n28(arfcn: c_uint, bw_mhz: c_uint, is_dl: c_int, first: ?*c_uint, last: ?*c_uint, step: ?*c_uint) callconv(.c) c_int {
    var b: ?BandRaster = null;
    for (band_rasters) |r| if (r.band == 28) {
        b = r;
        break;
    };
    const r = b orelse return 1;
    const f = if (is_dl != 0) r.dl_first else r.ul_first;
    const l = if (is_dl != 0) r.dl_last else r.ul_last;
    const st = if (is_dl != 0) r.dl_step else r.ul_step;
    if (first) |p| p.* = f;
    if (last) |p| p.* = l;
    if (step) |p| p.* = st;
    if (arfcn >= f and arfcn <= l and ((arfcn - f) % st) == 0) return 0;
    if (bw_mhz == 40) {
        const extra: u32 = if (is_dl != 0) 155608 else 144608;
        if (arfcn == extra) return 0;
    }
    return 1;
}

fn checkBwTable(arfcn: u32, bw_mhz: u32, list20: []const u32, list40: []const u32, list60: []const u32, list80: []const u32, list100: []const u32) c_int {
    const arr: ?[]const u32 = switch (bw_mhz) {
        20 => list20,
        40 => list40,
        60 => list60,
        80 => list80,
        100 => list100,
        else => null,
    };
    const a = arr orelse return 2;
    return if (containsArfcn(a, arfcn)) 0 else 1;
}

pub export fn srsran_ran_zig_band_validate_n46(arfcn: c_uint, bw_mhz: c_uint) callconv(.c) c_int {
    if (bw_mhz == 10) return if (containsArfcn(&n46_bw10, arfcn)) 0 else 1;
    return checkBwTable(arfcn, bw_mhz, &n46_bw20, &n46_bw40, &n46_bw60, &n46_bw80, &n46_bw100);
}

pub export fn srsran_ran_zig_band_validate_n96(arfcn: c_uint, bw_mhz: c_uint) callconv(.c) c_int {
    return checkBwTable(arfcn, bw_mhz, &n96_bw20, &n96_bw40, &n96_bw60, &n96_bw80, &n96_bw100);
}
pub export fn srsran_ran_zig_band_validate_n102(arfcn: c_uint, bw_mhz: c_uint) callconv(.c) c_int {
    var r: ?BandRaster = null;
    for (band_rasters) |x| if (x.band == 102) {
        r = x;
        break;
    };
    const rr = r orelse return 3;
    if (arfcn < rr.dl_first or arfcn > rr.dl_last) return 3;
    return checkBwTable(arfcn, bw_mhz, &n102_bw20, &n102_bw40, &n102_bw60, &n102_bw80, &n102_bw100);
}
pub export fn srsran_ran_zig_band_validate_n90(arfcn: c_uint, scs: c_uint) callconv(.c) c_int {
    for (band_rasters) |r| {
        if (r.band == 90 and r.delta == 4) { // kHz100
            if (arfcn >= r.dl_first and arfcn <= r.dl_last and ((arfcn - r.dl_first) % r.dl_step) == 0) return 0;
        }
    }
    const target_delta: u8 = if (scs == 0) 1 else 2; // kHz15 or kHz30
    for (band_rasters) |r| {
        if (r.band == 90 and r.delta == target_delta) {
            if (arfcn >= r.dl_first and arfcn <= r.dl_last and ((arfcn - r.dl_first) % r.dl_step) == 0) return 0;
        }
    }
    return 1;
}

pub const DciSizeConfig = extern struct {
    dci_0_0_and_1_0_ue_ss: u32,
    dci_0_1_and_1_1_ue_ss: u32,
    dl_bwp_initial_bw: u32,
    dl_bwp_active_bw: u32,
    ul_bwp_initial_bw: u32,
    ul_bwp_active_bw: u32,
    coreset0_bw: u32,
    sul_configured: u32,
    cross_carrier_configured: u32,
    pdsch_harq_ack_dynamic: u32,
    dl_harq_process_number_field_size: u32,
    ul_harq_process_number_field_size: u32,
    nof_ul_bwp_rrc: u32,
    nof_ul_time_domain_res: u32,
    report_trigger_size: u32,
    frequency_hopping_configured: u32,
    pusch_tx_scheme_present: u32,
    pusch_tx_scheme_kind: u32,
    pusch_codebook_max_rank: u32,
    pusch_codebook_subset: u32,
    transform_precoding_enabled: u32,
    dynamic_beta_offsets: u32,
    dynamic_dual_harq_ack_cb_present: u32,
    dynamic_dual_harq_ack_cb: u32,
    pusch_res_allocation_type: u32,
    nof_ul_rb_groups_present: u32,
    nof_ul_rb_groups: u32,
    nof_srs_ports_present: u32,
    nof_srs_ports: u32,
    nof_srs_resources: u32,
    pusch_dmrs_A_type_present: u32,
    pusch_dmrs_A_type: u32,
    pusch_dmrs_A_max_len_present: u32,
    pusch_dmrs_A_max_len: u32,
    pusch_dmrs_B_type_present: u32,
    pusch_dmrs_B_type: u32,
    pusch_dmrs_B_max_len_present: u32,
    pusch_dmrs_B_max_len: u32,
    max_cbg_tb_pusch_present: u32,
    max_cbg_tb_pusch: u32,
    nof_dl_bwp_rrc: u32,
    nof_dl_time_domain_res: u32,
    nof_aperiodic_zp_csi: u32,
    nof_pdsch_ack_timings: u32,
    dynamic_prb_bundling: u32,
    rm_pattern_group1: u32,
    rm_pattern_group2: u32,
    pdsch_two_codewords: u32,
    multiple_scells: u32,
    pdsch_tci: u32,
    cbg_flush_indicator: u32,
    pdsch_res_allocation_type: u32,
    nof_dl_rb_groups_present: u32,
    nof_dl_rb_groups: u32,
    interleaved_vrb_prb_mapping_present: u32,
    interleaved_vrb_prb_mapping: u32,
    pdsch_dmrs_A_type_present: u32,
    pdsch_dmrs_A_type: u32,
    pdsch_dmrs_A_max_len_present: u32,
    pdsch_dmrs_A_max_len: u32,
    pdsch_dmrs_B_type_present: u32,
    pdsch_dmrs_B_type: u32,
    pdsch_dmrs_B_max_len_present: u32,
    pdsch_dmrs_B_max_len: u32,
    max_cbg_tb_pdsch_present: u32,
    max_cbg_tb_pdsch: u32,
};
comptime {
    if (@sizeOf(DciSizeConfig) != 264) @compileError("unexpected DciSizeConfig size");
}

pub const Dci00Size = extern struct { total: u32, frequency_resource: u32, padding_incl_ul_sul: u32 };
pub const Dci10Size = extern struct { total: u32, frequency_resource: u32, padding: u32 };
pub const Dci01Size = extern struct {
    total: u32,
    carrier_indicator: u32,
    ul_sul_indicator: u32,
    bwp_indicator: u32,
    frequency_resource: u32,
    time_resource: u32,
    harq_process_number: u32,
    freq_hopping_flag: u32,
    first_dl_assignment_idx: u32,
    second_dl_assignment_idx: u32,
    srs_resource_indicator: u32,
    precoding_info_nof_layers: u32,
    antenna_ports: u32,
    srs_request: u32,
    csi_request: u32,
    cbg_transmission_info: u32,
    ptrs_dmrs_association: u32,
    beta_offset_indicator: u32,
    dmrs_seq_initialization: u32,
    padding: u32,
};
pub const Dci11Size = extern struct {
    total: u32,
    carrier_indicator: u32,
    bwp_indicator: u32,
    harq_process_number: u32,
    frequency_resource: u32,
    time_resource: u32,
    vrb_prb_mapping: u32,
    prb_bundling_size_indicator: u32,
    rate_matching_indicator: u32,
    zp_csi_rs_trigger: u32,
    tb2_modulation_coding_scheme: u32,
    tb2_new_data_indicator: u32,
    tb2_redundancy_version: u32,
    downlink_assignment_index: u32,
    pdsch_harq_fb_timing_indicator: u32,
    antenna_ports: u32,
    tx_config_indication: u32,
    srs_request: u32,
    cbg_transmission_info: u32,
    cbg_flushing_info: u32,
    padding: u32,
};
pub const DciSizes = extern struct {
    format0_0_common_size: Dci00Size,
    format1_0_common_size: Dci10Size,
    has_format0_0_ue_size: u32,
    has_format1_0_ue_size: u32,
    has_format0_1_ue_size: u32,
    has_format1_1_ue_size: u32,
    format0_0_ue_size: Dci00Size,
    format1_0_ue_size: Dci10Size,
    format0_1_ue_size: Dci01Size,
    format1_1_ue_size: Dci11Size,
};
comptime {
    if (@sizeOf(Dci00Size) != 12) @compileError("unexpected Dci00Size size");
    if (@sizeOf(Dci10Size) != 12) @compileError("unexpected Dci10Size size");
    if (@sizeOf(Dci01Size) != 80) @compileError("unexpected Dci01Size size");
    if (@sizeOf(Dci11Size) != 84) @compileError("unexpected Dci11Size size");
    if (@sizeOf(DciSizes) != 228) @compileError("unexpected DciSizes size");
}

fn dciF00Bits(n_rb_ul_bwp: u32) Dci00Size {
    const freq = dciFreqBits(n_rb_ul_bwp);
    return .{ .total = 20 + freq, .frequency_resource = freq, .padding_incl_ul_sul = 0 };
}

fn dciF10Bits(n_rb_dl_bwp: u32) Dci10Size {
    const freq = dciFreqBits(n_rb_dl_bwp);
    return .{ .total = 28 + freq, .frequency_resource = freq, .padding = 0 };
}

fn bwpIndicatorSize(nof_bwp_rrc: u32) error{InvalidBwpIndicator}!u32 {
    if (nof_bwp_rrc == 0) return 0;
    var n_bwp = nof_bwp_rrc;
    if (n_bwp <= 3) n_bwp += 1;
    const size = srsran_ran_zig_log2_ceil(n_bwp);
    if (size > 2) return error.InvalidBwpIndicator;
    return size;
}

fn freqResourceAssignmentSize(
    res_allocation_type: u32,
    nof_rb_groups_present: u32,
    nof_rb_groups: u32,
    nof_prb_bwp: u32,
) u32 {
    const type1 = dciFreqBits(nof_prb_bwp);
    const rbg: u32 = if (nof_rb_groups_present != 0) nof_rb_groups else 0;
    return switch (res_allocation_type) {
        0 => rbg,
        1 => type1,
        2 => 1 + @max(rbg, type1),
        else => 0,
    };
}

fn ulPrecodingInfoSize4Port(subset: u32) u32 {
    return switch (subset) {
        0 => 6,
        1 => 5,
        else => 4,
    };
}

fn ulPrecodingInfoSize4PortMaxRank1(subset: u32) u32 {
    return switch (subset) {
        0 => 5,
        1 => 4,
        else => 2,
    };
}

fn ulPrecodingInfoSize2Port(subset: u32) error{InvalidCodebookSubset}!u32 {
    if (subset == 1) return error.InvalidCodebookSubset;
    return if (subset == 0) 4 else 2;
}

fn ulPrecodingInfoSize2PortMaxRank1(subset: u32) error{InvalidCodebookSubset}!u32 {
    if (subset == 1) return error.InvalidCodebookSubset;
    return if (subset == 0) 3 else 1;
}

fn ulPrecodingInfoSize(
    present: u32,
    kind: u32,
    max_rank: u32,
    subset: u32,
    nof_antenna_ports: u32,
) error{InvalidCodebookSubset}!u32 {
    if (present == 0) return 0;
    if (kind != 0) return 0; // Non-codebook transmission.
    if (nof_antenna_ports == 1) return 0;
    if (nof_antenna_ports == 4 and max_rank == 1) return ulPrecodingInfoSize4PortMaxRank1(subset);
    if (nof_antenna_ports == 4) return ulPrecodingInfoSize4Port(subset);
    if (nof_antenna_ports == 2 and max_rank == 1) return ulPrecodingInfoSize2PortMaxRank1(subset);
    return ulPrecodingInfoSize2Port(subset);
}

fn ulDmrsPortsSize(dmrs_type: u32, dmrs_len: u32, transform_precoding: bool) error{InvalidUlDmrs}!u32 {
    if (transform_precoding and dmrs_type == 1 and dmrs_len == 1) return 2;
    if (transform_precoding and dmrs_type == 1 and dmrs_len == 2) return 4;
    if (!transform_precoding and dmrs_type == 1 and dmrs_len == 1) return 3;
    if (!transform_precoding and dmrs_type == 1 and dmrs_len == 2) return 4;
    if (!transform_precoding and dmrs_type == 2 and dmrs_len == 1) return 4;
    if (!transform_precoding and dmrs_type == 2 and dmrs_len == 2) return 5;
    return error.InvalidUlDmrs;
}

fn dlDmrsPortsSize(dmrs_type: u32, dmrs_len: u32) u32 {
    var ports_size: u32 = 4;
    if (dmrs_type == 2) ports_size += 1;
    if (dmrs_len == 2) ports_size += 1;
    return ports_size;
}

fn ulPortsSize(cfg: DciSizeConfig) error{InvalidUlDmrs}!u32 {
    const transform = cfg.transform_precoding_enabled != 0;
    const a_configured = cfg.pusch_dmrs_A_type_present != 0 and cfg.pusch_dmrs_A_max_len_present != 0;
    const b_configured = cfg.pusch_dmrs_B_type_present != 0 and cfg.pusch_dmrs_B_max_len_present != 0;
    const a_size: u32 = if (a_configured)
        try ulDmrsPortsSize(cfg.pusch_dmrs_A_type, cfg.pusch_dmrs_A_max_len, transform)
    else
        0;
    const b_size: u32 = if (b_configured)
        try ulDmrsPortsSize(cfg.pusch_dmrs_B_type, cfg.pusch_dmrs_B_max_len, transform)
    else
        0;
    return @max(a_size, b_size);
}

fn dlPortsSize(cfg: DciSizeConfig) u32 {
    const a_configured = cfg.pdsch_dmrs_A_type_present != 0 and cfg.pdsch_dmrs_A_max_len_present != 0;
    const b_configured = cfg.pdsch_dmrs_B_type_present != 0 and cfg.pdsch_dmrs_B_max_len_present != 0;
    const a_size: u32 = if (a_configured) dlDmrsPortsSize(cfg.pdsch_dmrs_A_type, cfg.pdsch_dmrs_A_max_len) else 0;
    const b_size: u32 = if (b_configured) dlDmrsPortsSize(cfg.pdsch_dmrs_B_type, cfg.pdsch_dmrs_B_max_len) else 0;
    return @max(a_size, b_size);
}

fn srsResourceIndicatorSize(cfg: DciSizeConfig) u32 {
    if (cfg.pusch_tx_scheme_present == 0) return 0;
    if (cfg.pusch_tx_scheme_kind != 0) {
        return switch (cfg.nof_srs_resources) {
            1 => 0,
            2 => 1,
            else => 2,
        };
    }
    return srsran_ran_zig_log2_ceil(cfg.nof_srs_resources);
}

fn dciF01Bits(cfg: DciSizeConfig) error{ InvalidBwpIndicator, InvalidCodebookSubset, InvalidUlDmrs }!Dci01Size {
    var s = std.mem.zeroes(Dci01Size);
    s.total = 1;
    s.carrier_indicator = if (cfg.cross_carrier_configured != 0) 3 else 0;
    s.total += s.carrier_indicator;
    s.ul_sul_indicator = if (cfg.sul_configured != 0) 1 else 0;
    s.total += s.ul_sul_indicator;
    s.bwp_indicator = try bwpIndicatorSize(cfg.nof_ul_bwp_rrc);
    s.total += s.bwp_indicator;
    s.frequency_resource = freqResourceAssignmentSize(
        cfg.pusch_res_allocation_type,
        cfg.nof_ul_rb_groups_present,
        cfg.nof_ul_rb_groups,
        cfg.ul_bwp_active_bw,
    );
    s.total += s.frequency_resource;
    s.time_resource = srsran_ran_zig_log2_ceil(cfg.nof_ul_time_domain_res);
    s.total += s.time_resource;
    s.freq_hopping_flag = if (cfg.pusch_res_allocation_type != 0 and cfg.frequency_hopping_configured != 0) 1 else 0;
    s.total += s.freq_hopping_flag;
    s.total += 5;
    s.total += 1;
    s.total += 2;
    s.harq_process_number = cfg.ul_harq_process_number_field_size;
    s.total += s.harq_process_number;
    s.first_dl_assignment_idx = if (cfg.pdsch_harq_ack_dynamic != 0) 2 else 1;
    s.total += s.first_dl_assignment_idx;
    s.second_dl_assignment_idx = if (cfg.pdsch_harq_ack_dynamic != 0 and
        cfg.dynamic_dual_harq_ack_cb_present != 0 and cfg.dynamic_dual_harq_ack_cb != 0) 2 else 0;
    s.total += s.second_dl_assignment_idx;
    s.total += 2;
    s.srs_resource_indicator = srsResourceIndicatorSize(cfg);
    s.total += s.srs_resource_indicator;
    if (cfg.nof_srs_ports_present != 0 and cfg.pusch_tx_scheme_present != 0) {
        s.precoding_info_nof_layers = try ulPrecodingInfoSize(
            cfg.pusch_tx_scheme_present,
            cfg.pusch_tx_scheme_kind,
            cfg.pusch_codebook_max_rank,
            cfg.pusch_codebook_subset,
            cfg.nof_srs_ports,
        );
        s.total += s.precoding_info_nof_layers;
    }
    s.antenna_ports = try ulPortsSize(cfg);
    s.total += s.antenna_ports;
    s.srs_request = if (cfg.sul_configured != 0) 3 else 2;
    s.total += s.srs_request;
    s.csi_request = cfg.report_trigger_size;
    s.total += s.csi_request;
    if (cfg.max_cbg_tb_pusch_present != 0) {
        s.cbg_transmission_info = cfg.max_cbg_tb_pusch;
        s.total += s.cbg_transmission_info;
    }
    s.beta_offset_indicator = if (cfg.dynamic_beta_offsets != 0) 2 else 0;
    s.total += s.beta_offset_indicator;
    s.dmrs_seq_initialization = if (cfg.transform_precoding_enabled != 0) 0 else 1;
    s.total += s.dmrs_seq_initialization;
    s.total += 1;
    return s;
}

fn dciF11Bits(cfg: DciSizeConfig) error{InvalidBwpIndicator}!Dci11Size {
    var s = std.mem.zeroes(Dci11Size);
    s.total = 1;
    s.carrier_indicator = if (cfg.cross_carrier_configured != 0) 3 else 0;
    s.total += s.carrier_indicator;
    s.bwp_indicator = try bwpIndicatorSize(cfg.nof_dl_bwp_rrc);
    s.total += s.bwp_indicator;
    s.frequency_resource = freqResourceAssignmentSize(
        cfg.pdsch_res_allocation_type,
        cfg.nof_dl_rb_groups_present,
        cfg.nof_dl_rb_groups,
        cfg.dl_bwp_active_bw,
    );
    s.total += s.frequency_resource;
    s.time_resource = srsran_ran_zig_log2_ceil(cfg.nof_dl_time_domain_res);
    s.total += s.time_resource;
    s.vrb_prb_mapping = if (cfg.pdsch_res_allocation_type != 0 and
        cfg.interleaved_vrb_prb_mapping_present != 0 and cfg.interleaved_vrb_prb_mapping != 0) 1 else 0;
    s.total += s.vrb_prb_mapping;
    s.prb_bundling_size_indicator = if (cfg.dynamic_prb_bundling != 0) 1 else 0;
    s.total += s.prb_bundling_size_indicator;
    s.rate_matching_indicator = @as(u32, if (cfg.rm_pattern_group1 != 0) 1 else 0) +
        @as(u32, if (cfg.rm_pattern_group2 != 0) 1 else 0);
    s.total += s.rate_matching_indicator;
    s.zp_csi_rs_trigger = srsran_ran_zig_log2_ceil(cfg.nof_aperiodic_zp_csi + 1);
    s.total += s.zp_csi_rs_trigger;
    s.total += 5;
    s.total += 1;
    s.total += 2;
    if (cfg.pdsch_two_codewords != 0) {
        s.tb2_modulation_coding_scheme = 5;
        s.total += s.tb2_modulation_coding_scheme;
        s.tb2_new_data_indicator = 1;
        s.total += s.tb2_new_data_indicator;
        s.tb2_redundancy_version = 2;
        s.total += s.tb2_redundancy_version;
    }
    s.harq_process_number = cfg.dl_harq_process_number_field_size;
    s.total += s.harq_process_number;
    if (cfg.pdsch_harq_ack_dynamic != 0) {
        s.downlink_assignment_index = if (cfg.multiple_scells != 0) 4 else 2;
        s.total += s.downlink_assignment_index;
    }
    s.total += 2;
    s.total += 3;
    s.pdsch_harq_fb_timing_indicator = srsran_ran_zig_log2_ceil(cfg.nof_pdsch_ack_timings);
    s.total += s.pdsch_harq_fb_timing_indicator;
    s.antenna_ports = dlPortsSize(cfg);
    s.total += s.antenna_ports;
    s.tx_config_indication = if (cfg.pdsch_tci != 0) 3 else 0;
    s.total += s.tx_config_indication;
    s.srs_request = if (cfg.sul_configured != 0) 3 else 2;
    s.total += s.srs_request;
    if (cfg.max_cbg_tb_pdsch_present != 0) {
        s.cbg_transmission_info = cfg.max_cbg_tb_pdsch;
        s.total += s.cbg_transmission_info;
    }
    s.cbg_flushing_info = if (cfg.cbg_flush_indicator != 0) 1 else 0;
    s.total += s.cbg_flushing_info;
    s.total += 1;
    return s;
}

const DciSizeError = error{ InvalidBwpIndicator, InvalidCodebookSubset, InvalidUlDmrs };

fn computeDciSizes(cfg: DciSizeConfig) DciSizeError!DciSizes {
    var final = std.mem.zeroes(DciSizes);

    const f00_common = dciF00Bits(cfg.ul_bwp_initial_bw);
    const f10_common = dciF10Bits(if (cfg.coreset0_bw != 0) cfg.coreset0_bw else cfg.dl_bwp_initial_bw);
    final.format0_0_common_size = f00_common;
    final.format1_0_common_size = f10_common;

    if (final.format0_0_common_size.total < final.format1_0_common_size.total) {
        final.format0_0_common_size.padding_incl_ul_sul =
            final.format1_0_common_size.total - final.format0_0_common_size.total;
        final.format0_0_common_size.total += final.format0_0_common_size.padding_incl_ul_sul;
    } else if (final.format0_0_common_size.total > final.format1_0_common_size.total) {
        const truncated = final.format0_0_common_size.total - final.format1_0_common_size.total;
        final.format0_0_common_size.frequency_resource -|= truncated;
        final.format0_0_common_size.total -|= truncated;
    }

    if (cfg.dci_0_0_and_1_0_ue_ss != 0) {
        final.has_format0_0_ue_size = 1;
        final.has_format1_0_ue_size = 1;
        final.format0_0_ue_size = dciF00Bits(cfg.ul_bwp_active_bw);
        final.format1_0_ue_size = dciF10Bits(cfg.dl_bwp_active_bw);
        if (final.format0_0_ue_size.total < final.format1_0_ue_size.total) {
            final.format0_0_ue_size.padding_incl_ul_sul =
                final.format1_0_ue_size.total - final.format0_0_ue_size.total;
            final.format0_0_ue_size.total += final.format0_0_ue_size.padding_incl_ul_sul;
        } else if (final.format1_0_ue_size.total < final.format0_0_ue_size.total) {
            final.format1_0_ue_size.padding = final.format0_0_ue_size.total - final.format1_0_ue_size.total;
            final.format1_0_ue_size.total += final.format1_0_ue_size.padding;
        }
    }

    if (cfg.dci_0_1_and_1_1_ue_ss != 0) {
        final.has_format0_1_ue_size = 1;
        final.has_format1_1_ue_size = 1;
        final.format0_1_ue_size = try dciF01Bits(cfg);
        final.format1_1_ue_size = try dciF11Bits(cfg);
        if (cfg.dci_0_0_and_1_0_ue_ss != 0 and
            final.format0_1_ue_size.total == final.format0_0_ue_size.total)
        {
            final.format0_1_ue_size.padding = 1;
            final.format0_1_ue_size.total += 1;
        }
        if (cfg.dci_0_0_and_1_0_ue_ss != 0 and
            final.format1_1_ue_size.total == final.format1_0_ue_size.total)
        {
            final.format1_1_ue_size.padding = 1;
            final.format1_1_ue_size.total += 1;
        }
    }

    var unique: [4]u32 = .{ 0, 0, 0, 0 };
    var unique_count: usize = 0;
    const candidates = [_]u32{
        final.format0_0_common_size.total,
        if (cfg.dci_0_0_and_1_0_ue_ss != 0) final.format0_0_ue_size.total else 0,
        if (cfg.dci_0_1_and_1_1_ue_ss != 0) final.format0_1_ue_size.total else 0,
        if (cfg.dci_0_1_and_1_1_ue_ss != 0) final.format1_1_ue_size.total else 0,
    };
    for (candidates, 0..) |candidate, idx| {
        if (idx > 0 and ((idx == 1 and cfg.dci_0_0_and_1_0_ue_ss == 0) or
            (idx >= 2 and cfg.dci_0_1_and_1_1_ue_ss == 0)))
        {
            continue;
        }
        var found = false;
        for (unique[0..unique_count]) |value| {
            if (value == candidate) {
                found = true;
                break;
            }
        }
        if (!found) {
            if (unique_count < unique.len) {
                unique[unique_count] = candidate;
                unique_count += 1;
            }
        }
    }

    if (unique_count > 3) {
        final.format0_0_ue_size = final.format0_0_common_size;
        final.format1_0_ue_size = final.format1_0_common_size;
    }
    return final;
}

pub export fn srsran_ran_zig_get_dci_sizes(
    config_opt: ?*const DciSizeConfig,
    out_opt: ?*DciSizes,
) callconv(.c) c_int {
    const cfg = config_opt orelse return 4;
    const out = out_opt orelse return 4;
    const result = computeDciSizes(cfg.*) catch |err| switch (err) {
        error.InvalidBwpIndicator => return 1,
        error.InvalidCodebookSubset => return 2,
        error.InvalidUlDmrs => return 3,
    };
    out.* = result;
    return 0;
}

fn findBandRaster(band: u32, delta: u8) ?BandRaster {
    for (band_rasters) |r| {
        if (r.band == band and r.delta == delta) return r;
    }
    return null;
}

pub const TddConfig = extern struct {
    p1_period_slots: u32,
    p1_dl_slots: u32,
    p1_dl_symbols: u32,
    p1_ul_slots: u32,
    p1_ul_symbols: u32,
    has_p2: u32,
    p2_period_slots: u32,
    p2_dl_slots: u32,
    p2_dl_symbols: u32,
    p2_ul_slots: u32,
    p2_ul_symbols: u32,
};

fn tddActiveSymbols(cfg: *const TddConfig, slot_index: u32, cp_extended: bool, is_dl: bool) u32 {
    const p2_period: u32 = if (cfg.has_p2 != 0) cfg.p2_period_slots else 0;
    const period_slots: u32 = cfg.p1_period_slots + p2_period;
    if (period_slots == 0) return 0;
    var slot_idx_period: u32 = slot_index % period_slots;

    var pat_period: u32 = cfg.p1_period_slots;
    var dl_slots: u32 = cfg.p1_dl_slots;
    var dl_symbols: u32 = cfg.p1_dl_symbols;
    var ul_slots: u32 = cfg.p1_ul_slots;
    var ul_symbols: u32 = cfg.p1_ul_symbols;

    if (slot_idx_period >= cfg.p1_period_slots) {
        if (cfg.has_p2 == 0) return 0;
        slot_idx_period -= cfg.p1_period_slots;
        pat_period = cfg.p2_period_slots;
        dl_slots = cfg.p2_dl_slots;
        dl_symbols = cfg.p2_dl_symbols;
        ul_slots = cfg.p2_ul_slots;
        ul_symbols = cfg.p2_ul_symbols;
    }

    const symbols_per_slot: u32 = if (cp_extended) 12 else 14;
    if (is_dl) {
        if (slot_idx_period < dl_slots) return symbols_per_slot;
        if (slot_idx_period == dl_slots) return dl_symbols;
        return 0;
    }
    const ul_pattern_start: u32 = pat_period - ul_slots;
    if (slot_idx_period >= ul_pattern_start) return symbols_per_slot;
    if (ul_pattern_start > 0 and slot_idx_period == ul_pattern_start - 1) return ul_symbols;
    return 0;
}

pub export fn srsran_ran_zig_tdd_nof_active_symbols(
    cfg: ?*const TddConfig,
    slot_index: u32,
    cp_extended: u32,
    is_dl: u32,
) callconv(.c) u32 {
    const c = cfg orelse return 0;
    return tddActiveSymbols(c, slot_index, cp_extended != 0, is_dl != 0);
}

pub export fn srsran_ran_zig_tdd_find_next(
    cfg: ?*const TddConfig,
    kind: u32,
    start_slot: u32,
    out_slot: ?*u32,
) callconv(.c) i32 {
    const c = cfg orelse return 0;
    const out = out_slot orelse return 0;
    const p2_period: u32 = if (c.has_p2 != 0) c.p2_period_slots else 0;
    const period: u32 = c.p1_period_slots + p2_period;
    var i: u32 = start_slot;
    while (i < period) : (i += 1) {
        const nof_symbols = tddActiveSymbols(c, i, false, kind == 0 or kind == 1);
        const matched = switch (kind) {
            0, 2 => nof_symbols > 0,
            1, 3 => nof_symbols == 14,
            else => false,
        };
        if (matched) {
            out.* = i;
            return 1;
        }
    }
    return 0;
}

pub const SrsBandwidthConfig = extern struct {
    m_srs: u32,
    n: u32,
};

const srs_bw_table0 = [_][2]u32{
    .{ 4, 1 }, .{ 8, 1 }, .{ 12, 1 }, .{ 16, 1 }, .{ 16, 1 }, .{ 20, 1 }, .{ 24, 1 }, .{ 24, 1 }, .{ 28, 1 }, .{ 32, 1 }, .{ 36, 1 }, .{ 40, 1 }, .{ 48, 1 }, .{ 48, 1 }, .{ 52, 1 }, .{ 56, 1 }, .{ 60, 1 }, .{ 64, 1 }, .{ 72, 1 }, .{ 72, 1 }, .{ 76, 1 }, .{ 80, 1 }, .{ 88, 1 }, .{ 96, 1 }, .{ 96, 1 }, .{ 104, 1 }, .{ 112, 1 }, .{ 120, 1 }, .{ 120, 1 }, .{ 120, 1 }, .{ 128, 1 }, .{ 128, 1 }, .{ 128, 1 }, .{ 132, 1 }, .{ 136, 1 }, .{ 144, 1 }, .{ 144, 1 }, .{ 144, 1 }, .{ 144, 1 }, .{ 152, 1 }, .{ 160, 1 }, .{ 160, 1 }, .{ 160, 1 }, .{ 168, 1 }, .{ 176, 1 }, .{ 184, 1 }, .{ 192, 1 }, .{ 192, 1 }, .{ 192, 1 }, .{ 192, 1 }, .{ 208, 1 }, .{ 216, 1 }, .{ 224, 1 }, .{ 240, 1 }, .{ 240, 1 }, .{ 240, 1 }, .{ 240, 1 }, .{ 256, 1 }, .{ 256, 1 }, .{ 256, 1 }, .{ 264, 1 }, .{ 272, 1 }, .{ 272, 1 }, .{ 272, 1 },
};

const srs_bw_table1 = [_][2]u32{
    .{ 4, 1 }, .{ 4, 2 }, .{ 4, 3 }, .{ 4, 4 }, .{ 8, 2 }, .{ 4, 5 }, .{ 4, 6 }, .{ 12, 2 }, .{ 4, 7 }, .{ 16, 2 }, .{ 12, 3 }, .{ 20, 2 }, .{ 16, 3 }, .{ 24, 2 }, .{ 4, 13 }, .{ 28, 2 }, .{ 20, 3 }, .{ 32, 2 }, .{ 24, 3 }, .{ 36, 2 }, .{ 4, 19 }, .{ 40, 2 }, .{ 44, 2 }, .{ 32, 3 }, .{ 48, 2 }, .{ 52, 2 }, .{ 56, 2 }, .{ 60, 2 }, .{ 40, 3 }, .{ 24, 5 }, .{ 64, 2 }, .{ 64, 2 }, .{ 16, 8 }, .{ 44, 3 }, .{ 68, 2 }, .{ 72, 2 }, .{ 48, 3 }, .{ 48, 3 }, .{ 16, 9 }, .{ 76, 2 }, .{ 80, 2 }, .{ 80, 2 }, .{ 32, 5 }, .{ 84, 2 }, .{ 88, 2 }, .{ 92, 2 }, .{ 96, 2 }, .{ 96, 2 }, .{ 64, 3 }, .{ 24, 8 }, .{ 104, 2 }, .{ 108, 2 }, .{ 112, 2 }, .{ 120, 2 }, .{ 80, 3 }, .{ 48, 5 }, .{ 24, 10 }, .{ 128, 2 }, .{ 128, 2 }, .{ 16, 16 }, .{ 132, 2 }, .{ 136, 2 }, .{ 68, 4 }, .{ 16, 17 },
};

const srs_bw_table2 = [_][2]u32{
    .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 2 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 3 }, .{ 4, 1 }, .{ 8, 2 }, .{ 4, 3 }, .{ 4, 5 }, .{ 8, 2 }, .{ 12, 2 }, .{ 4, 1 }, .{ 4, 7 }, .{ 4, 5 }, .{ 16, 2 }, .{ 12, 2 }, .{ 12, 3 }, .{ 4, 1 }, .{ 20, 2 }, .{ 4, 11 }, .{ 16, 2 }, .{ 24, 2 }, .{ 4, 13 }, .{ 28, 2 }, .{ 20, 3 }, .{ 8, 5 }, .{ 12, 2 }, .{ 32, 2 }, .{ 16, 4 }, .{ 8, 2 }, .{ 4, 11 }, .{ 4, 17 }, .{ 36, 2 }, .{ 24, 2 }, .{ 16, 3 }, .{ 8, 2 }, .{ 4, 19 }, .{ 40, 2 }, .{ 20, 4 }, .{ 16, 2 }, .{ 28, 3 }, .{ 44, 2 }, .{ 4, 23 }, .{ 48, 2 }, .{ 24, 4 }, .{ 16, 4 }, .{ 8, 3 }, .{ 52, 2 }, .{ 36, 3 }, .{ 56, 2 }, .{ 60, 2 }, .{ 20, 4 }, .{ 16, 3 }, .{ 12, 2 }, .{ 64, 2 }, .{ 32, 4 }, .{ 8, 2 }, .{ 44, 3 }, .{ 68, 2 }, .{ 4, 17 }, .{ 8, 2 },
};

const srs_bw_table3 = [_][2]u32{
    .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 2 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 2 }, .{ 4, 3 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 4 }, .{ 4, 3 }, .{ 4, 3 }, .{ 4, 1 }, .{ 4, 5 }, .{ 4, 1 }, .{ 4, 4 }, .{ 4, 6 }, .{ 4, 1 }, .{ 4, 7 }, .{ 4, 5 }, .{ 4, 2 }, .{ 4, 3 }, .{ 4, 8 }, .{ 4, 4 }, .{ 4, 2 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 9 }, .{ 12, 2 }, .{ 4, 4 }, .{ 4, 2 }, .{ 4, 1 }, .{ 4, 10 }, .{ 4, 5 }, .{ 4, 4 }, .{ 4, 7 }, .{ 4, 11 }, .{ 4, 1 }, .{ 4, 12 }, .{ 4, 6 }, .{ 4, 4 }, .{ 4, 2 }, .{ 4, 13 }, .{ 4, 9 }, .{ 4, 14 }, .{ 4, 15 }, .{ 4, 5 }, .{ 8, 2 }, .{ 4, 3 }, .{ 4, 16 }, .{ 4, 8 }, .{ 4, 2 }, .{ 4, 11 }, .{ 4, 17 }, .{ 4, 1 }, .{ 4, 2 },
};

pub const PtrsPatternParams = extern struct {
    rnti: u32,
    dmrs_type: u32,
    dmrs_symbol_mask: u32,
    rb_begin: u32,
    rb_count: u32,
    time_start: u32,
    time_stop: u32,
    freq_density: u32,
    time_density: u32,
    re_offset: u32,
    nof_ports: u32,
};

pub const PtrsPatternResult = extern struct {
    rb_begin: u32,
    rb_end: u32,
    rb_stride: u32,
    nof_re_offsets: u32,
    re_offset: [6]u8,
    symbol_mask: u32,
};

const ptrs_k_re_ref_type1 = [4][4]u8{
    .{ 0, 2, 1, 3 },
    .{ 2, 4, 3, 5 },
    .{ 6, 8, 7, 9 },
    .{ 8, 10, 9, 11 },
};
const ptrs_k_re_ref_type2 = [4][6]u8{
    .{ 0, 1, 2, 3, 4, 5 },
    .{ 1, 6, 3, 8, 5, 10 },
    .{ 6, 7, 8, 9, 10, 11 },
    .{ 7, 0, 9, 2, 11, 4 },
};

pub export fn srsran_ran_zig_get_ptrs_pattern(
    params: ?*const PtrsPatternParams,
    out_opt: ?*PtrsPatternResult,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{
        .rb_begin = 0,
        .rb_end = 0,
        .rb_stride = 0,
        .nof_re_offsets = 0,
        .re_offset = [_]u8{ 0, 0, 0, 0, 0, 0 },
        .symbol_mask = 0,
    };
    if (p.dmrs_type != 1 and p.dmrs_type != 2) return 0;
    if (p.re_offset > 3) return 0;
    if (p.freq_density != 2 and p.freq_density != 4) return 0;
    if (p.time_density != 1 and p.time_density != 2 and p.time_density != 4) return 0;
    if (p.rb_count == 0) return 0;

    const max_ports: u32 = if (p.dmrs_type == 1) 4 else 6;
    if (p.nof_ports == 0 or p.nof_ports > max_ports) return 0;
    const row: []const u8 = if (p.dmrs_type == 1)
        ptrs_k_re_ref_type1[p.re_offset][0..]
    else
        ptrs_k_re_ref_type2[p.re_offset][0..];
    var k: u32 = 0;
    while (k < p.nof_ports) : (k += 1) out.re_offset[k] = row[k];
    out.nof_re_offsets = p.nof_ports;

    var k_rb_ref: u32 = p.rnti % p.freq_density;
    if (p.rb_count % p.freq_density != 0) {
        k_rb_ref = p.rnti % (p.rb_count % p.freq_density);
    }
    out.rb_begin = k_rb_ref + p.rb_begin;
    out.rb_end = p.rb_begin + p.rb_count;
    out.rb_stride = p.freq_density;

    const l_ptrs: i32 = @intCast(p.time_density);
    const stop: i32 = @intCast(p.time_stop);
    var i: i32 = 0;
    var l_ref: i32 = @intCast(p.time_start);
    var symbol_mask: u32 = 0;
    while (l_ref + i * l_ptrs < stop) {
        const startpos: i32 = @max(l_ref + (i - 1) * l_ptrs + 1, l_ref);
        const endpos: i32 = l_ref + i * l_ptrs;
        var dmrs_pos: i32 = -1;
        var pos: i32 = endpos;
        while (pos >= startpos) : (pos -= 1) {
            if (pos >= 0 and pos < 32 and ((p.dmrs_symbol_mask >> @intCast(pos)) & 1) != 0) {
                dmrs_pos = pos;
                break;
            }
        }
        if (dmrs_pos >= 0) {
            i = 1;
            l_ref = dmrs_pos;
            continue;
        }
        const sym: i32 = l_ref + i * l_ptrs;
        if (sym < 0 or sym >= 32) return 0;
        symbol_mask |= @as(u32, 1) << @intCast(sym);
        i += 1;
    }
    out.symbol_mask = symbol_mask;
    return 1;
}

pub const CsiReportMeasParams = extern struct {
    has_codebook: u8,
    report_qty_type: u8,
    nof_ports_variant: u8,
};

pub const CsiReportConfigMapping = extern struct {
    pmi_codebook: u8,
    quantities: u8,
};

pub export fn srsran_ran_zig_csi_report_config_from_meas(
    params: ?*const CsiReportMeasParams,
    out_opt: ?*CsiReportConfigMapping,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{ .pmi_codebook = 0, .quantities = 0 };
    if (p.has_codebook != 0) {
        out.pmi_codebook = switch (p.nof_ports_variant) {
            0 => 1,
            1 => 2,
            else => 3,
        };
    }
    out.quantities = switch (p.report_qty_type) {
        1 => 0,
        4 => 1,
        7 => 2,
        0 => 0,
        else => 3,
    };
    return 1;
}

pub const CsiReportConfigValidationParams = extern struct {
    nof_csi_rs_resources: u32,
    pmi_codebook: u8,
    ri_restriction_size: u32,
    ri_restriction_highest: i32,
    quantities: u8,
};

pub export fn srsran_ran_zig_csi_report_config_is_valid(
    params: ?*const CsiReportConfigValidationParams,
) callconv(.c) c_int {
    const p = params orelse return 0;
    if (p.nof_csi_rs_resources < 1 or p.nof_csi_rs_resources > 64) return 0;
    if (p.pmi_codebook == 3) return 0;
    if (p.pmi_codebook != 0) {
        const nof_ports: u32 = switch (p.pmi_codebook) {
            1 => 2,
            2 => 4,
            else => 0,
        };
        if (p.ri_restriction_size < nof_ports) return 0;
        if (p.ri_restriction_highest >= @as(i32, @intCast(nof_ports))) return 0;
    }
    if (p.quantities == 3) return 0;
    return 1;
}

pub export fn srsran_ran_zig_csi_report_is_pusch_configured(config_index: u8) callconv(.c) c_int {
    if (config_index == 0) return 0;
    return 1;
}

pub const SearchSpace0Params = extern struct {
    numerology_mu: u8,
    coreset0_nof_rb: u8,
    coreset0_nof_symb: u8,
    ss0_offset: u32,
    ss0_m: f64,
    ss0_start_symbol: [2]u32,
    nof_ss0_start_symbols: u8,
};

pub const SearchSpace0Result = extern struct {
    nof_candidates: [5]u8,
    monitoring_slot_periodicity: u32,
    duration: u32,
    monitoring_slot_offset: [8]u32,
    monitoring_symbol: [8]u32,
};

pub export fn srsran_ran_zig_get_search_space0_config(
    params: ?*const SearchSpace0Params,
    out_opt: ?*SearchSpace0Result,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{
        .nof_candidates = .{ 0, 0, 0, 0, 0 },
        .monitoring_slot_periodicity = 0,
        .duration = 0,
        .monitoring_slot_offset = .{ 0, 0, 0, 0, 0, 0, 0, 0 },
        .monitoring_symbol = .{ 0, 0, 0, 0, 0, 0, 0, 0 },
    };
    if (p.numerology_mu >= 5) return 0;
    if (p.coreset0_nof_rb == 0 or p.coreset0_nof_symb == 0) return 0;
    if (p.nof_ss0_start_symbols == 0 or p.nof_ss0_start_symbols > 2) return 0;

    const nof_cces: u32 = (@as(u32, p.coreset0_nof_rb) * @as(u32, p.coreset0_nof_symb)) / 6;
    var lidx: u32 = 2;
    while (lidx < 5) : (lidx += 1) {
        out.nof_candidates[lidx] = @intCast(nof_cces / (@as(u32, 1) << @intCast(lidx)));
    }
    out.monitoring_slot_periodicity = (@as(u32, 1) << @intCast(p.numerology_mu)) * 20;
    out.duration = 2;
    var ssb_idx: u32 = 0;
    while (ssb_idx < 8) : (ssb_idx += 1) {
        out.monitoring_slot_offset[ssb_idx] = srsran_ran_zig_get_type0_pdcch_css_n0(
            @floatFromInt(p.ss0_offset),
            p.ss0_m,
            p.numerology_mu,
            ssb_idx,
        );
        out.monitoring_symbol[ssb_idx] = p.ss0_start_symbol[ssb_idx % p.nof_ss0_start_symbols];
    }
    return 1;
}

pub const PdcchCoresetParams = extern struct {
    ssb_scs: u8,
    pdcch_scs: u8,
    min_bw: u8,
    is_for_shared_spectrum: u8,
    is_40mhz_min_ch_bw_equivalent: u8,
    coreset_zero_index: u8,
    subcarrier_offset: u8,
};

pub const PdcchCoresetDescription = extern struct {
    pattern: u8,
    nof_rb_coreset: u8,
    nof_symb_coreset: u8,
    offset: i8,
};

const PdcchCoresetRow = struct {
    pattern: u8,
    nof_rb: u8,
    nof_symb: u8,
    offset: i32,
};

const pdcch_coreset_table_13_1 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 38 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 38 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 3, .offset = 38 },
};

const pdcch_coreset_table_13_1_a = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 10 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 10 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 16 },
};

const pdcch_coreset_table_13_2 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 5 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 7 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 5 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 7 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 18 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 20 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 18 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 20 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 18 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 20 },
};

const pdcch_coreset_table_13_3 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 3, .offset = 28 },
};

const pdcch_coreset_table_13_4 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 1 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 3 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 1 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 3 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 16 },
};

const pdcch_coreset_table_13_4_a = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 1 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 3 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 1 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 3 },
};

const pdcch_coreset_table_13_5 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 56 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 56 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 3, .offset = 56 },
};

const pdcch_coreset_table_13_6 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 28 },
};

const pdcch_coreset_table_13_7 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 28 },
    .{ .pattern = 1, .nof_rb = 48, .nof_symb = 1, .offset = -41 },
    .{ .pattern = 1, .nof_rb = 48, .nof_symb = 1, .offset = 49 },
    .{ .pattern = 1, .nof_rb = 96, .nof_symb = 1, .offset = -41 },
    .{ .pattern = 1, .nof_rb = 96, .nof_symb = 1, .offset = 97 },
};

const pdcch_coreset_table_13_8 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 14 },
    .{ .pattern = 2, .nof_rb = 24, .nof_symb = 2, .offset = -20 },
    .{ .pattern = 2, .nof_rb = 24, .nof_symb = 2, .offset = 24 },
    .{ .pattern = 2, .nof_rb = 48, .nof_symb = 2, .offset = -20 },
    .{ .pattern = 2, .nof_rb = 48, .nof_symb = 2, .offset = 48 },
};

const pdcch_coreset_table_13_9 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 16 },
};

const pdcch_coreset_table_13_10 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 8 },
    .{ .pattern = 1, .nof_rb = 24, .nof_symb = 1, .offset = -41 },
    .{ .pattern = 1, .nof_rb = 24, .nof_symb = 1, .offset = 25 },
    .{ .pattern = 1, .nof_rb = 48, .nof_symb = 1, .offset = -41 },
    .{ .pattern = 1, .nof_rb = 48, .nof_symb = 1, .offset = 49 },
};

pub export fn srsran_ran_zig_pdcch_type0_css_coreset_get(
    params: ?*const PdcchCoresetParams,
    out_opt: ?*PdcchCoresetDescription,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{ .pattern = 3, .nof_rb_coreset = 0, .nof_symb_coreset = 0, .offset = 0 };

    var table: []const PdcchCoresetRow = &[_]PdcchCoresetRow{};
    const ssb = p.ssb_scs;
    const pdcch = p.pdcch_scs;
    const min_bw = p.min_bw;
    const shared = p.is_for_shared_spectrum != 0;
    const is_40 = min_bw == 3 or p.is_40mhz_min_ch_bw_equivalent != 0;
    const is_5_or_10 = min_bw == 0 or min_bw == 1;

    if (ssb == 1 and pdcch == 0 and is_40) {
        table = pdcch_coreset_table_13_5[0..];
    } else if (ssb == 1 and pdcch == 1 and is_40) {
        table = pdcch_coreset_table_13_6[0..];
    } else if (ssb == 0 and pdcch == 0 and shared) {
        table = pdcch_coreset_table_13_1_a[0..];
    } else if (ssb == 0 and pdcch == 0 and is_5_or_10) {
        table = pdcch_coreset_table_13_1[0..];
    } else if (ssb == 0 and pdcch == 1 and is_5_or_10) {
        table = pdcch_coreset_table_13_2[0..];
    } else if (ssb == 1 and pdcch == 0 and is_5_or_10) {
        table = pdcch_coreset_table_13_3[0..];
    } else if (ssb == 1 and pdcch == 1 and shared) {
        table = pdcch_coreset_table_13_4_a[0..];
    } else if (ssb == 1 and pdcch == 1 and is_5_or_10) {
        table = pdcch_coreset_table_13_4[0..];
    } else if (ssb == 3 and pdcch == 2) {
        table = pdcch_coreset_table_13_7[0..];
    } else if (ssb == 3 and pdcch == 3) {
        table = pdcch_coreset_table_13_8[0..];
    } else if (ssb == 4 and pdcch == 2) {
        table = pdcch_coreset_table_13_9[0..];
    } else if (ssb == 4 and pdcch == 3) {
        table = pdcch_coreset_table_13_10[0..];
    }

    if (p.coreset_zero_index < table.len) {
        const row = table[p.coreset_zero_index];
        var offset: i32 = row.offset;
        if (offset < 0 and p.subcarrier_offset != 0) {
            offset -= 1;
        }
        out.* = .{
            .pattern = row.pattern,
            .nof_rb_coreset = row.nof_rb,
            .nof_symb_coreset = row.nof_symb,
            .offset = @intCast(offset),
        };
        return 1;
    }
    return 0;
}

pub const Type0CssOccasion = extern struct {
    offset: f64,
    m: f64,
    start_symbol: [2]u32,
    nof_start_symbols: u32,
};

const Type0CssRow = struct {
    offset: f64,
    m: f64,
    sym0: u32,
    sym1: u32,
    count: u32,
};

const type0_css_table_fr1 = [16]Type0CssRow{
    .{ .offset = 0, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 0, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 2, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 2, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 5, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 5, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 7, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 7, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 0, .m = 2.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 5, .m = 2.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 0, .m = 1.0, .sym0 = 1, .sym1 = 0, .count = 1 },
    .{ .offset = 0, .m = 1.0, .sym0 = 2, .sym1 = 0, .count = 1 },
    .{ .offset = 2, .m = 1.0, .sym0 = 1, .sym1 = 0, .count = 1 },
    .{ .offset = 2, .m = 1.0, .sym0 = 2, .sym1 = 0, .count = 1 },
    .{ .offset = 5, .m = 1.0, .sym0 = 1, .sym1 = 0, .count = 1 },
    .{ .offset = 5, .m = 1.0, .sym0 = 2, .sym1 = 0, .count = 1 },
};

const type0_css_table_fr2 = [14]Type0CssRow{
    .{ .offset = 0, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 0, .m = 0.5, .sym0 = 0, .sym1 = 7, .count = 2 },
    .{ .offset = 2.5, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 2.5, .m = 0.5, .sym0 = 0, .sym1 = 7, .count = 2 },
    .{ .offset = 5.0, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 5.0, .m = 0.5, .sym0 = 0, .sym1 = 7, .count = 2 },
    .{ .offset = 0.0, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 2.5, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 5.0, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 7.5, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 7.5, .m = 0.5, .sym0 = 0, .sym1 = 7, .count = 2 },
    .{ .offset = 7.5, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 0.0, .m = 2.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 5.0, .m = 2.0, .sym0 = 0, .sym1 = 0, .count = 1 },
};

pub export fn srsran_ran_zig_type0_css_occasions_get_pattern1(
    is_fr2: c_int,
    ss_zero_index: u8,
    nof_symb_coreset: u32,
    out_opt: ?*Type0CssOccasion,
) callconv(.c) c_int {
    const out = out_opt orelse return 0;
    out.* = .{
        .offset = 0,
        .m = 0,
        .start_symbol = .{ 0, 0 },
        .nof_start_symbols = 0,
    };
    const fr2 = is_fr2 != 0;
    const max_index: u8 = if (fr2) 13 else 15;
    if (ss_zero_index > max_index) return 0;
    const row = if (fr2) type0_css_table_fr2[ss_zero_index] else type0_css_table_fr1[ss_zero_index];
    out.offset = row.offset;
    out.m = row.m;
    out.nof_start_symbols = row.count;
    out.start_symbol[0] = row.sym0;
    if (row.count == 2) {
        out.start_symbol[1] = if (row.sym1 == 0xFFFFFFFF) nof_symb_coreset else row.sym1;
    }
    return 1;
}

pub export fn srsran_ran_zig_type0_pdcch_css_n0_is_even_frame(
    o: f64,
    m: f64,
    numerology_mu: u8,
    ssb_index: u32,
) callconv(.c) u32 {
    if (numerology_mu >= 5) return 0;
    const pow2_mu: u32 = @as(u32, 1) << @intCast(numerology_mu);
    const nof_slots_per_frame: f64 = @floatFromInt(pow2_mu * 10);
    const val = o * @as(f64, @floatFromInt(pow2_mu)) +
        @floor(@as(f64, @floatFromInt(ssb_index)) * m);
    const q: u32 = @intFromFloat(@floor(val / nof_slots_per_frame));
    return q % 2;
}

pub export fn srsran_ran_zig_get_type0_pdcch_css_n0(
    o: f64,
    m: f64,
    numerology_mu: u8,
    ssb_index: u32,
) callconv(.c) u32 {
    if (numerology_mu >= 5) return 0;
    const pow2_mu: u32 = @as(u32, 1) << @intCast(numerology_mu);
    const nof_slots: u32 = pow2_mu * 10;
    const val = o * @as(f64, @floatFromInt(pow2_mu)) +
        @floor(@as(f64, @floatFromInt(ssb_index)) * m);
    const val_u32: u32 = @intFromFloat(val);
    const mod_val: u32 = val_u32 % nof_slots;
    const is_even = srsran_ran_zig_type0_pdcch_css_n0_is_even_frame(o, m, numerology_mu, ssb_index);
    return mod_val + is_even * nof_slots;
}

pub export fn srsran_ran_zig_vrb_to_prb_interleaved_indices(
    coreset_start: c_uint,
    nof_rbs: c_uint,
    nof_bundles: c_uint,
    first_bundle_size: c_uint,
    other_bundle_size: c_uint,
    last_bundle_size: c_uint,
    out_v2p: ?[*]u16,
    v2p_cap: u32,
    out_p2v: ?[*]u16,
    p2v_cap: u32,
) callconv(.c) c_int {
    const v2p = out_v2p orelse return 0;
    const p2v = out_p2v orelse return 0;
    if (nof_bundles < 2 or nof_rbs == 0 or other_bundle_size == 0) return 0;
    const p2v_len: u64 = @as(u64, coreset_start) + nof_rbs;
    if (nof_rbs > v2p_cap or p2v_len > p2v_cap or p2v_len > std.math.maxInt(u32)) return 0;
    if (first_bundle_size > nof_rbs or last_bundle_size > nof_rbs) return 0;

    var i: usize = 0;
    while (i < nof_rbs) : (i += 1) v2p[i] = 0;
    i = 0;
    while (i < p2v_len) : (i += 1) p2v[i] = 0;

    var k: u32 = 0;
    while (k < first_bundle_size) : (k += 1) {
        const value: u64 = @as(u64, coreset_start) + k;
        if (value > std.math.maxInt(u16)) return 0;
        v2p[k] = @intCast(value);
    }
    const last_start: u32 = nof_rbs - last_bundle_size;
    const last_base: u64 = @as(u64, coreset_start) +
        @as(u64, nof_bundles - 2) * other_bundle_size + first_bundle_size;
    k = 0;
    while (k < last_bundle_size) : (k += 1) {
        const value: u64 = last_base + k;
        if (value > std.math.maxInt(u16)) return 0;
        v2p[last_start + k] = @intCast(value);
    }

    const c_interleave: u32 = nof_bundles / 2;
    var j: u32 = 1;
    while (j <= nof_bundles - 2) : (j += 1) {
        const r: u32 = j % 2;
        const c: u32 = j / 2;
        const f_j: u32 = r * c_interleave + c;
        if (f_j == 0) return 0;
        const bundle_start: u64 = @as(u64, j - 1) * other_bundle_size + first_bundle_size;
        if (bundle_start + other_bundle_size > nof_rbs) return 0;
        const base: u64 = @as(u64, coreset_start) + @as(u64, f_j - 1) * other_bundle_size + first_bundle_size;
        k = 0;
        while (k < other_bundle_size) : (k += 1) {
            const value: u64 = base + k;
            if (value > std.math.maxInt(u16)) return 0;
            v2p[bundle_start + k] = @intCast(value);
        }
    }

    var vrb: u32 = 0;
    while (vrb < nof_rbs) : (vrb += 1) {
        const dst: u32 = v2p[vrb];
        if (dst >= p2v_len or dst > std.math.maxInt(u16)) return 0;
        p2v[dst] = @intCast(vrb);
    }
    return 1;
}

pub const SrsInformationParams = extern struct {
    configuration_index: u8,
    bandwidth_index: u8,
    comb_size: u8,
    sequence_id: u32,
    cyclic_shift: u8,
    nof_antenna_ports: u8,
    comb_offset: u8,
    freq_shift: u32,
    freq_position: u8,
    i_antenna_port: u32,
};

pub const SrsInformationResult = extern struct {
    sequence_length: u32,
    sequence_group: u32,
    sequence_number: u32,
    n_cs: u32,
    n_cs_max: u32,
    mapping_initial_subcarrier: u32,
    comb_size: u32,
};

pub export fn srsran_ran_zig_get_srs_information(
    params: ?*const SrsInformationParams,
    out_opt: ?*SrsInformationResult,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    if (p.comb_size != 2 and p.comb_size != 4) return 0;
    if (p.nof_antenna_ports == 0) return 0;

    var top: SrsBandwidthConfig = undefined;
    if (srsran_ran_zig_srs_configuration_get(p.configuration_index, p.bandwidth_index, &top) == 0) {
        return 0;
    }

    const comb_size: u32 = p.comb_size;
    const sequence_length: u32 = (top.m_srs * 12) / comb_size;
    const sequence_group: u32 = p.sequence_id % 30;
    const sequence_number: u32 = 0;
    const n_cs_max: u32 = if (p.comb_size == 4) 12 else 8;
    const cyclic_shift_port: u32 =
        (@as(u32, p.cyclic_shift) + (n_cs_max * p.i_antenna_port) / p.nof_antenna_ports) % n_cs_max;

    var k_tc: u32 = p.comb_offset;
    if (@as(u32, p.cyclic_shift) >= n_cs_max / 2 and
        @as(u32, p.cyclic_shift) < n_cs_max and
        p.nof_antenna_ports == 4 and
        (p.i_antenna_port == 1 or p.i_antenna_port == 3))
    {
        k_tc = (k_tc + comb_size / 2) % comb_size;
    }
    const k0_bar: u32 = p.freq_shift * 12 + k_tc;
    var sum: u32 = 0;
    var b: u32 = 0;
    while (b <= p.bandwidth_index) : (b += 1) {
        var bw: SrsBandwidthConfig = undefined;
        if (srsran_ran_zig_srs_configuration_get(p.configuration_index, @intCast(b), &bw) == 0) {
            return 0;
        }
        const m_srs: u32 = (bw.m_srs * 12) / comb_size;
        const n_b: u32 = ((4 * @as(u32, p.freq_position)) / bw.m_srs) % bw.n;
        sum += comb_size * m_srs * n_b;
    }
    out.* = .{
        .sequence_length = sequence_length,
        .sequence_group = sequence_group,
        .sequence_number = sequence_number,
        .n_cs = cyclic_shift_port,
        .n_cs_max = n_cs_max,
        .mapping_initial_subcarrier = k0_bar + sum,
        .comb_size = comb_size,
    };
    return 1;
}

pub export fn srsran_ran_zig_srs_configuration_get(
    c_srs: u8,
    b_srs: u8,
    out: ?*SrsBandwidthConfig,
) callconv(.c) c_int {
    const o = out orelse return 0;
    o.* = .{ .m_srs = 0, .n = 0 };
    if (c_srs >= 64) return 0;
    const table = switch (b_srs) {
        0 => &srs_bw_table0,
        1 => &srs_bw_table1,
        2 => &srs_bw_table2,
        3 => &srs_bw_table3,
        else => return 0,
    };
    const entry = table[c_srs];
    o.* = .{ .m_srs = entry[0], .n = entry[1] };
    return 1;
}

pub const SchSegmentationInfo = extern struct {
    tb_crc_size: u32,
    base_graph: u32,
    nof_cb: u32,
    nof_filler_bits_per_cb: u32,
    lifting_size: u32,
    nof_bits_per_cb: u32,
};

const ldpc_lifting_sizes = [_]u32{
    2,   3,   4,   5,   6,   7,   8,   9,   10,  11,  12,  13,
    14,  15,  16,  18,  20,  22,  24,  26,  28,  30,  32,  36,
    40,  44,  48,  52,  56,  60,  64,  72,  80,  88,  96,  104,
    112, 120, 128, 144, 160, 176, 192, 208, 224, 240, 256, 288,
    320, 352, 384,
};

pub export fn srsran_ran_zig_get_sch_segmentation_info(
    tbs: u32,
    target_code_rate: f32,
    out: ?*SchSegmentationInfo,
) callconv(.c) c_int {
    const o = out orelse return 0;
    o.* = .{
        .tb_crc_size = 0,
        .base_graph = 0,
        .nof_cb = 0,
        .nof_filler_bits_per_cb = 0,
        .lifting_size = 0,
        .nof_bits_per_cb = 0,
    };
    if (!(target_code_rate > 0.0 and target_code_rate < 1.0)) return 0;

    const tb_crc: u32 = if (tbs <= 3824) 16 else 24;
    const base_graph: u32 = if (tbs <= 292 or target_code_rate <= 0.25 or
        (tbs <= 3824 and target_code_rate <= 0.67)) 2 else 1;
    const tb_and_crc: u32 = tbs + tb_crc;
    const max_segment: u32 = if (base_graph == 1) 8448 else 3840;
    const nof_cb: u32 = if (tb_and_crc <= max_segment)
        1
    else
        @intCast((@as(u64, tb_and_crc) + (max_segment - 24) - 1) / (max_segment - 24));

    var ref_length: u32 = 22;
    if (base_graph == 2) {
        if (tb_and_crc > 640) {
            ref_length = 10;
        } else if (tb_and_crc > 560) {
            ref_length = 9;
        } else if (tb_and_crc > 192) {
            ref_length = 8;
        } else {
            ref_length = 6;
        }
    }
    const total_ref_length: u64 = @as(u64, nof_cb) * ref_length;
    const tb_bits_out: u64 = @as(u64, tb_and_crc) + (if (nof_cb > 1) @as(u64, 24) * nof_cb else 0);
    var lifting_size: u32 = 0;
    for (ldpc_lifting_sizes) |ls| {
        if (@as(u64, ls) * total_ref_length >= tb_bits_out) {
            lifting_size = ls;
            break;
        }
    }
    if (lifting_size == 0) return 0;

    const base_length: u32 = if (base_graph == 1) 22 else 10;
    const nof_bits_per_cb: u32 = base_length * lifting_size;
    const payload_bits_per_cb: u32 = (tb_and_crc / nof_cb) + (if (nof_cb > 1) @as(u32, 24) else 0);
    if (nof_bits_per_cb < payload_bits_per_cb) return 0;

    o.* = .{
        .tb_crc_size = tb_crc,
        .base_graph = base_graph,
        .nof_cb = nof_cb,
        .nof_filler_bits_per_cb = nof_bits_per_cb - payload_bits_per_cb,
        .lifting_size = lifting_size,
        .nof_bits_per_cb = nof_bits_per_cb,
    };
    return 1;
}

const PdcchMaxRegs = 96;

fn fillNonInterleavedRegs(aggr: u32, cce: u32, regs: *[PdcchMaxRegs]u32) ?usize {
    const count: u32 = 6 * aggr;
    const begin: u32 = 6 * cce;
    if (count == 0 or count > PdcchMaxRegs or begin > PdcchMaxRegs - count) return null;
    var i: u32 = 0;
    while (i < count) : (i += 1) regs[i] = begin + i;
    return count;
}

fn fillInterleavedRegs(
    n_rb_coreset: u32,
    n_symb: u32,
    l_bundle: u32,
    r_interleaver: u32,
    shift: u32,
    aggr: u32,
    cce: u32,
    regs: *[PdcchMaxRegs]u32,
) ?usize {
    if (n_symb == 0 or l_bundle == 0 or r_interleaver == 0) return null;
    const n_reg_coreset: u32 = n_rb_coreset * n_symb;
    const lr = l_bundle * r_interleaver;
    if (n_reg_coreset == 0 or lr == 0 or n_reg_coreset % lr != 0 or l_bundle % n_symb != 0) return null;
    if (l_bundle > 6 or 6 % l_bundle != 0) return null;
    const c: u32 = n_reg_coreset / lr;
    const nof_bundles_in_cce: u32 = 6 / l_bundle;
    const bundle_begin: u64 = @as(u64, cce) * nof_bundles_in_cce;
    const bundle_end: u64 = @as(u64, cce + aggr) * nof_bundles_in_cce;
    if (aggr == 0 or @as(u64, 6) * aggr > PdcchMaxRegs) return null;
    const total_bundles: u32 = n_reg_coreset / l_bundle;
    if (total_bundles == 0) return null;
    var reg_count: usize = 0;
    var x: u64 = bundle_begin;
    while (x < bundle_end) : (x += 1) {
        const r: u32 = @intCast(x % r_interleaver);
        const col: u32 = @intCast(x / r_interleaver);
        const dst: u32 = (r * c + col + shift) % total_bundles;
        const reg_start: u32 = dst * l_bundle;
        var k: u32 = 0;
        while (k < l_bundle) : (k += 1) {
            if (reg_count >= PdcchMaxRegs) return null;
            regs[reg_count] = reg_start + k;
            reg_count += 1;
        }
    }
    var i: usize = 1;
    while (i < reg_count) : (i += 1) {
        const key = regs[i];
        var j: usize = i;
        while (j > 0 and regs[j - 1] > key) : (j -= 1) regs[j] = regs[j - 1];
        regs[j] = key;
    }
    return reg_count;
}

fn regToPrbCoreset0(
    n_coreset0_start: u32,
    n_symb: u32,
    regs: []const u32,
    out: ?[*]u16,
    out_cap: u32,
    out_len: ?*u32,
) bool {
    const o = out orelse return false;
    const len = out_len orelse return false;
    len.* = 0;
    if (n_symb == 0) return false;
    var count: u32 = 0;
    var i: usize = 0;
    while (i < regs.len) : (i += n_symb) {
        const prb = regs[i] / n_symb + n_coreset0_start;
        if (prb > std.math.maxInt(u16) or count >= out_cap) return false;
        o[count] = @intCast(prb);
        count += 1;
    }
    len.* = count;
    return true;
}

fn regToPrbOther(
    n_bwp_start: u32,
    freq_indices: []const u32,
    n_symb: u32,
    regs: []const u32,
    out: ?[*]u16,
    out_cap: u32,
    out_len: ?*u32,
) bool {
    const o = out orelse return false;
    const len = out_len orelse return false;
    len.* = 0;
    if (n_symb == 0) return false;
    if (regs.len == 0) return true;
    var reg_count: usize = 0;
    var reg_index: u32 = 0;
    var out_count: u32 = 0;
    for (freq_indices) |freq_idx| {
        const prb_begin = freq_idx * 6 + n_bwp_start;
        var j: u32 = 0;
        while (j < 6) : (j += 1) {
            const prb = prb_begin + j;
            if (reg_count < regs.len and reg_index == regs[reg_count]) {
                if (prb > std.math.maxInt(u16) or out_count >= out_cap) return false;
                o[out_count] = @intCast(prb);
                out_count += 1;
                reg_count += n_symb;
                if (reg_count == regs.len) {
                    len.* = out_count;
                    return true;
                }
            }
            reg_index += n_symb;
        }
    }
    len.* = out_count;
    return true;
}

pub export fn srsran_ran_zig_cce_to_prb_mapping_coreset0(
    n_coreset0_start: c_uint,
    n_coreset0_size: c_uint,
    n_symb_coreset: c_uint,
    n_id_cell: c_uint,
    aggregation_level: c_uint,
    cce_index: c_uint,
    out_prbs: ?[*]u16,
    out_cap: c_uint,
    out_len: ?*u32,
) callconv(.c) c_int {
    var regs: [PdcchMaxRegs]u32 = undefined;
    const n_regs = fillInterleavedRegs(
        n_coreset0_size,
        n_symb_coreset,
        6,
        2,
        n_id_cell,
        aggregation_level,
        cce_index,
        &regs,
    ) orelse return 1;
    return if (regToPrbCoreset0(n_coreset0_start, n_symb_coreset, regs[0..n_regs], out_prbs, out_cap, out_len)) 0 else 1;
}

pub export fn srsran_ran_zig_cce_to_prb_mapping_non_interleaved(
    n_bwp_start: c_uint,
    freq_indices: ?[*]const u32,
    nof_freq_resources: u32,
    n_symb_coreset: c_uint,
    aggregation_level: c_uint,
    cce_index: c_uint,
    out_prbs: ?[*]u16,
    out_cap: c_uint,
    out_len: ?*u32,
) callconv(.c) c_int {
    var regs: [PdcchMaxRegs]u32 = undefined;
    const n_regs = fillNonInterleavedRegs(aggregation_level, cce_index, &regs) orelse return 1;
    const f = if (freq_indices) |ptr| ptr[0..nof_freq_resources] else if (nof_freq_resources == 0) &[_]u32{} else return 1;
    return if (regToPrbOther(n_bwp_start, f, n_symb_coreset, regs[0..n_regs], out_prbs, out_cap, out_len)) 0 else 1;
}

pub export fn srsran_ran_zig_cce_to_prb_mapping_interleaved(
    n_bwp_start: c_uint,
    freq_indices: ?[*]const u32,
    nof_freq_resources: u32,
    n_symb_coreset: c_uint,
    reg_bundle_size: c_uint,
    interleaver_size: c_uint,
    shift_index: c_uint,
    aggregation_level: c_uint,
    cce_index: c_uint,
    out_prbs: ?[*]u16,
    out_cap: c_uint,
    out_len: ?*u32,
) callconv(.c) c_int {
    const n_rb_coreset: u32 = nof_freq_resources * 6;
    var regs: [PdcchMaxRegs]u32 = undefined;
    const n_regs = fillInterleavedRegs(
        n_rb_coreset,
        n_symb_coreset,
        reg_bundle_size,
        interleaver_size,
        shift_index,
        aggregation_level,
        cce_index,
        &regs,
    ) orelse return 1;
    const f = if (freq_indices) |ptr| ptr[0..nof_freq_resources] else if (nof_freq_resources == 0) &[_]u32{} else return 1;
    return if (regToPrbOther(n_bwp_start, f, n_symb_coreset, regs[0..n_regs], out_prbs, out_cap, out_len)) 0 else 1;
}

pub export fn srsran_ran_zig_band_validate_dl_arfcn(
    band: c_uint,
    arfcn: c_uint,
    scs: c_uint,
    first: ?*c_uint,
    last: ?*c_uint,
    step: ?*c_uint,
) callconv(.c) c_int {
    var delta: u8 = 4; // kHz100
    if (band == 41 or band == 48 or band == 77 or band == 78 or band == 79 or band == 104) {
        delta = if (scs == 0) 1 else 2; // kHz15 / kHz30
    }
    if (srsran_ran_zig_band_freq_range(band) == 1) {
        delta = if (scs == 2) 3 else 5; // kHz60 / kHz120
    }
    const r = findBandRaster(band, delta) orelse return 2;
    if (first) |p| p.* = r.dl_first;
    if (last) |p| p.* = r.dl_last;
    if (step) |p| p.* = r.dl_step;
    if (r.dl_step != 0 and arfcn >= r.dl_first and arfcn <= r.dl_last and
        ((arfcn - r.dl_first) % r.dl_step) == 0)
    {
        return 0;
    }
    return 1;
}

pub export fn srsran_ran_zig_band_validate_ul_arfcn(
    band: c_uint,
    arfcn: c_uint,
    first: ?*c_uint,
    last: ?*c_uint,
    step: ?*c_uint,
) callconv(.c) c_int {
    if (srsran_ran_zig_band_duplex(band) != 0) return 0; // Only FDD bands are validated.
    const r = findBandRaster(band, 4) orelse return 3; // FDD bands use 100 kHz raster.
    if (first) |p| p.* = r.ul_first;
    if (last) |p| p.* = r.ul_last;
    if (step) |p| p.* = r.ul_step;
    if ((band == 66 or band == 70 or band == 92 or band == 94) and
        (arfcn < r.ul_first or arfcn > r.ul_last))
    {
        return 1;
    }
    if (r.ul_step != 0 and arfcn >= r.ul_first and arfcn <= r.ul_last and
        ((arfcn - r.ul_first) % r.ul_step) == 0)
    {
        return 0;
    }
    return 2;
}

pub export fn srsran_ran_zig_get_pusch_antenna_port_mapping_row_index(transform_precoder: u8) callconv(.c) u32 {
    if (transform_precoder != 0) return 0;
    return 2;
}

pub export fn srsran_ran_zig_get_pusch_precoding_info_row_index(tpmi: u32) callconv(.c) u32 {
    return tpmi;
}

pub const PrachPreambleInfo = extern struct {
    sequence_length: u32,
    scs: u32,
    nof_symbols: u32,
    cp_kappa: u32,
    support_restricted_sets: u8,
};

pub export fn srsran_ran_zig_get_prach_preamble_long_info(
    format: u8,
    out_opt: ?*PrachPreambleInfo,
) callconv(.c) c_int {
    const out = out_opt orelse return 0;
    out.* = .{ .sequence_length = 0, .scs = 0, .nof_symbols = 0, .cp_kappa = 0, .support_restricted_sets = 0 };
    switch (format) {
        0 => out.* = .{ .sequence_length = 839, .scs = 4, .nof_symbols = 1, .cp_kappa = 3168, .support_restricted_sets = 1 },
        1 => out.* = .{ .sequence_length = 839, .scs = 4, .nof_symbols = 2, .cp_kappa = 21024, .support_restricted_sets = 1 },
        2 => out.* = .{ .sequence_length = 839, .scs = 4, .nof_symbols = 4, .cp_kappa = 4688, .support_restricted_sets = 1 },
        3 => out.* = .{ .sequence_length = 839, .scs = 5, .nof_symbols = 4, .cp_kappa = 3168, .support_restricted_sets = 1 },
        else => return 0,
    }
    return 1;
}

pub export fn srsran_ran_zig_get_prach_preamble_short_info(
    format: u8,
    ra_scs: u8,
    last_occasion: u8,
    out_opt: ?*PrachPreambleInfo,
) callconv(.c) c_int {
    const out = out_opt orelse return 0;
    out.* = .{ .sequence_length = 0, .scs = 0, .nof_symbols = 0, .cp_kappa = 0, .support_restricted_sets = 0 };
    if (format < 4 or format >= 14) return 0;
    if (ra_scs >= 4) return 0;
    const mu: u5 = @intCast(ra_scs);
    const a1: u32 = @as(u32, 288) >> mu;
    const a2: u32 = @as(u32, 576) >> mu;
    const a3: u32 = @as(u32, 864) >> mu;
    const b1: u32 = @as(u32, 216) >> mu;
    const b2: u32 = @as(u32, 360) >> mu;
    const b3: u32 = @as(u32, 504) >> mu;
    const b4: u32 = @as(u32, 936) >> mu;
    const c0: u32 = @as(u32, 1240) >> mu;
    const c2: u32 = @as(u32, 2048) >> mu;
    const nof_symbols: u32 = switch (format) {
        4, 7, 11 => 2,
        5, 10, 12 => 4,
        6, 13 => 6,
        8 => 12,
        9 => 1,
        else => return 0,
    };
    const cp_kappa: u32 = switch (format) {
        4 => a1,
        5 => a2,
        6 => a3,
        7 => b1,
        8 => b4,
        9 => c0,
        10 => c2,
        11 => if (last_occasion != 0) b1 else a1,
        12 => if (last_occasion != 0) b2 else a2,
        13 => if (last_occasion != 0) b3 else a3,
        else => return 0,
    };
    out.* = .{
        .sequence_length = 139,
        .scs = ra_scs,
        .nof_symbols = nof_symbols,
        .cp_kappa = cp_kappa,
        .support_restricted_sets = 0,
    };
    return 1;
}

const PdschAntennaPortMappingData = struct {
    nof_cdm_groups_without_data: u8,
    nof_front_load_symbols: u8,
    ports: []const u8,
};

pub const PdschAntennaPortMappingRow = extern struct {
    nof_dmrs_cdm_groups_without_data: u32,
    nof_front_load_symbols: u32,
    nof_ports: u32,
    ports: [8]u8,
    row_index: u32,
    table_id: u32,
};

const pdsch_ant_type1_len1 = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 2 } },
};

const pdsch_ant_type1_len2_one_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{4} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{5} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{6} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{7} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 4, 5 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 6, 7 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 4 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 4 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 4, 5 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3, 6, 7 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 2, 4, 6 } },
};

const pdsch_ant_type1_len2_two_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 4 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 4, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 4, 5, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7 } },
};

const pdsch_ant_type2_len1_one_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{4} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{5} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 3, 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 2 } },
};

const pdsch_ant_type2_len1_two_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3, 4 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3, 4, 5 } },
};

const pdsch_ant_type2_len2_one_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{4} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{5} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 3, 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 2 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{4} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{5} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{6} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{7} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{8} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{9} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{10} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{11} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 6, 7 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 8, 9 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 10, 11 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 6 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3, 8 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 4, 5, 10 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 6, 7 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3, 8, 9 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 4, 5, 10, 11 } },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{6} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{7} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{ 6, 7 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 6, 7 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 8, 9 } },
};

const pdsch_ant_type2_len2_two_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3, 4 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3, 4, 5 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 6, 8 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 6, 7, 8 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 6, 7, 8, 9 } },
};

fn pdschAntennaPortMappingTableId(dmrs_cfg_type: u8, dmrs_max_len: u8, are_both_cws_enabled: bool) i32 {
    if (dmrs_cfg_type == 1 and dmrs_max_len == 1) return 0;
    if (dmrs_cfg_type == 1 and dmrs_max_len == 2) return if (are_both_cws_enabled) 2 else 1;
    if (dmrs_cfg_type == 2 and dmrs_max_len == 1) return if (are_both_cws_enabled) 4 else 3;
    if (dmrs_cfg_type == 2 and dmrs_max_len == 2) return if (are_both_cws_enabled) 6 else 5;
    return -1;
}

fn pdschAntennaPortMappingTable(table_id: usize) []const PdschAntennaPortMappingData {
    return switch (table_id) {
        0 => pdsch_ant_type1_len1[0..],
        1 => pdsch_ant_type1_len2_one_cw[0..],
        2 => pdsch_ant_type1_len2_two_cw[0..],
        3 => pdsch_ant_type2_len1_one_cw[0..],
        4 => pdsch_ant_type2_len1_two_cw[0..],
        5 => pdsch_ant_type2_len2_one_cw[0..],
        6 => pdsch_ant_type2_len2_two_cw[0..],
        else => unreachable,
    };
}

pub export fn srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(
    dmrs_cfg_type: u8,
    dmrs_max_len: u8,
    are_both_cws_enabled: u8,
) callconv(.c) c_int {
    const table_id = pdschAntennaPortMappingTableId(dmrs_cfg_type, dmrs_max_len, are_both_cws_enabled != 0);
    if (table_id < 0) return -1;
    return @intCast(table_id);
}

pub export fn srsran_ran_zig_select_pdsch_antenna_port_mapping(
    dmrs_cfg_type: u8,
    dmrs_max_len: u8,
    are_both_cws_enabled: u8,
    nof_layers: u32,
    nof_dl_antenna_ports: u32,
    out_opt: ?*PdschAntennaPortMappingRow,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    out.* = std.mem.zeroes(PdschAntennaPortMappingRow);
    if (nof_layers > nof_dl_antenna_ports) return 2;
    const table_id = pdschAntennaPortMappingTableId(dmrs_cfg_type, dmrs_max_len, are_both_cws_enabled != 0);
    if (table_id < 0) return 1;
    const table = pdschAntennaPortMappingTable(@intCast(table_id));
    for (table, 0..) |row, row_idx| {
        if (@as(u32, @intCast(row.ports.len)) != nof_layers) continue;
        var max_port: u8 = 0;
        for (row.ports) |port| {
            if (port > max_port) max_port = port;
        }
        if (@as(u32, max_port) < nof_dl_antenna_ports) {
            var ports: [8]u8 = @splat(0);
            for (row.ports, 0..) |port, port_idx| {
                ports[port_idx] = port;
            }
            out.* = .{
                .nof_dmrs_cdm_groups_without_data = row.nof_cdm_groups_without_data,
                .nof_front_load_symbols = row.nof_front_load_symbols,
                .nof_ports = @intCast(row.ports.len),
                .ports = ports,
                .row_index = @intCast(row_idx),
                .table_id = @intCast(table_id),
            };
            return 0;
        }
    }
    return 3;
}

pub const UciPart2Parameter = extern struct {
    offset: u32,
    width: u32,
};

pub const UciPart2Entry = extern struct {
    nof_parameters: u32,
    parameters: [2]UciPart2Parameter,
    nof_map: u32,
    map: [16]u16,
};

fn uciPart2ExtractParameter(
    payload_words: [*]const u64,
    nof_payload_words: u32,
    payload_nof_bits: u32,
    offset: u32,
    width: u32,
) ?u32 {
    const end = @as(u64, offset) + @as(u64, width);
    if (end > payload_nof_bits) return null;
    if (width == 0) return 0;
    var value: u32 = 0;
    var k: u32 = 0;
    while (k < width) : (k += 1) {
        const bit_index = offset + k;
        const word_index = bit_index / 64;
        if (word_index >= nof_payload_words) return null;
        const word = payload_words[word_index];
        const bit: u32 = @intCast((word >> @intCast(bit_index % 64)) & 1);
        value |= bit << @intCast(width - 1 - k);
    }
    return value;
}

/// Returns 0 on success, 1 invalid input/pointer, 2 payload range error, 3 map size mismatch,
/// 4 index out of map, 5 invalid parameter width/count.
pub export fn srsran_ran_zig_uci_part2_get_size(
    payload_words_opt: ?[*]const u64,
    nof_payload_words: u32,
    payload_nof_bits: u32,
    entries_opt: ?[*]const UciPart2Entry,
    nof_entries: u32,
    out_size_opt: ?*u32,
) callconv(.c) c_int {
    const out_size = out_size_opt orelse return 1;
    if (nof_entries != 0 and entries_opt == null) return 1;
    if (nof_payload_words != 0 and payload_words_opt == null) return 1;
    if (@as(u64, payload_nof_bits) > @as(u64, nof_payload_words) * 64) return 2;

    const entries = entries_opt orelse undefined;
    const payload_words = payload_words_opt orelse undefined;
    var result: u32 = 0;
    var entry_idx: u32 = 0;
    while (entry_idx < nof_entries) : (entry_idx += 1) {
        const entry = entries[entry_idx];
        if (entry.nof_parameters > 2 or entry.nof_map > 16) return 5;
        var index: u32 = 0;
        var index_bitwidth: u32 = 0;
        var parameter_idx: u32 = 0;
        while (parameter_idx < entry.nof_parameters) : (parameter_idx += 1) {
            const parameter = entry.parameters[parameter_idx];
            if (parameter.width > 31) return 5;
            const value = uciPart2ExtractParameter(
                payload_words,
                nof_payload_words,
                payload_nof_bits,
                parameter.offset,
                parameter.width,
            ) orelse return 2;
            index = (index << @intCast(parameter.width)) | value;
            index_bitwidth += parameter.width;
            if (index_bitwidth > 31) return 5;
        }
        const expected_map_size = @as(u32, 1) << @intCast(index_bitwidth);
        if (entry.nof_map != expected_map_size) return 3;
        if (index >= entry.nof_map) return 4;
        result += entry.map[index];
    }
    out_size.* = result;
    return 0;
}

const drx_valid_long_cycle_values = [_]u64{
    10,  20,  32,  40,  60,   64,   70,   80,   128,  160,
    256, 320, 512, 640, 1024, 1280, 2048, 2560, 5120, 10240,
};

const drx_valid_on_duration_timer_values = [_]u64{
    1,  2,  3,   4,   5,   6,   8,   10,  20,  30,   40,   50,
    60, 80, 100, 200, 300, 400, 500, 600, 800, 1000, 1200, 1600,
};

const drx_valid_inactivity_timer_values = [_]u64{
    0,  1,  2,  3,   4,   5,   6,   8,   10,   20,   30,   40,
    50, 60, 80, 100, 200, 300, 500, 750, 1280, 1920, 2560,
};

const drx_valid_retx_timer_values = [_]u64{
    0, 1, 2, 4, 6, 8, 16, 24, 33, 40, 64, 80, 96, 112, 128, 160, 320,
};

pub export fn srsran_ran_zig_drx_valid_long_cycle_values(out_len_opt: ?*u32) callconv(.c) ?[*]const u64 {
    const out_len = out_len_opt orelse return null;
    out_len.* = @intCast(drx_valid_long_cycle_values.len);
    return &drx_valid_long_cycle_values;
}

pub export fn srsran_ran_zig_drx_valid_on_duration_timer_values(out_len_opt: ?*u32) callconv(.c) ?[*]const u64 {
    const out_len = out_len_opt orelse return null;
    out_len.* = @intCast(drx_valid_on_duration_timer_values.len);
    return &drx_valid_on_duration_timer_values;
}

pub export fn srsran_ran_zig_drx_valid_inactivity_timer_values(out_len_opt: ?*u32) callconv(.c) ?[*]const u64 {
    const out_len = out_len_opt orelse return null;
    out_len.* = @intCast(drx_valid_inactivity_timer_values.len);
    return &drx_valid_inactivity_timer_values;
}

pub export fn srsran_ran_zig_drx_valid_retx_timer_values(out_len_opt: ?*u32) callconv(.c) ?[*]const u64 {
    const out_len = out_len_opt orelse return null;
    out_len.* = @intCast(drx_valid_retx_timer_values.len);
    return &drx_valid_retx_timer_values;
}

const e1ap_to_ngap_cause_radio_network = [_]u8{ 0, 0, 0, 0, 25, 0, 0, 34, 30, 30, 37, 38, 28, 26, 29, 0, 0, 0, 23, 0, 0, 0, 0, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
const e1ap_to_ngap_cause_transport = [_]u8{ 0, 1, 1 };
const e1ap_to_ngap_cause_misc = [_]u8{ 0, 1, 2, 3, 5 };

/// Converts E1AP cause kind/value to NGAP cause kind/value.
/// Input kind: 0 radio network, 1 transport, 2 protocol, 3 misc.
/// Output kind: 0 NGAP radio network, 1 NGAP transport, 3 NGAP protocol, 4 NGAP misc.
/// Returns 0 on success, 1 invalid kind/value.
pub export fn srsran_ran_zig_e1ap_to_ngap_cause(
    e1ap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    switch (e1ap_kind) {
        0 => {
            if (value >= e1ap_to_ngap_cause_radio_network.len) return 1;
            out_kind.* = 0;
            out_value.* = e1ap_to_ngap_cause_radio_network[value];
        },
        1 => {
            if (value >= e1ap_to_ngap_cause_transport.len) return 1;
            out_kind.* = 1;
            out_value.* = e1ap_to_ngap_cause_transport[value];
        },
        2 => {
            out_kind.* = 3;
            out_value.* = value;
        },
        3 => {
            if (value >= e1ap_to_ngap_cause_misc.len) return 1;
            out_kind.* = 4;
            out_value.* = e1ap_to_ngap_cause_misc[value];
        },
        else => return 1,
    }
    return 0;
}

const f1ap_to_ngap_cause_radio_network = [_]u8{ 0, 21, 0, 0, 0, 25, 0, 0, 13, 0, 0, 11, 21, 0, 42, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
const f1ap_to_ngap_cause_transport = [_]u8{ 0, 1, 1, 1 };
const f1ap_to_ngap_cause_misc = [_]u8{ 0, 1, 2, 3, 5 };
const f1ap_to_nrppa_cause_protocol = [_]u8{ 0, 1, 2, 3, 4, 6, 5 };

/// Converts F1AP cause kind/value to NGAP cause kind/value.
/// Input kind: 0 radio network, 1 transport, 2 protocol, 3 misc.
/// Output kind: 0 NGAP radio network, 1 NGAP transport, 3 NGAP protocol, 4 NGAP misc.
/// Returns 0 on success, 1 invalid kind/value.
pub export fn srsran_ran_zig_f1ap_to_ngap_cause(
    f1ap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    switch (f1ap_kind) {
        0 => {
            if (value >= f1ap_to_ngap_cause_radio_network.len) return 1;
            out_kind.* = 0;
            out_value.* = f1ap_to_ngap_cause_radio_network[value];
        },
        1 => {
            if (value >= f1ap_to_ngap_cause_transport.len) return 1;
            out_kind.* = 1;
            out_value.* = f1ap_to_ngap_cause_transport[value];
        },
        2 => {
            out_kind.* = 3;
            out_value.* = value;
        },
        3 => {
            if (value >= f1ap_to_ngap_cause_misc.len) return 1;
            out_kind.* = 4;
            out_value.* = f1ap_to_ngap_cause_misc[value];
        },
        else => return 1,
    }
    return 0;
}

/// Converts F1AP cause kind/value to NRPPa cause kind/value.
/// Input kind: 0 radio network, 1 transport, 2 protocol, 3 misc.
/// Output kind: 0 NRPPa radio network, 1 NRPPa protocol, 2 NRPPa misc.
/// Returns 0 on success, 1 invalid kind/value.
pub export fn srsran_ran_zig_f1ap_to_nrppa_cause(
    f1ap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    switch (f1ap_kind) {
        0 => {
            out_kind.* = 0;
            out_value.* = 0;
        },
        1 => {
            out_kind.* = 2;
            out_value.* = 0;
        },
        2 => {
            if (value >= f1ap_to_nrppa_cause_protocol.len) return 1;
            out_kind.* = 1;
            out_value.* = f1ap_to_nrppa_cause_protocol[value];
        },
        3 => {
            out_kind.* = 2;
            out_value.* = 0;
        },
        else => return 1,
    }
    return 0;
}

pub const PrachInterval = extern struct {
    start: u8,
    stop: u8,
};

fn prachConfigIndexIntervals(frequency_range: u8, duplex_mode: u8) []const PrachInterval {
    if (duplex_mode == 0) {
        return &[_]PrachInterval{ .{ .start = 0, .stop = 108 }, .{ .start = 198, .stop = 219 } };
    }
    if (frequency_range == 0) {
        return &[_]PrachInterval{ .{ .start = 0, .stop = 87 }, .{ .start = 145, .stop = 169 } };
    }
    return &[_]PrachInterval{.{ .start = 112, .stop = 144 }};
}

pub export fn srsran_ran_zig_prach_config_index_is_valid(
    prach_cfg_idx: u8,
    frequency_range: u8,
    duplex_mode: u8,
    out_intervals_opt: ?[*]PrachInterval,
    out_capacity: u32,
    out_nof_intervals_opt: ?*u32,
) callconv(.c) c_int {
    const intervals = prachConfigIndexIntervals(frequency_range, duplex_mode);
    if (out_nof_intervals_opt) |out_nof| out_nof.* = @intCast(intervals.len);
    if (out_intervals_opt) |out_intervals| {
        const n = @min(@as(u32, @intCast(intervals.len)), out_capacity);
        var i: u32 = 0;
        while (i < n) : (i += 1) out_intervals[i] = intervals[i];
    }
    for (intervals) |range| {
        if (prach_cfg_idx >= range.start and prach_cfg_idx < range.stop) return 1;
    }
    return 0;
}

/// Returns 0 valid, 1 invalid format, 2 invalid B4 zone for FDD, 3 invalid B4 zone for TDD.
pub export fn srsran_ran_zig_prach_zero_correlation_zone_is_valid(
    zero_correlation_zone: u8,
    format: u8,
    duplex_mode: u8,
) callconv(.c) u8 {
    if (format >= 14) return 1;
    if (format == 8) {
        if (duplex_mode == 0) {
            if (zero_correlation_zone != 0 and zero_correlation_zone != 11) return 2;
        } else {
            if (zero_correlation_zone != 0 and zero_correlation_zone != 14) return 3;
        }
    }
    return 0;
}

pub export fn srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(
    nof_ssb_per_ro: u8,
    nof_cb_preambles_per_ssb: u8,
) callconv(.c) c_int {
    if (nof_ssb_per_ro <= 3) {
        if (nof_cb_preambles_per_ssb < 4 or nof_cb_preambles_per_ssb > 64 or nof_cb_preambles_per_ssb % 4 != 0) return 0;
    } else if (nof_ssb_per_ro == 4) {
        if (nof_cb_preambles_per_ssb < 4 or nof_cb_preambles_per_ssb > 32 or nof_cb_preambles_per_ssb % 4 != 0) return 0;
    } else if (nof_ssb_per_ro == 5) {
        if (nof_cb_preambles_per_ssb < 1 or nof_cb_preambles_per_ssb > 16) return 0;
    } else if (nof_ssb_per_ro == 6) {
        if (nof_cb_preambles_per_ssb < 1 or nof_cb_preambles_per_ssb > 8) return 0;
    } else if (nof_ssb_per_ro == 7) {
        if (nof_cb_preambles_per_ssb < 1 or nof_cb_preambles_per_ssb > 4) return 0;
    }
    return 1;
}

/// Returns 0 valid, 1 invalid format, 2 root sequence index out of range.
pub export fn srsran_ran_zig_prach_root_sequence_index_is_valid(
    prach_root_seq_idx: u32,
    format: u8,
    out_max_opt: ?*u32,
) callconv(.c) c_int {
    if (format >= 14) return 1;
    const max_idx: u32 = if (format < 4) 837 else 137;
    if (out_max_opt) |out_max| out_max.* = max_idx;
    if (prach_root_seq_idx > max_idx) return 2;
    return 0;
}

pub const CsiReportRiLiCqiCriSizes = extern struct {
    ri: u32,
    li: u32,
    wideband_cqi_first_tb: u32,
    wideband_cqi_second_tb: u32,
    subband_diff_cqi_first_tb: u32,
    subband_diff_cqi_second_tb: u32,
    cri: u32,
};

fn csiReportNofCsiRsAntennaPorts(codebook: u8) u32 {
    return switch (codebook) {
        0 => 1,
        1 => 2,
        2 => 4,
        else => 0,
    };
}

fn csiReportLog2Ceil(value: u32) u32 {
    return srsran_ran_zig_log2_ceil(value);
}

/// Returns 0 success, 1 invalid RI restriction, 2 invalid CSI-RS resource count.
pub export fn srsran_ran_zig_get_ri_li_cqi_cri_sizes(
    pmi_codebook: u8,
    ri_restriction_count: u32,
    ri: u8,
    nof_csi_rs_resources: u32,
    out_opt: ?*CsiReportRiLiCqiCriSizes,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    out.* = std.mem.zeroes(CsiReportRiLiCqiCriSizes);
    if (pmi_codebook >= 3) return 0;
    const ports = csiReportNofCsiRsAntennaPorts(pmi_codebook);
    if (ports == 1) {
        out.ri = 0;
    } else {
        if (ri_restriction_count == 0) return 1;
        const raw_ri_bits = csiReportLog2Ceil(ri_restriction_count);
        if (ports == 2) {
            out.ri = @min(@as(u32, 1), raw_ri_bits);
        } else if (ports == 4) {
            out.ri = @min(@as(u32, 2), raw_ri_bits);
        } else {
            out.ri = raw_ri_bits;
        }
    }

    if (ports == 1) {
        out.li = 0;
    } else if (ports == 2) {
        out.li = csiReportLog2Ceil(ri);
    } else {
        out.li = @min(@as(u32, 2), csiReportLog2Ceil(ri));
    }

    out.wideband_cqi_first_tb = 4;
    out.wideband_cqi_second_tb = if (ri > 4) 4 else 0;
    out.subband_diff_cqi_first_tb = 2;
    out.subband_diff_cqi_second_tb = if (ri > 4) 2 else 0;

    if (nof_csi_rs_resources < 1 or nof_csi_rs_resources > 64) return 2;
    out.cri = csiReportLog2Ceil(nof_csi_rs_resources);
    return 0;
}

/// Returns 0 success, 2 invalid RI for two-port codebook, 3 unhandled TypeI 4-port mode1 case.
pub export fn srsran_ran_zig_csi_report_get_size_pmi(
    codebook: u8,
    ri: u8,
    out_size_opt: ?*u32,
) callconv(.c) c_int {
    const out_size = out_size_opt orelse return 1;
    out_size.* = 0;
    if (codebook == 1) {
        if (ri > 2) return 2;
        out_size.* = if (ri == 2) 1 else 2;
        return 0;
    }
    if (codebook == 2) {
        if (ri == 1) {
            out_size.* = 5;
            return 0;
        }
        if (ri == 2) {
            out_size.* = 5;
            return 0;
        }
        if (ri == 3 or ri == 4) {
            out_size.* = 4;
            return 0;
        }
        return 3;
    }
    return 0;
}

/// Checks whether PRACH slots fit in full UL slots of a TDD pattern.
/// Returns 0 on success; 1 if a PRACH slot is not full UL (writes failed interval start/stop);
/// 2 for invalid input.
pub export fn srsran_ran_zig_prach_fits_in_tdd_pattern(
    tdd_cfg_opt: ?*const TddConfig,
    prach_slots_opt: ?[*]const u8,
    nof_prach_slots: u32,
    nof_slots_per_ref_slot: u32,
    start_slot_pusch_scs: u32,
    prach_length_slots: u32,
    out_start_opt: ?*u32,
    out_stop_opt: ?*u32,
) callconv(.c) c_int {
    const tdd_cfg = tdd_cfg_opt orelse return 2;
    if (nof_prach_slots != 0 and prach_slots_opt == null) return 2;
    if (prach_slots_opt == null and nof_prach_slots == 0) return 0;
    const out_start = out_start_opt orelse return 2;
    const out_stop = out_stop_opt orelse return 2;
    const prach_slots = prach_slots_opt.?;
    var slot_idx: u32 = 0;
    while (slot_idx < nof_prach_slots) : (slot_idx += 1) {
        const ref_slot_index = prach_slots[slot_idx];
        const start_slot_index = @as(u32, ref_slot_index) * nof_slots_per_ref_slot + start_slot_pusch_scs;
        var prach_slot_idx: u32 = 0;
        while (prach_slot_idx < prach_length_slots) : (prach_slot_idx += 1) {
            const slot_index = start_slot_index + prach_slot_idx;
            const nof_symbols = srsran_ran_zig_tdd_nof_active_symbols(tdd_cfg, slot_index, 0, 0);
            if (nof_symbols != 14) {
                out_start.* = start_slot_index;
                out_stop.* = start_slot_index + prach_length_slots;
                return 1;
            }
        }
    }
    return 0;
}

/// Returns CSI PUCCH Part 1 report size (worst rank), matching get_csi_report_pucch_size.
/// Returns same error codes as srsran_ran_zig_get_ri_li_cqi_cri_sizes, plus 3 for null output.
pub export fn srsran_ran_zig_csi_report_pucch_part1_size(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    out_size_opt: ?*u32,
) callconv(.c) c_int {
    const out_size = out_size_opt orelse return 3;
    out_size.* = 0;
    if (quantities >= 3) return 0;
    const ports = csiReportNofCsiRsAntennaPorts(pmi_codebook);
    var max_size: u32 = 0;
    var ri: u8 = 1;
    while (ri <= ports) : (ri += 1) {
        var sizes: CsiReportRiLiCqiCriSizes = undefined;
        const rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
            pmi_codebook,
            ri_restriction_count,
            ri,
            nof_csi_rs_resources,
            &sizes,
        );
        if (rc != 0) return rc;
        var count = sizes.cri + sizes.ri;
        if (quantities == 2) count += sizes.li;
        if (quantities == 0 or quantities == 2) {
            var pmi_size: u32 = 0;
            const pmi_rc = srsran_ran_zig_csi_report_get_size_pmi(pmi_codebook, ri, &pmi_size);
            if (pmi_rc == 2) return 4;
            if (pmi_rc == 3) return 5;
            count += pmi_size;
        }
        count += sizes.wideband_cqi_first_tb + sizes.wideband_cqi_second_tb;
        if (count > max_size) max_size = count;
    }
    out_size.* = max_size;
    return 0;
}

pub const CsiReportPuschSizeResult = extern struct {
    part1_size: u32,
    has_part2_entry: u32,
    parameter_offset: u32,
    parameter_width: u32,
    nof_map: u32,
    map: [16]u16,
    part2_min_size: u32,
    part2_max_size: u32,
};

fn csiReportPuschPart1Size(quantities: u8, sizes: CsiReportRiLiCqiCriSizes) u32 {
    if (quantities == 0 or quantities == 1 or quantities == 2) {
        return sizes.cri + sizes.ri + sizes.wideband_cqi_first_tb;
    }
    return 0;
}

fn csiReportPuschPart2Size(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    ri: u8,
) struct { rc: c_int, size: u32 } {
    var sizes: CsiReportRiLiCqiCriSizes = undefined;
    const rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        ri_restriction_count,
        ri,
        nof_csi_rs_resources,
        &sizes,
    );
    if (rc != 0) return .{ .rc = rc, .size = 0 };
    var part2_size: u32 = 0;
    if (quantities == 0 or quantities == 1 or quantities == 2) {
        part2_size += sizes.wideband_cqi_second_tb;
    }
    if (quantities == 2) {
        part2_size += sizes.li;
    }
    if (quantities == 0 or quantities == 2) {
        var pmi_size: u32 = 0;
        const pmi_rc = srsran_ran_zig_csi_report_get_size_pmi(pmi_codebook, ri, &pmi_size);
        if (pmi_rc == 2) return .{ .rc = 4, .size = 0 };
        if (pmi_rc == 3) return .{ .rc = 5, .size = 0 };
        part2_size += pmi_size;
    }
    return .{ .rc = 0, .size = part2_size };
}

/// Computes CSP PUSCH report size, including UCI Part 2 correspondence entry/table.
pub export fn srsran_ran_zig_csi_report_pusch_size(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_mask: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    out_opt: ?*CsiReportPuschSizeResult,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    out.* = std.mem.zeroes(CsiReportPuschSizeResult);
    const ports = csiReportNofCsiRsAntennaPorts(pmi_codebook);
    var part1_sizes: CsiReportRiLiCqiCriSizes = undefined;
    const rc1 = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        ri_restriction_count,
        1,
        nof_csi_rs_resources,
        &part1_sizes,
    );
    if (rc1 != 0) return rc1;
    out.part1_size = csiReportPuschPart1Size(quantities, part1_sizes);
    if (ports == 1 or (quantities != 2 and quantities != 0)) return 0;

    out.has_part2_entry = 1;
    out.parameter_offset = part1_sizes.cri;
    out.parameter_width = part1_sizes.ri;
    var i_rank: u8 = 1;
    while (i_rank <= ports) : (i_rank += 1) {
        const bit_index: u3 = @intCast(i_rank - 1);
        if (((ri_restriction_mask >> bit_index) & 1) == 0) continue;
        const part2 = csiReportPuschPart2Size(
            pmi_codebook,
            quantities,
            ri_restriction_count,
            nof_csi_rs_resources,
            i_rank,
        );
        if (part2.rc != 0) return part2.rc;
        out.map[out.nof_map] = @intCast(part2.size);
        out.nof_map += 1;
    }
    if (out.nof_map != 0) {
        var min_size: u32 = out.map[0];
        var max_size: u32 = out.map[0];
        var i: u32 = 1;
        while (i < out.nof_map) : (i += 1) {
            min_size = @min(min_size, @as(u32, out.map[i]));
            max_size = @max(max_size, @as(u32, out.map[i]));
        }
        out.part2_min_size = min_size;
        out.part2_max_size = max_size;
    }
    return 0;
}

fn csiExtractBits(raw_bits: u64, start: u32, nof_bits: u32) u32 {
    if (nof_bits == 0) return 0;
    var value: u32 = 0;
    var bit_index: u32 = 0;
    while (bit_index < nof_bits) : (bit_index += 1) {
        const raw_pos = start + bit_index;
        if (((raw_bits >> @intCast(raw_pos)) & 1) != 0) {
            value |= @as(u32, 1) << @intCast(nof_bits - 1 - bit_index);
        }
    }
    return value;
}

/// Returns 0 success, 1 range error.
pub export fn srsran_ran_zig_csi_report_extract_bits(
    raw_bits: u64,
    packed_size: u32,
    start: u32,
    nof_bits: u32,
    out_opt: ?*u32,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    if (nof_bits > 32) return 1;
    if (@as(u64, start) + @as(u64, nof_bits) > packed_size) return 1;
    out.* = csiExtractBits(raw_bits, start, nof_bits);
    return 0;
}

pub const CsiPmiTypeIUnpackResult = extern struct {
    i_1_1: u32,
    i_1_3: u32,
    i_2: u32,
    has_i_1_3: u32,
    field_size: u32,
};

/// Returns 0 success, 2 packed size mismatch, 3 invalid/unhandled RI.
pub export fn srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(
    raw_bits: u64,
    packed_size: u32,
    ri: u8,
    out_opt: ?*CsiPmiTypeIUnpackResult,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    out.* = std.mem.zeroes(CsiPmiTypeIUnpackResult);
    var i13_width: u32 = 0;
    var i2_width: u32 = 1;
    var has_i13 = false;
    if (ri == 1) {
        i2_width = 2;
    } else if (ri == 2) {
        i13_width = 1;
        i2_width = 1;
        has_i13 = true;
    } else if (ri == 3 or ri == 4) {
        i13_width = 0;
        i2_width = 1;
        has_i13 = true;
    } else {
        return 3;
    }
    var count: u32 = 0;
    const i_1_1 = csiExtractBits(raw_bits, count, 3);
    count += 3;
    const i_1_3 = csiExtractBits(raw_bits, count, i13_width);
    count += i13_width;
    const i_2 = csiExtractBits(raw_bits, count, i2_width);
    count += i2_width;
    out.field_size = count;
    if (count != packed_size) return 2;
    out.i_1_1 = i_1_1;
    out.i_1_3 = i_1_3;
    out.i_2 = i_2;
    out.has_i_1_3 = if (has_i13) 1 else 0;
    return 0;
}

/// Unpacks RI given packed RI bits and RI restriction mask. Returns 0 success, 1 packed RI out of bounds.
pub export fn srsran_ran_zig_csi_report_unpack_ri(
    raw_bits: u64,
    packed_size: u32,
    restriction_mask: u8,
    restriction_count: u32,
    out_ri_opt: ?*u8,
    out_packed_ri_opt: ?*u32,
) callconv(.c) c_int {
    const out_ri = out_ri_opt orelse return 1;
    const out_packed_ri = out_packed_ri_opt orelse return 1;
    if (packed_size == 0) {
        out_ri.* = 1;
        out_packed_ri.* = 0;
        return 0;
    }
    if (packed_size > 32) return 1;
    const packed_ri = csiExtractBits(raw_bits, 0, packed_size);
    out_packed_ri.* = packed_ri;
    if (packed_ri >= restriction_count) return 1;
    var seen: u32 = 0;
    var bit_pos: u32 = 0;
    while (bit_pos < 8) : (bit_pos += 1) {
        if (((restriction_mask >> @intCast(bit_pos)) & 1) != 0) {
            if (seen == packed_ri) {
                out_ri.* = @intCast(bit_pos + 1);
                return 0;
            }
            seen += 1;
        }
    }
    return 1;
}

fn csiReportPucchSizeForRi(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    ri: u8,
) struct { rc: c_int, size: u32 } {
    var sizes: CsiReportRiLiCqiCriSizes = undefined;
    const rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        ri_restriction_count,
        ri,
        nof_csi_rs_resources,
        &sizes,
    );
    if (rc != 0) return .{ .rc = rc, .size = 0 };
    var count: u32 = sizes.cri + sizes.ri;
    if (quantities == 2) count += sizes.li;
    if (quantities == 0 or quantities == 2) {
        var pmi_size: u32 = 0;
        const pmi_rc = srsran_ran_zig_csi_report_get_size_pmi(pmi_codebook, ri, &pmi_size);
        if (pmi_rc == 2) return .{ .rc = 4, .size = 0 };
        if (pmi_rc == 3) return .{ .rc = 5, .size = 0 };
        count += pmi_size;
    }
    if (quantities == 0 or quantities == 1 or quantities == 2) {
        count += sizes.wideband_cqi_first_tb + sizes.wideband_cqi_second_tb;
    }
    return .{ .rc = 0, .size = count };
}

/// Size of CSI PUCCH report for a specific rank (excluding padding).
pub export fn srsran_ran_zig_csi_report_pucch_size_for_ri(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    ri: u8,
    out_size_opt: ?*u32,
) callconv(.c) c_int {
    const out_size = out_size_opt orelse return 3;
    const res = csiReportPucchSizeForRi(pmi_codebook, quantities, ri_restriction_count, nof_csi_rs_resources, ri);
    if (res.rc != 0) return res.rc;
    out_size.* = res.size;
    return 0;
}

/// Validates PUCCH CSI payload size and packed RI range.
/// Returns 0 with out_valid set to 0/1; nonzero on invalid config/calculation error.
pub export fn srsran_ran_zig_csi_report_validate_pucch_payload(
    raw_bits: u64,
    packed_size: u32,
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    out_valid_opt: ?*u32,
) callconv(.c) c_int {
    const out_valid = out_valid_opt orelse return 3;
    out_valid.* = 0;
    var expected_size: u32 = 0;
    const rc = srsran_ran_zig_csi_report_pucch_part1_size(
        pmi_codebook,
        quantities,
        ri_restriction_count,
        nof_csi_rs_resources,
        &expected_size,
    );
    if (rc != 0) return rc;
    if (packed_size != expected_size) return 0;
    var sizes: CsiReportRiLiCqiCriSizes = undefined;
    const rc2 = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        ri_restriction_count,
        1,
        nof_csi_rs_resources,
        &sizes,
    );
    if (rc2 != 0) return rc2;
    const ri_packed = csiExtractBits(raw_bits, sizes.cri, sizes.ri);
    if (ri_packed >= ri_restriction_count) return 0;
    out_valid.* = 1;
    return 0;
}

pub const CsiReportPucchUnpackResult = extern struct {
    cri: u32,
    ri: u32,
    has_li: u32,
    li: u32,
    has_first_tb_cqi: u32,
    first_tb_cqi: u32,
    has_second_tb_cqi: u32,
    second_tb_cqi: u32,
    has_pmi: u32,
    pmi_kind: u32,
    pmi_two: u32,
    pmi_i_1_1: u32,
    pmi_i_1_3: u32,
    pmi_has_i_1_3: u32,
    pmi_i_2: u32,
    packed_ri: u32,
    part1_size: u32,
    size_without_padding: u32,
    final_count: u32,
};

/// Unpacks a PUCCH CSI report following TS38.212 Table 6.3.1.1.2-7.
/// Returns 0 success; 2 padding assertion, 3 final count mismatch, 4 packed RI out of bounds,
/// 10+rc internal field-size errors, 40+rc PMI errors, 50 invalid PMI codebook.
pub export fn srsran_ran_zig_csi_report_unpack_pucch(
    raw_bits: u64,
    packed_size: u32,
    pmi_codebook: u8,
    quantities: u8,
    restriction_mask: u8,
    restriction_count: u32,
    nof_csi_rs_resources: u32,
    out_opt: ?*CsiReportPucchUnpackResult,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    out.* = std.mem.zeroes(CsiReportPucchUnpackResult);
    var part1_size: u32 = 0;
    const size_rc = srsran_ran_zig_csi_report_pucch_part1_size(
        pmi_codebook,
        quantities,
        restriction_count,
        nof_csi_rs_resources,
        &part1_size,
    );
    if (size_rc != 0) return 10 + size_rc;
    if (packed_size != part1_size) return 6;
    out.part1_size = part1_size;

    var sizes: CsiReportRiLiCqiCriSizes = undefined;
    const sizes_rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        restriction_count,
        1,
        nof_csi_rs_resources,
        &sizes,
    );
    if (sizes_rc != 0) return 10 + sizes_rc;

    var count: u32 = 0;
    var cri: u32 = 0;
    if (sizes.cri > 0) cri = csiExtractBits(raw_bits, count, sizes.cri);
    out.cri = cri;
    count += sizes.cri;

    var ri: u8 = 1;
    if (sizes.ri > 0) {
        const packed_ri = csiExtractBits(raw_bits, count, sizes.ri);
        out.packed_ri = packed_ri;
        if (packed_ri >= restriction_count) return 4;
        var seen: u32 = 0;
        var bit_pos: u32 = 0;
        var found = false;
        while (bit_pos < 8) : (bit_pos += 1) {
            if (((restriction_mask >> @intCast(bit_pos)) & 1) != 0) {
                if (seen == packed_ri) {
                    ri = @intCast(bit_pos + 1);
                    found = true;
                    break;
                }
                seen += 1;
            }
        }
        if (!found) return 4;
    }
    out.ri = ri;
    count += sizes.ri;

    if (quantities == 2) {
        var sizes_ri: CsiReportRiLiCqiCriSizes = undefined;
        const rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
            pmi_codebook,
            restriction_count,
            ri,
            nof_csi_rs_resources,
            &sizes_ri,
        );
        if (rc != 0) return 10 + rc;
        var li: u32 = 0;
        if (sizes_ri.li != 0) li = csiExtractBits(raw_bits, count, sizes_ri.li);
        out.has_li = 1;
        out.li = li;
        count += sizes_ri.li;
    }

    const size_ri = csiReportPucchSizeForRi(pmi_codebook, quantities, restriction_count, nof_csi_rs_resources, ri);
    if (size_ri.rc != 0) return 10 + size_ri.rc;
    out.size_without_padding = size_ri.size;
    if (part1_size < size_ri.size) return 2;
    count += part1_size - size_ri.size;

    if (quantities == 0 or quantities == 2) {
        var pmi_size: u32 = 0;
        const pmi_rc = srsran_ran_zig_csi_report_get_size_pmi(pmi_codebook, ri, &pmi_size);
        if (pmi_rc != 0) return 40 + pmi_rc;
        if (pmi_size != 0) {
            out.has_pmi = 1;
            if (pmi_codebook == 1) {
                out.pmi_kind = 0;
                out.pmi_two = csiExtractBits(raw_bits, count, pmi_size);
            } else if (pmi_codebook == 2) {
                out.pmi_kind = 1;
                const shifted = raw_bits >> @intCast(count);
                var pmi_res: CsiPmiTypeIUnpackResult = undefined;
                const rc = srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(shifted, pmi_size, ri, &pmi_res);
                if (rc != 0) return 40 + rc;
                out.pmi_i_1_1 = pmi_res.i_1_1;
                out.pmi_i_1_3 = pmi_res.i_1_3;
                out.pmi_has_i_1_3 = pmi_res.has_i_1_3;
                out.pmi_i_2 = pmi_res.i_2;
            } else {
                return 50;
            }
            count += pmi_size;
        }
    }

    if (quantities == 0 or quantities == 1 or quantities == 2) {
        out.has_first_tb_cqi = 1;
        out.first_tb_cqi = csiExtractBits(raw_bits, count, sizes.wideband_cqi_first_tb);
        count += sizes.wideband_cqi_first_tb;
        if (sizes.wideband_cqi_second_tb != 0) {
            out.has_second_tb_cqi = 1;
            out.second_tb_cqi = csiExtractBits(raw_bits, count, sizes.wideband_cqi_second_tb);
            count += sizes.wideband_cqi_second_tb;
        }
    }

    out.final_count = count;
    if (count != part1_size) return 3;
    return 0;
}

const ngap_to_f1ap_cause_radio_network = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
const ngap_to_f1ap_cause_transport = [_]u8{ 1, 0 };
const ngap_to_f1ap_cause_misc = [_]u8{ 4, 4, 4, 4, 4, 4 };
const ngap_to_e1ap_cause_radio_network = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
const ngap_to_e1ap_cause_transport = [_]u8{ 1, 0 };
const ngap_to_e1ap_cause_misc = [_]u8{ 4, 4, 4, 4, 4, 4 };

fn ngapToXapCause(
    ngap_kind: u8,
    value: u8,
    normal_release_value: u8,
    radio_network_table: []const u8,
    transport_table: []const u8,
    misc_table: []const u8,
    out_kind: *u8,
    out_value: *u8,
) c_int {
    switch (ngap_kind) {
        0 => {
            if (value >= radio_network_table.len) return 1;
            out_kind.* = 0;
            out_value.* = radio_network_table[value];
        },
        1 => {
            if (value >= transport_table.len) return 1;
            out_kind.* = 1;
            out_value.* = transport_table[value];
        },
        2 => {
            switch (value) {
                0 => {
                    out_kind.* = 0;
                    out_value.* = normal_release_value;
                },
                1 => {
                    out_kind.* = 0;
                    out_value.* = 0;
                },
                2 => {
                    out_kind.* = 0;
                    out_value.* = normal_release_value;
                },
                3 => {
                    out_kind.* = 0;
                    out_value.* = 0;
                },
                else => return 1,
            }
        },
        3 => {
            out_kind.* = 2;
            out_value.* = value;
        },
        4 => {
            if (value >= misc_table.len) return 1;
            out_kind.* = 3;
            out_value.* = misc_table[value];
        },
        else => return 1,
    }
    return 0;
}

/// Converts NGAP cause kind/value to F1AP cause kind/value.
/// Input kind: 0 radio network, 1 transport, 2 NAS, 3 protocol, 4 misc.
/// Output kind: 0 F1AP radio network, 1 F1AP transport, 2 F1AP protocol, 3 F1AP misc.
pub export fn srsran_ran_zig_ngap_to_f1ap_cause(
    ngap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    return ngapToXapCause(
        ngap_kind,
        value,
        10,
        &ngap_to_f1ap_cause_radio_network,
        &ngap_to_f1ap_cause_transport,
        &ngap_to_f1ap_cause_misc,
        out_kind,
        out_value,
    );
}

/// Converts NGAP cause kind/value to E1AP cause kind/value.
pub export fn srsran_ran_zig_ngap_to_e1ap_cause(
    ngap_kind: u8,
    value: u8,
    out_kind_opt: ?*u8,
    out_value_opt: ?*u8,
) callconv(.c) c_int {
    const out_kind = out_kind_opt orelse return 1;
    const out_value = out_value_opt orelse return 1;
    return ngapToXapCause(
        ngap_kind,
        value,
        20,
        &ngap_to_e1ap_cause_radio_network,
        &ngap_to_e1ap_cause_transport,
        &ngap_to_e1ap_cause_misc,
        out_kind,
        out_value,
    );
}

pub const PrecodingComplex = extern struct {
    real: f32,
    imag: f32,
};

pub const PrecodingMatrix = extern struct {
    nof_layers: u32,
    nof_ports: u32,
    coef: [16]PrecodingComplex,
};

fn precodingSetCoef(m: *PrecodingMatrix, layer: u32, port: u32, re: f32, im: f32) void {
    m.coef[layer * m.nof_ports + port] = .{ .real = re, .imag = im };
}

pub export fn srsran_ran_zig_make_one_layer_one_port(
    nof_ports: u32,
    selected_i_port: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (selected_i_port >= nof_ports) return 1;
    if (nof_ports > 4) return 2;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 1;
    out.nof_ports = nof_ports;
    precodingSetCoef(out, 0, selected_i_port, 1.0, 0.0);
    return 0;
}

pub export fn srsran_ran_zig_make_one_layer_all_ports(
    nof_ports: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (nof_ports < 1 or nof_ports > 4) return 1;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 1;
    out.nof_ports = nof_ports;
    const weight: f32 = 1.0 / @sqrt(@as(f32, @floatFromInt(nof_ports)));
    var port: u32 = 0;
    while (port < nof_ports) : (port += 1) {
        precodingSetCoef(out, 0, port, weight, 0.0);
    }
    return 0;
}

pub export fn srsran_ran_zig_make_identity(
    nof_streams: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (nof_streams < 1 or nof_streams > 4) return 1;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = nof_streams;
    out.nof_ports = nof_streams;
    const weight: f32 = 1.0 / @sqrt(@as(f32, @floatFromInt(nof_streams)));
    var layer: u32 = 0;
    while (layer < nof_streams) : (layer += 1) {
        precodingSetCoef(out, layer, layer, weight, 0.0);
    }
    return 0;
}

pub export fn srsran_ran_zig_make_one_layer_two_ports(
    i_codebook: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    const sqrt_1_2: f32 = 0.7071067811865475244;
    const table = [_][2]PrecodingComplex{
        .{ .{ .real = sqrt_1_2, .imag = 0.0 }, .{ .real = sqrt_1_2, .imag = 0.0 } },
        .{ .{ .real = sqrt_1_2, .imag = 0.0 }, .{ .real = 0.0, .imag = sqrt_1_2 } },
        .{ .{ .real = sqrt_1_2, .imag = 0.0 }, .{ .real = -sqrt_1_2, .imag = 0.0 } },
        .{ .{ .real = sqrt_1_2, .imag = 0.0 }, .{ .real = 0.0, .imag = -sqrt_1_2 } },
    };
    if (i_codebook >= table.len) return 1;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 1;
    out.nof_ports = 2;
    precodingSetCoef(out, 0, 0, table[i_codebook][0].real, table[i_codebook][0].imag);
    precodingSetCoef(out, 0, 1, table[i_codebook][1].real, table[i_codebook][1].imag);
    return 0;
}

pub export fn srsran_ran_zig_make_two_layer_two_ports(
    i_codebook: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (i_codebook >= 2) return 1;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 2;
    out.nof_ports = 2;
    precodingSetCoef(out, 0, 0, 0.5, 0.0);
    precodingSetCoef(out, 0, 1, 0.5, 0.0);
    if (i_codebook == 0) {
        precodingSetCoef(out, 1, 0, 0.5, 0.0);
        precodingSetCoef(out, 1, 1, -0.5, 0.0);
    } else {
        precodingSetCoef(out, 1, 0, 0.0, 0.5);
        precodingSetCoef(out, 1, 1, 0.0, -0.5);
    }
    return 0;
}

fn precodingCreateHorizontalBeam(
    beam: *[2]PrecodingComplex,
    phase_increment_rad: f32,
    initial_phase_rad: f32,
    scaling: f32,
) void {
    const phase_cos: f32 = @cos(phase_increment_rad);
    const phase_sin: f32 = @sin(phase_increment_rad);
    var cur_re: f32 = scaling * @cos(initial_phase_rad);
    var cur_im: f32 = scaling * @sin(initial_phase_rad);
    var i: u32 = 0;
    while (i < 2) : (i += 1) {
        beam[i] = .{ .real = cur_re, .imag = cur_im };
        const next_re = cur_re * phase_cos - cur_im * phase_sin;
        const next_im = cur_re * phase_sin + cur_im * phase_cos;
        cur_re = next_re;
        cur_im = next_im;
    }
}

fn precodingPhaseIncrement(beam_id: u32) f32 {
    const pi_f64: f64 = 3.14159265358979323846;
    return @floatCast(@as(f64, 2.0) * pi_f64 * @as(f64, @floatFromInt(beam_id)) / 8.0);
}

fn precodingPolPhase(pol_shift_id: u32) f32 {
    const pi2_f64: f64 = 1.57079632679489661923;
    return @floatCast(pi2_f64 * @as(f64, @floatFromInt(pol_shift_id)));
}

fn precodingPolPhasePlusPi(pol_phase_shift_rad: f32) f32 {
    const pi_f64: f64 = 3.14159265358979323846;
    return @floatCast(@as(f64, pol_phase_shift_rad) + pi_f64);
}

fn precodingSetFourPortLayer(
    out: *PrecodingMatrix,
    layer: u32,
    beam_azimuth_id: u32,
    phase_increment_rad: f32,
    pol_phase_shift_rad: f32,
    scaling: f32,
) void {
    var beam: [2]PrecodingComplex = undefined;
    precodingCreateHorizontalBeam(&beam, phase_increment_rad, 0.0, scaling);
    precodingSetCoef(out, layer, 0, beam[0].real, beam[0].imag);
    precodingSetCoef(out, layer, 1, beam[1].real, beam[1].imag);
    _ = beam_azimuth_id;
    precodingCreateHorizontalBeam(&beam, phase_increment_rad, pol_phase_shift_rad, scaling);
    precodingSetCoef(out, layer, 2, beam[0].real, beam[0].imag);
    precodingSetCoef(out, layer, 3, beam[1].real, beam[1].imag);
}

pub export fn srsran_ran_zig_make_one_layer_four_ports_type1_sp_mode1(
    beam_azimuth_id: u32,
    pol_shift_id: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (beam_azimuth_id >= 8) return 1;
    if (pol_shift_id >= 4) return 2;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 1;
    out.nof_ports = 4;
    const scaling: f32 = 0.5;
    precodingSetFourPortLayer(
        out,
        0,
        beam_azimuth_id,
        precodingPhaseIncrement(beam_azimuth_id),
        precodingPolPhase(pol_shift_id),
        scaling,
    );
    return 0;
}

pub export fn srsran_ran_zig_make_two_layer_four_ports_type1_sp_mode1(
    beam_azimuth_id: u32,
    beam_offset_id: u32,
    pol_shift_id: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 4;
    if (beam_azimuth_id >= 8) return 1;
    if (beam_offset_id >= 2) return 2;
    if (pol_shift_id >= 2) return 3;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 2;
    out.nof_ports = 4;
    const pi_f64: f64 = 3.14159265358979323846;
    const sqrt1_2: f64 = 0.70710678118654752440;
    const scaling: f32 = @floatCast(0.5 * sqrt1_2);
    const pol_phase = precodingPolPhase(pol_shift_id);
    precodingSetFourPortLayer(out, 0, beam_azimuth_id, precodingPhaseIncrement(beam_azimuth_id), pol_phase, scaling);
    const k1: u32 = if (beam_offset_id == 0) 0 else 4;
    const phase1 = precodingPhaseIncrement(beam_azimuth_id + k1);
    const pol1: f32 = @floatCast(@as(f64, pol_phase) + pi_f64);
    precodingSetFourPortLayer(out, 1, beam_azimuth_id + k1, phase1, pol1, scaling);
    return 0;
}

pub export fn srsran_ran_zig_make_three_layer_four_ports_type1_sp(
    beam_azimuth_id: u32,
    pol_shift_id: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (beam_azimuth_id >= 8) return 1;
    if (pol_shift_id >= 2) return 2;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 3;
    out.nof_ports = 4;
    const scaling: f32 = 1.0 / @sqrt(@as(f32, 12.0));
    const pol_phase = precodingPolPhase(pol_shift_id);
    const phase0 = precodingPhaseIncrement(beam_azimuth_id);
    const phase1 = precodingPhaseIncrement(beam_azimuth_id + 4);
    const pol1 = precodingPolPhasePlusPi(pol_phase);
    precodingSetFourPortLayer(out, 0, beam_azimuth_id, phase0, pol_phase, scaling);
    precodingSetFourPortLayer(out, 2, beam_azimuth_id, phase0, pol1, scaling);
    precodingSetFourPortLayer(out, 1, beam_azimuth_id + 4, phase1, pol_phase, scaling);
    return 0;
}

pub export fn srsran_ran_zig_make_four_layer_four_ports_type1_sp(
    beam_azimuth_id: u32,
    pol_shift_id: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (beam_azimuth_id >= 8) return 1;
    if (pol_shift_id >= 2) return 2;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 4;
    out.nof_ports = 4;
    const scaling: f32 = 0.25;
    const pol_phase = precodingPolPhase(pol_shift_id);
    const phase0 = precodingPhaseIncrement(beam_azimuth_id);
    const phase1 = precodingPhaseIncrement(beam_azimuth_id + 4);
    const pol1 = precodingPolPhasePlusPi(pol_phase);
    precodingSetFourPortLayer(out, 0, beam_azimuth_id, phase0, pol_phase, scaling);
    precodingSetFourPortLayer(out, 2, beam_azimuth_id, phase0, pol1, scaling);
    precodingSetFourPortLayer(out, 1, beam_azimuth_id + 4, phase1, pol_phase, scaling);
    precodingSetFourPortLayer(out, 3, beam_azimuth_id + 4, phase1, pol1, scaling);
    return 0;
}

const PrachConfigEntry = struct {
    index: u8,
    format: u8,
    x: u32,
    y: []const u8,
    slots: []const u8,
    starting_symbol: u8,
    nof_prach_slots_within_subframe: u8,
    nof_occasions_within_slot: u8,
    duration: u8,
};

const prach_cfg_fr1_paired = [_]PrachConfigEntry{
    .{ .index = 0, .format = 0, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 1, .format = 0, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 2, .format = 0, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 3, .format = 0, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 4, .format = 0, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 5, .format = 0, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 6, .format = 0, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 7, .format = 0, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 8, .format = 0, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 9, .format = 0, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 10, .format = 0, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 11, .format = 0, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 12, .format = 0, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 13, .format = 0, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 14, .format = 0, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 15, .format = 0, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 16, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 17, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 18, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 19, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 20, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 21, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 22, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 23, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 5, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 24, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 25, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 2, 4, 6, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 26, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 27, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 28, .format = 1, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 29, .format = 1, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 30, .format = 1, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 31, .format = 1, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 32, .format = 1, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 33, .format = 1, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 34, .format = 1, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 35, .format = 1, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 36, .format = 1, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 37, .format = 1, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 38, .format = 1, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 39, .format = 1, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 40, .format = 1, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 41, .format = 1, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 42, .format = 1, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 43, .format = 1, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 44, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 45, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 46, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 47, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 48, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 49, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 50, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 51, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 5, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 52, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 53, .format = 2, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 54, .format = 2, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 55, .format = 2, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 56, .format = 2, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 57, .format = 2, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{5}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 58, .format = 2, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 59, .format = 2, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{5}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 60, .format = 3, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 61, .format = 3, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 62, .format = 3, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 63, .format = 3, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 64, .format = 3, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 65, .format = 3, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 66, .format = 3, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 67, .format = 3, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 68, .format = 3, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 69, .format = 3, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 70, .format = 3, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 71, .format = 3, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 72, .format = 3, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 73, .format = 3, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 74, .format = 3, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 75, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 76, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 77, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 78, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 79, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 80, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 81, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 82, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 5, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 83, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 84, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 2, 4, 6, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 85, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 86, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 87, .format = 4, .x = 16, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 88, .format = 4, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 89, .format = 4, .x = 8, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 90, .format = 4, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 91, .format = 4, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 92, .format = 4, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 93, .format = 4, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 94, .format = 4, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 95, .format = 4, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 96, .format = 4, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 97, .format = 4, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 98, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 99, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 100, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 101, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 102, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 103, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 104, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 105, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 2, 4, 6, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 106, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 107, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 117, .format = 5, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 2, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 118, .format = 5, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 119, .format = 5, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 2, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 120, .format = 5, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 121, .format = 5, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 122, .format = 5, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 123, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 2, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 124, .format = 5, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 125, .format = 5, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 126, .format = 5, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 127, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 128, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 129, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 130, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 131, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 132, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 133, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 134, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 2, 4, 6, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 135, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 136, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 147, .format = 6, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 148, .format = 6, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 149, .format = 6, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 150, .format = 6, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 151, .format = 6, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 152, .format = 6, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 153, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 2, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 154, .format = 6, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 155, .format = 6, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 156, .format = 6, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 157, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 158, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 159, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 160, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 161, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 162, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 163, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 164, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 2, 4, 6, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 165, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 166, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 198, .format = 8, .x = 16, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 199, .format = 8, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 200, .format = 8, .x = 8, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 201, .format = 8, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 202, .format = 8, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 203, .format = 8, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 204, .format = 8, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 205, .format = 8, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 206, .format = 8, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 207, .format = 8, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 208, .format = 8, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 209, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 210, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 211, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 212, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 213, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 214, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 215, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 216, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 2, 4, 6, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 217, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 218, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 219, .format = 9, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 220, .format = 9, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 221, .format = 9, .x = 4, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 222, .format = 9, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 223, .format = 9, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 224, .format = 9, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 225, .format = 9, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 226, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 227, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 228, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 229, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 230, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 231, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 232, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 233, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 2, 4, 6, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 234, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 235, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
};

const prach_cfg_fr1_unpaired = [_]PrachConfigEntry{
    .{ .index = 0, .format = 0, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 1, .format = 0, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 2, .format = 0, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 3, .format = 0, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 4, .format = 0, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 5, .format = 0, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 6, .format = 0, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 7, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 8, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{8}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 9, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 10, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{6}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 11, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{5}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 12, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 13, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{3}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 14, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{2}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 15, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 16, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 17, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 18, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 19, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 20, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 21, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 22, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 23, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 24, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 25, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 6, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 26, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 27, .format = 0, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 28, .format = 1, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 29, .format = 1, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 30, .format = 1, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 31, .format = 1, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 32, .format = 1, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 33, .format = 1, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 34, .format = 2, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{6}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 35, .format = 2, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{6}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 36, .format = 2, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{6}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 37, .format = 2, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{6}, .starting_symbol = 7, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 38, .format = 2, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{6}, .starting_symbol = 7, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 39, .format = 2, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{6}, .starting_symbol = 7, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 40, .format = 3, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 41, .format = 3, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 42, .format = 3, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 43, .format = 3, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 44, .format = 3, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 45, .format = 3, .x = 2, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 46, .format = 3, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 47, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 48, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{8}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 49, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 50, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{6}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 51, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{5}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 52, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 53, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{3}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 54, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{2}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 55, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 56, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 6 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 57, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 58, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 8 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 59, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 60, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 61, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 62, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 63, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 64, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 65, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 4, 6, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 66, .format = 3, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 0, .nof_occasions_within_slot = 0, .duration = 0 },
    .{ .index = 67, .format = 4, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 68, .format = 4, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 69, .format = 4, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 70, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 71, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 72, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 73, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 74, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 75, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 76, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 2, 3, 4, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 77, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 78, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 79, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 80, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 81, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 82, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 83, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 84, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 85, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 86, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 87, .format = 5, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 88, .format = 5, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 89, .format = 5, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 90, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 91, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 92, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 9, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 4 },
    .{ .index = 93, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 9, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 4 },
    .{ .index = 94, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 95, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 2, 3, 4, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 96, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{2}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 97, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 98, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 99, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 100, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 9, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 4 },
    .{ .index = 101, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 102, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 103, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 104, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 105, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 9, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 4 },
    .{ .index = 106, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 107, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 108, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 109, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 9, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 4 },
    .{ .index = 110, .format = 6, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 111, .format = 6, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 112, .format = 6, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 113, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 114, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 115, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 116, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 117, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 118, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 2, 3, 4, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 119, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{2}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 120, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 121, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 122, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 123, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 124, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 125, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 2, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 126, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 127, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 128, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 129, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 130, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 131, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 132, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 145, .format = 8, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 146, .format = 8, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 147, .format = 8, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 148, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 149, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 150, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 151, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 152, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 153, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 154, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 2, 3, 4, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 155, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{1}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 156, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{2}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 157, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{4}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 158, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{7}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 159, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 160, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 161, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 162, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 163, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 164, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 165, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 166, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 167, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 168, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 169, .format = 9, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 170, .format = 9, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 171, .format = 9, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 172, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{9}, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 173, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 174, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 175, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 176, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 177, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 178, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 2, 3, 4, 7, 8, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 179, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 180, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 181, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{9}, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 182, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 8, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 183, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 184, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 9 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 185, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 186, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 4, 8, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 187, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 188, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
};

const prach_cfg_fr2_unpaired = [_]PrachConfigEntry{
    .{ .index = 0, .format = 4, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 1, .format = 4, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 2, .format = 4, .x = 8, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 3, .format = 4, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 4, .format = 4, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 5, .format = 4, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 6, .format = 4, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 7, .format = 4, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 8, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 9, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 10, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 11, .format = 4, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 12, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 19, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 13, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 14, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 24, 29, 34, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 15, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 16, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 17, 19, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 17, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 18, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 19, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 20, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7, 9, 11, 13 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 21, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 22, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 23, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 24, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 13, 14, 15, 29, 30, 31, 37, 38, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 25, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 26, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 27, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 6, .duration = 2 },
    .{ .index = 28, .format = 4, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 29, .format = 5, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 30, .format = 5, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 31, .format = 5, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 32, .format = 5, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 33, .format = 5, .x = 8, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 34, .format = 5, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 35, .format = 5, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 36, .format = 5, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 37, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 38, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 39, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 40, .format = 5, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 41, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 19, 39 }, .starting_symbol = 5, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 4 },
    .{ .index = 42, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 43, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 24, 29, 34, 39 }, .starting_symbol = 5, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 4 },
    .{ .index = 44, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 5, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 4 },
    .{ .index = 45, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 17, 19, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 46, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 47, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 48, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 5, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 4 },
    .{ .index = 49, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 50, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7, 9, 11, 13 }, .starting_symbol = 5, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 4 },
    .{ .index = 51, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7, 9, 11, 13 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 52, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 5, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 4 },
    .{ .index = 53, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 54, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 13, 14, 15, 29, 30, 31, 37, 38, 39 }, .starting_symbol = 5, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 4 },
    .{ .index = 55, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 5, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 4 },
    .{ .index = 56, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 57, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 4 },
    .{ .index = 58, .format = 5, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39 }, .starting_symbol = 5, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 4 },
    .{ .index = 59, .format = 6, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 60, .format = 6, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 61, .format = 6, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 62, .format = 6, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 63, .format = 6, .x = 8, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 64, .format = 6, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 65, .format = 6, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 66, .format = 6, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 67, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 68, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 69, .format = 6, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 70, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 19, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 71, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 72, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 11, 13 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 73, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 24, 29, 34, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 74, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 75, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 17, 19, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 76, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 77, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 78, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 79, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 80, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7, 9, 11, 13 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 81, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7, 9, 11, 13 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 82, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 83, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 84, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 13, 14, 15, 29, 30, 31, 37, 38, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 85, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 86, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 87, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 2, .duration = 6 },
    .{ .index = 88, .format = 6, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39 }, .starting_symbol = 7, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 6 },
    .{ .index = 112, .format = 8, .x = 16, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 113, .format = 8, .x = 16, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 114, .format = 8, .x = 8, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 115, .format = 8, .x = 8, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 116, .format = 8, .x = 8, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 117, .format = 8, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 118, .format = 8, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 119, .format = 8, .x = 4, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 120, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 121, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 122, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 123, .format = 8, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 124, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 19, 39 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 125, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 17, 19, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 126, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 24, 29, 34, 39 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 127, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 128, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 129, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 130, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 131, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 132, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 133, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 11, 13, 15, 17, 19 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 134, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7, 9, 11, 13 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 135, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 136, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 137, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 13, 14, 15, 29, 30, 31, 37, 38, 39 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 138, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 139, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 140, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 141, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 142, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 143, .format = 8, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39 }, .starting_symbol = 2, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 1, .duration = 12 },
    .{ .index = 144, .format = 9, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 145, .format = 9, .x = 16, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 146, .format = 9, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 147, .format = 9, .x = 8, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 148, .format = 9, .x = 8, .y = &[_]u8{ 1, 2 }, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 149, .format = 9, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 150, .format = 9, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 151, .format = 9, .x = 4, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 152, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 153, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 154, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 155, .format = 9, .x = 2, .y = &[_]u8{1}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 156, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 19, 39 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 157, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 158, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 24, 29, 34, 39 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 159, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 160, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 17, 19, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 161, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 9, 19, 29, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 162, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 163, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 7, 15, 23, 31, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 164, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 165, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 5, 7, 9, 11, 13 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 166, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 167, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 4, 9, 14, 19, 24, 29, 34, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 168, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 13, 14, 15, 29, 30, 31, 37, 38, 39 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 2, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 169, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
    .{ .index = 170, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 3, 7, 11, 15, 19, 23, 27, 31, 35, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 171, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35, 37, 39 }, .starting_symbol = 0, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 7, .duration = 2 },
    .{ .index = 172, .format = 9, .x = 1, .y = &[_]u8{0}, .slots = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39 }, .starting_symbol = 8, .nof_prach_slots_within_subframe = 1, .nof_occasions_within_slot = 3, .duration = 2 },
};

pub const PrachConfigurationZig = extern struct {
    format: u8,
    x: u32,
    y: [2]u8,
    nof_y: u32,
    slots: [40]u8,
    nof_slots: u32,
    starting_symbol: u8,
    nof_prach_slots_within_subframe: u8,
    nof_occasions_within_slot: u8,
    duration: u8,
};

fn prachFillReserved(out: *PrachConfigurationZig) void {
    out.* = std.mem.zeroes(PrachConfigurationZig);
    out.format = 14;
    out.x = 0xFFFFFFFF;
}

fn prachFillEntry(out: *PrachConfigurationZig, entry: PrachConfigEntry) void {
    out.* = std.mem.zeroes(PrachConfigurationZig);
    out.format = entry.format;
    out.x = entry.x;
    out.nof_y = @intCast(entry.y.len);
    for (entry.y, 0..) |v, i| out.y[i] = v;
    out.nof_slots = @intCast(entry.slots.len);
    for (entry.slots, 0..) |v, i| out.slots[i] = v;
    out.starting_symbol = entry.starting_symbol;
    out.nof_prach_slots_within_subframe = entry.nof_prach_slots_within_subframe;
    out.nof_occasions_within_slot = entry.nof_occasions_within_slot;
    out.duration = entry.duration;
}

pub export fn srsran_ran_zig_prach_configuration_get(
    frequency_range: u8,
    duplex_mode: u8,
    prach_config_index: u8,
    out_opt: ?*PrachConfigurationZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    const table: []const PrachConfigEntry = if (frequency_range == 0 and (duplex_mode == 0 or duplex_mode == 3))
        prach_cfg_fr1_paired[0..]
    else if (frequency_range == 0 and duplex_mode == 1)
        prach_cfg_fr1_unpaired[0..]
    else if (frequency_range == 1 and duplex_mode == 1)
        prach_cfg_fr2_unpaired[0..]
    else {
        prachFillReserved(out);
        return 0;
    };
    for (table) |entry| {
        if (entry.index == prach_config_index) {
            prachFillEntry(out, entry);
            return 0;
        }
    }
    prachFillReserved(out);
    return 0;
}

const cb_zero = PrecodingComplex{ .real = 0.0, .imag = 0.0 };
const cb_dot5 = PrecodingComplex{ .real = 0.5, .imag = 0.0 };
const cb_dot5j = PrecodingComplex{ .real = 0.0, .imag = 0.5 };
const cb_dot25 = PrecodingComplex{ .real = 0.25, .imag = 0.0 };
const cb_dot25j = PrecodingComplex{ .real = 0.0, .imag = 0.25 };
const cb_sqrt1_2 = PrecodingComplex{ .real = 0.7071067811865475244, .imag = 0.0 };
const cb_sqrt1_2j = PrecodingComplex{ .real = 0.0, .imag = 0.7071067811865475244 };
const cb_sqrt1_8 = PrecodingComplex{ .real = 0.3535533905932737622, .imag = 0.0 };
const cb_sqrt1_8j = PrecodingComplex{ .real = 0.0, .imag = 0.3535533905932737622 };
const cb_sqrt1_12 = PrecodingComplex{ .real = 0.2886751345948129, .imag = 0.0 };
const cb_sqrt1_12j = PrecodingComplex{ .real = 0.0, .imag = 0.2886751345948129 };
const cb_neg_dot5 = PrecodingComplex{ .real = -0.5, .imag = -0.0 };
const cb_neg_dot5j = PrecodingComplex{ .real = -0.0, .imag = -0.5 };
const cb_neg_dot25 = PrecodingComplex{ .real = -0.25, .imag = -0.0 };
const cb_neg_dot25j = PrecodingComplex{ .real = -0.0, .imag = -0.25 };
const cb_neg_sqrt1_2 = PrecodingComplex{ .real = -0.7071067811865475244, .imag = -0.0 };
const cb_neg_sqrt1_2j = PrecodingComplex{ .real = -0.0, .imag = -0.7071067811865475244 };
const cb_neg_sqrt1_8 = PrecodingComplex{ .real = -0.3535533905932737622, .imag = -0.0 };
const cb_neg_sqrt1_8j = PrecodingComplex{ .real = -0.0, .imag = -0.3535533905932737622 };
const cb_neg_sqrt1_12 = PrecodingComplex{ .real = -0.2886751345948129, .imag = -0.0 };
const cb_neg_sqrt1_12j = PrecodingComplex{ .real = -0.0, .imag = -0.2886751345948129 };

fn tpmiCodebookMatrix(comptime layers: u32, comptime ports: u32, comptime coefs: []const PrecodingComplex) PrecodingMatrix {
    var m = std.mem.zeroes(PrecodingMatrix);
    m.nof_layers = layers;
    m.nof_ports = ports;
    for (coefs, 0..) |c, i| {
        m.coef[i] = c;
    }
    return m;
}

const tpmi_codebook_1layer_2port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_zero }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_zero, cb_sqrt1_2 }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_sqrt1_2 }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_neg_sqrt1_2 }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_sqrt1_2j }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_neg_sqrt1_2j }),
};
const tpmi_codebook_1layer_4port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_dot5, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_dot5, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_neg_dot5, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_dot5j, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_neg_dot5j, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_neg_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_dot5, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_dot5j, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_neg_dot5, cb_neg_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_neg_dot5j, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5j, cb_dot5, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5j, cb_dot5j, cb_neg_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5j, cb_neg_dot5, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5j, cb_neg_dot5j, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5, cb_dot5, cb_neg_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5, cb_dot5j, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5, cb_neg_dot5, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5, cb_neg_dot5j, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5j, cb_dot5, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5j, cb_dot5j, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5j, cb_neg_dot5, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5j, cb_neg_dot5j, cb_neg_dot5 }),
};
const tpmi_codebook_2layer_2port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(2, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_zero, cb_zero, cb_sqrt1_2 }),
    tpmiCodebookMatrix(2, 2, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_dot5, cb_neg_dot5 }),
    tpmiCodebookMatrix(2, 2, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_dot5j, cb_neg_dot5j }),
};
const tpmi_codebook_2layer_4port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_dot5, cb_zero, cb_zero, cb_neg_dot5j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_dot5, cb_zero, cb_zero, cb_dot5j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_neg_dot5j, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_neg_dot5j, cb_zero, cb_zero, cb_neg_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_neg_dot5, cb_zero, cb_zero, cb_neg_dot5j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_neg_dot5, cb_zero, cb_zero, cb_dot5j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_dot5j, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_dot5j, cb_zero, cb_zero, cb_neg_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8j, cb_neg_sqrt1_8j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8j, cb_sqrt1_8j, cb_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8j, cb_neg_sqrt1_8j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8j, cb_sqrt1_8j, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_neg_sqrt1_8, cb_sqrt1_8 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8, cb_neg_sqrt1_8, cb_neg_sqrt1_8j, cb_sqrt1_8j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8, cb_neg_sqrt1_8 }),
};
const tpmi_codebook_3layer_4port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_neg_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_neg_sqrt1_12 }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12j, cb_sqrt1_12j, cb_neg_sqrt1_12j, cb_sqrt1_12j, cb_neg_sqrt1_12j, cb_neg_sqrt1_12j }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12 }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12j, cb_sqrt1_12j, cb_neg_sqrt1_12j, cb_neg_sqrt1_12j, cb_sqrt1_12j, cb_sqrt1_12j }),
};
const tpmi_codebook_4layer_4port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_zero, cb_zero, cb_zero, cb_zero, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_zero, cb_zero, cb_zero, cb_zero, cb_sqrt1_8, cb_neg_sqrt1_8 }),
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_zero, cb_zero, cb_zero, cb_zero, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_zero, cb_zero, cb_zero, cb_zero, cb_sqrt1_8j, cb_neg_sqrt1_8j }),
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_dot25, cb_dot25, cb_dot25, cb_dot25, cb_dot25, cb_neg_dot25, cb_dot25, cb_neg_dot25, cb_dot25, cb_dot25, cb_neg_dot25, cb_neg_dot25, cb_dot25, cb_neg_dot25, cb_neg_dot25, cb_dot25 }),
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_dot25, cb_dot25, cb_dot25, cb_dot25, cb_dot25, cb_neg_dot25, cb_dot25, cb_neg_dot25, cb_dot25j, cb_dot25j, cb_neg_dot25j, cb_neg_dot25j, cb_dot25j, cb_neg_dot25j, cb_neg_dot25j, cb_dot25j }),
};

const TpmiCf = PrecodingComplex;

inline fn tpmiCfAdd(a: TpmiCf, b: TpmiCf) TpmiCf {
    return .{ .real = a.real + b.real, .imag = a.imag + b.imag };
}
inline fn tpmiCfSub(a: TpmiCf, b: TpmiCf) TpmiCf {
    return .{ .real = a.real - b.real, .imag = a.imag - b.imag };
}
inline fn tpmiCfMul(a: TpmiCf, b: TpmiCf) TpmiCf {
    return .{
        .real = a.real * b.real - a.imag * b.imag,
        .imag = a.real * b.imag + a.imag * b.real,
    };
}
inline fn tpmiCfConj(a: TpmiCf) TpmiCf {
    return .{ .real = a.real, .imag = -a.imag };
}
inline fn tpmiCfScale(a: TpmiCf, s: f32) TpmiCf {
    return .{ .real = a.real * s, .imag = a.imag * s };
}
inline fn tpmiCfAbsSq(a: TpmiCf) f32 {
    return a.real * a.real + a.imag * a.imag;
}
inline fn tpmiToDb(value: f32) f32 {
    return 10.0 * @log10(value);
}
inline fn tpmiZero() TpmiCf {
    return .{ .real = 0.0, .imag = 0.0 };
}

pub const TpmiLayerInfo = extern struct {
    tpmi: u32,
    avg_sinr_db: f32,
    sinr_db_layer: [4]f32,
    nof_layers: u32,
};

pub const TpmiSelectInfo = extern struct {
    nof_layers: u32,
    layers: [4]TpmiLayerInfo,
};

fn tpmiProductChannelWeight(
    nof_rx: u32,
    h: *const [4][4]TpmiCf,
    weights: *const PrecodingMatrix,
    out: *[4][4]TpmiCf,
) void {
    const nof_tx_ports = weights.nof_ports;
    const nof_layers = weights.nof_layers;
    out.* = std.mem.zeroes([4][4]TpmiCf);
    var layer: u32 = 0;
    while (layer < nof_layers) : (layer += 1) {
        var rx: u32 = 0;
        while (rx < nof_rx) : (rx += 1) {
            var sum: TpmiCf = tpmiZero();
            var tx: u32 = 0;
            while (tx < nof_tx_ports) : (tx += 1) {
                sum = tpmiCfAdd(sum, tpmiCfMul(h[rx][tx], weights.coef[tx * nof_layers + layer]));
            }
            out[layer][rx] = sum;
        }
    }
}

fn tpmiGramChannelMatrix(comptime N: u32, out: *[4][4]TpmiCf, h: *const [4][4]TpmiCf, nof_rx: u32) void {
    var i: u32 = 0;
    while (i < N) : (i += 1) {
        var j: u32 = 0;
        while (j < N) : (j += 1) {
            var sum: TpmiCf = tpmiZero();
            var k: u32 = 0;
            while (k < nof_rx) : (k += 1) {
                sum = tpmiCfAdd(sum, tpmiCfMul(h[i][k], tpmiCfConj(h[j][k])));
            }
            out[j][i] = sum;
        }
    }
}

fn tpmiSubchannelMatrix(
    comptime N: u32,
    out: *[4][4]TpmiCf,
    in: *const [4][4]TpmiCf,
    skip_row: u32,
    skip_col: u32,
) void {
    var row_count: u32 = 0;
    var row: u32 = 0;
    while (row < N) : (row += 1) {
        if (row == skip_row) continue;
        var col_count: u32 = 0;
        var col: u32 = 0;
        while (col < N) : (col += 1) {
            if (col == skip_col) continue;
            out[col_count][row_count] = in[col][row];
            col_count += 1;
        }
        row_count += 1;
    }
}

fn tpmiDetChannelMatrix(comptime N: u32, in: *const [4][4]TpmiCf) TpmiCf {
    if (N == 1) {
        return in[0][0];
    }
    if (N == 2) {
        return tpmiCfSub(tpmiCfMul(in[0][0], in[1][1]), tpmiCfMul(in[0][1], in[1][0]));
    }
    if (N == 3) {
        const t0 = tpmiCfMul(in[0][0], tpmiCfSub(tpmiCfMul(in[1][1], in[2][2]), tpmiCfMul(in[1][2], in[2][1])));
        const t1 = tpmiCfMul(in[0][1], tpmiCfSub(tpmiCfMul(in[1][2], in[2][0]), tpmiCfMul(in[2][2], in[1][0])));
        const t2 = tpmiCfMul(in[0][2], tpmiCfSub(tpmiCfMul(in[1][0], in[2][1]), tpmiCfMul(in[1][1], in[2][0])));
        return tpmiCfAdd(tpmiCfAdd(t0, t1), t2);
    }
    var sub = std.mem.zeroes([4][4]TpmiCf);
    var sum: TpmiCf = tpmiZero();
    var sign: f32 = 1.0;
    var i: u32 = 0;
    while (i < N) : (i += 1) {
        tpmiSubchannelMatrix(N, &sub, in, i, 0);
        const subdet = tpmiDetChannelMatrix(N - 1, &sub);
        sum = tpmiCfAdd(sum, tpmiCfMul(tpmiCfScale(in[0][i], sign), subdet));
        sign *= -1.0;
    }
    return sum;
}

fn tpmiCalculateMeanLayerSinr(
    comptime N: u32,
    channel_weights: *const [4][4]TpmiCf,
    nof_rx: u32,
    noise_variance: f32,
    out: *[4]f32,
) void {
    var gram = std.mem.zeroes([4][4]TpmiCf);
    tpmiGramChannelMatrix(N, &gram, channel_weights, nof_rx);
    var i: u32 = 0;
    while (i < N) : (i += 1) {
        gram[i][i].real += noise_variance;
    }
    const det = tpmiDetChannelMatrix(N, &gram).real;
    var inv_diag = std.mem.zeroes([4]f32);
    var temp_sub = std.mem.zeroes([4][4]TpmiCf);
    i = 0;
    while (i < N) : (i += 1) {
        tpmiSubchannelMatrix(N, &temp_sub, &gram, i, i);
        inv_diag[i] = tpmiDetChannelMatrix(N - 1, &temp_sub).real / det;
    }
    i = 0;
    while (i < N) : (i += 1) {
        out[i] = 1.0 / (inv_diag[i] * noise_variance) - 1.0;
    }
}

fn tpmiSelect1Layer(
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    nof_tx: u32,
    noise_variance: f32,
    codebook_subset: u32,
) TpmiLayerInfo {
    var codebook: []const PrecodingMatrix = undefined;
    var tpmi_end: u32 = 0;
    if (nof_tx == 2) {
        codebook = tpmi_codebook_1layer_2port[0..];
        if (codebook_subset == 2) {
            tpmi_end = 2;
        } else if (codebook_subset == 0 or codebook_subset == 1) {
            tpmi_end = @intCast(codebook.len);
        }
    } else {
        codebook = tpmi_codebook_1layer_4port[0..];
        if (codebook_subset == 0) {
            tpmi_end = @intCast(codebook.len);
        } else if (codebook_subset == 1) {
            tpmi_end = 12;
        } else if (codebook_subset == 2) {
            tpmi_end = 4;
        }
    }
    var best_sinr: f32 = -std.math.inf(f32);
    var best_tpmi: u32 = 0;
    var tpmi: u32 = 0;
    while (tpmi != tpmi_end) : (tpmi += 1) {
        const weights = &codebook[tpmi];
        var signal_power: f32 = 0.0;
        var rx: u32 = 0;
        while (rx < nof_rx) : (rx += 1) {
            var sum: TpmiCf = tpmiZero();
            var tx: u32 = 0;
            while (tx < nof_tx) : (tx += 1) {
                const w = weights.coef[tx * weights.nof_layers];
                const coeff = h[rx][tx];
                sum = tpmiCfAdd(sum, tpmiCfMul(coeff, w));
            }
            signal_power += tpmiCfAbsSq(sum);
        }
        const sinr = signal_power / noise_variance;
        if (sinr > best_sinr) {
            best_sinr = sinr;
            best_tpmi = tpmi;
        }
    }
    const sinr_db = tpmiToDb(best_sinr);
    var info = std.mem.zeroes(TpmiLayerInfo);
    info.tpmi = best_tpmi;
    info.avg_sinr_db = sinr_db;
    info.sinr_db_layer[0] = sinr_db;
    info.nof_layers = 1;
    return info;
}

fn tpmiSelectMultiLayer(
    comptime N: u32,
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    noise_variance: f32,
    codebook: []const PrecodingMatrix,
    tpmi_end: u32,
) TpmiLayerInfo {
    var best_sinr_layer = std.mem.zeroes([4]f32);
    var best_sinr: f32 = -std.math.inf(f32);
    var best_tpmi: u32 = 0;
    var tpmi: u32 = 0;
    while (tpmi != tpmi_end) : (tpmi += 1) {
        const weights = &codebook[tpmi];
        var channel_weights = std.mem.zeroes([4][4]TpmiCf);
        tpmiProductChannelWeight(nof_rx, h, weights, &channel_weights);
        var layer_sinr = std.mem.zeroes([4]f32);
        tpmiCalculateMeanLayerSinr(N, &channel_weights, nof_rx, noise_variance, &layer_sinr);
        var sum: f32 = 0.0;
        var i: u32 = 0;
        while (i < N) : (i += 1) {
            sum += layer_sinr[i];
        }
        const avg_sinr = sum / @as(f32, @floatFromInt(N));
        if (avg_sinr > best_sinr) {
            best_sinr_layer = layer_sinr;
            best_sinr = avg_sinr;
            best_tpmi = tpmi;
        }
    }
    var info = std.mem.zeroes(TpmiLayerInfo);
    info.tpmi = best_tpmi;
    info.avg_sinr_db = tpmiToDb(best_sinr);
    var i: u32 = 0;
    while (i < N) : (i += 1) {
        info.sinr_db_layer[i] = tpmiToDb(best_sinr_layer[i]);
    }
    info.nof_layers = N;
    return info;
}

fn tpmiSelect2Layer(
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    nof_tx: u32,
    noise_variance: f32,
    codebook_subset: u32,
) TpmiLayerInfo {
    var codebook: []const PrecodingMatrix = undefined;
    var tpmi_end: u32 = 0;
    if (nof_tx == 2) {
        codebook = tpmi_codebook_2layer_2port[0..];
        if (codebook_subset == 2) {
            tpmi_end = 1;
        } else if (codebook_subset == 0 or codebook_subset == 1) {
            tpmi_end = @intCast(codebook.len);
        }
    } else {
        codebook = tpmi_codebook_2layer_4port[0..];
        if (codebook_subset == 0) {
            tpmi_end = @intCast(codebook.len);
        } else if (codebook_subset == 1) {
            tpmi_end = 14;
        } else if (codebook_subset == 2) {
            tpmi_end = 6;
        }
    }
    return tpmiSelectMultiLayer(2, h, nof_rx, noise_variance, codebook, tpmi_end);
}

fn tpmiSelect3Layer(
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    noise_variance: f32,
    codebook_subset: u32,
) TpmiLayerInfo {
    const codebook = tpmi_codebook_3layer_4port[0..];
    var tpmi_end: u32 = 0;
    if (codebook_subset == 0) {
        tpmi_end = @intCast(codebook.len);
    } else if (codebook_subset == 1) {
        tpmi_end = 3;
    } else if (codebook_subset == 2) {
        tpmi_end = 1;
    }
    return tpmiSelectMultiLayer(3, h, nof_rx, noise_variance, codebook, tpmi_end);
}

fn tpmiSelect4Layer(
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    noise_variance: f32,
    codebook_subset: u32,
) TpmiLayerInfo {
    const codebook = tpmi_codebook_4layer_4port[0..];
    var tpmi_end: u32 = 0;
    if (codebook_subset == 0) {
        tpmi_end = @intCast(codebook.len);
    } else if (codebook_subset == 1) {
        tpmi_end = 3;
    } else if (codebook_subset == 2) {
        tpmi_end = 1;
    }
    return tpmiSelectMultiLayer(4, h, nof_rx, noise_variance, codebook, tpmi_end);
}

pub export fn srsran_ran_zig_pusch_tpmi_select(
    nof_rx_ports: u32,
    nof_tx_ports: u32,
    channel_opt: ?[*]const TpmiCf,
    noise_variance: f32,
    max_rank: u32,
    codebook_subset: u32,
    out_opt: ?*TpmiSelectInfo,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    out.* = std.mem.zeroes(TpmiSelectInfo);
    if (nof_rx_ports < 1 or nof_rx_ports > 4 or nof_tx_ports < 1 or nof_tx_ports > 4) return 2;
    const channel = channel_opt orelse return 1;
    var h = std.mem.zeroes([4][4]TpmiCf);
    var rx: u32 = 0;
    while (rx < nof_rx_ports) : (rx += 1) {
        var tx: u32 = 0;
        while (tx < nof_tx_ports) : (tx += 1) {
            h[rx][tx] = channel[rx * 4 + tx];
        }
    }
    var max_nof_layers = @min(nof_tx_ports, nof_rx_ports);
    max_nof_layers = @min(max_nof_layers, max_rank);
    var count: u32 = 0;
    if (max_nof_layers >= 1) {
        out.layers[count] = tpmiSelect1Layer(&h, nof_rx_ports, nof_tx_ports, noise_variance, codebook_subset);
        count += 1;
    }
    if (max_nof_layers >= 2) {
        out.layers[count] = tpmiSelect2Layer(&h, nof_rx_ports, nof_tx_ports, noise_variance, codebook_subset);
        count += 1;
    }
    if (max_nof_layers >= 3 and nof_tx_ports == 4 and nof_rx_ports == 4) {
        out.layers[count] = tpmiSelect3Layer(&h, nof_rx_ports, noise_variance, codebook_subset);
        count += 1;
    }
    if (max_nof_layers >= 4 and nof_tx_ports == 4 and nof_rx_ports == 4) {
        out.layers[count] = tpmiSelect4Layer(&h, nof_rx_ports, noise_variance, codebook_subset);
        count += 1;
    }
    out.nof_layers = count;
    return 0;
}
