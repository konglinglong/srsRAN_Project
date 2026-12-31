// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");

const tbs_impl = @import("tbs");

const invalid_u32: u32 = 0xffffffff;

const cqi_to_mcs_table = [_][16]i32{
    .{ -1, 0, 0, 2, 4, 6, 8, 11, 13, 15, 18, 20, 22, 24, 26, 28 },
    .{ -1, 0, 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27 },
    .{ -1, 0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28 },
};

const ul_snr_mcs_table = [_]f64{
    -5.7998, -3.5500, -2.925,  -2.5625, -1.0500, 0.98266, 1.6250,  2.5425,  3.4175,  4.3548,
    5.3695,  5.8250,  6.6375,  7.6375,  9.5875,  10.4000, 11.1540, 12.1070, 12.5250, 13.0625,
    13.5250, 13.9375, 14.1160, 14.5525, 14.9725, 15.3450, 15.9175, 16.0425, 16.591,
};

const ul_snr_256qam_mcs_table = [_]f64{
    1.7998,  3.5500,  4.925,   5.5625,  6.0500,  7.98266, 8.6250,  9.5425,  10.4175, 11.3548,
    12.3695, 12.8250, 13.1375, 13.8475, 14.6875, 15.554,  15.9540, 16.1070, 16.8250, 17.0625,
    17.4250, 17.9375, 18.1160, 18.5525, 18.8725, 19.0150, 20.591,  21.691,
};

const buffer_size_levels_5bit = [_]u32{
    0,     10,    14,    20,    28,    38,     53,     74,     102,  142,  198,   276,
    384,   535,   745,   1038,  1446,  2014,   2806,   3909,   5446, 7587, 10570, 14726,
    20516, 28581, 39818, 55474, 77284, 107669, 150000, 150000,
};

const buffer_size_levels_8bit = [_]u32{
    0,        10,       11,       12,       13,       14,       15,       16,       17,       18,       19,       20,
    22,       23,       25,       26,       28,       30,       32,       34,       36,       38,       40,       43,
    46,       49,       52,       55,       59,       62,       66,       71,       75,       80,       85,       91,
    97,       103,      110,      117,      124,      132,      141,      150,      160,      170,      181,      193,
    205,      218,      233,      248,      264,      281,      299,      318,      339,      361,      384,      409,
    436,      464,      494,      526,      560,      597,      635,      677,      720,      767,      817,      870,
    926,      987,      1051,     1119,     1191,     1269,     1351,     1439,     1532,     1631,     1737,     1850,
    1970,     2098,     2234,     2379,     2533,     2698,     2873,     3059,     3258,     3469,     3694,     3934,
    4189,     4461,     4751,     5059,     5387,     5737,     6109,     6506,     6928,     7378,     7857,     8367,
    8910,     9488,     10104,    10760,    11458,    12202,    12994,    13838,    14736,    15692,    16711,    17795,
    18951,    20181,    21491,    22885,    24371,    25953,    27638,    29431,    31342,    33376,    35543,    37850,
    40307,    42923,    45709,    48676,    51836,    55200,    58784,    62599,    66663,    70990,    75598,    80505,
    85730,    91295,    97221,    103532,   110252,   117409,   125030,   133146,   141789,   150992,   160793,   171231,
    182345,   194182,   206786,   220209,   234503,   249725,   265935,   283197,   301579,   321155,   342002,   364202,
    387842,   413018,   439827,   468377,   498780,   531156,   565634,   602350,   641449,   683087,   727427,   774645,
    824928,   878475,   935498,   996222,   1060888,  1129752,  1203085,  1281179,  1364342,  1452903,  1547213,  1647644,
    1754595,  1868488,  1989774,  2118933,  2256475,  2402946,  2558924,  2725027,  2901912,  3090279,  3290873,  3504487,
    3731968,  3974215,  4232186,  4506902,  4799451,  5110989,  5442750,  5796046,  6172275,  6572925,  6999582,  7453933,
    7937777,  8453028,  9001725,  9586039,  10208280, 10870913, 11576557, 12328006, 13128233, 13980403, 14887889, 15854280,
    16883401, 17979324, 19146385, 20389201, 21712690, 23122088, 24622972, 26221280, 27923336, 29735875, 31666069, 33721553,
    35910462, 38241455, 40723756, 43367187, 46182206, 49179951, 52372284, 55771835, 59392055, 63247269, 67352729, 71724679,
    76380419, 81338368, 81338368,
};

pub export fn srsran_mac_zig_cqi_to_mcs(cqi: u32, mcs_table: u32) callconv(.c) u32 {
    if (cqi == 0 or cqi >= 16 or mcs_table >= 3) return invalid_u32;
    const val = cqi_to_mcs_table[mcs_table][@intCast(cqi)];
    return if (val < 0) invalid_u32 else @intCast(val);
}

pub export fn srsran_mac_zig_snr_to_mcs_ul(snr: f64, mcs_table: u32, use_transform_precoder: c_int) callconv(.c) u32 {
    var table: []const f64 = undefined;
    switch (mcs_table) {
        0 => table = &ul_snr_mcs_table,
        1 => table = &ul_snr_256qam_mcs_table,
        2 => table = &ul_snr_mcs_table,
        else => return 0,
    }
    if (use_transform_precoder != 0 and mcs_table != 1) {
        table = table[0..28];
    }
    if (snr <= table[0]) return 0;
    if (snr >= table[table.len - 1]) return @intCast(table.len - 1);
    var i: usize = 1;
    while (i < table.len and table[i] <= snr) : (i += 1) {}
    return @intCast(i - 1);
}

pub export fn srsran_mac_zig_sr_diff_mod_zero(slot_diff: u32, period_slots: u32) callconv(.c) u32 {
    if (period_slots == 0) return 0;
    return if (slot_diff % period_slots == 0) 1 else 0;
}

pub export fn srsran_mac_zig_bsr_buffer_size(index: u32, format: u32) callconv(.c) u32 {
    if (index == 0) return 0;
    const max_offset: u32 = 550000;
    switch (format) {
        0, 2 => {
            const clamped: usize = @min(@as(usize, @intCast(index)), buffer_size_levels_5bit.len - 1);
            const base = if (index >= buffer_size_levels_5bit.len - 1) max_offset else 0;
            return buffer_size_levels_5bit[clamped] + base;
        },
        1, 3 => {
            const clamped: usize = @min(@as(usize, @intCast(index)), buffer_size_levels_8bit.len - 1);
            const base = if (index >= buffer_size_levels_8bit.len - 1) max_offset else 0;
            return buffer_size_levels_8bit[clamped] + base;
        },
        else => return 0,
    }
}

pub export fn srsran_mac_zig_sbsr_lcg_id(byte: u8) callconv(.c) u32 {
    return (@as(u32, byte) & 0xe0) >> 5;
}

pub export fn srsran_mac_zig_sbsr_buffer_size(byte: u8) callconv(.c) u32 {
    return @as(u32, byte) & 0x1f;
}

pub export fn srsran_mac_zig_ph_to_db_range(ph: u32, out_min: ?*i32, out_max: ?*i32) callconv(.c) u32 {
    if (out_min == null or out_max == null) return 0;
    if (ph == 0) {
        out_min.?.* = -32;
        out_max.?.* = -32;
    } else if (ph == 63) {
        out_min.?.* = 38;
        out_max.?.* = 38;
    } else if (ph < 55) {
        out_min.?.* = -33 + @as(i32, @intCast(ph));
        out_max.?.* = -32 + @as(i32, @intCast(ph));
    } else {
        out_min.?.* = -33 + @as(i32, @intCast(ph));
        out_max.?.* = -31 + @as(i32, @intCast(ph));
    }
    return 1;
}

pub export fn srsran_mac_zig_p_cmax_to_dbm_range(p_cmax: u32, out_min: ?*i32, out_max: ?*i32) callconv(.c) u32 {
    if (out_min == null or out_max == null) return 0;
    if (p_cmax == 0) {
        out_min.?.* = -29;
        out_max.?.* = -29;
    } else if (p_cmax == 63) {
        out_min.?.* = 33;
        out_max.?.* = 33;
    } else {
        out_min.?.* = -30 + @as(i32, @intCast(p_cmax));
        out_max.?.* = -29 + @as(i32, @intCast(p_cmax));
    }
    return 1;
}

