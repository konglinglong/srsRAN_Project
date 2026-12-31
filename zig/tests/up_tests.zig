const std = @import("std");
const up = @import("up");

test "M7 UP PDCP SN/window/header baseline" {
    try std.testing.expectEqual(@as(u32, 1), up.srsran_up_zig_pdcp_sn_size_valid(12));
    try std.testing.expectEqual(@as(u32, 2048), up.srsran_up_zig_pdcp_window_size(12));
    try std.testing.expectEqual(@as(u32, 0xabcde), up.srsran_up_zig_pdcp_compute_count(2, 0x2bcde, 18));
    try std.testing.expectEqual(@as(u32, 0x1000), up.srsran_up_zig_pdcp_rx_count(0x0FFF, 0, 12));
    try std.testing.expectEqual(@as(u32, 4), up.srsran_up_zig_pdcp_rx_count(0x002, 4, 12));
}
