// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");
const mac = @import("mac");

test "M8 scheduler support helpers" {
    try std.testing.expectEqual(@as(u32, 0xffffffff), mac.srsran_mac_zig_cqi_to_mcs(0, 0));
    try std.testing.expectEqual(@as(u32, 0xffffffff), mac.srsran_mac_zig_cqi_to_mcs(16, 0));
    try std.testing.expectEqual(@as(u32, 0xffffffff), mac.srsran_mac_zig_cqi_to_mcs(1, 3));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_cqi_to_mcs(1, 0));
    try std.testing.expectEqual(@as(u32, 28), mac.srsran_mac_zig_cqi_to_mcs(15, 0));
    try std.testing.expectEqual(@as(u32, 27), mac.srsran_mac_zig_cqi_to_mcs(15, 1));
    try std.testing.expectEqual(@as(u32, 28), mac.srsran_mac_zig_cqi_to_mcs(15, 2));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_cqi_to_mcs(3, 0));

    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_snr_to_mcs_ul(-20.0, 0, 0));
    try std.testing.expectEqual(@as(u32, 28), mac.srsran_mac_zig_snr_to_mcs_ul(40.0, 0, 0));
    try std.testing.expectEqual(@as(u32, 4), mac.srsran_mac_zig_snr_to_mcs_ul(0.0133, 0, 0));
    try std.testing.expectEqual(@as(u32, 13), mac.srsran_mac_zig_snr_to_mcs_ul(7.8, 0, 0));
    try std.testing.expectEqual(@as(u32, 27), mac.srsran_mac_zig_snr_to_mcs_ul(40.0, 0, 1));
    try std.testing.expectEqual(@as(u32, 27), mac.srsran_mac_zig_snr_to_mcs_ul(40.0, 1, 0));
    try std.testing.expectEqual(@as(u32, 28), mac.srsran_mac_zig_snr_to_mcs_ul(40.0, 2, 0));

    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_sr_diff_mod_zero(128, 64));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_sr_diff_mod_zero(129, 64));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_sr_diff_mod_zero(0, 0));
}

test "M8 MAC BSR and PHR helpers" {
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_bsr_buffer_size(0, 0));
    try std.testing.expectEqual(@as(u32, 10), mac.srsran_mac_zig_bsr_buffer_size(1, 0));
    try std.testing.expectEqual(@as(u32, 150000), mac.srsran_mac_zig_bsr_buffer_size(30, 0));
    try std.testing.expectEqual(@as(u32, 700000), mac.srsran_mac_zig_bsr_buffer_size(31, 0));
    try std.testing.expectEqual(@as(u32, 700000), mac.srsran_mac_zig_bsr_buffer_size(31, 2));
    try std.testing.expectEqual(@as(u32, 10), mac.srsran_mac_zig_bsr_buffer_size(1, 1));
    try std.testing.expectEqual(@as(u32, 11), mac.srsran_mac_zig_bsr_buffer_size(2, 1));
    try std.testing.expectEqual(@as(u32, 81338368), mac.srsran_mac_zig_bsr_buffer_size(253, 3));
    try std.testing.expectEqual(@as(u32, 81888368), mac.srsran_mac_zig_bsr_buffer_size(254, 3));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_bsr_buffer_size(5, 9));

    try std.testing.expectEqual(@as(u32, 5), mac.srsran_mac_zig_sbsr_lcg_id(0xbf));
    try std.testing.expectEqual(@as(u32, 31), mac.srsran_mac_zig_sbsr_buffer_size(0xbf));

    var lo: i32 = 0;
    var hi: i32 = 0;
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ph_to_db_range(0, &lo, &hi));
    try std.testing.expectEqual(@as(i32, -32), lo);
    try std.testing.expectEqual(@as(i32, -32), hi);
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ph_to_db_range(1, &lo, &hi));
    try std.testing.expectEqual(@as(i32, -32), lo);
    try std.testing.expectEqual(@as(i32, -31), hi);
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ph_to_db_range(54, &lo, &hi));
    try std.testing.expectEqual(@as(i32, 21), lo);
    try std.testing.expectEqual(@as(i32, 22), hi);
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ph_to_db_range(55, &lo, &hi));
    try std.testing.expectEqual(@as(i32, 22), lo);
    try std.testing.expectEqual(@as(i32, 24), hi);
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ph_to_db_range(63, &lo, &hi));
    try std.testing.expectEqual(@as(i32, 38), lo);
    try std.testing.expectEqual(@as(i32, 38), hi);
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_ph_to_db_range(1, null, &hi));

    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p_cmax_to_dbm_range(0, &lo, &hi));
    try std.testing.expectEqual(@as(i32, -29), lo);
    try std.testing.expectEqual(@as(i32, -29), hi);
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p_cmax_to_dbm_range(1, &lo, &hi));
    try std.testing.expectEqual(@as(i32, -29), lo);
    try std.testing.expectEqual(@as(i32, -28), hi);
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p_cmax_to_dbm_range(63, &lo, &hi));
    try std.testing.expectEqual(@as(i32, 33), lo);
    try std.testing.expectEqual(@as(i32, 33), hi);
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p_cmax_to_dbm_range(1, &lo, null));
}

test "M8 MAC DL HARQ buffer length helper" {
    try std.testing.expectEqual(@as(u32, 8112), mac.srsran_mac_zig_harq_max_pdu_len(52, 1));
    try std.testing.expectEqual(@as(u32, 16224), mac.srsran_mac_zig_harq_max_pdu_len(52, 2));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_harq_max_pdu_len(52, 0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_harq_max_pdu_len(52, 5));
}

