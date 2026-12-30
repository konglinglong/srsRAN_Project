// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");
const srsvec = @import("srsvec");

const test_lengths = [_]usize{ 0, 1, 5, 7, 19, 23, 257 };

test "addF32: normal, negative, and tail lengths" {
    const allocator = std.testing.allocator;
    for (test_lengths) |len| {
        const x = try allocator.alloc(f32, len);
        defer allocator.free(x);
        const y = try allocator.alloc(f32, len);
        defer allocator.free(y);
        const z = try allocator.alloc(f32, len);
        defer allocator.free(z);

        for (x, y, 0..) |*xi, *yi, i| {
            const fi: f32 = @floatFromInt(i % 17);
            xi.* = fi - 8.0;
            yi.* = fi * 0.25 - 1.5;
        }

        srsvec.addF32(z, x, y);

        for (z, x, y) |zi, xi, yi| {
            try std.testing.expectEqual(xi + yi, zi);
        }
    }
}

test "addI16: signed values and boundary values" {
    const allocator = std.testing.allocator;
    for (test_lengths) |len| {
        const x = try allocator.alloc(i16, len);
        defer allocator.free(x);
        const y = try allocator.alloc(i16, len);
        defer allocator.free(y);
        const z = try allocator.alloc(i16, len);
        defer allocator.free(z);

        for (x, y, 0..) |*xi, *yi, i| {
            xi.* = @as(i16, @intCast((i * 7) % 2001)) - 1000;
            yi.* = @as(i16, @intCast((i * 13) % 1501)) - 750;
        }

        srsvec.addI16(z, x, y);

        for (z, x, y) |zi, xi, yi| {
            try std.testing.expectEqual(xi +% yi, zi);
        }
    }
}

test "addI16: wrapping arithmetic" {
    var x = [_]i16{ std.math.maxInt(i16), std.math.minInt(i16), 1, -1 };
    var y = [_]i16{ 1, -1, 1, -1 };
    var z = [_]i16{ 0, 0, 0, 0 };

    srsvec.addI16(&z, &x, &y);

    try std.testing.expectEqualSlices(i16, &.{ std.math.minInt(i16), std.math.maxInt(i16), 2, -2 }, &z);
}

test "addI8: signed values and boundary values" {
    const allocator = std.testing.allocator;
    for (test_lengths) |len| {
        const x = try allocator.alloc(i8, len);
        defer allocator.free(x);
        const y = try allocator.alloc(i8, len);
        defer allocator.free(y);
        const z = try allocator.alloc(i8, len);
        defer allocator.free(z);

        for (x, y, 0..) |*xi, *yi, i| {
            const xv: i16 = @as(i16, @intCast((i * 5) % 201)) - 100;
            const yv: i16 = @as(i16, @intCast((i * 11) % 101)) - 50;
            xi.* = @intCast(xv);
            yi.* = @intCast(yv);
        }

        srsvec.addI8(z, x, y);

        for (z, x, y) |zi, xi, yi| {
            try std.testing.expectEqual(xi +% yi, zi);
        }
    }
}

test "addI8: wrapping arithmetic" {
    var x = [_]i8{ std.math.maxInt(i8), std.math.minInt(i8), 1, -1 };
    var y = [_]i8{ 1, -1, 1, -1 };
    var z = [_]i8{ 0, 0, 0, 0 };

    srsvec.addI8(&z, &x, &y);

    try std.testing.expectEqualSlices(i8, &.{ std.math.minInt(i8), std.math.maxInt(i8), 2, -2 }, &z);
}

test "subtractF32: normal, negative, and tail lengths" {
    const allocator = std.testing.allocator;
    for (test_lengths) |len| {
        const x = try allocator.alloc(f32, len);
        defer allocator.free(x);
        const y = try allocator.alloc(f32, len);
        defer allocator.free(y);
        const z = try allocator.alloc(f32, len);
        defer allocator.free(z);

        for (x, y, 0..) |*xi, *yi, i| {
            const fi: f32 = @floatFromInt(i % 17);
            xi.* = fi - 8.0;
            yi.* = fi * 0.25 - 1.5;
        }

        srsvec.subtractF32(z, x, y);

        for (z, x, y) |zi, xi, yi| {
            try std.testing.expectEqual(xi - yi, zi);
        }
    }
}

