// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M13 P20 DU-high CBS encoder helpers.

pub export fn srsran_ran_zig_ra_cfra_nof_preambles(
    total_nof_ra_preambles: u32,
    nof_cb_preambles_per_ssb: u32,
) callconv(.c) u32 {
    if (total_nof_ra_preambles <= nof_cb_preambles_per_ssb) return 0;
    return total_nof_ra_preambles - nof_cb_preambles_per_ssb;
}

pub export fn srsran_ran_zig_du_clock_rollover_delta(diff: i32, max_slot_diff: i32) callconv(.c) i32 {
    if (diff < -max_slot_diff) return 1;
    if (diff > max_slot_diff) return -1;
    return 0;
}

pub export fn srsran_ran_zig_du_clock_skipped_subframes(diff_slots: i32, slots_per_subframe: u32) callconv(.c) i32 {
    if (slots_per_subframe == 0) return 0;
    return @divTrunc(diff_slots, @as(i32, @intCast(slots_per_subframe)));
}

pub export fn srsran_ran_zig_mac_test_mode_cell_index(
    rnti: u32,
    rnti_start: u32,
    nof_ues: u32,
) callconv(.c) i32 {
    if (nof_ues == 0 or rnti < rnti_start) return -1;
    return @intCast((rnti - rnti_start) / nof_ues);
}

pub export fn srsran_ran_zig_du_pucch_inner_bounds(
    bwp_size: u32,
    start_prb: u32,
    nof_prbs: u32,
    second_hop_present: c_int,
    second_hop_prb: u32,
    out_max_left: ?*u32,
    out_min_right: ?*u32,
) callconv(.c) void {
    const max_left = out_max_left orelse return;
    const min_right = out_min_right orelse return;
    const half = bwp_size / 2;
    const right_start = bwp_size - half;
    var left: u32 = 0;
    var right: u32 = bwp_size;
    if (start_prb +% nof_prbs < half) {
        left = @max(start_prb +% nof_prbs, left);
    }
    if (second_hop_present != 0 and second_hop_prb +% nof_prbs < half) {
        left = @max(second_hop_prb +% nof_prbs, left);
    }
    if (start_prb >= right_start) {
        right = @min(start_prb, right);
    }
    if (second_hop_present != 0 and second_hop_prb >= right_start) {
        right = @min(second_hop_prb, right);
    }
    max_left.* = left;
    min_right.* = right;
}

pub export fn srsran_ran_zig_du_pucch_sr_csi_resources(
    max_pucch_grants_per_slot: u32,
    current_sr_resources: u32,
    current_csi_resources: u32,
    sr_period_msec: f64,
    csi_period_present: c_int,
    csi_period_msec: f64,
    out_sr_resources: ?*u32,
    out_csi_resources: ?*u32,
) callconv(.c) u32 {
    const out_sr = out_sr_resources orelse return 1;
    const out_csi = out_csi_resources orelse return 1;
    if (max_pucch_grants_per_slot == 0) return 1;
    const max_grants: u32 = max_pucch_grants_per_slot - 1;
    if (csi_period_present != 0) {
        const denom = sr_period_msec + csi_period_msec;
        if (denom <= 0) return 1;
        const req_sr_f = @ceil(@as(f64, @floatFromInt(max_grants)) * csi_period_msec / denom);
        const req_csi_f = @ceil(@as(f64, @floatFromInt(max_grants)) * sr_period_msec / denom);
        if (req_sr_f < 0 or req_csi_f < 0 or req_sr_f > 4294967295 or req_csi_f > 4294967295) return 1;
        const req_sr: u32 = @intFromFloat(req_sr_f);
        const req_csi: u32 = @intFromFloat(req_csi_f);
        out_sr.* = @min(req_sr, current_sr_resources);
        out_csi.* = @min(req_csi, current_csi_resources);
    } else {
        out_sr.* = @min(max_grants, current_sr_resources);
        out_csi.* = 0;
    }
    return 0;
}

