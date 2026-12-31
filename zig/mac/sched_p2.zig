// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// P2 scheduler/MAC configuration pure-logic helpers.

const std = @import("std");
const tbs_impl = @import("tbs");

pub const MacCellGroupParams = extern struct {
    periodic_timer: u32,
    retx_timer: u32,
    has_lc_sr_delay_timer: u32,
    lc_sr_delay_timer: u32,
    has_sr_prohibit_timer: u32,
    sr_prohibit_timer: u32,
    max_tx: u32,
    phr_prohibit_timer: u32,
};

pub const MacCellGroupDefaults = extern struct {
    has_sr_prohibit_timer: u32,
    sr_prohibit_timer: u32,
    max_tx: u32,
    periodic_timer: u32,
    retx_timer: u32,
    has_lc_sr_delay_timer: u32,
    lc_sr_delay_timer: u32,
    tag_id: u32,
    ta_timer: u32,
    phr_periodic_timer: u32,
    phr_prohibit_timer: u32,
    phr_power_factor_change: u32,
    phr_multiple: u32,
    phr_dummy: u32,
    phr_type_to_other_cell: u32,
    phr_mode: u32,
    skip_uplink_tx_dynamic: u32,
    nof_sr_config: u32,
    nof_tag_config: u32,
};

pub export fn srsran_mac_zig_make_initial_mac_cell_group_config(
    params_opt: ?*const MacCellGroupParams,
    out_opt: ?*MacCellGroupDefaults,
) callconv(.c) u32 {
    const p = params_opt orelse return 1;
    const out = out_opt orelse return 1;
    out.* = .{
        .has_sr_prohibit_timer = if (p.has_sr_prohibit_timer != 0) 1 else 0,
        .sr_prohibit_timer = if (p.has_sr_prohibit_timer != 0) p.sr_prohibit_timer else 0,
        .max_tx = p.max_tx,
        .periodic_timer = p.periodic_timer,
        .retx_timer = p.retx_timer,
        .has_lc_sr_delay_timer = if (p.has_lc_sr_delay_timer != 0) 1 else 0,
        .lc_sr_delay_timer = if (p.has_lc_sr_delay_timer != 0) p.lc_sr_delay_timer else 0,
        .tag_id = 0,
        .ta_timer = 0, // infinity
        .phr_periodic_timer = 10, // sf10
        .phr_prohibit_timer = p.phr_prohibit_timer,
        .phr_power_factor_change = 1, // db1
        .phr_multiple = 0,
        .phr_dummy = 0,
        .phr_type_to_other_cell = 0,
        .phr_mode = 0, // real
        .skip_uplink_tx_dynamic = 0,
        .nof_sr_config = 1,
        .nof_tag_config = 1,
    };
    return 0;
}

pub export fn srsran_mac_zig_type0_css_n0_slot(
    o: f64,
    m: f64,
    scs_common: u8,
    ssb_index: u32,
) callconv(.c) u32 {
    if (scs_common >= 5) return 0;
    const pow2_mu: u32 = @as(u32, 1) << @intCast(scs_common);
    const nof_slots: u32 = pow2_mu * 10;
    const val = o * @as(f64, @floatFromInt(pow2_mu)) + @floor(@as(f64, @floatFromInt(ssb_index)) * m);
    const q: u32 = @intFromFloat(@floor(val / @as(f64, @floatFromInt(nof_slots))));
    const is_even = q % 2;
    return @as(u32, @intFromFloat(val)) % nof_slots + is_even * nof_slots;
}

pub const PdschConfigDefaults = extern struct {
    mcs_table: u32,
    nof_oh_prb: u32,
    tb_scaling_field: u32,
    nof_layers: u32,
    max_nof_cws_scheduled_by_dci: u32,
};

pub export fn srsran_mac_zig_pdsch_config_defaults(
    is_f1_1: u32,
    has_serving: u32,
    x_overhead: u32,
    is_max_cw_two: u32,
    nof_layers: u32,
    out_opt: ?*PdschConfigDefaults,
) callconv(.c) u32 {
    const out = out_opt orelse return 1;
    out.* = .{
        .mcs_table = 0, // qam64 for f1_0; f1_1 overrides in adapter
        .nof_oh_prb = if (has_serving != 0) x_overhead else 0,
        .tb_scaling_field = 0,
        .nof_layers = if (is_f1_1 != 0) nof_layers else 1,
        .max_nof_cws_scheduled_by_dci = if (is_f1_1 != 0 and is_max_cw_two != 0) 2 else 1,
    };
    return 0;
}

