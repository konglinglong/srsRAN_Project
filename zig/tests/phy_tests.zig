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

test "M9 PHY low-PAPR sequence argument helpers" {
    var arg6: [6]i32 = undefined;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_low_papr_arg(6, 0, 0, &arg6, 6));
    try std.testing.expectEqualSlices(i32, &[_]i32{ -3, -1, 3, 3, -1, -3 }, &arg6);
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_low_papr_arg(6, 30, 0, &arg6, 6));
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_low_papr_arg(6, 0, 0, &arg6, 5));
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_low_papr_arg(6, 0, 0, null, 6));

    var arg12: [12]i32 = undefined;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_low_papr_arg(12, 1, 0, &arg12, 12));
    try std.testing.expectEqualSlices(
        i32,
        &[_]i32{ -3, 3, 1, -3, 1, 3, -1, -1, 1, 3, 3, 3 },
        &arg12,
    );

    var arg30: [30]i32 = undefined;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_low_papr_arg(30, 0, 0, &arg30, 30));
    try std.testing.expectEqualSlices(i32, &[_]i32{ -2, -6, -12, -20, -30, -42, -56, -10, -28, -48, -8, -32, -58, -24, -54, -24, -58, -32, -8, -48, -28, -10, -56, -42, -30, -20, -12, -6, -2, 0 }, &arg30);

    var arg36: [36]i32 = undefined;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_low_papr_arg(36, 0, 0, &arg36, 36));
    try std.testing.expectEqualSlices(
        i32,
        &[_]i32{ 0, -2, -6, -12, -20, -30, -42, -56, -10, -28, -48, -8, -32, -58, -24, -54, -24, -58, -32, -8, -48, -28, -10, -56, -42, -30, -20, -12, -6, -2, 0, 0, -2, -6, -12, -20 },
        &arg36,
    );
    var arg36v1: [36]i32 = undefined;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_low_papr_arg(36, 0, 1, &arg36v1, 36));
    try std.testing.expectEqualSlices(
        i32,
        &[_]i32{ 0, -4, -12, -24, -40, -60, -22, -50, -20, -56, -34, -16, -2, -54, -48, -46, -48, -54, -2, -16, -34, -56, -20, -50, -22, -60, -40, -24, -12, -4, 0, 0, -4, -12, -24, -40 },
        &arg36v1,
    );
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_low_papr_arg(36, 0, 2, &arg36v1, 36));
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_low_papr_arg(31, 0, 0, &arg36, 31));
}