pub export fn srsran_ran_zig_du_max_pucch_symbols(
    srs_period_present: c_int,
    max_srs_symbols: u32,
) callconv(.c) u32 {
    if (srs_period_present != 0 and max_srs_symbols <= 14) {
        return 14 - max_srs_symbols;
    }
    return 14;
}

pub export fn srsran_ran_zig_du_pusch_td_dup_counts(
    td_alloc_size: u32,
    max_srs_symb: u32,
    symb_per_srs: u32,
    max_allocs: u32,
    out_res_sym_srs_max: ?*u32,
    out_res_sym_per_srs: ?*u32,
) callconv(.c) u32 {
    const first_out = out_res_sym_srs_max orelse return 1;
    const second_out = out_res_sym_per_srs orelse return 1;
    const first: u32 = if (max_allocs > td_alloc_size)
        @min(td_alloc_size, max_allocs - td_alloc_size)
    else
        0;
    const second: u32 = if (first != 0 and max_srs_symb != symb_per_srs)
        @min(td_alloc_size, max_allocs - td_alloc_size - first)
    else
        0;
    first_out.* = first;
    second_out.* = second;
    return 0;
}

pub export fn srsran_ran_zig_metric_entry_missing(entry_exists: c_int) callconv(.c) u32 {
    return if (entry_exists != 0) 0 else 1;
}

pub export fn srsran_ran_zig_test_mode_rnti_in_range(
    rnti: u32,
    rnti_start: u32,
    nof_ues: u32,
) callconv(.c) u32 {
    const end = rnti_start +% nof_ues;
    return if (rnti >= rnti_start and rnti < end) 1 else 0;
}

pub export fn srsran_ran_zig_du_si_segments_uniform(count: u32, lengths_opt: ?[*]const u32) callconv(.c) u32 {
    if (count <= 1) return 1;
    const lengths = lengths_opt orelse return 0;
    const first = lengths[0];
    var i: usize = 1;
    while (i < count) : (i += 1) {
        if (lengths[i] != first) return 0;
    }
    return 1;
}

pub export fn srsran_ran_zig_du_metrics_init_flags(
    metrics_present: c_int,
    f1ap_enabled: c_int,
    mac_or_sched_enabled: c_int,
) callconv(.c) u32 {
    if (metrics_present == 0) return 0;
    var flags: u32 = 0;
    if (f1ap_enabled != 0) flags |= 1;
    if (mac_or_sched_enabled != 0) flags |= 2;
    return flags;
}

pub export fn srsran_ran_zig_rlf_promote_cause(existing_is_mac: c_int, new_is_mac: c_int) callconv(.c) u32 {
    return if (new_is_mac == 0 and existing_is_mac != 0) 1 else 0;
}

pub export fn srsran_ran_zig_rlf_timer_ms(has_srb2_and_drb: c_int, t310_ms: u32, t311_ms: u32) callconv(.c) u32 {
    return if (has_srb2_and_drb != 0) t310_ms +% t311_ms else t310_ms;
}

pub export fn srsran_ran_zig_rlf_cancel_by_crnti(timer_running: c_int, cause_is_mac: c_int) callconv(.c) u32 {
    return if (timer_running != 0 and cause_is_mac != 0) 1 else 0;
}

