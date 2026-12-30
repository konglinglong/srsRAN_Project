// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of the srsvec vector primitives.
//!
//! This is the first migration pilot. The public C ABI is declared in
//! include/srsran/zig/srsvec.h and preserves the existing srsvec span semantics.

const std = @import("std");

/// Adds two float vectors: z[i] = x[i] + y[i].
pub fn addF32(z: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi + yi;
    }
}

/// Adds two signed 16-bit integer vectors using wrapping two's-complement arithmetic.
pub fn addI16(z: []i16, x: []const i16, y: []const i16) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi +% yi;
    }
}

/// Adds two signed 8-bit integer vectors using wrapping two's-complement arithmetic.
pub fn addI8(z: []i8, x: []const i8, y: []const i8) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi +% yi;
    }
}

/// Subtracts two float vectors: z[i] = x[i] - y[i].
pub fn subtractF32(z: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi - yi;
    }
}

/// Subtracts two signed 16-bit integer vectors using wrapping two's-complement arithmetic.
pub fn subtractI16(z: []i16, x: []const i16, y: []const i16) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi -% yi;
    }
}

/// Subtracts two signed 8-bit integer vectors using wrapping two's-complement arithmetic.
pub fn subtractI8(z: []i8, x: []const i8, y: []const i8) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi -% yi;
    }
}

/// Clips real samples to [-threshold, threshold], returning the number of clipped samples.
pub fn clipF32(y: []f32, x: []const f32, threshold: f32) u32 {
    std.debug.assert(x.len == y.len);

    var nof_clipped: u32 = 0;
    for (x, 0..) |v, i| {
        var out = v;
        if (v > threshold) {
            out = threshold;
            nof_clipped += 1;
        } else if (v < -threshold) {
            out = -threshold;
            nof_clipped += 1;
        }
        y[i] = out;
    }
    return nof_clipped;
}

/// Clips complex sample magnitudes to threshold, where input/output are interleaved (real, imag) pairs.
pub fn clipMagnitudeF32(y: []f32, x: []const f32, threshold: f32) u32 {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len % 2 == 0);

    var nof_clipped: u32 = 0;
    var i: usize = 0;
    while (i < x.len) : (i += 2) {
        const re = x[i];
        const im = x[i + 1];
        const magnitude = @sqrt(re * re + im * im);
        if (magnitude > threshold) {
            const scale = threshold / magnitude;
            y[i] = re * scale;
            y[i + 1] = im * scale;
            nof_clipped += 1;
        } else {
            y[i] = re;
            y[i + 1] = im;
        }
    }
    return nof_clipped;
}

pub const MaxResult = struct {
    index: usize,
    value: f32,
};

/// Finds the first occurrence of value in input, returning input.len when not found.
pub fn findU8(input: []const u8, value: u8) usize {
    for (input, 0..) |v, i| {
        if (v == value) {
            return i;
        }
    }
    return input.len;
}

/// Finds the first complex sample with maximum squared magnitude.
pub fn maxAbsElementCf32(x: []const f32) MaxResult {
    std.debug.assert(x.len % 2 == 0);

    var max_index: usize = 0;
    var max_abs2: f32 = 0.0;
    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const re = x[2 * i];
        const im = x[2 * i + 1];
        const abs2 = re * re + im * im;
        if (abs2 > max_abs2) {
            max_index = i;
            max_abs2 = abs2;
        }
    }
    return .{ .index = max_index, .value = max_abs2 };
}

/// Finds the first float with maximum value, matching the C++ baseline (initial maximum is zero).
pub fn maxElementF32(x: []const f32) MaxResult {
    var max_index: usize = 0;
    var max_value: f32 = 0.0;
    for (x, 0..) |v, i| {
        if (v > max_value) {
            max_index = i;
            max_value = v;
        }
    }
    return .{ .index = max_index, .value = max_value };
}

/// Counts complex samples where either the real or imaginary part exceeds threshold in absolute value.
pub fn countIfPartAbsGreaterThanCf32(x: []const f32, threshold: f32) u32 {
    std.debug.assert(x.len % 2 == 0);

    var count: u32 = 0;
    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const re = x[2 * i];
        const im = x[2 * i + 1];
        const abs_re = if (re < 0.0) -re else re;
        const abs_im = if (im < 0.0) -im else im;
        if (abs_re > threshold or abs_im > threshold) {
            count += 1;
        }
    }
    return count;
}

