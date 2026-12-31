// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub fn putBits(out: [*]u8, pos: *usize, value: u32, width: u32) void {
    var j: u32 = 0;
    while (j < width) : (j += 1) {
        const bit: u8 = @intCast((value >> @as(u5, @intCast(width - 1 - j))) & 1);
        const abs_pos = pos.* + j;
        const byte_idx = abs_pos / 8;
        const bit_idx: u3 = @intCast(7 - (abs_pos % 8));
        if (bit != 0) {
            out[byte_idx] |= @as(u8, 1) << bit_idx;
        } else {
            out[byte_idx] &= ~(@as(u8, 1) << bit_idx);
        }
    }
    pos.* += width;
}

pub fn clearOut(out: [*]u8) void {
    for (0..32) |i| out[i] = 0;
}

pub export fn srsran_ran_zig_log2_ceil(value: c_uint) callconv(.c) c_uint {
    if (value <= 1) return 0;
    var x: u32 = value - 1;
    var bits: u32 = 0;
    while (x != 0) : (x >>= 1) bits += 1;
    return bits;
}

pub export fn srsran_ran_zig_dci_rar_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    frequency_hopping_flag: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    modulation_coding_scheme: c_uint,
    tpc: c_uint,
    csi_request: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, frequency_hopping_flag, 1);
    putBits(o, &pos, frequency_resource, 14);
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, modulation_coding_scheme, 4);
    putBits(o, &pos, tpc, 3);
    putBits(o, &pos, csi_request, 1);
    if (out_bits) |p| p.* = pos;
}

pub fn dciFreqBits(N_rb: u32) u32 {
    return srsran_ran_zig_log2_ceil((N_rb * (N_rb + 1)) / 2);
}

pub export fn srsran_ran_zig_dci_1_0_si_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    N_rb_dl_bwp: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    redundancy_version: c_uint,
    system_information_indicator: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, frequency_resource, dciFreqBits(N_rb_dl_bwp));
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, system_information_indicator, 1);
    putBits(o, &pos, 0, 15);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_1_0_ra_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    N_rb_dl_bwp: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    tb_scaling: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, frequency_resource, dciFreqBits(N_rb_dl_bwp));
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, tb_scaling, 2);
    putBits(o, &pos, 0, 16);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_1_0_tc_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    N_rb_dl_bwp: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    new_data_indicator: c_uint,
    redundancy_version: c_uint,
    harq_process_number: c_uint,
    tpc_command: c_uint,
    pucch_resource_indicator: c_uint,
    pdsch_harq_fb_timing_indicator: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, 1, 1);
    putBits(o, &pos, frequency_resource, dciFreqBits(N_rb_dl_bwp));
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, new_data_indicator, 1);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, harq_process_number, 4);
    putBits(o, &pos, 0, 2);
    putBits(o, &pos, tpc_command, 2);
    putBits(o, &pos, pucch_resource_indicator, 3);
    putBits(o, &pos, pdsch_harq_fb_timing_indicator, 3);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_1_0_c_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    frequency_resource_bits: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    new_data_indicator: c_uint,
    redundancy_version: c_uint,
    harq_process_number: c_uint,
    dl_assignment_index: c_uint,
    tpc_command: c_uint,
    pucch_resource_indicator: c_uint,
    pdsch_harq_fb_timing_indicator: c_uint,
    padding_bits: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, 1, 1);
    putBits(o, &pos, frequency_resource, frequency_resource_bits);
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, new_data_indicator, 1);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, harq_process_number, 4);
    putBits(o, &pos, dl_assignment_index, 2);
    putBits(o, &pos, tpc_command, 2);
    putBits(o, &pos, pucch_resource_indicator, 3);
    putBits(o, &pos, pdsch_harq_fb_timing_indicator, 3);
    putBits(o, &pos, 0, padding_bits);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_1_0_p_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    N_rb_dl_bwp: c_uint,
    short_messages_indicator: c_uint,
    short_messages: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    interleaved_vrb_prb_mapping: c_uint,
    modulation_coding_scheme: c_uint,
    tb_scaling: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    const fi = short_messages_indicator;
    putBits(o, &pos, fi, 2);
    if (fi == 1) {
        putBits(o, &pos, 0, 8);
    } else {
        putBits(o, &pos, short_messages, 8);
    }
    if (fi == 2) {
        putBits(o, &pos, 0, dciFreqBits(N_rb_dl_bwp) + 12);
    } else {
        putBits(o, &pos, frequency_resource, dciFreqBits(N_rb_dl_bwp));
        putBits(o, &pos, time_resource, 4);
        putBits(o, &pos, interleaved_vrb_prb_mapping, 1);
        putBits(o, &pos, modulation_coding_scheme, 5);
        putBits(o, &pos, tb_scaling, 2);
    }
    putBits(o, &pos, 0, 6);
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_0_0_c_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    frequency_resource_bits: c_uint,
    N_ul_hop: c_uint,
    hopping_offset: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    frequency_hopping_flag: c_uint,
    modulation_coding_scheme: c_uint,
    new_data_indicator: c_uint,
    redundancy_version: c_uint,
    harq_process_number: c_uint,
    tpc_command: c_uint,
    has_ul_sul: c_int,
    ul_sul_indicator: c_uint,
    padding_incl_ul_sul: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    var freq_bits = frequency_resource_bits;
    putBits(o, &pos, 0, 1);
    if (frequency_hopping_flag != 0) {
        putBits(o, &pos, hopping_offset, N_ul_hop);
        freq_bits -= N_ul_hop;
    }
    putBits(o, &pos, frequency_resource, freq_bits);
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, frequency_hopping_flag, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, new_data_indicator, 1);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, harq_process_number, 4);
    putBits(o, &pos, tpc_command, 2);
    if (padding_incl_ul_sul > 0) {
        if (has_ul_sul != 0) {
            putBits(o, &pos, 0, padding_incl_ul_sul - 1);
            putBits(o, &pos, ul_sul_indicator, 1);
        } else {
            putBits(o, &pos, 0, padding_incl_ul_sul);
        }
    }
    if (out_bits) |p| p.* = pos;
}

