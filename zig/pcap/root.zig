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