test "M8 scheduler TA/DRX/RNTI/RBG helpers" {
    try std.testing.expectEqual(@as(i64, 42), mac.srsran_mac_zig_ta_avg_n_ta_diff(&[_]i64{42}, 1));
    try std.testing.expectEqual(@as(i64, 15), mac.srsran_mac_zig_ta_avg_n_ta_diff(&[_]i64{ 10, 20 }, 2));
    try std.testing.expectEqual(@as(i64, 0), mac.srsran_mac_zig_ta_avg_n_ta_diff(null, 1));
    const samples = [_]i64{ 3072, 4096, 12288, 3072, 2048 };
    try std.testing.expectEqual(@as(i64, 3072), mac.srsran_mac_zig_ta_avg_n_ta_diff(&samples, samples.len));
    try std.testing.expectEqual(@as(u32, 33), mac.srsran_mac_zig_ta_new_command(2048, 1, 0.0));
    try std.testing.expectEqual(@as(u32, 31), mac.srsran_mac_zig_ta_new_command(0, 1, 0.0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ta_threshold_reached(33, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_ta_threshold_reached(31, 1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ta_threshold_reached(0, 31));

    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_drx_in_on_duration(5, 0, 10, 20));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_drx_in_on_duration(19, 0, 10, 20));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_drx_in_on_duration(1, 15, 22, 20));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_rnti_candidate(0, 10, 1));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_rnti_candidate(11, 10, 1));

    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_nominal_rbg_size(36, 1));
    try std.testing.expectEqual(@as(u32, 4), mac.srsran_mac_zig_nominal_rbg_size(36, 0));
    try std.testing.expectEqual(@as(u32, 8), mac.srsran_mac_zig_nominal_rbg_size(72, 0));
    try std.testing.expectEqual(@as(u32, 16), mac.srsran_mac_zig_nominal_rbg_size(144, 0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_nominal_rbg_size(0, 1));
    try std.testing.expectEqual(@as(u32, 7), mac.srsran_mac_zig_nof_rbgs(3, 27, 4));
    try std.testing.expectEqual(@as(u32, 4), mac.srsran_mac_zig_rbg_size(0, 10, 4, 0));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_rbg_size(0, 10, 4, 2));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_rbg_size(0, 10, 4, 3));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_prb_to_rbg_idx(0, 4, 4));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_prb_to_rbg_idx(4, 4, 4));

    try std.testing.expectEqual(@as(u32, 4), mac.srsran_mac_zig_find_free_drb_lcid(null, 0));
    try std.testing.expectEqual(@as(u32, 6), mac.srsran_mac_zig_find_free_drb_lcid(&[_]u16{ 4, 5, 7 }, 3));
    try std.testing.expectEqual(@as(u32, 0xffffffff), mac.srsran_mac_zig_find_free_drb_lcid(&[_]u16{ 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32 }, 29));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_drx_long_cycle_enable(1, 1, 60));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_drx_long_cycle_enable(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 10), mac.srsran_mac_zig_srs_start_symbol(2, 1, 4, 0, 0));
    try std.testing.expectEqual(@as(u32, 12), mac.srsran_mac_zig_srs_start_symbol(2, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 8), mac.srsran_mac_zig_srs_start_symbol(2, 1, 8, 1, 7));
}

test "M8 MAC timing, RACH and UCI helpers" {
    const packed_time = mac.srsran_mac_zig_pack_sfn_time(10, 3, 12345);
    try std.testing.expectEqual(@as(u64, ((@as(u64, 10) << 4) | 3) << 50 | 12345), packed_time);
    try std.testing.expectEqual(@as(u32, (10 << 4) | 3), mac.srsran_mac_zig_unpack_sfn_sf(packed_time));
    const period: u64 = @as(u64, 1) << 50;
    const packed_now = mac.srsran_mac_zig_pack_sfn_time(1, 0, 100);
    try std.testing.expectEqual(period * 3 + 100, mac.srsran_mac_zig_load_time_ns(packed_now, period * 3 + 100));
    const packed_wrap = mac.srsran_mac_zig_pack_sfn_time(1, 0, period - 10);
    try std.testing.expectEqual(period * 3 - 10, mac.srsran_mac_zig_load_time_ns(packed_wrap, period * 3 + 20));

    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_rach_is_cfra(5, 20, 4));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_rach_is_cfra(3, 20, 4));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_rach_is_cfra(4, 20, 4));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_rach_is_cfra(24, 20, 4));

    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_harq_report_status(0, 1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_harq_report_status(1, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_harq_report_status(1, 0));

    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_drb_setup_precheck(1, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_drb_setup_precheck(0, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_drb_setup_precheck(1, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), mac.srsran_mac_zig_drb_setup_precheck(1, 1, 1, 0));
    try std.testing.expectEqual(@as(u32, 4), mac.srsran_mac_zig_drb_setup_precheck(1, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_drb_mod_precheck(0, 0));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_drb_mod_precheck(1, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_drb_mod_precheck(1, 0));

    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_coreset0_validation(0, 0, 14, 9));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_coreset0_validation(0, 0, 15, 9));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_coreset0_validation(0, 0, 14, 10));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_coreset0_validation(1, 1, 16, 0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_coreset0_validation(1, 0, 99, 99));
}

test "M8 scheduler policy and PUCCH grant helpers" {
    try std.testing.expectEqual(@as(f64, 0), mac.srsran_mac_zig_pf_metric(0, 100, 1));
    try std.testing.expectEqual(@as(f64, 1.0e12), mac.srsran_mac_zig_pf_metric(10, 0, 1));
    try std.testing.expectEqual(@as(f64, 0.01), mac.srsran_mac_zig_pf_metric(10, 1000, 1));
    try std.testing.expectEqual(@as(f64, 0.01), mac.srsran_mac_zig_pf_metric(10, 100, 10));
    try std.testing.expectEqual(@as(f64, 0.1), mac.srsran_mac_zig_pf_metric(1, 100, 0.5));

    try std.testing.expectEqual(@as(f64, 24), mac.srsran_mac_zig_combine_qos_metrics(0.5, 2, 3, 4, 1));
    try std.testing.expectEqual(@as(f64, 12), mac.srsran_mac_zig_combine_qos_metrics(0.5, 2, 3, 4, 0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_clamp_slot_elapsed(0, 50));
    try std.testing.expectEqual(@as(u32, 5), mac.srsran_mac_zig_clamp_slot_elapsed(1, 5));
    try std.testing.expectEqual(@as(u32, 20), mac.srsran_mac_zig_clamp_slot_elapsed(1, 50));

    const counts = [_]u32{ 0, 2, 3, 0 };
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_csi_offset_exceeds_grant_cnt(1, 3, 4, 1, &counts, counts.len));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_csi_offset_exceeds_grant_cnt(0, 3, 4, 4, &counts, counts.len));
    const counts8 = [_]u32{ 0, 2, 3, 0, 0, 0, 0, 0 };
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_csi_offset_exceeds_grant_cnt(1, 4, 8, 2, &counts8, counts8.len));
    const counts_sat = [_]u32{ 0, 4, 0, 0, 0, 0, 0, 0 };
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_csi_offset_exceeds_grant_cnt(1, 4, 8, 2, &counts_sat, counts_sat.len));
}