pub export fn srsran_mac_zig_tpc_adjust_prohibit_time_slots(
    prohibit_time_ms: u32,
    scs: u32,
) callconv(.c) u32 {
    if (scs >= 4) return prohibit_time_ms << @intCast(scs);
    return prohibit_time_ms << @intCast(scs);
}

pub export fn srsran_mac_zig_pusch_latest_f_cl(has_value: u32, value: i32) callconv(.c) i32 {
    return if (has_value != 0) value else 0;
}

pub export fn srsran_mac_zig_pusch_handle_phr_needed(has_pwr_ctrl: u32) callconv(.c) u32 {
    return if (has_pwr_ctrl != 0) 1 else 0;
}

pub export fn srsran_mac_zig_default_tpc_command() callconv(.c) u8 {
    return 1;
}

pub export fn srsran_mac_zig_pusch_td_resource_indices(
    is_tdd: u32,
    min_k1: u32,
    is_dl_heavy: u32,
    nof_td: u32,
    td_k2_opt: ?[*]const u32,
    partial_ul_opt: ?[*]const u8,
    out_opt: ?[*]u32,
    out_cap: u32,
) callconv(.c) u32 {
    if (nof_td == 0) return 0;
    const td_k2 = td_k2_opt orelse return 0;
    const out = out_opt orelse return 0;
    var count: u32 = 0;
    if (is_tdd == 0) {
        var i: u32 = 0;
        while (i < nof_td) : (i += 1) {
            if (td_k2[i] <= min_k1) {
                if (count >= out_cap) break;
                out[count] = i;
                count += 1;
            }
        }
        return count;
    }
    const partial_ul = partial_ul_opt orelse return 0;
    var td_idx: u32 = 0;
    while (td_idx < nof_td) : (td_idx += 1) {
        if (partial_ul[td_idx] != 0) continue;
        const k2 = td_k2[td_idx];
        if (is_dl_heavy != 0 and k2 <= min_k1) {
            if (count != 0) {
                var j: u32 = 0;
                while (j < count) : (j += 1) {
                    if (td_k2[out[j]] != k2) break;
                    if (j + 1 == count) {
                        // all existing entries share k2
                    }
                }
                var different = false;
                j = 0;
                while (j < count) : (j += 1) {
                    if (td_k2[out[j]] != k2) different = true;
                }
                if (different) break;
            }
            if (count >= out_cap) break;
            out[count] = td_idx;
            count += 1;
        }
        if (is_dl_heavy == 0) {
            if (count >= out_cap) break;
            out[count] = td_idx;
            count += 1;
        }
    }
    return count;
}

pub export fn srsran_mac_zig_paging_slot_in_ss0_match(
    pdcch_slot_uint: u32,
    nof_slots_per_subframe: u32,
    is_odd_hrf: u32,
    i_s: u32,
    type0_slot_uint: u32,
) callconv(.c) u32 {
    if ((i_s == 0 and is_odd_hrf != 0) or (i_s == 1 and is_odd_hrf == 0)) {
        return 0;
    }
    const paging_period_slots = 20 * nof_slots_per_subframe;
    if (paging_period_slots == 0) return 0;
    return if (pdcch_slot_uint % paging_period_slots == type0_slot_uint) 1 else 0;
}

pub export fn srsran_mac_zig_paging_slot_in_ss_gt0_match(
    pdcch_slot_uint: u32,
    periodicity_in_slots: u32,
    type2_slot_uint: u32,
) callconv(.c) u32 {
    if (periodicity_in_slots == 0) return 0;
    return if (pdcch_slot_uint % periodicity_in_slots == type2_slot_uint) 1 else 0;
}

pub export fn srsran_mac_zig_dci_1_0_harq_timing_indicator(k1: u32) callconv(.c) u32 {
    return if (k1 <= 8) k1 - 1 else 0;
}

pub export fn srsran_mac_zig_dci_1_1_harq_timing_indicator(
    k1: u32,
    values_opt: ?[*]const u8,
    count: u32,
) callconv(.c) u32 {
    const values = values_opt orelse return 0xffffffff;
    var i: u32 = 0;
    while (i < count) : (i += 1) {
        if (values[i] == k1) return i;
    }
    return 0xffffffff;
}

