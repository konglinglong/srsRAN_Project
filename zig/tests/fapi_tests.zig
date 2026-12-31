const std = @import("std");
const fapi = @import("fapi");

test "FAPI ABI layout is locked" {
    try std.testing.expectEqual(@as(usize, 40), @sizeOf(fapi.DlSsbFields));
    try std.testing.expectEqual(@as(usize, 4), @alignOf(fapi.DlSsbFields));
    try std.testing.expectEqual(@as(usize, 0), @offsetOf(fapi.DlSsbFields, "phys_cell_id"));
    try std.testing.expectEqual(@as(usize, 36), @offsetOf(fapi.DlSsbFields, "l_max"));
    try std.testing.expectEqual(@as(usize, 4), @sizeOf(fapi.SlotInfo));
    try std.testing.expectEqual(@as(usize, 2), @alignOf(fapi.SlotInfo));
    try std.testing.expectEqual(@as(usize, 2), @offsetOf(fapi.SlotInfo, "slot"));
}

test "FAPI DL SSB field validation bit mask" {
    const good = fapi.DlSsbFields{
        .phys_cell_id = 1007,
        .beta_pss_profile_nr = 1,
        .ssb_block_index = 63,
        .ssb_subcarrier_offset = 31,
        .ssb_offset_point_a = 2199,
        .bch_payload_is_phy_full = 1,
        .dmrs_type_a_position = 1,
        .case_type = 4,
        .scs = 4,
        .l_max = 64,
    };
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_validate_dl_ssb(&good));
    var bad = good;
    bad.phys_cell_id = 1008;
    bad.ssb_block_index = 64;
    bad.l_max = 16;
    const mask = fapi.srsran_fapi_zig_validate_dl_ssb(&bad);
    try std.testing.expect((mask & (1 << 0)) != 0);
    try std.testing.expect((mask & (1 << 2)) != 0);
    try std.testing.expect((mask & (1 << 8)) != 0);
}

test "FAPI SFN and slot bounds" {
    try std.testing.expectEqual(@as(c_int, 1), fapi.srsran_fapi_zig_sfn_valid(1023));
    try std.testing.expectEqual(@as(c_int, 0), fapi.srsran_fapi_zig_sfn_valid(1024));
    try std.testing.expectEqual(@as(c_int, 1), fapi.srsran_fapi_zig_slot_valid(159));
    try std.testing.expectEqual(@as(c_int, 0), fapi.srsran_fapi_zig_slot_valid(160));
}

test "FAPI DL PRS validation and SSB adaptor conversions" {
    const good = fapi.DlPrsFields{
        .scs = 4,
        .cp = 1,
        .nid_prs = 4095,
        .comb_size = 12,
        .comb_offset = 11,
        .num_symbols = 12,
        .first_symbol = 12,
        .num_rbs = 272,
        .start_rb = 2176,
        .power_offset_div1000 = 32767,
        .has_power_offset = 1,
    };
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_validate_dl_prs(&good));
    var bad = good;
    bad.scs = 5;
    bad.comb_size = 5;
    bad.comb_offset = 6;
    bad.num_rbs = 25;
    bad.has_power_offset = 1;
    bad.power_offset_div1000 = 32768;
    const mask = fapi.srsran_fapi_zig_validate_dl_prs(&bad);
    try std.testing.expect((mask & (1 << 0)) != 0);
    try std.testing.expect((mask & (1 << 3)) != 0);
    try std.testing.expect((mask & (1 << 4)) != 0);
    try std.testing.expect((mask & (1 << 7)) != 0);
    try std.testing.expect((mask & (1 << 9)) != 0);

    try std.testing.expectEqual(@as(f32, 0.0), fapi.srsran_fapi_zig_beta_pss_to_float(0));
    try std.testing.expectEqual(@as(f32, 3.0), fapi.srsran_fapi_zig_beta_pss_to_float(1));
    try std.testing.expectEqual(@as(u8, 0), fapi.srsran_fapi_zig_epre_to_beta_pss_profile(0));
    try std.testing.expectEqual(@as(u8, 1), fapi.srsran_fapi_zig_epre_to_beta_pss_profile(1));
}