test "M11 scheduler PUSCH/PDSCH DMRS TypeA symbol masks" {
    try std.testing.expectEqual(@as(u32, (1 << 2) | (1 << 7)), mac.srsran_mac_zig_pusch_dmrs_type_a_single_mask(2, 1, 8));
    try std.testing.expectEqual(@as(u32, (1 << 3) | (1 << 6) | (1 << 9)), mac.srsran_mac_zig_pusch_dmrs_type_a_single_mask(3, 2, 10));
    try std.testing.expectEqual(@as(u32, (1 << 2) | (1 << 5) | (1 << 8) | (1 << 11)), mac.srsran_mac_zig_pusch_dmrs_type_a_single_mask(2, 3, 13));
    try std.testing.expectEqual(@as(u32, 1 << 2), mac.srsran_mac_zig_pusch_dmrs_type_a_single_mask(2, 3, 7));

    try std.testing.expectEqual(@as(u32, (1 << 2) | (1 << 11)), mac.srsran_mac_zig_pdsch_dmrs_type_a_single_mask(2, 1, 13, 0, 0));
    try std.testing.expectEqual(@as(u32, (1 << 3) | (1 << 12)), mac.srsran_mac_zig_pdsch_dmrs_type_a_single_mask(3, 1, 13, 1, 1));
    try std.testing.expectEqual(@as(u32, (1 << 3) | (1 << 11)), mac.srsran_mac_zig_pdsch_dmrs_type_a_single_mask(3, 1, 13, 1, 0));
    try std.testing.expectEqual(@as(u32, (1 << 2) | (1 << 6) | (1 << 9)), mac.srsran_mac_zig_pdsch_dmrs_type_a_single_mask(2, 2, 12, 0, 0));
    try std.testing.expectEqual(@as(u32, (1 << 2) | (1 << 5) | (1 << 8) | (1 << 11)), mac.srsran_mac_zig_pdsch_dmrs_type_a_single_mask(2, 3, 14, 0, 0));
}

test "M11 scheduler PRBS/TBS calculation" {
    var out: mac.PrbsTbs = undefined;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_get_nof_prbs(39, 12, 36, 0, 2, 379.0, 1, 0, 273, &out));
    try std.testing.expectEqual(@as(u32, 4), out.nof_prbs);
    try std.testing.expectEqual(@as(u32, 40), out.tbs_bytes);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_get_nof_prbs(2, 13, 36, 0, 8, 948.0, 4, 0, 273, &out));
    try std.testing.expectEqual(@as(u32, 1), out.nof_prbs);
    try std.testing.expectEqual(@as(u32, 453), out.tbs_bytes);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_get_nof_prbs(478, 12, 36, 0, 2, 379.0, 1, 0, 273, &out));
    try std.testing.expectEqual(@as(u32, 48), out.nof_prbs);
    try std.testing.expectEqual(@as(u32, 480), out.tbs_bytes);
    const est39 = mac.srsran_mac_zig_estimate_required_nof_prbs(39, 12, 36, 0, 2, 379.0, 1, 0, 273);
    try std.testing.expect(est39 > 0 and est39 <= out.nof_prbs);
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_estimate_required_nof_prbs(39, 12, 36, 0, 2, 379.0, 1, 0, 276));
    try std.testing.expectEqual(@as(c_int, 1), mac.srsran_mac_zig_get_nof_prbs(39, 12, 36, 0, 2, 379.0, 1, 0, 273, null));
}

test "M11 scheduler PUCCH default resource helpers" {
    try std.testing.expectEqual(@as(u32, 3), mac.srsran_mac_zig_pucch_default_resource_index(36, 48, 1));
    var first: u32 = 0;
    var second: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pucch_default_prb_index(0, 0, 2, 52, &first, &second));
    try std.testing.expectEqual(@as(u32, 0), first);
    try std.testing.expectEqual(@as(u32, 51), second);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pucch_default_prb_index(9, 2, 4, 52, &first, &second));
    try std.testing.expectEqual(@as(u32, 49), first);
    try std.testing.expectEqual(@as(u32, 2), second);
    var cs: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pucch_default_cyclic_shift(5, 4, &cs));
    try std.testing.expectEqual(@as(u32, 1), cs);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pucch_default_cyclic_shift(10, 4, &cs));
    try std.testing.expectEqual(@as(u32, 2), cs);
    var res: mac.PucchDefaultResourceZig = undefined;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pucch_default_resource_get(0, 52, &res));
    try std.testing.expectEqual(@as(u32, 0), res.format);
    try std.testing.expectEqual(@as(u32, 12), res.first_symbol_index);
    try std.testing.expectEqual(@as(u32, 2), res.nof_symbols);
    try std.testing.expectEqual(@as(u32, 0), res.rb_bwp_offset);
    try std.testing.expectEqual(@as(u32, 2), res.nof_cs);
    try std.testing.expectEqual(@as(u8, 0), res.cs_indexes[0]);
    try std.testing.expectEqual(@as(u8, 3), res.cs_indexes[1]);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pucch_default_resource_get(15, 52, &res));
    try std.testing.expectEqual(@as(u32, 1), res.format);
    try std.testing.expectEqual(@as(u32, 13), res.rb_bwp_offset);
    try std.testing.expectEqual(@as(u32, 4), res.nof_cs);
    try std.testing.expectEqual(@as(c_int, 2), mac.srsran_mac_zig_pucch_default_resource_get(16, 52, &res));
}

test "M11 scheduler CSI slot helpers" {
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_is_csi_reporting_slot(12, 2, 10, 10240));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_is_csi_reporting_slot(13, 2, 10, 10240));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_is_csi_reporting_slot(2, 2, 10, 10240));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_is_csi_reporting_slot(0, 2, 10, 10240));

    const zp_offsets = [_]u32{ 2, 5 };
    const zp_periods = [_]u32{ 10, 20 };
    const nzp_offsets = [_]u32{0};
    const nzp_periods = [_]u32{10};
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_is_csi_rs_slot(0, 1, 1, 12, 10240, &zp_offsets, &zp_periods, 2, &nzp_offsets, &nzp_periods, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_is_csi_rs_slot(1, 1, 0, 12, 10240, &zp_offsets, &zp_periods, 2, null, null, 0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_is_csi_rs_slot(1, 1, 1, 12, 10240, &zp_offsets, &zp_periods, 2, &nzp_offsets, &nzp_periods, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_is_csi_rs_slot(1, 0, 1, 13, 10240, null, null, 0, &nzp_offsets, &nzp_periods, 1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_is_csi_rs_slot(1, 0, 1, 20, 10240, null, null, 0, &nzp_offsets, &nzp_periods, 1));
}

test "M11 scheduler PDCCH aggregation level mapping" {
    const candidates = [_]u8{ 4, 0, 0, 0, 0 };
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_map_cqi_to_aggregation_level(6.0, 0, &candidates, candidates.len, 115));
    const candidates2 = [_]u8{ 0, 4, 2, 0, 0 };
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_map_cqi_to_aggregation_level(4.0, 0, &candidates2, candidates2.len, 115));
    const candidates_all = [_]u8{ 1, 1, 1, 1, 1 };
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_map_cqi_to_aggregation_level(15.0, 0, &candidates_all, candidates_all.len, 41));
    const candidates_hi = [_]u8{ 0, 0, 1, 1, 1 };
    try std.testing.expectEqual(@as(u32, 3), mac.srsran_mac_zig_map_cqi_to_aggregation_level(2.0, 0, &candidates_hi, candidates_hi.len, 41));
    try std.testing.expectEqual(@as(u32, 0xffffffff), mac.srsran_mac_zig_map_cqi_to_aggregation_level(4.0, 3, &candidates, candidates.len, 41));
}

