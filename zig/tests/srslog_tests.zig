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

test "filename split and indexed build helpers" {
    const Case = struct { in: []const u8, base: []const u8, ext: []const u8, has: bool };
    const cases = [_]Case{
        .{ .in = "filename", .base = "filename", .ext = "", .has = false },
        .{ .in = ".filename", .base = ".filename", .ext = "", .has = false },
        .{ .in = "filename.", .base = "filename.", .ext = "", .has = false },
        .{ .in = "filename.txt", .base = "filename", .ext = ".txt", .has = true },
        .{ .in = "/a/b/filename.txt", .base = "/a/b/filename", .ext = ".txt", .has = true },
    };
    for (cases) |c| {
        var base_len: usize = 0;
        var ext_off: usize = 0;
        const has = srslog.srslog_zig_split_filename_extension(c.in.ptr, c.in.len, &base_len, &ext_off);
        try std.testing.expectEqual(@as(c_int, if (c.has) 1 else 0), has);
        try std.testing.expectEqualStrings(c.base, c.in[0..base_len]);
        if (c.has) try std.testing.expectEqualStrings(c.ext, c.in[ext_off..]);
    }
}

test "text and json formatting helpers emit exact syntax" {
    const Out = struct {
        buf: [512]u8 = undefined,
        len: usize = 0,
        fn append(raw: ?*anyopaque, data: [*]const u8, n: usize) callconv(.c) void {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            @memcpy(self.buf[self.len..][0..n], data[0..n]);
            self.len += n;
        }
    };
    var out = Out{};
    srslog.srslog_zig_format_text_metric(Out.append, &out, 0, 2, "s", 1, "snr", 3, "5.1", 3, "dB", 2, 0);
    try std.testing.expectEqualStrings("    snr: 5.1 dB\n", out.buf[0..out.len]);
    out.len = 0;
    srslog.srslog_zig_format_text_metric(Out.append, &out, 1, 0, "RF", 2, "SNR", 3, "5.1", 3, "dB", 2, 1);
    try std.testing.expectEqualStrings("RF_SNR: 5.1 dB, ", out.buf[0..out.len]);
    out.len = 0;
    srslog.srslog_zig_format_json_metric(Out.append, &out, 4, "name", 4, "value", 5, 1, 1);
    try std.testing.expectEqualStrings("    \"name\": \"value\",\n", out.buf[0..out.len]);
    out.len = 0;
    srslog.srslog_zig_build_filename_with_index(Out.append, &out, "file.txt", 8, 12);
    try std.testing.expectEqualStrings("file.12.txt", out.buf[0..out.len]);
}
