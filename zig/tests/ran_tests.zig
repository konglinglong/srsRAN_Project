const std = @import("std");
const ran = @import("ran");

test "tbs scaling table and calculation basics" {
    try std.testing.expectEqual(@as(f32, 1.0), ran.srsran_ran_zig_tbs_scaling_factor(0));
    try std.testing.expectEqual(@as(f32, 0.5), ran.srsran_ran_zig_tbs_scaling_factor(1));
    try std.testing.expectEqual(@as(f32, 0.25), ran.srsran_ran_zig_tbs_scaling_factor(2));
    try std.testing.expectEqual(@as(c_uint, 24), ran.srsran_ran_zig_tbs_table_find(1));
    try std.testing.expectEqual(@as(c_uint, 32), ran.srsran_ran_zig_tbs_table_find(25));
    try std.testing.expectEqual(@as(c_uint, 3824), ran.srsran_ran_zig_tbs_table_find(3824));
}

test "sliv and resource allocation frequency roundtrip" {
    var n: c_uint = 24;
    while (n <= 96) : (n += 24) {
        var start: c_uint = 0;
        while (start < n) : (start += 1) {
            var length: c_uint = 1;
            while (length <= n - start) : (length += 1) {
                const riv = ran.srsran_ran_zig_ra_frequency_type1_get_riv(n, start, length);
                var out_start: c_uint = 0;
                var out_len: c_uint = 0;
                ran.srsran_ran_zig_ra_frequency_type1_from_riv(n, riv, &out_start, &out_len);
                try std.testing.expectEqual(start, out_start);
                try std.testing.expectEqual(length, out_len);
            }
        }
    }
    const special = ran.srsran_ran_zig_ra_frequency_type1_special_get_riv(24, 52, 8, 16);
    try std.testing.expectEqual(@as(c_uint, 24 * (8 - 1) + 4), special);
}

test "prach frequency mapping and cyclic shifts tables" {
    var rb: c_uint = 0;
    var kbar: c_uint = 0;
    ran.srsran_ran_zig_prach_frequency_mapping(4, 0, &rb, &kbar);
    try std.testing.expectEqual(@as(c_uint, 6), rb);
    try std.testing.expectEqual(@as(c_uint, 7), kbar);
    ran.srsran_ran_zig_prach_frequency_mapping(3, 2, &rb, &kbar);
    try std.testing.expectEqual(@as(c_uint, 24), rb);
    try std.testing.expectEqual(@as(c_uint, 2), kbar);
    ran.srsran_ran_zig_prach_frequency_mapping(6, 0, &rb, &kbar);
    try std.testing.expectEqual(@as(c_uint, 0), rb);
    try std.testing.expectEqual(@as(c_uint, 0), kbar);

    try std.testing.expectEqual(@as(u16, 0), ran.srsran_ran_zig_prach_cyclic_shifts(0, 0, 0));
    try std.testing.expectEqual(@as(u16, 69), ran.srsran_ran_zig_prach_cyclic_shifts(0, 0, 15));
    try std.testing.expectEqual(@as(u16, 430), ran.srsran_ran_zig_prach_cyclic_shifts(0, 1, 0));
    try std.testing.expectEqual(@as(u16, 419), ran.srsran_ran_zig_prach_cyclic_shifts(4, 0, 15));
}

test "beta offsets and five qi mapping" {
    try std.testing.expectEqual(@as(f32, 126.0), ran.srsran_ran_zig_beta_harq_ack(15));
    try std.testing.expectEqual(@as(f32, 1.125), ran.srsran_ran_zig_beta_csi(0));
    var out: ran.QosMapping = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_five_qi_lookup(5, &out));
    try std.testing.expectEqual(@as(c_int, 1), out.res_type);
    try std.testing.expectEqual(@as(u8, 10), out.priority);
    try std.testing.expectEqual(@as(u8, 0), out.has_average_window);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_five_qi_lookup(255, &out));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_five_qi_lookup(82, &out));
    try std.testing.expectEqual(@as(u8, 1), out.has_max_data_burst_volume);
    try std.testing.expectEqual(@as(u16, 255), out.max_data_burst_volume);
}

test "pucch format2 payload and prb helpers" {
    try std.testing.expectEqual(@as(c_uint, 1), ran.srsran_ran_zig_pucch_format2_max_nof_prbs(5, 2, 0.25));
    try std.testing.expectEqual(@as(c_uint, 2), ran.srsran_ran_zig_pucch_format2_nof_prbs(11, 16, 2, 0.25));
    try std.testing.expectEqual(@as(c_uint, 11), ran.srsran_ran_zig_pucch_format2_max_payload(1, 2, 0.35));
    try std.testing.expectEqual(@as(c_uint, 22), ran.srsran_ran_zig_pucch_format2_max_payload(3, 2, 0.35));
}

test "pdcch candidate search space helpers" {
    var out: [8]u8 = undefined;
    const common_len = ran.srsran_ran_zig_pdcch_candidates_common_ss(&out, out.len, 4, 4, 24);
    try std.testing.expectEqual(@as(usize, 4), common_len);
    try std.testing.expectEqualSlices(u8, &.{ 0, 4, 12, 16 }, out[0..4]);

    var ue_out: [8]u8 = undefined;
    const ue_len = ran.srsran_ran_zig_pdcch_candidates_ue_ss(&ue_out, ue_out.len, 2, 4, 24, 0, 0x1234, 3);
    try std.testing.expectEqual(@as(usize, 4), ue_len);
}

test "MCS tables and PBCH MIB packing" {
    var mcs: ran.McsConfig = undefined;
    ran.srsran_ran_zig_pdsch_mcs_config(0, 0, &mcs);
    try std.testing.expectEqual(@as(u8, 2), mcs.modulation);
    try std.testing.expectEqual(@as(f32, 120.0), mcs.target_code_rate);
    ran.srsran_ran_zig_pusch_mcs_config(0, 0, 1, 0, &mcs);
    try std.testing.expectEqual(@as(u8, 2), mcs.modulation);
    try std.testing.expectEqual(@as(f32, 120.0), mcs.target_code_rate);
    ran.srsran_ran_zig_pusch_mcs_config(0, 0, 1, 1, &mcs);
    try std.testing.expectEqual(@as(u8, 0), mcs.modulation);
    try std.testing.expectEqual(@as(f32, 240.0), mcs.target_code_rate);

    const timing = ran.srsran_ran_zig_pbch_timing_pack(0x2a, 1, 0x20, 0x15, 64);
    try std.testing.expectEqual(@as(u8, 0xac), timing);
    const mib = ran.srsran_ran_zig_pbch_mib_pack(0x2a, 1, 0x05, 1, 0xab, 0, 1);
    try std.testing.expectEqual(@as(u32, 0x055d5c00), mib);
    const both = ran.srsran_ran_zig_pbch_mib_and_timing_pack(0x2a, 1, 0x20, 0x15, 64, 1, 1, 0xab, 0, 1);
    try std.testing.expectEqual(mib | timing, both);
}

test "CSI-RS mapping and DLSCH/ULSCH helpers" {
    try std.testing.expectEqual(@as(c_uint, 4), ran.srsran_ran_zig_csi_rs_resource_mapping_row_number(4, 2, 1, 3, 4));
    try std.testing.expectEqual(@as(c_uint, 6), ran.srsran_ran_zig_csi_rs_resource_mapping_row_number(8, 2, 1, 6, 4));
    try std.testing.expectEqual(@as(c_uint, 7), ran.srsran_ran_zig_csi_rs_resource_mapping_row_number(8, 2, 1, 6, 2));
    try std.testing.expectEqual(@as(c_uint, 32), ran.srsran_ran_zig_csi_rs_nof_ports(18));
    try std.testing.expectEqual(@as(c_uint, 4), ran.srsran_ran_zig_csi_rs_bitpos_scale(4));

    var dl: ran.DlschResult = undefined;
    ran.srsran_ran_zig_dlsch_calculate(24, 14, 2, 1, 6, 2, 6, 1, &dl);
    try std.testing.expectEqual(@as(u32, 24 * (14 * 12 - 2 * 1 * 6) * 2 * 6), dl.nof_dl_sch_bits);
    try std.testing.expectEqual(@as(u32, 14 * 6), dl.nof_dc_overlap_bits);

    var ul: ran.UlschResult = undefined;
    ran.srsran_ran_zig_ulsch_calculate(0, 0, 0, 0, 0, 0.5, 1.0, 1.0, 1.0, 24, 0, 14, (1 << 2) | (1 << 11), 1, 6, 2, 6, 0.5, 0, &ul);
    try std.testing.expectEqual(@as(u32, 0), ul.nof_ul_sch_bits);
    try std.testing.expectEqual(@as(u32, 0), ul.nof_harq_ack_re);
    try std.testing.expectEqual(@as(u32, 0), ul.nof_csi_part1_re);
}

test "CSI-RS pattern rows and masks" {
    var cfg = ran.CsiRsPatternConfig{
        .start_rb = 3,
        .nof_rb = 24,
        .row = 1,
        .symbol_l0 = 5,
        .k_ref_count = 1,
        .k_ref = .{ 2, 0, 0, 0, 0, 0, 0, 0 },
        .cdm = 0,
        .density = 3,
    };
    var out: ran.CsiRsPatternResult = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_rs_pattern(&cfg, &out));
    try std.testing.expectEqual(@as(u32, 3), out.rb_begin);
    try std.testing.expectEqual(@as(u32, 27), out.rb_end);
    try std.testing.expectEqual(@as(u32, 1), out.nof_ports);
    try std.testing.expectEqual(@as(u16, 1 << 5), out.symbol_mask[0]);
    try std.testing.expectEqual(@as(u16, (1 << 2) | (1 << 6) | (1 << 10)), out.re_mask[0]);

    cfg = .{
        .start_rb = 4,
        .nof_rb = 24,
        .row = 4,
        .symbol_l0 = 5,
        .k_ref_count = 1,
        .k_ref = .{ 2, 0, 0, 0, 0, 0, 0, 0 },
        .cdm = 1,
        .density = 2,
    };
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_rs_pattern(&cfg, &out));
    try std.testing.expectEqual(@as(u32, 4), out.nof_ports);
    try std.testing.expectEqual(@as(u16, (1 << 2) | (1 << 3)), out.re_mask[0]);
    try std.testing.expectEqual(@as(u16, 1 << 5), out.symbol_mask[3]);

    cfg.start_rb = 3;
    cfg.row = 2;
    cfg.k_ref[0] = 2;
    cfg.cdm = 0;
    cfg.density = 0;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_rs_pattern(&cfg, &out));
    try std.testing.expectEqual(@as(u32, 2), out.rb_stride);
    try std.testing.expectEqual(@as(u32, 4), out.rb_begin);
}

test "GSCN band checks, conversions and SSB mapping helpers" {
    var first: c_uint = 0;
    var last: c_uint = 0;
    var step: c_uint = 0;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_gscn_band_check(7711, 78, 1, 100, &first, &last, &step));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_gscn_band_check(7700, 78, 1, 100, &first, &last, &step));
    try std.testing.expectEqual(@as(c_uint, 7711), first);
    try std.testing.expectEqual(@as(c_uint, 8051), last);
    try std.testing.expectEqual(@as(c_uint, 1), step);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_gscn_band_check(8996, 46, 0, 100, &first, &last, &step));
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_gscn_band_check(8997, 46, 0, 100, &first, &last, &step));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_gscn_band_check(8480, 79, 1, 40, &first, &last, &step));

    const ss_ref = ran.srsran_ran_zig_ss_ref_from_gscn(7711);
    var gscn: c_uint = 0;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_gscn_from_ss_ref(ss_ref, &gscn));
    try std.testing.expectEqual(@as(c_uint, 7711), gscn);

    var len: usize = 0;
    const ptr = ran.srsran_ran_zig_gscn_special_raster(46, 0, &len).?;
    try std.testing.expectEqual(@as(usize, 32), len);
    try std.testing.expectEqual(@as(c_uint, 8996), ptr[0]);

    try std.testing.expectEqual(@as(c_uint, 12), ran.srsran_ran_zig_ssb_crbs_start(2, 24));
    try std.testing.expectEqual(@as(u8, 64), ran.srsran_ran_zig_ssb_l_max(3, 700000, 0));
    try std.testing.expectEqual(@as(u8, 8), ran.srsran_ran_zig_ssb_l_max(2, 400000, 0));
    try std.testing.expectEqual(@as(u8, 4), ran.srsran_ran_zig_ssb_l_max(2, 400000, 1));
}

test "SSB frequency position generator basic raster advance" {
    var n_raster: u32 = 1518;
    var m_raster: u32 = 0;
    var gscn_idx: usize = 0;
    var out: ran.SsbLocationResult = undefined;
    const point_a_hz: f64 = 1820320000.0;
    const bw_ub_hz: f64 = 1829679999.0;
    const res = ran.srsran_ran_zig_ssb_next_location(365000, 3, 52, 0, 0, 0, point_a_hz, bw_ub_hz, &n_raster, &m_raster, &gscn_idx, &out);
    try std.testing.expectEqual(@as(c_int, 1), res);
    try std.testing.expectEqual(@as(u8, 1), out.valid);
    try std.testing.expectEqual(@as(u32, 5), out.offset_to_point_a);
    try std.testing.expectEqual(@as(u32, 2), out.k_ssb);
}

