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
