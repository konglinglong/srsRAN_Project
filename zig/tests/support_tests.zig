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

const YamlTestNode = struct {
    kind: u8,
    key: []const u8,
    scalar: []const u8 = "",
    children: []const YamlTestNode = &.{},
};

test "yaml flatten emits markers, scalar, map, sequence and null" {
    const nodes = [_]YamlTestNode{
        .{ .kind = 2, .key = "", .children = &.{
            .{ .kind = 1, .key = "a", .scalar = "1" },
            .{ .kind = 2, .key = "m", .children = &.{
                .{ .kind = 1, .key = "b", .scalar = "two" },
            } },
            .{ .kind = 3, .key = "s", .children = &.{
                .{ .kind = 1, .key = "", .scalar = "x" },
                .{ .kind = 1, .key = "", .scalar = "y" },
            } },
            .{ .kind = 4, .key = "n" },
        } },
    };
    const Api = struct {
        fn ty(_: ?*anyopaque, n: ?*const anyopaque) callconv(.c) c_int {
            const node: *const YamlTestNode = @ptrCast(@alignCast(n.?));
            return node.kind;
        }
        fn count(_: ?*anyopaque, n: ?*const anyopaque) callconv(.c) usize {
            const node: *const YamlTestNode = @ptrCast(@alignCast(n.?));
            return node.children.len;
        }
        fn mapKey(_: ?*anyopaque, n: ?*const anyopaque, i: usize, data: *?[*]const u8, len: *usize) callconv(.c) c_int {
            const node: *const YamlTestNode = @ptrCast(@alignCast(n.?));
            data.* = node.children[i].key.ptr;
            len.* = node.children[i].key.len;
            return 1;
        }
        fn mapValue(_: ?*anyopaque, n: ?*const anyopaque, i: usize) callconv(.c) ?*const anyopaque {
            const node: *const YamlTestNode = @ptrCast(@alignCast(n.?));
            return &node.children[i];
        }
        fn seqItem(_: ?*anyopaque, n: ?*const anyopaque, i: usize) callconv(.c) ?*const anyopaque {
            const node: *const YamlTestNode = @ptrCast(@alignCast(n.?));
            return &node.children[i];
        }
        fn scalar(_: ?*anyopaque, n: ?*const anyopaque, len: *usize) callconv(.c) ?[*]const u8 {
            const node: *const YamlTestNode = @ptrCast(@alignCast(n.?));
            len.* = node.scalar.len;
            return node.scalar.ptr;
        }
        fn dump(_: ?*anyopaque, n: ?*const anyopaque, len: *usize) callconv(.c) ?[*]const u8 {
            return scalar(null, n, len);
        }
        fn emit(ctx: ?*anyopaque, name: ?[*]const u8, name_len: usize, parents: ?[*]const ?[*]const u8, parent_lens: ?[*]const usize, n_parents: usize, inputs: ?[*]const ?[*]const u8, input_lens: ?[*]const usize, n_inputs: usize) callconv(.c) c_int {
            const out: *std.ArrayList(u8) = @ptrCast(@alignCast(ctx.?));
            for (0..n_parents) |i| {
                out.appendSlice(std.testing.allocator, parents.?[i].?[0..parent_lens.?[i]]) catch return 0;
                out.appendSlice(std.testing.allocator, "/") catch return 0;
            }
            out.appendSlice(std.testing.allocator, name.?[0..name_len]) catch return 0;
            if (n_inputs > 0) {
                out.appendSlice(std.testing.allocator, "[") catch return 0;
                for (0..n_inputs) |i| {
                    if (i != 0) out.appendSlice(std.testing.allocator, ",") catch return 0;
                    out.appendSlice(std.testing.allocator, inputs.?[i].?[0..input_lens.?[i]]) catch return 0;
                }
                out.appendSlice(std.testing.allocator, "]") catch return 0;
            }
            out.appendSlice(std.testing.allocator, ";") catch return 0;
            return 1;
        }
    };
    var output = std.ArrayList(u8).empty;
    defer output.deinit(std.testing.allocator);
    var napi = support.YamlNodeApi{
        .ctx = null,
        .node_type = Api.ty,
        .map_key = Api.mapKey,
        .child_count = Api.count,
        .map_value = Api.mapValue,
        .seq_item = Api.seqItem,
        .scalar_data = Api.scalar,
        .dump_data = Api.dump,
    };
    var eapi = support.YamlEmitApi{ .ctx = &output, .emit_item = Api.emit };
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_yaml_flatten(&napi, &eapi, &nodes[0]));
    try std.testing.expectEqualStrings(
        "++;a[1];m/++;m/b[two];m/--;s[x,y];n/++;n/--;--;",
        output.items,
    );
}

