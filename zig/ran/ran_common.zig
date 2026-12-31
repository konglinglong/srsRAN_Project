// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub export fn srsran_ran_zig_tbs_scaling_factor(scaling: c_uint) callconv(.c) f32 {
    return tbs_impl.scalingFactor(scaling);
}

pub export fn srsran_ran_zig_tbs_table_find(nof_info_prime: c_uint) callconv(.c) c_uint {
    return tbs_impl.tableFind(nof_info_prime);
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
    return tbs_impl.calculate(
        nof_symb_sh,
        nof_dmrs_prb,
        nof_oh_prb,
        modulation_order,
        target_code_rate,
        nof_layers,
        tb_scaling_field,
        n_prb,
    );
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

pub fn prachPuschScs() struct { nof_rb_ra: u32, k_bar: u32 } {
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

pub const RESERVED_CYCLIC_SHIFTS: u16 = 430;
pub const cs_1_25_unrestricted = [_]u16{ 0, 13, 15, 18, 22, 26, 32, 38, 46, 59, 76, 93, 119, 167, 279, 419 };
pub const cs_1_25_type_a = [_]u16{ 15, 18, 22, 26, 32, 38, 46, 55, 68, 82, 100, 128, 158, 202, 237, RESERVED_CYCLIC_SHIFTS };
pub const cs_1_25_type_b = [_]u16{ 15, 18, 22, 26, 32, 38, 46, 55, 68, 82, 100, 118, 137, RESERVED_CYCLIC_SHIFTS, RESERVED_CYCLIC_SHIFTS, RESERVED_CYCLIC_SHIFTS };
pub const cs_5_unrestricted = [_]u16{ 0, 13, 26, 33, 38, 41, 49, 55, 64, 76, 93, 119, 139, 209, 279, 419 };
pub const cs_5_type_a = [_]u16{ 36, 57, 72, 81, 89, 94, 103, 112, 121, 132, 137, 152, 173, 195, 216, 237 };
pub const cs_5_type_b = [_]u16{ 36, 57, 60, 63, 65, 68, 71, 77, 81, 85, 97, 109, 122, 137, RESERVED_CYCLIC_SHIFTS, RESERVED_CYCLIC_SHIFTS };
pub const cs_other_unrestricted = [_]u16{ 0, 2, 4, 6, 8, 10, 12, 13, 15, 17, 19, 23, 27, 34, 46, 69 };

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

pub const beta_harq_ack_values = [_]f32{ 1.0, 2.0, 2.5, 3.125, 4.0, 5.0, 6.25, 8.0, 10.0, 12.625, 15.875, 20.0, 31.0, 50.0, 80.0, 126.0 };
pub const beta_csi_values = [_]f32{ 1.125, 1.25, 1.375, 1.625, 1.75, 2.0, 2.25, 2.5, 2.875, 3.125, 3.5, 4.0, 5.0, 6.25, 8.0, 10.0, 12.625, 15.875, 20.0 };

pub export fn srsran_ran_zig_beta_harq_ack(idx: c_uint) callconv(.c) f32 {
    return beta_harq_ack_values[idx];
}

pub export fn srsran_ran_zig_beta_csi(idx: c_uint) callconv(.c) f32 {
    return beta_csi_values[idx];
}

pub const QosEntry = struct {
    five_qi: u16,
    res_type: c_int,
    priority: u8,
    pdb: u32,
    per_scalar: u8,
    per_exp: u8,
    avg: ?u32,
    max_burst: ?u16,
};

pub const qos_entries = [_]QosEntry{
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

pub fn fillQos(entry: QosEntry, out: ?*QosMapping) void {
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

pub fn uciNofCodeblocks(message_length: u32, codeword_length: u32) u32 {
    if (((message_length >= 360) and (codeword_length >= 1088)) or (message_length >= 1013)) return 2;
    return 1;
}

pub fn uciCrcSize(payload_size: u32) u32 {
    if (payload_size < 12) return 0;
    if (payload_size < 20) return 6;
    return 11;
}

pub fn uciNofCrcBits(message_length: u32, codeword_length: u32) u32 {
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

pub fn pdcchUeY(A_p: u32, D: u32, rnti: u32, n: u32) u32 {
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

pub const McsEntry = tbs_impl.McsEntry;
pub const McsConfig = tbs_impl.McsConfig;
pub const pusch_mcs_table1_tp = [_]McsEntry{
    .{ .mod = 0, .rate = 240.000000 }, .{ .mod = 0, .rate = 314.000000 }, .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 },
    .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 }, .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 },
    .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 2, .rate = 679.000000 }, .{ .mod = 4, .rate = 340.000000 }, .{ .mod = 4, .rate = 378.000000 },
    .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 }, .{ .mod = 4, .rate = 616.000000 },
    .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 6, .rate = 466.000000 }, .{ .mod = 6, .rate = 517.000000 }, .{ .mod = 6, .rate = 567.000000 },
    .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 719.000000 }, .{ .mod = 6, .rate = 772.000000 },
    .{ .mod = 6, .rate = 822.000000 }, .{ .mod = 6, .rate = 873.000000 }, .{ .mod = 6, .rate = 910.000000 }, .{ .mod = 6, .rate = 948.000000 },
    .{ .mod = 0, .rate = 0.000000 },   .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
};
pub const pusch_mcs_table2_tp = [_]McsEntry{
    .{ .mod = 0, .rate = 60.000000 },  .{ .mod = 0, .rate = 80.000000 },  .{ .mod = 0, .rate = 100.000000 }, .{ .mod = 0, .rate = 128.000000 },
    .{ .mod = 0, .rate = 156.000000 }, .{ .mod = 0, .rate = 198.000000 }, .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 157.000000 },
    .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 },
    .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 }, .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 2, .rate = 679.000000 },
    .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 },
    .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 4, .rate = 699.000000 }, .{ .mod = 4, .rate = 772.000000 },
    .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 772.000000 },
    .{ .mod = 0, .rate = 0.000000 },   .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
};
pub const CsiMappingEntry = struct { row: u8, ports: u8, density: u8, cdm: u8 };
pub const csi_mapping_table = [_]CsiMappingEntry{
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

pub fn mcsToOut(e: McsEntry, out: ?*McsConfig) void {
    if (out) |o| o.* = .{ .modulation = e.mod, .target_code_rate = e.rate };
}

pub export fn srsran_ran_zig_pdsch_mcs_config(table: c_uint, index: c_uint, out: ?*McsConfig) callconv(.c) void {
    const entry = tbs_impl.pdschMcs(table, index) orelse return;
    mcsToOut(entry, out);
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
