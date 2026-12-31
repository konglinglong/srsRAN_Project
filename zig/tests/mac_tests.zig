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