test "subtractI16: signed values and boundary values" {
    const allocator = std.testing.allocator;
    for (test_lengths) |len| {
        const x = try allocator.alloc(i16, len);
        defer allocator.free(x);
        const y = try allocator.alloc(i16, len);
        defer allocator.free(y);
        const z = try allocator.alloc(i16, len);
        defer allocator.free(z);

        for (x, y, 0..) |*xi, *yi, i| {
            xi.* = @as(i16, @intCast((i * 7) % 2001)) - 1000;
            yi.* = @as(i16, @intCast((i * 13) % 1501)) - 750;
        }

        srsvec.subtractI16(z, x, y);

        for (z, x, y) |zi, xi, yi| {
            try std.testing.expectEqual(xi -% yi, zi);
        }
    }
}

test "subtractI16: wrapping arithmetic" {
    var x = [_]i16{ std.math.minInt(i16), std.math.maxInt(i16), 1, -1 };
    var y = [_]i16{ 1, -1, 1, -1 };
    var z = [_]i16{ 0, 0, 0, 0 };

    srsvec.subtractI16(&z, &x, &y);

    try std.testing.expectEqualSlices(i16, &.{ std.math.maxInt(i16), std.math.minInt(i16), 0, 0 }, &z);
}

test "subtractI8: signed values and boundary values" {
    const allocator = std.testing.allocator;
    for (test_lengths) |len| {
        const x = try allocator.alloc(i8, len);
        defer allocator.free(x);
        const y = try allocator.alloc(i8, len);
        defer allocator.free(y);
        const z = try allocator.alloc(i8, len);
        defer allocator.free(z);

        for (x, y, 0..) |*xi, *yi, i| {
            const xv: i16 = @as(i16, @intCast((i * 5) % 201)) - 100;
            const yv: i16 = @as(i16, @intCast((i * 11) % 101)) - 50;
            xi.* = @intCast(xv);
            yi.* = @intCast(yv);
        }

        srsvec.subtractI8(z, x, y);

        for (z, x, y) |zi, xi, yi| {
            try std.testing.expectEqual(xi -% yi, zi);
        }
    }
}

test "subtractI8: wrapping arithmetic" {
    var x = [_]i8{ std.math.minInt(i8), std.math.maxInt(i8), 1, -1 };
    var y = [_]i8{ 1, -1, 1, -1 };
    var z = [_]i8{ 0, 0, 0, 0 };

    srsvec.subtractI8(&z, &x, &y);

    try std.testing.expectEqualSlices(i8, &.{ std.math.maxInt(i8), std.math.minInt(i8), 0, 0 }, &z);
}

fn expectApprox(actual: f32, expected: f32, tolerance: f32) !void {
    const diff = if (actual > expected) actual - expected else expected - actual;
    try std.testing.expect(diff <= tolerance);
}

test "clipF32: values, threshold, count, and special values" {
    const x = [_]f32{ -3.0, -2.0, -1.0, 0.0, 1.0, 2.0, 3.0, std.math.nan(f32), std.math.inf(f32) };
    var y = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };

    const count = srsvec.clipF32(&y, &x, 2.0);

    try std.testing.expectEqual(@as(u32, 3), count);
    try std.testing.expectEqualSlices(f32, &.{ -2.0, -2.0, -1.0, 0.0, 1.0, 2.0, 2.0 }, y[0..7]);
    try std.testing.expect(y[7] != y[7]);
    try std.testing.expectEqual(@as(f32, 2.0), y[8]);
}

test "clipF32: empty input and zero threshold" {
    var y_empty: [0]f32 = .{};
    const x_empty: [0]f32 = .{};
    try std.testing.expectEqual(@as(u32, 0), srsvec.clipF32(&y_empty, &x_empty, 1.0));

    const x = [_]f32{ -1.0, 0.0, 1.0 };
    var y = [_]f32{ 0.0, 0.0, 0.0 };
    try std.testing.expectEqual(@as(u32, 2), srsvec.clipF32(&y, &x, 0.0));
    try std.testing.expectEqualSlices(f32, &.{ 0.0, 0.0, 0.0 }, &y);
}

test "clipF32: threshold boundary is not clipped" {
    const x = [_]f32{ -1.0, 1.0, -1.00001, 1.00001 };
    var y = [_]f32{ 0.0, 0.0, 0.0, 0.0 };

    const count = srsvec.clipF32(&y, &x, 1.0);

    try std.testing.expectEqual(@as(u32, 2), count);
    try std.testing.expectEqualSlices(f32, &.{ -1.0, 1.0, -1.0, 1.0 }, &y);
}