test "band helper core raster and duplex queries" {
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_band_duplex(78));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_duplex(3));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_band_is_paired(3));
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_band_ssb_pattern(78, 1));
    try std.testing.expectEqual(@as(u32, 64), ran.srsran_ran_zig_band_ssb_l_max(257, 3, 2100000));
    const f = ran.srsran_ran_zig_band_arfcn_to_freq(365000);
    try std.testing.expectEqual(@as(f64, 1825.0e6), f);
    try std.testing.expectEqual(@as(c_uint, 365000), ran.srsran_ran_zig_band_freq_to_arfcn(f));
    const pa = ran.srsran_ran_zig_band_abs_point_a(f, 52, 0, 0);
    try std.testing.expectEqual(f, ran.srsran_ran_zig_band_f_ref_from_point_a(pa, 52, 0, 0));
    try std.testing.expectEqual(@as(c_uint, 273), ran.srsran_ran_zig_band_n_rbs_from_bw(100, 1, 0));
    try std.testing.expectEqual(@as(c_uint, 1), ran.srsran_ran_zig_band_from_dl_arfcn(430000));
    try std.testing.expectEqual(@as(c_uint, 650000), ran.srsran_ran_zig_band_ul_arfcn_from_dl(650000, 78));
    try std.testing.expectEqual(@as(c_uint, 346000), ran.srsran_ran_zig_band_ul_arfcn_from_dl(365000, 3));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_band_for_shared_spectrum(46));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_band_is_ntn(255));
}

test "DCI packing helpers produce MSB-first bitstreams" {
    var buf: [32]u8 = undefined;
    var nbits: usize = 0;
    ran.srsran_ran_zig_dci_rar_pack(&buf, &nbits, 1, 0x1234, 5, 0xa, 3, 1);
    try std.testing.expectEqual(@as(usize, 27), nbits);
    try std.testing.expectEqual(@as(u8, 0xa4), buf[0]);
    try std.testing.expectEqual(@as(u8, 0x68), buf[1]);
    try std.testing.expectEqual(@as(u8, 0xb4), buf[2]);
    try std.testing.expectEqual(@as(u8, 0xe0), buf[3]);

    const fb = ran.srsran_ran_zig_log2_ceil(24 * 25 / 2);
    ran.srsran_ran_zig_dci_1_0_si_rnti_pack(&buf, &nbits, 24, 0x1234, 5, 1, 0xa, 2, 1);
    try std.testing.expectEqual(@as(usize, fb + 28), nbits);
    try std.testing.expectEqual(@as(usize, 9), fb);
}

test "DCI generic field list packing" {
    var out: [32]u8 = undefined;
    var nbits: usize = 0;
    const fields = [_]ran.DciField{
        .{ .value = 0b101, .width = 3, .present = 1 },
        .{ .value = 0b11, .width = 2, .present = 0 },
        .{ .value = 0b10, .width = 2, .present = 1 },
    };
    ran.srsran_ran_zig_dci_pack_fields(&fields, fields.len, &out, &nbits);
    try std.testing.expectEqual(@as(usize, 5), nbits);
    try std.testing.expectEqual(@as(u8, 0b10110000), out[0]);
}

test "special band ARFCN validation helpers" {
    var f: c_uint = 0;
    var l: c_uint = 0;
    var st: c_uint = 0;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_validate_n28(155608, 40, 1, &f, &l, &st));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_validate_n46(782000, 10));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_band_validate_n46(782001, 10));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_validate_n96(797000, 20));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_validate_n102(797000, 20));
    try std.testing.expectEqual(@as(c_int, 3), ran.srsran_ran_zig_band_validate_n102(1, 20));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_validate_n90(499200, 1));
}

test "DCI size alignment common fallback and invalid BWP indicator" {
    var cfg = std.mem.zeroes(ran.DciSizeConfig);
    cfg.ul_bwp_initial_bw = 25;
    cfg.dl_bwp_initial_bw = 25;
    cfg.ul_bwp_active_bw = 25;
    cfg.dl_bwp_active_bw = 25;
    cfg.dci_0_0_and_1_0_ue_ss = 1;
    cfg.nof_ul_time_domain_res = 16;
    cfg.nof_dl_time_domain_res = 16;
    var out: ran.DciSizes = undefined;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_dci_sizes(&cfg, &out));
    try std.testing.expectEqual(@as(u32, 37), out.format1_0_common_size.total);
    try std.testing.expectEqual(@as(u32, 37), out.format0_0_common_size.total);
    try std.testing.expectEqual(@as(u32, 8), out.format0_0_common_size.padding_incl_ul_sul);
    try std.testing.expectEqual(@as(u32, 1), out.has_format0_0_ue_size);
    try std.testing.expectEqual(@as(u32, 37), out.format0_0_ue_size.total);
    try std.testing.expectEqual(@as(u32, 8), out.format0_0_ue_size.padding_incl_ul_sul);
    try std.testing.expectEqual(@as(u32, 0), out.has_format0_1_ue_size);

    cfg.nof_ul_bwp_rrc = 10;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_dci_sizes(&cfg, &out));
    cfg.dci_0_1_and_1_1_ue_ss = 1;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_dci_sizes(&cfg, &out));
}

test "general DL and UL ARFCN raster validation" {
    var f: c_uint = 0;
    var l: c_uint = 0;
    var st: c_uint = 0;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_validate_dl_arfcn(78, 620000, 1, &f, &l, &st));
    try std.testing.expectEqual(@as(c_uint, 620000), f);
    try std.testing.expectEqual(@as(c_uint, 653332), l);
    try std.testing.expectEqual(@as(c_uint, 2), st);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_band_validate_dl_arfcn(78, 620001, 1, &f, &l, &st));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_validate_dl_arfcn(1, 422000, 0, &f, &l, &st));
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_band_validate_dl_arfcn(999, 422000, 0, &f, &l, &st));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_validate_ul_arfcn(1, 384000, &f, &l, &st));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_band_validate_ul_arfcn(78, 620000, &f, &l, &st));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_band_validate_ul_arfcn(70, 338000, &f, &l, &st));
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_band_validate_ul_arfcn(1, 384001, &f, &l, &st));
}

test "M11 TDD UL/DL active symbol and next-slot helpers" {
    const cfg = ran.TddConfig{
        .p1_period_slots = 10,
        .p1_dl_slots = 2,
        .p1_dl_symbols = 6,
        .p1_ul_slots = 3,
        .p1_ul_symbols = 4,
        .has_p2 = 0,
        .p2_period_slots = 0,
        .p2_dl_slots = 0,
        .p2_dl_symbols = 0,
        .p2_ul_slots = 0,
        .p2_ul_symbols = 0,
    };
    try std.testing.expectEqual(@as(u32, 14), ran.srsran_ran_zig_tdd_nof_active_symbols(&cfg, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 6), ran.srsran_ran_zig_tdd_nof_active_symbols(&cfg, 2, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_tdd_nof_active_symbols(&cfg, 3, 0, 1));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_tdd_nof_active_symbols(&cfg, 6, 0, 0));
    try std.testing.expectEqual(@as(u32, 14), ran.srsran_ran_zig_tdd_nof_active_symbols(&cfg, 9, 0, 0));
    try std.testing.expectEqual(@as(u32, 12), ran.srsran_ran_zig_tdd_nof_active_symbols(&cfg, 0, 1, 1));

    var slot: u32 = 999;
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_tdd_find_next(&cfg, 0, 3, &slot));
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_tdd_find_next(&cfg, 0, 2, &slot));
    try std.testing.expectEqual(@as(u32, 2), slot);
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_tdd_find_next(&cfg, 1, 0, &slot));
    try std.testing.expectEqual(@as(u32, 0), slot);
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_tdd_find_next(&cfg, 2, 4, &slot));
    try std.testing.expectEqual(@as(u32, 6), slot);
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_tdd_find_next(&cfg, 3, 7, &slot));
    try std.testing.expectEqual(@as(u32, 7), slot);
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_tdd_find_next(&cfg, 3, 10, &slot));

    var cfg2 = cfg;
    cfg2.has_p2 = 1;
    cfg2.p2_period_slots = 10;
    cfg2.p2_dl_slots = 1;
    cfg2.p2_dl_symbols = 0;
    cfg2.p2_ul_slots = 2;
    cfg2.p2_ul_symbols = 0;
    try std.testing.expectEqual(@as(u32, 14), ran.srsran_ran_zig_tdd_nof_active_symbols(&cfg2, 10, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_tdd_nof_active_symbols(&cfg2, 11, 0, 1));
    try std.testing.expectEqual(@as(u32, 14), ran.srsran_ran_zig_tdd_nof_active_symbols(&cfg2, 18, 0, 0));
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_tdd_find_next(&cfg2, 1, 3, &slot));
    try std.testing.expectEqual(@as(u32, 10), slot);
}

test "M11 PDCCH CCE to PRB mapping helpers" {
    var out = [_]u16{ 0, 0, 0, 0, 0, 0, 0, 0 };
    var out_len: u32 = 0;
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_cce_to_prb_mapping_coreset0(0, 12, 2, 0, 1, 0, &out, out.len, &out_len),
    );
    try std.testing.expectEqual(@as(u32, 3), out_len);
    try std.testing.expectEqualSlices(u16, &.{ 0, 1, 2 }, out[0..3]);

    const freq = [_]u32{ 0, 1 };
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_cce_to_prb_mapping_non_interleaved(10, &freq, freq.len, 2, 2, 1, &out, out.len, &out_len),
    );
    try std.testing.expectEqual(@as(u32, 6), out_len);
    try std.testing.expectEqualSlices(u16, &.{ 13, 14, 15, 16, 17, 18 }, out[0..6]);

    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_cce_to_prb_mapping_interleaved(10, &freq, freq.len, 2, 6, 2, 0, 1, 1, &out, out.len, &out_len),
    );
    try std.testing.expectEqual(@as(u32, 3), out_len);
    try std.testing.expectEqualSlices(u16, &.{ 16, 17, 18 }, out[0..3]);

    try std.testing.expectEqual(
        @as(c_int, 1),
        ran.srsran_ran_zig_cce_to_prb_mapping_coreset0(0, 12, 0, 0, 1, 0, &out, out.len, &out_len),
    );
}

test "M11 SCH segmentation info" {
    var out: ran.SchSegmentationInfo = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_sch_segmentation_info(100, 0.5, &out));
    try std.testing.expectEqual(@as(u32, 16), out.tb_crc_size);
    try std.testing.expectEqual(@as(u32, 2), out.base_graph);
    try std.testing.expectEqual(@as(u32, 1), out.nof_cb);
    try std.testing.expectEqual(@as(u32, 20), out.lifting_size);
    try std.testing.expectEqual(@as(u32, 200), out.nof_bits_per_cb);
    try std.testing.expectEqual(@as(u32, 84), out.nof_filler_bits_per_cb);

    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_sch_segmentation_info(1000, 0.8, &out));
    try std.testing.expectEqual(@as(u32, 16), out.tb_crc_size);
    try std.testing.expectEqual(@as(u32, 1), out.base_graph);
    try std.testing.expectEqual(@as(u32, 1), out.nof_cb);
    try std.testing.expectEqual(@as(u32, 48), out.lifting_size);
    try std.testing.expectEqual(@as(u32, 1056), out.nof_bits_per_cb);
    try std.testing.expectEqual(@as(u32, 40), out.nof_filler_bits_per_cb);

    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_sch_segmentation_info(10000, 0.8, &out));
    try std.testing.expectEqual(@as(u32, 24), out.tb_crc_size);
    try std.testing.expectEqual(@as(u32, 1), out.base_graph);
    try std.testing.expectEqual(@as(u32, 2), out.nof_cb);
    try std.testing.expectEqual(@as(u32, 240), out.lifting_size);
    try std.testing.expectEqual(@as(u32, 5280), out.nof_bits_per_cb);
    try std.testing.expectEqual(@as(u32, 244), out.nof_filler_bits_per_cb);

    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_sch_segmentation_info(2000, 0.5, &out));
    try std.testing.expectEqual(@as(u32, 2), out.base_graph);
    try std.testing.expectEqual(@as(u32, 208), out.lifting_size);
    try std.testing.expectEqual(@as(u32, 2080), out.nof_bits_per_cb);
    try std.testing.expectEqual(@as(u32, 64), out.nof_filler_bits_per_cb);

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_sch_segmentation_info(100, 0.0, &out));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_sch_segmentation_info(100, 1.0, &out));
}

test "M11 SRS bandwidth configuration table lookup" {
    var out: ran.SrsBandwidthConfig = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_srs_configuration_get(0, 0, &out));
    try std.testing.expectEqual(@as(u32, 4), out.m_srs);
    try std.testing.expectEqual(@as(u32, 1), out.n);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_srs_configuration_get(8, 1, &out));
    try std.testing.expectEqual(@as(u32, 4), out.m_srs);
    try std.testing.expectEqual(@as(u32, 7), out.n);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_srs_configuration_get(32, 2, &out));
    try std.testing.expectEqual(@as(u32, 8), out.m_srs);
    try std.testing.expectEqual(@as(u32, 2), out.n);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_srs_configuration_get(63, 3, &out));
    try std.testing.expectEqual(@as(u32, 4), out.m_srs);
    try std.testing.expectEqual(@as(u32, 2), out.n);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_srs_configuration_get(0, 4, &out));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_srs_configuration_get(64, 0, &out));
}

