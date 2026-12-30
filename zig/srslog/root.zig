// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of srslog primitives migrated in M3.

const std = @import("std");
extern "c" fn usleep(usec: c_uint) c_int;
extern "c" fn fwrite(ptr: ?*const anyopaque, size: usize, nmemb: usize, stream: ?*anyopaque) usize;
extern "c" fn fflush(stream: ?*anyopaque) c_int;

pub const AppendFn = ?*const fn (?*anyopaque, [*]const u8, usize) callconv(.c) void;

fn append(cb: AppendFn, ctx: ?*anyopaque, bytes: []const u8) void {
    if (bytes.len == 0) return;
    const f = cb orelse return;
    f(ctx, bytes.ptr, bytes.len);
}

fn appendFmt(cb: AppendFn, ctx: ?*anyopaque, comptime fmt: []const u8, args: anytype) void {
    var buf: [128]u8 = undefined;
    const out = std.fmt.bufPrint(&buf, fmt, args) catch return;
    append(cb, ctx, out);
}

fn appendUnsignedFixed(cb: AppendFn, ctx: ?*anyopaque, value_in: u64, width: usize, base: u64, upper: bool) void {
    const digits = if (upper) "0123456789ABCDEF" else "0123456789abcdef";
    var tmp: [32]u8 = undefined;
    var n: usize = 0;
    var value = value_in;
    if (value == 0) {
        tmp[0] = '0';
        n = 1;
    } else {
        while (value != 0 and n < tmp.len) {
            tmp[n] = digits[@intCast(value % base)];
            value /= base;
            n += 1;
        }
    }
    var pad: usize = if (n < width) width - n else 0;
    while (pad > 0) : (pad -= 1) append(cb, ctx, "0");
    var i: usize = n;
    while (i > 0) {
        i -= 1;
        append(cb, ctx, &[_]u8{tmp[i]});
    }
}

fn appendSignedFixed(cb: AppendFn, ctx: ?*anyopaque, value: i64, width: usize) void {
    var uv: u64 = undefined;
    if (value < 0) {
        append(cb, ctx, "-");
        uv = @intCast(-value);
    } else {
        uv = @intCast(value);
    }
    appendUnsignedFixed(cb, ctx, uv, width, 10, false);
}

pub fn removeSharpChars(input: []const u8, out: []u8) usize {
    var n: usize = 0;
    for (input) |ch| {
        if (ch == '#') continue;
        if (n >= out.len) break;
        out[n] = ch;
        n += 1;
    }
    return n;
}

pub export fn srslog_zig_remove_sharp_chars(
    in: ?[*]const u8,
    len: usize,
    out: ?[*]u8,
    out_cap: usize,
) callconv(.c) usize {
    const src = in orelse return 0;
    const dst = out orelse return 0;
    return removeSharpChars(src[0..len], dst[0..out_cap]);
}

const CivilDate = struct { year: i64, month: u32, day: u32 };

fn civilFromDays(days_in: i64) CivilDate {
    const z = days_in + 719468;
    const era = @divFloor(z, 146097);
    const doe = z - era * 146097;
    const yoe = @divFloor(doe - @divFloor(doe, 1460) + @divFloor(doe, 36524) - @divFloor(doe, 146096), 365);
    const y = yoe + era * 400;
    const doy = doe - (365 * yoe + @divFloor(yoe, 4) - @divFloor(yoe, 100));
    const mp = @divFloor(5 * doy + 2, 153);
    const d = doy - @divFloor(153 * mp + 2, 5) + 1;
    const m = if (mp < 10) mp + 3 else mp - 9;
    const year = y + @as(i64, if (m <= 2) 1 else 0);
    return .{ .year = year, .month = @intCast(m), .day = @intCast(d) };
}