test "clipMagnitudeF32: scales complex samples and counts samples" {
    const x = [_]f32{ 3.0, 4.0, 1.0, 1.0, 0.0, 0.0, -3.0, -4.0 };
    var y = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };

    const count = srsvec.clipMagnitudeF32(&y, &x, 2.0);

    try std.testing.expectEqual(@as(u32, 2), count);
    try expectApprox(y[0], 1.2, 1e-6);
    try expectApprox(y[1], 1.6, 1e-6);
    try expectApprox(y[2], 1.0, 1e-6);
    try expectApprox(y[3], 1.0, 1e-6);
    try expectApprox(y[4], 0.0, 1e-6);
    try expectApprox(y[5], 0.0, 1e-6);
    try expectApprox(y[6], -1.2, 1e-6);
    try expectApprox(y[7], -1.6, 1e-6);
}

test "clipMagnitudeF32: empty input" {
    var y_empty: [0]f32 = .{};
    const x_empty: [0]f32 = .{};
    try std.testing.expectEqual(@as(u32, 0), srsvec.clipMagnitudeF32(&y_empty, &x_empty, 1.0));
}

test "findU8: first match and not found" {
    const input = [_]u8{ 1, 2, 3, 2, 5 };
    try std.testing.expectEqual(@as(usize, 0), srsvec.findU8(&input, 1));
    try std.testing.expectEqual(@as(usize, 1), srsvec.findU8(&input, 2));
    try std.testing.expectEqual(@as(usize, 4), srsvec.findU8(&input, 5));
    try std.testing.expectEqual(input.len, srsvec.findU8(&input, 9));

    const empty = [_]u8{};
    try std.testing.expectEqual(@as(usize, 0), srsvec.findU8(&empty, 1));
}

test "maxAbsElementCf32: index, squared magnitude, and tie behavior" {
    const x = [_]f32{ 3.0, 4.0, 1.0, 7.0, -5.0, 0.0 };
    const result = srsvec.maxAbsElementCf32(&x);
    try std.testing.expectEqual(@as(usize, 1), result.index);
    try std.testing.expectEqual(@as(f32, 50.0), result.value);

    const tie = [_]f32{ 3.0, 4.0, -3.0, -4.0, 4.0, 3.0 };
    const tie_result = srsvec.maxAbsElementCf32(&tie);
    try std.testing.expectEqual(@as(usize, 0), tie_result.index);
    try std.testing.expectEqual(@as(f32, 25.0), tie_result.value);

    const zeros = [_]f32{ 0.0, 0.0, 0.0, 0.0 };
    const zero_result = srsvec.maxAbsElementCf32(&zeros);
    try std.testing.expectEqual(@as(usize, 0), zero_result.index);
    try std.testing.expectEqual(@as(f32, 0.0), zero_result.value);

    const empty = [_]f32{};
    const empty_result = srsvec.maxAbsElementCf32(&empty);
    try std.testing.expectEqual(@as(usize, 0), empty_result.index);
    try std.testing.expectEqual(@as(f32, 0.0), empty_result.value);
}

test "maxElementF32: positive, negative, tie, and empty inputs" {
    const values = [_]f32{ -5.0, -1.0, -3.0 };
    const neg_result = srsvec.maxElementF32(&values);
    try std.testing.expectEqual(@as(usize, 0), neg_result.index);
    try std.testing.expectEqual(@as(f32, 0.0), neg_result.value);

    const ties = [_]f32{ -5.0, 3.0, 3.0 };
    const tie_result = srsvec.maxElementF32(&ties);
    try std.testing.expectEqual(@as(usize, 1), tie_result.index);
    try std.testing.expectEqual(@as(f32, 3.0), tie_result.value);

    const positive = [_]f32{ -1.0, 0.0, 2.5, 1.0 };
    const pos_result = srsvec.maxElementF32(&positive);
    try std.testing.expectEqual(@as(usize, 2), pos_result.index);
    try std.testing.expectEqual(@as(f32, 2.5), pos_result.value);

    const empty = [_]f32{};
    const empty_result = srsvec.maxElementF32(&empty);
    try std.testing.expectEqual(@as(usize, 0), empty_result.index);
    try std.testing.expectEqual(@as(f32, 0.0), empty_result.value);
}

