// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P4 scheduler migration helpers.

pub export fn srsran_mac_zig_p4_harq_mod(idx: u32, size: u32) callconv(.c) u32 {
    if (size == 0) return 0;
    return idx % size;
}

pub export fn srsran_mac_zig_p4_grid_bit_index(crb: u32, sym: u32, nof_rbs: u32) callconv(.c) u32 {
    return crb +% sym *% nof_rbs;
}

pub export fn srsran_mac_zig_p4_cell_crc_msg3(ue_index: u32, invalid_index: u32) callconv(.c) u32 {
    return if (ue_index == invalid_index) 1 else 0;
}

pub export fn srsran_mac_zig_p4_csi_period_matches(diff: u32, period: u32) callconv(.c) u32 {
    if (period == 0) return 0;
    return if ((diff % period) == 0) 1 else 0;
}

pub export fn srsran_mac_zig_p4_paging_sfn_check(
    sfn: u32,
    frame_offset: u32,
    drx_cycle: u32,
    t_div_n: u32,
    ue_id_mod_n: u32,
) callconv(.c) u32 {
    if (drx_cycle == 0) return 0;
    return if (((sfn + frame_offset) % drx_cycle) == (t_div_n * ue_id_mod_n)) 1 else 0;
}

pub export fn srsran_mac_zig_p4_paging_retry_exhausted(retry_count: u32, max_retries: u32) callconv(.c) u32 {
    return if (retry_count >= max_retries) 1 else 0;
}

pub export fn srsran_mac_zig_p4_prach_guardband_start(prb_start: u32, guardband: u32) callconv(.c) u32 {
    return prb_start - @min(guardband, prb_start);
}

pub export fn srsran_mac_zig_p4_prach_guardband_stop(
    prb_start: u32,
    nof_prbs: u32,
    guardband: u32,
    crbs_len: u32,
) callconv(.c) u32 {
    return @min(prb_start + nof_prbs + guardband, crbs_len);
}

pub export fn srsran_mac_zig_p4_msg3_delay(k2: u32, scs_mu: u32) callconv(.c) u32 {
    const deltas = [_]u32{ 2, 3, 4, 6 };
    if (scs_mu >= deltas.len) return k2;
    return k2 + deltas[scs_mu];
}

pub export fn srsran_mac_zig_p4_si_window_expired(now: u32, stop: u32) callconv(.c) u32 {
    return if (now >= stop) 1 else 0;
}

pub export fn srsran_mac_zig_p4_si_paging_offset_aligned(offset_mod: u32, t_div_n: u32) callconv(.c) u32 {
    if (t_div_n == 0) return 0;
    return if ((offset_mod % t_div_n) == 0) 1 else 0;
}

pub export fn srsran_mac_zig_p4_sib1_rtx_period_ms(ssb_period_ms: u32, retx_period_ms: u32) callconv(.c) u32 {
    return @max(ssb_period_ms, retx_period_ms);
}

pub export fn srsran_mac_zig_p4_ssb_freq_cutoff_blocks(
    arfcn_f_ref: u32,
    cutoff: u32,
    slot_idx: u32,
) callconv(.c) u32 {
    return if (arfcn_f_ref <= cutoff and slot_idx > 1) 1 else 0;
}

pub export fn srsran_mac_zig_p4_event_log_mode(debug_enabled: c_int, info_enabled: c_int) callconv(.c) u32 {
    if (debug_enabled != 0) return 2;
    if (info_enabled != 0) return 1;
    return 0;
}

pub export fn srsran_mac_zig_p4_metrics_pre_reserved(a: u32, b: u32) callconv(.c) u32 {
    return @min(a, b);
}

pub export fn srsran_mac_zig_p4_result_log_skip_broadcast(
    log_broadcast: c_int,
    is_si_rnti: c_int,
) callconv(.c) u32 {
    return if (log_broadcast == 0 and is_si_rnti != 0) 1 else 0;
}

pub export fn srsran_mac_zig_p4_pdcch_nzp_csi_power_offset(has_list: c_int, has_value: c_int) callconv(.c) u32 {
    return if (has_list != 0 and has_value != 0) 1 else 0;
}

pub export fn srsran_mac_zig_p4_pdcch_dci_iter_exhausted(idx: u32, size: u32) callconv(.c) u32 {
    return if (idx >= size) 1 else 0;
}

pub export fn srsran_mac_zig_p4_pucch_common_sr_present(is_common: c_int, srss_size: u32) callconv(.c) u32 {
    return if (is_common != 0 and srss_size > 0) 1 else 0;
}

pub export fn srsran_mac_zig_p4_pucch_alloc_type_class(alloc_type: u32) callconv(.c) u32 {
    return switch (alloc_type) {
        0 => 0,
        1 => 1,
        2 => 2,
        3 => 3,
        4 => 4,
        else => 5,
    };
}

pub export fn srsran_mac_zig_p4_pucch_resources_collide(
    overlaps: c_int,
    same_format: c_int,
    same_grants: c_int,
    same_multiplexing: c_int,
) callconv(.c) u32 {
    if (overlaps == 0) return 0;
    return if (same_format != 0 or same_grants == 0 or same_multiplexing != 0) 1 else 0;
}

pub export fn srsran_mac_zig_p4_pucch_rnti_conflict(res_rnti: u32, rnti: u32, invalid_rnti: u32) callconv(.c) u32 {
    return if (res_rnti != invalid_rnti and res_rnti != rnti) 1 else 0;
}

pub export fn srsran_mac_zig_p4_clamp_u32(value: u32, max_value: u32) callconv(.c) u32 {
    return @min(value, max_value);
}