test "M11 scheduler PDSCH default time allocation A" {
    var out: mac.PdschTdAllocZig = undefined;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pdsch_default_time_allocation_A_get(0, 0, 2, &out));
    try std.testing.expectEqual(@as(u32, 0), out.k0);
    try std.testing.expectEqual(@as(u32, 0), out.map_type);
    try std.testing.expectEqual(@as(u32, 2), out.start);
    try std.testing.expectEqual(@as(u32, 12), out.length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pdsch_default_time_allocation_A_get(0, 0, 3, &out));
    try std.testing.expectEqual(@as(u32, 3), out.start);
    try std.testing.expectEqual(@as(u32, 11), out.length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pdsch_default_time_allocation_A_get(0, 5, 3, &out));
    try std.testing.expectEqual(@as(u32, 10), out.start);
    try std.testing.expectEqual(@as(u32, 1), out.map_type);
    try std.testing.expectEqual(@as(u32, 4), out.length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pdsch_default_time_allocation_A_get(1, 5, 3, &out));
    try std.testing.expectEqual(@as(u32, 8), out.start);
    try std.testing.expectEqual(@as(u32, 2), out.length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pdsch_default_time_allocation_A_get(1, 10, 2, &out));
    try std.testing.expectEqual(@as(u32, 10), out.start);
    try std.testing.expectEqual(@as(u32, 2), out.length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pdsch_default_time_allocation_A_get(0, 16, 2, &out));
    try std.testing.expectEqual(@as(u32, 0), out.length);
    var table: [16]mac.PdschTdAllocZig = undefined;
    try std.testing.expectEqual(@as(c_int, 16), mac.srsran_mac_zig_pdsch_default_time_allocation_A_table_get(0, 2, &table, table.len));
    try std.testing.expectEqual(@as(u32, 12), table[0].length);
}

test "M11 scheduler PUSCH default time allocation A" {
    var out: mac.PuschTdAllocZig = undefined;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pusch_default_time_allocation_A_get(0, 0, 0, &out));
    try std.testing.expectEqual(@as(u32, 1), out.k2);
    try std.testing.expectEqual(@as(u32, 0), out.start);
    try std.testing.expectEqual(@as(u32, 14), out.length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pusch_default_time_allocation_A_get(0, 10, 2, &out));
    try std.testing.expectEqual(@as(u32, 4), out.k2);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pusch_default_time_allocation_A_get(1, 10, 3, &out));
    try std.testing.expectEqual(@as(u32, 5), out.k2);
    try std.testing.expectEqual(@as(u32, 0), out.start);
    try std.testing.expectEqual(@as(u32, 6), out.length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pusch_default_time_allocation_A_get(0, 13, 1, &out));
    try std.testing.expectEqual(@as(u32, 8), out.start);
    try std.testing.expectEqual(@as(u32, 6), out.length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_pusch_default_time_allocation_A_get(0, 16, 0, &out));
    try std.testing.expectEqual(@as(u32, 0), out.length);
    var table: [16]mac.PuschTdAllocZig = undefined;
    try std.testing.expectEqual(@as(c_int, 16), mac.srsran_mac_zig_pusch_default_time_allocation_A_table_get(0, 0, &table, table.len));
    try std.testing.expectEqual(@as(u32, 1), table[0].k2);
}

test "M11 scheduler PUCCH guardband bitmap" {
    var bits: [275]u8 = undefined;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_compute_pucch_crbs(52, 0, 2, 0, null, 0, &bits, bits.len));
    for ([_]u32{ 0, 1, 2, 3, 48, 49, 50, 51 }) |i| try std.testing.expectEqual(@as(u8, 1), bits[i]);
    try std.testing.expectEqual(@as(u8, 0), bits[5]);
    try std.testing.expectEqual(@as(u8, 0), bits[30]);

    const ded = [_]mac.PucchGuardbandDedResZig{
        .{ .starting_prb = 10, .nof_rbs = 2, .has_second_hop = 1, .second_hop_prb = 20 },
    };
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_compute_pucch_crbs(52, 0, 2, 0, &ded, ded.len, &bits, bits.len));
    for ([_]u32{ 0, 1, 2, 3, 10, 11, 20, 21, 48, 49, 50, 51 }) |i| try std.testing.expectEqual(@as(u8, 1), bits[i]);
    try std.testing.expectEqual(@as(u8, 0), bits[5]);
    try std.testing.expectEqual(@as(u8, 0), bits[30]);
}

test "M11 scheduler RBG to PRB conversion" {
    var bits: [275]u8 = undefined;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_convert_rbgs_to_prbs((1 << 1) | (1 << 3), 13, 0, 52, 4, &bits, bits.len));
    for (4..8) |i| try std.testing.expectEqual(@as(u8, 1), bits[i]);
    for (12..16) |i| try std.testing.expectEqual(@as(u8, 1), bits[i]);
    try std.testing.expectEqual(@as(u8, 0), bits[0]);
    try std.testing.expectEqual(@as(u8, 0), bits[8]);

    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_convert_rbgs_to_prbs((1 << 0) | (1 << 17), 18, 0, 275, 16, &bits, bits.len));
    for (0..16) |i| try std.testing.expectEqual(@as(u8, 1), bits[i]);
    for (272..275) |i| try std.testing.expectEqual(@as(u8, 1), bits[i]);
    try std.testing.expectEqual(@as(u8, 0), bits[16]);
    try std.testing.expectEqual(@as(u8, 0), bits[271]);
}