pub export fn srsran_mac_zig_pdsch_scrambling_id(
    pci: u32,
    has_dedicated_id: u32,
    dedicated_id: u32,
    is_f1_0: u32,
    is_common_ss: u32,
) callconv(.c) u32 {
    if (has_dedicated_id != 0 and (is_f1_0 == 0 or is_common_ss == 0)) {
        return dedicated_id;
    }
    return pci;
}

pub export fn srsran_mac_zig_rlm_n_rlm(l_max: u8) callconv(.c) u8 {
    return switch (l_max) {
        4 => 2,
        8 => 4,
        64 => 8,
        else => 0,
    };
}

pub export fn srsran_mac_zig_rlm_select_csi_indices(
    nof_csi: u32,
    is_candidate_opt: ?[*]const u8,
    start_rlm_idx: u32,
    max_n_rlm: u32,
    out_opt: ?[*]u32,
    out_cap: u32,
) callconv(.c) u32 {
    const flags = is_candidate_opt orelse return 0;
    const out = out_opt orelse return 0;
    var all_candidates = nof_csi == 5;
    if (all_candidates) {
        var i: u32 = 0;
        while (i < nof_csi) : (i += 1) {
            if (flags[i] == 0) {
                all_candidates = false;
                break;
            }
        }
    }
    var csi_idx: u32 = if (all_candidates) 1 else 0;
    var rlm_idx = start_rlm_idx;
    var count: u32 = 0;
    while (rlm_idx < max_n_rlm) : (rlm_idx += 1) {
        if (csi_idx >= nof_csi) break;
        if (flags[csi_idx] != 0) {
            if (count < out_cap) {
                out[count] = csi_idx;
                count += 1;
            } else break;
        }
        csi_idx += 1;
    }
    return count;
}

pub export fn srsran_mac_zig_nof_slots_per_frame(scs: u32) callconv(.c) u32 {
    if (scs >= 5) return 0;
    return (@as(u32, 1) << @intCast(scs)) * 10;
}

pub export fn srsran_mac_zig_csi_max_rs_period(scs: u32) callconv(.c) u32 {
    if (scs >= 5) return 640;
    const val: u32 = 80 * (@as(u32, 1) << @intCast(scs));
    return @min(val, 640);
}

pub export fn srsran_mac_zig_csi_rs_period_valid(
    period_slots: u32,
    tdd_period_slots: u32,
    ref_scs: u32,
) callconv(.c) u32 {
    if (tdd_period_slots == 0 or period_slots % tdd_period_slots != 0) return 0;
    if (ref_scs >= 5) return 0;
    const s = (@as(u32, 1) << @intCast(ref_scs));
    const opts = [_]u32{ 10 * s, 20 * s, 40 * s, 80 * s };
    for (opts) |o| if (o == period_slots) return 1;
    return 0;
}

pub export fn srsran_mac_zig_csi_find_valid_period(
    tdd_period_slots: u32,
    ref_scs: u32,
) callconv(.c) u32 {
    if (tdd_period_slots == 0) return 0;
    const max_period = srsran_mac_zig_csi_max_rs_period(ref_scs);
    if (max_period % tdd_period_slots == 0) return max_period;
    const options = [_]u32{ 4, 5, 8, 10, 16, 20, 32, 40, 64, 80, 160, 320, 640 };
    var i: usize = options.len;
    while (i > 0) {
        i -= 1;
        const cand = options[i];
        if (cand < max_period and cand % tdd_period_slots == 0) return cand;
    }
    return 0;
}

pub export fn srsran_mac_zig_csi_freq_occupation_rbs(nof_crbs: u32, bwp_nof_rbs: u32) callconv(.c) u32 {
    const mult4 = 4 * ((nof_crbs + 3) / 4);
    return @max(mult4, @min(@as(u32, 24), bwp_nof_rbs));
}

pub export fn srsran_mac_zig_occ_cs_to_cs(occ_cs_idx: u32, nof_css: u32) callconv(.c) u32 {
    if (nof_css == 0) return 0;
    const cs_step = 12 / nof_css;
    return (occ_cs_idx * cs_step) % 12;
}