test "FAPI adaptor index mappings" {
    try std.testing.expectEqual(@as(c_uint, 4 * 2 * 3 + 4 * 1 + 2), fapi.srsran_fapi_zig_pdsch_four_port_precoding_matrix_index(3, 1, 2));
    try std.testing.expectEqual(@as(c_uint, 0), fapi.srsran_fapi_zig_uci_part2_correspondence_index(0, 0, 0, 0));
    try std.testing.expectEqual(@as(c_uint, 16 * 6 * 2 + 6 * 3 + 4 + 1), fapi.srsran_fapi_zig_uci_part2_correspondence_index(1, 4, 3, 2));
}

test "FAPI generic field range and equality checks" {
    try std.testing.expectEqual(@as(c_int, 1), fapi.srsran_fapi_zig_in_range_i64(-5, -10, 10));
    try std.testing.expectEqual(@as(c_int, 0), fapi.srsran_fapi_zig_in_range_i64(11, -10, 10));
    try std.testing.expectEqual(@as(c_int, 1), fapi.srsran_fapi_zig_equal_i64(7, 7));
    try std.testing.expectEqual(@as(c_int, 0), fapi.srsran_fapi_zig_equal_i64(7, 8));
}

test "FAPI adaptor PRACH conversion structs and occasions" {
    const in = fapi.PrachPhyContext{
        .sfn = 1,
        .slot = 2,
        .sector = 0,
        .format = 3,
        .nof_td_occasions = 4,
        .nof_fd_occasions = 2,
        .start_symbol = 5,
        .start_preamble_index = 1,
        .nof_preamble_indices = 7,
        .pusch_scs = 0,
        .restricted_set = 0,
        .nof_prb_ul_grid = 25,
        .rb_offset = 9,
        .root_sequence_index = 430,
        .zero_correlation_zone = 3,
    };
    var out: fapi.PrachPhyContext = undefined;
    fapi.srsran_fapi_zig_convert_prach_fapi_to_phy(&in, &out);
    try std.testing.expectEqual(@as(u32, 25), out.nof_prb_ul_grid);
    var occ: u32 = 0;
    var fmt: u32 = 0;
    var fdra: u32 = 0;
    var sym: u32 = 0;
    var ncs: u32 = 0;
    var nfd: u32 = 0;
    var pre: u32 = 0;
    var npre: u32 = 0;
    fapi.srsran_fapi_zig_convert_prach_mac_to_fapi(1, 3, 1, 8, 0, 5, 4, 2, 1, 7, &occ, &fmt, &fdra, &sym, &ncs, &nfd, &pre, &npre);
    try std.testing.expectEqual(@as(u32, 1), occ);
    try std.testing.expectEqual(@as(u32, 7), npre);
}

test "FAPI adaptor CSI-RS and SSB conversions" {
    const csi_in = fapi.CsiRsPhyConfig{
        .sfn = 1,
        .slot = 2,
        .scs = 1,
        .cp = 0,
        .start_rb = 10,
        .nof_rb = 52,
        .cell_bandwidth_prb = 100,
        .row = 4,
        .freq_mask = 0b1011,
        .k_ref_count = 0,
        .k_ref = .{ 0, 0, 0, 0, 0, 0, 0, 0 },
        .symbol_l0 = 4,
        .symbol_l1 = 0,
        .cdm = 1,
        .freq_density = 2,
        .scrambling_id = 7,
        .power_control_offset_ss = 1,
        .amplitude_db = 0,
        .nof_ports = 0,
    };
    var csi_out: fapi.CsiRsPhyConfig = undefined;
    fapi.srsran_fapi_zig_convert_csi_rs_fapi_to_phy(&csi_in, &csi_out);
    try std.testing.expectEqual(@as(u32, 4), csi_out.nof_ports);
    try std.testing.expectEqual(@as(u32, 52), csi_out.nof_rb);
    try std.testing.expectEqual(@as(i32, 0), csi_out.amplitude_db);
    try std.testing.expectEqual(@as(u32, 3), csi_out.k_ref_count);
    try std.testing.expectEqual(@as(u32, 0), csi_out.k_ref[0]);
    try std.testing.expectEqual(@as(u32, 4), csi_out.k_ref[1]);
    try std.testing.expectEqual(@as(u32, 12), csi_out.k_ref[2]);

    const ssb_in = fapi.SsbPhyConfig{
        .sfn = 1,
        .slot = 2,
        .scs = 1,
        .phys_cell_id = 3,
        .ssb_idx = 4,
        .l_max = 8,
        .subcarrier_offset = 5,
        .offset_pointA = 6,
        .pattern_case = 2,
        .common_scs = 1,
        .beta_pss = 1.0,
    };
    var ssb_out: fapi.SsbPhyConfig = undefined;
    fapi.srsran_fapi_zig_convert_ssb_fapi_to_phy(&ssb_in, &ssb_out);
    try std.testing.expectEqual(@as(f32, 3.0), ssb_out.beta_pss);
}

