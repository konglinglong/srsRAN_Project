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