pub export fn srsran_mac_zig_occ_cs_to_occ(occ_cs_idx: u32, nof_css: u32) callconv(.c) u32 {
    if (nof_css == 0) return 0;
    return occ_cs_idx / nof_css;
}

pub export fn srsran_mac_zig_monitored_pdcch_candidates(
    nof_candidates_sum: u32,
    is_common_ss: u32,
    is_non_fallback_f01_11: u32,
) callconv(.c) u32 {
    if (is_common_ss != 0 or is_non_fallback_f01_11 == 0) return nof_candidates_sum;
    return nof_candidates_sum * 2;
}

pub export fn srsran_mac_zig_max_nof_pdcch_candidates(
    coreset_freq_resources: u32,
    coreset_duration: u32,
    nof_cces_per_candidate: u32,
) callconv(.c) u32 {
    if (nof_cces_per_candidate == 0) return 0;
    const max_coreset_cces = coreset_freq_resources * coreset_duration;
    var max_cand = max_coreset_cces / nof_cces_per_candidate;
    if (max_cand == 7) max_cand = 6;
    return @min(max_cand, 8);
}

pub export fn srsran_mac_zig_csi_sr_collision(
    sr_offset: u32,
    csi_offset: u32,
    sr_period: u32,
    csi_period: u32,
) callconv(.c) u32 {
    if (sr_period == 0 or csi_period == 0) return 1;
    const a = sr_period;
    const b = csi_period;
    var x = a;
    var y = b;
    while (y != 0) {
        const t = x % y;
        x = y;
        y = t;
    }
    const gcd = x;
    const lcm = (a / gcd) * b;
    if (lcm == 0) return 0;
    var csi_off: u32 = csi_offset;
    while (csi_off < lcm) {
        var sr_off: u32 = sr_offset;
        while (sr_off < lcm) {
            if (csi_off == sr_off) return 1;
            sr_off += sr_period;
        }
        csi_off += csi_period;
    }
    return 0;
}

pub export fn srsran_mac_zig_pusch_td_list_sorted(
    k2_opt: ?[*]const u32,
    symbols_len_opt: ?[*]const u32,
    count: u32,
) callconv(.c) u32 {
    if (count <= 1) return 1;
    const k2 = k2_opt orelse return 0;
    const lens = symbols_len_opt orelse return 0;
    var i: u32 = 1;
    while (i < count) : (i += 1) {
        const k_prev = k2[i - 1];
        const k_cur = k2[i];
        if (k_prev > k_cur) return 0;
        if (k_prev == k_cur and lens[i - 1] < lens[i]) return 0;
    }
    return 1;
}

pub export fn srsran_mac_zig_le_u32(value: u32, limit: u32) callconv(.c) u32 {
    return if (value <= limit) 1 else 0;
}

pub export fn srsran_mac_zig_cells_present(has_value: u32, size: u32) callconv(.c) u32 {
    return if (has_value != 0 and size != 0) 1 else 0;
}

pub export fn srsran_mac_zig_max_csi_dl_ports(
    ports_opt: ?[*]const u32,
    count: u32,
) callconv(.c) u32 {
    const ports = ports_opt orelse return 1;
    var max_ports: u32 = 1;
    var i: u32 = 0;
    while (i < count) : (i += 1) {
        if (ports[i] > max_ports) max_ports = ports[i];
    }
    return max_ports;
}

pub export fn srsran_mac_zig_cell_index_valid(cell_index: u32, max_cells: u32) callconv(.c) u32 {
    return if (cell_index < max_cells) 1 else 0;
}

pub export fn srsran_mac_zig_tbs_calculate_from_mcs(
    mod_order: u32,
    target_code_rate: f32,
    nof_symbols: u32,
    dmrs_prbs: u32,
    nof_oh_prb: u32,
    nof_layers: u32,
    tb_scaling: u32,
    nof_prbs: u32,
) callconv(.c) u32 {
    return tbs_impl.calculate(
        @intCast(nof_symbols),
        @intCast(dmrs_prbs),
        @intCast(nof_oh_prb),
        @intCast(mod_order),
        target_code_rate,
        @intCast(nof_layers),
        @intCast(tb_scaling),
        @intCast(nof_prbs),
    );
}

pub export fn srsran_mac_zig_optional_all_present(a: u32, b: u32) callconv(.c) u32 {
    return if (a != 0 and b != 0) 1 else 0;
}