test "FAPI adaptor PDSCH FAPI-to-PHY conversion" {
    var in = std.mem.zeroes(fapi.PdschPhyConfig);
    in.sfn = 1;
    in.slot = 2;
    in.scs = 1;
    in.rnti = 0x1234;
    in.bwp_size = 100;
    in.bwp_start = 10;
    in.nof_codewords = 1;
    in.cw_mod_order[0] = 4;
    in.cw_rv[0] = 2;
    in.ref_point = 0;
    in.dmrs_type = 0;
    in.nscid = 1;
    in.nof_cdm_groups_without_data = 2;
    in.power_kind = 0;
    in.power_control_offset_ss = 2;
    in.power_control_offset_profile_nr = -1;
    in.rb_bitmap[0] = 0b1010;
    in.vrb_to_prb_mapping = 1;
    in.trans_type = 5;
    in.coreset_start_point = 12;
    in.initial_dl_bwp_size = 24;
    var out: fapi.PdschPhyConfig = undefined;
    fapi.srsran_fapi_zig_convert_pdsch_fapi_to_phy(&in, &out);
    try std.testing.expectEqual(@as(u32, 1), out.out_n_scid);
    try std.testing.expectEqual(@as(u32, 0), out.out_ref_point);
    try std.testing.expectEqual(@as(u32, 1), out.out_power_valid);
    try std.testing.expectEqual(@as(f32, 2.0), out.out_ratio_pdsch_data_to_sss_db);
    try std.testing.expectEqual(@as(f32, -1.0), out.out_ratio_pdsch_dmrs_to_sss_db);
    try std.testing.expectEqual(@as(u32, 0b1010), out.out_rb_bitmap_words[0]);
    try std.testing.expectEqual(@as(u32, 4), out.out_vrb_kind);
    try std.testing.expectEqual(@as(u32, 2), out.out_n_start_coreset);
    try std.testing.expectEqual(@as(u32, 2), out.out_l_i);
}

test "FAPI adaptor PDSCH MAC-to-FAPI conversion helpers" {
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_pdsch_mac_trans_type(0, 0, 0, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), fapi.srsran_fapi_zig_pdsch_mac_trans_type(1, 0, 1, 1, 1));
    try std.testing.expectEqual(@as(u32, 5), fapi.srsran_fapi_zig_pdsch_mac_trans_type(1, 5, 1, 1, 1));
    var cs: u32 = 0;
    var bw: u32 = 0;
    fapi.srsran_fapi_zig_pdsch_mac_coreset_params(3, 7, 24, 100, 1, &cs, &bw);
    try std.testing.expectEqual(@as(u32, 7), cs);
    try std.testing.expectEqual(@as(u32, 24), bw);
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_vrb_mapping_mac_to_fapi(2));
    try std.testing.expectEqual(@as(u32, 2), fapi.srsran_fapi_zig_vrb_mapping_mac_to_fapi(4));
    var bytes: [4]u8 = undefined;
    fapi.srsran_fapi_zig_pack_rbg_bitmap(0b1011, 4, &bytes, 4);
    try std.testing.expectEqual(@as(u8, 0b1011), bytes[0]);
    try std.testing.expectEqual(@as(u8, 0), bytes[1]);
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_bits_per_symbol(0));
    try std.testing.expectEqual(@as(u32, 4), fapi.srsran_fapi_zig_bits_per_symbol(4));
    try std.testing.expectEqual(@as(u32, 2), fapi.srsran_fapi_zig_ldpc_base_graph(0.5, 3000));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_ldpc_base_graph(0.7, 3000));
}