test "M11 MAC LC default config and PBR ceiling" {
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_get_pbr_ceil(0));
    try std.testing.expectEqual(@as(u32, 16), mac.srsran_mac_zig_get_pbr_ceil(128000));
    try std.testing.expectEqual(@as(u32, 64), mac.srsran_mac_zig_get_pbr_ceil(484000));
    try std.testing.expectEqual(@as(u32, 65537), mac.srsran_mac_zig_get_pbr_ceil(1000000000));
    var cfg: mac.MacLcDefaultsZig = undefined;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_make_default_srb_mac_lc_config(1, &cfg));
    try std.testing.expectEqual(@as(u32, 1), cfg.priority);
    try std.testing.expectEqual(@as(u32, 65537), cfg.pbr);
    try std.testing.expectEqual(@as(u32, 5), cfg.bsd);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_make_default_srb_mac_lc_config(2, &cfg));
    try std.testing.expectEqual(@as(u32, 3), cfg.priority);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_make_gbr_drb_mac_lc_config(2048000, &cfg));
    try std.testing.expectEqual(@as(u32, 4), cfg.priority);
    try std.testing.expectEqual(@as(u32, 1), cfg.lcg_id);
    try std.testing.expectEqual(@as(u32, 256), cfg.pbr);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_make_non_gbr_drb_mac_lc_config(&cfg));
    try std.testing.expectEqual(@as(u32, 8), cfg.pbr);
}

test "M11 MAC RAR PDU encoder" {
    const grant = mac.RarUlGrantZig{
        .rapid = 0x2A,
        .temp_crnti = 0x1234,
        .ta = 0x123,
        .freq_resource_assignment = 0x2ABC,
        .time_resource_assignment = 5,
        .mcs = 7,
        .tpc = 3,
        .csi_req = 1,
        .freq_hop_flag = 1,
    };
    var out: [8]u8 = undefined;
    var single = [_]mac.RarUlGrantZig{grant};
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_encode_rar_pdu(&single, 1, &out, out.len));
    try std.testing.expectEqualSlices(u8, &.{ 0x6A, 0x09, 0x1E, 0xAB, 0xC5, 0x77, 0x12, 0x34 }, &out);

    var grants = [_]mac.RarUlGrantZig{ grant, grant };
    var out20: [20]u8 = undefined;
    grants[1].rapid = 2;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_encode_rar_pdu(&grants, 2, &out20, out20.len));
    try std.testing.expectEqual(@as(u8, 0x80), out20[0] & 0x80);
    try std.testing.expectEqual(@as(u8, 0), out20[8] & 0x80);
    try std.testing.expectEqual(@as(u8, 0), out20[19]);
}

test "M11 MAC UL-SCH subPDU parser" {
    var p: mac.MacUlSubpduParseZig = undefined;
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_parse_ul_sch_subpdu(0x34, 0, 0, 7, &p));
    try std.testing.expectEqual(@as(u32, 52), p.lcid);
    try std.testing.expectEqual(@as(u32, 6), p.payload_length);
    try std.testing.expectEqual(@as(u32, 1), p.header_length);
    try std.testing.expectEqual(@as(u32, 7), p.total_length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_parse_ul_sch_subpdu(0x3f, 0, 0, 3, &p));
    try std.testing.expectEqual(@as(u32, 63), p.lcid);
    try std.testing.expectEqual(@as(u32, 2), p.payload_length);
    try std.testing.expectEqual(@as(c_int, 0), mac.srsran_mac_zig_parse_ul_sch_subpdu(0x45, 1, 2, 261, &p));
    try std.testing.expectEqual(@as(u32, 3), p.header_length);
    try std.testing.expectEqual(@as(u32, 258), p.payload_length);
    try std.testing.expectEqual(@as(u32, 261), p.total_length);
    try std.testing.expectEqual(@as(c_int, 2), mac.srsran_mac_zig_parse_ul_sch_subpdu(0x21, 0, 0, 1, &p));
    try std.testing.expectEqual(@as(c_int, 4), mac.srsran_mac_zig_parse_ul_sch_subpdu(0x05, 3, 0, 3, &p));
    try std.testing.expectEqual(@as(c_int, 5), mac.srsran_mac_zig_parse_ul_sch_subpdu(0x3a, 0x46, 0, 2, &p));
    try std.testing.expectEqual(@as(c_int, 1), mac.srsran_mac_zig_parse_ul_sch_subpdu(0, 0, 0, 0, &p));
}

test "M11 MAC DL-SCH PDU encoder helpers" {
    var buf: [512]u8 = @splat(0);
    var off: u32 = 0;
    var max_sdu: u32 = 0;
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_dl_sch_get_sdu_encoder(4, 0, 1, 10, &max_sdu));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_dl_sch_get_sdu_encoder(512, 0, 1, 10, &max_sdu));
    try std.testing.expectEqual(@as(u32, 10), max_sdu);
    const payload = [_]u8{ 0xaa, 0xbb, 0xcc, 0xdd, 0xee };
    const written = mac.srsran_mac_zig_dl_sch_add_sdu(&buf, buf.len, &off, 1, &payload, payload.len);
    try std.testing.expectEqual(@as(u32, 7), written);
    try std.testing.expectEqual(@as(u32, 7), off);
    try std.testing.expectEqual(@as(u8, 0x01), buf[0]);
    try std.testing.expectEqual(@as(u8, 5), buf[1]);
    try std.testing.expectEqual(@as(u8, 0xaa), buf[2]);

    // Force 16-bit subheader prediction and then encode a short SDU (left shift path).
    var off2: u32 = 0;
    var max2: u32 = 0;
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_dl_sch_get_sdu_encoder(512, 0, 1, 300, &max2));
    try std.testing.expectEqual(@as(u32, 300), max2);
    var subhr: u32 = 3;
    @memcpy(buf[3 .. 3 + 5], payload[0..5]);
    const written2 = mac.srsran_mac_zig_dl_sch_encode_sdu(&buf, buf.len, &off2, 1, &subhr, max2, 5);
    try std.testing.expectEqual(@as(u32, 7), written2);
    try std.testing.expectEqual(@as(u32, 2), subhr);
    try std.testing.expectEqual(@as(u8, 0x01), buf[0]);
    try std.testing.expectEqual(@as(u8, 5), buf[1]);
    try std.testing.expectEqual(@as(u8, 0xaa), buf[2]);

    // UE ConRes ID, TA command and padding.
    const conres = [_]u8{ 1, 2, 3, 4, 5, 6 };
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_dl_sch_add_ue_con_res_id(&buf, buf.len, &off2, &conres, conres.len));
    try std.testing.expectEqual(@as(u32, 14), off2);
    try std.testing.expectEqual(@as(u8, 0x3e), buf[7]);
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_dl_sch_add_tag_cmd(&buf, buf.len, &off2, 0x80, 0x2a));
    try std.testing.expectEqual(@as(u32, 16), off2);
    try std.testing.expectEqual(@as(u8, 0x3d), buf[14]);
    try std.testing.expectEqual(@as(u8, 0xaa), buf[15]);
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_dl_sch_add_padding(&buf, buf.len, &off2, 4));
    try std.testing.expectEqual(@as(u32, 20), off2);
    try std.testing.expectEqual(@as(u8, 0x3f), buf[16]);
    try std.testing.expectEqual(@as(u8, 0), buf[17]);
    try std.testing.expectEqual(@as(u8, 0), buf[19]);
}

