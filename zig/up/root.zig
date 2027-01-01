// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");

const invalid_sn: u32 = 0xffffffff;

fn snBitsValid(sn_bits: u32) bool {
    return sn_bits == 12 or sn_bits == 18;
}

pub export fn srsran_up_zig_gtpu_demux_read_teid_required(test_mode: c_int) callconv(.c) u32 {
    return if (test_mode == 0) 1 else 0;
}

pub export fn srsran_up_zig_gtpu_demux_effective_teid(
    test_mode: c_int,
    read_teid: u32,
    test_teid: u32,
) callconv(.c) u32 {
    return if (test_mode != 0) test_teid else read_teid;
}

pub export fn srsran_up_zig_gtpu_demux_drop_warning(queue_full: c_int, warn_on_drop: c_int) callconv(.c) u32 {
    return if (queue_full != 0 and warn_on_drop != 0) 1 else 0;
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
    out_sn: ?*u32,
) callconv(.c) u32 {
    if (out_sn == null) return 2;
    if (sn_bits == 12) {
        out_sn.?.* = (@as(u32, b0 & 0x0f) << 8) | @as(u32, b1);
        return 0;
    }
    if (sn_bits == 18) {
        out_sn.?.* = (@as(u32, b0 & 0x03) << 16) | (@as(u32, b1) << 8) | @as(u32, b2);
        return 0;
    }
    return 1;
}