test "M9 PHY modulation mapper helpers" {
    const inv_sqrt2: f32 = 0.70710678118654752440;

    // BPSK and pi/2-BPSK in complex float.
    var out: [16]f32 = undefined;
    const bits = [_]u8{0b0110_0000};
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_modulation_map_cf(&out, 4, &bits, 4, 1, null, 0));
    try std.testing.expectApproxEqAbs(inv_sqrt2, out[0], 1e-6);
    try std.testing.expectApproxEqAbs(inv_sqrt2, out[1], 1e-6);
    try std.testing.expectApproxEqAbs(-inv_sqrt2, out[2], 1e-6);
    try std.testing.expectApproxEqAbs(-inv_sqrt2, out[3], 1e-6);
    try std.testing.expectApproxEqAbs(-inv_sqrt2, out[4], 1e-6);
    try std.testing.expectApproxEqAbs(-inv_sqrt2, out[5], 1e-6);
    try std.testing.expectApproxEqAbs(inv_sqrt2, out[6], 1e-6);
    try std.testing.expectApproxEqAbs(inv_sqrt2, out[7], 1e-6);

    const pi2_bits = [_]u8{0b0011_0000};
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_modulation_map_cf(&out, 4, &pi2_bits, 4, 0, null, 0));
    // bits 0,0,1,1: even(0)=+s,+s; odd(0)=-s,+s; even(1)=-s,-s; odd(1)=+s,-s.
    try std.testing.expectApproxEqAbs(inv_sqrt2, out[0], 1e-6);
    try std.testing.expectApproxEqAbs(inv_sqrt2, out[1], 1e-6);
    try std.testing.expectApproxEqAbs(-inv_sqrt2, out[2], 1e-6);
    try std.testing.expectApproxEqAbs(inv_sqrt2, out[3], 1e-6);
    try std.testing.expectApproxEqAbs(-inv_sqrt2, out[4], 1e-6);
    try std.testing.expectApproxEqAbs(-inv_sqrt2, out[5], 1e-6);
    try std.testing.expectApproxEqAbs(inv_sqrt2, out[6], 1e-6);
    try std.testing.expectApproxEqAbs(-inv_sqrt2, out[7], 1e-6);

    // QPSK table mapping and packed remainder handling.
    var table4: [8]f32 = undefined;
    for (0..8) |i| table4[i] = @floatFromInt(i * 10);
    const qpsk_bits = [_]u8{ 0x1B, 0x90 };
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_modulation_map_cf(&out, 6, &qpsk_bits, 12, 2, &table4, 4));
    try std.testing.expectEqualSlices(f32, &[_]f32{ 0, 10, 20, 30, 40, 50, 60, 70, 40, 50, 20, 30 }, out[0..12]);

    // 16-QAM, 64-QAM and 256-QAM generic table mapping.
    var table16: [32]f32 = undefined;
    for (0..32) |i| table16[i] = @floatFromInt(i);
    var table64: [128]f32 = undefined;
    for (0..128) |i| table64[i] = @floatFromInt(i);
    var table256: [512]f32 = undefined;
    for (0..512) |i| table256[i] = @floatFromInt(i);
    const qam16_bits = [_]u8{ 0x0F, 0x12, 0x30 };
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_modulation_map_cf(&out, 5, &qam16_bits, 20, 4, &table16, 16));
    try std.testing.expectEqualSlices(f32, &[_]f32{ 0, 1, 30, 31, 2, 3, 4, 5, 6, 7 }, out[0..10]);
    const qam64_bits = [_]u8{ 0, 0, 0, 0x10, 0x50 };
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_modulation_map_cf(&out, 6, &qam64_bits, 36, 6, &table64, 64));
    try std.testing.expectEqualSlices(f32, &[_]f32{ 0, 1, 0, 1, 0, 1, 0, 1, 8, 9, 10, 11 }, out[0..12]);
    const qam256_bits = [_]u8{ 0, 255, 7 };
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_modulation_map_cf(&out, 3, &qam256_bits, 24, 8, &table256, 256));
    try std.testing.expectEqualSlices(f32, &[_]f32{ 0, 1, 510, 511, 14, 15 }, out[0..6]);

    // Complex int8 output for BPSK, pi/2-BPSK and QPSK.
    var out_i8: [16]i8 = undefined;
    const ci8_table = [_]i8{ 0, 1, 2, 3, 4, 5, 6, 7 };
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_modulation_map_ci8(&out_i8, 4, &qpsk_bits, 8, 2, &ci8_table, 4));
    try std.testing.expectEqualSlices(i8, &[_]i8{ 0, 1, 2, 3, 4, 5, 6, 7 }, out_i8[0..8]);
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_modulation_map_ci8(&out_i8, 4, &bits, 4, 1, null, 0));
    try std.testing.expectEqualSlices(i8, &[_]i8{ 1, 1, -1, -1, -1, -1, 1, 1 }, out_i8[0..8]);
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_modulation_map_ci8(&out_i8, 4, &pi2_bits, 4, 0, null, 0));
    try std.testing.expectEqualSlices(i8, &[_]i8{ 1, 1, -1, 1, -1, -1, 1, -1 }, out_i8[0..8]);

    // Invalid arguments.
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_modulation_map_cf(null, 4, &bits, 4, 1, null, 0));
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_modulation_map_cf(&out, 4, &bits, 3, 1, null, 0));
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_modulation_map_cf(&out, 4, &bits, 4, 3, null, 0));
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_modulation_map_cf(&out, 4, &qpsk_bits, 8, 2, null, 0));
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_modulation_map_ci8(null, 4, &bits, 4, 1, null, 0));
}