pub export fn srsran_mac_zig_p4_ema_update(avg: f32, count: f32, coeff: f32) callconv(.c) f32 {
    return avg + coeff * (count - avg);
}

pub export fn srsran_mac_zig_p4_positive_i32(value: i32) callconv(.c) i32 {
    return if (value > 0) value else 0;
}

pub export fn srsran_mac_zig_p4_sr_grant_if_no_data(pending_bytes: i32, srb_grant_bytes: u32) callconv(.c) u32 {
    return if (pending_bytes <= 0) srb_grant_bytes else 0;
}

pub export fn srsran_mac_zig_p4_srs_ue_has_srs_config(has_ul_ded: c_int, has_srs_cfg: c_int) callconv(.c) u32 {
    return if (has_ul_ded != 0 and has_srs_cfg != 0) 1 else 0;
}

pub export fn srsran_mac_zig_p4_uci_harq_bits_class(bits: u32) callconv(.c) u32 {
    if (bits <= 2) return 0;
    if (bits <= 11) return 1;
    return 2;
}

pub export fn srsran_mac_zig_p4_uci_wheel_size(sr_max: u32, csi_max: u32) callconv(.c) u32 {
    return @max(sr_max, csi_max);
}

pub export fn srsran_mac_zig_p4_logical_channel_sdu_size(sdu_size: u32, threshold: u32) callconv(.c) u32 {
    if (sdu_size < threshold) return sdu_size;
    return if (sdu_size > 0) sdu_size - 1 else 0;
}

pub export fn srsran_mac_zig_p4_elapsed_gt(current_sl: i32, start_time: i32, period: i32) callconv(.c) u32 {
    return if ((current_sl - start_time) > period) 1 else 0;
}

pub export fn srsran_mac_zig_p4_ue_pending_bytes_or_sr(
    pending_bytes: i32,
    has_pending_sr: c_int,
    srb_grant_bytes: u32,
) callconv(.c) u32 {
    if (pending_bytes > 0) return @intCast(pending_bytes);
    return if (has_pending_sr != 0) srb_grant_bytes else 0;
}

pub export fn srsran_mac_zig_p4_crc_tbs_valid(tbs: i32) callconv(.c) u32 {
    return if (tbs >= 0) 1 else 0;
}

pub export fn srsran_mac_zig_p4_csi_ri_exceeds(ri: u32, nof_dl_ports: u32) callconv(.c) u32 {
    return if (ri > nof_dl_ports) 1 else 0;
}

pub export fn srsran_mac_zig_p4_drx_inactivity_enabled(inactivity_dur: u32) callconv(.c) u32 {
    return if (inactivity_dur != 0) 1 else 0;
}

pub export fn srsran_mac_zig_p4_clamp_f32(value: f32, min_value: f32, max_value: f32) callconv(.c) f32 {
    var v = value;
    if (v < min_value) v = min_value;
    if (v > max_value) v = max_value;
    return v;
}

pub export fn srsran_mac_zig_p4_slot_after(a: u32, b: u32) callconv(.c) u32 {
    return if (a > b) 1 else 0;
}

pub export fn srsran_mac_zig_p4_dl_adjust_nof_prbs(nof_prbs: u32, nof_symbols: u32) callconv(.c) u32 {
    if (nof_prbs == 1 and nof_symbols < 14) return 2;
    return nof_prbs;
}

pub export fn srsran_mac_zig_p4_min_u32(a: u32, b: u32) callconv(.c) u32 {
    return @min(a, b);
}

pub export fn srsran_mac_zig_p4_max_u32(a: u32, b: u32) callconv(.c) u32 {
    return @max(a, b);
}

pub export fn srsran_mac_zig_p4_sat_sub_u32(a: u32, b: u32) callconv(.c) u32 {
    return a - @min(a, b);
}

pub export fn srsran_mac_zig_p4_bearer_key_make(ue_index: u32, lcid: u32, max_ues: u32) callconv(.c) u32 {
    return lcid * max_ues + ue_index;
}

pub export fn srsran_mac_zig_p4_bearer_key_ue_index(key: u32, max_ues: u32) callconv(.c) u32 {
    if (max_ues == 0) return 0;
    return key % max_ues;
}

pub export fn srsran_mac_zig_p4_bearer_key_lcid(key: u32, max_ues: u32) callconv(.c) u32 {
    if (max_ues == 0) return 0;
    return key / max_ues;
}

pub export fn srsran_mac_zig_p4_fallback_dl_alloc_type(
    has_srb0: c_int,
    has_srb1: c_int,
    has_conres: c_int,
) callconv(.c) u32 {
    if (has_srb0 != 0) return 1; // srb0
    if (has_srb1 != 0) return 2; // srb1
    if (has_conres != 0) return 0; // conres_only
    return 4; // error
}

pub export fn srsran_mac_zig_p4_duplicate_slot(last_slot: u32, slot: u32) callconv(.c) u32 {
    return if (last_slot == slot) 1 else 0;
}

pub export fn srsran_mac_zig_p4_scheduler_factory_enabled() callconv(.c) u32 {
    return 1;
}

pub export fn srsran_mac_zig_p4_index_invalid(index: u32, invalid_index: u32) callconv(.c) u32 {
    return if (index == invalid_index) 1 else 0;
}

pub export fn srsran_mac_zig_p4_rr_priority(alloc_count: u32, last_alloc_count: u32) callconv(.c) f64 {
    const diff: u32 = alloc_count -% last_alloc_count;
    return @floatFromInt(diff);
}

pub export fn srsran_mac_zig_p4_policy_select(is_rr: c_int, is_qos: c_int) callconv(.c) u32 {
    if (is_rr != 0) return 0;
    if (is_qos != 0) return 1;
    return 2;
}