test "M11 VRB to PRB interleaved indices" {
    var v2p = [_]u16{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    var p2v = [_]u16{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    try std.testing.expectEqual(
        @as(c_int, 1),
        ran.srsran_ran_zig_vrb_to_prb_interleaved_indices(0, 10, 5, 2, 2, 2, &v2p, v2p.len, &p2v, p2v.len),
    );
    try std.testing.expectEqualSlices(u16, &.{ 0, 1, 4, 5, 2, 3, 6, 7, 8, 9 }, v2p[0..10]);
    try std.testing.expectEqualSlices(u16, &.{ 0, 1, 4, 5, 2, 3, 6, 7, 8, 9 }, p2v[0..10]);

    try std.testing.expectEqual(
        @as(c_int, 1),
        ran.srsran_ran_zig_vrb_to_prb_interleaved_indices(10, 10, 5, 2, 2, 2, &v2p, v2p.len, &p2v, p2v.len),
    );
    try std.testing.expectEqualSlices(u16, &.{ 10, 11, 14, 15, 12, 13, 16, 17, 18, 19 }, v2p[0..10]);
    try std.testing.expectEqualSlices(
        u16,
        &.{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 1, 4, 5, 2, 3, 6, 7, 8, 9 },
        p2v[0..20],
    );

    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_vrb_to_prb_interleaved_indices(0, 10, 5, 2, 2, 2, &v2p, 9, &p2v, p2v.len),
    );
}

test "M11 PT-RS pattern calculation" {
    var p = ran.PtrsPatternParams{
        .rnti = 1,
        .dmrs_type = 1,
        .dmrs_symbol_mask = (1 << 2) | (1 << 11),
        .rb_begin = 10,
        .rb_count = 12,
        .time_start = 0,
        .time_stop = 14,
        .freq_density = 2,
        .time_density = 4,
        .re_offset = 0,
        .nof_ports = 2,
    };
    var r: ran.PtrsPatternResult = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_ptrs_pattern(&p, &r));
    try std.testing.expectEqual(@as(u32, 11), r.rb_begin);
    try std.testing.expectEqual(@as(u32, 22), r.rb_end);
    try std.testing.expectEqual(@as(u32, 2), r.rb_stride);
    try std.testing.expectEqual(@as(u32, 2), r.nof_re_offsets);
    try std.testing.expectEqual(@as(u8, 0), r.re_offset[0]);
    try std.testing.expectEqual(@as(u8, 2), r.re_offset[1]);
    try std.testing.expectEqual(@as(u32, (1 << 0) | (1 << 6) | (1 << 10)), r.symbol_mask);

    p.dmrs_type = 2;
    p.nof_ports = 6;
    p.re_offset = 3;
    p.rb_begin = 0;
    p.rb_count = 5;
    p.rnti = 3;
    p.freq_density = 4;
    p.time_density = 2;
    p.dmrs_symbol_mask = 0;
    p.time_stop = 8;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_ptrs_pattern(&p, &r));
    try std.testing.expectEqual(@as(u32, 0), r.rb_begin);
    try std.testing.expectEqual(@as(u32, 5), r.rb_end);
    try std.testing.expectEqual(@as(u32, 4), r.rb_stride);
    try std.testing.expectEqual(@as(u32, 6), r.nof_re_offsets);
    try std.testing.expectEqualSlices(u8, &.{ 7, 0, 9, 2, 11, 4 }, r.re_offset[0..6]);
    try std.testing.expectEqual(@as(u32, (1 << 0) | (1 << 2) | (1 << 4) | (1 << 6)), r.symbol_mask);

    p.nof_ports = 7;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_ptrs_pattern(&p, &r));
}

test "M11 Type0-PDCCH CSS occasions and n0" {
    var occ: ran.Type0CssOccasion = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_type0_css_occasions_get_pattern1(0, 1, 2, &occ));
    try std.testing.expectEqual(@as(f64, 0), occ.offset);
    try std.testing.expectEqual(@as(f64, 0.5), occ.m);
    try std.testing.expectEqual(@as(u32, 2), occ.nof_start_symbols);
    try std.testing.expectEqual(@as(u32, 0), occ.start_symbol[0]);
    try std.testing.expectEqual(@as(u32, 2), occ.start_symbol[1]);

    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_type0_css_occasions_get_pattern1(0, 11, 2, &occ));
    try std.testing.expectEqual(@as(f64, 0), occ.offset);
    try std.testing.expectEqual(@as(f64, 1.0), occ.m);
    try std.testing.expectEqual(@as(u32, 1), occ.nof_start_symbols);
    try std.testing.expectEqual(@as(u32, 2), occ.start_symbol[0]);

    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_type0_css_occasions_get_pattern1(1, 3, 2, &occ));
    try std.testing.expectEqual(@as(f64, 2.5), occ.offset);
    try std.testing.expectEqual(@as(f64, 0.5), occ.m);
    try std.testing.expectEqual(@as(u32, 2), occ.nof_start_symbols);
    try std.testing.expectEqual(@as(u32, 0), occ.start_symbol[0]);
    try std.testing.expectEqual(@as(u32, 7), occ.start_symbol[1]);

    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_type0_css_occasions_get_pattern1(1, 8, 2, &occ));
    try std.testing.expectEqual(@as(f64, 5.0), occ.offset);
    try std.testing.expectEqual(@as(f64, 0.5), occ.m);
    try std.testing.expectEqual(@as(u32, 2), occ.nof_start_symbols);
    try std.testing.expectEqual(@as(u32, 0), occ.start_symbol[0]);
    try std.testing.expectEqual(@as(u32, 2), occ.start_symbol[1]);

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_type0_css_occasions_get_pattern1(0, 16, 2, &occ));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_type0_css_occasions_get_pattern1(1, 14, 2, &occ));

    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_type0_pdcch_css_n0_is_even_frame(0, 1.0, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_get_type0_pdcch_css_n0(0, 1.0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_get_type0_pdcch_css_n0(0, 0.5, 1, 3));
    try std.testing.expectEqual(@as(u32, 9), ran.srsran_ran_zig_get_type0_pdcch_css_n0(2, 0.5, 0, 15));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_type0_pdcch_css_n0_is_even_frame(5, 1.0, 1, 15));
    try std.testing.expectEqual(@as(u32, 25), ran.srsran_ran_zig_get_type0_pdcch_css_n0(5, 1.0, 1, 15));
}

test "M11 Type0-PDCCH CSS CORESET config" {
    var prm = ran.PdcchCoresetParams{
        .ssb_scs = 0,
        .pdcch_scs = 0,
        .min_bw = 0,
        .is_for_shared_spectrum = 0,
        .is_40mhz_min_ch_bw_equivalent = 0,
        .coreset_zero_index = 0,
        .subcarrier_offset = 0,
    };
    var d: ran.PdcchCoresetDescription = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_pdcch_type0_css_coreset_get(&prm, &d));
    try std.testing.expectEqual(@as(u8, 0), d.pattern);
    try std.testing.expectEqual(@as(u8, 24), d.nof_rb_coreset);
    try std.testing.expectEqual(@as(u8, 2), d.nof_symb_coreset);
    try std.testing.expectEqual(@as(i8, 0), d.offset);

    prm.coreset_zero_index = 6;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_pdcch_type0_css_coreset_get(&prm, &d));
    try std.testing.expectEqual(@as(u8, 48), d.nof_rb_coreset);
    try std.testing.expectEqual(@as(u8, 1), d.nof_symb_coreset);
    try std.testing.expectEqual(@as(i8, 12), d.offset);

    prm.coreset_zero_index = 15;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_pdcch_type0_css_coreset_get(&prm, &d));
    try std.testing.expectEqual(@as(u8, 3), d.pattern);

    prm.coreset_zero_index = 0;
    prm.is_for_shared_spectrum = 1;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_pdcch_type0_css_coreset_get(&prm, &d));
    try std.testing.expectEqual(@as(u8, 96), d.nof_rb_coreset);
    try std.testing.expectEqual(@as(u8, 1), d.nof_symb_coreset);
    try std.testing.expectEqual(@as(i8, 10), d.offset);

    prm.ssb_scs = 3;
    prm.pdcch_scs = 2;
    prm.min_bw = 0;
    prm.is_for_shared_spectrum = 0;
    prm.coreset_zero_index = 8;
    prm.subcarrier_offset = 1;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_pdcch_type0_css_coreset_get(&prm, &d));
    try std.testing.expectEqual(@as(u8, 1), d.pattern);
    try std.testing.expectEqual(@as(u8, 48), d.nof_rb_coreset);
    try std.testing.expectEqual(@as(u8, 1), d.nof_symb_coreset);
    try std.testing.expectEqual(@as(i8, -42), d.offset);

    prm.ssb_scs = 3;
    prm.pdcch_scs = 3;
    prm.coreset_zero_index = 4;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_pdcch_type0_css_coreset_get(&prm, &d));
    try std.testing.expectEqual(@as(u8, 2), d.pattern);
    try std.testing.expectEqual(@as(u8, 24), d.nof_rb_coreset);
    try std.testing.expectEqual(@as(u8, 2), d.nof_symb_coreset);
    try std.testing.expectEqual(@as(i8, -21), d.offset);

    prm.ssb_scs = 4;
    prm.pdcch_scs = 3;
    prm.coreset_zero_index = 6;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_pdcch_type0_css_coreset_get(&prm, &d));
    try std.testing.expectEqual(@as(u8, 1), d.pattern);
    try std.testing.expectEqual(@as(u8, 48), d.nof_rb_coreset);
    try std.testing.expectEqual(@as(u8, 1), d.nof_symb_coreset);
    try std.testing.expectEqual(@as(i8, -42), d.offset);
}

test "M11 SRS information calculation" {
    var p = ran.SrsInformationParams{
        .configuration_index = 0,
        .bandwidth_index = 0,
        .comb_size = 2,
        .sequence_id = 5,
        .cyclic_shift = 3,
        .nof_antenna_ports = 2,
        .comb_offset = 1,
        .freq_shift = 2,
        .freq_position = 0,
        .i_antenna_port = 1,
    };
    var r: ran.SrsInformationResult = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_srs_information(&p, &r));
    try std.testing.expectEqual(@as(u32, 24), r.sequence_length);
    try std.testing.expectEqual(@as(u32, 5), r.sequence_group);
    try std.testing.expectEqual(@as(u32, 0), r.sequence_number);
    try std.testing.expectEqual(@as(u32, 7), r.n_cs);
    try std.testing.expectEqual(@as(u32, 8), r.n_cs_max);
    try std.testing.expectEqual(@as(u32, 25), r.mapping_initial_subcarrier);
    try std.testing.expectEqual(@as(u32, 2), r.comb_size);

    p = .{
        .configuration_index = 1,
        .bandwidth_index = 1,
        .comb_size = 4,
        .sequence_id = 31,
        .cyclic_shift = 6,
        .nof_antenna_ports = 4,
        .comb_offset = 2,
        .freq_shift = 1,
        .freq_position = 1,
        .i_antenna_port = 1,
    };
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_srs_information(&p, &r));
    try std.testing.expectEqual(@as(u32, 12), r.sequence_length);
    try std.testing.expectEqual(@as(u32, 1), r.sequence_group);
    try std.testing.expectEqual(@as(u32, 9), r.n_cs);
    try std.testing.expectEqual(@as(u32, 12), r.n_cs_max);
    try std.testing.expectEqual(@as(u32, 60), r.mapping_initial_subcarrier);
    try std.testing.expectEqual(@as(u32, 4), r.comb_size);

    p.configuration_index = 63;
    p.bandwidth_index = 3;
    p.comb_size = 4;
    p.nof_antenna_ports = 4;
    p.freq_position = 2;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_srs_information(&p, &r));
    p.configuration_index = 64;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_srs_information(&p, &r));
}

test "M11 SearchSpace#0 configuration" {
    var p = ran.SearchSpace0Params{
        .numerology_mu = 0,
        .coreset0_nof_rb = 24,
        .coreset0_nof_symb = 2,
        .ss0_offset = 0,
        .ss0_m = 1.0,
        .ss0_start_symbol = .{ 0, 0 },
        .nof_ss0_start_symbols = 1,
    };
    var r: ran.SearchSpace0Result = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_search_space0_config(&p, &r));
    try std.testing.expectEqualSlices(u8, &.{ 0, 0, 2, 1, 0 }, r.nof_candidates[0..5]);
    try std.testing.expectEqual(@as(u32, 20), r.monitoring_slot_periodicity);
    try std.testing.expectEqual(@as(u32, 2), r.duration);
    try std.testing.expectEqualSlices(u32, &.{ 0, 1, 2, 3, 4, 5, 6, 7 }, r.monitoring_slot_offset[0..8]);
    try std.testing.expectEqualSlices(u32, &.{ 0, 0, 0, 0, 0, 0, 0, 0 }, r.monitoring_symbol[0..8]);

    p.numerology_mu = 1;
    p.ss0_m = 0.5;
    p.ss0_start_symbol = .{ 0, 2 };
    p.nof_ss0_start_symbols = 2;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_search_space0_config(&p, &r));
    try std.testing.expectEqualSlices(u8, &.{ 0, 0, 2, 1, 0 }, r.nof_candidates[0..5]);
    try std.testing.expectEqual(@as(u32, 40), r.monitoring_slot_periodicity);
    try std.testing.expectEqualSlices(u32, &.{ 0, 0, 1, 1, 2, 2, 3, 3 }, r.monitoring_slot_offset[0..8]);
    try std.testing.expectEqualSlices(u32, &.{ 0, 2, 0, 2, 0, 2, 0, 2 }, r.monitoring_symbol[0..8]);

    p.numerology_mu = 5;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_search_space0_config(&p, &r));
}