pub export fn srsran_ran_zig_dci_0_0_tc_rnti_pack(
    out: ?[*]u8,
    out_bits: ?*usize,
    frequency_resource_bits: c_uint,
    N_ul_hop: c_uint,
    hopping_offset: c_uint,
    frequency_resource: c_uint,
    time_resource: c_uint,
    frequency_hopping_flag: c_uint,
    modulation_coding_scheme: c_uint,
    redundancy_version: c_uint,
    tpc_command: c_uint,
    padding_incl_ul_sul: c_uint,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    var pos: usize = 0;
    putBits(o, &pos, 0, 1);
    var freq_payload = frequency_resource;
    if (frequency_hopping_flag != 0) {
        const lsb = frequency_resource_bits - N_ul_hop;
        const mask = (@as(u32, 1) << @as(u5, @intCast(lsb))) - 1;
        freq_payload = (frequency_resource & mask) + (hopping_offset << @as(u5, @intCast(lsb)));
    }
    putBits(o, &pos, freq_payload, frequency_resource_bits);
    putBits(o, &pos, time_resource, 4);
    putBits(o, &pos, frequency_hopping_flag, 1);
    putBits(o, &pos, modulation_coding_scheme, 5);
    putBits(o, &pos, 0, 1);
    putBits(o, &pos, redundancy_version, 2);
    putBits(o, &pos, 0, 4);
    putBits(o, &pos, tpc_command, 2);
    if (padding_incl_ul_sul > 0) putBits(o, &pos, 0, padding_incl_ul_sul);
    if (out_bits) |p| p.* = pos;
}

pub const DciField = extern struct { value: u32, width: u32, present: u32 };
comptime {
    if (@sizeOf(DciField) != 12) @compileError("unexpected DciField size");
}
pub export fn srsran_ran_zig_dci_pack_fields(
    fields_in: ?[*]const DciField,
    count: usize,
    out: ?[*]u8,
    out_bits: ?*usize,
) callconv(.c) void {
    const o = out orelse return;
    clearOut(o);
    const fields = fields_in orelse return;
    var pos: usize = 0;
    for (0..count) |i| {
        if (fields[i].present != 0 and fields[i].width != 0) {
            putBits(o, &pos, fields[i].value, fields[i].width);
        }
    }
    if (out_bits) |p| p.* = pos;
}