test "M11 MAC C ABI struct layout static checks" {
    try std.testing.expectEqual(@as(usize, 24), @sizeOf(mac.MacUlSubpduParseZig));
    try std.testing.expectEqual(@as(usize, 0), @offsetOf(mac.MacUlSubpduParseZig, "lcid"));
    try std.testing.expectEqual(@as(usize, 12), @offsetOf(mac.MacUlSubpduParseZig, "payload_length"));
    try std.testing.expectEqual(@as(usize, 20), @offsetOf(mac.MacUlSubpduParseZig, "f_bit"));
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(mac.MacDlSduEncoderPlan));
    try std.testing.expectEqual(@as(usize, 12), @offsetOf(mac.MacDlSduEncoderPlan, "payload_offset"));
    try std.testing.expectEqual(@as(usize, 36), @sizeOf(mac.RarUlGrantZig));
    try std.testing.expectEqual(@as(usize, 24), @offsetOf(mac.RarUlGrantZig, "tpc"));
    try std.testing.expectEqual(@as(usize, 24), @sizeOf(mac.PucchDefaultResourceZig));
    try std.testing.expectEqual(@as(usize, 16), @offsetOf(mac.PucchDefaultResourceZig, "cs_indexes"));
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(mac.PrbsTbs));
    try std.testing.expectEqual(@as(usize, 4), @offsetOf(mac.PrbsTbs, "tbs_bytes"));
}

test "M11 P2 scheduler/MAC config pure helpers" {
    var p: mac.MacCellGroupParams = std.mem.zeroes(mac.MacCellGroupParams);
    p.periodic_timer = 10;
    p.retx_timer = 80;
    p.has_lc_sr_delay_timer = 1;
    p.lc_sr_delay_timer = 64;
    p.has_sr_prohibit_timer = 1;
    p.sr_prohibit_timer = 8;
    p.max_tx = 64;
    p.phr_prohibit_timer = 50;
    var d: mac.MacCellGroupDefaults = undefined;
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_make_initial_mac_cell_group_config(&p, &d));
    try std.testing.expectEqual(@as(u32, 1), d.has_sr_prohibit_timer);
    try std.testing.expectEqual(@as(u32, 8), d.sr_prohibit_timer);
    try std.testing.expectEqual(@as(u32, 64), d.max_tx);
    try std.testing.expectEqual(@as(u32, 1), d.has_lc_sr_delay_timer);
    try std.testing.expectEqual(@as(u32, 64), d.lc_sr_delay_timer);
    try std.testing.expectEqual(@as(u32, 10), d.phr_periodic_timer);
    try std.testing.expectEqual(@as(u32, 50), d.phr_prohibit_timer);
    try std.testing.expectEqual(@as(u32, 1), d.nof_sr_config);

    // FR1 15kHz, offset 0, M=1, ssb_index 1 => slot 1.
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_type0_css_n0_slot(0.0, 1.0, 0, 1));
    var pd: mac.PdschConfigDefaults = undefined;
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_pdsch_config_defaults(1, 1, 3, 1, 2, &pd));
    try std.testing.expectEqual(@as(u32, 3), pd.nof_oh_prb);
    try std.testing.expectEqual(@as(u32, 2), pd.nof_layers);
    try std.testing.expectEqual(@as(u32, 2), pd.max_nof_cws_scheduled_by_dci);
    try std.testing.expectEqual(@as(u32, 800), mac.srsran_mac_zig_tpc_adjust_prohibit_time_slots(100, 3));
    try std.testing.expectEqual(@as(i32, 0), mac.srsran_mac_zig_pusch_latest_f_cl(0, 7));
    try std.testing.expectEqual(@as(i32, 7), mac.srsran_mac_zig_pusch_latest_f_cl(1, 7));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_pusch_handle_phr_needed(1));
    try std.testing.expectEqual(@as(u8, 1), mac.srsran_mac_zig_default_tpc_command());

    // FDD: k2 <= min_k1 selected.
    const k2 = [_]u32{ 1, 2, 3, 4 };
    var out: [4]u32 = undefined;
    try std.testing.expectEqual(@as(u32, 3), mac.srsran_mac_zig_pusch_td_resource_indices(0, 3, 0, 4, &k2, null, &out, 4));
    try std.testing.expectEqual(@as(u32, 0), out[0]);
    try std.testing.expectEqual(@as(u32, 2), out[2]);
    // TDD DL-heavy: partial UL skip and stop on different k2.
    const k2_tdd = [_]u32{ 2, 2, 3 };
    const partial = [_]u8{ 0, 1, 0 };
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_pusch_td_resource_indices(1, 3, 1, 3, &k2_tdd, &partial, &out, 4));

    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_paging_slot_in_ss0_match(1, 1, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_paging_slot_in_ss0_match(1, 1, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_paging_slot_in_ss_gt0_match(5, 4, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_dci_1_0_harq_timing_indicator(1));
    const k1s = [_]u8{ 2, 4, 6 };
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_dci_1_1_harq_timing_indicator(4, &k1s, 3));
    try std.testing.expectEqual(@as(u32, 0xffffffff), mac.srsran_mac_zig_dci_1_1_harq_timing_indicator(7, &k1s, 3));
    try std.testing.expectEqual(@as(u32, 100), mac.srsran_mac_zig_pdsch_scrambling_id(100, 0, 55, 0, 1));
    try std.testing.expectEqual(@as(u32, 55), mac.srsran_mac_zig_pdsch_scrambling_id(100, 1, 55, 0, 1));
    try std.testing.expectEqual(@as(u32, 100), mac.srsran_mac_zig_pdsch_scrambling_id(100, 1, 55, 1, 1));
    try std.testing.expectEqual(@as(u8, 2), mac.srsran_mac_zig_rlm_n_rlm(4));
    const flags: [5]u8 = @splat(1);
    var sel: [8]u32 = undefined;
    try std.testing.expectEqual(@as(u32, 3), mac.srsran_mac_zig_rlm_select_csi_indices(5, &flags, 1, 4, &sel, 8));
    try std.testing.expectEqual(@as(u32, 1), sel[0]);
    try std.testing.expectEqual(@as(u32, 3), sel[2]);
    try std.testing.expectEqual(@as(u32, 4), mac.srsran_mac_zig_rlm_select_csi_indices(5, &flags, 0, 4, &sel, 8));
    try std.testing.expectEqual(@as(u32, 1), sel[0]);
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(mac.MacCellGroupParams));
    try std.testing.expectEqual(@as(usize, 76), @sizeOf(mac.MacCellGroupDefaults));
    try std.testing.expectEqual(@as(usize, 20), @sizeOf(mac.PdschConfigDefaults));
}

