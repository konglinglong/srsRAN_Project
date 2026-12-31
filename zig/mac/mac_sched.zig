// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");
const srsran_mac_zig_cqi_to_mcs = root.srsran_mac_zig_cqi_to_mcs;
const srsran_mac_zig_rbg_size = root.srsran_mac_zig_rbg_size;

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

pub const PrbsConfig = struct {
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

pub fn prbsBitsPerSymbol(modulation_order: u32) u32 {
    return if (modulation_order == 0) 1 else modulation_order;
}

pub fn prbsEstimateNofInfoHigh3824(payload_bits: u32, tcr: f32) f32 {
    const nof_info_prime_estim: u32 = @max(@as(u32, 3840), payload_bits + 24);
    var c: u32 = 1;
    if (tcr <= 0.25) {
        c = (nof_info_prime_estim + 24) / 3816;
    } else if (nof_info_prime_estim > 8424) {
        c = (nof_info_prime_estim + 24) / 8424;
    }
    return @floatFromInt(8 * c * ((nof_info_prime_estim + 24) / (8 * c)) - 24);
}

pub fn prbsEstimateRequiredNofPrbs(cfg: PrbsConfig, max_nof_available_rbs: u32) u32 {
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

pub fn prbsTbsCalculate(cfg: PrbsConfig, n_prb: u32) u32 {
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

pub fn prbsLinearSearchUpperBound(cfg: PrbsConfig, nof_prbs_estimate: u32, max_nof_available_rbs: u32) PrbsTbs {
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

pub fn prbsGetNofPrbs(cfg: PrbsConfig, max_nof_available_rbs: u32) PrbsTbs {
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

pub const PucchDefaultResourceEntry = struct {
    format: u32,
    first_symbol_index: u32,
    nof_symbols: u32,
    rb_bwp_offset: u32,
    cs_indexes: [4]u8,
    nof_cs: u8,
};

pub const pucch_default_resource_table = [_]PucchDefaultResourceEntry{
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

pub fn macSlotDiffModulo(slot_count: u32, offset: u32, hyperframe_slots: u32) u32 {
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

pub fn pdcchAggregationMcs(config_cqi: f32, mcs_table: u32) tbs_impl.McsEntry {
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

pub fn pdcchCodeRate(nof_dci_bits: u32, aggr_lvl_index: u32) f32 {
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

pub const PdschTdAllocEntry = struct {
    k0: u32,
    map_type: u32,
    start: u32,
    length: u32,
};

pub const pdsch_default_A_normal_cp = [_]PdschTdAllocEntry{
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

pub const pdsch_default_A_extended_cp = [_]PdschTdAllocEntry{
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

pub fn pdschDefaultAEntry(cp: u32, dmrs_pos: u32, row_index: u32) PdschTdAllocEntry {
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

pub const PuschTdAllocEntry = struct {
    k2: u32,
    map_type: u32,
    start: u32,
    length: u32,
};

pub const pusch_default_A_normal_cp = [_]PuschTdAllocEntry{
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

pub const pusch_default_A_extended_cp = [_]PuschTdAllocEntry{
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

pub fn puschDefaultAEntry(cp: u32, scs: u32, row_index: u32) PuschTdAllocEntry {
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
