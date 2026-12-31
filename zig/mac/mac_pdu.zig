// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub const MacLcDefaultsZig = extern struct {
    priority: u32,
    lcg_id: u32,
    pbr: u32,
    bsd: u32,
    lc_sr_mask: u32,
    lc_sr_delay_applied: u32,
    sr_id: u32,
};

pub fn macLcDefaultsSet(
    out: *MacLcDefaultsZig,
    priority: u32,
    lcg_id: u32,
    pbr: u32,
    bsd: u32,
) void {
    out.* = .{
        .priority = priority,
        .lcg_id = lcg_id,
        .pbr = pbr,
        .bsd = bsd,
        .lc_sr_mask = 0,
        .lc_sr_delay_applied = 0,
        .sr_id = 0,
    };
}

pub export fn srsran_mac_zig_get_pbr_ceil(bitrate_bps: u64) callconv(.c) u32 {
    const given_bitrate_kbps: f32 = @floatFromInt(bitrate_bps / 8000);
    const pbr_kbps = [_]u32{ 0, 8, 16, 32, 64, 128, 256, 512, 1024, 2048, 4096, 8192, 16384, 32768, 65536 };
    for (pbr_kbps) |pbr| {
        if (given_bitrate_kbps <= @as(f32, @floatFromInt(pbr))) return pbr;
    }
    return 65537;
}

pub export fn srsran_mac_zig_make_default_srb_mac_lc_config(
    lcid: u32,
    out_opt: ?*MacLcDefaultsZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    macLcDefaultsSet(out, if (lcid == 2) 3 else 1, 0, 65537, 5);
    return 0;
}

pub export fn srsran_mac_zig_make_default_drb_mac_lc_config(
    out_opt: ?*MacLcDefaultsZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    macLcDefaultsSet(out, 5, 2, 0, 300);
    return 0;
}

pub export fn srsran_mac_zig_make_gbr_drb_mac_lc_config(
    gbr_ul_bps: u64,
    out_opt: ?*MacLcDefaultsZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    macLcDefaultsSet(out, 4, 1, srsran_mac_zig_get_pbr_ceil(gbr_ul_bps), 300);
    return 0;
}

pub export fn srsran_mac_zig_make_non_gbr_drb_mac_lc_config(
    out_opt: ?*MacLcDefaultsZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    macLcDefaultsSet(out, 5, 2, 8, 300);
    return 0;
}

pub const RarUlGrantZig = extern struct {
    rapid: u32,
    temp_crnti: u32,
    ta: u32,
    freq_resource_assignment: u32,
    time_resource_assignment: u32,
    mcs: u32,
    tpc: i32,
    csi_req: u32,
    freq_hop_flag: u32,
};

pub export fn srsran_mac_zig_encode_rar_pdu(
    grants_opt: ?[*]const RarUlGrantZig,
    nof_grants: u32,
    out_opt: ?[*]u8,
    out_len: u32,
) callconv(.c) c_int {
    if (nof_grants == 0) return 1;
    const grants = grants_opt orelse return 1;
    const out = out_opt orelse return 1;
    const required = nof_grants * 8;
    if (out_len < required) return 2;
    @memset(out[0..out_len], 0);

    var i: u32 = 0;
    while (i < nof_grants) : (i += 1) {
        const g = grants[i];
        const base = i * 8;
        const is_last = (i + 1 == nof_grants);
        out[base] = (if (is_last) @as(u8, 0) else @as(u8, 0x80)) |
            @as(u8, 0x40) | @as(u8, @intCast(g.rapid & 0x3f));
        out[base + 1] = @intCast((g.ta >> 5) & 0x7f);
        out[base + 2] = @intCast(((g.ta & 0x1f) << 3) |
            (if (g.freq_hop_flag != 0) @as(u32, 1) << 2 else @as(u32, 0)) |
            ((g.freq_resource_assignment >> 12) & 0x3));
        out[base + 3] = @intCast((g.freq_resource_assignment >> 4) & 0xff);
        out[base + 4] = @intCast(((g.freq_resource_assignment & 0xf) << 4) |
            (g.time_resource_assignment & 0xf));
        out[base + 5] = @intCast(((g.mcs & 0xf) << 4) |
            ((@as(u32, @bitCast(g.tpc)) & 0x7) << 1) |
            (if (g.csi_req != 0) @as(u32, 1) else @as(u32, 0)));
        out[base + 6] = @intCast((g.temp_crnti >> 8) & 0xff);
        out[base + 7] = @intCast(g.temp_crnti & 0xff);
    }
    return 0;
}

pub const MacUlSubpduParseZig = extern struct {
    lcid: u32,
    header_length: u32,
    payload_offset: u32,
    payload_length: u32,
    total_length: u32,
    f_bit: u32,
};

pub fn macUlSubpduIsValidLcid(lcid: u32) bool {
    return lcid <= 63 and (lcid < 33 or lcid > 51);
}