/// Sums all float samples, returning 0 for empty input.
pub fn accumulateF32(x: []const f32) f32 {
    var result: f32 = 0.0;
    for (x) |v| {
        result += v;
    }
    return result;
}

/// Divides two float vectors entry-wise, producing zero for abnormal inputs.
pub fn divideF32(result: []f32, numerator: []const f32, denominator: []const f32) void {
    std.debug.assert(result.len == numerator.len);
    std.debug.assert(result.len == denominator.len);

    for (result, numerator, denominator) |*out, num, den| {
        if (!std.math.isNormal(num) or !std.math.isNormal(den)) {
            out.* = 0.0;
            continue;
        }
        out.* = num / den;
    }
}

pub fn bf16ToF32(bits: u16) f32 {
    const raw: u32 = @as(u32, bits) << 16;
    return @bitCast(raw);
}

/// Converts a float to bf16 using the same round-to-nearest-even rule as the C++ baseline.
pub fn f32ToBf16Bits(value: f32) u16 {
    var bits: u32 = @bitCast(value);
    bits +%= 0x7fff + ((bits >> 16) & 1);
    return @intCast(bits >> 16);
}

/// Computes element-wise squared modulus of interleaved complex float input.
pub fn modulusSquareF32(result: []f32, input: []const f32) void {
    std.debug.assert(input.len == result.len * 2);

    for (result, 0..) |*out, i| {
        const re = input[2 * i];
        const im = input[2 * i + 1];
        out.* = re * re + im * im;
    }
}

/// Computes element-wise squared modulus of interleaved complex float input plus offset.
pub fn modulusSquareAndAddF32(result: []f32, input: []const f32, offset: []const f32) void {
    std.debug.assert(input.len == result.len * 2);
    std.debug.assert(offset.len == result.len);

    for (result, offset, 0..) |*out, off, i| {
        const re = input[2 * i];
        const im = input[2 * i + 1];
        out.* = re * re + im * im + off;
    }
}

/// Computes element-wise squared modulus of interleaved complex bf16 input.
pub fn modulusSquareBf16(result: []f32, input: []const u16) void {
    std.debug.assert(input.len == result.len * 2);

    for (result, 0..) |*out, i| {
        const re = bf16ToF32(input[2 * i]);
        const im = bf16ToF32(input[2 * i + 1]);
        out.* = re * re + im * im;
    }
}

/// Computes element-wise squared modulus of interleaved complex bf16 input plus offset.
pub fn modulusSquareAndAddBf16(result: []f32, input: []const u16, offset: []const f32) void {
    std.debug.assert(input.len == result.len * 2);
    std.debug.assert(offset.len == result.len);

    for (result, offset, 0..) |*out, off, i| {
        const re = bf16ToF32(input[2 * i]);
        const im = bf16ToF32(input[2 * i + 1]);
        out.* = re * re + im * im + off;
    }
}

/// Computes and unwraps the arguments of interleaved complex float samples.
pub fn unwrapArgumentsF32(arguments: []f32, cplx_numbers: []const f32) void {
    std.debug.assert(cplx_numbers.len == arguments.len * 2);
    if (arguments.len == 0) {
        return;
    }

    for (arguments, 0..) |*arg, i| {
        arg.* = std.math.atan2(cplx_numbers[2 * i + 1], cplx_numbers[2 * i]);
    }

    const width: f32 = std.math.pi;
    var k: f32 = 0.0;
    for (arguments[0 .. arguments.len - 1], 1..) |*arg, i| {
        const old_a = arg.*;
        const next_a = arguments[i];
        arg.* += 2.0 * k * width;
        const jump = next_a - old_a;
        if (@abs(jump) > width) {
            k -= if (jump < 0.0) -1.0 else 1.0;
        }
    }
    arguments[arguments.len - 1] += 2.0 * k * width;
}

/// Multiplies two float vectors entry-wise.
pub fn prodF32(z: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*out, xi, yi| {
        out.* = xi * yi;
    }
}

/// Multiplies two signed 16-bit integer vectors using wrapping two's-complement arithmetic.
pub fn prodI16(z: []i16, x: []const i16, y: []const i16) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*out, xi, yi| {
        out.* = xi *% yi;
    }
}

/// Multiplies two interleaved complex float vectors.
pub fn prodCf32(z: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const xr = x[2 * i];
        const xi = x[2 * i + 1];
        const yr = y[2 * i];
        const yi = y[2 * i + 1];
        z[2 * i] = xr * yr - xi * yi;
        z[2 * i + 1] = xr * yi + xi * yr;
    }
}

