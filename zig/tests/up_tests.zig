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
