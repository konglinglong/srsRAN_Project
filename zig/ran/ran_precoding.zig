// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub const PrecodingComplex = extern struct {
    real: f32,
    imag: f32,
};

pub const PrecodingMatrix = extern struct {
    nof_layers: u32,
    nof_ports: u32,
    coef: [16]PrecodingComplex,
};

pub fn precodingSetCoef(m: *PrecodingMatrix, layer: u32, port: u32, re: f32, im: f32) void {
    m.coef[layer * m.nof_ports + port] = .{ .real = re, .imag = im };
}

pub export fn srsran_ran_zig_make_one_layer_one_port(
    nof_ports: u32,
    selected_i_port: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (selected_i_port >= nof_ports) return 1;
    if (nof_ports > 4) return 2;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 1;
    out.nof_ports = nof_ports;
    precodingSetCoef(out, 0, selected_i_port, 1.0, 0.0);
    return 0;
}

pub export fn srsran_ran_zig_make_one_layer_all_ports(
    nof_ports: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (nof_ports < 1 or nof_ports > 4) return 1;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 1;
    out.nof_ports = nof_ports;
    const weight: f32 = 1.0 / @sqrt(@as(f32, @floatFromInt(nof_ports)));
    var port: u32 = 0;
    while (port < nof_ports) : (port += 1) {
        precodingSetCoef(out, 0, port, weight, 0.0);
    }
    return 0;
}

pub export fn srsran_ran_zig_make_identity(
    nof_streams: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (nof_streams < 1 or nof_streams > 4) return 1;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = nof_streams;
    out.nof_ports = nof_streams;
    const weight: f32 = 1.0 / @sqrt(@as(f32, @floatFromInt(nof_streams)));
    var layer: u32 = 0;
    while (layer < nof_streams) : (layer += 1) {
        precodingSetCoef(out, layer, layer, weight, 0.0);
    }
    return 0;
}

pub export fn srsran_ran_zig_make_one_layer_two_ports(
    i_codebook: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    const sqrt_1_2: f32 = 0.7071067811865475244;
    const table = [_][2]PrecodingComplex{
        .{ .{ .real = sqrt_1_2, .imag = 0.0 }, .{ .real = sqrt_1_2, .imag = 0.0 } },
        .{ .{ .real = sqrt_1_2, .imag = 0.0 }, .{ .real = 0.0, .imag = sqrt_1_2 } },
        .{ .{ .real = sqrt_1_2, .imag = 0.0 }, .{ .real = -sqrt_1_2, .imag = 0.0 } },
        .{ .{ .real = sqrt_1_2, .imag = 0.0 }, .{ .real = 0.0, .imag = -sqrt_1_2 } },
    };
    if (i_codebook >= table.len) return 1;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 1;
    out.nof_ports = 2;
    precodingSetCoef(out, 0, 0, table[i_codebook][0].real, table[i_codebook][0].imag);
    precodingSetCoef(out, 0, 1, table[i_codebook][1].real, table[i_codebook][1].imag);
    return 0;
}

pub export fn srsran_ran_zig_make_two_layer_two_ports(
    i_codebook: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (i_codebook >= 2) return 1;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 2;
    out.nof_ports = 2;
    precodingSetCoef(out, 0, 0, 0.5, 0.0);
    precodingSetCoef(out, 0, 1, 0.5, 0.0);
    if (i_codebook == 0) {
        precodingSetCoef(out, 1, 0, 0.5, 0.0);
        precodingSetCoef(out, 1, 1, -0.5, 0.0);
    } else {
        precodingSetCoef(out, 1, 0, 0.0, 0.5);
        precodingSetCoef(out, 1, 1, 0.0, -0.5);
    }
    return 0;
}

pub fn precodingCreateHorizontalBeam(
    beam: *[2]PrecodingComplex,
    phase_increment_rad: f32,
    initial_phase_rad: f32,
    scaling: f32,
) void {
    const phase_cos: f32 = @cos(phase_increment_rad);
    const phase_sin: f32 = @sin(phase_increment_rad);
    var cur_re: f32 = scaling * @cos(initial_phase_rad);
    var cur_im: f32 = scaling * @sin(initial_phase_rad);
    var i: u32 = 0;
    while (i < 2) : (i += 1) {
        beam[i] = .{ .real = cur_re, .imag = cur_im };
        const next_re = cur_re * phase_cos - cur_im * phase_sin;
        const next_im = cur_re * phase_sin + cur_im * phase_cos;
        cur_re = next_re;
        cur_im = next_im;
    }
}

pub fn precodingPhaseIncrement(beam_id: u32) f32 {
    const pi_f64: f64 = 3.14159265358979323846;
    return @floatCast(@as(f64, 2.0) * pi_f64 * @as(f64, @floatFromInt(beam_id)) / 8.0);
}

pub fn precodingPolPhase(pol_shift_id: u32) f32 {
    const pi2_f64: f64 = 1.57079632679489661923;
    return @floatCast(pi2_f64 * @as(f64, @floatFromInt(pol_shift_id)));
}