test "M11 CSI report configuration helpers" {
    var p = ran.CsiReportMeasParams{
        .has_codebook = 0,
        .report_qty_type = 0,
        .nof_ports_variant = 0,
    };
    var m: ran.CsiReportConfigMapping = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_config_from_meas(&p, &m));
    try std.testing.expectEqual(@as(u8, 0), m.pmi_codebook);
    try std.testing.expectEqual(@as(u8, 0), m.quantities);

    p.has_codebook = 1;
    p.nof_ports_variant = 0;
    p.report_qty_type = 4;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_config_from_meas(&p, &m));
    try std.testing.expectEqual(@as(u8, 1), m.pmi_codebook);
    try std.testing.expectEqual(@as(u8, 1), m.quantities);

    p.nof_ports_variant = 1;
    p.report_qty_type = 7;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_config_from_meas(&p, &m));
    try std.testing.expectEqual(@as(u8, 2), m.pmi_codebook);
    try std.testing.expectEqual(@as(u8, 2), m.quantities);

    p.nof_ports_variant = 2;
    p.report_qty_type = 2;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_config_from_meas(&p, &m));
    try std.testing.expectEqual(@as(u8, 3), m.pmi_codebook);
    try std.testing.expectEqual(@as(u8, 3), m.quantities);

    var v = ran.CsiReportConfigValidationParams{
        .nof_csi_rs_resources = 1,
        .pmi_codebook = 0,
        .ri_restriction_size = 0,
        .ri_restriction_highest = -1,
        .quantities = 0,
    };
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_config_is_valid(&v));
    v.nof_csi_rs_resources = 0;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_config_is_valid(&v));
    v.nof_csi_rs_resources = 65;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_config_is_valid(&v));
    v.nof_csi_rs_resources = 4;
    v.pmi_codebook = 3;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_config_is_valid(&v));
    v.pmi_codebook = 2;
    v.ri_restriction_size = 4;
    v.ri_restriction_highest = 3;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_config_is_valid(&v));
    v.ri_restriction_highest = 4;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_config_is_valid(&v));
    v.ri_restriction_highest = 2;
    v.ri_restriction_size = 3;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_config_is_valid(&v));
    v.ri_restriction_size = 4;
    v.quantities = 3;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_config_is_valid(&v));

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_is_pusch_configured(0));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_is_pusch_configured(1));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_is_pusch_configured(2));
}

test "M11 PUSCH antenna port and precoding info row index" {
    try std.testing.expectEqual(
        @as(u32, 0),
        ran.srsran_ran_zig_get_pusch_antenna_port_mapping_row_index(1),
    );
    try std.testing.expectEqual(
        @as(u32, 2),
        ran.srsran_ran_zig_get_pusch_antenna_port_mapping_row_index(0),
    );
    try std.testing.expectEqual(@as(u32, 7), ran.srsran_ran_zig_get_pusch_precoding_info_row_index(7));
    try std.testing.expectEqual(@as(u32, 27), ran.srsran_ran_zig_get_pusch_precoding_info_row_index(27));
}

test "M11 PRACH preamble information" {
    var info: ran.PrachPreambleInfo = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_prach_preamble_long_info(1, &info));
    try std.testing.expectEqual(@as(u32, 839), info.sequence_length);
    try std.testing.expectEqual(@as(u32, 4), info.scs);
    try std.testing.expectEqual(@as(u32, 2), info.nof_symbols);
    try std.testing.expectEqual(@as(u32, 21024), info.cp_kappa);
    try std.testing.expectEqual(@as(u8, 1), info.support_restricted_sets);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_prach_preamble_long_info(4, &info));

    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_prach_preamble_short_info(4, 1, 0, &info));
    try std.testing.expectEqual(@as(u32, 139), info.sequence_length);
    try std.testing.expectEqual(@as(u32, 1), info.scs);
    try std.testing.expectEqual(@as(u32, 2), info.nof_symbols);
    try std.testing.expectEqual(@as(u32, 144), info.cp_kappa);
    try std.testing.expectEqual(@as(u8, 0), info.support_restricted_sets);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_prach_preamble_short_info(11, 0, 1, &info));
    try std.testing.expectEqual(@as(u32, 216), info.cp_kappa);
    try std.testing.expectEqual(@as(u32, 2), info.nof_symbols);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_prach_preamble_short_info(11, 0, 0, &info));
    try std.testing.expectEqual(@as(u32, 288), info.cp_kappa);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_prach_preamble_short_info(8, 3, 0, &info));
    try std.testing.expectEqual(@as(u32, 117), info.cp_kappa);
    try std.testing.expectEqual(@as(u32, 12), info.nof_symbols);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_prach_preamble_short_info(3, 0, 0, &info));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_prach_preamble_short_info(4, 4, 0, &info));
}

test "M11 PDSCH antenna port mapping" {
    var row: ran.PdschAntennaPortMappingRow = undefined;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(1, 1, 0));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(1, 2, 0));
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(1, 2, 1));
    try std.testing.expectEqual(@as(c_int, 3), ran.srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(2, 1, 0));
    try std.testing.expectEqual(@as(c_int, 4), ran.srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(2, 1, 1));
    try std.testing.expectEqual(@as(c_int, 5), ran.srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(2, 2, 0));
    try std.testing.expectEqual(@as(c_int, 6), ran.srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(2, 2, 1));
    try std.testing.expectEqual(@as(c_int, -1), ran.srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(3, 1, 0));

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_select_pdsch_antenna_port_mapping(1, 1, 0, 2, 8, &row));
    try std.testing.expectEqual(@as(u32, 0), row.table_id);
    try std.testing.expectEqual(@as(u32, 2), row.row_index);
    try std.testing.expectEqual(@as(u32, 1), row.nof_dmrs_cdm_groups_without_data);
    try std.testing.expectEqual(@as(u32, 1), row.nof_front_load_symbols);
    try std.testing.expectEqual(@as(u32, 2), row.nof_ports);
    try std.testing.expectEqual(@as(u8, 0), row.ports[0]);
    try std.testing.expectEqual(@as(u8, 1), row.ports[1]);

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_select_pdsch_antenna_port_mapping(2, 2, 1, 7, 12, &row));
    try std.testing.expectEqual(@as(u32, 6), row.table_id);
    try std.testing.expectEqual(@as(u32, 4), row.row_index);
    try std.testing.expectEqual(@as(u32, 2), row.nof_dmrs_cdm_groups_without_data);
    try std.testing.expectEqual(@as(u32, 2), row.nof_front_load_symbols);
    try std.testing.expectEqual(@as(u32, 7), row.nof_ports);
    try std.testing.expectEqual(@as(u8, 0), row.ports[0]);
    try std.testing.expectEqual(@as(u8, 1), row.ports[1]);
    try std.testing.expectEqual(@as(u8, 2), row.ports[2]);
    try std.testing.expectEqual(@as(u8, 3), row.ports[3]);
    try std.testing.expectEqual(@as(u8, 6), row.ports[4]);
    try std.testing.expectEqual(@as(u8, 7), row.ports[5]);
    try std.testing.expectEqual(@as(u8, 8), row.ports[6]);

    try std.testing.expectEqual(@as(c_int, 3), ran.srsran_ran_zig_select_pdsch_antenna_port_mapping(1, 2, 1, 1, 4, &row));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_select_pdsch_antenna_port_mapping(2, 2, 0, 4, 4, &row));
    try std.testing.expectEqual(@as(u32, 5), row.table_id);
    try std.testing.expectEqual(@as(u32, 10), row.row_index);
    try std.testing.expectEqual(@as(u32, 4), row.nof_ports);
    try std.testing.expectEqual(@as(u32, 2), row.nof_dmrs_cdm_groups_without_data);
    try std.testing.expectEqual(@as(u32, 1), row.nof_front_load_symbols);
    try std.testing.expectEqual(@as(u8, 0), row.ports[0]);
    try std.testing.expectEqual(@as(u8, 1), row.ports[1]);
    try std.testing.expectEqual(@as(u8, 2), row.ports[2]);
    try std.testing.expectEqual(@as(u8, 3), row.ports[3]);
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_select_pdsch_antenna_port_mapping(1, 1, 0, 5, 4, &row));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_select_pdsch_antenna_port_mapping(3, 1, 0, 1, 4, &row));
}

test "M11 UCI Part 2 size calculator" {
    const payload_words = [_]u64{0b1011};
    var entry = ran.UciPart2Entry{
        .nof_parameters = 2,
        .parameters = .{
            .{ .offset = 0, .width = 2 },
            .{ .offset = 2, .width = 2 },
        },
        .nof_map = 16,
        .map = .{ 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15 },
    };
    // payload bits [0..3] = 1,1,0,1 -> params: offset0 bit-reversed(11)=3, offset2 bit-reversed(10)=1 -> index 13.
    var size: u32 = 0;
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_uci_part2_get_size(&payload_words, 1, 4, @as([*]const ran.UciPart2Entry, @ptrCast(&entry)), 1, &size),
    );
    try std.testing.expectEqual(@as(u32, 13), size);

    // Fixed-size entry (zero-width parameter) plus a second entry.
    var entries = [_]ran.UciPart2Entry{
        .{
            .nof_parameters = 1,
            .parameters = .{ .{ .offset = 0, .width = 0 }, .{ .offset = 0, .width = 0 } },
            .nof_map = 1,
            .map = .{ 3, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
        },
        .{
            .nof_parameters = 1,
            .parameters = .{ .{ .offset = 0, .width = 1 }, .{ .offset = 0, .width = 0 } },
            .nof_map = 2,
            .map = .{ 5, 9, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
        },
    };
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_uci_part2_get_size(&payload_words, 1, 4, entries[0..].ptr, 2, &size),
    );
    try std.testing.expectEqual(@as(u32, 12), size);

    var bad = entry;
    bad.parameters[0].offset = 4;
    bad.parameters[0].width = 1;
    try std.testing.expectEqual(
        @as(c_int, 2),
        ran.srsran_ran_zig_uci_part2_get_size(&payload_words, 1, 4, @as([*]const ran.UciPart2Entry, @ptrCast(&bad)), 1, &size),
    );
    entry.nof_map = 15;
    try std.testing.expectEqual(
        @as(c_int, 3),
        ran.srsran_ran_zig_uci_part2_get_size(&payload_words, 1, 4, @as([*]const ran.UciPart2Entry, @ptrCast(&entry)), 1, &size),
    );
}

test "M11 DRX valid tables" {
    var len: u32 = 0;
    const long_cycle = ran.srsran_ran_zig_drx_valid_long_cycle_values(&len);
    try std.testing.expectEqual(@as(u32, 20), len);
    try std.testing.expectEqual(@as(u64, 10), long_cycle.?[0]);
    try std.testing.expectEqual(@as(u64, 640), long_cycle.?[13]);
    try std.testing.expectEqual(@as(u64, 10240), long_cycle.?[19]);

    const on_duration = ran.srsran_ran_zig_drx_valid_on_duration_timer_values(&len);
    try std.testing.expectEqual(@as(u32, 24), len);
    try std.testing.expectEqual(@as(u64, 1), on_duration.?[0]);
    try std.testing.expectEqual(@as(u64, 1600), on_duration.?[23]);

    const inactivity = ran.srsran_ran_zig_drx_valid_inactivity_timer_values(&len);
    try std.testing.expectEqual(@as(u32, 23), len);
    try std.testing.expectEqual(@as(u64, 0), inactivity.?[0]);
    try std.testing.expectEqual(@as(u64, 750), inactivity.?[19]);
    try std.testing.expectEqual(@as(u64, 2560), inactivity.?[22]);

    const retx = ran.srsran_ran_zig_drx_valid_retx_timer_values(&len);
    try std.testing.expectEqual(@as(u32, 17), len);
    try std.testing.expectEqual(@as(u64, 0), retx.?[0]);
    try std.testing.expectEqual(@as(u64, 33), retx.?[8]);
    try std.testing.expectEqual(@as(u64, 320), retx.?[16]);
    try std.testing.expect(ran.srsran_ran_zig_drx_valid_long_cycle_values(null) == null);
}

test "M11 E1AP cause conversion" {
    var kind: u8 = 0;
    var value: u8 = 0;
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_e1ap_to_ngap_cause(0, 8, &kind, &value),
    );
    try std.testing.expectEqual(@as(u8, 0), kind);
    try std.testing.expectEqual(@as(u8, 30), value);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_e1ap_to_ngap_cause(0, 23, &kind, &value),
    );
    try std.testing.expectEqual(@as(u8, 42), value);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_e1ap_to_ngap_cause(1, 2, &kind, &value),
    );
    try std.testing.expectEqual(@as(u8, 1), kind);
    try std.testing.expectEqual(@as(u8, 1), value);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_e1ap_to_ngap_cause(2, 5, &kind, &value),
    );
    try std.testing.expectEqual(@as(u8, 3), kind);
    try std.testing.expectEqual(@as(u8, 5), value);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_e1ap_to_ngap_cause(3, 4, &kind, &value),
    );
    try std.testing.expectEqual(@as(u8, 4), kind);
    try std.testing.expectEqual(@as(u8, 5), value);
    try std.testing.expectEqual(
        @as(c_int, 1),
        ran.srsran_ran_zig_e1ap_to_ngap_cause(4, 0, &kind, &value),
    );
    try std.testing.expectEqual(
        @as(c_int, 1),
        ran.srsran_ran_zig_e1ap_to_ngap_cause(0, 34, &kind, &value),
    );
}

test "M11 F1AP cause conversion" {
    var kind: u8 = 0;
    var value: u8 = 0;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_ngap_cause(0, 1, &kind, &value));
    try std.testing.expectEqual(@as(u8, 0), kind);
    try std.testing.expectEqual(@as(u8, 21), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_ngap_cause(0, 14, &kind, &value));
    try std.testing.expectEqual(@as(u8, 42), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_ngap_cause(1, 0, &kind, &value));
    try std.testing.expectEqual(@as(u8, 1), kind);
    try std.testing.expectEqual(@as(u8, 0), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_ngap_cause(2, 6, &kind, &value));
    try std.testing.expectEqual(@as(u8, 3), kind);
    try std.testing.expectEqual(@as(u8, 6), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_ngap_cause(3, 2, &kind, &value));
    try std.testing.expectEqual(@as(u8, 4), kind);
    try std.testing.expectEqual(@as(u8, 2), value);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_f1ap_to_ngap_cause(0, 41, &kind, &value));

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_nrppa_cause(0, 12, &kind, &value));
    try std.testing.expectEqual(@as(u8, 0), kind);
    try std.testing.expectEqual(@as(u8, 0), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_nrppa_cause(1, 1, &kind, &value));
    try std.testing.expectEqual(@as(u8, 2), kind);
    try std.testing.expectEqual(@as(u8, 0), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_nrppa_cause(2, 5, &kind, &value));
    try std.testing.expectEqual(@as(u8, 1), kind);
    try std.testing.expectEqual(@as(u8, 6), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_nrppa_cause(2, 6, &kind, &value));
    try std.testing.expectEqual(@as(u8, 5), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_f1ap_to_nrppa_cause(3, 0, &kind, &value));
    try std.testing.expectEqual(@as(u8, 2), kind);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_f1ap_to_nrppa_cause(2, 7, &kind, &value));
}

