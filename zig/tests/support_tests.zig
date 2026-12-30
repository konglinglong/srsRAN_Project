const std = @import("std");
const support = @import("support");

test "primeGreaterThan and primeLowerThan" {
    try std.testing.expectEqual(@as(?u32, 2), support.primeGreaterThan(0));
    try std.testing.expectEqual(@as(?u32, 2), support.primeGreaterThan(1));
    try std.testing.expectEqual(@as(?u32, 3), support.primeGreaterThan(2));
    try std.testing.expectEqual(@as(?u32, 5), support.primeGreaterThan(3));
    try std.testing.expectEqual(@as(?u32, 3299), support.primeGreaterThan(3298));
    try std.testing.expectEqual(@as(?u32, null), support.primeGreaterThan(3299));

    try std.testing.expectEqual(@as(?u32, 2), support.primeLowerThan(3));
    try std.testing.expectEqual(@as(?u32, 3), support.primeLowerThan(5));
    try std.testing.expectEqual(@as(?u32, 3271), support.primeLowerThan(3298));
    try std.testing.expectEqual(@as(?u32, 2), support.primeLowerThan(2));
    try std.testing.expectEqual(@as(?u32, null), support.primeLowerThan(3299));
}

const MockBitWriter = struct {
    data: [64]u8 = @splat(0),
    len: usize = 0,

    fn appendZero(ctx: ?*anyopaque) callconv(.c) c_int {
        const self: *MockBitWriter = @ptrCast(@alignCast(ctx.?));
        if (self.len >= self.data.len) return 0;
        self.data[self.len] = 0;
        self.len += 1;
        return 1;
    }

    fn addLast(ctx: ?*anyopaque, val: u8) callconv(.c) c_int {
        const self: *MockBitWriter = @ptrCast(@alignCast(ctx.?));
        if (self.len == 0) return 0;
        self.data[self.len - 1] +%= val;
        return 1;
    }
};

test "bit encoder pack bits across byte boundaries" {
    var writer = MockBitWriter{};
    var vtable = support.BitWriter{
        .ctx = &writer,
        .append_zero_byte = MockBitWriter.appendZero,
        .add_last_byte = MockBitWriter.addLast,
    };
    var offset: u8 = 0;
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_bit_encode_pack(&vtable, &offset, 0b101, 3));
    try std.testing.expectEqual(@as(u8, 0b10100000), writer.data[0]);
    try std.testing.expectEqual(@as(u8, 3), offset);
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_bit_encode_pack(&vtable, &offset, 0b1, 2));
    try std.testing.expectEqual(@as(u8, 0b10101000), writer.data[0]);
    try std.testing.expectEqual(@as(u8, 5), offset);
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_bit_encode_pack(&vtable, &offset, 0xc000000000000001, 64));
    const expected = [_]u8{ 0b10101110, 0, 0, 0, 0, 0, 0, 0, 0x08 };
    try std.testing.expectEqualSlices(u8, &expected, writer.data[0..writer.len]);
    try std.testing.expectEqual(@as(u8, 5), offset);
}

const MockBitReader = struct {
    data: []const u8,
    pos: usize = 0,

    fn isEnd(ctx: ?*anyopaque) callconv(.c) c_int {
        const self: *MockBitReader = @ptrCast(@alignCast(ctx.?));
        return if (self.pos >= self.data.len) 1 else 0;
    }
    fn current(ctx: ?*anyopaque) callconv(.c) u8 {
        const self: *MockBitReader = @ptrCast(@alignCast(ctx.?));
        return self.data[self.pos];
    }
    fn advance(ctx: ?*anyopaque) callconv(.c) void {
        const self: *MockBitReader = @ptrCast(@alignCast(ctx.?));
        self.pos += 1;
    }
};

test "bit decoder unpack aligned and unaligned" {
    const bytes = [_]u8{ 0xc0, 0x0f, 0x00, 0x00, 0x00, 0x00, 0xf0, 0x01 };
    var reader = MockBitReader{ .data = &bytes };
    var vtable = support.BitReader{
        .ctx = &reader,
        .is_end = MockBitReader.isEnd,
        .current_byte = MockBitReader.current,
        .advance_byte = MockBitReader.advance,
    };
    var offset: u8 = 0;
    var value: u64 = 0;
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_bit_decode_bits(&vtable, &offset, 64, &value));
    try std.testing.expectEqual(@as(u64, 0xc00f00000000f001), value);
    try std.testing.expectEqual(@as(u8, 0), offset);
    try std.testing.expectEqual(@as(usize, 8), reader.pos);
}