pub fn macUlSubpduIsCcch(lcid: u32) bool {
    return lcid == 0 or lcid == 52;
}

pub fn macUlSubpduIsSdu(lcid: u32) bool {
    return lcid >= 1 and lcid <= 32;
}

pub fn macUlSubpduIsVarLenCe(lcid: u32) bool {
    return lcid == 60 or lcid == 62;
}

pub fn macUlSubpduHasLengthField(lcid: u32) bool {
    if (macUlSubpduIsCcch(lcid)) return false;
    return macUlSubpduIsSdu(lcid) or macUlSubpduIsVarLenCe(lcid);
}

pub fn macUlSubpduCeSize(lcid: u32) u32 {
    return switch (lcid) {
        52 => 6,
        0 => 8,
        58 => 2,
        61, 59 => 1,
        57 => 2,
        62, 60 => 1,
        63 => 0,
        else => 0,
    };
}

pub export fn srsran_mac_zig_parse_ul_sch_subpdu(
    head0: u8,
    head1: u8,
    head2: u8,
    subpdu_len: u32,
    out_opt: ?*MacUlSubpduParseZig,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    out.* = std.mem.zeroes(MacUlSubpduParseZig);
    if (subpdu_len == 0) return 1;

    const f_bit = (head0 & 0x40) != 0;
    const lcid: u32 = head0 & 0x3f;
    out.lcid = lcid;
    out.f_bit = if (f_bit) 1 else 0;
    if (!macUlSubpduIsValidLcid(lcid)) return 2;

    var header_length: u32 = 1;
    var payload_len: u32 = 0;
    if (macUlSubpduHasLengthField(lcid)) {
        if (subpdu_len < (if (f_bit) @as(u32, 3) else @as(u32, 2))) {
            out.header_length = header_length;
            return 3;
        }
        var sdu_len: u32 = head1;
        header_length += 1;
        if (f_bit) {
            sdu_len = (sdu_len << 8) | head2;
            header_length += 1;
        }
        if (subpdu_len < header_length + sdu_len) {
            out.header_length = header_length;
            out.payload_length = sdu_len;
            return 4;
        }
        payload_len = sdu_len;
    } else if (lcid == 63) {
        payload_len = subpdu_len - 1;
    } else {
        const ce_size = macUlSubpduCeSize(lcid);
        if (subpdu_len < header_length + ce_size) {
            out.header_length = header_length;
            out.payload_length = ce_size;
            return 5;
        }
        payload_len = ce_size;
    }

    out.header_length = header_length;
    out.payload_offset = header_length;
    out.payload_length = payload_len;
    out.total_length = header_length + payload_len;
    return 0;
}

pub const MacDlSduEncoderPlan = extern struct {
    valid: u32,
    subheader_len: u32,
    max_sdu_size: u32,
    payload_offset: u32,
};

pub fn macDlSduSubheaderSize(payload: u32) u32 {
    if (payload == 0) return 0;
    if (payload >= 256) return 3;
    return 2;
}

pub fn macDlSduPayloadSize(mac_sdu_size: u32) u32 {
    if (mac_sdu_size <= 257) {
        if (mac_sdu_size < 2) return 0;
        return mac_sdu_size - 2;
    }
    return mac_sdu_size - 3;
}

pub fn macDlEncodeSubheader(
    pdu: []u8,
    offset_ptr: *u32,
    f_bit: bool,
    lcid: u32,
    header_len: u32,
    payload_len: u32,
) bool {
    var off = offset_ptr.*;
    if (off >= pdu.len) return false;
    const f: u8 = if (f_bit) 0x40 else 0x00;
    pdu[off] = f | @as(u8, @intCast(lcid & 0x3f));
    off += 1;
    if (header_len == 3) {
        if (off + 2 > pdu.len) return false;
        pdu[off] = @intCast((payload_len >> 8) & 0xff);
        pdu[off + 1] = @intCast(payload_len & 0xff);
        off += 2;
    } else if (header_len == 2) {
        if (off + 1 > pdu.len) return false;
        pdu[off] = @intCast(payload_len & 0xff);
        off += 1;
    } else if (header_len != 1) {
        return false;
    }
    offset_ptr.* = off;
    return true;
}

pub export fn srsran_mac_zig_dl_sch_sdu_subheader_size(payload: u32) callconv(.c) u32 {
    return macDlSduSubheaderSize(payload);
}

pub export fn srsran_mac_zig_dl_sch_get_sdu_encoder(
    capacity: u32,
    byte_offset: u32,
    lcid: u32,
    estimate: u32,
    out_max_sdu_size: ?*u32,
) callconv(.c) u32 {
    const out = out_max_sdu_size orelse return 0;
    out.* = 0;
    if (estimate == 0) return 0;
    if (byte_offset > capacity) return 0;
    const rem = capacity - byte_offset;
    const min_required: u32 = 2 + 1 + (if (lcid != 0) @as(u32, 2) else 0);
    if (rem < min_required) return 0;
    const required = estimate + macDlSduSubheaderSize(estimate);
    const space_estim = @min(rem, required);
    out.* = macDlSduPayloadSize(space_estim);
    return 1;
}