test "M11 PRACH helper validations" {
    var intervals: [2]ran.PrachInterval = undefined;
    var nof: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_config_index_is_valid(0, 0, 0, &intervals, 2, &nof));
    try std.testing.expectEqual(@as(u32, 2), nof);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_config_index_is_valid(107, 0, 0, &intervals, 2, &nof));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_config_index_is_valid(108, 0, 0, &intervals, 2, &nof));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_config_index_is_valid(198, 0, 0, &intervals, 2, &nof));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_config_index_is_valid(86, 0, 1, &intervals, 2, &nof));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_config_index_is_valid(87, 0, 1, &intervals, 2, &nof));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_config_index_is_valid(169, 0, 1, &intervals, 2, &nof));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_config_index_is_valid(143, 1, 1, &intervals, 2, &nof));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_config_index_is_valid(144, 1, 1, &intervals, 2, &nof));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_config_index_is_valid(111, 1, 1, &intervals, 2, &nof));

    try std.testing.expectEqual(@as(u8, 0), ran.srsran_ran_zig_prach_zero_correlation_zone_is_valid(0, 8, 0));
    try std.testing.expectEqual(@as(u8, 0), ran.srsran_ran_zig_prach_zero_correlation_zone_is_valid(11, 8, 0));
    try std.testing.expectEqual(@as(u8, 2), ran.srsran_ran_zig_prach_zero_correlation_zone_is_valid(5, 8, 0));
    try std.testing.expectEqual(@as(u8, 1), ran.srsran_ran_zig_prach_zero_correlation_zone_is_valid(5, 14, 0));
    try std.testing.expectEqual(@as(u8, 3), ran.srsran_ran_zig_prach_zero_correlation_zone_is_valid(11, 8, 1));
    try std.testing.expectEqual(@as(u8, 0), ran.srsran_ran_zig_prach_zero_correlation_zone_is_valid(14, 8, 1));

    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(3, 64));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(3, 63));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(4, 32));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(4, 36));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(5, 3));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(6, 9));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(7, 4));

    var max_idx: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_root_sequence_index_is_valid(837, 3, &max_idx));
    try std.testing.expectEqual(@as(u32, 837), max_idx);
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_prach_root_sequence_index_is_valid(838, 0, &max_idx));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_root_sequence_index_is_valid(137, 4, &max_idx));
    try std.testing.expectEqual(@as(u32, 137), max_idx);
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_prach_root_sequence_index_is_valid(138, 4, &max_idx));
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_root_sequence_index_is_valid(0, 14, &max_idx));
}

test "M11 CSI report on PUXCH bit widths" {
    var sizes: ran.CsiReportRiLiCqiCriSizes = undefined;
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_get_ri_li_cqi_cri_sizes(0, 1, 1, 8, &sizes),
    );
    try std.testing.expectEqual(@as(u32, 0), sizes.ri);
    try std.testing.expectEqual(@as(u32, 0), sizes.li);
    try std.testing.expectEqual(@as(u32, 4), sizes.wideband_cqi_first_tb);
    try std.testing.expectEqual(@as(u32, 0), sizes.wideband_cqi_second_tb);
    try std.testing.expectEqual(@as(u32, 2), sizes.subband_diff_cqi_first_tb);
    try std.testing.expectEqual(@as(u32, 0), sizes.subband_diff_cqi_second_tb);
    try std.testing.expectEqual(@as(u32, 3), sizes.cri);

    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_get_ri_li_cqi_cri_sizes(2, 3, 5, 33, &sizes),
    );
    try std.testing.expectEqual(@as(u32, 2), sizes.ri);
    try std.testing.expectEqual(@as(u32, 2), sizes.li);
    try std.testing.expectEqual(@as(u32, 4), sizes.wideband_cqi_second_tb);
    try std.testing.expectEqual(@as(u32, 2), sizes.subband_diff_cqi_second_tb);
    try std.testing.expectEqual(@as(u32, 6), sizes.cri);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_get_ri_li_cqi_cri_sizes(3, 1, 1, 64, &sizes),
    );
    try std.testing.expectEqual(@as(u32, 0), sizes.ri);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_get_ri_li_cqi_cri_sizes(2, 0, 1, 8, &sizes));
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_get_ri_li_cqi_cri_sizes(2, 1, 1, 0, &sizes));

    var size: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_get_size_pmi(1, 1, &size));
    try std.testing.expectEqual(@as(u32, 2), size);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_get_size_pmi(1, 2, &size));
    try std.testing.expectEqual(@as(u32, 1), size);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_get_size_pmi(2, 1, &size));
    try std.testing.expectEqual(@as(u32, 5), size);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_get_size_pmi(2, 2, &size));
    try std.testing.expectEqual(@as(u32, 5), size);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_get_size_pmi(2, 3, &size));
    try std.testing.expectEqual(@as(u32, 4), size);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_get_size_pmi(2, 4, &size));
    try std.testing.expectEqual(@as(u32, 4), size);
    try std.testing.expectEqual(@as(c_int, 3), ran.srsran_ran_zig_csi_report_get_size_pmi(2, 5, &size));
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_csi_report_get_size_pmi(1, 3, &size));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_get_size_pmi(0, 1, &size));
    try std.testing.expectEqual(@as(u32, 0), size);
}

test "M11 PRACH fits in TDD pattern" {
    const all_ul = ran.TddConfig{
        .p1_period_slots = 1,
        .p1_dl_slots = 0,
        .p1_dl_symbols = 0,
        .p1_ul_slots = 1,
        .p1_ul_symbols = 0,
        .has_p2 = 0,
        .p2_period_slots = 0,
        .p2_dl_slots = 0,
        .p2_dl_symbols = 0,
        .p2_ul_slots = 0,
        .p2_ul_symbols = 0,
    };
    const slots = [_]u8{ 2, 5 };
    var start_slot: u32 = 0;
    var stop_slot: u32 = 0;
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_prach_fits_in_tdd_pattern(&all_ul, &slots, 2, 2, 1, 2, &start_slot, &stop_slot),
    );

    const all_dl = ran.TddConfig{
        .p1_period_slots = 1,
        .p1_dl_slots = 1,
        .p1_dl_symbols = 0,
        .p1_ul_slots = 0,
        .p1_ul_symbols = 0,
        .has_p2 = 0,
        .p2_period_slots = 0,
        .p2_dl_slots = 0,
        .p2_dl_symbols = 0,
        .p2_ul_slots = 0,
        .p2_ul_symbols = 0,
    };
    try std.testing.expectEqual(
        @as(c_int, 1),
        ran.srsran_ran_zig_prach_fits_in_tdd_pattern(&all_dl, &slots, 2, 2, 1, 2, &start_slot, &stop_slot),
    );
    try std.testing.expectEqual(@as(u32, 5), start_slot);
    try std.testing.expectEqual(@as(u32, 7), stop_slot);
    try std.testing.expectEqual(
        @as(c_int, 2),
        ran.srsran_ran_zig_prach_fits_in_tdd_pattern(null, &slots, 2, 2, 1, 2, &start_slot, &stop_slot),
    );
}

test "M11 CSI report PUCCH Part 1 size" {
    var size: u32 = 0;
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pucch_part1_size(0, 0, 1, 8, &size),
    );
    try std.testing.expectEqual(@as(u32, 7), size);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pucch_part1_size(1, 2, 2, 8, &size),
    );
    try std.testing.expectEqual(@as(u32, 10), size);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pucch_part1_size(2, 1, 4, 64, &size),
    );
    try std.testing.expectEqual(@as(u32, 12), size);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pucch_part1_size(2, 2, 4, 64, &size),
    );
    try std.testing.expectEqual(@as(u32, 18), size);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pucch_part1_size(2, 3, 4, 64, &size),
    );
    try std.testing.expectEqual(@as(u32, 0), size);
    try std.testing.expectEqual(
        @as(c_int, 3),
        ran.srsran_ran_zig_csi_report_pucch_part1_size(1, 2, 2, 8, null),
    );
}

test "M11 CSI report PUSCH size" {
    var res: ran.CsiReportPuschSizeResult = undefined;
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pusch_size(1, 2, 0b11, 2, 8, &res),
    );
    try std.testing.expectEqual(@as(u32, 8), res.part1_size);
    try std.testing.expectEqual(@as(u32, 1), res.has_part2_entry);
    try std.testing.expectEqual(@as(u32, 3), res.parameter_offset);
    try std.testing.expectEqual(@as(u32, 1), res.parameter_width);
    try std.testing.expectEqual(@as(u32, 2), res.nof_map);
    try std.testing.expectEqual(@as(u16, 2), res.map[0]);
    try std.testing.expectEqual(@as(u16, 2), res.map[1]);
    try std.testing.expectEqual(@as(u32, 2), res.part2_min_size);
    try std.testing.expectEqual(@as(u32, 2), res.part2_max_size);

    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pusch_size(2, 0, 0b1111, 4, 64, &res),
    );
    try std.testing.expectEqual(@as(u32, 12), res.part1_size);
    try std.testing.expectEqual(@as(u32, 1), res.has_part2_entry);
    try std.testing.expectEqual(@as(u32, 6), res.parameter_offset);
    try std.testing.expectEqual(@as(u32, 2), res.parameter_width);
    try std.testing.expectEqual(@as(u32, 4), res.nof_map);
    try std.testing.expectEqual(@as(u16, 5), res.map[0]);
    try std.testing.expectEqual(@as(u16, 5), res.map[1]);
    try std.testing.expectEqual(@as(u16, 4), res.map[2]);
    try std.testing.expectEqual(@as(u16, 4), res.map[3]);
    try std.testing.expectEqual(@as(u32, 4), res.part2_min_size);
    try std.testing.expectEqual(@as(u32, 5), res.part2_max_size);

    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pusch_size(0, 0, 0b1, 1, 8, &res),
    );
    try std.testing.expectEqual(@as(u32, 7), res.part1_size);
    try std.testing.expectEqual(@as(u32, 0), res.has_part2_entry);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pusch_size(1, 1, 0b11, 2, 8, &res),
    );
    try std.testing.expectEqual(@as(u32, 8), res.part1_size);
    try std.testing.expectEqual(@as(u32, 0), res.has_part2_entry);
}

test "M11 CSI report PUXCH unpack helpers" {
    var value: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_extract_bits(0b0101, 4, 0, 4, &value));
    try std.testing.expectEqual(@as(u32, 10), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_extract_bits(0b1110, 4, 1, 2, &value));
    try std.testing.expectEqual(@as(u32, 3), value);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_extract_bits(0b1010, 4, 3, 2, &value));

    var pmi: ran.CsiPmiTypeIUnpackResult = undefined;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(13, 5, 1, &pmi));
    try std.testing.expectEqual(@as(u32, 5), pmi.i_1_1);
    try std.testing.expectEqual(@as(u32, 0), pmi.has_i_1_3);
    try std.testing.expectEqual(@as(u32, 2), pmi.i_2);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(14, 5, 2, &pmi));
    try std.testing.expectEqual(@as(u32, 3), pmi.i_1_1);
    try std.testing.expectEqual(@as(u32, 1), pmi.has_i_1_3);
    try std.testing.expectEqual(@as(u32, 1), pmi.i_1_3);
    try std.testing.expectEqual(@as(u32, 0), pmi.i_2);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(10, 4, 3, &pmi));
    try std.testing.expectEqual(@as(u32, 2), pmi.i_1_1);
    try std.testing.expectEqual(@as(u32, 1), pmi.has_i_1_3);
    try std.testing.expectEqual(@as(u32, 0), pmi.i_1_3);
    try std.testing.expectEqual(@as(u32, 1), pmi.i_2);
    try std.testing.expectEqual(@as(c_int, 2), ran.srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(13, 4, 1, &pmi));
    try std.testing.expectEqual(@as(c_int, 3), ran.srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(0, 0, 5, &pmi));

    var ri: u8 = 0;
    var packed_ri: u32 = 0;
    // restriction mask bits 0,2,3 -> mask 0b1101, count 3
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_unpack_ri(0, 2, 0b1101, 3, &ri, &packed_ri));
    try std.testing.expectEqual(@as(u8, 1), ri);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_unpack_ri(0b0010, 2, 0b1101, 3, &ri, &packed_ri));
    try std.testing.expectEqual(@as(u8, 3), ri);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_unpack_ri(0b0001, 2, 0b1101, 3, &ri, &packed_ri));
    try std.testing.expectEqual(@as(u8, 4), ri);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_csi_report_unpack_ri(0, 0, 0, 0, &ri, &packed_ri));
    try std.testing.expectEqual(@as(u8, 1), ri);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_csi_report_unpack_ri(0b0011, 2, 0b1101, 3, &ri, &packed_ri));
    try std.testing.expectEqual(@as(u32, 3), packed_ri);
}

test "M11 CSI report PUCCH rank size and validation" {
    var size: u32 = 0;
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pucch_size_for_ri(1, 2, 2, 8, 1, &size),
    );
    try std.testing.expectEqual(@as(u32, 10), size);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_pucch_size_for_ri(2, 0, 4, 64, 3, &size),
    );
    try std.testing.expectEqual(@as(u32, 16), size);

    var valid: u32 = 0;
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_validate_pucch_payload(0, 7, 0, 0, 1, 8, &valid),
    );
    try std.testing.expectEqual(@as(u32, 1), valid);
    // TypeI 4 ports q1 resources8 -> size 9, ri offset cri=3 width=2; packed bits 3..4 = 3 >= restriction count 3.
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_validate_pucch_payload(0b11000, 9, 2, 1, 3, 8, &valid),
    );
    try std.testing.expectEqual(@as(u32, 0), valid);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_validate_pucch_payload(0, 9, 2, 1, 3, 8, &valid),
    );
    try std.testing.expectEqual(@as(u32, 1), valid);
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_validate_pucch_payload(0, 8, 0, 0, 1, 8, &valid),
    );
    try std.testing.expectEqual(@as(u32, 0), valid);
}

