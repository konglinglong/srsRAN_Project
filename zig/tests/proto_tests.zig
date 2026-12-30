const std = @import("std");
const proto = @import("proto");

fn hexTo32(hex: *const [64]u8) [32]u8 {
    var out: [32]u8 = undefined;
    _ = std.fmt.hexToBytes(&out, hex) catch unreachable;
    return out;
}

test "M6 security algorithm selection and NIA0 rejection" {
    const supp_int = [_]u8{ 1, 1, 1 };
    const supp_enc = [_]u8{ 1, 1, 1 };
    const pref_int = [_]u8{ 2, 1, 3, 0 };
    const pref_enc = [_]u8{ 2, 0, 1, 3 };
    var integ: u32 = 0;
    var ciph: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_security_select_algorithms(&supp_int, &supp_enc, &pref_int, &pref_enc, &integ, &ciph));
    try std.testing.expectEqual(@as(u32, 2), integ);
    try std.testing.expectEqual(@as(u32, 2), ciph);

    const pref_int_nia0 = [_]u8{ 0, 1, 3, 2 };
    try std.testing.expectEqual(@as(c_int, 1), proto.srsran_proto_zig_security_select_algorithms(&supp_int, &supp_enc, &pref_int_nia0, &pref_enc, &integ, &ciph));
}

test "M6 security KDF, key generation and truncation" {
    const k_gnb = hexTo32("45cbc3f8a81193fd5c5229300d59edf812e998a115ec4e0ce903ba89367e2628");
    const expect_rrc_enc = hexTo32("52a995dff89bc294bd89ffb137a29f2466a09e992386c8d1df7892964c6fb522");
    const expect_rrc_int = hexTo32("534208f43b924efb677d95f93dbcbcb05c2cc2fda0f318a1e0ce35b9db5e80a5");
    const expect_up_enc = hexTo32("7ce20670bbbcc5904087c0d42653c540152052d3dfbc3f05869b7f920095be68");
    const expect_up_int = hexTo32("1ac74475a60bea4b4002a0439b722361d0deb4584095599e5806eae4f67656d8");
    var rrc_enc: [32]u8 = undefined;
    var rrc_int: [32]u8 = undefined;
    var up_enc: [32]u8 = undefined;
    var up_int: [32]u8 = undefined;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_security_generate_k_rrc(&rrc_enc, &rrc_int, &k_gnb, 2, 0));
    try std.testing.expectEqualSlices(u8, &expect_rrc_enc, &rrc_enc);
    try std.testing.expectEqualSlices(u8, &expect_rrc_int, &rrc_int);
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_security_generate_k_up(&up_enc, &up_int, &k_gnb, 2, 0));
    try std.testing.expectEqualSlices(u8, &expect_up_enc, &up_enc);
    try std.testing.expectEqualSlices(u8, &expect_up_int, &up_int);

    const k_in = hexTo32("c4c7bc798ab94e3d354cd6608e79aa92f5569df46519507850051e36f018ca5f");
    const expect_star = hexTo32("82fe5b109099321225a953633c4fec579051652b77f472b33840127bdfa7a655");
    var star: [32]u8 = undefined;
    try std.testing.expectEqual(@as(c_int, 0), proto.srsran_proto_zig_security_generate_k_ng_ran_star(&star, &k_in, 32, 561));
    try std.testing.expectEqualSlices(u8, &expect_star, &star);

    const k_256 = hexTo32("d46259077dd393da0b503ac713c38f57c05623c8a37b346aa4e041a08ea62a07");
    const expect_128 = [_]u8{ 0xc0, 0x56, 0x23, 0xc8, 0xa3, 0x7b, 0x34, 0x6a, 0xa4, 0xe0, 0x41, 0xa0, 0x8e, 0xa6, 0x2a, 0x07 };
    var out_128: [16]u8 = undefined;
    proto.srsran_proto_zig_security_truncate_key(&out_128, &k_256);
    try std.testing.expectEqualSlices(u8, &expect_128, &out_128);
}

test "M6 security nonce, preamble and tail byte helpers" {
    var nonce: [16]u8 = undefined;
    proto.srsran_proto_zig_security_nea2_nonce(&nonce, 0x398a59b4, 0x15, 1);
    try std.testing.expectEqual(@as(u8, 0x39), nonce[0]);
    try std.testing.expectEqual(@as(u8, 0xb4), nonce[3]);
    try std.testing.expectEqual(@as(u8, (0x15 << 3) | 4), nonce[4]);
    try std.testing.expectEqual(@as(u8, 0), nonce[5]);
    var preamble: [8]u8 = undefined;
    proto.srsran_proto_zig_security_nia2_preamble(&preamble, 0x398a59b4, 0x15, 1);
    try std.testing.expectEqual(@as(u8, 0x39), preamble[0]);
    try std.testing.expectEqual(@as(u8, (0x15 << 3) | 4), preamble[4]);
    var tail: u8 = 0xff;
    proto.srsran_proto_zig_security_zero_tail_byte(&tail, 5);
    try std.testing.expectEqual(@as(u8, 0xf8), tail);
}
