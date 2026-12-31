// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");

const invalid_sn: u32 = 0xffffffff;

fn snBitsValid(sn_bits: u32) bool {
    return sn_bits == 12 or sn_bits == 18;
}

pub export fn srsran_up_zig_pdcp_sn_size_valid(sn_bits: u32) callconv(.c) u32 {
    return if (snBitsValid(sn_bits)) 1 else 0;
}

pub export fn srsran_up_zig_pdcp_sn_cardinality(sn_bits: u32) callconv(.c) u32 {
    if (!snBitsValid(sn_bits)) return invalid_sn;
    return @as(u32, 1) << @intCast(sn_bits);
}

pub export fn srsran_up_zig_pdcp_window_size(sn_bits: u32) callconv(.c) u32 {
    if (!snBitsValid(sn_bits)) return invalid_sn;
    return @as(u32, 1) << @intCast(sn_bits - 1);
}

pub export fn srsran_up_zig_pdcp_data_header_size(sn_bits: u32) callconv(.c) u32 {
    return if (sn_bits == 12) 2 else if (sn_bits == 18) 3 else invalid_sn;
}

pub export fn srsran_up_zig_pdcp_data_trailer_size(is_srb: c_int, integrity_enabled: c_int) callconv(.c) u32 {
    return if (is_srb != 0 or integrity_enabled != 0) 4 else 0;
}

pub export fn srsran_up_zig_pdcp_compute_sn(count: u32, sn_bits: u32) callconv(.c) u32 {
    if (!snBitsValid(sn_bits)) return invalid_sn;
    return count & (@as(u32, 0xffffffff) >> @intCast(32 - sn_bits));
}

pub export fn srsran_up_zig_pdcp_compute_hfn(count: u32, sn_bits: u32) callconv(.c) u32 {
    if (!snBitsValid(sn_bits)) return invalid_sn;
    return count >> @intCast(sn_bits);
}

pub export fn srsran_up_zig_pdcp_compute_count(hfn: u32, sn: u32, sn_bits: u32) callconv(.c) u32 {
    if (!snBitsValid(sn_bits)) return invalid_sn;
    return (hfn << @intCast(sn_bits)) | (sn & (@as(u32, 0xffffffff) >> @intCast(32 - sn_bits)));
}

pub export fn srsran_up_zig_pdcp_rx_count(rx_deliv: u32, sn: u32, sn_bits: u32) callconv(.c) u32 {
    if (!snBitsValid(sn_bits)) return invalid_sn;
    const window = srsran_up_zig_pdcp_window_size(sn_bits);
    const sn_deliv = srsran_up_zig_pdcp_compute_sn(rx_deliv, sn_bits);
    const hfn_deliv = srsran_up_zig_pdcp_compute_hfn(rx_deliv, sn_bits);

    var rcvd_hfn = hfn_deliv;
    if (@as(i64, @intCast(sn)) < @as(i64, @intCast(sn_deliv)) - @as(i64, @intCast(window))) {
        rcvd_hfn = hfn_deliv +% 1;
    } else if (sn >= sn_deliv +% window) {
        rcvd_hfn = hfn_deliv -% 1;
    }
    return srsran_up_zig_pdcp_compute_count(rcvd_hfn, sn, sn_bits);
}

pub export fn srsran_up_zig_pdcp_notification_count(
    notification_sn: u32,
    tx_lower: u32,
    sn_bits: u32,
) callconv(.c) u32 {
    return srsran_up_zig_pdcp_rx_count(tx_lower, notification_sn, sn_bits);
}

pub export fn srsran_up_zig_pdcp_tx_window_pdu_bytes(
    sdu_bytes: u32,
    nof_sdus: u32,
    sn_bits: u32,
    is_srb: c_int,
    integrity_enabled: c_int,
) callconv(.c) u32 {
    const hdr_size = srsran_up_zig_pdcp_data_header_size(sn_bits);
    if (hdr_size == invalid_sn) return invalid_sn;
    const trailer = srsran_up_zig_pdcp_data_trailer_size(is_srb, integrity_enabled);
    return sdu_bytes + nof_sdus * (hdr_size + trailer);
}

/// Unpack PDCP data PDU sequence number from first 2/3 header bytes.
/// Returns 0 on success, 1 for invalid SN size.
pub export fn srsran_up_zig_pdcp_unpack_sn(
    sn_bits: u32,
    b0: u8,
    b1: u8,
    b2: u8,
    out_sn: *u32,
) callconv(.c) u32 {
    if (sn_bits == 12) {
        out_sn.* = (@as(u32, b0 & 0x0f) << 8) | @as(u32, b1);
        return 0;
    }
    if (sn_bits == 18) {
        out_sn.* = (@as(u32, b0 & 0x03) << 16) | (@as(u32, b1) << 8) | @as(u32, b2);
        return 0;
    }
    return 1;
}

/// Pack PDCP data PDU header into 2 or 3 bytes. Returns bytes written (2/3), or 0 invalid.
pub export fn srsran_up_zig_pdcp_pack_header(
    sn_bits: u32,
    is_srb: c_int,
    sn: u32,
    out_bytes: *[3]u8,
) callconv(.c) u32 {
    const dc: u8 = if (is_srb != 0) 0x00 else 0x80;
    if (sn_bits == 12) {
        out_bytes[0] = dc | @as(u8, @truncate((sn & 0x00000f00) >> 8));
        out_bytes[1] = @truncate(sn & 0x000000ff);
        return 2;
    }
    if (sn_bits == 18) {
        out_bytes[0] = dc | @as(u8, @truncate((sn & 0x00030000) >> 16));
        out_bytes[1] = @truncate((sn & 0x0000ff00) >> 8);
        out_bytes[2] = @truncate(sn & 0x000000ff);
        return 3;
    }
    return 0;
}

pub export fn srsran_up_zig_pdcp_dc_field(first_byte: u8) callconv(.c) u32 {
    return (@as(u32, first_byte) >> 7) & 1;
}

pub export fn srsran_up_zig_pdcp_control_cpt(first_byte: u8) callconv(.c) u32 {
    return (@as(u32, first_byte) >> 4) & 7;
}

/// PDCP discard timer validation from TS 38.331 values. Returns 1 if valid.
pub export fn srsran_up_zig_pdcp_discard_timer_valid(value: i32) callconv(.c) u32 {
    return switch (value) {
        10, 20, 30, 40, 50, 60, 75, 100, 150, 200, 250, 300, 500, 750, 1500, -1 => 1,
        else => 0,
    };
}