pub fn formatTimestamp(cb: AppendFn, ctx: ?*anyopaque, time_sec: i64, time_usec: u32) void {
    const days = @divFloor(time_sec, 86400);
    const rem: u32 = @intCast(@mod(time_sec, 86400));
    const hour = rem / 3600;
    const minute = (rem % 3600) / 60;
    const second = rem % 60;
    const date = civilFromDays(days);
    appendSignedFixed(cb, ctx, date.year, 4);
    append(cb, ctx, "-");
    appendUnsignedFixed(cb, ctx, date.month, 2, 10, false);
    append(cb, ctx, "-");
    appendUnsignedFixed(cb, ctx, date.day, 2, 10, false);
    append(cb, ctx, "T");
    appendUnsignedFixed(cb, ctx, hour, 2, 10, false);
    append(cb, ctx, ":");
    appendUnsignedFixed(cb, ctx, minute, 2, 10, false);
    append(cb, ctx, ":");
    appendUnsignedFixed(cb, ctx, second, 2, 10, false);
    append(cb, ctx, ".");
    appendUnsignedFixed(cb, ctx, time_usec, 6, 10, false);
    append(cb, ctx, " ");
}

pub fn formatMetadata(
    cb: AppendFn,
    ctx: ?*anyopaque,
    time_sec: i64,
    time_usec: u32,
    log_name: []const u8,
    log_tag: u8,
    context_enabled: bool,
    context_value: u64,
    label: []const u8,
) void {
    formatTimestamp(cb, ctx, time_sec, time_usec);
    if (log_name.len != 0) {
        append(cb, ctx, "[");
        append(cb, ctx, log_name);
        var pad: usize = if (log_name.len < 8) 8 - log_name.len else 0;
        while (pad > 0) : (pad -= 1) append(cb, ctx, " ");
        append(cb, ctx, "] ");
    }
    if (log_tag != 0) {
        append(cb, ctx, "[");
        append(cb, ctx, &[_]u8{log_tag});
        append(cb, ctx, "] ");
    }
    if (context_enabled) {
        const hi: u32 = @truncate(context_value >> 32);
        const lo: u32 = @truncate(context_value);
        var tmp_buf: [32]u8 = undefined;
        const ctx_str = std.fmt.bufPrint(&tmp_buf, "{d}.{d}", .{ hi, lo }) catch "";
        append(cb, ctx, "[");
        if (ctx_str.len < 8) {
            var pad: usize = 8 - ctx_str.len;
            while (pad > 0) : (pad -= 1) append(cb, ctx, " ");
        }
        append(cb, ctx, ctx_str);
        append(cb, ctx, "] ");
    }
    if (label.len != 0) append(cb, ctx, label);
}

pub export fn srslog_zig_format_metadata(
    append_cb: AppendFn,
    ctx: ?*anyopaque,
    time_sec: i64,
    time_usec: u32,
    log_name: ?[*]const u8,
    log_name_len: usize,
    log_tag: u8,
    context_enabled: u8,
    context_value: u64,
    label: ?[*]const u8,
    label_len: usize,
) callconv(.c) void {
    const name_slice: []const u8 = if (log_name) |p| p[0..log_name_len] else "";
    const label_slice: []const u8 = if (label) |p| p[0..label_len] else "";
    formatMetadata(
        append_cb,
        ctx,
        time_sec,
        time_usec,
        name_slice,
        log_tag,
        context_enabled != 0,
        context_value,
        label_slice,
    );
}

fn appendHex2(cb: AppendFn, ctx: ?*anyopaque, byte: u8) void {
    const lut = "0123456789abcdef";
    const out = [2]u8{ lut[byte >> 4], lut[byte & 0x0f] };
    append(cb, ctx, &out);
}

pub fn formatHexDump(cb: AppendFn, ctx: ?*anyopaque, data: []const u8) void {
    var offset: usize = 0;
    while (offset < data.len) {
        const n = @min(@as(usize, 16), data.len - offset);
        append(cb, ctx, "    ");
        appendUnsignedFixed(cb, ctx, offset, 4, 16, false);
        append(cb, ctx, ": ");
        for (0..n) |i| {
            if (i != 0) append(cb, ctx, " ");
            appendHex2(cb, ctx, data[offset + i]);
        }
        append(cb, ctx, "\n");
        offset += n;
    }
}

pub export fn srslog_zig_format_hex_dump(
    append_cb: AppendFn,
    ctx: ?*anyopaque,
    data: ?[*]const u8,
    len: usize,
) callconv(.c) void {
    if (len == 0) return;
    const src = data orelse return;
    formatHexDump(append_cb, ctx, src[0..len]);
}

