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

test "transport layer address parse, bitstring, compare" {
    var storage_a: [128]u8 = @splat(0);
    var storage_b: [128]u8 = @splat(0);
    var len_a: u32 = 0;
    var len_b: u32 = 0;
    const ip4 = "127.0.0.1";
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_tla_from_string(ip4.ptr, ip4.len, &storage_a, &len_a));
    try std.testing.expectEqual(@as(u32, 16), len_a);
    var bits: [128]u8 = undefined;
    const n = support.srsran_support_zig_tla_to_bitstring(&storage_a, len_a, &bits, bits.len);
    try std.testing.expectEqual(@as(c_int, 32), n);
    try std.testing.expectEqualStrings("01111111000000000000000000000001", bits[0..32]);

    const ip6 = "2001:db8::1";
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_tla_from_string(ip6.ptr, ip6.len, &storage_b, &len_b));
    try std.testing.expectEqual(@as(u32, 28), len_b);
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_tla_equal(&storage_a, len_a, &storage_b, len_b));
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_tla_equal(&storage_a, len_a, &storage_a, len_a));

    var len_c: u32 = 0;
    const bitstr = "01111111000000000000000000000001";
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_tla_from_bitstring(bitstr.ptr, bitstr.len, &storage_b, &len_c));
    try std.testing.expectEqual(@as(u32, 16), len_c);
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_tla_equal(&storage_a, len_a, &storage_b, len_c));
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_tla_less(&storage_a, len_a, &storage_a, len_a + 1));
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_tla_less(&storage_a, len_a, &storage_a, len_a));
}

test "sock_type_to_str, port extraction, getnameinfo" {
    try std.testing.expectEqualStrings("SOCK_STREAM", std.mem.span(support.srsran_support_zig_sock_type_to_str(1)));
    try std.testing.expectEqualStrings("SOCK_DGRAM", std.mem.span(support.srsran_support_zig_sock_type_to_str(2)));
    try std.testing.expectEqualStrings("unknown type", std.mem.span(support.srsran_support_zig_sock_type_to_str(999)));
    var storage: [128]u8 = @splat(0);
    var len: u32 = 0;
    const ip = "127.0.0.1";
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_tla_from_string(ip.ptr, ip.len, &storage, &len));
    storage[2] = 0x1f;
    storage[3] = 0x90;
    var ok: c_int = 0;
    try std.testing.expectEqual(@as(c_int, 8080), support.srsran_support_zig_sockaddr_to_port(&storage, &ok));
    try std.testing.expectEqual(@as(c_int, 1), ok);
    var host: [128]u8 = undefined;
    var port: c_int = 0;
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_getnameinfo(&storage, len, &host, host.len, &port));
    try std.testing.expectEqualStrings("127.0.0.1", std.mem.sliceTo(&host, 0));
    try std.testing.expectEqual(@as(c_int, 8080), port);
}

test "token bucket state transitions" {
    var bucket: u32 = 50;
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_token_bucket_consume(&bucket, 20, 0));
    try std.testing.expectEqual(@as(u32, 30), bucket);
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_token_bucket_consume(&bucket, 60, 0));
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_token_bucket_consume(&bucket, 30, 0));
    try std.testing.expectEqual(@as(u32, 0), bucket);
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_token_bucket_refill(&bucket, 50, 5, 0));
    try std.testing.expectEqual(@as(u32, 5), bucket);
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_token_bucket_refill(&bucket, 50, 50, 0));
    try std.testing.expectEqual(@as(u32, 50), bucket);
    var stopped: u8 = 0;
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_token_bucket_stop(&stopped));
    try std.testing.expectEqual(@as(u8, 1), stopped);
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_token_bucket_stop(&stopped));
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_token_bucket_consume(&bucket, 5, stopped));
    try std.testing.expectEqual(@as(c_int, 2), support.srsran_support_zig_token_bucket_refill(&bucket, 50, 5, stopped));
}

test "execution context description thread-local accessors" {
    try std.testing.expectEqual(@as(c_uint, 1), support.srsran_support_zig_exec_ctx_get_workers());
    try std.testing.expectEqual(@as(c_uint, 0), support.srsran_support_zig_exec_ctx_get_worker_index());
    support.srsran_support_zig_exec_ctx_set(4, 2);
    try std.testing.expectEqual(@as(c_uint, 4), support.srsran_support_zig_exec_ctx_get_workers());
    try std.testing.expectEqual(@as(c_uint, 2), support.srsran_support_zig_exec_ctx_get_worker_index());
    support.srsran_support_zig_exec_ctx_set(1, 0);
}

test "hex decode and align_next" {
    const hex = "0102030405FF";
    var out: [8]u8 = undefined;
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_hex_decode(hex.ptr, hex.len, &out, out.len));
    try std.testing.expectEqualSlices(u8, &.{ 1, 2, 3, 4, 5, 0xff }, out[0..6]);
    const bad = "0G";
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_hex_decode(bad.ptr, bad.len, &out, out.len));
    try std.testing.expectEqual(@as(usize, 32), support.srsran_support_zig_align_next(17, 16));
    try std.testing.expectEqual(@as(usize, 16), support.srsran_support_zig_align_next(16, 16));
}

test "worker loop drains via callback until stop" {
    const Ctx = struct {
        count: u32 = 0,
        fn pop(raw: ?*anyopaque) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            if (self.count >= 5) return 0;
            self.count += 1;
            return 1;
        }
    };
    var ctx = Ctx{};
    support.srsran_support_zig_worker_loop(&ctx, Ctx.pop);
    try std.testing.expectEqual(@as(u32, 5), ctx.count);
}

test "timer, epoll and sctp helpers" {
    try std.testing.expectEqual(@as(u32, 11), support.srsran_support_zig_timer_next_timeout(10, 1));
    try std.testing.expectEqual(@as(u32, 25), support.srsran_support_zig_timer_next_timeout(10, 15));
    try std.testing.expectEqual(@as(u32, 11), support.srsran_support_zig_timer_next_timeout(10, 0));
    try std.testing.expectEqual(@as(u32, 0x34), support.srsran_support_zig_timer_wheel_index(0x1234, 0x00FF));
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_epoll_classify(0x001));
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_epoll_classify(0x010));
    try std.testing.expectEqual(@as(c_int, 2), support.srsran_support_zig_epoll_classify(0x008));
    try std.testing.expectEqual(@as(c_int, 3), support.srsran_support_zig_epoll_classify(0x004));
}
