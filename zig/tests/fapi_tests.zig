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