test "priority pop tries queues in order and bulk fills" {
    const Ctx = struct {
        vals: [3]u32 = .{ 0, 2, 1 },
        popped: [3]u32 = .{ 0, 0, 0 },
        fn tryPop(raw: ?*anyopaque, idx: usize) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            if (self.popped[idx] >= self.vals[idx]) return 0;
            self.popped[idx] += 1;
            return 1;
        }
        fn tryBulk(raw: ?*anyopaque, idx: usize, offset: usize, max: usize) callconv(.c) usize {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            _ = offset;
            const avail = self.vals[idx] - self.popped[idx];
            const take = @min(avail, max);
            self.popped[idx] += take;
            return take;
        }
    };
    var ctx = Ctx{};
    try std.testing.expectEqual(@as(c_int, 1), support.srsran_support_zig_priority_try_pop(&ctx, 3, Ctx.tryPop));
    try std.testing.expectEqual(@as(u32, 1), ctx.popped[1]);
    ctx.popped = .{ 0, 0, 0 };
    try std.testing.expectEqual(@as(usize, 3), support.srsran_support_zig_priority_try_pop_bulk(&ctx, 3, 4, Ctx.tryBulk));
    try std.testing.expectEqual(@as(u32, 2), ctx.popped[1]);
    try std.testing.expectEqual(@as(u32, 1), ctx.popped[2]);
    try std.testing.expectEqual(@as(u32, 0), ctx.popped[0]);
}

test "execution manager add context rollback" {
    const Ctx = struct {
        inserted_ctx: bool = false,
        executors: [2][]const u8 = .{ "a", "a" },
        inserted_execs: u32 = 0,
        erased_execs: u32 = 0,
        rolled_back_ctx: bool = false,
        fn isNull(_: ?*anyopaque) callconv(.c) c_int {
            return 0;
        }
        fn ctxName(_: ?*anyopaque, data: *?[*]const u8, len: *usize) callconv(.c) c_int {
            data.* = "ctx".ptr;
            len.* = 3;
            return 1;
        }
        fn insertCtx(raw: ?*anyopaque, _: ?[*]const u8, _: usize) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.inserted_ctx = true;
            return 1;
        }
        fn eraseCtx(raw: ?*anyopaque, _: ?[*]const u8, _: usize) callconv(.c) void {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.rolled_back_ctx = true;
        }
        fn count(_: ?*anyopaque) callconv(.c) usize {
            return 2;
        }
        fn execName(raw: ?*anyopaque, idx: usize, data: *?[*]const u8, len: *usize) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            data.* = self.executors[idx].ptr;
            len.* = self.executors[idx].len;
            return 1;
        }
        fn execPtr(_: ?*anyopaque, idx: usize) callconv(.c) ?*anyopaque {
            return @ptrFromInt(idx + 1);
        }
        fn insertExec(raw: ?*anyopaque, _: ?[*]const u8, _: usize, _: ?*anyopaque) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            if (self.inserted_execs >= 1) return 0;
            self.inserted_execs += 1;
            return 1;
        }
        fn eraseExec(raw: ?*anyopaque, _: ?[*]const u8, _: usize) callconv(.c) void {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.erased_execs += 1;
        }
    };
    var ctx = Ctx{};
    const api = support.ExecManagerApi{
        .ctx = &ctx,
        .is_null_context = Ctx.isNull,
        .context_name = Ctx.ctxName,
        .insert_context = Ctx.insertCtx,
        .erase_context = Ctx.eraseCtx,
        .executor_count = Ctx.count,
        .executor_name = Ctx.execName,
        .executor_ptr = Ctx.execPtr,
        .insert_executor = Ctx.insertExec,
        .erase_executor = Ctx.eraseExec,
    };
    try std.testing.expectEqual(@as(c_int, 4), support.srsran_support_zig_exec_manager_add_context(&api));
    try std.testing.expect(ctx.inserted_ctx);
    try std.testing.expect(ctx.rolled_back_ctx);
    try std.testing.expectEqual(@as(u32, 1), ctx.erased_execs);
}

