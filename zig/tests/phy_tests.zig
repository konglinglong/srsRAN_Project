// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");
const phy = @import("phy");

test "M9 PHY LLR helpers" {
    try std.testing.expectEqual(@as(i8, 0), phy.srsran_phy_zig_llr_saturated_sum(0, 0));
    try std.testing.expectEqual(@as(i8, 2), phy.srsran_phy_zig_llr_saturated_sum(0, 2));
    try std.testing.expectEqual(@as(i8, 120), phy.srsran_phy_zig_llr_saturated_sum(120, 5));
    try std.testing.expectEqual(@as(i8, -120), phy.srsran_phy_zig_llr_saturated_sum(-100, -40));
    try std.testing.expectEqual(@as(i8, 0), phy.srsran_phy_zig_llr_saturated_sum(127, -127));
    try std.testing.expectEqual(@as(i8, 127), phy.srsran_phy_zig_llr_saturated_sum(127, 120));
    try std.testing.expectEqual(@as(i8, 127), phy.srsran_phy_zig_llr_promotion_sum(120, 120));
    try std.testing.expectEqual(@as(i8, -127), phy.srsran_phy_zig_llr_promotion_sum(-120, -120));
    try std.testing.expectEqual(@as(i8, 0), phy.srsran_phy_zig_llr_promotion_sum(127, -127));
    try std.testing.expectEqual(@as(i8, 120), phy.srsran_phy_zig_llr_quantize(24.0, 24.0));
    try std.testing.expectEqual(@as(i8, -120), phy.srsran_phy_zig_llr_quantize(-24.0, 24.0));
    try std.testing.expectEqual(@as(i8, 10), phy.srsran_phy_zig_llr_quantize(2.0, 24.0));
    try std.testing.expectEqual(@as(i8, 0), phy.srsran_phy_zig_llr_quantize(1.0, 0.0));
}

test "M9 PHY polar interleaver helpers" {
    var out: [27]u8 = undefined;
    var input: [27]u8 = undefined;
    for (&input, 0..) |*v, i| v.* = @intCast(i);
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_interleave(&out, &input, 27, 1));
    const expected_tx = [_]u8{ 1, 2, 3, 4, 5, 0, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26 };
    try std.testing.expectEqualSlices(u8, &expected_tx, &out);
    var restored: [27]u8 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_interleave(&restored, &out, 27, 0));
    try std.testing.expectEqualSlices(u8, &input, &restored);
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_polar_interleave(&out, &input, 165, 1));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_polar_interleave(null, &input, 27, 1));
}

test "M9 PHY CRC generic byte and bit helpers" {
    const data = [_]u8{ 0x01, 0x02, 0x03, 0x04 };
    try std.testing.expectEqual(@as(u32, 0x0), phy.srsran_phy_zig_crc_byte(0x1864cfb, 24, null, 0));
    try std.testing.expectEqual(@as(u32, 0x8e213e), phy.srsran_phy_zig_crc_byte(0x1864cfb, 24, &data, data.len));
    const bit_data = [_]u8{ 1, 0, 1, 0, 1, 1, 0, 0 };
    try std.testing.expectEqual(@as(u32, 0xa), phy.srsran_phy_zig_crc_bit(0x61, 6, &bit_data, bit_data.len));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_crc_bit(0, 0, &bit_data, bit_data.len));
}