test "countIfPartAbsGreaterThanCf32: parts, boundaries, and empty input" {
    const x = [_]f32{ 4.0, 0.0, 0.0, 4.0, 1.0, 1.0, -4.0, 0.0, 2.0, 0.5 };

    try std.testing.expectEqual(@as(u32, 3), srsvec.countIfPartAbsGreaterThanCf32(&x, 3.0));
    try std.testing.expectEqual(@as(u32, 4), srsvec.countIfPartAbsGreaterThanCf32(&x, 1.0));
    try std.testing.expectEqual(@as(u32, 0), srsvec.countIfPartAbsGreaterThanCf32(&x, 4.0));

    const empty = [_]f32{};
    try std.testing.expectEqual(@as(u32, 0), srsvec.countIfPartAbsGreaterThanCf32(&empty, 1.0));
}

test "accumulateF32: empty, positive, negative, and mixed values" {
    const empty = [_]f32{};
    try std.testing.expectEqual(@as(f32, 0.0), srsvec.accumulateF32(&empty));

    const values = [_]f32{ 1.0, 2.0, 3.5, -0.5 };
    try std.testing.expectEqual(@as(f32, 6.0), srsvec.accumulateF32(&values));

    const negatives = [_]f32{ -1.0, -2.0, -3.5 };
    try std.testing.expectEqual(@as(f32, -6.5), srsvec.accumulateF32(&negatives));

    const zeros = [_]f32{ 0.0, -0.0, 0.0 };
    try std.testing.expectEqual(@as(f32, 0.0), srsvec.accumulateF32(&zeros));
}

test "accumulateF32: longer sequence" {
    const allocator = std.testing.allocator;
    const len: usize = 257;
    const values = try allocator.alloc(f32, len);
    defer allocator.free(values);

    var expected: f64 = 0.0;
    for (values, 0..) |*v, i| {
        const fv: f32 = @as(f32, @floatFromInt(i % 13)) * 0.25 - 1.5;
        v.* = fv;
        expected += @floatCast(fv);
    }

    try expectApprox(srsvec.accumulateF32(values), @floatCast(expected), 1e-4);
}

test "divideF32: normal and abnormal values" {
    const numerator = [_]f32{ 1.0, 2.0, 0.0, 1.0, std.math.inf(f32), std.math.nan(f32), 4.0 };
    const denominator = [_]f32{ 2.0, 0.0, 1.0, std.math.inf(f32), 1.0, 1.0, 2.0 };
    var result = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };

    srsvec.divideF32(&result, &numerator, &denominator);

    const expected = [_]f32{ 0.5, 0.0, 0.0, 0.0, 0.0, 0.0, 2.0 };
    try std.testing.expectEqualSlices(f32, &expected, &result);
}

test "modulusSquareF32: element-wise and offset" {
    const input = [_]f32{ 3.0, 4.0, 0.0, 0.0, -1.0, 2.0 };
    var result = [_]f32{ 0.0, 0.0, 0.0 };
    srsvec.modulusSquareF32(&result, &input);
    try std.testing.expectEqualSlices(f32, &.{ 25.0, 0.0, 5.0 }, &result);

    const offset = [_]f32{ 1.0, -1.0, 2.0 };
    srsvec.modulusSquareAndAddF32(&result, &input, &offset);
    try std.testing.expectEqualSlices(f32, &.{ 26.0, -1.0, 7.0 }, &result);
}

test "modulusSquareBf16: conversion and offset" {
    const input = [_]u16{ 0x3f80, 0x4000, 0xbf80, 0x4040, 0x0000, 0xbf80 };
    var result = [_]f32{ 0.0, 0.0, 0.0 };
    srsvec.modulusSquareBf16(&result, &input);
    try std.testing.expectEqualSlices(f32, &.{ 5.0, 10.0, 1.0 }, &result);

    const offset = [_]f32{ 1.0, 2.0, 3.0 };
    srsvec.modulusSquareAndAddBf16(&result, &input, &offset);
    try std.testing.expectEqualSlices(f32, &.{ 6.0, 12.0, 4.0 }, &result);
}

test "unwrapArguments: ramp up and ramp down" {
    const length = 10;
    const pi: f32 = std.math.pi;
    var cplx_up = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };
    var expected_up = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };
    for (0..length) |i| {
        const phase = @as(f32, @floatFromInt(i)) * (pi / 4.0);
        cplx_up[2 * i] = std.math.cos(phase);
        cplx_up[2 * i + 1] = std.math.sin(phase);
        expected_up[i] = phase;
    }
    var out_up = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };
    srsvec.unwrapArgumentsF32(&out_up, &cplx_up);
    for (out_up, expected_up) |actual, expected| {
        try expectApprox(actual, expected, 1e-5);
    }

    var cplx_down = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };
    var expected_down = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };
    for (0..length) |i| {
        const phase = @as(f32, @floatFromInt(i)) * (-pi / 4.0);
        cplx_down[2 * i] = std.math.cos(phase);
        cplx_down[2 * i + 1] = std.math.sin(phase);
        expected_down[i] = phase;
    }
    var out_down = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };
    srsvec.unwrapArgumentsF32(&out_down, &cplx_down);
    for (out_down, expected_down) |actual, expected| {
        try expectApprox(actual, expected, 1e-5);
    }
}