pub export fn srslog_zig_format_json_hex_dump(
    append_cb: AppendFn,
    ctx: ?*anyopaque,
    data: ?[*]const u8,
    len: usize,
) callconv(.c) void {
    if (len == 0) return;
    const src = data orelse return;
    append(append_cb, ctx, ",\n  \"hex_dump\": \"");
    for (src[0..len], 0..) |byte, i| {
        if (i != 0) append(append_cb, ctx, " ");
        appendHex2(append_cb, ctx, byte);
    }
    append(append_cb, ctx, "\"");
}

pub const BackendBoolFn = ?*const fn (?*anyopaque) callconv(.c) c_int;
pub const BackendVoidFn = ?*const fn (?*anyopaque) callconv(.c) void;

pub export fn srslog_zig_backend_run(
    is_running: BackendBoolFn,
    try_process: BackendBoolFn,
    finish: BackendVoidFn,
    ctx: ?*anyopaque,
) callconv(.c) void {
    const running_cb = is_running orelse return;
    const process_cb = try_process orelse return;
    while (running_cb(ctx) != 0) {
        if (process_cb(ctx) == 0) {
            _ = usleep(100);
        }
    }
    if (finish) |f| f(ctx);
}

const CTm = extern struct {
    sec: c_int,
    min: c_int,
    hour: c_int,
    mday: c_int,
    mon: c_int,
    year: c_int,
    wday: c_int,
    yday: c_int,
    isdst: c_int,
    gmtoff: c_long,
    zone: ?[*:0]const u8,
};
extern "c" fn time(tloc: ?*i64) i64;
extern "c" fn localtime_r(timer: *const i64, result: *CTm) ?*CTm;
extern "c" fn strftime(s: [*]u8, max: usize, format: [*:0]const u8, tm: *const CTm) usize;

pub export fn srslog_zig_format_trace_time(out: ?[*]u8, out_len: usize) callconv(.c) usize {
    const dst = out orelse return 0;
    if (out_len < 20) return 0;
    var t: i64 = time(null);
    var tm: CTm = undefined;
    if (localtime_r(&t, &tm) == null) return 0;
    return strftime(dst, out_len, "%FT%T", &tm);
}

pub export fn srslog_zig_duration_exceeds(elapsed_us: i64, threshold_us: i64) callconv(.c) c_int {
    return if (elapsed_us >= threshold_us) 1 else 0;
}

pub export fn srslog_zig_stream_write(file_handle: ?*anyopaque, data: ?[*]const u8, len: usize, flush: c_int) callconv(.c) c_int {
    if (len != 0) {
        const src = data orelse return 0;
        if (fwrite(src, 1, len, file_handle) != len) return 0;
    }
    if (flush != 0 and fflush(file_handle) != 0) return 0;
    return 1;
}

pub export fn srslog_zig_stream_flush(file_handle: ?*anyopaque) callconv(.c) c_int {
    return if (fflush(file_handle) == 0) 1 else 0;
}

fn containsSlice(haystack: []const u8, needle: []const u8) bool {
    return std.mem.indexOf(u8, haystack, needle) != null;
}

pub export fn srslog_zig_syslog_category(data: ?[*]const u8, len: usize) callconv(.c) c_int {
    const src = data orelse return 0;
    const text = src[0..len];
    if (containsSlice(text, "[E]")) return 0;
    if (containsSlice(text, "[W]")) return 1;
    if (containsSlice(text, "[I]")) return 2;
    if (containsSlice(text, "[D]")) return 3;
    return 0;
}

pub export fn srslog_zig_file_update_size(max_size: u64, current_size: ?*u64, write_size: u64) callconv(.c) c_int {
    const cur = current_size orelse return 0;
    cur.* +%= write_size;
    return if (max_size != 0 and cur.* >= max_size) 1 else 0;
}

pub export fn srslog_zig_convert_c_level(c_level: c_int) callconv(.c) c_int {
    return switch (c_level) {
        0...4 => c_level,
        else => -1,
    };
}

fn appendSpaces(cb: AppendFn, ctx: ?*anyopaque, count: usize) void {
    var i: usize = 0;
    while (i < count) : (i += 1) append(cb, ctx, " ");
}

