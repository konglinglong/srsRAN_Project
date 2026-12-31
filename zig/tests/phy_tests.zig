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

test "M9 PHY short block encoder helpers" {
    var out1: [1]u8 = undefined;
    const in1 = [_]u8{1};
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_encode(&out1, 1, &in1, 1, 1));
    try std.testing.expectEqual(@as(u8, 1), out1[0]);

    var out6: [6]u8 = undefined;
    const in2 = [_]u8{ 1, 0 };
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_encode(&out6, 6, &in2, 2, 2));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 1, 0, 1, 1, 0, 1 }, &out6);

    var out32: [32]u8 = undefined;
    const in3 = [_]u8{ 1, 0, 1 };
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_encode(&out32, 32, &in3, 3, 1));
    try std.testing.expectEqualSlices(
        u8,
        &[_]u8{ 1, 0, 1, 0, 0, 1, 0, 1, 1, 0, 0, 0, 1, 1, 1, 1, 0, 1, 1, 1, 0, 1, 1, 0, 0, 1, 0, 0, 0, 0, 0, 1 },
        &out32,
    );
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_short_block_encode(null, 32, &in3, 3, 1));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_short_block_encode(&out32, 32, &in3, 0, 1));
}

test "M9 PHY short block detector helpers" {
    // One-bit detection uses the first rate-matched sample.
    var out1: [1]u8 = undefined;
    const in1 = [_]i8{ 10, 10 };
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_detect(&out1, 1, &in1, 2, 2, null));
    try std.testing.expectEqual(@as(u8, 0), out1[0]);
    const neg1 = [_]i8{ -10, -10 };
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_detect(&out1, 1, &neg1, 2, 2, null));
    try std.testing.expectEqual(@as(u8, 1), out1[0]);
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_short_block_detect(&out1, 1, &in1, 1, 2, null));

    // Two-bit detection correlates with the four extended codewords.
    var out2: [2]u8 = undefined;
    const in2 = [_]i8{ 10, 10, 9 };
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_detect(&out2, 2, &in2, 3, 1, null));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0, 0 }, &out2);

    // Build the even-valued codeword lookup table for three output bits.
    var detect_table: [4 * 32]i8 = undefined;
    for (0..4) |idx| {
        var msg: [11]u8 = undefined;
        for (0..11) |j| msg[j] = @intCast(((2 * idx) >> @intCast(j)) & 1);
        var cdwd: [32]u8 = undefined;
        try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_encode(&cdwd, 32, &msg, 11, 1));
        for (0..32) |j| detect_table[idx * 32 + j] = if (cdwd[j] == 0) 1 else -1;
    }
    var out3: [3]u8 = undefined;
    var lLR: [32]i8 = undefined;
    for (0..32) |j| lLR[j] = detect_table[32 + j] * 120;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_detect(&out3, 3, &lLR, 32, 1, &detect_table));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0, 1, 0 }, &out3);
    for (0..32) |j| lLR[j] = -detect_table[32 + j] * 120;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_detect(&out3, 3, &lLR, 32, 1, &detect_table));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 1, 1, 0 }, &out3);

    // Invalid spans are rejected and the output is marked with ones.
    var bad: [3]u8 = undefined;
    const short_in = [_]i8{ 10, 10, 10, 10, 10, 10, 10, 10 };
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_short_block_detect(&bad, 3, &short_in, short_in.len, 2, &detect_table));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 1, 1, 1 }, &bad);
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_short_block_detect(null, 0, &short_in, short_in.len, 2, &detect_table));
}