pub export fn srsran_mac_zig_harq_max_pdu_len(cell_nof_prbs: u32, nof_ports: u32) callconv(.c) u32 {
    if (nof_ports == 0 or nof_ports > 4) return 0;
    const bits: u32 = 156 * cell_nof_prbs * nof_ports * 8;
    return (bits + 7) / 8;
}

pub export fn srsran_mac_zig_ta_avg_n_ta_diff(samples: ?[*]const i64, count: u32) callconv(.c) i64 {
    if (samples == null or count == 0) return 0;
    const s = samples.?[0..count];
    if (count == 1) return s[0];
    if (count == 2) return @divTrunc(s[0] + s[1], 2);

    var sum: f64 = 0;
    for (s) |v| sum += @as(f64, @floatFromInt(v));
    const mean = sum / @as(f64, @floatFromInt(count));

    var variance_sum: f64 = 0;
    for (s) |v| {
        const d = @as(f64, @floatFromInt(v)) - mean;
        variance_sum += d * d;
    }
    const std_dev = @sqrt(variance_sum / @as(f64, @floatFromInt(count - 1)));
    const limit = 1.75 * std_dev;

    var kept_sum: i64 = 0;
    var kept_count: u32 = 0;
    for (s) |v| {
        if (@abs(@as(f64, @floatFromInt(v)) - mean) <= limit) {
            kept_sum +%= v;
            kept_count += 1;
        }
    }
    if (kept_count == 0) return 0;
    return @divTrunc(kept_sum, @as(i64, @intCast(kept_count)));
}

pub export fn srsran_mac_zig_ta_new_command(n_ta_diff: i64, scs_pow2: u32, target: f32) callconv(.c) u32 {
    const scaled: i64 = n_ta_diff *% @as(i64, @intCast(scs_pow2));
    const val: f32 = @as(f32, @floatFromInt(scaled)) / 1024.0 + 31.0 - target;
    const rounded: f32 = @round(val);
    if (rounded <= 0.0) return 0;
    if (rounded >= 64.0) return 63;
    return @intFromFloat(rounded);
}

pub export fn srsran_mac_zig_ta_threshold_reached(new_t_a: u32, threshold: i32) callconv(.c) u32 {
    const diff: i32 = if (new_t_a >= 31) @as(i32, @intCast(new_t_a - 31)) else 31 - @as(i32, @intCast(new_t_a));
    return if (diff >= threshold) 1 else 0;
}

pub export fn srsran_mac_zig_drx_in_on_duration(
    slot_mod: u32,
    win_start: u32,
    win_stop: u32,
    period: u32,
) callconv(.c) u32 {
    if (period == 0) return 0;
    var in_window = slot_mod >= win_start and slot_mod < win_stop;
    if (!in_window and win_stop >= period) {
        in_window = slot_mod < (win_stop % period);
    }
    return if (in_window) 1 else 0;
}

pub export fn srsran_mac_zig_rnti_candidate(counter: u32, range: u32, min_rnti: u32) callconv(.c) u32 {
    if (range == 0) return min_rnti;
    return (counter % range) +% min_rnti;
}

pub export fn srsran_mac_zig_nominal_rbg_size(bwp_nof_prb: u32, is_config_1: c_int) callconv(.c) u32 {
    if (bwp_nof_prb == 0 or bwp_nof_prb > 275) return 0;
    if (bwp_nof_prb <= 36) return if (is_config_1 != 0) 2 else 4;
    if (bwp_nof_prb <= 72) return if (is_config_1 != 0) 4 else 8;
    if (bwp_nof_prb <= 144) return if (is_config_1 != 0) 8 else 16;
    return 16;
}

pub export fn srsran_mac_zig_nof_rbgs(crb_start: u32, crb_stop: u32, nominal_p: u32) callconv(.c) u32 {
    if (nominal_p == 0 or crb_stop < crb_start) return 0;
    const len = crb_stop - crb_start;
    const rem = crb_start % nominal_p;
    return (len + rem + nominal_p - 1) / nominal_p;
}

pub export fn srsran_mac_zig_rbg_size(
    crb_start: u32,
    crb_stop: u32,
    nominal_p: u32,
    rbg_idx: u32,
) callconv(.c) u32 {
    const nof = srsran_mac_zig_nof_rbgs(crb_start, crb_stop, nominal_p);
    if (nominal_p == 0 or rbg_idx >= nof) return 0;
    if (rbg_idx == 0) return nominal_p - (crb_start % nominal_p);
    if (rbg_idx == nof - 1) {
        const ret = crb_stop % nominal_p;
        return if (ret > 0) ret else nominal_p;
    }
    return nominal_p;
}

pub export fn srsran_mac_zig_prb_to_rbg_idx(prb_idx: u32, nominal_p: u32, first_rbg_size: u32) callconv(.c) u32 {
    const shift: u32 = switch (nominal_p) {
        2 => 1,
        4 => 2,
        8 => 3,
        16 => 4,
        else => return 0,
    };
    if (prb_idx + nominal_p < first_rbg_size) return 0;
    return (prb_idx + nominal_p - first_rbg_size) >> @intCast(shift);
}

pub export fn srsran_mac_zig_find_free_drb_lcid(used: ?[*]const u16, count: u32) callconv(.c) u32 {
    if (used == null and count != 0) return 0xffffffff;
    var lcid: u32 = 4;
    while (lcid <= 32) : (lcid += 1) {
        var found = false;
        if (used) |ptr| {
            var i: u32 = 0;
            while (i < count) : (i += 1) {
                if (ptr[i] == lcid) {
                    found = true;
                    break;
                }
            }
        }
        if (!found) return lcid;
    }
    return 0xffffffff;
}

pub export fn srsran_mac_zig_drx_long_cycle_enable(
    ue_supported: c_int,
    cell_has_drx: c_int,
    cell_long_cycle_ms: u32,
) callconv(.c) u32 {
    return if (ue_supported != 0 and cell_has_drx != 0 and cell_long_cycle_ms != 0) 1 else 0;
}

pub export fn srsran_mac_zig_srs_start_symbol(
    max_nof_symbols: u32,
    has_tdd: c_int,
    pattern1_ul_symbols: u32,
    has_pattern2: c_int,
    pattern2_ul_symbols: u32,
) callconv(.c) u32 {
    var starting_sym: u32 = if (max_nof_symbols >= 14) 0 else 14 - max_nof_symbols;
    if (has_tdd != 0) {
        starting_sym = @min(starting_sym, 14 - @min(pattern1_ul_symbols, 14));
        if (has_pattern2 != 0) {
            starting_sym = @min(starting_sym, 14 - @min(pattern2_ul_symbols, 14));
        }
    }
    return @max(starting_sym, 14 - 6);
}

pub export fn srsran_mac_zig_pack_sfn_time(sfn: u32, subframe_idx: u32, timestamp_ns: u64) callconv(.c) u64 {
    const timestamp_mask: u64 = (@as(u64, 1) << 50) - 1;
    const packed_sfn_sf: u64 = (@as(u64, sfn) << 4) | @as(u64, subframe_idx & 0xf);
    return (packed_sfn_sf << 50) | (timestamp_ns & timestamp_mask);
}

pub export fn srsran_mac_zig_unpack_sfn_sf(packed_mapping: u64) callconv(.c) u32 {
    const sfn_mask: u64 = ((@as(u64, 1) << 14) - 1) << 50;
    return @intCast((packed_mapping & sfn_mask) >> 50);
}

pub export fn srsran_mac_zig_load_time_ns(packed_mapping: u64, now_ns: u64) callconv(.c) u64 {
    const timestamp_bits: u6 = 50;
    const timestamp_mask: u64 = (@as(u64, 1) << timestamp_bits) - 1;
    const period: u64 = @as(u64, 1) << timestamp_bits;
    const truncated = packed_mapping & timestamp_mask;
    const base = now_ns & ~timestamp_mask;
    var candidate = base +% truncated;
    if (candidate > now_ns +% (period / 2)) {
        candidate -%= period;
    } else if (candidate < now_ns -% (period / 2)) {
        candidate +%= period;
    }
    return candidate;
}

pub export fn srsran_mac_zig_rach_is_cfra(preamble_id: u32, preamble_count: u32, nof_cb_preambles: u32) callconv(.c) u32 {
    if (preamble_id >= nof_cb_preambles and preamble_id < preamble_count + nof_cb_preambles) return 1;
    return 0;
}

