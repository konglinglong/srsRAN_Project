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