pub export fn srsran_mac_zig_dl_sch_encode_subheader(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    f_bit: u32,
    lcid: u32,
    header_len: u32,
    payload_len: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 1;
    const off = offset_ptr orelse return 1;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    if (!macDlEncodeSubheader(slice, off, f_bit != 0, lcid, header_len, payload_len)) return 1;
    return 0;
}

pub export fn srsran_mac_zig_dl_sch_encode_sdu(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    lcid: u32,
    subheader_len_ptr: ?*u32,
    max_sdu_size: u32,
    sdu_bytes_written: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 0;
    const offset = offset_ptr orelse return 0;
    const subhr_ptr = subheader_len_ptr orelse return 0;
    if (sdu_bytes_written == 0 or sdu_bytes_written > max_sdu_size) return 0;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var subhr = subhr_ptr.*;
    if (macDlSduSubheaderSize(sdu_bytes_written) != subhr) {
        if (subhr != 3) return 0;
        const new_start = offset.* + 2;
        if (new_start + 1 + sdu_bytes_written > capacity) return 0;
        const src = new_start + 1;
        std.mem.copyForwards(
            u8,
            slice[new_start .. new_start + sdu_bytes_written],
            slice[src .. src + sdu_bytes_written],
        );
        subhr = 2;
    }
    if (offset.* + subhr + sdu_bytes_written > capacity) return 0;
    var cur = offset.*;
    if (!macDlEncodeSubheader(slice, &cur, subhr > 2, lcid, subhr, sdu_bytes_written)) return 0;
    cur += sdu_bytes_written;
    offset.* = cur;
    subhr_ptr.* = subhr;
    return subhr + sdu_bytes_written;
}

pub export fn srsran_mac_zig_dl_sch_add_sdu(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    lcid: u32,
    sdu_ptr: ?[*]const u8,
    sdu_len: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 0;
    const offset = offset_ptr orelse return 0;
    const sdu = sdu_ptr orelse return 0;
    if (sdu_len == 0) return 0;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var max_sdu_size: u32 = 0;
    if (srsran_mac_zig_dl_sch_get_sdu_encoder(capacity, offset.*, lcid, sdu_len, &max_sdu_size) == 0) return 0;
    if (sdu_len > max_sdu_size) return 0;
    var subhr = macDlSduSubheaderSize(max_sdu_size);
    const payload_offset = offset.* + subhr;
    if (payload_offset + sdu_len > capacity) return 0;
    @memcpy(slice[payload_offset .. payload_offset + sdu_len], sdu[0..sdu_len]);
    return srsran_mac_zig_dl_sch_encode_sdu(
        pdu,
        capacity,
        offset,
        lcid,
        &subhr,
        max_sdu_size,
        sdu_len,
    );
}

pub export fn srsran_mac_zig_dl_sch_add_ue_con_res_id(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    payload_ptr: ?[*]const u8,
    payload_len: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 1;
    const offset = offset_ptr orelse return 1;
    const payload = payload_ptr orelse return 1;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var cur = offset.*;
    if (!macDlEncodeSubheader(slice, &cur, false, 62, 1, payload_len)) return 1;
    if (cur + payload_len > capacity) return 1;
    @memcpy(slice[cur .. cur + payload_len], payload[0..payload_len]);
    cur += payload_len;
    offset.* = cur;
    return 0;
}

pub export fn srsran_mac_zig_dl_sch_add_tag_cmd(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    tag_id: u32,
    ta_cmd: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 0;
    const offset = offset_ptr orelse return 0;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var cur = offset.*;
    if (!macDlEncodeSubheader(slice, &cur, false, 61, 1, 1)) return 0;
    if (cur >= capacity) return 0;
    slice[cur] = @intCast((tag_id & 0xc0) | (ta_cmd & 0x3f));
    cur += 1;
    offset.* = cur;
    return 1;
}

pub export fn srsran_mac_zig_dl_sch_add_padding(
    pdu_ptr: ?[*]u8,
    capacity: u32,
    offset_ptr: ?*u32,
    len: u32,
) callconv(.c) u32 {
    const pdu = pdu_ptr orelse return 0;
    const offset = offset_ptr orelse return 0;
    if (len == 0) return 0;
    const sdu_len = len - 1;
    const slice = pdu[0..@as(usize, @intCast(capacity))];
    var cur = offset.*;
    if (!macDlEncodeSubheader(slice, &cur, false, 63, 1, sdu_len)) return 0;
    if (cur + sdu_len > capacity) return 0;
    @memset(slice[cur .. cur + sdu_len], 0);
    cur += sdu_len;
    offset.* = cur;
    return 1;
}
