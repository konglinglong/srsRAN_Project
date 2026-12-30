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
