// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub const SchSegmentationInfo = extern struct {
    tb_crc_size: u32,
    base_graph: u32,
    nof_cb: u32,
    nof_filler_bits_per_cb: u32,
    lifting_size: u32,
    nof_bits_per_cb: u32,
};

pub const ldpc_lifting_sizes = [_]u32{
    2,   3,   4,   5,   6,   7,   8,   9,   10,  11,  12,  13,
    14,  15,  16,  18,  20,  22,  24,  26,  28,  30,  32,  36,
    40,  44,  48,  52,  56,  60,  64,  72,  80,  88,  96,  104,
    112, 120, 128, 144, 160, 176, 192, 208, 224, 240, 256, 288,
    320, 352, 384,
};

pub export fn srsran_ran_zig_get_sch_segmentation_info(
    tbs: u32,
    target_code_rate: f32,
    out: ?*SchSegmentationInfo,
) callconv(.c) c_int {
    const o = out orelse return 0;
    o.* = .{
        .tb_crc_size = 0,
        .base_graph = 0,
        .nof_cb = 0,
        .nof_filler_bits_per_cb = 0,
        .lifting_size = 0,
        .nof_bits_per_cb = 0,
    };
    if (!(target_code_rate > 0.0 and target_code_rate < 1.0)) return 0;

    const tb_crc: u32 = if (tbs <= 3824) 16 else 24;
    const base_graph: u32 = if (tbs <= 292 or target_code_rate <= 0.25 or
        (tbs <= 3824 and target_code_rate <= 0.67)) 2 else 1;
    const tb_and_crc: u32 = tbs + tb_crc;
    const max_segment: u32 = if (base_graph == 1) 8448 else 3840;
    const nof_cb: u32 = if (tb_and_crc <= max_segment)
        1
    else
        @intCast((@as(u64, tb_and_crc) + (max_segment - 24) - 1) / (max_segment - 24));

    var ref_length: u32 = 22;
    if (base_graph == 2) {
        if (tb_and_crc > 640) {
            ref_length = 10;
        } else if (tb_and_crc > 560) {
            ref_length = 9;
        } else if (tb_and_crc > 192) {
            ref_length = 8;
        } else {
            ref_length = 6;
        }
    }
    const total_ref_length: u64 = @as(u64, nof_cb) * ref_length;
    const tb_bits_out: u64 = @as(u64, tb_and_crc) + (if (nof_cb > 1) @as(u64, 24) * nof_cb else 0);
    var lifting_size: u32 = 0;
    for (ldpc_lifting_sizes) |ls| {
        if (@as(u64, ls) * total_ref_length >= tb_bits_out) {
            lifting_size = ls;
            break;
        }
    }
    if (lifting_size == 0) return 0;

    const base_length: u32 = if (base_graph == 1) 22 else 10;
    const nof_bits_per_cb: u32 = base_length * lifting_size;
    const payload_bits_per_cb: u32 = (tb_and_crc / nof_cb) + (if (nof_cb > 1) @as(u32, 24) else 0);
    if (nof_bits_per_cb < payload_bits_per_cb) return 0;

    o.* = .{
        .tb_crc_size = tb_crc,
        .base_graph = base_graph,
        .nof_cb = nof_cb,
        .nof_filler_bits_per_cb = nof_bits_per_cb - payload_bits_per_cb,
        .lifting_size = lifting_size,
        .nof_bits_per_cb = nof_bits_per_cb,
    };
    return 1;
}

pub const PdcchMaxRegs = 96;

pub fn fillNonInterleavedRegs(aggr: u32, cce: u32, regs: *[PdcchMaxRegs]u32) ?usize {
    const count: u32 = 6 * aggr;
    const begin: u32 = 6 * cce;
    if (count == 0 or count > PdcchMaxRegs or begin > PdcchMaxRegs - count) return null;
    var i: u32 = 0;
    while (i < count) : (i += 1) regs[i] = begin + i;
    return count;
}

pub fn fillInterleavedRegs(
    n_rb_coreset: u32,
    n_symb: u32,
    l_bundle: u32,
    r_interleaver: u32,
    shift: u32,
    aggr: u32,
    cce: u32,
    regs: *[PdcchMaxRegs]u32,
) ?usize {
    if (n_symb == 0 or l_bundle == 0 or r_interleaver == 0) return null;
    const n_reg_coreset: u32 = n_rb_coreset * n_symb;
    const lr = l_bundle * r_interleaver;
    if (n_reg_coreset == 0 or lr == 0 or n_reg_coreset % lr != 0 or l_bundle % n_symb != 0) return null;
    if (l_bundle > 6 or 6 % l_bundle != 0) return null;
    const c: u32 = n_reg_coreset / lr;
    const nof_bundles_in_cce: u32 = 6 / l_bundle;
    const bundle_begin: u64 = @as(u64, cce) * nof_bundles_in_cce;
    const bundle_end: u64 = @as(u64, cce + aggr) * nof_bundles_in_cce;
    if (aggr == 0 or @as(u64, 6) * aggr > PdcchMaxRegs) return null;
    const total_bundles: u32 = n_reg_coreset / l_bundle;
    if (total_bundles == 0) return null;
    var reg_count: usize = 0;
    var x: u64 = bundle_begin;
    while (x < bundle_end) : (x += 1) {
        const r: u32 = @intCast(x % r_interleaver);
        const col: u32 = @intCast(x / r_interleaver);
        const dst: u32 = (r * c + col + shift) % total_bundles;
        const reg_start: u32 = dst * l_bundle;
        var k: u32 = 0;
        while (k < l_bundle) : (k += 1) {
            if (reg_count >= PdcchMaxRegs) return null;
            regs[reg_count] = reg_start + k;
            reg_count += 1;
        }
    }
    var i: usize = 1;
    while (i < reg_count) : (i += 1) {
        const key = regs[i];
        var j: usize = i;
        while (j > 0 and regs[j - 1] > key) : (j -= 1) regs[j] = regs[j - 1];
        regs[j] = key;
    }
    return reg_count;
}

