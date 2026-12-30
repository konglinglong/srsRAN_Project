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