test "M9 PHY polar encoder and rate matching helpers" {
    const enc_in = [_]u8{ 1, 0, 1, 1, 0, 0, 1, 0 };
    var enc_out: [8]u8 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_encode(&enc_out, enc_out.len, &enc_in, 3));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0, 1, 1, 1, 1, 0, 1, 0 }, &enc_out);
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_polar_encode(&enc_out, 4, &enc_in, 3));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_polar_encode(&enc_out, enc_out.len, &enc_in, 0));

    const perm = [_]u16{ 3, 1, 0, 2, 7, 5, 4, 6 };
    const bits = [_]u8{ 1, 0, 1, 1, 0, 0, 1, 0 };
    var matched: [12]u8 = undefined;
    // Identity-rate matching (E = N = 8, no repetition).
    var out8: [8]u8 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_rate_match(&out8, out8.len, &bits, bits.len, 8, &perm, 8, 4, 0));
    const interleaved = [_]u8{ bits[3], bits[1], bits[0], bits[2], bits[7], bits[5], bits[4], bits[6] };
    try std.testing.expectEqualSlices(u8, &interleaved, &out8);

    // Repetition E = 12.
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_rate_match(&matched, matched.len, &bits, bits.len, 8, &perm, 12, 4, 0));
    try std.testing.expectEqualSlices(u8, &interleaved, matched[0..8]);
    try std.testing.expectEqualSlices(u8, interleaved[0..4], matched[8..12]);

    // Puncturing E = 5, K = 2.
    var punct: [5]u8 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_rate_match(&punct, punct.len, &bits, bits.len, 8, &perm, 5, 2, 0));
    try std.testing.expectEqualSlices(u8, interleaved[3..8], &punct);

    // Shortening E = 5, K = 4.
    var short: [5]u8 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_rate_match(&short, short.len, &bits, bits.len, 8, &perm, 5, 4, 0));
    try std.testing.expectEqualSlices(u8, interleaved[0..5], &short);

    // Internal bit interleaver with E = 4 (shortening since 16*K > 7*E).
    var ibil_out: [4]u8 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_rate_match(&ibil_out, ibil_out.len, &bits, bits.len, 8, &perm, 4, 2, 1));
    // Ch interleaver for E=4 has T=3: input order [0,3,1,2].
    const ibil_src = [_]u8{ interleaved[0], interleaved[1], interleaved[2], interleaved[3] };
    try std.testing.expectEqualSlices(u8, &[_]u8{ ibil_src[0], ibil_src[3], ibil_src[1], ibil_src[2] }, &ibil_out);

    const ident = [_]u16{ 0, 1, 2, 3, 4, 5, 6, 7 };
    const llr_in = [_]i8{ 10, -20, 30, -40, 50 };
    var llr_out: [8]i8 = undefined;
    // Rate dematching: puncturing inserts zeros in the first N-E positions.
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_rate_dematch(&llr_out, llr_out.len, &llr_in, llr_in.len, 8, 5, 2, &ident, 0));
    try std.testing.expectEqualSlices(i8, &[_]i8{ 0, 0, 0, 10, -20, 30, -40, 50 }, &llr_out);

    // Shortening sets trailing LLRs to +infinity (127).
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_rate_dematch(&llr_out, llr_out.len, &llr_in, llr_in.len, 8, 5, 4, &ident, 0));
    try std.testing.expectEqualSlices(i8, &[_]i8{ 10, -20, 30, -40, 50, 127, 127, 127 }, &llr_out);

    // Repetition promotes repeated LLRs using promotion sum.
    const llr_rep = [_]i8{ 10, -20, 30, -40, 50, 60, 70, 80, 115, 10, 120, 120 };
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_rate_dematch(&llr_out, llr_out.len, &llr_rep, llr_rep.len, 8, 12, 4, &ident, 0));
    try std.testing.expectEqualSlices(i8, &[_]i8{ 127, -10, 127, 80, 50, 60, 70, 80 }, &llr_out);

    // Block deinterleaver maps y[j] to output[perm[j]].
    const llr_bits = [_]i8{ 10, -20, 30, -40, 50, -60, 70, -80 };
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_polar_rate_dematch(&llr_out, llr_out.len, &llr_bits, llr_bits.len, 8, 8, 4, &perm, 0));
    try std.testing.expectEqualSlices(i8, &[_]i8{ 30, -20, -40, 10, 70, -60, -80, 50 }, &llr_out);
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_polar_rate_dematch(null, 8, &llr_bits, llr_bits.len, 8, 8, 4, &perm, 0));
}