test "M9 PHY PRACH threshold flag helpers" {
    // rx=1, scs=kHz1_25(4), format=zero(0), zcz=0, combine=true -> orange (1)
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_prach_threshold_flag(1, 4, 0, 0, 1));
    // rx=1, same format/zcz=14 -> red (0)
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_prach_threshold_flag(1, 4, 0, 14, 1));
    // rx=2, same -> green (2)
    try std.testing.expectEqual(@as(i32, 2), phy.srsran_phy_zig_prach_threshold_flag(2, 4, 0, 0, 1));
    // Unsupported rx ports or combine_symbols=false -> red.
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_prach_threshold_flag(3, 4, 0, 0, 1));
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_prach_threshold_flag(1, 4, 0, 0, 0));
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_prach_threshold_flag(1000, 4, 0, 0, 1));
}

test "M9 PHY PUCCH validator helpers" {
    const base = phy.PucchValidatorParams{
        .bwp_start_rb = 0,
        .bwp_size_rb = 52,
        .starting_prb = 1,
        .second_hop_present = 0,
        .second_hop_prb = 0,
        .nof_prb = 10,
        .start_symbol_index = 2,
        .nof_symbols = 4,
        .cp_extended = 0,
        .ce_nof_prb = 275,
        .ce_nof_symbols = 14,
        .ce_nof_rx_ports = 4,
        .ports_count = 1,
        .nof_harq_ack = 1,
        .sr_opportunity = 0,
        .initial_cyclic_shift = 0,
        .n_id = 0,
        .nof_sr = 0,
        .nof_csi_part1 = 2,
        .nof_csi_part2 = 0,
        .occ_length = 2,
        .effective_code_rate = 0.5,
    };
    var p = base;
    p.nof_symbols = 1;
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p.bwp_start_rb = 274;
    p.bwp_size_rb = 2;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p = base;
    p.nof_symbols = 1;
    p.starting_prb = 52;
    try std.testing.expectEqual(@as(i32, 2), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p = base;
    p.nof_symbols = 1;
    p.second_hop_present = 1;
    p.second_hop_prb = 52;
    try std.testing.expectEqual(@as(i32, 3), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p = base;
    p.nof_symbols = 3;
    try std.testing.expectEqual(@as(i32, 4), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p = base;
    p.nof_symbols = 1;
    p.start_symbol_index = 14;
    try std.testing.expectEqual(@as(i32, 5), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p = base;
    p.nof_symbols = 1;
    p.initial_cyclic_shift = 12;
    try std.testing.expectEqual(@as(i32, 6), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p = base;
    p.nof_symbols = 1;
    p.n_id = 1024;
    try std.testing.expectEqual(@as(i32, 7), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p = base;
    p.nof_symbols = 1;
    p.nof_harq_ack = 0;
    p.sr_opportunity = 0;
    try std.testing.expectEqual(@as(i32, 8), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p = base;
    p.nof_symbols = 1;
    p.nof_harq_ack = 3;
    try std.testing.expectEqual(@as(i32, 9), phy.srsran_phy_zig_pucch_validate_format0(&p));
    p = base;
    p.nof_symbols = 1;
    p.ports_count = 0;
    try std.testing.expectEqual(@as(i32, 10), phy.srsran_phy_zig_pucch_validate_format0(&p));
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_pucch_validate_format0(null));

    p = base;
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pucch_validate_format1(&p));
    p.ce_nof_prb = 10;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_pucch_validate_format1(&p));
    p = base;
    p.starting_prb = 52;
    try std.testing.expectEqual(@as(i32, 2), phy.srsran_phy_zig_pucch_validate_format1(&p));
    p = base;
    p.second_hop_present = 1;
    p.second_hop_prb = 52;
    try std.testing.expectEqual(@as(i32, 3), phy.srsran_phy_zig_pucch_validate_format1(&p));
    p = base;
    p.start_symbol_index = 12;
    p.nof_symbols = 4;
    try std.testing.expectEqual(@as(i32, 4), phy.srsran_phy_zig_pucch_validate_format1(&p));
    p = base;
    p.ce_nof_symbols = 2;
    try std.testing.expectEqual(@as(i32, 5), phy.srsran_phy_zig_pucch_validate_format1(&p));
    p = base;
    p.ports_count = 0;
    try std.testing.expectEqual(@as(i32, 6), phy.srsran_phy_zig_pucch_validate_format1(&p));
    p = base;
    p.ports_count = 5;
    try std.testing.expectEqual(@as(i32, 7), phy.srsran_phy_zig_pucch_validate_format1(&p));

    p = base;
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pucch_validate_format2(&p));
    p.starting_prb = 43;
    try std.testing.expectEqual(@as(i32, 2), phy.srsran_phy_zig_pucch_validate_format2(&p));
    p = base;
    p.start_symbol_index = 12;
    try std.testing.expectEqual(@as(i32, 3), phy.srsran_phy_zig_pucch_validate_format2(&p));
    p = base;
    p.ce_nof_symbols = 2;
    try std.testing.expectEqual(@as(i32, 4), phy.srsran_phy_zig_pucch_validate_format2(&p));
    p = base;
    p.ports_count = 0;
    try std.testing.expectEqual(@as(i32, 5), phy.srsran_phy_zig_pucch_validate_format2(&p));
    p = base;
    p.ports_count = 5;
    try std.testing.expectEqual(@as(i32, 6), phy.srsran_phy_zig_pucch_validate_format2(&p));
    p = base;
    p.nof_csi_part2 = 1;
    try std.testing.expectEqual(@as(i32, 7), phy.srsran_phy_zig_pucch_validate_format2(&p));
    p = base;
    p.effective_code_rate = 0.81;
    try std.testing.expectEqual(@as(i32, 8), phy.srsran_phy_zig_pucch_validate_format2(&p));
    p = base;
    p.nof_harq_ack = 0;
    p.nof_sr = 0;
    p.nof_csi_part1 = 0;
    try std.testing.expectEqual(@as(i32, 9), phy.srsran_phy_zig_pucch_validate_format2(&p));

    p = base;
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pucch_validate_format3(&p));
    p.nof_prb = 17;
    try std.testing.expectEqual(@as(i32, 10), phy.srsran_phy_zig_pucch_validate_format3(&p));
    p = base;
    p.effective_code_rate = 0.81;
    try std.testing.expectEqual(@as(i32, 8), phy.srsran_phy_zig_pucch_validate_format3(&p));
    p = base;
    p.nof_harq_ack = 2;
    p.nof_sr = 0;
    p.nof_csi_part1 = 0;
    p.nof_csi_part2 = 0;
    try std.testing.expectEqual(@as(i32, 9), phy.srsran_phy_zig_pucch_validate_format3(&p));

    p = base;
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pucch_validate_format4(&p));
    p.occ_length = 3;
    try std.testing.expectEqual(@as(i32, 10), phy.srsran_phy_zig_pucch_validate_format4(&p));
    p = base;
    p.effective_code_rate = 0.81;
    try std.testing.expectEqual(@as(i32, 8), phy.srsran_phy_zig_pucch_validate_format4(&p));
    p = base;
    p.nof_harq_ack = 0;
    p.nof_sr = 0;
    try std.testing.expectEqual(@as(i32, 9), phy.srsran_phy_zig_pucch_validate_format4(&p));
}

test "M9 PHY PDSCH validator helpers" {
    const base = phy.PdschValidatorParams{
        .dmrs_symbol_mask = (1 << 2) | (1 << 7) | (1 << 11),
        .reserved_symbol_mask = 0,
        .bwp_start_rb = 0,
        .bwp_size_rb = 52,
        .freq_alloc_bwp_valid = 1,
        .vrb_mask_contiguous = 1,
        .cp_extended = 0,
        .dmrs_symbol_mask_size = 14,
        .dmrs_is_type1 = 1,
        .nof_cdm_groups_without_data = 1,
        .start_symbol_index = 2,
        .nof_symbols = 12,
        .nof_codewords = 1,
        .tbs_lbrm_bytes = 3168,
    };
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pdsch_validate(&base));
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_pdsch_validate(null));

    var p = base;
    p.freq_alloc_bwp_valid = 0;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.dmrs_symbol_mask_size = 1;
    try std.testing.expectEqual(@as(i32, 2), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.dmrs_symbol_mask = 0;
    try std.testing.expectEqual(@as(i32, 3), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.dmrs_symbol_mask = (1 << 2) | (1 << 7) | (1 << 11);
    p.start_symbol_index = 3;
    try std.testing.expectEqual(@as(i32, 4), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.dmrs_symbol_mask = 1 << 13;
    p.nof_symbols = 10;
    try std.testing.expectEqual(@as(i32, 5), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.nof_symbols = 13;
    try std.testing.expectEqual(@as(i32, 6), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.dmrs_is_type1 = 0;
    try std.testing.expectEqual(@as(i32, 7), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.nof_cdm_groups_without_data = 3;
    try std.testing.expectEqual(@as(i32, 8), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.vrb_mask_contiguous = 0;
    try std.testing.expectEqual(@as(i32, 9), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.nof_codewords = 2;
    try std.testing.expectEqual(@as(i32, 10), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.tbs_lbrm_bytes = 0;
    try std.testing.expectEqual(@as(i32, 11), phy.srsran_phy_zig_pdsch_validate(&p));
    p = base;
    p.reserved_symbol_mask = 1 << 7;
    try std.testing.expectEqual(@as(i32, 12), phy.srsran_phy_zig_pdsch_validate(&p));
    // Extended CP uses 12 symbols per slot.
    p = base;
    p.cp_extended = 1;
    p.dmrs_symbol_mask_size = 12;
    p.dmrs_symbol_mask = (1 << 2) | (1 << 8);
    p.nof_symbols = 10;
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pdsch_validate(&p));
}

test "M9 PHY PDCCH validator helpers" {
    const base = phy.PdcchValidatorParams{
        .duration = 1,
        .cp_extended = 0,
        .start_symbol_index = 0,
        .cce_to_reg_interleaved = 0,
        .reg_bundle_size = 2,
        .interleaver_size = 2,
        .aggregation_level = 1,
        .nof_freq_resources = 6,
        .cce_index = 0,
        .payload_empty = 0,
        .nof_layers = 1,
    };
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pdcch_validate(&base));
    var p = base;
    p.duration = 4;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_pdcch_validate(&p));
    p = base;
    p.start_symbol_index = 14;
    try std.testing.expectEqual(@as(i32, 2), phy.srsran_phy_zig_pdcch_validate(&p));
    p = base;
    p.cce_to_reg_interleaved = 1;
    p.duration = 1;
    p.reg_bundle_size = 3;
    try std.testing.expectEqual(@as(i32, 3), phy.srsran_phy_zig_pdcch_validate(&p));
    p = base;
    p.cce_to_reg_interleaved = 1;
    p.interleaver_size = 4;
    try std.testing.expectEqual(@as(i32, 4), phy.srsran_phy_zig_pdcch_validate(&p));
    p = base;
    p.aggregation_level = 3;
    try std.testing.expectEqual(@as(i32, 5), phy.srsran_phy_zig_pdcch_validate(&p));
    p = base;
    p.aggregation_level = 8;
    try std.testing.expectEqual(@as(i32, 6), phy.srsran_phy_zig_pdcch_validate(&p));
    p = base;
    p.payload_empty = 1;
    try std.testing.expectEqual(@as(i32, 7), phy.srsran_phy_zig_pdcch_validate(&p));
    p = base;
    p.nof_layers = 2;
    try std.testing.expectEqual(@as(i32, 8), phy.srsran_phy_zig_pdcch_validate(&p));
}

test "M9 PHY PUSCH validator helpers" {
    const base = phy.PuschValidatorParams{
        .dmrs_symbol_mask = (1 << 2) | (1 << 11),
        .bwp_start_rb = 0,
        .bwp_size_rb = 25,
        .ce_nof_prb = 273,
        .nof_tx_layers = 1,
        .ce_nof_tx_layers = 2,
        .rx_ports_count = 4,
        .ce_nof_rx_ports = 4,
        .harq_ack_bits = 0,
        .csi_part1_bits = 1,
        .tbs_lbrm_bytes = 3168,
        .cp_extended = 0,
        .dmrs_symbol_mask_size = 14,
        .start_symbol_index = 0,
        .nof_symbols = 14,
        .has_dmrs_configuration = 1,
        .dmrs_is_type1 = 1,
        .nof_cdm_groups_without_data = 2,
        .freq_alloc_bwp_valid = 1,
        .freq_alloc_contiguous = 1,
        .transform_nof_prbs_valid = 1,
        .csi_part2_size_valid = 1,
        .dc_position_present = 0,
        .dc_position = 0,
    };
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pusch_validate(&base));
    var p = base;
    p.ce_nof_prb = 20;
    try std.testing.expectEqual(@as(i32, 1), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.nof_tx_layers = 3;
    try std.testing.expectEqual(@as(i32, 2), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.rx_ports_count = 5;
    try std.testing.expectEqual(@as(i32, 3), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.freq_alloc_bwp_valid = 0;
    try std.testing.expectEqual(@as(i32, 4), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.harq_ack_bits = 12;
    try std.testing.expectEqual(@as(i32, 5), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.csi_part2_size_valid = 0;
    try std.testing.expectEqual(@as(i32, 6), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.tbs_lbrm_bytes = 0;
    try std.testing.expectEqual(@as(i32, 7), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.dmrs_symbol_mask_size = 1;
    try std.testing.expectEqual(@as(i32, 8), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.dmrs_symbol_mask = 0;
    try std.testing.expectEqual(@as(i32, 9), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.start_symbol_index = 3;
    try std.testing.expectEqual(@as(i32, 10), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.nof_symbols = 5;
    try std.testing.expectEqual(@as(i32, 11), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.nof_symbols = 15;
    try std.testing.expectEqual(@as(i32, 12), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.dmrs_is_type1 = 0;
    try std.testing.expectEqual(@as(i32, 13), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.nof_cdm_groups_without_data = 1;
    try std.testing.expectEqual(@as(i32, 14), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.has_dmrs_configuration = 0;
    p.nof_tx_layers = 2;
    try std.testing.expectEqual(@as(i32, 15), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.has_dmrs_configuration = 0;
    p.freq_alloc_contiguous = 0;
    try std.testing.expectEqual(@as(i32, 16), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.has_dmrs_configuration = 0;
    p.transform_nof_prbs_valid = 0;
    try std.testing.expectEqual(@as(i32, 17), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.dc_position_present = 1;
    p.dc_position = 273 * 12;
    try std.testing.expectEqual(@as(i32, 18), phy.srsran_phy_zig_pusch_validate(&p));
    p = base;
    p.dc_position_present = 1;
    p.dc_position = 273 * 12 - 1;
    try std.testing.expectEqual(@as(i32, 0), phy.srsran_phy_zig_pusch_validate(&p));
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

    // Build the even-valued codeword lookup table (up to 11 output bits).
    var detect_table: [1024 * 32]i8 = undefined;
    for (0..1024) |idx| {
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

    // Eleven-bit detection uses the full 1024-codeword table.
    var out11: [11]u8 = undefined;
    for (0..32) |j| lLR[j] = detect_table[1 * 32 + j] * 120;
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_short_block_detect(&out11, 11, &lLR, 32, 1, &detect_table));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0 }, &out11);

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

test "M11 P4 PHY comparison helpers" {
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_p4_eq_f64(2, 2));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_p4_eq_f64(2, 3));
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_p4_ne_f64(2, 3));
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_p4_lt_f64(2, 3));
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_p4_le_f64(3, 3));
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_p4_gt_f64(4, 3));
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_p4_ge_f64(3, 3));
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_p4_bool_identity(1));
    try std.testing.expectEqual(@as(u32, 0), phy.srsran_phy_zig_p4_bool_identity(0));
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_p4_factory_enabled());
    try std.testing.expectEqual(@as(u32, 1), phy.srsran_phy_zig_p4_anchor());
}