test "unwrapArguments: empty input" {
    var arguments: [0]f32 = .{};
    const cplx: [0]f32 = .{};
    srsvec.unwrapArgumentsF32(&arguments, &cplx);
}

test "prodF32 and prodI16: normal and wrapping values" {
    const xf = [_]f32{ 1.0, 2.0, -3.0 };
    const yf = [_]f32{ 4.0, -1.0, 0.5 };
    var zf = [_]f32{ 0.0, 0.0, 0.0 };
    srsvec.prodF32(&zf, &xf, &yf);
    try std.testing.expectEqualSlices(f32, &.{ 4.0, -2.0, -1.5 }, &zf);

    const xi = [_]i16{ 3, -4, std.math.maxInt(i16) };
    const yi = [_]i16{ -5, 7, 2 };
    var zi = [_]i16{ 0, 0, 0 };
    srsvec.prodI16(&zi, &xi, &yi);
    try std.testing.expectEqualSlices(i16, &.{ -15, -28, -2 }, &zi);
}

test "prodCf32 and prodConjCf32" {
    const x = [_]f32{ 1.0, 2.0, 0.0, 1.0 };
    const y = [_]f32{ 3.0, 4.0, 1.0, 0.0 };
    var z = [_]f32{ 0.0, 0.0, 0.0, 0.0 };
    srsvec.prodCf32(&z, &x, &y);
    try expectApprox(z[0], -5.0, 1e-6);
    try expectApprox(z[1], 10.0, 1e-6);
    try expectApprox(z[2], 0.0, 1e-6);
    try expectApprox(z[3], 1.0, 1e-6);

    srsvec.prodConjCf32(&z, &x, &y);
    try expectApprox(z[0], 11.0, 1e-6);
    try expectApprox(z[1], 2.0, 1e-6);
    try expectApprox(z[2], 0.0, 1e-6);
    try expectApprox(z[3], 1.0, 1e-6);
}

test "prodCexpF32: oscillator phase progression" {
    const input = [_]f32{ 1.0, 0.0, 1.0, 0.0, 1.0, 0.0, 1.0, 0.0 };
    var output = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };

    srsvec.prodCexpF32(&output, &input, 0.25, 0.0);

    try expectApprox(output[0], 1.0, 1e-6);
    try expectApprox(output[1], 0.0, 1e-6);
    try expectApprox(output[2], 0.0, 1e-6);
    try expectApprox(output[3], 1.0, 1e-6);
    try expectApprox(output[4], -1.0, 1e-6);
    try expectApprox(output[5], 0.0, 1e-6);
    try expectApprox(output[6], 0.0, 1e-6);
    try expectApprox(output[7], -1.0, 1e-6);
}

test "scProdF32 and scProdI16: scalar multiplication" {
    const xf = [_]f32{ 1.0, -2.0, 3.0 };
    var zf = [_]f32{ 0.0, 0.0, 0.0 };
    srsvec.scProdF32(&zf, &xf, 2.5);
    try std.testing.expectEqualSlices(f32, &.{ 2.5, -5.0, 7.5 }, &zf);

    const xi = [_]i16{ 3, -4, std.math.maxInt(i16) };
    var zi = [_]i16{ 0, 0, 0 };
    srsvec.scProdI16(&zi, &xi, 2);
    try std.testing.expectEqualSlices(i16, &.{ 6, -8, -2 }, &zi);
}