test "M11 CSI report PUCCH unpack layout" {
    var res: ran.CsiReportPucchUnpackResult = undefined;
    // one port, cri_ri_pmi_cqi, resources8: part1 size 7 = CRI3 + CQI4. raw bits: 101 1010.
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_unpack_pucch(0b0101101, 7, 0, 0, 0b1, 1, 8, &res),
    );
    try std.testing.expectEqual(@as(u32, 5), res.cri);
    try std.testing.expectEqual(@as(u32, 1), res.ri);
    try std.testing.expectEqual(@as(u32, 0), res.has_li);
    try std.testing.expectEqual(@as(u32, 10), res.first_tb_cqi);
    try std.testing.expectEqual(@as(u32, 0), res.has_pmi);

    // two ports, cri_ri_li_pmi_cqi, restriction bits 0,1, resources8: part1 size 10.
    // packed sequence: CRI=011, RI=0, LI(0), PMI=10, CQI=1001 -> bits 0110101001 = raw bits reversed into uint? C++/e2e checks.
    // Test padding mismatch using an invalid packed_size.
    try std.testing.expectEqual(
        @as(c_int, 0),
        ran.srsran_ran_zig_csi_report_unpack_pucch(0b1001010110, 10, 1, 2, 0b11, 2, 8, &res),
    );
    try std.testing.expectEqual(@as(u32, 3), res.cri);
    try std.testing.expectEqual(@as(u32, 1), res.ri);
    try std.testing.expectEqual(@as(u32, 1), res.has_pmi);
    try std.testing.expectEqual(@as(u32, 0), res.pmi_kind);
    try std.testing.expectEqual(@as(u32, 2), res.pmi_two);
    try std.testing.expectEqual(@as(u32, 9), res.first_tb_cqi);
    try std.testing.expectEqual(@as(u32, 10), res.final_count);
}

test "M11 NGAP cause conversion" {
    var kind: u8 = 0;
    var value: u8 = 0;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_ngap_to_f1ap_cause(0, 25, &kind, &value));
    try std.testing.expectEqual(@as(u8, 0), kind);
    try std.testing.expectEqual(@as(u8, 0), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_ngap_to_f1ap_cause(1, 0, &kind, &value));
    try std.testing.expectEqual(@as(u8, 1), kind);
    try std.testing.expectEqual(@as(u8, 1), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_ngap_to_f1ap_cause(2, 0, &kind, &value));
    try std.testing.expectEqual(@as(u8, 0), kind);
    try std.testing.expectEqual(@as(u8, 10), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_ngap_to_f1ap_cause(2, 2, &kind, &value));
    try std.testing.expectEqual(@as(u8, 10), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_ngap_to_f1ap_cause(3, 4, &kind, &value));
    try std.testing.expectEqual(@as(u8, 2), kind);
    try std.testing.expectEqual(@as(u8, 4), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_ngap_to_f1ap_cause(4, 5, &kind, &value));
    try std.testing.expectEqual(@as(u8, 3), kind);
    try std.testing.expectEqual(@as(u8, 4), value);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_ngap_to_f1ap_cause(2, 4, &kind, &value));

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_ngap_to_e1ap_cause(1, 1, &kind, &value));
    try std.testing.expectEqual(@as(u8, 1), kind);
    try std.testing.expectEqual(@as(u8, 0), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_ngap_to_e1ap_cause(2, 0, &kind, &value));
    try std.testing.expectEqual(@as(u8, 0), kind);
    try std.testing.expectEqual(@as(u8, 20), value);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_ngap_to_e1ap_cause(4, 0, &kind, &value));
    try std.testing.expectEqual(@as(u8, 3), kind);
    try std.testing.expectEqual(@as(u8, 4), value);
}

test "M11 precoding codebook matrices" {
    var m: ran.PrecodingMatrix = undefined;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_one_layer_one_port(4, 2, &m));
    try std.testing.expectEqual(@as(u32, 1), m.nof_layers);
    try std.testing.expectEqual(@as(u32, 4), m.nof_ports);
    try std.testing.expectEqual(@as(f32, 0.0), m.coef[0].real);
    try std.testing.expectEqual(@as(f32, 1.0), m.coef[2].real);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_make_one_layer_one_port(4, 4, &m));

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_identity(3, &m));
    try std.testing.expectEqual(@as(u32, 3), m.nof_layers);
    const diag: f32 = 1.0 / @sqrt(@as(f32, 3.0));
    try std.testing.expectApproxEqAbs(diag, m.coef[0].real, 1e-6);
    try std.testing.expectEqual(@as(f32, 0.0), m.coef[1].real);
    try std.testing.expectApproxEqAbs(diag, m.coef[4].real, 1e-6);
    try std.testing.expectApproxEqAbs(diag, m.coef[8].real, 1e-6);

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_one_layer_all_ports(2, &m));
    try std.testing.expectApproxEqAbs(@as(f32, 0.70710678), m.coef[0].real, 1e-5);
    try std.testing.expectApproxEqAbs(@as(f32, 0.70710678), m.coef[1].real, 1e-5);

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_one_layer_two_ports(3, &m));
    try std.testing.expectApproxEqAbs(@as(f32, 0.70710678), m.coef[0].real, 1e-5);
    try std.testing.expectApproxEqAbs(@as(f32, -0.70710678), m.coef[1].imag, 1e-5);

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_two_layer_two_ports(1, &m));
    try std.testing.expectEqual(@as(f32, 0.5), m.coef[0].real);
    try std.testing.expectEqual(@as(f32, 0.5), m.coef[1].real);
    try std.testing.expectEqual(@as(f32, 0.5), m.coef[2].imag);
    try std.testing.expectEqual(@as(f32, -0.5), m.coef[3].imag);
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_make_two_layer_two_ports(2, &m));
}

test "M11 precoding 4-port TypeI codebooks" {
    var m: ran.PrecodingMatrix = undefined;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_one_layer_four_ports_type1_sp_mode1(0, 0, &m));
    try std.testing.expectEqual(@as(u32, 1), m.nof_layers);
    try std.testing.expectEqual(@as(u32, 4), m.nof_ports);
    try std.testing.expectApproxEqAbs(@as(f32, 0.5), m.coef[0].real, 1e-6);
    try std.testing.expectApproxEqAbs(@as(f32, 0.5), m.coef[3].real, 1e-6);
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_one_layer_four_ports_type1_sp_mode1(4, 2, &m));
    try std.testing.expectApproxEqAbs(@as(f32, 0.5), m.coef[0].real, 1e-5);
    try std.testing.expectApproxEqAbs(@as(f32, -0.5), m.coef[1].real, 1e-5);
    try std.testing.expectApproxEqAbs(@as(f32, -0.5), m.coef[2].real, 1e-5);
    try std.testing.expectApproxEqAbs(@as(f32, 0.5), m.coef[3].real, 1e-5);

    const s2: f32 = 0.35355339;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_two_layer_four_ports_type1_sp_mode1(0, 0, 0, &m));
    try std.testing.expectApproxEqAbs(s2, m.coef[0].real, 1e-5);
    try std.testing.expectApproxEqAbs(s2, m.coef[1].real, 1e-5);
    try std.testing.expectApproxEqAbs(s2, m.coef[2].real, 1e-5);
    try std.testing.expectApproxEqAbs(s2, m.coef[3].real, 1e-5);
    try std.testing.expectApproxEqAbs(s2, m.coef[4].real, 1e-5);
    try std.testing.expectApproxEqAbs(-s2, m.coef[6].real, 1e-5);

    const s3: f32 = 1.0 / @sqrt(@as(f32, 12.0));
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_three_layer_four_ports_type1_sp(0, 0, &m));
    try std.testing.expectEqual(@as(u32, 3), m.nof_layers);
    try std.testing.expectApproxEqAbs(s3, m.coef[0].real, 1e-5);
    try std.testing.expectApproxEqAbs(s3, m.coef[9].real, 1e-5); // layer2 port1
    try std.testing.expectApproxEqAbs(-s3, m.coef[10].real, 1e-5); // layer2 port2
    try std.testing.expectApproxEqAbs(s3, m.coef[4].real, 1e-5); // layer1 port0
    try std.testing.expectApproxEqAbs(-s3, m.coef[5].real, 1e-5); // layer1 port1

    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_make_four_layer_four_ports_type1_sp(0, 0, &m));
    try std.testing.expectEqual(@as(u32, 4), m.nof_layers);
    try std.testing.expectApproxEqAbs(@as(f32, 0.25), m.coef[0].real, 1e-6);
    try std.testing.expectApproxEqAbs(@as(f32, -0.25), m.coef[5].real, 1e-6); // layer1 port1
    try std.testing.expectApproxEqAbs(@as(f32, -0.25), m.coef[11].real, 1e-6); // layer2 port3 index 2*4+3=11
    try std.testing.expectApproxEqAbs(@as(f32, 0.25), m.coef[15].real, 1e-6); // layer3 port3? wait check
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_make_one_layer_four_ports_type1_sp_mode1(8, 0, &m));
}

test "M11 PRACH configuration lookup" {
    var cfg: ran.PrachConfigurationZig = undefined;
    // FR1 FDD index 0: format 0, x=16, y={1}, slots={1}
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_configuration_get(0, 0, 0, &cfg));
    try std.testing.expectEqual(@as(u8, 0), cfg.format);
    try std.testing.expectEqual(@as(u32, 16), cfg.x);
    try std.testing.expectEqual(@as(u32, 1), cfg.nof_y);
    try std.testing.expectEqual(@as(u8, 1), cfg.y[0]);
    try std.testing.expectEqual(@as(u8, 1), cfg.slots[0]);
    // FR1 TDD index 7: format 0, slots 10 entries ...
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_configuration_get(0, 1, 7, &cfg));
    try std.testing.expectEqual(@as(u32, 1), cfg.nof_slots);
    try std.testing.expectEqual(@as(u8, 9), cfg.slots[0]);
    // FR1 SUL uses paired table for FDD/SUL.
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_configuration_get(0, 3, 1, &cfg));
    try std.testing.expectEqual(@as(u8, 4), cfg.slots[0]);
    // Reserved/invalid combination or index.
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_prach_configuration_get(1, 0, 0, &cfg));
    try std.testing.expectEqual(@as(u8, 14), cfg.format);
    try std.testing.expectEqual(@as(u32, 0xFFFFFFFF), cfg.x);
}

test "M11 PUSCH TPMI select one layer" {
    var channel = std.mem.zeroes([16]ran.PrecodingComplex);
    channel[0] = .{ .real = 0.537667, .imag = -2.258847 };
    channel[1] = .{ .real = 1.833885, .imag = 0.862173 };
    var info: ran.TpmiSelectInfo = undefined;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_pusch_tpmi_select(
        1,
        2,
        &channel,
        1.9904,
        1,
        0,
        &info,
    ));
    try std.testing.expectEqual(@as(u32, 1), info.nof_layers);
    try std.testing.expectEqual(@as(u32, 1), info.layers[0].nof_layers);
    try std.testing.expectEqual(@as(u32, 5), info.layers[0].tpmi);
    try std.testing.expectApproxEqAbs(@as(f32, 6.721121), info.layers[0].avg_sinr_db, 0.02);
    try std.testing.expectApproxEqAbs(@as(f32, 6.721121), info.layers[0].sinr_db_layer[0], 0.02);
}

test "M11 PUSCH TPMI select two layers two ports" {
    var channel = std.mem.zeroes([16]ran.PrecodingComplex);
    channel[0] = .{ .real = 0.239763, .imag = -1.61183 };
    channel[1] = .{ .real = -0.651554, .imag = -1.948847 };
    channel[4] = .{ .real = -0.690361, .imag = -0.024462 };
    channel[5] = .{ .real = 1.192102, .imag = 1.020498 };
    var info: ran.TpmiSelectInfo = undefined;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_pusch_tpmi_select(2, 2, &channel, 1.471, 2, 0, &info));
    try std.testing.expectEqual(@as(u32, 2), info.nof_layers);
    try std.testing.expectEqual(@as(u32, 1), info.layers[0].nof_layers);
    try std.testing.expectEqual(@as(u32, 4), info.layers[0].tpmi);
    try std.testing.expectApproxEqAbs(@as(f32, 6.83758), info.layers[0].avg_sinr_db, 0.05);
    try std.testing.expectEqual(@as(u32, 2), info.layers[1].nof_layers);
    try std.testing.expectEqual(@as(u32, 2), info.layers[1].tpmi);
    try std.testing.expectApproxEqAbs(@as(f32, 1.159327), info.layers[1].avg_sinr_db, 0.05);
}