test "byte buffer trim head and linearize callback loops" {
    const Node = struct {
        data: [16]u8 = .{ 0, 1, 2, 3, 4, 5, 6, 7, 0, 0, 0, 0, 0, 0, 0, 0 },
        len: usize,
        next: ?*@This() = null,
    };
    const Ctx = struct {
        destroyed: usize = 0,
        fn next(_: ?*anyopaque, raw: ?*const anyopaque) callconv(.c) ?*const anyopaque {
            const n: *const Node = @ptrCast(@alignCast(raw.?));
            return n.next;
        }
        fn len(_: ?*anyopaque, raw: ?*const anyopaque) callconv(.c) usize {
            const n: *const Node = @ptrCast(@alignCast(raw.?));
            return n.len;
        }
        fn trim(_: ?*anyopaque, raw: ?*const anyopaque, bytes: usize) callconv(.c) void {
            const n: *const Node = @ptrCast(@alignCast(raw.?));
            const mut: *Node = @constCast(n);
            mut.len -= bytes;
        }
        fn pop(_: ?*anyopaque, raw: ?*const anyopaque) callconv(.c) ?*const anyopaque {
            const n: *const Node = @ptrCast(@alignCast(raw.?));
            return n.next;
        }
        fn append(raw: ?*anyopaque, head_raw: ?*const anyopaque, seg_raw: ?*const anyopaque) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            const head: *Node = @ptrCast(@alignCast(@constCast(head_raw.?)));
            const seg: *const Node = @ptrCast(@alignCast(seg_raw.?));
            @memcpy(head.data[head.len..][0..seg.len], seg.data[0..seg.len]);
            head.len += seg.len;
            self.destroyed += 1;
            return 1;
        }
        fn destroy(raw: ?*anyopaque, _: ?*const anyopaque) callconv(.c) void {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.destroyed += 1;
        }
    };
    var c = Ctx{};
    var head = Node{ .len = 4 };
    var second = Node{ .len = 4 };
    var third = Node{ .len = 2 };
    second.data[0..4].* = .{ 9, 9, 9, 9 };
    third.data[0..2].* = .{ 8, 8 };
    head.next = &second;
    second.next = &third;
    _ = support.srsran_support_zig_bb_linearize(&c, &head, Ctx.next, Ctx.append, Ctx.destroy);
    try std.testing.expectEqual(@as(usize, 4), c.destroyed);
    try std.testing.expectEqual(@as(usize, 10), head.len);
    try std.testing.expectEqual(@as(u8, 9), head.data[5]);
    try std.testing.expectEqual(@as(u8, 8), head.data[9]);

    var list_head = Node{ .len = 3 };
    var tail = Node{ .len = 2 };
    list_head.next = &tail;
    support.srsran_support_zig_bb_trim_head(&c, &list_head, 4, Ctx.len, Ctx.trim, Ctx.pop);
    try std.testing.expectEqual(@as(usize, 0), list_head.len);
    try std.testing.expectEqual(@as(usize, 1), tail.len);
}

