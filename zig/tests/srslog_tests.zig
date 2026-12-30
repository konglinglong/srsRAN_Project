const std = @import("std");
const srslog = @import("srslog");

const Collector = struct {
    buf: [512]u8 = undefined,
    len: usize = 0,

    fn append(ctx: ?*anyopaque, data: [*]const u8, len: usize) callconv(.c) void {
        const self: *Collector = @ptrCast(@alignCast(ctx.?));
        @memcpy(self.buf[self.len .. self.len + len], data[0..len]);
        self.len += len;
    }

    fn slice(self: *const Collector) []const u8 {
        return self.buf[0..self.len];
    }
};

test "remove sharp chars" {
    const input = "a#b##c";
    var out: [16]u8 = undefined;
    const n = srslog.removeSharpChars(input, &out);
    try std.testing.expectEqualStrings("abc", out[0..n]);
}

test "format contextual metadata" {
    var c = Collector{};
    srslog.formatMetadata(
        Collector.append,
        &c,
        0,
        50000,
        "ABC",
        'Z',
        true,
        (99 << 32) | 99,
        "",
    );
    try std.testing.expectEqualStrings("1970-01-01T00:00:00.050000 [ABC     ] [Z] [   99.99] ", c.slice());
}

test "format text and json hex dumps" {
    var data: [20]u8 = undefined;
    for (&data, 0..) |*b, i| b.* = @intCast(i);
    var c = Collector{};
    srslog.formatHexDump(Collector.append, &c, &data);
    try std.testing.expectEqualStrings(
        "    0000: 00 01 02 03 04 05 06 07 08 09 0a 0b 0c 0d 0e 0f\n" ++
            "    0010: 10 11 12 13\n",
        c.slice(),
    );
    c = Collector{};
    srslog.srslog_zig_format_json_hex_dump(Collector.append, &c, &data, 12);
    try std.testing.expectEqualStrings(
        ",\n  \"hex_dump\": \"00 01 02 03 04 05 06 07 08 09 0a 0b\"",
        c.slice(),
    );
}

test "backend loop terminates and calls finish" {
    const Ctx = struct {
        remaining: u32 = 3,
        finished: bool = false,
        fn isRunning(raw: ?*anyopaque) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            return if (self.remaining > 0) 1 else 0;
        }
        fn tryProcess(raw: ?*anyopaque) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.remaining -= 1;
            return 1;
        }
        fn finish(raw: ?*anyopaque) callconv(.c) void {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.finished = true;
        }
    };
    var ctx = Ctx{};
    srslog.srslog_zig_backend_run(Ctx.isRunning, Ctx.tryProcess, Ctx.finish, &ctx);
    try std.testing.expect(ctx.finished);
}

test "trace time and threshold helpers" {
    var buf: [32]u8 = undefined;
    const n = srslog.srslog_zig_format_trace_time(&buf, buf.len);
    try std.testing.expectEqual(@as(usize, 19), n);
    try std.testing.expectEqual(@as(u8, 'T'), buf[10]);
    try std.testing.expectEqual(@as(c_int, 1), srslog.srslog_zig_duration_exceeds(10, 10));
    try std.testing.expectEqual(@as(c_int, 0), srslog.srslog_zig_duration_exceeds(9, 10));
}

test "srslog sink/c helpers" {
    const data = "[W] warning text";
    try std.testing.expectEqual(@as(c_int, 1), srslog.srslog_zig_syslog_category(data.ptr, data.len));
    try std.testing.expectEqual(@as(c_int, 0), srslog.srslog_zig_syslog_category("plain", 5));
    var size: u64 = 100;
    try std.testing.expectEqual(@as(c_int, 0), srslog.srslog_zig_file_update_size(500, &size, 200));
    try std.testing.expectEqual(@as(c_int, 1), srslog.srslog_zig_file_update_size(500, &size, 200));
    try std.testing.expectEqual(@as(u64, 500), size);
    try std.testing.expectEqual(@as(c_int, 3), srslog.srslog_zig_convert_c_level(3));
    try std.testing.expectEqual(@as(c_int, -1), srslog.srslog_zig_convert_c_level(9));
}