pub export fn srslog_zig_format_text_ctx_begin(append_cb: AppendFn, ctx: ?*anyopaque, one_line: c_int, ctx_name: ?[*]const u8, len: usize) callconv(.c) void {
    if (one_line != 0) {
        append(append_cb, ctx, "[");
        return;
    }
    append(append_cb, ctx, "Context dump for \"");
    if (ctx_name) |p| append(append_cb, ctx, p[0..len]);
    append(append_cb, ctx, "\"\n");
}

pub export fn srslog_zig_format_text_ctx_end_prefix(append_cb: AppendFn, ctx: ?*anyopaque, one_line: c_int) callconv(.c) void {
    if (one_line != 0) append(append_cb, ctx, "]: ");
}

pub export fn srslog_zig_format_text_set_begin(append_cb: AppendFn, ctx: ?*anyopaque, one_line: c_int, level: c_uint, name: ?[*]const u8, len: usize) callconv(.c) void {
    if (one_line != 0) {
        append(append_cb, ctx, "[");
        return;
    }
    appendSpaces(append_cb, ctx, @as(usize, level) * 2);
    append(append_cb, ctx, "> Set: ");
    if (name) |p| append(append_cb, ctx, p[0..len]);
    append(append_cb, ctx, "\n");
}

pub export fn srslog_zig_format_text_set_end(append_cb: AppendFn, ctx: ?*anyopaque, one_line: c_int) callconv(.c) void {
    if (one_line != 0) append(append_cb, ctx, "]");
}

pub export fn srslog_zig_format_text_list_begin(append_cb: AppendFn, ctx: ?*anyopaque, one_line: c_int, level: c_uint, name: ?[*]const u8, len: usize) callconv(.c) void {
    if (one_line != 0) return;
    appendSpaces(append_cb, ctx, @as(usize, level) * 2);
    append(append_cb, ctx, "> List: ");
    if (name) |p| append(append_cb, ctx, p[0..len]);
    append(append_cb, ctx, "\n");
}

pub export fn srslog_zig_format_text_metric(
    append_cb: AppendFn,
    ctx: ?*anyopaque,
    one_line: c_int,
    level: c_uint,
    set_name: ?[*]const u8,
    set_name_len: usize,
    name: ?[*]const u8,
    name_len: usize,
    value: ?[*]const u8,
    value_len: usize,
    units: ?[*]const u8,
    units_len: usize,
    needs_comma: c_uint,
) callconv(.c) void {
    if (one_line != 0) {
        if (set_name) |p| append(append_cb, ctx, p[0..set_name_len]);
        append(append_cb, ctx, "_");
        if (name) |p| append(append_cb, ctx, p[0..name_len]);
        append(append_cb, ctx, ": ");
        if (value) |p| append(append_cb, ctx, p[0..value_len]);
        if (units_len != 0) {
            append(append_cb, ctx, " ");
            if (units) |p| append(append_cb, ctx, p[0..units_len]);
        }
        if (needs_comma != 0) append(append_cb, ctx, ", ");
        return;
    }
    appendSpaces(append_cb, ctx, @as(usize, level) * 2);
    if (name) |p| append(append_cb, ctx, p[0..name_len]);
    append(append_cb, ctx, ": ");
    if (value) |p| append(append_cb, ctx, p[0..value_len]);
    if (units_len != 0) {
        append(append_cb, ctx, " ");
        if (units) |p| append(append_cb, ctx, p[0..units_len]);
    }
    append(append_cb, ctx, "\n");
}

pub export fn srslog_zig_format_json_ctx_begin(append_cb: AppendFn, ctx: ?*anyopaque) callconv(.c) void {
    append(append_cb, ctx, "{\n");
}

pub export fn srslog_zig_format_json_ctx_end(append_cb: AppendFn, ctx: ?*anyopaque) callconv(.c) void {
    append(append_cb, ctx, "}\n");
}

pub export fn srslog_zig_format_json_set_begin(append_cb: AppendFn, ctx: ?*anyopaque, indent: c_uint, name: ?[*]const u8, len: usize) callconv(.c) void {
    appendSpaces(append_cb, ctx, indent);
    append(append_cb, ctx, "\"");
    if (name) |p| append(append_cb, ctx, p[0..len]);
    append(append_cb, ctx, "\": {\n");
}

