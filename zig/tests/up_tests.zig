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

test "M11 PSUP DL header encode/decode" {
    var info = up.PsupDlInfo{
        .pdu_type = 0,
        .rqi = 0,
        .qos_flow_id = 0x13,
        .has_ppi = 0,
        .ppi = 0,
        .spare_first = 0,
        .spare_third = 0,
        .has_timestamp = 0,
        .timestamp = 0,
        .has_qfi_sn = 0,
        .qfi_sn = 0,
    };
    var buf = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_psup_encode_dl_header(&info, &buf, buf.len));
    try std.testing.expectEqualSlices(u8, &.{ 0x00, 0x13 }, buf[0..2]);

    var out: up.PsupDlInfo = undefined;
    try std.testing.expectEqual(
        @as(u32, 0),
        up.srsran_up_zig_psup_decode_dl_header(buf[0..2], 2, 0, &out),
    );
    try std.testing.expectEqual(@as(u32, 0x13), out.qos_flow_id);
    try std.testing.expectEqual(@as(u32, 0), out.has_ppi);
    try std.testing.expectEqual(@as(u32, 0), out.has_timestamp);
    try std.testing.expectEqual(@as(u32, 0), out.has_qfi_sn);

    info.qos_flow_id = 0x18;
    info.has_ppi = 1;
    info.ppi = 1;
    info.has_timestamp = 1;
    info.timestamp = 0xffeeddccbbaa9988;
    info.has_qfi_sn = 1;
    info.qfi_sn = 0x996601;
    try std.testing.expectEqual(@as(u32, 14), up.srsran_up_zig_psup_encode_dl_header(&info, &buf, buf.len));
    try std.testing.expectEqualSlices(
        u8,
        &.{ 0x0c, 0x98, 0x20, 0xff, 0xee, 0xdd, 0xcc, 0xbb, 0xaa, 0x99, 0x88, 0x99, 0x66, 0x01 },
        buf[0..14],
    );

    const packed_largest = [_]u8{
        0x0c, 0x94, 0xa0, 0x99, 0xee, 0xdd, 0xcc, 0xbb, 0xaa, 0x55, 0x88, 0xcc, 0x66, 0x01,
    };
    try std.testing.expectEqual(
        @as(u32, 0),
        up.srsran_up_zig_psup_decode_dl_header(&packed_largest, packed_largest.len, 0, &out),
    );
    try std.testing.expectEqual(@as(u32, 0x14), out.qos_flow_id);
    try std.testing.expectEqual(@as(u32, 1), out.has_ppi);
    try std.testing.expectEqual(@as(u32, 5), out.ppi);
    try std.testing.expectEqual(@as(u64, 0x99eeddccbbaa5588), out.timestamp);
    try std.testing.expectEqual(@as(u32, 0xcc6601), out.qfi_sn);
    try std.testing.expectEqual(@as(u32, 0), out.spare_first);
    try std.testing.expectEqual(@as(u32, 0), out.spare_third);

    info.has_timestamp = 0;
    info.has_qfi_sn = 0;
    info.ppi = 6;
    info.qos_flow_id = 0x11;
    try std.testing.expectEqual(@as(u32, 6), up.srsran_up_zig_psup_encode_dl_header(&info, &buf, buf.len));
    try std.testing.expectEqualSlices(u8, &.{ 0x00, 0x91, 0xc0, 0x00, 0x00, 0x00 }, buf[0..6]);

    const spare_pkt = [_]u8{ 0x01, 0x85, 0x45 };
    try std.testing.expectEqual(
        @as(u32, 0),
        up.srsran_up_zig_psup_decode_dl_header(&spare_pkt, spare_pkt.len, 0, &out),
    );
    try std.testing.expectEqual(@as(u32, 1), out.spare_first);
    try std.testing.expectEqual(@as(u32, 2), out.ppi);
    try std.testing.expectEqual(@as(u32, 5), out.spare_third);

    try std.testing.expectEqual(
        @as(u32, 1),
        up.srsran_up_zig_psup_decode_dl_header(&spare_pkt, spare_pkt.len, 1, &out),
    );
    try std.testing.expectEqual(
        @as(u32, 2),
        up.srsran_up_zig_psup_decode_dl_header(&spare_pkt, 1, 0, &out),
    );
    try std.testing.expectEqual(
        @as(u32, 0),
        up.srsran_up_zig_psup_encode_dl_header(&info, null, 0),
    );
}