/// Multiplies two interleaved complex float vectors, conjugating the second operand.
pub fn prodConjCf32(z: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const xr = x[2 * i];
        const xi = x[2 * i + 1];
        const yr = y[2 * i];
        const yi = -y[2 * i + 1];
        z[2 * i] = xr * yr - xi * yi;
        z[2 * i + 1] = xr * yi + xi * yr;
    }
}

/// Multiplies complex samples by a complex exponential.
pub fn prodCexpF32(out: []f32, input: []const f32, norm_freq: f32, initial_phase: f32) void {
    std.debug.assert(out.len == input.len);
    std.debug.assert(input.len % 2 == 0);

    const two_pi: f32 = 2.0 * std.math.pi;
    const osc_angle = two_pi * norm_freq;
    const osc_re = std.math.cos(osc_angle);
    const osc_im = std.math.sin(osc_angle);
    var phase_re = std.math.cos(initial_phase);
    var phase_im = std.math.sin(initial_phase);

    const nof_samples = input.len / 2;
    for (0..nof_samples) |i| {
        const xr = input[2 * i];
        const xi = input[2 * i + 1];
        out[2 * i] = xr * phase_re - xi * phase_im;
        out[2 * i + 1] = xr * phase_im + xi * phase_re;

        const next_re = phase_re * osc_re - phase_im * osc_im;
        const next_im = phase_re * osc_im + phase_im * osc_re;
        phase_re = next_re;
        phase_im = next_im;
    }
}

/// Multiplies a float vector by a scalar.
pub fn scProdF32(z: []f32, x: []const f32, h: f32) void {
    std.debug.assert(x.len == z.len);
    for (z, x) |*out, xi| {
        out.* = xi * h;
    }
}

/// Multiplies an i16 vector by a scalar using wrapping arithmetic.
pub fn scProdI16(z: []i16, x: []const i16, h: i16) void {
    std.debug.assert(x.len == z.len);
    for (z, x) |*out, xi| {
        out.* = xi *% h;
    }
}

/// Multiplies interleaved complex float samples by a complex scalar.
pub fn scProdCf32(z: []f32, x: []const f32, h_re: f32, h_im: f32) void {
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const xr = x[2 * i];
        const xi = x[2 * i + 1];
        z[2 * i] = xr * h_re - xi * h_im;
        z[2 * i + 1] = xr * h_im + xi * h_re;
    }
}

/// Multiplies interleaved complex bf16 samples by a complex float scalar.
pub fn scProdBf16Cf32(z: []u16, x: []const u16, h_re: f32, h_im: f32) void {
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const xr = bf16ToF32(x[2 * i]);
        const xi = bf16ToF32(x[2 * i + 1]);
        const zr = xr * h_re - xi * h_im;
        const zi = xr * h_im + xi * h_re;
        z[2 * i] = f32ToBf16Bits(zr);
        z[2 * i + 1] = f32ToBf16Bits(zi);
    }
}

/// Multiplies interleaved complex bf16 samples by a float scalar.
pub fn scProdBf16F32(z: []u16, x: []const u16, h: f32) void {
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    for (x, 0..) |sample, i| {
        z[i] = f32ToBf16Bits(bf16ToF32(sample) * h);
    }
}

/// Scales interleaved complex float samples and converts them to complex bf16.
pub fn scProdCf32ToBf16F32(z: []u16, x: []const f32, h: f32) void {
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    for (x, 0..) |sample, i| {
        z[i] = f32ToBf16Bits(sample * h);
    }
}

fn scProdF32Raw(z: ?[*]f32, x: ?[*]const f32, h: f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdF32(out[0..len], x_ptr[0..len], h);
    return 0;
}

fn scProdI16Raw(z: ?[*]i16, x: ?[*]const i16, h: i16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdI16(out[0..len], x_ptr[0..len], h);
    return 0;
}

fn scProdCf32Raw(
    z: ?[*]f32,
    x: ?[*]const f32,
    h_re: f32,
    h_im: f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdCf32(out[0 .. len * 2], x_ptr[0 .. len * 2], h_re, h_im);
    return 0;
}

fn scProdBf16Cf32Raw(
    z: ?[*]u16,
    x: ?[*]const u16,
    h_re: f32,
    h_im: f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdBf16Cf32(out[0 .. len * 2], x_ptr[0 .. len * 2], h_re, h_im);
    return 0;
}

