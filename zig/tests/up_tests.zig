const std = @import("std");
const up = @import("up");

test "M7 UP PDCP SN/window/header baseline" {
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_pdcp_sn_size_valid(12));
    try std.testing.expectEqual(@as(u32, 2048), up.srsran_up_zig_pdcp_window_size(12));
    try std.testing.expectEqual(@as(u32, 0xabcde), up.srsran_up_zig_pdcp_compute_count(2, 0x2bcde, 18));
    try std.testing.expectEqual(@as(u32, 0x1000), up.srsran_up_zig_pdcp_rx_count(0x0FFF, 0, 12));
    try std.testing.expectEqual(@as(u32, 4), up.srsran_up_zig_pdcp_rx_count(0x002, 4, 12));
}

test "M7 UP RLC helpers" {
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_rlc_am_status_nack_size(12, 0, 0));
    try std.testing.expectEqual(@as(u32, 8), up.srsran_up_zig_rlc_am_status_nack_size(18, 1, 1));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_am_status_can_merge(5, 0, 0xffff, 0, 0, 6, 0, 0, 0, 0, 64));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_am_status_can_merge(5, 1, 10, 0, 0, 6, 0, 0, 0, 0, 64));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_am_status_can_merge(5, 0, 0xffff, 1, 255, 63, 0, 0, 0, 0, 64));

    var si: u32 = 0;
    var hlen: u32 = 0;
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_um_tx_si_action(0, 100, 120, 1, 2, 4, &si, &hlen));
    try std.testing.expectEqual(@as(u32, 0), si);
    try std.testing.expectEqual(@as(u32, 1), hlen);
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_um_tx_si_action(0, 100, 50, 1, 2, 4, &si, &hlen));
    try std.testing.expectEqual(@as(u32, 1), si);
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_um_tx_si_action(10, 100, 100, 1, 2, 4, &si, &hlen));
    try std.testing.expectEqual(@as(u32, 2), si);
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_um_tx_si_action(10, 100, 20, 1, 2, 4, &si, &hlen));
    try std.testing.expectEqual(@as(u32, 3), si);

    try std.testing.expectEqual(@as(u32, 37), up.srsran_up_zig_rlc_um_rx_mod_base(10, 5, 32, 64));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_um_sn_in_reassembly_window(5, 10, 32, 64));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_um_sn_in_reassembly_window(10, 10, 32, 64));

    try std.testing.expectEqual(@as(u32, 3), up.srsran_up_zig_rlc_am_tx_mod_base(5, 2, 64));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_am_inside_tx_window(5, 2, 64, 32));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_am_valid_ack_sn(3, 2, 64, 32));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_am_valid_ack_sn(2, 2, 64, 32));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_am_is_tx_window_full(1, 0, 0, 0, 64));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_am_is_tx_window_full(0, 5, 0, 2, 64));
}

test "M7 UP SDAP/GTPU/NRU helpers" {
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_sdap_add_mapping_action(0, 0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_sdap_add_mapping_action(1, 0));
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_sdap_add_mapping_action(0, 1));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_sdap_handle_sdu_action(1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_sdap_handle_sdu_action(0));

    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_flags_valid(1, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_flags_valid(2, 1, 0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_flags_valid(1, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_flags_valid(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_msg_type_valid(255));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_msg_type_valid(26));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_msg_type_valid(31));
    try std.testing.expectEqual(@as(u32, 108), up.srsran_up_zig_gtpu_get_length(100, 0, 2, 4));
    try std.testing.expectEqual(@as(u32, 104), up.srsran_up_zig_gtpu_get_length(100, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_ext_comprehension_check(0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_ext_comprehension_check(0x84));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_ext_comprehension_check(0x81));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_ext_comprehension_check(0xc1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_ext_comprehension_check(0x40));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_ext_comprehension_check(0x20));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_ext_comprehension_check(0x3f));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_ext_comprehension_check(0xff));

    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_nru_get_pdu_type(0x00));
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_nru_get_pdu_type(0x20));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_nru_pdu_length_valid(2));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_nru_pdu_length_valid(3));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_nru_pdu_length_valid(0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_nru_pdu_type_matches(0, 0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_nru_pdu_type_matches(1, 0));
}

test "M7 UP PSUP/F1-U helpers" {
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_psup_pdu_type_matches(0, 0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_psup_pdu_type_matches(1, 0));
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_psup_padding_bytes(0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_psup_padding_bytes(1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_psup_padding_bytes(2));

    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_f1u_discard_block_action(10, 2, 12));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_f1u_discard_block_action(10, 2, 13));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_f1u_status_changed(1, 0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_f1u_status_changed(1, 1));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_f1u_send_dd_status_action(1, 0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_f1u_send_dd_status_action(0, 1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_f1u_send_dd_status_action(0, 0));
}

test "M7 UP gateway and CU-UP integration helpers" {
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gateway_udp_pdu_too_long(100, 99));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gateway_udp_pdu_too_long(99, 99));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gateway_udp_segment_limit_reached(4, 4));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gateway_udp_segment_limit_reached(3, 4));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gateway_udp_burst_limit_exceeded(256));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gateway_udp_burst_limit_exceeded(257));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gateway_sctp_notif_size_ok(16, 16));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gateway_sctp_notif_size_ok(15, 16));

    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_cu_up_security_update_action(1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_cu_up_security_update_action(0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_cu_up_no_ng_ran_action(0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_cu_up_no_ng_ran_action(1));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_cu_up_response_success_update(1, 1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_cu_up_response_success_update(1, 0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_cu_up_conn_loss_break_action(0, 1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_cu_up_conn_loss_break_action(0, 0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_cu_up_setup_result_action(1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_cu_up_setup_result_action(0));
}

test "M7 UP NR-U limits/padding and ROHC profile bitmap" {
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_nru_nof_discard_blocks_valid(8, 8));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_nru_nof_discard_blocks_valid(9, 8));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_nru_nof_lost_sn_ranges_valid(32, 32));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_nru_nof_lost_sn_ranges_valid(33, 32));
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_nru_padding_bytes(0));
    try std.testing.expectEqual(@as(u32, 3), up.srsran_up_zig_nru_padding_bytes(3));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_nru_padding_bytes(2));

    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rohc_profile_bitmap_valid(0x1ff));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rohc_profile_bitmap_valid(0x200));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rohc_profile_is_enabled(0x10, 4));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rohc_profile_is_enabled(0x10, 3));
    try std.testing.expectEqual(@as(u32, 0x11), up.srsran_up_zig_rohc_profile_set(0x10, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rohc_profile_set(0x10, 4, 0));
    try std.testing.expectEqual(@as(u32, 0x10), up.srsran_up_zig_rohc_profile_set(0x10, 16, 0));
}

test "M7 UP C ABI null output pointer guards" {
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_pdcp_unpack_sn(12, 0, 0, 0, null));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_pdcp_pack_header(12, 0, 0, null));
    var si: u32 = 0;
    var hlen: u32 = 0;
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_um_tx_si_action(0, 10, 10, 2, 2, 2, null, &hlen));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_um_tx_si_action(0, 10, 10, 2, 2, 2, &si, null));
}
