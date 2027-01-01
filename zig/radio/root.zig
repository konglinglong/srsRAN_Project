// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");

pub const Channel = extern struct {
    center_frequency_hz: f64,
    lo_frequency_hz: f64,
    gain_db: f64,
    args: ?[*]const u8,
    args_len: u32,
};

pub const Stream = extern struct {
    channels: ?[*]const Channel,
    nof_channels: u32,
    args: ?[*]const u8,
    args_len: u32,
    is_tx: u32,
};

pub const Config = extern struct {
    clock_src: u32,
    sync_src: u32,
    tx_streams: ?[*]const Stream,
    nof_tx_streams: u32,
    rx_streams: ?[*]const Stream,
    nof_rx_streams: u32,
    sampling_rate_hz: f64,
    otw_format: u32,
    tx_mode: u32,
    power_ramping_us: f32,
    has_b2_args: u32,
};

pub const ValidationResult = extern struct {
    args: ?[*]const u8,
    args_len: u32,
};

pub export fn srsran_radio_zig_zmq_socket_type_valid(actual: i32, expected: i32) callconv(.c) u32 {
    return if (actual == expected) 1 else 0;
}

pub export fn srsran_radio_zig_zmq_tx_needs_align(sample_count: u64, timestamp: u64) callconv(.c) u32 {
    return if (sample_count < timestamp) 1 else 0;
}

pub export fn srsran_radio_zig_zmq_tx_late(sample_count: u64, timestamp: u64) callconv(.c) u32 {
    return if (sample_count > timestamp) 1 else 0;
}

pub export fn srsran_radio_zig_zmq_timestamp_add(base: u64, increment: u64) callconv(.c) u64 {
    return base +% increment;
}

fn isNormalF64(x: f64) bool {
    return std.math.isFinite(x) and x != 0 and @abs(x) >= 0x1p-1022;
}

fn getSlice(ptr: ?[*]const u8, len: u32) ?[]const u8 {
    if (len == 0) return "";
    const p = ptr orelse return null;
    return p[0..len];
}

fn isTcpHostFirst(c: u8) bool {
    return (c >= 'a' and c <= 'z') or (c >= 'A' and c <= 'Z') or (c >= '0' and c <= '9') or c == '_' or c == '-';
}

fn isTcpHostChar(c: u8) bool {
    return isTcpHostFirst(c) or c == '.';
}

fn isValidTcpSocket(args: []const u8) bool {
    const prefix = "tcp://";
    if (args.len < prefix.len) return false;
    if (!std.mem.eql(u8, args[0..prefix.len], prefix)) return false;
    const rest = args[prefix.len..];
    if (rest.len == 0) return false;
    const colon = std.mem.indexOfScalar(u8, rest, ':') orelse return false;
    const host = rest[0..colon];
    const port = rest[colon + 1 ..];
    for (port) |c| {
        if (c < '0' or c > '9') return false;
    }
    if (host.len == 0) return true;
    if (std.mem.eql(u8, host, "*")) return true;
    if (!isTcpHostFirst(host[0])) return false;
    for (host[1..]) |c| {
        if (!isTcpHostChar(c)) return false;
    }
    return true;
}

fn isUhdArgChar(c: u8) bool {
    return (c >= 'A' and c <= 'z') or (c >= '0' and c <= '9');
}

fn isValidUhdArgs(args: []const u8) bool {
    if (args.len == 0) return true;
    var i: usize = 0;
    while (i < args.len) {
        while (i < args.len and isUhdArgChar(args[i])) i += 1;
        if (i >= args.len or args[i] != '=') return false;
        i += 1;
        while (i < args.len and isUhdArgChar(args[i])) i += 1;
        while (i < args.len and args[i] == ',') i += 1;
    }
    return true;
}

fn validateZmqStream(stream: ?*const Stream, result: *ValidationResult) i32 {
    const s = stream orelse return 5;
    if (s.nof_channels == 0 or s.channels == null) return 5;
    var ci: u32 = 0;
    while (ci < s.nof_channels) : (ci += 1) {
        const ch = &s.channels.?[ci];
        if (!isNormalF64(ch.center_frequency_hz)) return 6;
        if (ch.lo_frequency_hz != 0.0) return 7;
        if (!std.math.isFinite(ch.gain_db)) return 8;
        const args = getSlice(ch.args, ch.args_len) orelse {
            result.* = .{ .args = ch.args, .args_len = ch.args_len };
            return 9;
        };
        if (!isValidTcpSocket(args)) {
            result.* = .{ .args = ch.args, .args_len = ch.args_len };
            return 9;
        }
    }
    const sargs = getSlice(s.args, s.args_len) orelse return 10;
    if (sargs.len != 0) return 10;
    return 0;
}