test "M11 P2 scheduler config helpers" {
    try std.testing.expectEqual(@as(u32, 10), mac.srsran_mac_zig_nof_slots_per_frame(0));
    try std.testing.expectEqual(@as(u32, 20), mac.srsran_mac_zig_nof_slots_per_frame(1));
    try std.testing.expectEqual(@as(u32, 80), mac.srsran_mac_zig_csi_max_rs_period(0));
    try std.testing.expectEqual(@as(u32, 640), mac.srsran_mac_zig_csi_max_rs_period(3));
    try std.testing.expectEqual(@as(u32, 640), mac.srsran_mac_zig_csi_max_rs_period(4));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_csi_rs_period_valid(80, 20, 0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_csi_rs_period_valid(80, 30, 0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_csi_rs_period_valid(10, 10, 0));
    try std.testing.expectEqual(@as(u32, 80), mac.srsran_mac_zig_csi_find_valid_period(16, 0));
    try std.testing.expectEqual(@as(u32, 64), mac.srsran_mac_zig_csi_find_valid_period(64, 0));
    try std.testing.expectEqual(@as(u32, 32), mac.srsran_mac_zig_csi_freq_occupation_rbs(30, 100));
    try std.testing.expectEqual(@as(u32, 24), mac.srsran_mac_zig_csi_freq_occupation_rbs(10, 100));
    try std.testing.expectEqual(@as(u32, 3), mac.srsran_mac_zig_occ_cs_to_cs(1, 4));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_occ_cs_to_cs(4, 4));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_occ_cs_to_occ(4, 4));
    try std.testing.expectEqual(@as(u32, 8), mac.srsran_mac_zig_monitored_pdcch_candidates(4, 0, 1));
    try std.testing.expectEqual(@as(u32, 4), mac.srsran_mac_zig_monitored_pdcch_candidates(4, 1, 1));
    try std.testing.expectEqual(@as(u32, 6), mac.srsran_mac_zig_max_nof_pdcch_candidates(7, 6, 6));
    try std.testing.expectEqual(@as(u32, 8), mac.srsran_mac_zig_max_nof_pdcch_candidates(12, 6, 6));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_csi_sr_collision(0, 0, 10, 20));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_csi_sr_collision(1, 0, 10, 20));
    const k2 = [_]u32{ 1, 1, 2 };
    const lens = [_]u32{ 6, 4, 7 };
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_pusch_td_list_sorted(&k2, &lens, 3));
    const lens_bad = [_]u32{ 4, 6, 7 };
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_pusch_td_list_sorted(&k2, &lens_bad, 3));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_le_u32(11, 11));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_le_u32(12, 11));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_cells_present(1, 2));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_cells_present(1, 0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_cell_index_valid(0, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_cell_index_valid(1, 1));
    const ports = [_]u32{ 1, 2, 4, 2 };
    try std.testing.expectEqual(@as(u32, 4), mac.srsran_mac_zig_max_csi_dl_ports(&ports, 4));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_optional_all_present(1, 1));
    try std.testing.expect(MAC_TBS_NONZERO > 0);
}

const MAC_TBS_NONZERO = mac.srsran_mac_zig_tbs_calculate_from_mcs(2, 120.0, 14, 0, 0, 1, 0, 10);

test "M11 P3 MAC DL/UL helpers" {
    try std.testing.expectEqual(@as(u32, 35), mac.srsran_mac_zig_ssb_pdcch_config_sib1(2, 3));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_paging_tbs_fits(10, 10));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_paging_tbs_fits(10, 11));
    try std.testing.expectEqual(@as(u32, 3), mac.srsran_mac_zig_paging_padding_bytes(10, 7));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_paging_padding_bytes(7, 10));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_sib_tbs_fits(10, 10));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_sib_tbs_fits(10, 9));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_sib_segment_advance(0, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_sib_segment_advance(1, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_sib_segment_advance(0, 0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_sib_version_match(3, 3));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_sib_version_match(3, 4));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_dl_symbols_present(0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_dl_symbols_present(14));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_is_msg3_lcid(58));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_is_msg3_lcid(52));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_is_msg3_lcid(0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_is_msg3_lcid(5));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_is_bsr_lcid(57));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_is_bsr_lcid(60));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_is_bsr_lcid(55));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_bsr_is_positive(1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_bsr_is_positive(0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_pdu_empty(0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_pdu_empty(1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_list_empty(0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_list_empty(2));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_conres_len_valid(6, 6));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_conres_len_valid(5, 6));
    try std.testing.expectEqual(@as(u32, 1_000_000), mac.srsran_mac_zig_slot_duration_ns(0));
    try std.testing.expectEqual(@as(u32, 500_000), mac.srsran_mac_zig_slot_duration_ns(1));
    try std.testing.expectEqual(@as(u32, 250_000), mac.srsran_mac_zig_slot_duration_ns(2));

    var u: mac.MacLatencyUpdate = undefined;
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_latency_save_sample(0, 1000, 0, 0, 500, &u));
    try std.testing.expectEqual(@as(i64, 500), u.min_ns);
    try std.testing.expectEqual(@as(i64, 500), u.max_ns);
    try std.testing.expectEqual(@as(u32, 1), u.update_max_slot);
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_latency_save_sample(1, 500, 500, 500, 200, &u));
    try std.testing.expectEqual(@as(i64, 200), u.min_ns);
    try std.testing.expectEqual(@as(i64, 700), u.sum_ns);
    try std.testing.expectEqual(@as(u32, 0), u.update_max_slot);
    var r: mac.MacLatencyReport = undefined;
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_latency_report(2, 200, 500, 700, &r));
    try std.testing.expectEqual(@as(u32, 1), r.has_data);
    try std.testing.expectEqual(@as(i64, 350), r.average_ns);
    try std.testing.expectEqual(@as(usize, 40), @sizeOf(mac.MacLatencyUpdate));
    try std.testing.expectEqual(@as(usize, 8), @offsetOf(mac.MacLatencyUpdate, "min_ns"));
    try std.testing.expectEqual(@as(usize, 32), @sizeOf(mac.MacLatencyReport));
    try std.testing.expectEqual(@as(usize, 8), @offsetOf(mac.MacLatencyReport, "average_ns"));
}