pub fn regToPrbCoreset0(
    n_coreset0_start: u32,
    n_symb: u32,
    regs: []const u32,
    out: ?[*]u16,
    out_cap: u32,
    out_len: ?*u32,
) bool {
    const o = out orelse return false;
    const len = out_len orelse return false;
    len.* = 0;
    if (n_symb == 0) return false;
    var count: u32 = 0;
    var i: usize = 0;
    while (i < regs.len) : (i += n_symb) {
        const prb = regs[i] / n_symb + n_coreset0_start;
        if (prb > std.math.maxInt(u16) or count >= out_cap) return false;
        o[count] = @intCast(prb);
        count += 1;
    }
    len.* = count;
    return true;
}

pub fn regToPrbOther(
    n_bwp_start: u32,
    freq_indices: []const u32,
    n_symb: u32,
    regs: []const u32,
    out: ?[*]u16,
    out_cap: u32,
    out_len: ?*u32,
) bool {
    const o = out orelse return false;
    const len = out_len orelse return false;
    len.* = 0;
    if (n_symb == 0) return false;
    if (regs.len == 0) return true;
    var reg_count: usize = 0;
    var reg_index: u32 = 0;
    var out_count: u32 = 0;
    for (freq_indices) |freq_idx| {
        const prb_begin = freq_idx * 6 + n_bwp_start;
        var j: u32 = 0;
        while (j < 6) : (j += 1) {
            const prb = prb_begin + j;
            if (reg_count < regs.len and reg_index == regs[reg_count]) {
                if (prb > std.math.maxInt(u16) or out_count >= out_cap) return false;
                o[out_count] = @intCast(prb);
                out_count += 1;
                reg_count += n_symb;
                if (reg_count == regs.len) {
                    len.* = out_count;
                    return true;
                }
            }
            reg_index += n_symb;
        }
    }
    len.* = out_count;
    return true;
}

pub export fn srsran_ran_zig_cce_to_prb_mapping_coreset0(
    n_coreset0_start: c_uint,
    n_coreset0_size: c_uint,
    n_symb_coreset: c_uint,
    n_id_cell: c_uint,
    aggregation_level: c_uint,
    cce_index: c_uint,
    out_prbs: ?[*]u16,
    out_cap: c_uint,
    out_len: ?*u32,
) callconv(.c) c_int {
    var regs: [PdcchMaxRegs]u32 = undefined;
    const n_regs = fillInterleavedRegs(
        n_coreset0_size,
        n_symb_coreset,
        6,
        2,
        n_id_cell,
        aggregation_level,
        cce_index,
        &regs,
    ) orelse return 1;
    return if (regToPrbCoreset0(n_coreset0_start, n_symb_coreset, regs[0..n_regs], out_prbs, out_cap, out_len)) 0 else 1;
}

pub export fn srsran_ran_zig_cce_to_prb_mapping_non_interleaved(
    n_bwp_start: c_uint,
    freq_indices: ?[*]const u32,
    nof_freq_resources: u32,
    n_symb_coreset: c_uint,
    aggregation_level: c_uint,
    cce_index: c_uint,
    out_prbs: ?[*]u16,
    out_cap: c_uint,
    out_len: ?*u32,
) callconv(.c) c_int {
    var regs: [PdcchMaxRegs]u32 = undefined;
    const n_regs = fillNonInterleavedRegs(aggregation_level, cce_index, &regs) orelse return 1;
    const f = if (freq_indices) |ptr| ptr[0..nof_freq_resources] else if (nof_freq_resources == 0) &[_]u32{} else return 1;
    return if (regToPrbOther(n_bwp_start, f, n_symb_coreset, regs[0..n_regs], out_prbs, out_cap, out_len)) 0 else 1;
}

pub export fn srsran_ran_zig_cce_to_prb_mapping_interleaved(
    n_bwp_start: c_uint,
    freq_indices: ?[*]const u32,
    nof_freq_resources: u32,
    n_symb_coreset: c_uint,
    reg_bundle_size: c_uint,
    interleaver_size: c_uint,
    shift_index: c_uint,
    aggregation_level: c_uint,
    cce_index: c_uint,
    out_prbs: ?[*]u16,
    out_cap: c_uint,
    out_len: ?*u32,
) callconv(.c) c_int {
    const n_rb_coreset: u32 = nof_freq_resources * 6;
    var regs: [PdcchMaxRegs]u32 = undefined;
    const n_regs = fillInterleavedRegs(
        n_rb_coreset,
        n_symb_coreset,
        reg_bundle_size,
        interleaver_size,
        shift_index,
        aggregation_level,
        cce_index,
        &regs,
    ) orelse return 1;
    const f = if (freq_indices) |ptr| ptr[0..nof_freq_resources] else if (nof_freq_resources == 0) &[_]u32{} else return 1;
    return if (regToPrbOther(n_bwp_start, f, n_symb_coreset, regs[0..n_regs], out_prbs, out_cap, out_len)) 0 else 1;
}