test "M11 PUSCH TPMI select four layers four ports" {
    var channel = std.mem.zeroes([16]ran.PrecodingComplex);
    channel[0] = .{ .real = -0.504952, .imag = 1.380324 };
    channel[1] = .{ .real = 0.322613, .imag = -0.208373 };
    channel[2] = .{ .real = -0.022055, .imag = 0.237586 };
    channel[3] = .{ .real = -2.641146, .imag = -0.219757 };
    channel[4] = .{ .real = 0.325851, .imag = -0.941464 };
    channel[5] = .{ .real = 0.100021, .imag = 0.024739 };
    channel[6] = .{ .real = -0.008758, .imag = -0.671549 };
    channel[7] = .{ .real = -0.48615, .imag = 1.414536 };
    channel[8] = .{ .real = -1.111423, .imag = 0.760868 };
    channel[9] = .{ .real = 0.301435, .imag = -0.028091 };
    channel[10] = .{ .real = 0.929455, .imag = -1.045 };
    channel[11] = .{ .real = 0.19597, .imag = -0.924187 };
    channel[12] = .{ .real = 0.468184, .imag = 0.23792 };
    channel[13] = .{ .real = 0.023824, .imag = 0.140359 };
    channel[14] = .{ .real = -0.090432, .imag = 0.965767 };
    channel[15] = .{ .real = 0.959722, .imag = -0.594141 };
    var info: ran.TpmiSelectInfo = undefined;
    try std.testing.expectEqual(@as(c_int, 0), ran.srsran_ran_zig_pusch_tpmi_select(4, 4, &channel, 0.43275, 4, 0, &info));
    try std.testing.expectEqual(@as(u32, 4), info.nof_layers);
    try std.testing.expectEqual(@as(u32, 1), info.layers[0].nof_layers);
    try std.testing.expectEqual(@as(u32, 18), info.layers[0].tpmi);
    try std.testing.expectApproxEqAbs(@as(f32, 13.089711), info.layers[0].avg_sinr_db, 0.05);
    try std.testing.expectEqual(@as(u32, 2), info.layers[1].nof_layers);
    try std.testing.expectEqual(@as(u32, 9), info.layers[1].tpmi);
    try std.testing.expectApproxEqAbs(@as(f32, 7.803268), info.layers[1].avg_sinr_db, 0.05);
    try std.testing.expectEqual(@as(u32, 3), info.layers[2].nof_layers);
    try std.testing.expectEqual(@as(u32, 1), info.layers[2].tpmi);
    try std.testing.expectApproxEqAbs(@as(f32, 4.942794), info.layers[2].avg_sinr_db, 0.05);
    try std.testing.expectEqual(@as(u32, 4), info.layers[3].nof_layers);
    try std.testing.expectEqual(@as(u32, 0), info.layers[3].tpmi);
    try std.testing.expectApproxEqAbs(@as(f32, 3.345492), info.layers[3].avg_sinr_db, 0.05);
}

test "M11 RAN C ABI struct layout static checks" {
    try std.testing.expectEqual(@as(usize, 24), @sizeOf(ran.QosMapping));
    try std.testing.expectEqual(@as(usize, 4), @offsetOf(ran.QosMapping, "priority"));
    try std.testing.expectEqual(@as(usize, 8), @offsetOf(ran.QosMapping, "packet_delay_budget_ms"));
    try std.testing.expectEqual(@as(usize, 16), @offsetOf(ran.QosMapping, "average_window_ms"));
    try std.testing.expectEqual(@as(usize, 22), @offsetOf(ran.QosMapping, "max_data_burst_volume"));
    try std.testing.expectEqual(@as(usize, 36), @sizeOf(ran.UlschResult));
    try std.testing.expectEqual(@as(usize, 32), @offsetOf(ran.UlschResult, "nof_dc_overlap_bits"));
    try std.testing.expectEqual(@as(usize, 44), @sizeOf(ran.TddConfig));
    try std.testing.expectEqual(@as(usize, 20), @offsetOf(ran.TddConfig, "has_p2"));
    try std.testing.expectEqual(@as(usize, 40), @offsetOf(ran.TddConfig, "p2_ul_symbols"));
    try std.testing.expectEqual(@as(usize, 12), @sizeOf(ran.DciField));
    try std.testing.expectEqual(@as(usize, 8), @offsetOf(ran.DciField, "present"));
}

test "M11 RAN PRACH validation info helper" {
    var info: ran.PrachValidationInfo = undefined;
    try std.testing.expectEqual(@as(c_int, 1), ran.srsran_ran_zig_prach_validation_info(0, 0, 0, 0, &info));
    try std.testing.expectEqual(@as(u8, 0), info.format);
    try std.testing.expectEqual(@as(u32, 4), info.preamble_scs);
    try std.testing.expectEqual(@as(u32, 839), info.sequence_length);
    try std.testing.expectEqual(@as(u32, 1), info.nof_symbols);
    try std.testing.expectEqual(@as(u32, 3168), info.cp_kappa);
    try std.testing.expectEqual(@as(u8, 1), info.support_restricted_sets);
    try std.testing.expectEqual(@as(usize, 24), @sizeOf(ran.PrachValidationInfo));
    try std.testing.expectEqual(@as(usize, 4), @offsetOf(ran.PrachValidationInfo, "preamble_scs"));
    try std.testing.expectEqual(@as(usize, 20), @offsetOf(ran.PrachValidationInfo, "support_restricted_sets"));
}

test "M11 P7 remaining module helpers" {
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_p7_factory_enabled());
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_p7_anchor());
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_p7_ptr_valid(&ran.srsran_ran_zig_p7_anchor));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_p7_ptr_valid(null));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_p7_bool_identity(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_p7_bool_identity(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_p7_nonzero_u32(3));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_p7_nonzero_u32(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_p7_index_exceeds(2, 2));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_p7_index_exceeds(1, 2));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_p7_eq_u32(4, 4));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_p7_eq_u32(4, 5));
    try std.testing.expectEqual(@as(u32, 3), ran.srsran_ran_zig_p7_clamp_u32(7, 3));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_p7_clamp_u32(2, 3));
}

test "M13 P20 DU-high CBS encoder helpers" {
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_cbs_select_encoding(0x00));
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_cbs_select_encoding(0x40));
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_cbs_select_encoding(0x48));
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_cbs_select_encoding(0x50));
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_cbs_select_encoding(0x58));
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_cbs_select_encoding(0xf0));
    try std.testing.expectEqual(@as(i32, 2), ran.srsran_ran_zig_cbs_select_encoding(0xf4));
    try std.testing.expectEqual(@as(i32, 2), ran.srsran_ran_zig_cbs_select_encoding(0x10));

    const msg_a = "A";
    const msg_ext = "A^B";
    const msg_bad = "A\tB";
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_cbs_nof_gsm7_chars(msg_a.ptr, msg_a.len));
    try std.testing.expectEqual(@as(i32, 4), ran.srsran_ran_zig_cbs_nof_gsm7_chars(msg_ext.ptr, msg_ext.len));
    try std.testing.expectEqual(@as(i32, 3), ran.srsran_ran_zig_cbs_nof_gsm7_chars(msg_bad.ptr, msg_bad.len));

    var out: [64]u8 = @splat(0);
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_cbs_gsm7_encode(&out, out.len, msg_a.ptr, msg_a.len));
    try std.testing.expectEqual(@as(u8, 0x41), out[0]);
    const ext = "^";
    try std.testing.expectEqual(@as(i32, 2), ran.srsran_ran_zig_cbs_gsm7_encode(&out, out.len, ext.ptr, ext.len));
    try std.testing.expectEqual(@as(u8, 0x1b), out[0]);
    try std.testing.expectEqual(@as(u8, 0x0a), out[1]);
    try std.testing.expectEqual(@as(i32, -1), ran.srsran_ran_zig_cbs_gsm7_encode(&out, out.len, msg_bad.ptr, msg_bad.len));
    try std.testing.expectEqual(@as(i32, -2), ran.srsran_ran_zig_cbs_gsm7_encode(&out, 0, msg_a.ptr, msg_a.len));

    const ascii = "A";
    const utf8_2 = "é";
    const utf8_3 = "€";
    const utf8_4 = "\xF0\x9F\x98\x80";
    const utf8_trunc = "\xC3";
    try std.testing.expectEqual(@as(i32, 2), ran.srsran_ran_zig_cbs_ucs2_encode(&out, out.len, ascii.ptr, ascii.len));
    try std.testing.expectEqual(@as(u8, 0x00), out[0]);
    try std.testing.expectEqual(@as(u8, 0x41), out[1]);
    try std.testing.expectEqual(@as(i32, 2), ran.srsran_ran_zig_cbs_ucs2_encode(&out, out.len, utf8_2.ptr, utf8_2.len));
    try std.testing.expectEqual(@as(u8, 0x00), out[0]);
    try std.testing.expectEqual(@as(u8, 0xe9), out[1]);
    try std.testing.expectEqual(@as(i32, 2), ran.srsran_ran_zig_cbs_ucs2_encode(&out, out.len, utf8_3.ptr, utf8_3.len));
    try std.testing.expectEqual(@as(u8, 0x20), out[0]);
    try std.testing.expectEqual(@as(u8, 0xac), out[1]);
    try std.testing.expectEqual(@as(i32, -1), ran.srsran_ran_zig_cbs_ucs2_encode(&out, out.len, utf8_4.ptr, utf8_4.len));
    try std.testing.expectEqual(@as(i32, -1), ran.srsran_ran_zig_cbs_ucs2_encode(&out, out.len, utf8_trunc.ptr, utf8_trunc.len));
}

test "M13 P25 MAC metrics and RU OFH timing notifier helpers" {
    try std.testing.expectEqual(@as(u32, 10), ran.srsran_ran_zig_mac_metrics_report_offset(0, 10));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_mac_metrics_report_offset(6, 10));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_mac_metrics_report_offset(6, 0));
    try std.testing.expectEqual(@as(u32, 6), ran.srsran_ran_zig_ru_ofh_half_slot_symbol(14));
    try std.testing.expectEqual(@as(u32, 13), ran.srsran_ran_zig_ru_ofh_full_slot_symbol(14));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ru_ofh_half_slot_symbol(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ru_ofh_full_slot_symbol(0));
    try std.testing.expectEqual(@as(u64, 1000000), ran.srsran_ran_zig_ru_ofh_slot_offset_ns(20, 20));
    try std.testing.expectEqual(@as(u64, 500000), ran.srsran_ran_zig_ru_ofh_slot_offset_ns(10, 20));
    try std.testing.expectEqual(@as(u64, 0), ran.srsran_ran_zig_ru_ofh_slot_offset_ns(10, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_ru_ofh_symbol_boundary_kind(6, 6, 13));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_ru_ofh_symbol_boundary_kind(13, 6, 13));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_ru_ofh_symbol_boundary_kind(0, 6, 13));
    try std.testing.expectEqual(@as(u32, 7), ran.srsran_ran_zig_ru_ofh_symbol_boundary_kind(0, 0, 0));
}

test "M14 P28 SRS bandwidth/frequency-shift and RA CFRA helpers" {
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_srs_bw_param(4));
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_srs_bw_param(8));
    try std.testing.expectEqual(@as(i32, 12), ran.srsran_ran_zig_srs_bw_param(51));
    try std.testing.expectEqual(@as(i32, 23), ran.srsran_ran_zig_srs_bw_param(100));
    try std.testing.expectEqual(@as(i32, 61), ran.srsran_ran_zig_srs_bw_param(273));
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_srs_freq_shift(0, 4));
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_srs_freq_shift(12, 51));
    try std.testing.expectEqual(@as(i32, 2), ran.srsran_ran_zig_srs_freq_shift(23, 100));
    try std.testing.expectEqual(@as(i32, -1), ran.srsran_ran_zig_srs_freq_shift(64, 100));
    try std.testing.expectEqual(@as(i32, -1), ran.srsran_ran_zig_srs_freq_shift(12, 40));
    try std.testing.expectEqual(@as(u32, 60), ran.srsran_ran_zig_ra_cfra_nof_preambles(64, 4));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ra_cfra_nof_preambles(4, 4));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ra_cfra_nof_preambles(2, 4));
}

test "M14 P29 DU clock rollover and MAC test-mode index helpers" {
    try std.testing.expectEqual(@as(i32, 1), ran.srsran_ran_zig_du_clock_rollover_delta(-100, 50));
    try std.testing.expectEqual(@as(i32, -1), ran.srsran_ran_zig_du_clock_rollover_delta(100, 50));
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_du_clock_rollover_delta(50, 50));
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_du_clock_rollover_delta(-50, 50));
    try std.testing.expectEqual(@as(i32, 5), ran.srsran_ran_zig_du_clock_skipped_subframes(10, 2));
    try std.testing.expectEqual(@as(i32, -5), ran.srsran_ran_zig_du_clock_skipped_subframes(-10, 2));
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_du_clock_skipped_subframes(10, 0));
    try std.testing.expectEqual(@as(i32, 0), ran.srsran_ran_zig_mac_test_mode_cell_index(0x4600, 0x4600, 10));
    try std.testing.expectEqual(@as(i32, 3), ran.srsran_ran_zig_mac_test_mode_cell_index(0x4625, 0x4600, 10));
    try std.testing.expectEqual(@as(i32, -1), ran.srsran_ran_zig_mac_test_mode_cell_index(0x45ff, 0x4600, 10));
    try std.testing.expectEqual(@as(i32, -1), ran.srsran_ran_zig_mac_test_mode_cell_index(0x4600, 0x4600, 0));
}

