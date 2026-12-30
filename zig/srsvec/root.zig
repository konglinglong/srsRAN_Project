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