pub fn precodingPolPhasePlusPi(pol_phase_shift_rad: f32) f32 {
    const pi_f64: f64 = 3.14159265358979323846;
    return @floatCast(@as(f64, pol_phase_shift_rad) + pi_f64);
}

pub fn precodingSetFourPortLayer(
    out: *PrecodingMatrix,
    layer: u32,
    beam_azimuth_id: u32,
    phase_increment_rad: f32,
    pol_phase_shift_rad: f32,
    scaling: f32,
) void {
    var beam: [2]PrecodingComplex = undefined;
    precodingCreateHorizontalBeam(&beam, phase_increment_rad, 0.0, scaling);
    precodingSetCoef(out, layer, 0, beam[0].real, beam[0].imag);
    precodingSetCoef(out, layer, 1, beam[1].real, beam[1].imag);
    _ = beam_azimuth_id;
    precodingCreateHorizontalBeam(&beam, phase_increment_rad, pol_phase_shift_rad, scaling);
    precodingSetCoef(out, layer, 2, beam[0].real, beam[0].imag);
    precodingSetCoef(out, layer, 3, beam[1].real, beam[1].imag);
}

pub export fn srsran_ran_zig_make_one_layer_four_ports_type1_sp_mode1(
    beam_azimuth_id: u32,
    pol_shift_id: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (beam_azimuth_id >= 8) return 1;
    if (pol_shift_id >= 4) return 2;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 1;
    out.nof_ports = 4;
    const scaling: f32 = 0.5;
    precodingSetFourPortLayer(
        out,
        0,
        beam_azimuth_id,
        precodingPhaseIncrement(beam_azimuth_id),
        precodingPolPhase(pol_shift_id),
        scaling,
    );
    return 0;
}

pub export fn srsran_ran_zig_make_two_layer_four_ports_type1_sp_mode1(
    beam_azimuth_id: u32,
    beam_offset_id: u32,
    pol_shift_id: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 4;
    if (beam_azimuth_id >= 8) return 1;
    if (beam_offset_id >= 2) return 2;
    if (pol_shift_id >= 2) return 3;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 2;
    out.nof_ports = 4;
    const pi_f64: f64 = 3.14159265358979323846;
    const sqrt1_2: f64 = 0.70710678118654752440;
    const scaling: f32 = @floatCast(0.5 * sqrt1_2);
    const pol_phase = precodingPolPhase(pol_shift_id);
    precodingSetFourPortLayer(out, 0, beam_azimuth_id, precodingPhaseIncrement(beam_azimuth_id), pol_phase, scaling);
    const k1: u32 = if (beam_offset_id == 0) 0 else 4;
    const phase1 = precodingPhaseIncrement(beam_azimuth_id + k1);
    const pol1: f32 = @floatCast(@as(f64, pol_phase) + pi_f64);
    precodingSetFourPortLayer(out, 1, beam_azimuth_id + k1, phase1, pol1, scaling);
    return 0;
}

pub export fn srsran_ran_zig_make_three_layer_four_ports_type1_sp(
    beam_azimuth_id: u32,
    pol_shift_id: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (beam_azimuth_id >= 8) return 1;
    if (pol_shift_id >= 2) return 2;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 3;
    out.nof_ports = 4;
    const scaling: f32 = 1.0 / @sqrt(@as(f32, 12.0));
    const pol_phase = precodingPolPhase(pol_shift_id);
    const phase0 = precodingPhaseIncrement(beam_azimuth_id);
    const phase1 = precodingPhaseIncrement(beam_azimuth_id + 4);
    const pol1 = precodingPolPhasePlusPi(pol_phase);
    precodingSetFourPortLayer(out, 0, beam_azimuth_id, phase0, pol_phase, scaling);
    precodingSetFourPortLayer(out, 2, beam_azimuth_id, phase0, pol1, scaling);
    precodingSetFourPortLayer(out, 1, beam_azimuth_id + 4, phase1, pol_phase, scaling);
    return 0;
}

pub export fn srsran_ran_zig_make_four_layer_four_ports_type1_sp(
    beam_azimuth_id: u32,
    pol_shift_id: u32,
    out_opt: ?*PrecodingMatrix,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    if (beam_azimuth_id >= 8) return 1;
    if (pol_shift_id >= 2) return 2;
    out.* = std.mem.zeroes(PrecodingMatrix);
    out.nof_layers = 4;
    out.nof_ports = 4;
    const scaling: f32 = 0.25;
    const pol_phase = precodingPolPhase(pol_shift_id);
    const phase0 = precodingPhaseIncrement(beam_azimuth_id);
    const phase1 = precodingPhaseIncrement(beam_azimuth_id + 4);
    const pol1 = precodingPolPhasePlusPi(pol_phase);
    precodingSetFourPortLayer(out, 0, beam_azimuth_id, phase0, pol_phase, scaling);
    precodingSetFourPortLayer(out, 2, beam_azimuth_id, phase0, pol1, scaling);
    precodingSetFourPortLayer(out, 1, beam_azimuth_id + 4, phase1, pol_phase, scaling);
    precodingSetFourPortLayer(out, 3, beam_azimuth_id + 4, phase1, pol1, scaling);
    return 0;
}