pub export fn srsran_radio_zig_validate_zmq(
    config: ?*const Config,
    result: ?*ValidationResult,
) callconv(.c) i32 {
    const out = result orelse return 99;
    out.* = .{ .args = null, .args_len = 0 };
    const cfg = config orelse return 99;
    if (cfg.clock_src != 0) return 1;
    if (cfg.sync_src != 0) return 2;
    if (cfg.nof_tx_streams != cfg.nof_rx_streams) return 3;
    if (cfg.nof_tx_streams == 0) return 4;
    if (cfg.tx_streams == null or cfg.rx_streams == null) return 3;

    var i: u32 = 0;
    while (i < cfg.nof_tx_streams) : (i += 1) {
        const rc = validateZmqStream(&cfg.tx_streams.?[i], out);
        if (rc != 0) return rc;
    }
    i = 0;
    while (i < cfg.nof_rx_streams) : (i += 1) {
        const rc = validateZmqStream(&cfg.rx_streams.?[i], out);
        if (rc != 0) return rc;
    }
    if (!isNormalF64(cfg.sampling_rate_hz)) return 11;
    if (cfg.sampling_rate_hz < 0.0) return 12;
    if (cfg.otw_format != 0) return 13;
    if (cfg.tx_mode != 0) return 14;
    if (cfg.power_ramping_us != 0.0) return 15;
    return 0;
}

fn validateUhdStream(stream: ?*const Stream, is_tx: bool, result: *ValidationResult) i32 {
    const s = stream orelse return 5;
    if (s.nof_channels == 0 or s.channels == null) return 5;
    var ci: u32 = 0;
    while (ci < s.nof_channels) : (ci += 1) {
        const ch = &s.channels.?[ci];
        if (!isNormalF64(ch.center_frequency_hz)) {
            return if (is_tx) 6 else 7;
        }
        if (!std.math.isFinite(ch.gain_db)) return 8;
        const args = getSlice(ch.args, ch.args_len) orelse {
            result.* = .{ .args = ch.args, .args_len = ch.args_len };
            return 9;
        };
        if (!isValidUhdArgs(args)) {
            result.* = .{ .args = ch.args, .args_len = ch.args_len };
            return 9;
        }
    }
    const sargs = getSlice(s.args, s.args_len) orelse {
        result.* = .{ .args = s.args, .args_len = s.args_len };
        return 9;
    };
    if (!isValidUhdArgs(sargs)) {
        result.* = .{ .args = s.args, .args_len = s.args_len };
        return 9;
    }
    return 0;
}

pub export fn srsran_radio_zig_validate_uhd(
    config: ?*const Config,
    result: ?*ValidationResult,
) callconv(.c) i32 {
    const out = result orelse return 99;
    out.* = .{ .args = null, .args_len = 0 };
    const cfg = config orelse return 99;
    if (cfg.clock_src > 3) return 1;
    if (cfg.sync_src > 3) return 2;
    if (cfg.nof_tx_streams != cfg.nof_rx_streams) return 3;
    if (cfg.nof_tx_streams == 0) return 4;
    if (cfg.tx_streams == null or cfg.rx_streams == null) return 3;

    var i: u32 = 0;
    while (i < cfg.nof_tx_streams) : (i += 1) {
        const rc = validateUhdStream(&cfg.tx_streams.?[i], true, out);
        if (rc != 0) return rc;
    }
    i = 0;
    while (i < cfg.nof_rx_streams) : (i += 1) {
        const rc = validateUhdStream(&cfg.rx_streams.?[i], false, out);
        if (rc != 0) return rc;
    }
    if (cfg.has_b2_args != 0) {
        i = 0;
        while (i < cfg.nof_tx_streams) : (i += 1) {
            if (cfg.tx_streams.?[i].nof_channels != cfg.rx_streams.?[i].nof_channels) return 10;
        }
    }
    if (!isNormalF64(cfg.sampling_rate_hz)) return 11;
    if (cfg.sampling_rate_hz < 0.0) return 12;
    if (cfg.otw_format > 3) return 13;
    if (cfg.power_ramping_us < 0.0) return 14;
    return 0;
}