/// Pack PDCP data PDU header into 2 or 3 bytes. Returns bytes written (2/3), or 0 invalid.
pub export fn srsran_up_zig_pdcp_pack_header(
    sn_bits: u32,
    is_srb: c_int,
    sn: u32,
    out_bytes: ?*[3]u8,
) callconv(.c) u32 {
    if (out_bytes == null) return 0;
    const dc: u8 = if (is_srb != 0) 0x00 else 0x80;
    if (sn_bits == 12) {
        out_bytes.?[0] = dc | @as(u8, @truncate((sn & 0x00000f00) >> 8));
        out_bytes.?[1] = @truncate(sn & 0x000000ff);
        return 2;
    }
    if (sn_bits == 18) {
        out_bytes.?[0] = dc | @as(u8, @truncate((sn & 0x00030000) >> 16));
        out_bytes.?[1] = @truncate((sn & 0x0000ff00) >> 8);
        out_bytes.?[2] = @truncate(sn & 0x000000ff);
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

// RLC AM status PDU helpers.
pub export fn srsran_up_zig_rlc_am_status_nack_size(
    sn_bits: u32,
    has_so: c_int,
    has_nack_range: c_int,
) callconv(.c) u32 {
    var size: u32 = if (sn_bits == 12) 2 else if (sn_bits == 18) 3 else return 0;
    if (has_so != 0) size += 4;
    if (has_nack_range != 0) size += 1;
    return size;
}

pub export fn srsran_up_zig_rlc_am_status_can_merge(
    left_nack_sn: u32,
    left_has_so: c_int,
    left_so_end: u32,
    left_has_range: c_int,
    left_range: u32,
    right_nack_sn: u32,
    right_has_so: c_int,
    right_so_start: u32,
    right_has_range: c_int,
    right_range: u32,
    mod_nr: u32,
) callconv(.c) u32 {
    if (mod_nr == 0) return 0;
    const next_sn = if (left_has_range != 0)
        (left_nack_sn +% left_range) % mod_nr
    else
        (left_nack_sn +% 1) % mod_nr;
    if (right_nack_sn != next_sn) return 0;
    if (left_has_so != 0 and left_so_end != 0xffff) return 0;
    if (right_has_so != 0 and right_so_start != 0) return 0;
    const left_eff: u32 = if (left_has_range != 0) left_range else 1;
    const right_eff: u32 = if (right_has_range != 0) right_range else 1;
    return if (left_eff + right_eff <= 255) 1 else 0;
}

// RLC UM TX segmentation decision: returns 1 ok, 0 cannot fit header.
pub export fn srsran_up_zig_rlc_um_tx_si_action(
    so: u32,
    sdu_len: u32,
    grant_len: u32,
    head_len_full: u32,
    head_len_first: u32,
    head_len_not_first: u32,
    out_si: ?*u32,
    out_head_len: ?*u32,
) callconv(.c) u32 {
    if (out_si == null or out_head_len == null) return 0;
    if (so == 0) {
        if (sdu_len <= grant_len -% head_len_full) {
            out_si.?.* = 0; // full_sdu
            out_head_len.?.* = head_len_full;
        } else {
            out_si.?.* = 1; // first_segment
            out_head_len.?.* = head_len_first;
            if (grant_len <= head_len_first) return 0;
        }
    } else {
        if (grant_len <= head_len_not_first) return 0;
        out_head_len.?.* = head_len_not_first;
        if (sdu_len -% so <= grant_len -% head_len_not_first) {
            out_si.?.* = 2; // last_segment
        } else {
            out_si.?.* = 3; // middle_segment
        }
    }
    return 1;
}

// RLC UM RX modulo base and window predicates.
pub export fn srsran_up_zig_rlc_um_rx_mod_base(x: u32, rx_next_highest: u32, window_size: u32, mod: u32) callconv(.c) u32 {
    if (mod == 0) return 0;
    return (x -% rx_next_highest -% window_size) % mod;
}

pub export fn srsran_up_zig_rlc_um_sn_in_reassembly_window(
    sn: u32,
    rx_next_highest: u32,
    window_size: u32,
    mod: u32,
) callconv(.c) u32 {
    const low = srsran_up_zig_rlc_um_rx_mod_base(rx_next_highest -% window_size, rx_next_highest, window_size, mod);
    const val = srsran_up_zig_rlc_um_rx_mod_base(sn, rx_next_highest, window_size, mod);
    const high = srsran_up_zig_rlc_um_rx_mod_base(rx_next_highest, rx_next_highest, window_size, mod);
    return if (low <= val and val < high) 1 else 0;
}

pub export fn srsran_up_zig_rlc_um_sn_invalid_for_rx_buffer(
    sn: u32,
    rx_next_highest: u32,
    rx_next_reassembly: u32,
    window_size: u32,
    mod: u32,
) callconv(.c) u32 {
    const low = srsran_up_zig_rlc_um_rx_mod_base(rx_next_highest -% window_size, rx_next_highest, window_size, mod);
    const val = srsran_up_zig_rlc_um_rx_mod_base(sn, rx_next_highest, window_size, mod);
    const high = srsran_up_zig_rlc_um_rx_mod_base(rx_next_reassembly, rx_next_highest, window_size, mod);
    return if (low <= val and val < high) 1 else 0;
}

// RLC AM TX modulo/window comparisons.
pub export fn srsran_up_zig_rlc_am_tx_mod_base(x: u32, tx_next_ack: u32, mod: u32) callconv(.c) u32 {
    if (mod == 0) return 0;
    return (x -% tx_next_ack) % mod;
}

pub export fn srsran_up_zig_rlc_am_inside_tx_window(
    sn: u32,
    tx_next_ack: u32,
    mod: u32,
    am_window_size: u32,
) callconv(.c) u32 {
    return if (srsran_up_zig_rlc_am_tx_mod_base(sn, tx_next_ack, mod) < am_window_size) 1 else 0;
}

pub export fn srsran_up_zig_rlc_am_valid_ack_sn(
    sn: u32,
    tx_next_ack: u32,
    mod: u32,
    am_window_size: u32,
) callconv(.c) u32 {
    const m = srsran_up_zig_rlc_am_tx_mod_base(sn, tx_next_ack, mod);
    return if (m > 0 and m <= am_window_size) 1 else 0;
}

pub export fn srsran_up_zig_rlc_am_is_tx_window_full(
    tx_window_full: c_int,
    tx_next: u32,
    max_window: u32,
    tx_next_ack: u32,
    mod: u32,
) callconv(.c) u32 {
    if (tx_window_full != 0) return 1;
    if (max_window != 0 and srsran_up_zig_rlc_am_tx_mod_base(tx_next, tx_next_ack, mod) > max_window) return 1;
    return 0;
}

// M7 SDAP mapping decisions.
pub export fn srsran_up_zig_sdap_add_mapping_action(qfi_mapped: c_int, drb_mapped: c_int) callconv(.c) u32 {
    if (qfi_mapped != 0) return 1;
    if (drb_mapped != 0) return 2;
    return 0;
}

pub export fn srsran_up_zig_sdap_handle_sdu_action(tx_mapping_exists: c_int) callconv(.c) u32 {
    return if (tx_mapping_exists != 0) 1 else 0;
}

// M7 GTP-U header/validation helpers.
pub const GtpuHeaderEncodeInfo = extern struct {
    version: u32,
    protocol_type: u32,
    ext_hdr: u32,
    seq_number_present: u32,
    n_pdu_present: u32,
    message_type: u32,
    length: u32,
    teid: u32,
    seq_number: u32,
    n_pdu: u32,
    next_ext_hdr_type: u32,
};

pub const GtpuHeaderInfo = extern struct {
    version: u32,
    protocol_type: u32,
    ext_hdr: u32,
    seq_number_present: u32,
    n_pdu_present: u32,
    message_type: u32,
    length: u32,
    teid: u32,
    seq_number: u32,
    n_pdu: u32,
    next_ext_hdr_type: u32,
};

pub export fn srsran_up_zig_gtpu_encode_header(
    info: ?*const GtpuHeaderEncodeInfo,
    out: ?[*]u8,
    out_cap: usize,
) callconv(.c) u32 {
    const i = info orelse return 0;
    const o = out orelse return 0;
    const has_optional = i.ext_hdr != 0 or i.seq_number_present != 0 or i.n_pdu_present != 0;
    const len: usize = if (has_optional) 12 else 8;
    if (out_cap < len) return 0;
    o[0] = @intCast(((i.version & 0x07) << 5) |
        ((i.protocol_type & 0x01) << 4) |
        ((i.ext_hdr & 0x01) << 2) |
        ((i.seq_number_present & 0x01) << 1) |
        (i.n_pdu_present & 0x01));
    o[1] = @intCast(i.message_type & 0xff);
    o[2] = @intCast((i.length >> 8) & 0xff);
    o[3] = @intCast(i.length & 0xff);
    o[4] = @intCast((i.teid >> 24) & 0xff);
    o[5] = @intCast((i.teid >> 16) & 0xff);
    o[6] = @intCast((i.teid >> 8) & 0xff);
    o[7] = @intCast(i.teid & 0xff);
    if (has_optional) {
        o[8] = @intCast((i.seq_number >> 8) & 0xff);
        o[9] = @intCast(i.seq_number & 0xff);
        o[10] = @intCast(i.n_pdu & 0xff);
        o[11] = @intCast(i.next_ext_hdr_type & 0xff);
    }
    return @intCast(len);
}

pub export fn srsran_up_zig_gtpu_decode_header(
    bytes: ?[*]const u8,
    len: usize,
    out: ?*GtpuHeaderInfo,
) callconv(.c) u32 {
    const o = out orelse return 0;
    o.* = .{
        .version = 0,
        .protocol_type = 0,
        .ext_hdr = 0,
        .seq_number_present = 0,
        .n_pdu_present = 0,
        .message_type = 0,
        .length = 0,
        .teid = 0,
        .seq_number = 0,
        .n_pdu = 0,
        .next_ext_hdr_type = 0,
    };
    const b = bytes orelse return 0;
    if (len < 8) return 0;
    const b0 = b[0];
    o.version = (b0 >> 5) & 0x07;
    o.protocol_type = (b0 >> 4) & 0x01;
    o.ext_hdr = (b0 >> 2) & 0x01;
    o.seq_number_present = (b0 >> 1) & 0x01;
    o.n_pdu_present = b0 & 0x01;
    o.message_type = b[1];
    o.length = (@as(u32, b[2]) << 8) | @as(u32, b[3]);
    o.teid = (@as(u32, b[4]) << 24) | (@as(u32, b[5]) << 16) | (@as(u32, b[6]) << 8) | @as(u32, b[7]);
    if (len >= 12 and (o.ext_hdr != 0 or o.seq_number_present != 0 or o.n_pdu_present != 0)) {
        o.seq_number = (@as(u32, b[8]) << 8) | @as(u32, b[9]);
        o.n_pdu = b[10];
        o.next_ext_hdr_type = b[11];
    }
    return 1;
}

pub export fn srsran_up_zig_gtpu_encode_ie_recovery(
    restart_counter: u8,
    out: ?[*]u8,
    out_cap: usize,
) callconv(.c) u32 {
    const o = out orelse return 0;
    if (out_cap < 2) return 0;
    o[0] = 14;
    o[1] = restart_counter;
    return 2;
}

pub export fn srsran_up_zig_gtpu_encode_ie_private_extension(
    extension_identifier: u16,
    value: ?[*]const u8,
    value_len: usize,
    out: ?[*]u8,
    out_cap: usize,
) callconv(.c) u32 {
    const o = out orelse return 0;
    const total: usize = 1 + 2 + 2 + value_len;
    if (total > out_cap or total > 0xffff or total > std.math.maxInt(u32)) return 0;
    if (value_len > 0 and value == null) return 0;
    o[0] = 255;
    const length: u32 = @intCast(value_len + 2);
    o[1] = @intCast((length >> 8) & 0xff);
    o[2] = @intCast(length & 0xff);
    o[3] = @intCast((extension_identifier >> 8) & 0xff);
    o[4] = @intCast(extension_identifier & 0xff);
    if (value) |v| {
        @memcpy(o[5 .. 5 + value_len], v[0..value_len]);
    }
    return @intCast(total);
}

pub export fn srsran_up_zig_gtpu_read_teid(
    bytes: ?[*]const u8,
    len: usize,
    out_teid: ?*u32,
) callconv(.c) u32 {
    const o = out_teid orelse return 0;
    const b = bytes orelse return 0;
    if (len < 8) return 0;
    o.* = (@as(u32, b[4]) << 24) | (@as(u32, b[5]) << 16) | (@as(u32, b[6]) << 8) | @as(u32, b[7]);
    return 1;
}

pub const GtpuErrorIndication = extern struct {
    code: u32,
    bad_ie_type: u32,
    teid_i: u32,
    peer_addr_len: u32,
    peer_addr: [16]u8,
};

pub export fn srsran_up_zig_gtpu_decode_error_indication(
    bytes: ?[*]const u8,
    len: usize,
    out: ?*GtpuErrorIndication,
) callconv(.c) u32 {
    const o = out orelse return 5;
    o.* = .{
        .code = 0,
        .bad_ie_type = 0,
        .teid_i = 0,
        .peer_addr_len = 0,
        .peer_addr = [_]u8{ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    };
    const b = bytes orelse return 5;
    if (len == 0) {
        o.code = 1;
        return 1;
    }
    if (b[0] != 16) {
        o.bad_ie_type = b[0];
        o.code = 1;
        return 1;
    }
    if (len < 5) {
        o.code = 2;
        return 2;
    }
    o.teid_i = (@as(u32, b[1]) << 24) | (@as(u32, b[2]) << 16) | (@as(u32, b[3]) << 8) | @as(u32, b[4]);
    if (len < 6) {
        o.code = 1;
        return 1;
    }
    if (b[5] != 133) {
        o.bad_ie_type = b[5];
        o.code = 1;
        return 1;
    }
    if (len < 8) {
        o.code = 3;
        return 3;
    }
    const peer_len: u32 = (@as(u32, b[6]) << 8) | @as(u32, b[7]);
    if (peer_len != 4 and peer_len != 16) {
        o.peer_addr_len = peer_len;
        o.code = 4;
        return 4;
    }
    o.peer_addr_len = peer_len;
    if (len < 8 + peer_len) {
        o.code = 5;
        return 5;
    }
    @memcpy(o.peer_addr[0..peer_len], b[8 .. 8 + peer_len]);
    return 0;
}

pub export fn srsran_up_zig_gtpu_flags_valid(version: u32, protocol_type: u32, n_pdu: c_int) callconv(.c) u32 {
    return if (version == 1 and protocol_type == 1 and n_pdu == 0) 1 else 0;
}

pub export fn srsran_up_zig_gtpu_msg_type_valid(msg_type: u32) callconv(.c) u32 {
    return switch (msg_type) {
        255, 1, 2, 26, 254 => 1, // data, echo req/resp, error ind, end marker
        else => 0,
    };
}

pub export fn srsran_up_zig_gtpu_get_length(
    sdu_len: u32,
    has_optional_hdr: c_int,
    ext_count: u32,
    ext_container_bytes: u32,
) callconv(.c) u32 {
    var len = sdu_len;
    if (has_optional_hdr != 0) len += 4;
    len += ext_count * 2 + ext_container_bytes;
    return len;
}

pub export fn srsran_up_zig_gtpu_ext_comprehension_check(ext_type: u32) callconv(.c) u32 {
    return switch (ext_type) {
        0, 0x84, 0x85, 0xc0 => 1,
        0x01, 0x02, 0xc1, 0xc2, 0xc3 => 0,
        else => blk: {
            const comp: u32 = ext_type >> 6;
            break :blk if (comp != 1 and comp != 2) 1 else 0;
        },
    };
}

// M7 NR-U helpers.
pub export fn srsran_up_zig_nru_get_pdu_type(first_byte: u8) callconv(.c) u32 {
    return @as(u32, first_byte >> 4);
}

pub export fn srsran_up_zig_nru_pdu_length_valid(pdu_len: usize) callconv(.c) u32 {
    if (pdu_len == 0) return 0;
    return if ((pdu_len + 2) % 4 == 0) 1 else 0;
}

pub export fn srsran_up_zig_nru_pdu_type_matches(actual_type: u32, expected_type: u32) callconv(.c) u32 {
    return if (actual_type == expected_type) 1 else 0;
}

// M7 PSUP helpers.
pub const PsupDlInfo = extern struct {
    pdu_type: u32,
    rqi: u32,
    qos_flow_id: u32,
    has_ppi: u32,
    ppi: u32,
    spare_first: u32,
    spare_third: u32,
    has_timestamp: u32,
    timestamp: u64,
    has_qfi_sn: u32,
    qfi_sn: u32,
};

pub export fn srsran_up_zig_psup_encode_dl_header(
    info: ?*const PsupDlInfo,
    out: ?[*]u8,
    out_cap: usize,
) callconv(.c) u32 {
    const i = info orelse return 0;
    const o = out orelse return 0;
    var needed: usize = 2;
    if (i.has_ppi != 0) needed += 1;
    if (i.has_timestamp != 0) needed += 8;
    if (i.has_qfi_sn != 0) needed += 3;
    while ((needed + 2) % 4 != 0) needed += 1;
    if (needed > out_cap) return 0;

    var len: usize = 2;
    o[0] = @intCast(((i.pdu_type & 0x0f) << 4) |
        (if (i.has_timestamp != 0) @as(u32, 0x08) else 0) |
        (if (i.has_qfi_sn != 0) @as(u32, 0x04) else 0));
    o[1] = @intCast((if (i.has_ppi != 0) @as(u32, 0x80) else 0) |
        (if (i.rqi != 0) @as(u32, 0x40) else 0) |
        (i.qos_flow_id & 0x3f));
    if (i.has_ppi != 0) {
        o[len] = @intCast((i.ppi & 0x07) << 5);
        len += 1;
    }
    if (i.has_timestamp != 0) {
        var k: usize = 0;
        while (k < 8) : (k += 1) {
            const shift: u6 = @intCast((7 - k) * 8);
            o[len + k] = @intCast((i.timestamp >> shift) & 0xff);
        }
        len += 8;
    }
    if (i.has_qfi_sn != 0) {
        const sn: u32 = i.qfi_sn & 0xffffff;
        o[len] = @intCast((sn >> 16) & 0xff);
        o[len + 1] = @intCast((sn >> 8) & 0xff);
        o[len + 2] = @intCast(sn & 0xff);
        len += 3;
    }
    while (len < needed) : (len += 1) o[len] = 0;
    return @intCast(needed);
}

pub export fn srsran_up_zig_psup_decode_dl_header(
    bytes: ?[*]const u8,
    len: usize,
    expected_pdu_type: u32,
    out: ?*PsupDlInfo,
) callconv(.c) u32 {
    const o = out orelse return 2;
    o.* = .{
        .pdu_type = 0,
        .rqi = 0,
        .qos_flow_id = 0,
        .has_ppi = 0,
        .ppi = 0,
        .spare_first = 0,
        .spare_third = 0,
        .has_timestamp = 0,
        .timestamp = 0,
        .has_qfi_sn = 0,
        .qfi_sn = 0,
    };
    const b = bytes orelse return 2;
    if (len == 0) return 2;

    const b0 = b[0];
    o.pdu_type = b0 >> 4;
    if (o.pdu_type != expected_pdu_type) return 1;
    if (len < 2) return 2;

    const b1 = b[1];
    o.has_timestamp = (b0 >> 3) & 1;
    o.has_qfi_sn = (b0 >> 2) & 1;
    o.spare_first = b0 & 0x03;
    o.has_ppi = (b1 >> 7) & 1;
    o.rqi = (b1 >> 6) & 1;
    o.qos_flow_id = b1 & 0x3f;

    var pos: usize = 2;
    if (o.has_ppi != 0) {
        if (pos >= len) return 2;
        o.ppi = b[pos] >> 5;
        o.spare_third = b[pos] & 0x1f;
        pos += 1;
    }
    if (o.has_timestamp != 0) {
        if (len - pos < 8) return 2;
        var value: u64 = 0;
        var k: usize = 0;
        while (k < 8) : (k += 1) {
            value = (value << 8) | @as(u64, b[pos + k]);
        }
        o.timestamp = value;
        pos += 8;
    }
    if (o.has_qfi_sn != 0) {
        if (len - pos < 3) return 2;
        const value: u32 = (@as(u32, b[pos]) << 16) | (@as(u32, b[pos + 1]) << 8) | @as(u32, b[pos + 2]);
        o.qfi_sn = value;
        pos += 3;
    }
    return 0;
}

pub export fn srsran_up_zig_psup_pdu_type_matches(actual_type: u32, expected_type: u32) callconv(.c) u32 {
    return if (actual_type == expected_type) 1 else 0;
}

pub export fn srsran_up_zig_psup_padding_bytes(payload_len: u32) callconv(.c) u32 {
    return (4 - ((payload_len + 2) % 4)) % 4;
}

// M7 F1-U helpers.
pub export fn srsran_up_zig_f1u_discard_block_action(
    last_pdcp_sn_start: u32,
    last_block_size: u32,
    pdcp_sn: u32,
) callconv(.c) u32 {
    return if (last_pdcp_sn_start +% last_block_size == pdcp_sn) 1 else 0;
}

pub export fn srsran_up_zig_f1u_status_changed(current: u32, last_notified: u32) callconv(.c) u32 {
    return if (current != last_notified) 1 else 0;
}

pub export fn srsran_up_zig_f1u_send_dd_status_action(fresh_values: c_int, force: c_int) callconv(.c) u32 {
    return if (fresh_values != 0 or force != 0) 1 else 0;
}

// M7 gateway helpers.
pub export fn srsran_up_zig_gateway_udp_pdu_too_long(pdu_len: u32, max_len: u32) callconv(.c) u32 {
    return if (pdu_len > max_len) 1 else 0;
}

pub export fn srsran_up_zig_gateway_udp_segment_limit_reached(segment_index: u32, max_segments: u32) callconv(.c) u32 {
    return if (segment_index >= max_segments) 1 else 0;
}

pub export fn srsran_up_zig_gateway_udp_burst_limit_exceeded(msg_index: u32) callconv(.c) u32 {
    return if (msg_index > 256) 1 else 0;
}

pub export fn srsran_up_zig_gateway_sctp_notif_size_ok(payload_size: u32, required_size: u32) callconv(.c) u32 {
    return if (payload_size >= required_size) 1 else 0;
}

// M7 CU-UP integration helpers.
pub export fn srsran_up_zig_cu_up_security_update_action(has_security_info: c_int) callconv(.c) u32 {
    return if (has_security_info != 0) 1 else 0;
}

pub export fn srsran_up_zig_cu_up_no_ng_ran_action(has_ng_ran: c_int) callconv(.c) u32 {
    return if (has_ng_ran == 0) 1 else 0;
}

pub export fn srsran_up_zig_cu_up_response_success_update(accumulated: c_int, session_success: c_int) callconv(.c) u32 {
    return if (accumulated != 0 and session_success != 0) 1 else 0;
}

pub export fn srsran_up_zig_cu_up_conn_loss_break_action(reconnected: c_int, stop_command: c_int) callconv(.c) u32 {
    return if (reconnected != 0 or stop_command != 0) 1 else 0;
}

pub export fn srsran_up_zig_cu_up_setup_result_action(success: c_int) callconv(.c) u32 {
    return if (success != 0) 1 else 0;
}

// M7 NR-U discard/lost-range limits and padding.
pub export fn srsran_up_zig_nru_nof_discard_blocks_valid(nof_blocks: u32, max_blocks: u32) callconv(.c) u32 {
    return if (nof_blocks <= max_blocks) 1 else 0;
}

pub export fn srsran_up_zig_nru_nof_lost_sn_ranges_valid(nof_ranges: u32, max_ranges: u32) callconv(.c) u32 {
    return if (nof_ranges <= max_ranges) 1 else 0;
}

pub export fn srsran_up_zig_nru_padding_bytes(payload_len: u32) callconv(.c) u32 {
    return (4 - ((payload_len + 2) % 4)) % 4;
}

// M7 ROHC profile bitmap helpers.
pub export fn srsran_up_zig_rohc_profile_bitmap_valid(bitmap: u32) callconv(.c) u32 {
    return if (bitmap <= 0x1ff) 1 else 0;
}

pub export fn srsran_up_zig_rohc_profile_is_enabled(bitmap: u32, profile_index: u32) callconv(.c) u32 {
    if (profile_index >= 16) return 0;
    return if ((bitmap & (@as(u32, 1) << @intCast(profile_index))) != 0) 1 else 0;
}

pub export fn srsran_up_zig_rohc_profile_set(bitmap: u32, profile_index: u32, enable: c_int) callconv(.c) u32 {
    if (profile_index >= 16) return bitmap;
    const bit = @as(u32, 1) << @intCast(profile_index);
    return if (enable != 0) bitmap | bit else bitmap & ~bit;
}

pub const srsran_up_zig_pdcp_factory_nof_crypto_workers = @import("p4.zig").srsran_up_zig_pdcp_factory_nof_crypto_workers;
pub const srsran_up_zig_pdcp_metrics_should_report = @import("p4.zig").srsran_up_zig_pdcp_metrics_should_report;
pub const srsran_up_zig_pdcp_pdu_dc_mask = @import("p4.zig").srsran_up_zig_pdcp_pdu_dc_mask;
pub const srsran_up_zig_rlc_mode_class = @import("p4.zig").srsran_up_zig_rlc_mode_class;
pub const srsran_up_zig_rlc_metrics_should_report = @import("p4.zig").srsran_up_zig_rlc_metrics_should_report;
pub const srsran_up_zig_rlc_tm_rx_sdu_length = @import("p4.zig").srsran_up_zig_rlc_tm_rx_sdu_length;
pub const srsran_up_zig_rlc_tm_tx_sdu_fits = @import("p4.zig").srsran_up_zig_rlc_tm_tx_sdu_fits;
pub const srsran_up_zig_rlc_tm_tx_sdu_empty = @import("p4.zig").srsran_up_zig_rlc_tm_tx_sdu_empty;
pub const srsran_up_zig_rlc_am_pdu_empty = @import("p4.zig").srsran_up_zig_rlc_am_pdu_empty;
pub const srsran_up_zig_rlc_am_has_payload = @import("p4.zig").srsran_up_zig_rlc_am_has_payload;
pub const srsran_up_zig_rlc_am_poll_requested = @import("p4.zig").srsran_up_zig_rlc_am_poll_requested;
pub const srsran_up_zig_rlc_am_status_needed = @import("p4.zig").srsran_up_zig_rlc_am_status_needed;

comptime {
    _ = @import("p4.zig");
}