test "M14 P33 DU config and remaining protocol boundary helpers" {
    var max_left: u32 = 999;
    var min_right: u32 = 999;
    ran.srsran_ran_zig_du_pucch_inner_bounds(100, 10, 4, 0, 0, &max_left, &min_right);
    try std.testing.expectEqual(@as(u32, 14), max_left);
    try std.testing.expectEqual(@as(u32, 100), min_right);
    ran.srsran_ran_zig_du_pucch_inner_bounds(100, 80, 1, 1, 95, &max_left, &min_right);
    try std.testing.expectEqual(@as(u32, 0), max_left);
    try std.testing.expectEqual(@as(u32, 80), min_right);
    ran.srsran_ran_zig_du_pucch_inner_bounds(101, 9, 1, 1, 55, &max_left, &min_right);
    try std.testing.expectEqual(@as(u32, 10), max_left);
    try std.testing.expectEqual(@as(u32, 55), min_right);

    var sr: u32 = 0;
    var csi: u32 = 0;
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_pucch_sr_csi_resources(10, 4, 4, 20.0, 1, 20.0, &sr, &csi));
    try std.testing.expectEqual(@as(u32, 4), sr);
    try std.testing.expectEqual(@as(u32, 4), csi);
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_pucch_sr_csi_resources(10, 4, 4, 10.0, 1, 30.0, &sr, &csi));
    try std.testing.expectEqual(@as(u32, 4), sr);
    try std.testing.expectEqual(@as(u32, 3), csi);
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_pucch_sr_csi_resources(10, 8, 4, 10.0, 0, 0.0, &sr, &csi));
    try std.testing.expectEqual(@as(u32, 8), sr);
    try std.testing.expectEqual(@as(u32, 0), csi);
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_pucch_sr_csi_resources(0, 4, 4, 10.0, 0, 0.0, &sr, &csi));

    try std.testing.expectEqual(@as(u32, 14), ran.srsran_ran_zig_du_max_pucch_symbols(0, 0));
    try std.testing.expectEqual(@as(u32, 12), ran.srsran_ran_zig_du_max_pucch_symbols(1, 2));
    try std.testing.expectEqual(@as(u32, 14), ran.srsran_ran_zig_du_max_pucch_symbols(1, 20));

    var first: u32 = 0;
    var second: u32 = 0;
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_pusch_td_dup_counts(4, 4, 2, 16, &first, &second));
    try std.testing.expectEqual(@as(u32, 4), first);
    try std.testing.expectEqual(@as(u32, 4), second);
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_pusch_td_dup_counts(10, 4, 4, 16, &first, &second));
    try std.testing.expectEqual(@as(u32, 6), first);
    try std.testing.expectEqual(@as(u32, 0), second);
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_pusch_td_dup_counts(16, 4, 2, 16, &first, &second));
    try std.testing.expectEqual(@as(u32, 0), first);
    try std.testing.expectEqual(@as(u32, 0), second);

    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_metric_entry_missing(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_metric_entry_missing(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_test_mode_rnti_in_range(0x4600, 0x4600, 10));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_test_mode_rnti_in_range(0x4609, 0x4600, 10));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_test_mode_rnti_in_range(0x460a, 0x4600, 10));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_test_mode_rnti_in_range(0x45ff, 0x4600, 10));
}

test "M15 P36 DU manager resource/UE core and RLF/capability helpers" {
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_manager_running(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_manager_running(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_index_invalid(0xffff, 0xffff));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_ue_index_invalid(1, 0xffff));

    const lens1 = [_]u32{ 10, 10, 10 };
    const lens2 = [_]u32{ 10, 11, 10 };
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_si_segments_uniform(0, null));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_si_segments_uniform(1, &lens1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_si_segments_uniform(3, &lens1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_si_segments_uniform(3, &lens2));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_metrics_init_flags(0, 1, 1));
    try std.testing.expectEqual(@as(u32, 3), ran.srsran_ran_zig_du_metrics_init_flags(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_du_metrics_init_flags(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_rlf_promote_cause(1, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_rlf_promote_cause(0, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_rlf_promote_cause(1, 1));
    try std.testing.expectEqual(@as(u32, 1200), ran.srsran_ran_zig_rlf_timer_ms(1, 1000, 200));
    try std.testing.expectEqual(@as(u32, 1000), ran.srsran_ran_zig_rlf_timer_ms(0, 1000, 200));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_rlf_cancel_by_crnti(1, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_rlf_cancel_by_crnti(1, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_rlf_release_cause_is_mac(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_rlf_release_cause_is_mac(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_index_available(0, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_ue_index_available(1, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_ue_index_available(0, 0));
    try std.testing.expectEqual(@as(u32, 10), ran.srsran_ran_zig_du_cell_max_ues(10, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 7), ran.srsran_ran_zig_du_cell_max_ues(10, 1, 7, 0, 0));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_du_cell_max_ues(10, 1, 7, 1, 4));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_drb_stop_once(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_drb_stop_once(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_meas_gap_length(1, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_meas_gap_length(0, 0));
    try std.testing.expectEqual(@as(u32, 3), ran.srsran_ran_zig_meas_gap_length(0, 1));
    try std.testing.expectEqual(@as(u32, 3), ran.srsran_ran_zig_meas_gap_length(0, 2));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_meas_gap_length(1, 3));
    try std.testing.expectEqual(@as(u32, 5), ran.srsran_ran_zig_meas_gap_length(0, 4));
    try std.testing.expectEqual(@as(u32, 0xffffffff), ran.srsran_ran_zig_meas_gap_length(0, 5));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_ue_caps_dl_mcs_table(1, 1, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ue_caps_dl_mcs_table(1, 1, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_ue_caps_dl_mcs_table(1, 0, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ue_caps_dl_mcs_table(1, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_ue_caps_ul_mcs_table(1, 0, 1, 1, 1, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ue_caps_ul_mcs_table(1, 0, 1, 1, 0, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ue_caps_ul_mcs_table(1, 0, 1, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_ue_caps_ul_mcs_table(1, 0, 1, 0, 0, 1, 0));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_ue_caps_ul_mcs_table(2, 0, 1, 0, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_ue_caps_ul_mcs_table(2, 1, 0, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_ue_caps_interleaving(1, 1, 1, 0, 2));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_ue_caps_interleaving(1, 1, 0, 1, 2));
    try std.testing.expectEqual(@as(u32, 3), ran.srsran_ran_zig_ue_caps_bounded(10, 1, 3, 4));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_ue_caps_bounded(10, 0, 3, 4));
    try std.testing.expectEqual(@as(u32, 20), ran.srsran_ran_zig_ue_caps_harq_limit(30, 1, 1, 1, 20, 16, 0, 0));
    try std.testing.expectEqual(@as(u32, 16), ran.srsran_ran_zig_ue_caps_harq_limit(30, 1, 1, 0, 20, 16, 0, 0));
    try std.testing.expectEqual(@as(u32, 30), ran.srsran_ran_zig_ue_caps_harq_limit(30, 0, 0, 0, 20, 16, 0, 1));
    try std.testing.expectEqual(@as(u32, 30), ran.srsran_ran_zig_ue_caps_harq_limit(30, 0, 0, 0, 20, 16, 1, 0));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_ue_caps_dci_field_size(4, 0, 5, 4));
    try std.testing.expectEqual(@as(u32, 5), ran.srsran_ran_zig_ue_caps_dci_field_size(5, 1, 6, 4));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_ue_caps_dci_field_size(4, 1, 3, 4));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_ue_caps_ul_harq_mode_b(1, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ue_caps_ul_harq_mode_b(1, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_ue_caps_ul_harq_mode_b(1, 0, 1, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_ue_caps_ul_harq_mode_b(1, 0, 1, 0));
}

test "M15 P37 DU-high procedure and test-mode helpers" {
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_cell_start_failed(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_cell_start_failed(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_cell_stop_timeout(50, 50));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_cell_stop_timeout(49, 50));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_param_config_precheck(0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_du_param_config_precheck(1, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), ran.srsran_ran_zig_du_param_config_precheck(1, 0, 1, 0));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_du_param_config_precheck(2, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_param_config_precheck(2, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_setup_retries_exhausted(3, 3));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_setup_retries_exhausted(2, 3));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_setup_can_retry(1, 3));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_setup_can_retry(2, 3));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_setup_can_retry(0, 1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_setup_abort(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_setup_abort(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_reset_cause_present(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_reset_needs_all(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_ue_reset_needs_all(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ric_config_precheck(0, 1));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_du_ric_config_precheck(1, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_ric_config_precheck(1, 1));
    try std.testing.expectEqual(@as(u32, 50), ran.srsran_ran_zig_du_prb_ratio_limit(50, 100));
    try std.testing.expectEqual(@as(u32, 100), ran.srsran_ran_zig_du_prb_ratio_limit(150, 100));
    try std.testing.expectEqual(@as(u32, 273), ran.srsran_ran_zig_du_prb_ratio_limit(100, 273));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_cell_stop_action(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_cell_stop_action(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_lookup_missing(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_ue_lookup_missing(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_creation_outcome_missing(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_rnti_invalid(0, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_ue_rnti_invalid(5, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_release_timeout_wait(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_ue_release_timeout_wait(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_config_change_detected(0, 0, 0, 0, 0, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_ue_config_change_detected(1, 0, 0, 0, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_ue_config_change_detected(0, 0, 0, 0, 0, 0, 0, 0));
    var v_ri_bits: u32 = 99;
    var v_pad: u32 = 99;
    var v_i11: u32 = 99;
    var v_i13: u32 = 99;
    var v_i2: u32 = 99;
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_test_mode_csi_layout(2, 1, 2, &v_ri_bits, &v_pad, &v_i11, &v_i13, &v_i2));
    try std.testing.expectEqual(@as(u32, 1), v_ri_bits);
    try std.testing.expectEqual(@as(u32, 0), v_pad);
    try std.testing.expectEqual(@as(u32, 2), v_i11);
    try std.testing.expectEqual(@as(u32, 0), v_i13);
    try std.testing.expectEqual(@as(u32, 0), v_i2);
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_test_mode_csi_layout(4, 2, 4, &v_ri_bits, &v_pad, &v_i11, &v_i13, &v_i2));
    try std.testing.expectEqual(@as(u32, 2), v_ri_bits);
    try std.testing.expectEqual(@as(u32, 0), v_pad);
    try std.testing.expectEqual(@as(u32, 3), v_i11);
    try std.testing.expectEqual(@as(u32, 1), v_i13);
    try std.testing.expectEqual(@as(u32, 1), v_i2);
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_test_mode_auto_ack_enabled(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_test_mode_auto_ack_enabled(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_test_mode_history_present(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_test_mode_history_present(0));
}

test "M15 P38 DU-high wiring/executor/converter helpers" {
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_high_stop_skip(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_high_stop_skip(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_executor_needs_decoration(0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_executor_needs_decoration(0, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_executor_needs_decoration(0, 0, 1, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_executor_needs_decoration(1, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_executor_should_decorate_strands(0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_executor_should_decorate_strands(0, 1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_executor_should_decorate_strands(1, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_e2_agent_present(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_e2_agent_present(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_metrics_notifier_use_external(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_metrics_notifier_use_external(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_metrics_collector_present(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_metrics_collector_present(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_duplex_is_fdd(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_duplex_is_fdd(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_rlc_metrics_missing(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_rlc_metrics_missing(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_si_config_present(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_si_config_present(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_du_pucch_cfg_present(1, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_du_pucch_cfg_present(1, 0));
}

test "M15 P39 CU-CP routine and mobility helpers" {
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_ptr_missing(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_ptr_missing(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_ptr_present(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_ptr_present(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_remaining_nonzero(2));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_remaining_nonzero(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_decrement_zero(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_decrement_zero(1));
    try std.testing.expectEqual(@as(u32, 1700), ran.srsran_ran_zig_cu_cp_ho_timeout_ms(1000, 500, 200));
    try std.testing.expectEqual(@as(u32, 1500), ran.srsran_ran_zig_cu_cp_ho_target_timeout_ms(500));
    try std.testing.expectEqual(@as(u32, 2700), ran.srsran_ran_zig_cu_cp_ho_release_timer_ms(1700));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_unpack_failed(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_unpack_failed(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_security_context_ready(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_security_context_ready(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_cu_up_index_valid(1, 0xffff));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_cu_up_index_valid(0xffff, 0xffff));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_map_entry_missing(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_map_entry_missing(1));
}

test "M15 P40 CU-CP controller/processor/repository/security helpers" {
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_flag_false(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_flag_false(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_flag_true(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_flag_true(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_invalid_index(0xffff, 0xffff));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_invalid_index(1, 0xffff));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_optional_present(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_optional_id_valid(1, 5, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_optional_id_valid(1, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_optional_id_valid(0, 5, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_conn_accept(1, 0, 2));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_cu_cp_conn_accept(0, 2, 2));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_conn_accept(0, 1, 2));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_conn_close_needed(1, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_conn_close_needed(1, 1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_metrics_enabled(1, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_metrics_enabled(1, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_metrics_registry_present(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_list_empty(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_list_empty(2));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_cu_up_selection_better(0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_cu_up_selection_better(1, 2, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_cu_up_selection_better(3, 2, 1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_mobility_ho_precheck(0, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 2), ran.srsran_ran_zig_cu_cp_mobility_ho_precheck(1, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 3), ran.srsran_ran_zig_cu_cp_mobility_ho_precheck(1, 0, 1, 0));
    try std.testing.expectEqual(@as(u32, 4), ran.srsran_ran_zig_cu_cp_mobility_ho_precheck(1, 0, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_mobility_ho_precheck(1, 0, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_cu_cp_security_select_ok(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_cu_cp_security_select_ok(0));
}

test "M15 P41 E2/NGAP/RRC remaining protocol helpers" {
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_flag_true(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_flag_true(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_flag_false(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_flag_false(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_ptr_missing(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_ptr_missing(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_map_entry_missing(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_map_entry_missing(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_container_empty(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_container_empty(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_container_nonempty(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_container_nonempty(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_with_ue_context(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_with_ue_context(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_debug_enabled(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_debug_enabled(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_srb_missing(0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_srb_missing(1));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_cell_count_valid(1, 12));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_cell_count_valid(0, 12));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_cell_count_valid(13, 12));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_gnb_ue_id_is_gnb(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_gnb_ue_id_is_gnb(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_octet_length_valid(9, 9));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_octet_length_valid(8, 9));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_ran_function_usable(1, 10));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_ran_function_usable(1, 0));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_ran_function_usable(0, 10));
}

test "M15 P42 E1AP/F1AP/F1U/CU-UP helpers" {
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_ptr_present(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_ptr_present(0));
    try std.testing.expectEqual(@as(u32, 1), ran.srsran_ran_zig_proto_srb0_check(1));
    try std.testing.expectEqual(@as(u32, 0), ran.srsran_ran_zig_proto_srb0_check(0));
}