pub export fn srsran_mac_zig_harq_report_status(is_valid: c_int, bit: c_int) callconv(.c) u32 {
    if (is_valid == 0) return 2;
    return if (bit != 0) 1 else 0;
}

pub export fn srsran_mac_zig_drb_setup_precheck(
    qos_exists: c_int,
    rlc_mode_match: c_int,
    ul_tnl_empty: c_int,
    drb_exists: c_int,
) callconv(.c) u32 {
    if (qos_exists == 0) return 1;
    if (rlc_mode_match == 0) return 2;
    if (ul_tnl_empty != 0) return 3;
    if (drb_exists != 0) return 4;
    return 0;
}

pub export fn srsran_mac_zig_drb_mod_precheck(drb_exists: c_int, ul_tnl_empty: c_int) callconv(.c) u32 {
    if (drb_exists == 0) return 1;
    if (ul_tnl_empty != 0) return 2;
    return 0;
}

pub export fn srsran_mac_zig_coreset0_validation(
    scs_common: u32,
    ssb_scs: u32,
    coreset0_idx: u32,
    searchspace0_idx: u32,
) callconv(.c) u32 {
    if (scs_common == 0 and ssb_scs == 0) {
        if (coreset0_idx >= 15) return 1;
        if (searchspace0_idx > 9) return 2;
        return 0;
    }
    if (scs_common == 1 and ssb_scs == 1) {
        if (coreset0_idx >= 16) return 1;
        return 0;
    }
    return 0;
}

pub export fn srsran_mac_zig_pf_metric(estim_rate: f64, avg_rate: f64, fairness_coeff: f64) callconv(.c) f64 {
    const max_metric_weight: f64 = 1.0e12;
    if (estim_rate <= 0) return 0;
    if (avg_rate != 0) {
        if (fairness_coeff >= 10.0) return 1.0 / avg_rate;
        return estim_rate / std.math.pow(f64, avg_rate, fairness_coeff);
    }
    return max_metric_weight;
}

pub export fn srsran_mac_zig_combine_qos_metrics(
    pf_weight: f64,
    gbr_weight: f64,
    prio_weight: f64,
    delay_weight: f64,
    gbr_prioritized: c_int,
) callconv(.c) f64 {
    var pf = pf_weight;
    if (gbr_prioritized != 0 and gbr_weight > 1.0) {
        pf = @max(1.0, pf);
    }
    return gbr_weight * pf * prio_weight * delay_weight;
}

pub export fn srsran_mac_zig_clamp_slot_elapsed(valid_prev: c_int, slot_diff: u32) callconv(.c) u32 {
    if (valid_prev == 0) return 1;
    return @min(slot_diff, 20);
}

pub export fn srsran_mac_zig_csi_offset_exceeds_grant_cnt(
    offset_candidate: u32,
    max_pucch_grants_per_slot: u32,
    lcm_csi_sr_period: u32,
    csi_period_slots: u32,
    counts: ?[*]const u32,
    counts_len: u32,
) callconv(.c) u32 {
    if (counts == null or csi_period_slots == 0) return 0;
    var csi_off = offset_candidate;
    while (csi_off < lcm_csi_sr_period) : (csi_off += csi_period_slots) {
        if (csi_off >= counts_len) return 1;
        if (counts.?[csi_off] >= max_pucch_grants_per_slot) return 1;
    }
    return 0;
}

pub export fn srsran_mac_zig_pusch_dmrs_type_a_single_mask(
    type_a_pos: u32,
    additional_position: u32,
    last_symbol: u32,
) callconv(.c) u32 {
    const l0: u5 = @intCast(type_a_pos);
    var mask: u32 = @as(u32, 1) << l0;
    if (last_symbol < 8 or additional_position == 0) return mask;
    if (last_symbol < 10) return mask | (@as(u32, 1) << 7);
    if (last_symbol < 13 and (last_symbol != 12 or additional_position < 3)) {
        mask |= @as(u32, 1) << 9;
        if (additional_position >= 2) mask |= @as(u32, 1) << 6;
        return mask;
    }
    mask |= @as(u32, 1) << 11;
    if (additional_position == 2) {
        mask |= @as(u32, 1) << 7;
    } else if (additional_position == 3) {
        mask |= @as(u32, 1) << 5;
        mask |= @as(u32, 1) << 8;
    }
    return mask;
}

pub export fn srsran_mac_zig_pdsch_dmrs_type_a_single_mask(
    type_a_pos: u32,
    additional_position: u32,
    last_symbol: u32,
    lte_crs_match_around: u32,
    ue_capable_additional_dmrs_dl_alt: u32,
) callconv(.c) u32 {
    const l0: u5 = @intCast(type_a_pos);
    const l1: u5 = if (lte_crs_match_around != 0 and additional_position == 1 and type_a_pos == 3 and
        ue_capable_additional_dmrs_dl_alt != 0)
        12
    else
        11;
    var mask: u32 = @as(u32, 1) << l0;
    if (last_symbol < 8 or additional_position == 0) return mask;
    if (last_symbol < 10) return mask | (@as(u32, 1) << 7);
    if (additional_position == 1) {
        if (last_symbol < 13) return mask | (@as(u32, 1) << 9);
        return mask | (@as(u32, 1) << l1);
    }
    if (additional_position == 2) {
        if (last_symbol < 13) {
            mask |= @as(u32, 1) << 6;
            mask |= @as(u32, 1) << 9;
            return mask;
        }
        mask |= @as(u32, 1) << 7;
        mask |= @as(u32, 1) << 11;
        return mask;
    }
    if (last_symbol < 12) {
        mask |= @as(u32, 1) << 6;
        mask |= @as(u32, 1) << 9;
        return mask;
    }
    mask |= @as(u32, 1) << 5;
    mask |= @as(u32, 1) << 8;
    mask |= @as(u32, 1) << 11;
    return mask;
}

const PrbsConfig = struct {
    payload_size_bytes: u32,
    nof_symb_sh: u32,
    nof_dmrs_prb: u32,
    nof_oh_prb: u32,
    modulation_order: u32,
    target_code_rate: f32,
    nof_layers: u32,
    tb_scaling_field: u32,
};

pub const PrbsTbs = extern struct {
    nof_prbs: u32,
    tbs_bytes: u32,
};

fn prbsBitsPerSymbol(modulation_order: u32) u32 {
    return if (modulation_order == 0) 1 else modulation_order;
}

fn prbsEstimateNofInfoHigh3824(payload_bits: u32, tcr: f32) f32 {
    const nof_info_prime_estim: u32 = @max(@as(u32, 3840), payload_bits + 24);
    var c: u32 = 1;
    if (tcr <= 0.25) {
        c = (nof_info_prime_estim + 24) / 3816;
    } else if (nof_info_prime_estim > 8424) {
        c = (nof_info_prime_estim + 24) / 8424;
    }
    return @floatFromInt(8 * c * ((nof_info_prime_estim + 24) / (8 * c)) - 24);
}

fn prbsEstimateRequiredNofPrbs(cfg: PrbsConfig, max_nof_available_rbs: u32) u32 {
    const nof_bits_per_byte: u32 = 8;
    const payload_size = cfg.payload_size_bytes * nof_bits_per_byte;
    var nof_info_estimate: f32 = undefined;
    if (payload_size >= 3824) {
        nof_info_estimate = prbsEstimateNofInfoHigh3824(payload_size, cfg.target_code_rate);
    } else {
        nof_info_estimate = @floatFromInt(tbs_impl.tableFind(payload_size));
    }
    const nof_bit_per_symbol = prbsBitsPerSymbol(cfg.modulation_order);
    const norm_tcr = cfg.target_code_rate * (1.0 / 1024.0);
    const scaling = tbs_impl.scalingFactor(cfg.tb_scaling_field);
    var nof_re = nof_info_estimate / (norm_tcr * @as(f32, @floatFromInt(nof_bit_per_symbol)) *
        @as(f32, @floatFromInt(cfg.nof_layers)) * scaling);
    nof_re = @max(nof_re, 1.0);
    const nof_re_prime_i32: i32 = 12 * @as(i32, @intCast(cfg.nof_symb_sh)) -
        @as(i32, @intCast(cfg.nof_dmrs_prb)) - @as(i32, @intCast(cfg.nof_oh_prb));
    if (nof_re_prime_i32 <= 0) return 0;
    const nof_re_prime: u32 = @intCast(nof_re_prime_i32);
    const nof_re_uint: u32 = @intFromFloat(nof_re);
    const denom = @min(nof_re_prime, @as(u32, 156));
    const nof_prbs = (nof_re_uint + denom - 1) / denom;
    return @min(max_nof_available_rbs, nof_prbs);
}