test "scProdCf32 and bf16 variants" {
    const x = [_]f32{ 1.0, 2.0, 0.0, 1.0 };
    var z = [_]f32{ 0.0, 0.0, 0.0, 0.0 };
    srsvec.scProdCf32(&z, &x, 3.0, 4.0);
    try expectApprox(z[0], -5.0, 1e-6);
    try expectApprox(z[1], 10.0, 1e-6);
    try expectApprox(z[2], -4.0, 1e-6);
    try expectApprox(z[3], 3.0, 1e-6);

    const bf_in = [_]u16{ 0x3f80, 0x4000, 0xbf80, 0x3f80 };
    var bf_out = [_]u16{ 0, 0, 0, 0 };
    srsvec.scProdBf16Cf32(&bf_out, &bf_in, 3.0, 4.0);
    try expectApprox(srsvec.bf16ToF32(bf_out[0]), -5.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(bf_out[1]), 10.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(bf_out[2]), -7.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(bf_out[3]), -1.0, 1e-6);

    srsvec.scProdBf16F32(&bf_out, &bf_in, 2.0);
    try expectApprox(srsvec.bf16ToF32(bf_out[0]), 2.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(bf_out[1]), 4.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(bf_out[2]), -2.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(bf_out[3]), 2.0, 1e-6);

    srsvec.scProdCf32ToBf16F32(&bf_out, &x, 2.0);
    try expectApprox(srsvec.bf16ToF32(bf_out[0]), 2.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(bf_out[1]), 4.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(bf_out[2]), 0.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(bf_out[3]), 2.0, 1e-6);
}

test "dotProdCf32, dotProdCf32Bf16, and average power" {
    const x = [_]f32{ 1.0, 2.0, 3.0, 4.0 };
    const y = [_]f32{ 5.0, 6.0, 7.0, 8.0 };
    const d = srsvec.dotProdCf32(&x, &y);
    try expectApprox(d.re, 70.0, 1e-6);
    try expectApprox(d.im, 8.0, 1e-6);

    const y_bf = [_]u16{ 0x3f80, 0x4000 };
    const d_bf = srsvec.dotProdCf32Bf16(x[0..2], &y_bf);
    try expectApprox(d_bf.re, 5.0, 1e-6);
    try expectApprox(d_bf.im, 0.0, 1e-6);

    try expectApprox(srsvec.averagePowerCf32(&x), 15.0, 1e-6);
    try expectApprox(srsvec.averagePowerCbf16(&y_bf), 5.0, 1e-6);
    const empty = [_]f32{};
    try expectApprox(srsvec.averagePowerCf32(&empty), 0.0, 1e-6);
}

test "multiplyAndAccumulate: float and complex variants" {
    const xf = [_]f32{ 1.0, 2.0, 3.0 };
    const yf = [_]f32{2.0};
    var out_f = [_]f32{ 0.0, 0.0, 0.0 };
    srsvec.multiplyAndAccumulateF32(&out_f, &xf, &yf);
    try std.testing.expectEqualSlices(f32, &.{ 2.0, 4.0, 6.0 }, &out_f);

    const xc = [_]f32{ 1.0, 2.0, 3.0, 4.0, 5.0, 6.0 };
    var out_c = [_]f32{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 };
    srsvec.multiplyAndAccumulateCf32F32(&out_c, &xc, &yf);
    try std.testing.expectEqualSlices(f32, &.{ 2.0, 4.0, 6.0, 8.0, 10.0, 12.0 }, &out_c);

    const yc = [_]f32{ 1.0, 2.0 };
    var out_fc = [_]f32{ 0.0, 0.0, 0.0, 0.0 };
    srsvec.multiplyAndAccumulateF32Cf32(&out_fc, xf[0..2], &yc);
    try std.testing.expectEqualSlices(f32, &.{ 1.0, 2.0, 2.0, 4.0 }, &out_fc);
}

test "convertF32ToI16 and convertI16ToF32" {
    const xf = [_]f32{ 1.4, -1.6, 0.4, 3.5 };
    var zi = [_]i16{ 0, 0, 0, 0 };
    srsvec.convertF32ToI16(&zi, &xf, 1.0);
    try std.testing.expectEqualSlices(i16, &.{ 1, -2, 0, 4 }, &zi);

    const xi = [_]i16{ 1000, -2000 };
    var zf = [_]f32{ 0.0, 0.0 };
    srsvec.convertI16ToF32(&zf, &xi, 1000.0);
    try expectApprox(zf[0], 1.0, 1e-6);
    try expectApprox(zf[1], -2.0, 1e-6);
}