pub export fn srsran_ran_zig_rlf_release_cause_is_mac(cause_is_mac: c_int) callconv(.c) u32 {
    return if (cause_is_mac != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_ue_index_available(ue_exists: c_int, pending_empty: c_int) callconv(.c) u32 {
    return if (ue_exists == 0 and pending_empty != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_cell_max_ues(
    sr_limit: u32,
    has_csi: c_int,
    csi_limit: u32,
    has_srs: c_int,
    srs_limit: u32,
) callconv(.c) u32 {
    var max_ues = sr_limit;
    if (has_csi != 0) max_ues = @min(max_ues, csi_limit);
    if (has_srs != 0) max_ues = @min(max_ues, srs_limit);
    return max_ues;
}

pub export fn srsran_ran_zig_du_drb_stop_once(stopped: c_int) callconv(.c) u32 {
    return if (stopped != 0) 1 else 0;
}

pub export fn srsran_ran_zig_meas_gap_length(scs_value: u32, dur_value: u32) callconv(.c) u32 {
    return switch (dur_value) {
        0 => if (scs_value != 0) 0 else 1,
        1, 2 => 3,
        3, 4 => if (scs_value != 0) 4 else 5,
        else => 0xffffffff,
    };
}

pub export fn srsran_ran_zig_ue_caps_dl_mcs_table(
    app_table: u32,
    caps_present: c_int,
    qam256_ok: c_int,
    qam64lowse_ok: c_int,
    test_mode_ue: c_int,
) callconv(.c) u32 {
    if (caps_present != 0) {
        if (app_table == 1 and qam256_ok != 0) return 1;
        if (app_table == 2 and qam64lowse_ok != 0) return 2;
    } else if (test_mode_ue != 0) {
        return app_table;
    }
    return 0;
}

pub export fn srsran_ran_zig_ue_caps_ul_mcs_table(
    app_table: u32,
    test_mode_ue: c_int,
    caps_present: c_int,
    band_present: c_int,
    band_qam256_ok: c_int,
    any_band_qam256_ok: c_int,
    qam64lowse_ok: c_int,
) callconv(.c) u32 {
    if (test_mode_ue != 0) return app_table;
    if (caps_present == 0) return 0;
    if (app_table == 1) {
        if (band_present != 0) return if (band_qam256_ok != 0) 1 else 0;
        if (any_band_qam256_ok == 0) return 0;
    } else if (app_table == 2) {
        return if (qam64lowse_ok != 0) 2 else 0;
    }
    return app_table;
}

pub export fn srsran_ran_zig_ue_caps_interleaving(
    app_value: u32,
    caps_present: c_int,
    interleaving_supported: c_int,
    test_mode_ue: c_int,
    non_interleaved_value: u32,
) callconv(.c) u32 {
    if (caps_present != 0) {
        if (interleaving_supported != 0) return app_value;
    } else if (test_mode_ue != 0) {
        return app_value;
    }
    return non_interleaved_value;
}

pub export fn srsran_ran_zig_ue_caps_bounded(
    cfg_value: u32,
    caps_available: c_int,
    caps_value: u32,
    default_value: u32,
) callconv(.c) u32 {
    return @min(cfg_value, if (caps_available != 0) caps_value else default_value);
}

pub export fn srsran_ran_zig_ue_caps_harq_limit(
    cell_max: u32,
    caps_present: c_int,
    band_present: c_int,
    ntn_supported: c_int,
    caps_max: u32,
    default_max: u32,
    test_mode_ue: c_int,
    ntn_band_no_caps: c_int,
) callconv(.c) u32 {
    if (test_mode_ue != 0) return cell_max;
    if (caps_present == 0 and ntn_band_no_caps != 0) return cell_max;
    if (caps_present == 0 or band_present == 0 or ntn_supported == 0) return @min(cell_max, default_max);
    return @min(cell_max, caps_max);
}

pub export fn srsran_ran_zig_ue_caps_dci_field_size(
    cell_dci: u32,
    caps_available: c_int,
    band_dci: u32,
    default_dci: u32,
) callconv(.c) u32 {
    if (caps_available == 0) return default_dci;
    return @max(@min(cell_dci, band_dci), default_dci);
}

pub export fn srsran_ran_zig_ue_caps_ul_harq_mode_b(
    cell_mode_b: c_int,
    test_mode_ue: c_int,
    caps_ntn_supported: c_int,
    caps_mode_b_supported: c_int,
) callconv(.c) u32 {
    if (test_mode_ue != 0) return if (cell_mode_b != 0) 1 else 0;
    if (caps_ntn_supported == 0) return 0;
    return if (cell_mode_b != 0 and caps_mode_b_supported != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_manager_running(running: c_int) callconv(.c) u32 {
    return if (running != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_ue_index_invalid(index: u32, invalid_index: u32) callconv(.c) u32 {
    return if (index == invalid_index) 1 else 0;
}

pub export fn srsran_ran_zig_du_cell_start_failed(start_success: c_int) callconv(.c) u32 {
    return if (start_success == 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_cell_stop_timeout(count: u32, max_checks: u32) callconv(.c) u32 {
    return if (count >= max_checks) 1 else 0;
}

pub export fn srsran_ran_zig_du_param_config_precheck(
    nof_cells: u32,
    missing_pwr_and_rrm: u32,
    single_no_cgi_with_ssb: c_int,
    multi_missing_cgi: u32,
) callconv(.c) u32 {
    if (nof_cells == 0) return 1;
    if (missing_pwr_and_rrm != 0) return 2;
    if (single_no_cgi_with_ssb != 0) return 3;
    if (multi_missing_cgi != 0) return 4;
    return 0;
}

pub export fn srsran_ran_zig_du_setup_retries_exhausted(count: u32, max_retries: u32) callconv(.c) u32 {
    return if (count >= max_retries) 1 else 0;
}

pub export fn srsran_ran_zig_du_setup_can_retry(count: u32, max_retries: u32) callconv(.c) u32 {
    if (max_retries <= 1) return 0;
    return if (count < max_retries - 1) 1 else 0;
}

pub export fn srsran_ran_zig_du_setup_abort(stop_received: c_int) callconv(.c) u32 {
    return if (stop_received != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_ue_reset_cause_present(cause_present: c_int) callconv(.c) u32 {
    return if (cause_present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_ue_reset_needs_all(ue_count: u32) callconv(.c) u32 {
    return if (ue_count == 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_ric_config_precheck(ue_found: c_int, rrm_policy_count: u32) callconv(.c) u32 {
    if (ue_found == 0) return 1;
    if (rrm_policy_count == 0) return 2;
    return 0;
}

pub export fn srsran_ran_zig_du_prb_ratio_limit(ratio_pct: u32, nof_prbs: u32) callconv(.c) u32 {
    const clamped = @min(ratio_pct, 100);
    return (clamped *% nof_prbs) / 100;
}

pub export fn srsran_ran_zig_du_cell_stop_action(cell_active: c_int) callconv(.c) u32 {
    return if (cell_active != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_ue_lookup_missing(ue_found: c_int) callconv(.c) u32 {
    return if (ue_found == 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_ue_creation_outcome_missing(has_outcome: c_int) callconv(.c) u32 {
    return if (has_outcome == 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_ue_rnti_invalid(assigned: u32, invalid_rnti: u32) callconv(.c) u32 {
    return if (assigned == invalid_rnti) 1 else 0;
}

pub export fn srsran_ran_zig_du_ue_release_timeout_wait(timeout_ms: u32) callconv(.c) u32 {
    return if (timeout_ms > 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_ue_config_change_detected(
    drbs_to_setup: u32,
    drbs_to_mod: u32,
    srbs_to_setup: u32,
    drbs_to_rem: u32,
    scells_to_setup: u32,
    scells_to_rem: u32,
    ho_prep_present: c_int,
    full_config_required: c_int,
) callconv(.c) u32 {
    if (drbs_to_setup != 0 or drbs_to_mod != 0 or srbs_to_setup != 0 or drbs_to_rem != 0 or
        scells_to_setup != 0 or scells_to_rem != 0 or ho_prep_present != 0 or full_config_required != 0)
    {
        return 1;
    }
    return 0;
}

fn log2CeilU32(n: u32) u32 {
    if (n <= 1) return 0;
    var v: u32 = 1;
    var bits: u32 = 0;
    while (v < n) : (bits += 1) v <<= 1;
    return bits;
}

pub export fn srsran_ran_zig_du_test_mode_csi_layout(
    nof_ports: u32,
    ri: u32,
    nof_allowed_ri: u32,
    out_ri_bits: ?*u32,
    out_pad: ?*u32,
    out_i11_bits: ?*u32,
    out_i13_bits: ?*u32,
    out_i2_bits: ?*u32,
) callconv(.c) u32 {
    const ri_bits = out_ri_bits orelse return 1;
    const pad = out_pad orelse return 1;
    const i11_bits = out_i11_bits orelse return 1;
    const i13_bits = out_i13_bits orelse return 1;
    const i2_bits = out_i2_bits orelse return 1;
    ri_bits.* = 0;
    pad.* = 0;
    i11_bits.* = 0;
    i13_bits.* = 0;
    i2_bits.* = 0;
    if (nof_ports == 2) {
        ri_bits.* = @min(@as(u32, 1), log2CeilU32(nof_allowed_ri));
        i11_bits.* = 2;
    } else if (nof_ports > 2) {
        ri_bits.* = @min(@as(u32, 2), log2CeilU32(nof_allowed_ri));
        i11_bits.* = 3;
        i13_bits.* = if (ri == 2) 1 else 0;
        i2_bits.* = if (ri == 1) 2 else 1;
        if (i2_bits.* + i11_bits.* + i13_bits.* < 5) {
            pad.* = 1;
        }
    }
    return 0;
}

pub export fn srsran_ran_zig_du_test_mode_auto_ack_enabled(has_delay: c_int) callconv(.c) u32 {
    return if (has_delay != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_test_mode_history_present(entry_present: c_int) callconv(.c) u32 {
    return if (entry_present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_high_stop_skip(was_running: c_int) callconv(.c) u32 {
    return if (was_running == 0) 1 else 0;
}

pub export fn srsran_ran_zig_executor_needs_decoration(
    is_sync: c_int,
    tracing_enabled: c_int,
    has_metrics_registry: c_int,
    has_throttle: c_int,
) callconv(.c) u32 {
    if (is_sync != 0 or tracing_enabled != 0 or has_metrics_registry != 0 or has_throttle != 0) return 1;
    return 0;
}

pub export fn srsran_ran_zig_executor_should_decorate_strands(
    trace_enabled: c_int,
    has_metrics_registry: c_int,
) callconv(.c) u32 {
    return if (trace_enabled != 0 or has_metrics_registry != 0) 1 else 0;
}

pub export fn srsran_ran_zig_e2_agent_present(present: c_int) callconv(.c) u32 {
    return if (present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_metrics_notifier_use_external(external_present: c_int) callconv(.c) u32 {
    return if (external_present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_metrics_collector_present(present: c_int) callconv(.c) u32 {
    return if (present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_duplex_is_fdd(is_fdd: c_int) callconv(.c) u32 {
    return if (is_fdd != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_rlc_metrics_missing(present: c_int) callconv(.c) u32 {
    return if (present == 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_si_config_present(has_si_config: c_int) callconv(.c) u32 {
    return if (has_si_config != 0) 1 else 0;
}

pub export fn srsran_ran_zig_du_pucch_cfg_present(ul_present: c_int, pucch_present: c_int) callconv(.c) u32 {
    return if (ul_present != 0 and pucch_present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_ptr_missing(present: c_int) callconv(.c) u32 {
    return if (present == 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_ptr_present(present: c_int) callconv(.c) u32 {
    return if (present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_remaining_nonzero(count: u32) callconv(.c) u32 {
    return if (count != 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_decrement_zero(count: u32) callconv(.c) u32 {
    return if (count == 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_ho_timeout_ms(t301_ms: u32, t304_ms: u32, t311_ms: u32) callconv(.c) u32 {
    return t301_ms +% t304_ms +% t311_ms;
}

pub export fn srsran_ran_zig_cu_cp_ho_target_timeout_ms(t304_ms: u32) callconv(.c) u32 {
    return t304_ms +% 1000;
}

pub export fn srsran_ran_zig_cu_cp_ho_release_timer_ms(ho_timeout_ms: u32) callconv(.c) u32 {
    return ho_timeout_ms +% 1000;
}

pub export fn srsran_ran_zig_cu_cp_unpack_failed(unpack_succeeded: c_int) callconv(.c) u32 {
    return if (unpack_succeeded == 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_security_context_ready(initialized: c_int) callconv(.c) u32 {
    return if (initialized != 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_cu_up_index_valid(index: u32, invalid_index: u32) callconv(.c) u32 {
    return if (index != invalid_index) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_map_entry_missing(entry_exists: c_int) callconv(.c) u32 {
    return if (entry_exists == 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_flag_false(flag: c_int) callconv(.c) u32 {
    return if (flag == 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_flag_true(flag: c_int) callconv(.c) u32 {
    return if (flag != 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_invalid_index(index: u32, invalid_index: u32) callconv(.c) u32 {
    return if (index == invalid_index) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_optional_present(present: c_int) callconv(.c) u32 {
    return if (present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_optional_id_valid(present: c_int, id: u64, invalid_id: u64) callconv(.c) u32 {
    return if (present != 0 and id != invalid_id) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_conn_accept(stopped: c_int, count: u32, max_count: u32) callconv(.c) u32 {
    if (stopped != 0) return 1;
    if (count >= max_count) return 2;
    return 0;
}

pub export fn srsran_ran_zig_cu_cp_conn_close_needed(stopped: c_int, empty_count: u32) callconv(.c) u32 {
    return if (stopped != 0 and empty_count == 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_metrics_enabled(notifier_present: c_int, period_nonzero: c_int) callconv(.c) u32 {
    return if (notifier_present != 0 and period_nonzero != 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_metrics_registry_present(present: c_int) callconv(.c) u32 {
    return if (present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_list_empty(count: u32) callconv(.c) u32 {
    return if (count == 0) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_cu_up_selection_better(
    nof_ues: u32,
    current_min: u32,
    has_selected: c_int,
) callconv(.c) u32 {
    return if (has_selected == 0 or nof_ues < current_min) 1 else 0;
}

pub export fn srsran_ran_zig_cu_cp_mobility_ho_precheck(
    ue_found: c_int,
    reconfig_disabled: c_int,
    neighbor_invalid: c_int,
    target_du_invalid: c_int,
) callconv(.c) u32 {
    if (ue_found == 0) return 1;
    if (reconfig_disabled != 0) return 2;
    if (neighbor_invalid != 0) return 3;
    if (target_du_invalid != 0) return 4;
    return 0;
}

pub export fn srsran_ran_zig_cu_cp_security_select_ok(selected: c_int) callconv(.c) u32 {
    return if (selected != 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_flag_true(flag: c_int) callconv(.c) u32 {
    return if (flag != 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_flag_false(flag: c_int) callconv(.c) u32 {
    return if (flag == 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_ptr_missing(present: c_int) callconv(.c) u32 {
    return if (present == 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_map_entry_missing(entry_exists: c_int) callconv(.c) u32 {
    return if (entry_exists == 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_container_empty(size: u32) callconv(.c) u32 {
    return if (size == 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_container_nonempty(size: u32) callconv(.c) u32 {
    return if (size != 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_with_ue_context(with_ue_context: c_int) callconv(.c) u32 {
    return if (with_ue_context != 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_debug_enabled(enabled: c_int) callconv(.c) u32 {
    return if (enabled != 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_srb_missing(present: c_int) callconv(.c) u32 {
    return if (present == 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_cell_count_valid(count: u32, max_count: u32) callconv(.c) u32 {
    return if (count != 0 and count <= max_count) 1 else 0;
}

pub export fn srsran_ran_zig_proto_gnb_ue_id_is_gnb(is_gnb_ue_id: c_int) callconv(.c) u32 {
    return if (is_gnb_ue_id != 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_octet_length_valid(length: u32, expected: u32) callconv(.c) u32 {
    return if (length == expected) 1 else 0;
}

pub export fn srsran_ran_zig_proto_ran_function_usable(present: c_int, definition_size: u32) callconv(.c) u32 {
    return if (present != 0 and definition_size != 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_ptr_present(present: c_int) callconv(.c) u32 {
    return if (present != 0) 1 else 0;
}

pub export fn srsran_ran_zig_proto_srb0_check(is_srb0: c_int) callconv(.c) u32 {
    return if (is_srb0 != 0) 1 else 0;
}

pub export fn srsran_ran_zig_mac_metrics_report_offset(last_sl_count: u64, period_slots: u32) callconv(.c) u32 {
    if (period_slots == 0) return 0;
    const period: u64 = period_slots;
    const slot_mod: u64 = last_sl_count % period;
    return @intCast(period - slot_mod);
}

pub export fn srsran_ran_zig_ru_ofh_half_slot_symbol(nof_symbols_per_slot: u32) callconv(.c) u32 {
    if (nof_symbols_per_slot < 2) return 0;
    return nof_symbols_per_slot / 2 - 1;
}

pub export fn srsran_ran_zig_ru_ofh_full_slot_symbol(nof_symbols_per_slot: u32) callconv(.c) u32 {
    if (nof_symbols_per_slot == 0) return 0;
    return nof_symbols_per_slot - 1;
}

pub export fn srsran_ran_zig_ru_ofh_slot_offset_ns(
    nof_slot_offset_du_ru: u32,
    nof_slots_per_subframe: u32,
) callconv(.c) u64 {
    if (nof_slots_per_subframe == 0) return 0;
    return (@as(u64, nof_slot_offset_du_ru) * 1000000) / @as(u64, nof_slots_per_subframe);
}

pub export fn srsran_ran_zig_ru_ofh_symbol_boundary_kind(
    symbol_index: u32,
    half_slot_symbol: u32,
    full_slot_symbol: u32,
) callconv(.c) u32 {
    var kind: u32 = 0;
    if (symbol_index == half_slot_symbol) kind |= 1;
    if (symbol_index == full_slot_symbol) kind |= 2;
    if (symbol_index == 0) kind |= 4;
    return kind;
}

const Gsm7Char = struct { code: u8, ext: bool };

fn gsm7Lookup(ascii: u8) ?Gsm7Char {
    return switch (ascii) {
        '@' => .{ .code = 0x00, .ext = false },
        '$' => .{ .code = 0x02, .ext = false },
        '\n' => .{ .code = 0x0a, .ext = false },
        '_' => .{ .code = 0x11, .ext = false },
        ' '...'#' => .{ .code = ascii, .ext = false },
        '%' => .{ .code = 0x25, .ext = false },
        '&' => .{ .code = 0x26, .ext = false },
        '\'' => .{ .code = 0x27, .ext = false },
        '('...'?' => .{ .code = ascii, .ext = false },
        'A'...'Z' => .{ .code = ascii, .ext = false },
        'a'...'z' => .{ .code = ascii, .ext = false },
        '^' => .{ .code = 0x14, .ext = true },
        '{' => .{ .code = 0x28, .ext = true },
        '}' => .{ .code = 0x29, .ext = true },
        '\\' => .{ .code = 0x2f, .ext = true },
        '[' => .{ .code = 0x3c, .ext = true },
        '~' => .{ .code = 0x3d, .ext = true },
        ']' => .{ .code = 0x3e, .ext = true },
        '|' => .{ .code = 0x40, .ext = true },
        else => null,
    };
}

pub export fn srsran_ran_zig_cbs_select_encoding(data_coding_scheme: u32) callconv(.c) i32 {
    const group: u32 = (data_coding_scheme >> 4) & 0xf;
    const bits: u32 = data_coding_scheme & 0xf;
    switch (group) {
        0x0 => return 0,
        0x4, 0x5 => {
            const coding_bits = (bits >> 2) & 0x3;
            if (coding_bits == 0) return 0;
            if (coding_bits == 2) return 1;
            return 2;
        },
        0xf => {
            if (((bits >> 2) & 1) == 0) return 0;
            return 2;
        },
        else => return 2,
    }
}

pub export fn srsran_ran_zig_cbs_nof_gsm7_chars(data: ?[*]const u8, data_len: u32) callconv(.c) i32 {
    if (data == null and data_len != 0) return -1;
    const p = data orelse return 0;
    var count: u32 = 0;
    var i: u32 = 0;
    while (i < data_len) : (i += 1) {
        if (gsm7Lookup(p[i])) |c| {
            count += if (c.ext) 2 else 1;
        } else {
            count += 1;
        }
    }
    return @intCast(count);
}

pub export fn srsran_ran_zig_cbs_gsm7_encode(
    out: ?[*]u8,
    out_len: u32,
    data: ?[*]const u8,
    data_len: u32,
) callconv(.c) i32 {
    if (out == null or (data == null and data_len != 0)) return -1;
    const dst = out.?;
    const src = data orelse return 0;
    var bit_count: u32 = 0;
    var bit_queue: u32 = 0;
    var out_pos: u32 = 0;
    var i: u32 = 0;
    while (i < data_len) : (i += 1) {
        const c = gsm7Lookup(src[i]) orelse return -1;
        if (c.ext) {
            bit_queue |= @as(u32, 0x1b) << @intCast(bit_count);
            bit_count += 7;
        }
        bit_queue |= @as(u32, c.code & 0x7f) << @intCast(bit_count);
        bit_count += 7;
        while (bit_count >= 8) {
            if (out_pos >= out_len) return -2;
            dst[out_pos] = @truncate(bit_queue);
            out_pos += 1;
            bit_count -= 8;
            bit_queue >>= 8;
        }
    }
    if (bit_count == 1) {
        bit_queue |= @as(u32, 0x0d) << 1;
    }
    if (bit_count > 0) {
        if (out_pos >= out_len) return -2;
        dst[out_pos] = @truncate(bit_queue);
        out_pos += 1;
    }
    return @intCast(out_pos);
}

pub export fn srsran_ran_zig_cbs_ucs2_encode(
    out: ?[*]u8,
    out_len: u32,
    data: ?[*]const u8,
    data_len: u32,
) callconv(.c) i32 {
    if (out == null or (data == null and data_len != 0)) return -1;
    const dst = out.?;
    const src = data orelse return 0;
    var i: u32 = 0;
    var out_pos: u32 = 0;
    while (i < data_len) {
        const lead = src[i];
        var symbol: u32 = 0;
        var nof_bytes: u32 = 0;
        if (lead <= 0x7f) {
            symbol = lead;
            nof_bytes = 1;
        } else if ((lead & 0xe0) == 0xc0) {
            symbol = lead & 0x1f;
            nof_bytes = 2;
        } else if ((lead & 0xf0) == 0xe0) {
            symbol = lead & 0x0f;
            nof_bytes = 3;
        } else {
            return -1;
        }
        if (data_len - i < nof_bytes) return -1;
        var j: u32 = 1;
        while (j < nof_bytes) : (j += 1) {
            symbol = (symbol << 6) | (@as(u32, src[i + j]) & 0x3f);
        }
        if (symbol > 0xffff) return -1;
        if (out_len - out_pos < 2) return -2;
        dst[out_pos] = @intCast((symbol >> 8) & 0xff);
        dst[out_pos + 1] = @intCast(symbol & 0xff);
        out_pos += 2;
        i += nof_bytes;
    }
    return @intCast(out_pos);
}