fn prbsTbsCalculate(cfg: PrbsConfig, n_prb: u32) u32 {
    return tbs_impl.calculate(
        cfg.nof_symb_sh,
        cfg.nof_dmrs_prb,
        cfg.nof_oh_prb,
        cfg.modulation_order,
        cfg.target_code_rate,
        cfg.nof_layers,
        cfg.tb_scaling_field,
        n_prb,
    );
}

fn prbsLinearSearchUpperBound(cfg: PrbsConfig, nof_prbs_estimate: u32, max_nof_available_rbs: u32) PrbsTbs {
    const nof_bits_per_byte: u32 = 8;
    const payload_size_bits = cfg.payload_size_bytes * nof_bits_per_byte;
    var n_prb = nof_prbs_estimate;
    var tbs_bits_ub = prbsTbsCalculate(cfg, n_prb);
    var tbs_bits_lb = tbs_bits_ub;
    var nof_prb_dec: u32 = 1;
    while (nof_prb_dec < n_prb and tbs_bits_lb >= payload_size_bits) : (nof_prb_dec += 1) {
        n_prb = nof_prbs_estimate - nof_prb_dec;
        tbs_bits_lb = prbsTbsCalculate(cfg, n_prb);
        if (tbs_bits_lb < payload_size_bits) {
            return .{ .nof_prbs = n_prb + 1, .tbs_bytes = tbs_bits_ub / nof_bits_per_byte };
        }
        tbs_bits_ub = tbs_bits_lb;
    }
    var nof_prb_inc: u32 = 1;
    while (nof_prb_inc < 5 and tbs_bits_ub < payload_size_bits and n_prb < max_nof_available_rbs) : (nof_prb_inc += 1) {
        n_prb = nof_prbs_estimate + nof_prb_inc;
        tbs_bits_ub = prbsTbsCalculate(cfg, n_prb);
    }
    return .{ .nof_prbs = n_prb, .tbs_bytes = tbs_bits_ub / nof_bits_per_byte };
}

fn prbsGetNofPrbs(cfg: PrbsConfig, max_nof_available_rbs: u32) PrbsTbs {
    const estimate = prbsEstimateRequiredNofPrbs(cfg, max_nof_available_rbs);
    return prbsLinearSearchUpperBound(cfg, estimate, max_nof_available_rbs);
}

pub export fn srsran_mac_zig_estimate_required_nof_prbs(
    payload_size_bytes: u32,
    nof_symb_sh: u32,
    nof_dmrs_prb: u32,
    nof_oh_prb: u32,
    modulation_order: u32,
    target_code_rate: f32,
    nof_layers: u32,
    tb_scaling_field: u32,
    max_nof_available_rbs: u32,
) callconv(.c) u32 {
    if (max_nof_available_rbs > 275) return 0;
    return prbsEstimateRequiredNofPrbs(.{
        .payload_size_bytes = payload_size_bytes,
        .nof_symb_sh = nof_symb_sh,
        .nof_dmrs_prb = nof_dmrs_prb,
        .nof_oh_prb = nof_oh_prb,
        .modulation_order = modulation_order,
        .target_code_rate = target_code_rate,
        .nof_layers = nof_layers,
        .tb_scaling_field = tb_scaling_field,
    }, max_nof_available_rbs);
}

pub export fn srsran_mac_zig_get_nof_prbs(
    payload_size_bytes: u32,
    nof_symb_sh: u32,
    nof_dmrs_prb: u32,
    nof_oh_prb: u32,
    modulation_order: u32,
    target_code_rate: f32,
    nof_layers: u32,
    tb_scaling_field: u32,
    max_nof_available_rbs: u32,
    out_opt: ?*PrbsTbs,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    if (max_nof_available_rbs > 275) return 2;
    out.* = prbsGetNofPrbs(.{
        .payload_size_bytes = payload_size_bytes,
        .nof_symb_sh = nof_symb_sh,
        .nof_dmrs_prb = nof_dmrs_prb,
        .nof_oh_prb = nof_oh_prb,
        .modulation_order = modulation_order,
        .target_code_rate = target_code_rate,
        .nof_layers = nof_layers,
        .tb_scaling_field = tb_scaling_field,
    }, max_nof_available_rbs);
    return 0;
}

pub const PucchDefaultResourceZig = extern struct {
    format: u32,
    first_symbol_index: u32,
    nof_symbols: u32,
    rb_bwp_offset: u32,
    cs_indexes: [4]u8,
    nof_cs: u32,
};

const PucchDefaultResourceEntry = struct {
    format: u32,
    first_symbol_index: u32,
    nof_symbols: u32,
    rb_bwp_offset: u32,
    cs_indexes: [4]u8,
    nof_cs: u8,
};