test "M11 GTP-U base and optional header encode/decode" {
    var info = up.GtpuHeaderEncodeInfo{
        .version = 1,
        .protocol_type = 1,
        .ext_hdr = 0,
        .seq_number_present = 0,
        .n_pdu_present = 0,
        .message_type = 255,
        .length = 10,
        .teid = 1,
        .seq_number = 0,
        .n_pdu = 0,
        .next_ext_hdr_type = 0,
    };
    var buf = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    try std.testing.expectEqual(@as(u32, 8), up.srsran_up_zig_gtpu_encode_header(&info, &buf, buf.len));
    try std.testing.expectEqualSlices(u8, &.{ 0x30, 0xff, 0x00, 0x0a, 0x00, 0x00, 0x00, 0x01 }, buf[0..8]);

    var out: up.GtpuHeaderInfo = undefined;
    try std.testing.expectEqual(
        @as(u32, 1),
        up.srsran_up_zig_gtpu_decode_header(&buf, 8, &out),
    );
    try std.testing.expectEqual(@as(u32, 1), out.version);
    try std.testing.expectEqual(@as(u32, 1), out.protocol_type);
    try std.testing.expectEqual(@as(u32, 0), out.ext_hdr);
    try std.testing.expectEqual(@as(u32, 255), out.message_type);
    try std.testing.expectEqual(@as(u32, 10), out.length);
    try std.testing.expectEqual(@as(u32, 1), out.teid);

    info.ext_hdr = 1;
    info.seq_number_present = 1;
    info.n_pdu_present = 0;
    info.length = 14;
    info.teid = 0x01020304;
    info.seq_number = 0xabcd;
    info.n_pdu = 0x12;
    info.next_ext_hdr_type = 0x20;
    try std.testing.expectEqual(@as(u32, 12), up.srsran_up_zig_gtpu_encode_header(&info, &buf, buf.len));
    try std.testing.expectEqualSlices(
        u8,
        &.{ 0x36, 0xff, 0x00, 0x0e, 0x01, 0x02, 0x03, 0x04, 0xab, 0xcd, 0x12, 0x20 },
        buf[0..12],
    );
    try std.testing.expectEqual(
        @as(u32, 1),
        up.srsran_up_zig_gtpu_decode_header(&buf, 12, &out),
    );
    try std.testing.expectEqual(@as(u32, 1), out.ext_hdr);
    try std.testing.expectEqual(@as(u32, 1), out.seq_number_present);
    try std.testing.expectEqual(@as(u32, 0), out.n_pdu_present);
    try std.testing.expectEqual(@as(u32, 0xabcd), out.seq_number);
    try std.testing.expectEqual(@as(u32, 0x12), out.n_pdu);
    try std.testing.expectEqual(@as(u32, 0x20), out.next_ext_hdr_type);

    info.seq_number_present = 0;
    info.next_ext_hdr_type = 0x40;
    try std.testing.expectEqual(@as(u32, 12), up.srsran_up_zig_gtpu_encode_header(&info, &buf, buf.len));
    try std.testing.expectEqual(@as(u8, 0x34), buf[0]);

    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_decode_header(&buf, 7, &out));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_encode_header(&info, &buf, 8));
}