test "convertF32ToI16 vector rounding, saturation, and tails" {
    var xf: [65]f32 = @splat(0.0);
    xf[0] = 2.5;
    xf[1] = -2.5;
    xf[2] = 40000.0;
    xf[3] = -40000.0;
    xf[4] = 32767.75;
    xf[5] = -32768.75;
    xf[15] = 0.5;
    xf[16] = 1.5;
    xf[63] = -0.5;
    xf[64] = 2.5;
    var zi: [65]i16 = @splat(0);
    srsvec.convertF32ToI16(&zi, &xf, 1.0);
    try std.testing.expectEqual(@as(i16, 2), zi[0]);
    try std.testing.expectEqual(@as(i16, -2), zi[1]);
    try std.testing.expectEqual(@as(i16, 32767), zi[2]);
    try std.testing.expectEqual(@as(i16, -32768), zi[3]);
    try std.testing.expectEqual(@as(i16, 32767), zi[4]);
    try std.testing.expectEqual(@as(i16, -32768), zi[5]);
    try std.testing.expectEqual(@as(i16, 0), zi[15]);
    try std.testing.expectEqual(@as(i16, 2), zi[16]);
    try std.testing.expectEqual(@as(i16, 0), zi[63]);
    // The scalar tail preserves std::round semantics (half away from zero).
    try std.testing.expectEqual(@as(i16, 3), zi[64]);
}

test "convertF32ToI16 scalar tail rounding and saturation" {
    const xf = [_]f32{ 40000.0, -40000.0, 32767.75, -32768.75, 2.5, -2.5, 1.4, -1.6 };
    var zi: [8]i16 = @splat(0);
    srsvec.convertF32ToI16(&zi, &xf, 1.0);
    try std.testing.expectEqualSlices(i16, &.{ 32767, -32768, 32767, -32768, 3, -3, 1, -2 }, &zi);
}

test "bf16 conversion helpers" {
    const xf = [_]f32{ 1.0, 2.0, 0.5, -3.0 };
    var bits = [_]u16{ 0, 0, 0, 0 };
    srsvec.convertF32ToBf16(&bits, &xf);
    try std.testing.expectEqualSlices(u16, &.{ 0x3f80, 0x4000, 0x3f00, 0xc040 }, &bits);

    var out_f = [_]f32{ 0.0, 0.0, 0.0, 0.0 };
    srsvec.convertBf16ToF32(&out_f, &bits);
    try std.testing.expectEqualSlices(f32, &xf, &out_f);

    var out_i16 = [_]i16{ 0, 0 };
    const small_bits = [_]u16{ 0x3f80, 0xc000 };
    srsvec.convertBf16ToI16(&out_i16, &small_bits, 1000.0);
    try std.testing.expectEqualSlices(i16, &.{ 1000, -2000 }, &out_i16);

    var out_bits = [_]u16{ 0, 0 };
    srsvec.convertI16ToBf16(&out_bits, &out_i16, 1000.0);
    try std.testing.expectEqualSlices(u16, &.{ 0x3f80, 0xc000 }, &out_bits);

    const x_i16 = [_]i16{ 1000, -2000 };
    const scales = [_]f32{ 0.001, 0.002 };
    var scaled_bits = [_]u16{ 0, 0 };
    srsvec.convertI16ToBf16Scaled(&scaled_bits, &x_i16, &scales);
    try expectApprox(srsvec.bf16ToF32(scaled_bits[0]), 1.0, 1e-6);
    try expectApprox(srsvec.bf16ToF32(scaled_bits[1]), -4.0, 1e-6);
}

test "bit unpack and pack u32" {
    var bits = [_]u8{ 0, 0, 0, 0, 0, 0, 0 };
    srsvec.bitUnpackU32(&bits, 0b1011001, 7);
    try std.testing.expectEqualSlices(u8, &.{ 1, 0, 1, 1, 0, 0, 1 }, &bits);

    var packed_value: u32 = 0;
    srsvec.bitPackU32(&bits, 7, &packed_value);
    try std.testing.expectEqual(@as(u32, 0b1011001), packed_value);
}

test "bit pack/unpack byte buffers and bit copies" {
    var packed_buf = [_]u8{ 0, 0 };
    const unpacked = [_]u8{ 1, 0, 1, 1, 0 };
    srsvec.bitPackBytes(&packed_buf, 16, 3, &unpacked);

    var out = [_]u8{ 0, 0, 0, 0, 0 };
    srsvec.bitUnpackBytes(&out, &packed_buf, 16, 3);
    try std.testing.expectEqualSlices(u8, &unpacked, &out);

    var dst = [_]u8{ 0, 0 };
    srsvec.bitCopyBuffers(&dst, 16, 2, &packed_buf, 16, 3, 5);
    var dst_unpacked = [_]u8{ 0, 0, 0, 0, 0 };
    srsvec.bitUnpackBytes(&dst_unpacked, &dst, 16, 2);
    try std.testing.expectEqualSlices(u8, &unpacked, &dst_unpacked);

    var from_bytes = [_]u8{ 0, 0 };
    const source = [_]u8{ 0b10101100, 0b11110000 };
    srsvec.bitCopyFromBytes(&from_bytes, 16, &source, 16, 0);
    try std.testing.expectEqualSlices(u8, &source, &from_bytes);
}

