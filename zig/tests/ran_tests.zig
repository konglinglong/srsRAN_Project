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