test "M9 PHY pseudo-random generator helpers" {
    // Reference TS 38.211 Section 5.2.1 sequence generator.
    const nc = 1600;
    const len = 177;
    var x1_seq: [nc + 31 + len]u8 = undefined;
    var x2_seq: [nc + 31 + len]u8 = undefined;
    @memset(&x1_seq, 0);
    @memset(&x2_seq, 0);
    const c_init: u32 = 0x1234_5678;
    for (0..31) |n| x2_seq[n] = @intCast((c_init >> @intCast(n)) & 1);
    x1_seq[0] = 1;
    for (0..nc + len) |n| {
        x1_seq[n + 31] = (x1_seq[n + 3] + x1_seq[n]) & 1;
        x2_seq[n + 31] = (x2_seq[n + 3] + x2_seq[n + 2] + x2_seq[n + 1] + x2_seq[n]) & 1;
    }

    var x1: u32 = 0;
    var x2: u32 = 0;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_prg_init(c_init, &x1, &x2));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_prg_init(c_init, null, &x2));

    var offset1: usize = 0;
    while (offset1 + 28 <= len) : (offset1 += 28) {
        const c = phy.srsran_phy_zig_prg_step(&x1, &x2, 28);
        var bit: usize = 0;
        while (bit < 28) : (bit += 1) {
            const expected = x1_seq[nc + offset1 + bit] ^ x2_seq[nc + offset1 + bit];
            try std.testing.expectEqual(expected, (c >> @intCast(31 - bit)) & 1);
        }
    }
    const rem: u32 = @intCast(len - offset1);
    const cr = phy.srsran_phy_zig_prg_step(&x1, &x2, rem);
    var rbit: u32 = 0;
    while (rbit < rem) : (rbit += 1) {
        const expected = x1_seq[nc + offset1 + rbit] ^ x2_seq[nc + offset1 + rbit];
        try std.testing.expectEqual(expected, (cr >> @intCast(31 - rbit)) & 1);
    }

    // step64 must match three explicit steps and advance must match repeated steps.
    var sx1: u32 = 0;
    var sx2: u32 = 0;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_prg_init(c_init, &sx1, &sx2));
    var ax1 = sx1;
    var ax2 = sx2;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_prg_advance(&ax1, &ax2, 100));
    var rep: u32 = 0;
    while (rep < 100) : (rep += 1) {
        _ = phy.srsran_phy_zig_prg_step(&sx1, &sx2, 1);
    }
    try std.testing.expectEqual(sx1, ax1);
    try std.testing.expectEqual(sx2, ax2);

    // Compare step64 against explicit 28+28+8 from the same pre-step state.
    var p1: u32 = 0;
    var p2: u32 = 0;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_prg_init(c_init, &p1, &p2));
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_prg_advance(&p1, &p2, 100));
    var q1 = p1;
    var q2 = p2;
    const q64 = phy.srsran_phy_zig_prg_step64(&q1, &q2);
    const t1 = phy.srsran_phy_zig_prg_step(&p1, &p2, 28);
    const t2 = phy.srsran_phy_zig_prg_step(&p1, &p2, 28);
    const t3 = phy.srsran_phy_zig_prg_step(&p1, &p2, 8);
    const expected64 = (@as(u64, t1) << 32) | (@as(u64, t2) << 4) | (@as(u64, t3) >> 24);
    try std.testing.expectEqual(expected64, q64);
    try std.testing.expectEqual(p1, q1);
    try std.testing.expectEqual(p2, q2);
    try std.testing.expectEqual(@as(u64, 0), phy.srsran_phy_zig_prg_step64(null, &q2));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_prg_step(&p1, &p2, 0));
}

test "M9 PHY linear interpolator helpers" {
    const in_alt = [_]f32{ 0, 0, 1, 0, 2, 0, 3, 0, 4, 0 };
    var out_alt: [20]f32 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_interpolate_linear(&out_alt, 10, &in_alt, 5, 0, 2));
    const exp_alt = [_]f32{ 0, 0, 0.5, 0, 1, 0, 1.5, 0, 2, 0, 2.5, 0, 3, 0, 3.5, 0, 4, 0, 4, 0 };
    for (exp_alt, 0..) |v, i| try std.testing.expectApproxEqAbs(v, out_alt[i], 1e-5);

    const in_late = [_]f32{ 1, 0, 1, 0, 2, 0, 4, 0 };
    var out_late: [28]f32 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_interpolate_linear(&out_late, 14, &in_late, 4, 2, 3));
    const exp_late = [_]f32{ 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 1, 0, 4.0 / 3.0, 0, 5.0 / 3.0, 0, 2, 0, 8.0 / 3.0, 0, 10.0 / 3.0, 0, 4, 0, 4, 0, 4, 0 };
    for (exp_late, 0..) |v, i| try std.testing.expectApproxEqAbs(v, out_late[i], 1e-5);

    var copy_out: [6]f32 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_interpolate_linear(&copy_out, 3, &in_late, 3, 0, 1));
    try std.testing.expectEqualSlices(f32, in_late[0..6], &copy_out);
    var fill_out: [4]f32 = undefined;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_interpolate_linear(&fill_out, 2, &in_late, 1, 0, 1));
    try std.testing.expectEqualSlices(f32, &[_]f32{ 1, 0, 1, 0 }, &fill_out);
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_interpolate_linear(null, 2, &in_late, 1, 0, 1));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_interpolate_linear(&fill_out, 2, &in_late, 1, 0, 0));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_interpolate_linear(&fill_out, 2, &in_late, 3, 0, 2));
}