pub export fn srslog_zig_format_json_list_open_object(append_cb: AppendFn, ctx: ?*anyopaque, indent: c_uint) callconv(.c) void {
    appendSpaces(append_cb, ctx, indent);
    append(append_cb, ctx, "{\n");
}

pub export fn srslog_zig_format_json_list_begin(append_cb: AppendFn, ctx: ?*anyopaque, indent: c_uint, name: ?[*]const u8, len: usize) callconv(.c) void {
    appendSpaces(append_cb, ctx, indent);
    append(append_cb, ctx, "\"");
    if (name) |p| append(append_cb, ctx, p[0..len]);
    append(append_cb, ctx, "\": [\n");
}

pub export fn srslog_zig_format_json_close_scope(append_cb: AppendFn, ctx: ?*anyopaque, indent: c_uint, comma: c_int) callconv(.c) void {
    appendSpaces(append_cb, ctx, indent);
    append(append_cb, ctx, "}");
    if (comma != 0) append(append_cb, ctx, ",");
    append(append_cb, ctx, "\n");
}

pub export fn srslog_zig_format_json_list_end(append_cb: AppendFn, ctx: ?*anyopaque, indent: c_uint, comma: c_int) callconv(.c) void {
    appendSpaces(append_cb, ctx, indent);
    append(append_cb, ctx, "]");
    if (comma != 0) append(append_cb, ctx, ",");
    append(append_cb, ctx, "\n");
}

pub export fn srslog_zig_format_json_metric(
    append_cb: AppendFn,
    ctx: ?*anyopaque,
    indent: c_uint,
    name: ?[*]const u8,
    name_len: usize,
    value: ?[*]const u8,
    value_len: usize,
    is_string: c_int,
    comma: c_int,
) callconv(.c) void {
    appendSpaces(append_cb, ctx, indent);
    append(append_cb, ctx, "\"");
    if (name) |p| append(append_cb, ctx, p[0..name_len]);
    append(append_cb, ctx, "\": ");
    if (is_string != 0) append(append_cb, ctx, "\"");
    if (value) |p| append(append_cb, ctx, p[0..value_len]);
    if (is_string != 0) append(append_cb, ctx, "\"");
    if (comma != 0) append(append_cb, ctx, ",");
    append(append_cb, ctx, "\n");
}

pub fn splitFilenameExtension(filename: []const u8) struct { base_len: usize, ext_offset: usize, has_ext: bool } {
    const dot = std.mem.lastIndexOfScalar(u8, filename, '.') orelse
        return .{ .base_len = filename.len, .ext_offset = filename.len, .has_ext = false };
    if (dot == 0 or dot == filename.len - 1) {
        return .{ .base_len = filename.len, .ext_offset = filename.len, .has_ext = false };
    }
    if (std.mem.lastIndexOfScalar(u8, filename, '/')) |sep| {
        if (sep >= dot - 1) {
            return .{ .base_len = filename.len, .ext_offset = filename.len, .has_ext = false };
        }
    }
    return .{ .base_len = dot, .ext_offset = dot, .has_ext = true };
}

pub export fn srslog_zig_split_filename_extension(
    filename: ?[*]const u8,
    len: usize,
    base_len: ?*usize,
    ext_offset: ?*usize,
) callconv(.c) c_int {
    const data = filename orelse return 0;
    const r = splitFilenameExtension(data[0..len]);
    if (base_len) |p| p.* = r.base_len;
    if (ext_offset) |p| p.* = r.ext_offset;
    return if (r.has_ext) 1 else 0;
}

pub export fn srslog_zig_build_filename_with_index(
    append_cb: AppendFn,
    ctx: ?*anyopaque,
    basename: ?[*]const u8,
    len: usize,
    index: usize,
) callconv(.c) void {
    const data = basename orelse return;
    const name = data[0..len];
    if (index == 0) {
        append(append_cb, ctx, name);
        return;
    }
    const r = splitFilenameExtension(name);
    append(append_cb, ctx, name[0..r.base_len]);
    append(append_cb, ctx, ".");
    appendFmt(append_cb, ctx, "{d}", .{index});
    if (r.has_ext) append(append_cb, ctx, name[r.ext_offset..]);
}