test "chain layout aligns slice array and computes capacity" {
    var backing: [256]u8 align(64) = undefined;
    var slices: ?*anyopaque = null;
    var max_slices: usize = 0;
    const base = @intFromPtr(&backing);
    const misaligned: *anyopaque = @ptrFromInt(base + 1);
    support.srsran_support_zig_chain_layout(misaligned, 64, 32, 256, &slices, &max_slices);
    try std.testing.expectEqual(@as(usize, 8), max_slices);
    try std.testing.expectEqual(@as(usize, 0), @intFromPtr(slices.?) % 64);
    try std.testing.expect(@intFromPtr(slices.?) > base);
}

test "yaml to_config traverses options, flags, defaults and subcommands" {
    const Opt = struct {
        name: []const u8,
        configurable: bool = true,
        type_size: u32 = 1,
        count: u32 = 0,
        results: []const []const u8 = &.{},
        default_str: []const u8 = "",
    };
    const App = struct {
        opts: []const Opt = &.{},
        subs: []const *const @This() = &.{},
        name: []const u8 = "",
        count: u32 = 1,
        disabled: bool = false,
    };
    const child = App{ .name = "sub", .opts = &.{
        .{ .name = "flag", .type_size = 0, .count = 1 },
    } };
    const root = App{ .opts = &.{
        .{ .name = "scalar", .count = 1, .results = &.{"hello"} },
        .{ .name = "many", .count = 2, .results = &.{ "1", "2" } },
        .{ .name = "def", .count = 0, .default_str = "7" },
        .{ .name = "flag", .type_size = 0, .count = 0 },
        .{ .name = "hidden", .configurable = false, .count = 1, .results = &.{"x"} },
    }, .subs = &.{&child} };
    const Ctx = struct {
        out: std.ArrayList(u8) = .empty,
        fn append(self: *@This(), s: []const u8) !void {
            try self.out.appendSlice(std.testing.allocator, s);
        }
        fn optionCount(_: ?*anyopaque, raw: ?*const anyopaque) callconv(.c) usize {
            const a: *const App = @ptrCast(@alignCast(raw.?));
            return a.opts.len;
        }
        fn optionInfo(_: ?*anyopaque, raw: ?*const anyopaque, idx: usize, name: *?[*]const u8, name_len: *usize, configurable: *c_int, type_size: *c_uint, count: *c_uint, results_count: *usize, default_str: *?[*]const u8, default_len: *usize) callconv(.c) c_int {
            const a: *const App = @ptrCast(@alignCast(raw.?));
            const o = a.opts[idx];
            name.* = o.name.ptr;
            name_len.* = o.name.len;
            configurable.* = if (o.configurable) 1 else 0;
            type_size.* = o.type_size;
            count.* = o.count;
            results_count.* = o.results.len;
            default_str.* = if (o.default_str.len == 0) null else o.default_str.ptr;
            default_len.* = o.default_str.len;
            return 1;
        }
        fn optionResult(_: ?*anyopaque, raw: ?*const anyopaque, opt_idx: usize, res_idx: usize, data: *?[*]const u8, len: *usize) callconv(.c) c_int {
            const a: *const App = @ptrCast(@alignCast(raw.?));
            const r = a.opts[opt_idx].results[res_idx];
            data.* = r.ptr;
            len.* = r.len;
            return 1;
        }
        fn subCount(_: ?*anyopaque, raw: ?*const anyopaque) callconv(.c) usize {
            const a: *const App = @ptrCast(@alignCast(raw.?));
            return a.subs.len;
        }
        fn subInfo(_: ?*anyopaque, raw: ?*const anyopaque, idx: usize, child_app: *?*const anyopaque, name: *?[*]const u8, name_len: *usize, disabled: *c_int, count: *c_uint) callconv(.c) c_int {
            const a: *const App = @ptrCast(@alignCast(raw.?));
            const s = a.subs[idx];
            child_app.* = s;
            name.* = s.name.ptr;
            name_len.* = s.name.len;
            disabled.* = if (s.disabled) 1 else 0;
            count.* = s.count;
            return 1;
        }
        fn createMap(raw: ?*anyopaque) callconv(.c) ?*const anyopaque {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.out.appendSlice(std.testing.allocator, "{") catch return null;
            return self;
        }
        fn setScalar(raw: ?*anyopaque, map: ?*const anyopaque, key: ?[*]const u8, key_len: usize, val: ?[*]const u8, val_len: usize) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            const m: *@This() = @ptrCast(@alignCast(@constCast(map.?)));
            self.out.appendSlice(std.testing.allocator, key.?[0..key_len]) catch return 0;
            self.out.appendSlice(std.testing.allocator, "=") catch return 0;
            self.out.appendSlice(std.testing.allocator, val.?[0..val_len]) catch return 0;
            self.out.appendSlice(std.testing.allocator, ";") catch return 0;
            _ = m;
            return 1;
        }
        fn appendLoaded(raw: ?*anyopaque, map: ?*const anyopaque, key: ?[*]const u8, key_len: usize, val: ?[*]const u8, val_len: usize) callconv(.c) c_int {
            _ = map;
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.out.appendSlice(std.testing.allocator, key.?[0..key_len]) catch return 0;
            self.out.appendSlice(std.testing.allocator, "+=") catch return 0;
            self.out.appendSlice(std.testing.allocator, val.?[0..val_len]) catch return 0;
            self.out.appendSlice(std.testing.allocator, ";") catch return 0;
            return 1;
        }
        fn setDefault(raw: ?*anyopaque, map: ?*const anyopaque, key: ?[*]const u8, key_len: usize, val: ?[*]const u8, val_len: usize) callconv(.c) c_int {
            return setScalar(raw, map, key, key_len, val, val_len);
        }
        fn setBool(raw: ?*anyopaque, map: ?*const anyopaque, key: ?[*]const u8, key_len: usize, value: c_int) callconv(.c) c_int {
            _ = map;
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.out.appendSlice(std.testing.allocator, key.?[0..key_len]) catch return 0;
            self.out.appendSlice(std.testing.allocator, if (value != 0) "=true;" else "=false;") catch return 0;
            return 1;
        }
        fn setCount(raw: ?*anyopaque, map: ?*const anyopaque, key: ?[*]const u8, key_len: usize, value: usize) callconv(.c) c_int {
            _ = map;
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.out.appendSlice(std.testing.allocator, key.?[0..key_len]) catch return 0;
            var buf: [32]u8 = undefined;
            const text = std.fmt.bufPrint(&buf, "={d};", .{value}) catch return 0;
            self.out.appendSlice(std.testing.allocator, text) catch return 0;
            return 1;
        }
        fn attachSub(raw: ?*anyopaque, parent: ?*const anyopaque, key: ?[*]const u8, key_len: usize, child_map: ?*const anyopaque) callconv(.c) c_int {
            _ = parent;
            _ = child_map;
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.out.appendSlice(std.testing.allocator, "}sub:") catch return 0;
            self.out.appendSlice(std.testing.allocator, key.?[0..key_len]) catch return 0;
            self.out.appendSlice(std.testing.allocator, ";") catch return 0;
            return 1;
        }
        fn emit(raw: ?*anyopaque, _: ?*const anyopaque) callconv(.c) void {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.out.appendSlice(std.testing.allocator, "}") catch {};
        }
    };
    var ctx = Ctx{};
    defer ctx.out.deinit(std.testing.allocator);
    const cli = support.CliApi{
        .ctx = &ctx,
        .option_count = Ctx.optionCount,
        .option_info = Ctx.optionInfo,
        .option_result = Ctx.optionResult,
        .subcommand_count = Ctx.subCount,
        .subcommand_info = Ctx.subInfo,
    };
    const builder = support.YamlBuilderApi{
        .ctx = &ctx,
        .create_map = Ctx.createMap,
        .set_scalar_string = Ctx.setScalar,
        .append_loaded_result = Ctx.appendLoaded,
        .set_default_loaded = Ctx.setDefault,
        .set_bool = Ctx.setBool,
        .set_count = Ctx.setCount,
        .attach_subcommand = Ctx.attachSub,
        .emit_dump = Ctx.emit,
    };
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_yaml_to_config(&cli, &builder, &root, 1));
    try std.testing.expectEqualStrings("{scalar=hello;many+=1;many+=2;def=7;flag=false;{flag=true;}sub:sub;}", ctx.out.items);
}