test "FAPI adaptor power offset SS conversion" {
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_power_offset_ss_from_db(-3));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_power_offset_ss_from_db(0));
    try std.testing.expectEqual(@as(u32, 2), fapi.srsran_fapi_zig_power_offset_ss_from_db(3));
    try std.testing.expectEqual(@as(u32, 3), fapi.srsran_fapi_zig_power_offset_ss_from_db(6));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_power_offset_ss_from_db(1));
}

test "FAPI adaptor PUSCH FAPI-to-PHY conversion" {
    var in = std.mem.zeroes(fapi.PuschPhyConfig);
    in.sfn = 3;
    in.slot = 4;
    in.scs = 1;
    in.bwp_size = 100;
    in.qam_mod_order = 2;
    in.target_code_rate_tenths = 193;
    in.transform_precoding = 1;
    in.pusch_dmrs_identity = 5;
    in.nscid = 1;
    in.tx_direct_current_location = 1200;
    in.rb_bitmap[0] = 0b110;
    in.pusch_data_present = 1;
    in.rv_index = 3;
    in.ldpc_base_graph = 1;
    in.new_data = 1;
    in.harq_process_id = 7;
    in.tb_size = 5000;
    in.uci_present = 1;
    in.harq_ack_bit_length = 9;
    in.csi_part1_bit_length = 11;
    in.alpha_scaling = 1;
    in.flags_csi_part2 = 1;
    var out: fapi.PuschPhyConfig = undefined;
    fapi.srsran_fapi_zig_convert_pusch_fapi_to_phy(&in, &out);
    try std.testing.expectEqual(@as(u32, 0), out.out_dmrs_kind);
    try std.testing.expectEqual(@as(u32, 1), out.out_n_scid);
    try std.testing.expectEqual(@as(u32, 1), out.out_has_dc_position);
    try std.testing.expectEqual(@as(u32, 1200), out.out_dc_position);
    try std.testing.expectEqual(@as(u32, 0b110), out.out_rb_bitmap_words[0]);
    try std.testing.expectEqual(@as(u32, 1), out.out_codeword_present);
    try std.testing.expectEqual(@as(u32, 9), out.out_nof_harq_ack);
    try std.testing.expectEqual(@as(f32, 0.65), out.out_alpha_scaling);
    try std.testing.expectEqual(@as(u32, 1), out.out_csi_part2_present);
    try std.testing.expectApproxEqAbs(@as(f32, 19.3), out.out_target_code_rate, 0.001);
}

test "FAPI adaptor PUCCH conversions" {
    var in = std.mem.zeroes(fapi.PucchPhyConfig);
    in.format_type = 2;
    in.nid_pucch_hopping = 11;
    in.nid_pucch_scrambling = 22;
    in.nid0_pucch_dmrs_scrambling = 33;
    in.sr_bit_len = 1;
    in.bit_len_harq = 7;
    in.csi_part1_bit_length = 9;
    in.intra_slot_frequency_hopping = 1;
    in.second_hop_prb = 5;
    var out: fapi.PucchPhyConfig = undefined;
    fapi.srsran_fapi_zig_convert_pucch_fapi_to_phy(&in, &out);
    try std.testing.expectEqual(@as(u32, 22), out.out_n_id);
    try std.testing.expectEqual(@as(u32, 33), out.out_n_id_0);
    try std.testing.expectEqual(@as(u32, 1), out.out_sr_opportunity);
    try std.testing.expectEqual(@as(u32, 1), out.out_second_hop_present);
    try std.testing.expectEqual(@as(u32, 5), out.out_second_hop_prb);
    try std.testing.expectEqual(@as(u32, 7), out.out_nof_harq_ack);
    try std.testing.expectEqual(@as(u32, 9), out.out_nof_csi_part1);

    var min = std.mem.zeroes(fapi.PucchMacConfig);
    min.format_type = 4;
    min.sr_bits = 3;
    min.second_hop_start = 12;
    min.second_hop_length = 4;
    min.f4_orthog_seq_idx = 2;
    var mout: fapi.PucchMacConfig = undefined;
    fapi.srsran_fapi_zig_convert_pucch_mac_to_fapi(&min, &mout);
    try std.testing.expectEqual(@as(u32, 1), mout.out_intra_slot_frequency_hopping);
    try std.testing.expectEqual(@as(u32, 12), mout.out_second_hop_prb);
    try std.testing.expectEqual(@as(u32, 3), mout.out_sr_bits);
    try std.testing.expectEqual(@as(u32, 3), mout.out_m0);
}

