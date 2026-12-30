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