const pucch_default_resource_table = [_]PucchDefaultResourceEntry{
    .{ .format = 0, .first_symbol_index = 12, .nof_symbols = 2, .rb_bwp_offset = 0, .cs_indexes = .{ 0, 3, 0, 0 }, .nof_cs = 2 },
    .{ .format = 0, .first_symbol_index = 12, .nof_symbols = 2, .rb_bwp_offset = 0, .cs_indexes = .{ 0, 4, 8, 0 }, .nof_cs = 3 },
    .{ .format = 0, .first_symbol_index = 12, .nof_symbols = 2, .rb_bwp_offset = 3, .cs_indexes = .{ 0, 4, 8, 0 }, .nof_cs = 3 },
    .{ .format = 1, .first_symbol_index = 10, .nof_symbols = 4, .rb_bwp_offset = 0, .cs_indexes = .{ 0, 6, 0, 0 }, .nof_cs = 2 },
    .{ .format = 1, .first_symbol_index = 10, .nof_symbols = 4, .rb_bwp_offset = 0, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
    .{ .format = 1, .first_symbol_index = 10, .nof_symbols = 4, .rb_bwp_offset = 2, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
    .{ .format = 1, .first_symbol_index = 10, .nof_symbols = 4, .rb_bwp_offset = 4, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
    .{ .format = 1, .first_symbol_index = 4, .nof_symbols = 10, .rb_bwp_offset = 0, .cs_indexes = .{ 0, 6, 0, 0 }, .nof_cs = 2 },
    .{ .format = 1, .first_symbol_index = 4, .nof_symbols = 10, .rb_bwp_offset = 0, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
    .{ .format = 1, .first_symbol_index = 4, .nof_symbols = 10, .rb_bwp_offset = 2, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
    .{ .format = 1, .first_symbol_index = 4, .nof_symbols = 10, .rb_bwp_offset = 4, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
    .{ .format = 1, .first_symbol_index = 0, .nof_symbols = 14, .rb_bwp_offset = 0, .cs_indexes = .{ 0, 6, 0, 0 }, .nof_cs = 2 },
    .{ .format = 1, .first_symbol_index = 0, .nof_symbols = 14, .rb_bwp_offset = 0, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
    .{ .format = 1, .first_symbol_index = 0, .nof_symbols = 14, .rb_bwp_offset = 2, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
    .{ .format = 1, .first_symbol_index = 0, .nof_symbols = 14, .rb_bwp_offset = 4, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
    .{ .format = 1, .first_symbol_index = 0, .nof_symbols = 14, .rb_bwp_offset = 0, .cs_indexes = .{ 0, 3, 6, 9 }, .nof_cs = 4 },
};

pub export fn srsran_mac_zig_pucch_default_resource_index(
    n_cce: u32,
    nof_cce: u32,
    delta_pri: u32,
) callconv(.c) u32 {
    if (nof_cce == 0) return 0;
    return (2 * n_cce) / nof_cce + 2 * delta_pri;
}

pub export fn srsran_mac_zig_pucch_default_prb_index(
    r_pucch: u32,
    rb_bwp_offset: u32,
    nof_cs: u32,
    n_bwp_size: u32,
    out_first_opt: ?*u32,
    out_second_opt: ?*u32,
) callconv(.c) c_int {
    const out_first = out_first_opt orelse return 1;
    const out_second = out_second_opt orelse return 1;
    if (r_pucch >= 16 or nof_cs == 0) return 2;
    var prb_index_first = rb_bwp_offset + (r_pucch / nof_cs);
    var prb_index_second = n_bwp_size -% 1 -% prb_index_first;
    if (r_pucch / 8 == 1) {
        prb_index_second = rb_bwp_offset + ((r_pucch - 8) / nof_cs);
        prb_index_first = n_bwp_size -% 1 -% prb_index_second;
    }
    out_first.* = prb_index_first;
    out_second.* = prb_index_second;
    return 0;
}

pub export fn srsran_mac_zig_pucch_default_cyclic_shift(
    r_pucch: u32,
    nof_cs: u32,
    out_opt: ?*u32,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    if (r_pucch >= 16 or nof_cs == 0) return 2;
    var result = r_pucch % nof_cs;
    if (r_pucch > 8) {
        result = (r_pucch - 8) % nof_cs;
    }
    out.* = result;
    return 0;
}

pub export fn srsran_mac_zig_pucch_default_resource_get(
    row_index: u32,
    n_bwp_size: u32,
    out_opt: ?*PucchDefaultResourceZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    if (row_index >= pucch_default_resource_table.len) return 2;
    const entry = pucch_default_resource_table[row_index];
    out.* = .{
        .format = entry.format,
        .first_symbol_index = entry.first_symbol_index,
        .nof_symbols = entry.nof_symbols,
        .rb_bwp_offset = if (row_index == 15) n_bwp_size / 4 else entry.rb_bwp_offset,
        .cs_indexes = entry.cs_indexes,
        .nof_cs = entry.nof_cs,
    };
    return 0;
}

fn macSlotDiffModulo(slot_count: u32, offset: u32, hyperframe_slots: u32) u32 {
    if (hyperframe_slots == 0) return 0;
    const offset_mod = offset % hyperframe_slots;
    return if (slot_count >= offset_mod)
        slot_count - offset_mod
    else
        slot_count + hyperframe_slots - offset_mod;
}

pub export fn srsran_mac_zig_is_csi_reporting_slot(
    slot_count: u32,
    csi_offset: u32,
    csi_period: u32,
    hyperframe_slots: u32,
) callconv(.c) u32 {
    if (csi_period == 0) return 0;
    const diff = macSlotDiffModulo(slot_count, csi_offset, hyperframe_slots);
    return if (diff % csi_period == 0) 1 else 0;
}

pub export fn srsran_mac_zig_is_csi_rs_slot(
    dl_enabled: u32,
    has_zp: u32,
    has_nzp: u32,
    slot_count: u32,
    hyperframe_slots: u32,
    zp_offsets_opt: ?[*]const u32,
    zp_periods_opt: ?[*]const u32,
    nof_zp: u32,
    nzp_offsets_opt: ?[*]const u32,
    nzp_periods_opt: ?[*]const u32,
    nof_nzp: u32,
) callconv(.c) u32 {
    if (dl_enabled == 0) return 0;
    if (has_zp != 0 and has_nzp == 0) return 0;
    if (nof_zp > 0) {
        const zp_offsets = zp_offsets_opt orelse return 0;
        const zp_periods = zp_periods_opt orelse return 0;
        var i: u32 = 0;
        while (i < nof_zp) : (i += 1) {
            const period = zp_periods[i];
            if (period == 0) continue;
            const diff = macSlotDiffModulo(slot_count, zp_offsets[i], hyperframe_slots);
            if (diff % period == 0) return 1;
        }
    }
    if (nof_nzp > 0) {
        const nzp_offsets = nzp_offsets_opt orelse return 0;
        const nzp_periods = nzp_periods_opt orelse return 0;
        var i: u32 = 0;
        while (i < nof_nzp) : (i += 1) {
            const period = nzp_periods[i];
            if (period == 0) continue;
            const diff = macSlotDiffModulo(slot_count, nzp_offsets[i], hyperframe_slots);
            if (diff % period == 0) return 1;
        }
    }
    return 0;
}

fn pdcchAggregationMcs(config_cqi: f32, mcs_table: u32) tbs_impl.McsEntry {
    const cqi_lb = @floor(config_cqi);
    const cqi_ub = @ceil(config_cqi);
    const coeff = config_cqi - cqi_lb;
    const mcs_lb_u = srsran_mac_zig_cqi_to_mcs(@intFromFloat(cqi_lb), mcs_table);
    const mcs_ub_u = srsran_mac_zig_cqi_to_mcs(@intFromFloat(cqi_ub), mcs_table);
    const mcs_lb: f32 = @floatFromInt(mcs_lb_u);
    const mcs_ub: f32 = @floatFromInt(mcs_ub_u);
    const mcs: u32 = @intFromFloat(@floor(mcs_lb * (1.0 - coeff) + mcs_ub * coeff));
    return tbs_impl.pdschMcs(mcs_table, mcs) orelse tbs_impl.McsEntry{ .mod = 0, .rate = 0.0 };
}

fn pdcchCodeRate(nof_dci_bits: u32, aggr_lvl_index: u32) f32 {
    const nof_cces = @as(u32, 1) << @intCast(aggr_lvl_index);
    return @as(f32, @floatFromInt(nof_dci_bits + 24)) /
        @as(f32, @floatFromInt(108 * nof_cces));
}

pub export fn srsran_mac_zig_map_cqi_to_aggregation_level(
    cqi: f32,
    cqi_table: u32,
    pdcch_candidates_opt: ?[*]const u8,
    pdcch_candidates_len: u32,
    nof_dci_bits: u32,
) callconv(.c) u32 {
    const mcs_table = switch (cqi_table) {
        0 => @as(u32, 0),
        1 => @as(u32, 1),
        2 => @as(u32, 2),
        else => return 0xffffffff,
    };
    const pdcch_candidates = pdcch_candidates_opt orelse return 0xffffffff;
    if (cqi > 0.0) {
        const mcs_cfg = pdcchAggregationMcs(cqi, mcs_table);
        var idx: u32 = 0;
        while (idx < pdcch_candidates_len) : (idx += 1) {
            if (pdcch_candidates[idx] == 0) continue;
            const nof_cces = @as(u32, 1) << @intCast(idx);
            if ((nof_dci_bits + 24) >= (108 * nof_cces)) continue;
            if (mcs_cfg.mod > 2) return idx;
            if (pdcchCodeRate(nof_dci_bits, idx) > mcs_cfg.rate * (1.0 / 1024.0)) continue;
            return idx;
        }
    }
    if (pdcch_candidates_len > 0) {
        var rev_idx: i32 = @intCast(pdcch_candidates_len - 1);
        while (rev_idx >= 0) : (rev_idx -= 1) {
            const u_idx: u32 = @intCast(rev_idx);
            if (pdcch_candidates[u_idx] > 0) return u_idx;
        }
    }
    return 0xffffffff;
}

pub const PdschTdAllocZig = extern struct {
    k0: u32,
    map_type: u32,
    start: u32,
    length: u32,
};

const PdschTdAllocEntry = struct {
    k0: u32,
    map_type: u32,
    start: u32,
    length: u32,
};

const pdsch_default_A_normal_cp = [_]PdschTdAllocEntry{
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 12 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 10 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 9 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 7 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 5 },
    .{ .k0 = 0, .map_type = 1, .start = 9, .length = 4 },
    .{ .k0 = 0, .map_type = 1, .start = 4, .length = 4 },
    .{ .k0 = 0, .map_type = 1, .start = 5, .length = 7 },
    .{ .k0 = 0, .map_type = 1, .start = 5, .length = 2 },
    .{ .k0 = 0, .map_type = 1, .start = 9, .length = 2 },
    .{ .k0 = 0, .map_type = 1, .start = 12, .length = 2 },
    .{ .k0 = 0, .map_type = 0, .start = 1, .length = 13 },
    .{ .k0 = 0, .map_type = 0, .start = 1, .length = 6 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 4 },
    .{ .k0 = 0, .map_type = 1, .start = 4, .length = 7 },
    .{ .k0 = 0, .map_type = 1, .start = 8, .length = 4 },
};

const pdsch_default_A_extended_cp = [_]PdschTdAllocEntry{
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 6 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 10 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 9 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 7 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 5 },
    .{ .k0 = 0, .map_type = 1, .start = 6, .length = 4 },
    .{ .k0 = 0, .map_type = 1, .start = 4, .length = 4 },
    .{ .k0 = 0, .map_type = 1, .start = 5, .length = 6 },
    .{ .k0 = 0, .map_type = 1, .start = 5, .length = 2 },
    .{ .k0 = 0, .map_type = 1, .start = 9, .length = 2 },
    .{ .k0 = 0, .map_type = 1, .start = 10, .length = 2 },
    .{ .k0 = 0, .map_type = 0, .start = 1, .length = 11 },
    .{ .k0 = 0, .map_type = 0, .start = 1, .length = 6 },
    .{ .k0 = 0, .map_type = 0, .start = 2, .length = 4 },
    .{ .k0 = 0, .map_type = 1, .start = 4, .length = 6 },
    .{ .k0 = 0, .map_type = 1, .start = 8, .length = 4 },
};

fn pdschDefaultAEntry(cp: u32, dmrs_pos: u32, row_index: u32) PdschTdAllocEntry {
    if (row_index >= 16) return .{ .k0 = 0, .map_type = 0, .start = 0, .length = 0 };
    const base = if (cp == 0) &pdsch_default_A_normal_cp else &pdsch_default_A_extended_cp;
    var e = base[row_index];
    if (dmrs_pos == 3) {
        if (row_index < 5) {
            e.start += 1;
            e.length -= 1;
        } else if (row_index == 5) {
            if (cp == 0) {
                e.start += 1;
            } else {
                e.start += 2;
                e.length -= 2;
            }
        } else if (row_index == 6) {
            e.start += 2;
        }
    }
    return e;
}

pub export fn srsran_mac_zig_pdsch_default_time_allocation_A_get(
    cp: u32,
    row_index: u32,
    dmrs_pos: u32,
    out_opt: ?*PdschTdAllocZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    const e = pdschDefaultAEntry(cp, dmrs_pos, row_index);
    out.* = .{ .k0 = e.k0, .map_type = e.map_type, .start = e.start, .length = e.length };
    return 0;
}

pub export fn srsran_mac_zig_pdsch_default_time_allocation_A_table_get(
    cp: u32,
    dmrs_pos: u32,
    out_opt: ?[*]PdschTdAllocZig,
    out_cap: u32,
) callconv(.c) c_int {
    const out = out_opt orelse return 0;
    if (out_cap < 16) return 0;
    var i: u32 = 0;
    while (i < 16) : (i += 1) {
        const e = pdschDefaultAEntry(cp, dmrs_pos, i);
        out[i] = .{ .k0 = e.k0, .map_type = e.map_type, .start = e.start, .length = e.length };
    }
    return 16;
}

pub const PuschTdAllocZig = extern struct {
    k2: u32,
    map_type: u32,
    start: u32,
    length: u32,
};

const PuschTdAllocEntry = struct {
    k2: u32,
    map_type: u32,
    start: u32,
    length: u32,
};

const pusch_default_A_normal_cp = [_]PuschTdAllocEntry{
    .{ .k2 = 0, .map_type = 0, .start = 0, .length = 14 },
    .{ .k2 = 0, .map_type = 0, .start = 0, .length = 12 },
    .{ .k2 = 0, .map_type = 0, .start = 0, .length = 10 },
    .{ .k2 = 0, .map_type = 1, .start = 2, .length = 10 },
    .{ .k2 = 0, .map_type = 1, .start = 4, .length = 10 },
    .{ .k2 = 0, .map_type = 1, .start = 4, .length = 8 },
    .{ .k2 = 0, .map_type = 1, .start = 4, .length = 6 },
    .{ .k2 = 1, .map_type = 0, .start = 0, .length = 14 },
    .{ .k2 = 1, .map_type = 0, .start = 0, .length = 12 },
    .{ .k2 = 1, .map_type = 0, .start = 0, .length = 10 },
    .{ .k2 = 2, .map_type = 0, .start = 0, .length = 14 },
    .{ .k2 = 2, .map_type = 0, .start = 0, .length = 12 },
    .{ .k2 = 2, .map_type = 0, .start = 0, .length = 10 },
    .{ .k2 = 0, .map_type = 1, .start = 8, .length = 6 },
    .{ .k2 = 3, .map_type = 0, .start = 0, .length = 14 },
    .{ .k2 = 3, .map_type = 0, .start = 0, .length = 10 },
};

const pusch_default_A_extended_cp = [_]PuschTdAllocEntry{
    .{ .k2 = 0, .map_type = 0, .start = 0, .length = 8 },
    .{ .k2 = 0, .map_type = 0, .start = 0, .length = 12 },
    .{ .k2 = 0, .map_type = 0, .start = 0, .length = 10 },
    .{ .k2 = 0, .map_type = 1, .start = 2, .length = 10 },
    .{ .k2 = 0, .map_type = 1, .start = 4, .length = 4 },
    .{ .k2 = 0, .map_type = 1, .start = 4, .length = 8 },
    .{ .k2 = 0, .map_type = 1, .start = 4, .length = 6 },
    .{ .k2 = 1, .map_type = 0, .start = 0, .length = 8 },
    .{ .k2 = 1, .map_type = 0, .start = 0, .length = 12 },
    .{ .k2 = 1, .map_type = 0, .start = 0, .length = 10 },
    .{ .k2 = 2, .map_type = 0, .start = 0, .length = 6 },
    .{ .k2 = 2, .map_type = 0, .start = 0, .length = 12 },
    .{ .k2 = 2, .map_type = 0, .start = 0, .length = 10 },
    .{ .k2 = 0, .map_type = 1, .start = 8, .length = 4 },
    .{ .k2 = 3, .map_type = 0, .start = 0, .length = 8 },
    .{ .k2 = 3, .map_type = 0, .start = 0, .length = 10 },
};

fn puschDefaultAEntry(cp: u32, scs: u32, row_index: u32) PuschTdAllocEntry {
    if (row_index >= 16 or scs >= 4) return .{ .k2 = 0, .map_type = 0, .start = 0, .length = 0 };
    const base = if (cp == 0) &pusch_default_A_normal_cp else &pusch_default_A_extended_cp;
    var e = base[row_index];
    const j = [_]u32{ 1, 1, 2, 3 };
    e.k2 += j[scs];
    return e;
}

pub export fn srsran_mac_zig_pusch_default_time_allocation_A_get(
    cp: u32,
    row_index: u32,
    scs: u32,
    out_opt: ?*PuschTdAllocZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    const e = puschDefaultAEntry(cp, scs, row_index);
    out.* = .{ .k2 = e.k2, .map_type = e.map_type, .start = e.start, .length = e.length };
    return 0;
}

pub export fn srsran_mac_zig_pusch_default_time_allocation_A_table_get(
    cp: u32,
    scs: u32,
    out_opt: ?[*]PuschTdAllocZig,
    out_cap: u32,
) callconv(.c) c_int {
    const out = out_opt orelse return 0;
    if (out_cap < 16) return 0;
    var i: u32 = 0;
    while (i < 16) : (i += 1) {
        const e = puschDefaultAEntry(cp, scs, i);
        out[i] = .{ .k2 = e.k2, .map_type = e.map_type, .start = e.start, .length = e.length };
    }
    return 16;
}

pub const PucchGuardbandDedResZig = extern struct {
    starting_prb: u32,
    nof_rbs: u32,
    has_second_hop: u32,
    second_hop_prb: u32,
};

pub export fn srsran_mac_zig_compute_pucch_crbs(
    size_ul_bwp: u32,
    common_rb_bwp_offset: u32,
    common_nof_cs: u32,
    bwp_crb_start: u32,
    ded_res_opt: ?[*]const PucchGuardbandDedResZig,
    ded_len: u32,
    out_bits_opt: ?[*]u8,
    out_bits_len: u32,
) callconv(.c) c_int {
    const out_bits = out_bits_opt orelse return 1;
    if (common_nof_cs == 0 or size_ul_bwp > 275 or out_bits_len < size_ul_bwp) return 2;
    var i: u32 = 0;
    while (i < out_bits_len) : (i += 1) out_bits[i] = 0;

    var r_pucch: u32 = 0;
    while (r_pucch < 16) : (r_pucch += 1) {
        var prb_first = common_rb_bwp_offset + (r_pucch / common_nof_cs);
        var prb_second = size_ul_bwp -% 1 -% prb_first;
        if (r_pucch / 8 == 1) {
            prb_second = common_rb_bwp_offset + ((r_pucch - 8) / common_nof_cs);
            prb_first = size_ul_bwp -% 1 -% prb_second;
        }
        if (prb_first < size_ul_bwp) out_bits[prb_first] = 1;
        if (prb_second < size_ul_bwp) out_bits[prb_second] = 1;
    }

    if (ded_len > 0) {
        const ded = ded_res_opt orelse return 3;
        var d: u32 = 0;
        while (d < ded_len) : (d += 1) {
            const res = ded[d];
            const crb1_start = bwp_crb_start + res.starting_prb;
            const crb1_stop = crb1_start + res.nof_rbs;
            if (crb1_stop > size_ul_bwp) return 4;
            var idx: u32 = crb1_start;
            while (idx < crb1_stop) : (idx += 1) out_bits[idx] = 1;
            if (res.has_second_hop != 0) {
                const crb2_start = bwp_crb_start + res.second_hop_prb;
                const crb2_stop = crb2_start + res.nof_rbs;
                if (crb2_stop > size_ul_bwp) return 4;
                idx = crb2_start;
                while (idx < crb2_stop) : (idx += 1) out_bits[idx] = 1;
            }
        }
    }
    return 0;
}

pub export fn srsran_mac_zig_convert_rbgs_to_prbs(
    rbgs_mask: u32,
    rbgs_size: u32,
    bwp_start: u32,
    bwp_stop: u32,
    nominal_p: u32,
    out_bits_opt: ?[*]u8,
    out_bits_len: u32,
) callconv(.c) c_int {
    const out_bits = out_bits_opt orelse return 1;
    if (bwp_stop < bwp_start or nominal_p == 0) return 2;
    const prbs_size = bwp_stop - bwp_start;
    if (prbs_size > 275 or out_bits_len < prbs_size) return 2;
    var i: u32 = 0;
    while (i < out_bits_len) : (i += 1) out_bits[i] = 0;
    const first_rbg_size = srsran_mac_zig_rbg_size(bwp_start, bwp_stop, nominal_p, 0);

    var idx: i32 = 0;
    while (true) {
        var found: i32 = -1;
        var bit: u32 = if (idx < 0) 0 else @intCast(idx);
        while (bit < rbgs_size and bit < 32) : (bit += 1) {
            if ((rbgs_mask & (@as(u32, 1) << @intCast(bit))) != 0) {
                found = @intCast(bit);
                break;
            }
        }
        if (found < 0) break;
        idx = found;
        const idx_minus_1: u32 = if (idx == 0) 0xffffffff else @intCast(idx - 1);
        const prb_idx = idx_minus_1 *% nominal_p +% first_rbg_size;
        const add_len = if (idx == 0) first_rbg_size else nominal_p;
        const prb_end = @min(prb_idx +% add_len, prbs_size);
        if (prb_idx < prb_end and prb_idx < prbs_size) {
            var p: u32 = prb_idx;
            while (p < prb_end) : (p += 1) out_bits[p] = 1;
        }
        idx += 1;
        if (idx == @as(i32, @intCast(prbs_size))) break;
    }
    return 0;
}

pub const MacLcDefaultsZig = extern struct {
    priority: u32,
    lcg_id: u32,
    pbr: u32,
    bsd: u32,
    lc_sr_mask: u32,
    lc_sr_delay_applied: u32,
    sr_id: u32,
};

fn macLcDefaultsSet(
    out: *MacLcDefaultsZig,
    priority: u32,
    lcg_id: u32,
    pbr: u32,
    bsd: u32,
) void {
    out.* = .{
        .priority = priority,
        .lcg_id = lcg_id,
        .pbr = pbr,
        .bsd = bsd,
        .lc_sr_mask = 0,
        .lc_sr_delay_applied = 0,
        .sr_id = 0,
    };
}

pub export fn srsran_mac_zig_get_pbr_ceil(bitrate_bps: u64) callconv(.c) u32 {
    const given_bitrate_kbps: f32 = @floatFromInt(bitrate_bps / 8000);
    const pbr_kbps = [_]u32{ 0, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536 };
    for (pbr_kbps) |pbr| {
        if (given_bitrate_kbps <= @as(f32, @floatFromInt(pbr))) return pbr;
    }
    return 65537;
}

pub export fn srsran_mac_zig_make_default_srb_mac_lc_config(
    lcid: u32,
    out_opt: ?*MacLcDefaultsZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    macLcDefaultsSet(out, if (lcid == 2) 3 else 1, 0, 65537, 5);
    return 0;
}

pub export fn srsran_mac_zig_make_default_drb_mac_lc_config(
    out_opt: ?*MacLcDefaultsZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    macLcDefaultsSet(out, 5, 2, 0, 300);
    return 0;
}

pub export fn srsran_mac_zig_make_gbr_drb_mac_lc_config(
    gbr_ul_bps: u64,
    out_opt: ?*MacLcDefaultsZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    macLcDefaultsSet(out, 4, 1, srsran_mac_zig_get_pbr_ceil(gbr_ul_bps), 300);
    return 0;
}

pub export fn srsran_mac_zig_make_non_gbr_drb_mac_lc_config(
    out_opt: ?*MacLcDefaultsZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    macLcDefaultsSet(out, 5, 2, 8, 300);
    return 0;
}

pub const RarUlGrantZig = extern struct {
    rapid: u32,
    temp_crnti: u32,
    ta: u32,
    freq_resource_assignment: u32,
    time_resource_assignment: u32,
    mcs: u32,
    tpc: i32,
    csi_req: u32,
    freq_hop_flag: u32,
};

pub export fn srsran_mac_zig_encode_rar_pdu(
    grants_opt: ?[*]const RarUlGrantZig,
    nof_grants: u32,
    out_opt: ?[*]u8,
    out_len: u32,
) callconv(.c) c_int {
    if (nof_grants == 0) return 1;
    const grants = grants_opt orelse return 1;
    const out = out_opt orelse return 1;
    const required = nof_grants * 8;
    if (out_len < required) return 2;
    @memset(out[0..out_len], 0);

    var i: u32 = 0;
    while (i < nof_grants) : (i += 1) {
        const g = grants[i];
        const base = i * 8;
        const is_last = (i + 1 == nof_grants);
        out[base] = (if (is_last) @as(u8, 0) else @as(u8, 0x80)) |
            @as(u8, 0x40) | @as(u8, @intCast(g.rapid & 0x3f));
        out[base + 1] = @intCast((g.ta >> 5) & 0x7f);
        out[base + 2] = @intCast(((g.ta & 0x1f) << 3) |
            (if (g.freq_hop_flag != 0) @as(u32, 1) << 2 else @as(u32, 0)) |
            ((g.freq_resource_assignment >> 12) & 0x3));
        out[base + 3] = @intCast((g.freq_resource_assignment >> 4) & 0xff);
        out[base + 4] = @intCast(((g.freq_resource_assignment & 0xf) << 4) |
            (g.time_resource_assignment & 0xf));
        out[base + 5] = @intCast(((g.mcs & 0xf) << 4) |
            ((@as(u32, @bitCast(g.tpc)) & 0x7) << 1) |
            (if (g.csi_req != 0) @as(u32, 1) else @as(u32, 0)));
        out[base + 6] = @intCast((g.temp_crnti >> 8) & 0xff);
        out[base + 7] = @intCast(g.temp_crnti & 0xff);
    }
    return 0;
}

pub const MacUlSubpduParseZig = extern struct {
    lcid: u32,
    header_length: u32,
    payload_offset: u32,
    payload_length: u32,
    total_length: u32,
    f_bit: u32,
};

fn macUlSubpduIsValidLcid(lcid: u32) bool {
    return lcid <= 63 and (lcid < 33 or lcid > 51);
}

fn macUlSubpduIsCcch(lcid: u32) bool {
    return lcid == 0 or lcid == 52;
}

fn macUlSubpduIsSdu(lcid: u32) bool {
    return lcid >= 1 and lcid <= 32;
}

fn macUlSubpduIsVarLenCe(lcid: u32) bool {
    return lcid == 60 or lcid == 62;
}

fn macUlSubpduHasLengthField(lcid: u32) bool {
    if (macUlSubpduIsCcch(lcid)) return false;
    return macUlSubpduIsSdu(lcid) or macUlSubpduIsVarLenCe(lcid);
}

fn macUlSubpduCeSize(lcid: u32) u32 {
    return switch (lcid) {
        52 => 6,
        0 => 8,
        58 => 2,
        61, 59 => 1,
        57 => 2,
        62, 60 => 1,
        63 => 0,
        else => 0,
    };
}

pub export fn srsran_mac_zig_parse_ul_sch_subpdu(
    head0: u8,
    head1: u8,
    head2: u8,
    subpdu_len: u32,
    out_opt: ?*MacUlSubpduParseZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    out.* = std.mem.zeroes(MacUlSubpduParseZig);
    if (subpdu_len == 0) return 1;

    const f_bit = (head0 & 0x40) != 0;
    const lcid: u32 = head0 & 0x3f;
    out.lcid = lcid;
    out.f_bit = if (f_bit) 1 else 0;
    if (!macUlSubpduIsValidLcid(lcid)) return 2;

    var header_length: u32 = 1;
    var payload_len: u32 = 0;
    if (macUlSubpduHasLengthField(lcid)) {
        if (subpdu_len < (if (f_bit) @as(u32, 3) else @as(u32, 2))) {
            out.header_length = header_length;
            return 3;
        }
        var sdu_len: u32 = head1;
        header_length += 1;
        if (f_bit) {
            sdu_len = (sdu_len << 8) | head2;
            header_length += 1;
        }
        if (subpdu_len < header_length + sdu_len) {
            out.header_length = header_length;
            out.payload_length = sdu_len;
            return 4;
        }
        payload_len = sdu_len;
    } else if (lcid == 63) {
        payload_len = subpdu_len - 1;
    } else {
        const ce_size = macUlSubpduCeSize(lcid);
        if (subpdu_len < header_length + ce_size) {
            out.header_length = header_length;
            out.payload_length = ce_size;
            return 5;
        }
        payload_len = ce_size;
    }

    out.header_length = header_length;
    out.payload_offset = header_length;
    out.payload_length = payload_len;
    out.total_length = header_length + payload_len;
    return 0;
}

pub const MacDlSduEncoderPlan = extern struct {
    valid: u32,
    subheader_len: u32,
    max_sdu_size: u32,
    payload_offset: u32,
};

fn macDlSduSubheaderSize(payload: u32) u32 {
    if (payload == 0) return 0;
    if (payload >= 256) return 3;
    return 2;
}

fn macDlSduPayloadSize(mac_sdu_size: u32) u32 {
    if (mac_sdu_size <= 257) {
        if (mac_sdu_size < 2) return 0;
        return mac_sdu_size - 2;
    }
    return mac_sdu_size - 3;
}

fn macDlEncodeSubheader(
    pdu: []u8,
    offset_ptr: *u32,
    f_bit: bool,
    lcid: u32,
    header_len: u32,
    payload_len: u32,
) bool {
    var off = offset_ptr.*;
    if (off >= pdu.len) return false;
    const f: u8 = if (f_bit) 0x40 else 0x00;
    pdu[off] = f | @as(u8, @intCast(lcid & 0x3f));
    off += 1;
    if (header_len == 3) {
        if (off + 2 > pdu.len) return false;
        pdu[off] = @intCast((payload_len >> 8) & 0xff);
        pdu[off + 1] = @intCast(payload_len & 0xff);
        off += 2;
    } else if (header_len == 2) {
        if (off + 1 > pdu.len) return false;
        pdu[off] = @intCast(payload_len & 0xff);
        off += 1;
    } else if (header_len != 1) {
        return false;
    }
    offset_ptr.* = off;
    return true;
}

pub export fn srsran_mac_zig_dl_sch_sdu_subheader_size(payload: u32) callconv(.c) u32 {
    return macDlSduSubheaderSize(payload);
}

pub export fn srsran_mac_zig_dl_sch_get_sdu_encoder(
    capacity: u32,
    byte_offset: u32,
    lcid: u32,
    estimate: u32,
    out_max_sdu_size: ?*u32,
) callconv(.c) u32 {
    const out = out_max_sdu_size orelse return 0;
    out.* = 0;
    if (estimate == 0) return 0;
    if (byte_offset > capacity) return 0;
    const rem = capacity - byte_offset;
    const min_required: u32 = 2 + 1 + (if (lcid != 0) @as(u32, 2) else 0);
    if (rem < min_required) return 0;
    const required = estimate + macDlSduSubheaderSize(estimate);
    const space_estim = @min(rem, required);
    out.* = macDlSduPayloadSize(space_estim);
    return 1;
}

pub export fn srsran_mac_zig_dl_sch_encode_subheader(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    f_bit: u32,
    lcid: u32,
    header_len: u32,
    payload_len: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 1;
    const off = offset_ptr orelse return 1;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    if (!macDlEncodeSubheader(slice, off, f_bit != 0, lcid, header_len, payload_len)) return 1;
    return 0;
}

pub export fn srsran_mac_zig_dl_sch_encode_sdu(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    lcid: u32,
    subheader_len_ptr: ?*u32,
    max_sdu_size: u32,
    sdu_bytes_written: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 0;
    const offset = offset_ptr orelse return 0;
    const subhr_ptr = subheader_len_ptr orelse return 0;
    if (sdu_bytes_written == 0 or sdu_bytes_written > max_sdu_size) return 0;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var subhr = subhr_ptr.*;
    if (macDlSduSubheaderSize(sdu_bytes_written) != subhr) {
        if (subhr != 3) return 0;
        const new_start = offset.* + 2;
        if (new_start + 1 + sdu_bytes_written > capacity) return 0;
        const src = new_start + 1;
        std.mem.copyForwards(
            u8,
            slice[new_start .. new_start + sdu_bytes_written],
            slice[src .. src + sdu_bytes_written],
        );
        subhr = 2;
    }
    if (offset.* + subhr + sdu_bytes_written > capacity) return 0;
    var cur = offset.*;
    if (!macDlEncodeSubheader(slice, &cur, subhr > 2, lcid, subhr, sdu_bytes_written)) return 0;
    cur += sdu_bytes_written;
    offset.* = cur;
    subhr_ptr.* = subhr;
    return subhr + sdu_bytes_written;
}

pub export fn srsran_mac_zig_dl_sch_add_sdu(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    lcid: u32,
    sdu_ptr: ?[*]const u8,
    sdu_len: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 0;
    const offset = offset_ptr orelse return 0;
    const sdu = sdu_ptr orelse return 0;
    if (sdu_len == 0) return 0;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var max_sdu_size: u32 = 0;
    if (srsran_mac_zig_dl_sch_get_sdu_encoder(capacity, offset.*, lcid, sdu_len, &max_sdu_size) == 0) return 0;
    if (sdu_len > max_sdu_size) return 0;
    var subhr = macDlSduSubheaderSize(max_sdu_size);
    const payload_offset = offset.* + subhr;
    if (payload_offset + sdu_len > capacity) return 0;
    @memcpy(slice[payload_offset .. payload_offset + sdu_len], sdu[0..sdu_len]);
    return srsran_mac_zig_dl_sch_encode_sdu(
        pdu,
        capacity,
        offset,
        lcid,
        &subhr,
        max_sdu_size,
        sdu_len,
    );
}

pub export fn srsran_mac_zig_dl_sch_add_ue_con_res_id(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    payload_ptr: ?[*]const u8,
    payload_len: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 1;
    const offset = offset_ptr orelse return 1;
    const payload = payload_ptr orelse return 1;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var cur = offset.*;
    if (!macDlEncodeSubheader(slice, &cur, false, 62, 1, payload_len)) return 1;
    if (cur + payload_len > capacity) return 1;
    @memcpy(slice[cur .. cur + payload_len], payload[0..payload_len]);
    cur += payload_len;
    offset.* = cur;
    return 0;
}

pub export fn srsran_mac_zig_dl_sch_add_tag_cmd(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    tag_id: u32,
    ta_cmd: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 0;
    const offset = offset_ptr orelse return 0;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var cur = offset.*;
    if (!macDlEncodeSubheader(slice, &cur, false, 61, 1, 1)) return 0;
    if (cur >= capacity) return 0;
    slice[cur] = @intCast((tag_id & 0xc0) | (ta_cmd & 0x3f));
    cur += 1;
    offset.* = cur;
    return 1;
}

pub export fn srsran_mac_zig_dl_sch_add_padding(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    len: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 0;
    const offset = offset_ptr orelse return 0;
    if (len == 0) return 0;
    const sdu_len = len - 1;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var cur = offset.*;
    if (!macDlEncodeSubheader(slice, &cur, false, 63, 1, sdu_len)) return 0;
    if (cur + sdu_len > capacity) return 0;
    @memset(slice[cur .. cur + sdu_len], 0);
    cur += sdu_len;
    offset.* = cur;
    return 1;
}