test "M11 P4 scheduler helpers" {
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_harq_mod(5, 4));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_harq_mod(5, 0));
    try std.testing.expectEqual(@as(u32, 17), mac.srsran_mac_zig_p4_grid_bit_index(2, 3, 5));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_cell_crc_msg3(1024, 1024));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_cell_crc_msg3(1, 1024));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_csi_period_matches(8, 4));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_csi_period_matches(9, 4));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_paging_sfn_check(4, 2, 8, 2, 3));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_paging_retry_exhausted(3, 3));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_p4_prach_guardband_start(5, 3));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_prach_guardband_start(2, 3));
    try std.testing.expectEqual(@as(u32, 10), mac.srsran_mac_zig_p4_prach_guardband_stop(7, 2, 1, 10));
    try std.testing.expectEqual(@as(u32, 6), mac.srsran_mac_zig_p4_msg3_delay(4, 0));
    try std.testing.expectEqual(@as(u32, 10), mac.srsran_mac_zig_p4_msg3_delay(4, 3));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_si_window_expired(5, 5));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_si_paging_offset_aligned(6, 3));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_si_paging_offset_aligned(7, 3));
    try std.testing.expectEqual(@as(u32, 40), mac.srsran_mac_zig_p4_sib1_rtx_period_ms(20, 40));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_ssb_freq_cutoff_blocks(100, 200, 2));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_ssb_freq_cutoff_blocks(100, 200, 1));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_p4_event_log_mode(1, 1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_event_log_mode(0, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_event_log_mode(0, 0));
    try std.testing.expectEqual(@as(u32, 9), mac.srsran_mac_zig_p4_metrics_pre_reserved(9, 15));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_result_log_skip_broadcast(0, 1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_pdcch_nzp_csi_power_offset(1, 1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_pdcch_dci_iter_exhausted(4, 4));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_pucch_common_sr_present(1, 2));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_p4_pucch_alloc_type_class(2));
    try std.testing.expectEqual(@as(u32, 5), mac.srsran_mac_zig_p4_pucch_alloc_type_class(99));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_pucch_resources_collide(1, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_pucch_resources_collide(0, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_pucch_rnti_conflict(5, 4, 0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_pucch_rnti_conflict(0, 0, 0));
    try std.testing.expectEqual(@as(u32, 7), mac.srsran_mac_zig_p4_clamp_u32(9, 7));
    try std.testing.expectEqual(@as(f32, 4.5), mac.srsran_mac_zig_p4_ema_update(4, 9, 0.1));
    try std.testing.expectEqual(@as(i32, 0), mac.srsran_mac_zig_p4_positive_i32(-3));
    try std.testing.expectEqual(@as(i32, 4), mac.srsran_mac_zig_p4_positive_i32(4));
    try std.testing.expectEqual(@as(u32, 512), mac.srsran_mac_zig_p4_sr_grant_if_no_data(0, 512));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_sr_grant_if_no_data(1, 512));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_srs_ue_has_srs_config(1, 1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_srs_ue_has_srs_config(1, 0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_uci_harq_bits_class(2));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_uci_harq_bits_class(11));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_p4_uci_harq_bits_class(12));
    try std.testing.expectEqual(@as(u32, 20), mac.srsran_mac_zig_p4_uci_wheel_size(20, 10));
    try std.testing.expectEqual(@as(u32, 10), mac.srsran_mac_zig_p4_logical_channel_sdu_size(10, 12));
    try std.testing.expectEqual(@as(u32, 9), mac.srsran_mac_zig_p4_logical_channel_sdu_size(10, 5));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_elapsed_gt(10, 5, 4));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_elapsed_gt(10, 5, 5));
    try std.testing.expectEqual(@as(u32, 3), mac.srsran_mac_zig_p4_ue_pending_bytes_or_sr(3, 0, 512));
    try std.testing.expectEqual(@as(u32, 512), mac.srsran_mac_zig_p4_ue_pending_bytes_or_sr(0, 1, 512));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_crc_tbs_valid(0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_crc_tbs_valid(-1));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_csi_ri_exceeds(5, 4));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_drx_inactivity_enabled(1));
    try std.testing.expectEqual(@as(f32, 1), mac.srsran_mac_zig_p4_clamp_f32(-2, 1, 15));
    try std.testing.expectEqual(@as(f32, 15), mac.srsran_mac_zig_p4_clamp_f32(20, 1, 15));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_slot_after(2, 1));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_p4_dl_adjust_nof_prbs(1, 10));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_dl_adjust_nof_prbs(1, 14));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_p4_min_u32(2, 3));
    try std.testing.expectEqual(@as(u32, 3), mac.srsran_mac_zig_p4_max_u32(2, 3));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_sat_sub_u32(2, 3));
    try std.testing.expectEqual(@as(u32, 102), mac.srsran_mac_zig_p4_bearer_key_make(2, 1, 100));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_p4_bearer_key_ue_index(102, 100));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_bearer_key_lcid(102, 100));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_fallback_dl_alloc_type(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 4), mac.srsran_mac_zig_p4_fallback_dl_alloc_type(0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_duplicate_slot(7, 7));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_scheduler_factory_enabled());
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_index_invalid(0, 0));
    try std.testing.expectEqual(@as(f64, 3), mac.srsran_mac_zig_p4_rr_priority(5, 2));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_p4_policy_select(1, 0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_p4_policy_select(0, 1));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_p4_policy_select(0, 0));
}

test "M14 P32 MAC ctrl and scheduler adapter helpers" {
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_hol_delay_slots(-100, 2));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_hol_delay_slots(500, 2));
    try std.testing.expectEqual(@as(u32, 2), mac.srsran_mac_zig_hol_delay_slots(1000, 2));
    try std.testing.expectEqual(@as(u32, 10240), mac.srsran_mac_zig_hol_delay_slots(5120000, 2));
    try std.testing.expectEqual(@as(u32, 10240), mac.srsran_mac_zig_hol_delay_slots(9000000, 2));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_bsr_short_zero(0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_bsr_short_zero(10));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ue_create_conflict(1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_ue_create_conflict(0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ue_create_crnti_valid(5, 0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_ue_create_crnti_valid(0, 0));
    try std.testing.expectEqual(@as(u32, 5), mac.srsran_mac_zig_ue_create_response_crnti(1, 5, 0));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_ue_create_response_crnti(0, 5, 0));
    try std.testing.expectEqual(@as(u32, 1), mac.srsran_mac_zig_ue_reconfig_bearers_present(1));
    try std.testing.expectEqual(@as(u32, 0), mac.srsran_mac_zig_ue_reconfig_bearers_present(0));
}
