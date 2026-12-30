// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of PCAP header and exported-PDU metadata primitives (M4).

const std = @import("std");

fn writeU16Le(out: []u8, offset: usize, value: u16) void {
    std.mem.writeInt(u16, out[offset..][0..2], value, .little);
}

fn writeU32Le(out: []u8, offset: usize, value: u32) void {
    std.mem.writeInt(u32, out[offset..][0..4], value, .little);
}

pub fn dissectorNameSize(dissector_len: u16) u16 {
    if (dissector_len == 0) return 0;
    const rem: u16 = dissector_len % 4;
    if (rem == 0) return dissector_len;
    return dissector_len - rem + 4;
}

pub fn exportPduMetadataLength(dissector_len: u16) u16 {
    if (dissector_len == 0) return 0;
    return dissectorNameSize(dissector_len) + 8;
}

pub export fn srsran_pcap_zig_fill_file_header(out: ?[*]u8, out_len: usize, dlt: u32) callconv(.c) void {
    const ptr = out orelse return;
    if (out_len < 24) return;
    const buf = ptr[0..out_len];
    writeU32Le(buf, 0, 0xa1b2c3d4);
    writeU16Le(buf, 4, 2);
    writeU16Le(buf, 6, 4);
    writeU32Le(buf, 8, 0);
    writeU32Le(buf, 12, 0);
    writeU32Le(buf, 16, 0xffffffff);
    writeU32Le(buf, 20, dlt);
}

pub export fn srsran_pcap_zig_fill_packet_header(
    out: ?[*]u8,
    out_len: usize,
    ts_sec: u32,
    ts_usec: u32,
    orig_len: u32,
    export_pdu_metadata_len: u16,
) callconv(.c) void {
    const ptr = out orelse return;
    if (out_len < 16) return;
    const buf = ptr[0..out_len];
    const total_len = orig_len +% @as(u32, export_pdu_metadata_len);
    writeU32Le(buf, 0, ts_sec);
    writeU32Le(buf, 4, ts_usec);
    writeU32Le(buf, 8, total_len);
    writeU32Le(buf, 12, total_len);
}

pub export fn srsran_pcap_zig_dissector_name_size(dissector_len: u16) callconv(.c) u16 {
    return dissectorNameSize(dissector_len);
}

pub export fn srsran_pcap_zig_export_pdu_metadata_length(dissector_len: u16) callconv(.c) u16 {
    return exportPduMetadataLength(dissector_len);
}

pub const WriteFn = ?*const fn (?*anyopaque, [*]const u8, usize) callconv(.c) c_int;

fn writeAll(write_cb: WriteFn, ctx: ?*anyopaque, bytes: []const u8) bool {
    const f = write_cb orelse return false;
    if (bytes.len == 0) return true;
    return f(ctx, bytes.ptr, bytes.len) != 0;
}

pub export fn srsran_pcap_zig_write_exported_pdu_header(
    write_cb: WriteFn,
    ctx: ?*anyopaque,
    dissector: ?[*]const u8,
    dissector_len: usize,
) callconv(.c) c_int {
    if (dissector_len == 0) return 1;
    const name = dissector orelse return 0;
    const name_size = dissectorNameSize(@intCast(dissector_len));
    var hdr: [4]u8 = undefined;
    // Dissector name tag = 12 in network byte order.
    std.mem.writeInt(u16, hdr[0..2], 12, .big);
    std.mem.writeInt(u16, hdr[2..4], name_size, .big);
    if (!writeAll(write_cb, ctx, &hdr)) return 0;
    if (!writeAll(write_cb, ctx, name[0..dissector_len])) return 0;
    const rem = dissector_len % 4;
    if (rem != 0) {
        const padding = [4]u8{ 0, 0, 0, 0 };
        if (!writeAll(write_cb, ctx, padding[0 .. 4 - rem])) return 0;
    }
    const end_opt = [_]u8{ 0, 0, 0, 0 };
    if (!writeAll(write_cb, ctx, &end_opt)) return 0;
    return 1;
}

fn udpTotalLength(layer_len: u16, context_len: usize, payload_len: usize) ?u32 {
    const total = @as(usize, 8) + layer_len + context_len + payload_len;
    if (total >= 65535) return null;
    return @intCast(total);
}

pub export fn srsran_pcap_zig_udp_length(
    layer_len: u16,
    context_len: usize,
    payload_len: usize,
    out_length: ?*u32,
) callconv(.c) c_int {
    const out = out_length orelse return 0;
    const total = udpTotalLength(layer_len, context_len, payload_len) orelse return 0;
    out.* = total;
    return 1;
}

pub export fn srsran_pcap_zig_build_udp_header(
    out: ?[*]u8,
    out_len: usize,
    src_port: u16,
    dst_port: u16,
    layer_len: u16,
    context_len: usize,
    payload_len: usize,
) callconv(.c) c_int {
    const ptr = out orelse return 0;
    if (out_len < 8) return 0;
    const total = udpTotalLength(layer_len, context_len, payload_len) orelse return 0;
    const buf = ptr[0..out_len];
    std.mem.writeInt(u16, buf[0..2], src_port, .big);
    std.mem.writeInt(u16, buf[2..4], dst_port, .big);
    std.mem.writeInt(u16, buf[4..6], @intCast(total), .big);
    std.mem.writeInt(u16, buf[6..8], 0, .big);
    return 1;
}