fn scProdBf16F32Raw(z: ?[*]u16, x: ?[*]const u16, h: f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdBf16F32(out[0 .. len * 2], x_ptr[0 .. len * 2], h);
    return 0;
}

fn scProdCf32ToBf16F32Raw(z: ?[*]u16, x: ?[*]const f32, h: f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdCf32ToBf16F32(out[0 .. len * 2], x_ptr[0 .. len * 2], h);
    return 0;
}

fn prodF32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    prodF32(out[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn prodI16Raw(z: ?[*]i16, x: ?[*]const i16, y: ?[*]const i16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    prodI16(out[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn prodCf32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    prodCf32(out[0 .. len * 2], x_ptr[0 .. len * 2], y_ptr[0 .. len * 2]);
    return 0;
}

fn prodConjCf32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    prodConjCf32(out[0 .. len * 2], x_ptr[0 .. len * 2], y_ptr[0 .. len * 2]);
    return 0;
}

fn prodCexpF32Raw(
    out: ?[*]f32,
    input: ?[*]const f32,
    len: usize,
    norm_freq: f32,
    initial_phase: f32,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out_ptr = out orelse return -1;
    const in_ptr = input orelse return -1;
    prodCexpF32(out_ptr[0 .. len * 2], in_ptr[0 .. len * 2], norm_freq, initial_phase);
    return 0;
}

fn divideF32Raw(
    result: ?[*]f32,
    numerator: ?[*]const f32,
    denominator: ?[*]const f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }

    const out = result orelse return -1;
    const num = numerator orelse return -1;
    const den = denominator orelse return -1;

    divideF32(out[0..len], num[0..len], den[0..len]);
    return 0;
}

fn modulusSquareF32Raw(result: ?[*]f32, input: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = result orelse return -1;
    const in = input orelse return -1;
    modulusSquareF32(out[0..len], in[0 .. len * 2]);
    return 0;
}

fn modulusSquareAndAddF32Raw(
    result: ?[*]f32,
    input: ?[*]const f32,
    offset: ?[*]const f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = result orelse return -1;
    const in = input orelse return -1;
    const off = offset orelse return -1;
    modulusSquareAndAddF32(out[0..len], in[0 .. len * 2], off[0..len]);
    return 0;
}

fn modulusSquareBf16Raw(result: ?[*]f32, input: ?[*]const u16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = result orelse return -1;
    const in = input orelse return -1;
    modulusSquareBf16(out[0..len], in[0 .. len * 2]);
    return 0;
}

fn modulusSquareAndAddBf16Raw(
    result: ?[*]f32,
    input: ?[*]const u16,
    offset: ?[*]const f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = result orelse return -1;
    const in = input orelse return -1;
    const off = offset orelse return -1;
    modulusSquareAndAddBf16(out[0..len], in[0 .. len * 2], off[0..len]);
    return 0;
}

fn unwrapArgumentsF32Raw(
    arguments: ?[*]f32,
    cplx_numbers: ?[*]const f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const args = arguments orelse return -1;
    const cplx = cplx_numbers orelse return -1;
    unwrapArgumentsF32(args[0..len], cplx[0 .. len * 2]);
    return 0;
}

fn accumulateF32Raw(x: ?[*]const f32, len: usize, result: ?*f32) c_int {
    if (len == 0) {
        if (result) |out| {
            out.* = 0.0;
        }
        return 0;
    }

    const x_ptr = x orelse return -1;
    const out = result orelse return -1;
    out.* = accumulateF32(x_ptr[0..len]);
    return 0;
}

fn findU8Raw(input: ?[*]const u8, len: usize, value: u8, index: ?*usize) c_int {
    if (len == 0) {
        if (index) |out| {
            out.* = 0;
        }
        return 0;
    }

    const input_ptr = input orelse return -1;
    const out = index orelse return -1;
    out.* = findU8(input_ptr[0..len], value);
    return 0;
}

fn maxAbsElementCf32Raw(
    x: ?[*]const f32,
    len: usize,
    index: ?*c_uint,
    value: ?*f32,
) c_int {
    if (len == 0) {
        if (index) |out| {
            out.* = 0;
        }
        if (value) |out| {
            out.* = 0.0;
        }
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const x_ptr = x orelse return -1;
    const out_index = index orelse return -1;
    const out_value = value orelse return -1;
    const result = maxAbsElementCf32(x_ptr[0 .. len * 2]);
    out_index.* = @intCast(result.index);
    out_value.* = result.value;
    return 0;
}

fn maxElementF32Raw(
    x: ?[*]const f32,
    len: usize,
    index: ?*c_uint,
    value: ?*f32,
) c_int {
    if (len == 0) {
        if (index) |out| {
            out.* = 0;
        }
        if (value) |out| {
            out.* = 0.0;
        }
        return 0;
    }

    const x_ptr = x orelse return -1;
    const out_index = index orelse return -1;
    const out_value = value orelse return -1;
    const result = maxElementF32(x_ptr[0..len]);
    out_index.* = @intCast(result.index);
    out_value.* = result.value;
    return 0;
}

fn countIfPartAbsGreaterThanCf32Raw(
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    count: ?*c_uint,
) c_int {
    if (len == 0) {
        if (count) |out| {
            out.* = 0;
        }
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const x_ptr = x orelse return -1;
    const out = count orelse return -1;
    out.* = @intCast(countIfPartAbsGreaterThanCf32(x_ptr[0 .. len * 2], threshold));
    return 0;
}

fn clipF32Raw(
    y: ?[*]f32,
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    nof_clipped: ?*c_uint,
) c_int {
    if (len == 0) {
        if (nof_clipped) |out| {
            out.* = 0;
        }
        return 0;
    }

    const y_ptr = y orelse return -1;
    const x_ptr = x orelse return -1;
    const out = nof_clipped orelse return -1;

    out.* = @intCast(clipF32(y_ptr[0..len], x_ptr[0..len], threshold));
    return 0;
}

fn clipMagnitudeF32Raw(
    y: ?[*]f32,
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    nof_clipped: ?*c_uint,
) c_int {
    if (len == 0) {
        if (nof_clipped) |out| {
            out.* = 0;
        }
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const y_ptr = y orelse return -1;
    const x_ptr = x orelse return -1;
    const out = nof_clipped orelse return -1;
    const n = len * 2;

    out.* = @intCast(clipMagnitudeF32(y_ptr[0..n], x_ptr[0..n], threshold));
    return 0;
}

fn addF32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    addF32(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn subtractF32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    subtractF32(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn subtractI16Raw(z: ?[*]i16, x: ?[*]const i16, y: ?[*]const i16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    subtractI16(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn subtractI8Raw(z: ?[*]i8, x: ?[*]const i8, y: ?[*]const i8, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    subtractI8(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn addI16Raw(z: ?[*]i16, x: ?[*]const i16, y: ?[*]const i16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    addI16(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn addI8Raw(z: ?[*]i8, x: ?[*]const i8, y: ?[*]const i8, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    addI8(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

pub export fn srsvec_zig_add_f32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return addF32Raw(z, x, y, len);
}

pub export fn srsvec_zig_add_i16(
    z: ?[*]i16,
    x: ?[*]const i16,
    y: ?[*]const i16,
    len: usize,
) callconv(.c) c_int {
    return addI16Raw(z, x, y, len);
}

pub export fn srsvec_zig_add_i8(
    z: ?[*]i8,
    x: ?[*]const i8,
    y: ?[*]const i8,
    len: usize,
) callconv(.c) c_int {
    return addI8Raw(z, x, y, len);
}

pub export fn srsvec_zig_add_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }
    return addF32Raw(z, x, y, len * 2);
}

pub export fn srsvec_zig_sub_f32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return subtractF32Raw(z, x, y, len);
}

pub export fn srsvec_zig_sub_i16(
    z: ?[*]i16,
    x: ?[*]const i16,
    y: ?[*]const i16,
    len: usize,
) callconv(.c) c_int {
    return subtractI16Raw(z, x, y, len);
}

pub export fn srsvec_zig_sub_i8(
    z: ?[*]i8,
    x: ?[*]const i8,
    y: ?[*]const i8,
    len: usize,
) callconv(.c) c_int {
    return subtractI8Raw(z, x, y, len);
}

pub export fn srsvec_zig_sub_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }
    return subtractF32Raw(z, x, y, len * 2);
}

pub export fn srsvec_zig_clip_f32(
    y: ?[*]f32,
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    nof_clipped: ?*c_uint,
) callconv(.c) c_int {
    return clipF32Raw(y, x, len, threshold, nof_clipped);
}

pub export fn srsvec_zig_clip_magnitude_f32(
    y: ?[*]f32,
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    nof_clipped: ?*c_uint,
) callconv(.c) c_int {
    return clipMagnitudeF32Raw(y, x, len, threshold, nof_clipped);
}

pub export fn srsvec_zig_accumulate_f32(
    x: ?[*]const f32,
    len: usize,
    result: ?*f32,
) callconv(.c) c_int {
    return accumulateF32Raw(x, len, result);
}

pub export fn srsvec_zig_sc_prod_f32(
    z: ?[*]f32,
    x: ?[*]const f32,
    h: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdF32Raw(z, x, h, len);
}

pub export fn srsvec_zig_sc_prod_i16(
    z: ?[*]i16,
    x: ?[*]const i16,
    h: i16,
    len: usize,
) callconv(.c) c_int {
    return scProdI16Raw(z, x, h, len);
}

pub export fn srsvec_zig_sc_prod_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    h_re: f32,
    h_im: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdCf32Raw(z, x, h_re, h_im, len);
}

pub export fn srsvec_zig_sc_prod_bf16_cf32(
    z: ?[*]u16,
    x: ?[*]const u16,
    h_re: f32,
    h_im: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdBf16Cf32Raw(z, x, h_re, h_im, len);
}

pub export fn srsvec_zig_sc_prod_bf16_f32(
    z: ?[*]u16,
    x: ?[*]const u16,
    h: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdBf16F32Raw(z, x, h, len);
}

pub export fn srsvec_zig_sc_prod_cf32_to_bf16_f32(
    z: ?[*]u16,
    x: ?[*]const f32,
    h: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdCf32ToBf16F32Raw(z, x, h, len);
}

pub export fn srsvec_zig_prod_f32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return prodF32Raw(z, x, y, len);
}

pub export fn srsvec_zig_prod_i16(
    z: ?[*]i16,
    x: ?[*]const i16,
    y: ?[*]const i16,
    len: usize,
) callconv(.c) c_int {
    return prodI16Raw(z, x, y, len);
}

pub export fn srsvec_zig_prod_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return prodCf32Raw(z, x, y, len);
}

pub export fn srsvec_zig_prod_conj_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return prodConjCf32Raw(z, x, y, len);
}

pub export fn srsvec_zig_prod_cexp_cf32(
    out: ?[*]f32,
    input: ?[*]const f32,
    len: usize,
    norm_freq: f32,
    initial_phase: f32,
) callconv(.c) c_int {
    return prodCexpF32Raw(out, input, len, norm_freq, initial_phase);
}

pub export fn srsvec_zig_divide_f32(
    result: ?[*]f32,
    numerator: ?[*]const f32,
    denominator: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return divideF32Raw(result, numerator, denominator, len);
}

pub export fn srsvec_zig_modulus_square_f32(
    result: ?[*]f32,
    input: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return modulusSquareF32Raw(result, input, len);
}

pub export fn srsvec_zig_modulus_square_and_add_f32(
    result: ?[*]f32,
    input: ?[*]const f32,
    offset: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return modulusSquareAndAddF32Raw(result, input, offset, len);
}

pub export fn srsvec_zig_modulus_square_bf16(
    result: ?[*]f32,
    input: ?[*]const u16,
    len: usize,
) callconv(.c) c_int {
    return modulusSquareBf16Raw(result, input, len);
}

pub export fn srsvec_zig_modulus_square_and_add_bf16(
    result: ?[*]f32,
    input: ?[*]const u16,
    offset: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return modulusSquareAndAddBf16Raw(result, input, offset, len);
}

pub export fn srsvec_zig_unwrap_arguments_f32(
    arguments: ?[*]f32,
    cplx_numbers: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return unwrapArgumentsF32Raw(arguments, cplx_numbers, len);
}

pub export fn srsvec_zig_find_u8(
    input: ?[*]const u8,
    len: usize,
    value: u8,
    index: ?*usize,
) callconv(.c) c_int {
    return findU8Raw(input, len, value, index);
}

pub export fn srsvec_zig_max_abs_element_cf32(
    x: ?[*]const f32,
    len: usize,
    index: ?*c_uint,
    value: ?*f32,
) callconv(.c) c_int {
    return maxAbsElementCf32Raw(x, len, index, value);
}

pub export fn srsvec_zig_max_element_f32(
    x: ?[*]const f32,
    len: usize,
    index: ?*c_uint,
    value: ?*f32,
) callconv(.c) c_int {
    return maxElementF32Raw(x, len, index, value);
}

pub export fn srsvec_zig_count_if_part_abs_gt_cf32(
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    count: ?*c_uint,
) callconv(.c) c_int {
    return countIfPartAbsGreaterThanCf32Raw(x, len, threshold, count);
}