test "yaml flatten copies sequence dump strings before callback buffer changes" {
    const Node = struct {
        kind: u8,
        children: []const @This() = &.{},
    };
    const nodes = [_]Node{.{ .kind = 2, .children = &.{
        .{ .kind = 3, .children = &.{ .{ .kind = 1 }, .{ .kind = 1 } } },
    } }};
    const Ctx = struct {
        scratch: [16]u8 = undefined,
        iter: usize = 0,
        out: std.ArrayList(u8) = .empty,
        fn ty(_: ?*anyopaque, raw: ?*const anyopaque) callconv(.c) c_int {
            const n: *const Node = @ptrCast(@alignCast(raw.?));
            return n.kind;
        }
        fn count(_: ?*anyopaque, raw: ?*const anyopaque) callconv(.c) usize {
            const n: *const Node = @ptrCast(@alignCast(raw.?));
            return n.children.len;
        }
        fn mapKey(_: ?*anyopaque, _: ?*const anyopaque, _: usize, data: *?[*]const u8, len: *usize) callconv(.c) c_int {
            data.* = "seq".ptr;
            len.* = 3;
            return 1;
        }
        fn mapValue(_: ?*anyopaque, raw: ?*const anyopaque, i: usize) callconv(.c) ?*const anyopaque {
            const n: *const Node = @ptrCast(@alignCast(raw.?));
            return &n.children[i];
        }
        fn seqItem(_: ?*anyopaque, raw: ?*const anyopaque, i: usize) callconv(.c) ?*const anyopaque {
            const n: *const Node = @ptrCast(@alignCast(raw.?));
            return &n.children[i];
        }
        fn scalar(_: ?*anyopaque, _: ?*const anyopaque, len: *usize) callconv(.c) ?[*]const u8 {
            len.* = 0;
            return null;
        }
        fn dump(raw: ?*anyopaque, _: ?*const anyopaque, len: *usize) callconv(.c) ?[*]const u8 {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            const text = if (self.iter == 0) "one" else "two";
            self.iter += 1;
            @memcpy(self.scratch[0..text.len], text);
            len.* = text.len;
            return &self.scratch;
        }
        fn emit(raw: ?*anyopaque, name: ?[*]const u8, name_len: usize, parents: ?[*]const ?[*]const u8, parent_lens: ?[*]const usize, n_parents: usize, inputs: ?[*]const ?[*]const u8, input_lens: ?[*]const usize, n_inputs: usize) callconv(.c) c_int {
            _ = parents;
            _ = parent_lens;
            _ = n_parents;
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.out.appendSlice(std.testing.allocator, name.?[0..name_len]) catch return 0;
            self.out.append(std.testing.allocator, ':') catch return 0;
            for (0..n_inputs) |i| {
                if (i != 0) self.out.append(std.testing.allocator, ',') catch return 0;
                self.out.appendSlice(std.testing.allocator, inputs.?[i].?[0..input_lens.?[i]]) catch return 0;
            }
            self.out.append(std.testing.allocator, ';') catch return 0;
            return 1;
        }
    };
    var ctx = Ctx{};
    defer ctx.out.deinit(std.testing.allocator);
    const napi = support.YamlNodeApi{
        .ctx = &ctx,
        .node_type = Ctx.ty,
        .map_key = Ctx.mapKey,
        .child_count = Ctx.count,
        .map_value = Ctx.mapValue,
        .seq_item = Ctx.seqItem,
        .scalar_data = Ctx.scalar,
        .dump_data = Ctx.dump,
    };
    const eapi = support.YamlEmitApi{ .ctx = &ctx, .emit_item = Ctx.emit };
    try std.testing.expectEqual(@as(c_int, 0), support.srsran_support_zig_yaml_flatten(&napi, &eapi, &nodes[0]));
    try std.testing.expect(std.mem.indexOf(u8, ctx.out.items, "seq:one,two;") != null);
}