test "M11 GTP-U IE recovery/private extension/error indication" {
    var buf = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 };
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_gtpu_encode_ie_recovery(0, &buf, buf.len));
    try std.testing.expectEqualSlices(u8, &.{ 0x0e, 0x00 }, buf[0..2]);
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_gtpu_encode_ie_recovery(7, &buf, buf.len));
    try std.testing.expectEqualSlices(u8, &.{ 0x0e, 0x07 }, buf[0..2]);

    const value = [_]u8{0xab};
    try std.testing.expectEqual(
        @as(u32, 6),
        up.srsran_up_zig_gtpu_encode_ie_private_extension(0x1234, &value, value.len, &buf, buf.len),
    );
    try std.testing.expectEqualSlices(u8, &.{ 0xff, 0x00, 0x03, 0x12, 0x34, 0xab }, buf[0..6]);
    try std.testing.expectEqual(
        @as(u32, 0),
        up.srsran_up_zig_gtpu_encode_ie_private_extension(0x1234, &value, value.len, &buf, 5),
    );

    const hdr = [_]u8{ 0x30, 0xff, 0x00, 0x00, 0x01, 0x02, 0x03, 0x04 };
    var teid: u32 = 0;
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_read_teid(&hdr, hdr.len, &teid));
    try std.testing.expectEqual(@as(u32, 0x01020304), teid);
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_read_teid(&hdr, 7, &teid));

    const err_v4 = [_]u8{
        0x10, 0x01, 0x02, 0x03, 0x04, 0x85, 0x00, 0x04, 0x0a, 0x35, 0x01, 0x02,
    };
    var info: up.GtpuErrorIndication = undefined;
    try std.testing.expectEqual(
        @as(u32, 0),
        up.srsran_up_zig_gtpu_decode_error_indication(&err_v4, err_v4.len, &info),
    );
    try std.testing.expectEqual(@as(u32, 0x01020304), info.teid_i);
    try std.testing.expectEqual(@as(u32, 4), info.peer_addr_len);
    try std.testing.expectEqualSlices(u8, &.{ 0x0a, 0x35, 0x01, 0x02 }, info.peer_addr[0..4]);

    const err_v6 = [_]u8{
        0x10, 0x00, 0x00, 0x00, 0x01, 0x85, 0x00, 0x10, 0x20, 0x01, 0x0d, 0xb8, 0x00, 0x00, 0x00, 0x00,
        0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01,
    };
    try std.testing.expectEqual(
        @as(u32, 0),
        up.srsran_up_zig_gtpu_decode_error_indication(&err_v6, err_v6.len, &info),
    );
    try std.testing.expectEqual(@as(u32, 16), info.peer_addr_len);
    try std.testing.expectEqualSlices(
        u8,
        &.{ 0x20, 0x01, 0x0d, 0xb8, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01 },
        info.peer_addr[0..16],
    );

    const bad_type = [_]u8{ 0x11, 0, 0, 0, 0 };
    try std.testing.expectEqual(
        @as(u32, 1),
        up.srsran_up_zig_gtpu_decode_error_indication(&bad_type, bad_type.len, &info),
    );
    try std.testing.expectEqual(@as(u32, 0x11), info.bad_ie_type);
    const bad_len = [_]u8{ 0x10, 0, 0, 0, 1, 0x85, 0x00, 0x03 };
    try std.testing.expectEqual(
        @as(u32, 4),
        up.srsran_up_zig_gtpu_decode_error_indication(&bad_len, bad_len.len, &info),
    );
    try std.testing.expectEqual(@as(u32, 3), info.peer_addr_len);
}

test "M11 P4 UP PDCP/RLC helpers" {
    try std.testing.expectEqual(@as(u32, 3), up.srsran_up_zig_pdcp_factory_nof_crypto_workers(3));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_pdcp_metrics_should_report(0, 1, 2));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_pdcp_metrics_should_report(1, 1, 2));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_pdcp_metrics_should_report(1, 4, 4));
    try std.testing.expectEqual(@as(u32, 0x80), up.srsran_up_zig_pdcp_pdu_dc_mask());
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_mode_class(0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_mode_class(1));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_mode_class(3));
    try std.testing.expectEqual(@as(u32, 2), up.srsran_up_zig_rlc_mode_class(4));
    try std.testing.expectEqual(@as(u32, 3), up.srsran_up_zig_rlc_mode_class(9));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_metrics_should_report(5, 5, 5));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_metrics_should_report(5, 5, 6));
    try std.testing.expectEqual(@as(u32, 11), up.srsran_up_zig_rlc_tm_rx_sdu_length(11));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_tm_tx_sdu_fits(10, 10));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_tm_tx_sdu_fits(11, 10));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_tm_tx_sdu_empty(0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_tm_tx_sdu_empty(1));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_am_pdu_empty(0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_am_has_payload(4, 3));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_am_has_payload(3, 3));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_am_poll_requested(1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_rlc_am_status_needed(0, 0));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_rlc_am_status_needed(0, 1));
}

test "M13 P23 GTP-U demux effective TEID helpers" {
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_demux_read_teid_required(0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_demux_read_teid_required(1));
    try std.testing.expectEqual(@as(u32, 0x1234), up.srsran_up_zig_gtpu_demux_effective_teid(0, 0x1234, 0x5678));
    try std.testing.expectEqual(@as(u32, 0x5678), up.srsran_up_zig_gtpu_demux_effective_teid(1, 0x1234, 0x5678));
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_gtpu_demux_drop_warning(1, 1));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_demux_drop_warning(1, 0));
    try std.testing.expectEqual(@as(u32, 0), up.srsran_up_zig_gtpu_demux_drop_warning(0, 1));
}