test "M11 P4 FAPI helpers" {
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_p4_decorator_mode(0, 0));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_decorator_mode(1, 0));
    try std.testing.expectEqual(@as(u32, 2), fapi.srsran_fapi_zig_p4_decorator_mode(0, 1));
    try std.testing.expectEqual(@as(u32, 3), fapi.srsran_fapi_zig_p4_decorator_mode(1, 1));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_ptr_valid(&fapi.SlotInfo{ .sfn = 0, .slot = 0 }));
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_p4_ptr_valid(null));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_factory_enabled());
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_nonzero_u32(3));
    try std.testing.expectEqual(@as(f32, 0.5), fapi.srsran_fapi_zig_p4_sinr_to_db(250));
    try std.testing.expectEqual(@as(f32, 0), fapi.srsran_fapi_zig_p4_rsrp_to_dbm(1280));
    try std.testing.expectEqual(@as(f32, 0), fapi.srsran_fapi_zig_p4_rssi_to_dbm(140000));
    try std.testing.expectEqual(@as(u32, 5_000_000), fapi.srsran_fapi_zig_p4_slots_ahead_ns(10, 2));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_csi_start_rb_aligned(8));
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_p4_csi_start_rb_aligned(9));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_reg_bundle_size_valid(1, 3, 6));
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_p4_reg_bundle_size_valid(1, 3, 2));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_reg_bundle_size_valid(0, 3, 6));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_pdsch_dmrs_add_pos_valid(8));
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_p4_pdsch_dmrs_add_pos_valid(5));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_or_flags(0, 1));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_prach_start_preamble_linked(3, 3));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_pusch_dmrs_symbols_valid(1, 1));
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_p4_pusch_dmrs_symbols_valid(1, 0));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_srs_comb_size_valid(4));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_pdsch_cw_is_first(0));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_csi_type_supported(0, 1));
    try std.testing.expectEqual(@as(f32, 2.5), fapi.srsran_fapi_zig_p4_prs_power_offset_or_zero(1, 2.5));
    try std.testing.expectEqual(@as(f32, 0), fapi.srsran_fapi_zig_p4_prs_power_offset_or_zero(0, 2.5));
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_p4_precoding_ports_case(1));
    try std.testing.expectEqual(@as(u32, 2), fapi.srsran_fapi_zig_p4_precoding_ports_case(4));
    try std.testing.expectEqual(@as(u32, 3), fapi.srsran_fapi_zig_p4_precoding_ports_case(3));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_index_exceeds(4, 4));
    try std.testing.expectEqual(@as(u32, 3), fapi.srsran_fapi_zig_p4_next_offset(2));
    try std.testing.expectEqual(@as(u32, 7), fapi.srsran_fapi_zig_p4_add_offset(5, 2));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_ta_is_negative(-0.5));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_slot_diff_above_ahead(5, 4));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_slot_diff_current_or_past(0));
    try std.testing.expectEqual(@as(u32, 1), fapi.srsran_fapi_zig_p4_eq_u32(4, 4));
    try std.testing.expectEqual(@as(u32, 0), fapi.srsran_fapi_zig_p4_zero_u32());
    try std.testing.expectEqual(@as(u32, 3), fapi.srsran_fapi_zig_p4_div_u32(9, 3));
    try std.testing.expectEqual(@as(f32, 1), fapi.srsran_fapi_zig_p4_snr_to_db(130));
}