test "copyBytes and zeroBytes" {
    const src = [_]u8{ 1, 2, 3, 4, 5 };
    var dst = [_]u8{ 0, 0, 0, 0, 0 };
    srsvec.copyBytes(&dst, &src);
    try std.testing.expectEqualSlices(u8, &src, &dst);

    srsvec.zeroBytes(&dst);
    try std.testing.expectEqualSlices(u8, &.{ 0, 0, 0, 0, 0 }, &dst);

    var empty_dst: [0]u8 = .{};
    const empty_src: [0]u8 = .{};
    srsvec.copyBytes(&empty_dst, &empty_src);
    srsvec.zeroBytes(&empty_dst);
}

test "fillPattern and mean helpers" {
    const pattern = [_]u8{ 0xab, 0xcd };
    var dst = [_]u8{ 0, 0, 0, 0, 0, 0 };
    srsvec.fillPattern(&dst, &pattern);
    try std.testing.expectEqualSlices(u8, &.{ 0xab, 0xcd, 0xab, 0xcd, 0xab, 0xcd }, &dst);

    const xf = [_]f32{ 1.0, 2.0, 3.0, 4.0 };
    try expectApprox(srsvec.meanF32(&xf), 2.5, 1e-6);

    const xc = [_]f32{ 1.0, 2.0, 3.0, 4.0 };
    const m = srsvec.meanCf32(&xc);
    try expectApprox(m.re, 2.0, 1e-6);
    try expectApprox(m.im, 3.0, 1e-6);
}

test "circular shift and byte equality" {
    const src = [_]u8{ 0, 1, 2, 3, 4, 5, 6, 7 };
    var out = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0 };
    srsvec.circShiftForwardBytes(&out, &src, 2, 1);
    try std.testing.expectEqualSlices(u8, &.{ 6, 7, 0, 1, 2, 3, 4, 5 }, &out);
    srsvec.circShiftBackwardBytes(&out, &src, 2, 1);
    try std.testing.expectEqualSlices(u8, &.{ 2, 3, 4, 5, 6, 7, 0, 1 }, &out);

    try std.testing.expect(srsvec.equalBytes(&src, &src));
    var diff = src;
    diff[3] = 99;
    try std.testing.expect(!srsvec.equalBytes(&src, &diff));
    const empty_a = [_]u8{};
    const empty_b = [_]u8{};
    try std.testing.expect(srsvec.equalBytes(&empty_a, &empty_b));
}

test "convolutionSameF32: identity and even-sized kernel" {
    const x = [_]f32{ 1.0, 2.0, 3.0 };
    const y_identity = [_]f32{1.0};
    var out = [_]f32{ 0.0, 0.0, 0.0 };
    srsvec.convolutionSameF32(&out, &x, &y_identity);
    try std.testing.expectEqualSlices(f32, &.{ 1.0, 2.0, 3.0 }, &out);

    const y_two = [_]f32{ 1.0, 1.0 };
    srsvec.convolutionSameF32(&out, &x, &y_two);
    try std.testing.expectEqualSlices(f32, &.{ 3.0, 5.0, 3.0 }, &out);
}

test "accumulateCf32 and binary byte operations" {
    const x = [_]f32{ 1.0, 2.0, 3.0, 4.0 };
    const sum = srsvec.accumulateCf32(&x);
    try expectApprox(sum.re, 4.0, 1e-6);
    try expectApprox(sum.im, 6.0, 1e-6);

    const empty = [_]f32{};
    const empty_sum = srsvec.accumulateCf32(&empty);
    try expectApprox(empty_sum.re, 0.0, 1e-6);
    try expectApprox(empty_sum.im, 0.0, 1e-6);

    const a = [_]u8{ 0b11001100, 0b10101010 };
    const b = [_]u8{ 0b10101010, 0b11110000 };
    var z = [_]u8{ 0, 0 };
    srsvec.binaryXorBytes(&z, &a, &b);
    try std.testing.expectEqualSlices(u8, &.{ 0b01100110, 0b01011010 }, &z);
    srsvec.binaryAndBytes(&z, &a, &b);
    try std.testing.expectEqualSlices(u8, &.{ 0b10001000, 0b10100000 }, &z);
    srsvec.binaryOrBytes(&z, &a, &b);
    try std.testing.expectEqualSlices(u8, &.{ 0b11101110, 0b11111010 }, &z);
}
