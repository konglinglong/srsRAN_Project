// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");
const srs_bw_table3 = root.srs_bw_table3;
const srs_bw_table2 = root.srs_bw_table2;
const srs_bw_table1 = root.srs_bw_table1;
const srs_bw_table0 = root.srs_bw_table0;
const SrsBandwidthConfig = root.SrsBandwidthConfig;

pub export fn srsran_ran_zig_vrb_to_prb_interleaved_indices(
    coreset_start: c_uint,
    nof_rbs: c_uint,
    nof_bundles: c_uint,
    first_bundle_size: c_uint,
    other_bundle_size: c_uint,
    last_bundle_size: c_uint,
    out_v2p: ?[*]u16,
    v2p_cap: u32,
    out_p2v: ?[*]u16,
    p2v_cap: u32,
) callconv(.c) c_int {
    const v2p = out_v2p orelse return 0;
    const p2v = out_p2v orelse return 0;
    if (nof_bundles < 2 or nof_rbs == 0 or other_bundle_size == 0) return 0;
    const p2v_len: u64 = @as(u64, coreset_start) + nof_rbs;
    if (nof_rbs > v2p_cap or p2v_len > p2v_cap or p2v_len > std.math.maxInt(u32)) return 0;
    if (first_bundle_size > nof_rbs or last_bundle_size > nof_rbs) return 0;

    var i: usize = 0;
    while (i < nof_rbs) : (i += 1) v2p[i] = 0;
    i = 0;
    while (i < p2v_len) : (i += 1) p2v[i] = 0;

    var k: u32 = 0;
    while (k < first_bundle_size) : (k += 1) {
        const value: u64 = @as(u64, coreset_start) + k;
        if (value > std.math.maxInt(u16)) return 0;
        v2p[k] = @intCast(value);
    }
    const last_start: u32 = nof_rbs - last_bundle_size;
    const last_base: u64 = @as(u64, coreset_start) +
        @as(u64, nof_bundles - 2) * other_bundle_size + first_bundle_size;
    k = 0;
    while (k < last_bundle_size) : (k += 1) {
        const value: u64 = last_base + k;
        if (value > std.math.maxInt(u16)) return 0;
        v2p[last_start + k] = @intCast(value);
    }

    const c_interleave: u32 = nof_bundles / 2;
    var j: u32 = 1;
    while (j <= nof_bundles - 2) : (j += 1) {
        const r: u32 = j % 2;
        const c: u32 = j / 2;
        const f_j: u32 = r * c_interleave + c;
        if (f_j == 0) return 0;
        const bundle_start: u64 = @as(u64, j - 1) * other_bundle_size + first_bundle_size;
        if (bundle_start + other_bundle_size > nof_rbs) return 0;
        const base: u64 = @as(u64, coreset_start) + @as(u64, f_j - 1) * other_bundle_size + first_bundle_size;
        k = 0;
        while (k < other_bundle_size) : (k += 1) {
            const value: u64 = base + k;
            if (value > std.math.maxInt(u16)) return 0;
            v2p[bundle_start + k] = @intCast(value);
        }
    }

    var vrb: u32 = 0;
    while (vrb < nof_rbs) : (vrb += 1) {
        const dst: u32 = v2p[vrb];
        if (dst >= p2v_len or dst > std.math.maxInt(u16)) return 0;
        p2v[dst] = @intCast(vrb);
    }
    return 1;
}

pub const SrsInformationParams = extern struct {
    configuration_index: u8,
    bandwidth_index: u8,
    comb_size: u8,
    sequence_id: u32,
    cyclic_shift: u8,
    nof_antenna_ports: u8,
    comb_offset: u8,
    freq_shift: u32,
    freq_position: u8,
    i_antenna_port: u32,
};

pub const SrsInformationResult = extern struct {
    sequence_length: u32,
    sequence_group: u32,
    sequence_number: u32,
    n_cs: u32,
    n_cs_max: u32,
    mapping_initial_subcarrier: u32,
    comb_size: u32,
};

pub export fn srsran_ran_zig_get_srs_information(
    params: ?*const SrsInformationParams,
    out_opt: ?*SrsInformationResult,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    if (p.comb_size != 2 and p.comb_size != 4) return 0;
    if (p.nof_antenna_ports == 0) return 0;

    var top: SrsBandwidthConfig = undefined;
    if (srsran_ran_zig_srs_configuration_get(p.configuration_index, p.bandwidth_index, &top) == 0) {
        return 0;
    }

    const comb_size: u32 = p.comb_size;
    const sequence_length: u32 = (top.m_srs * 12) / comb_size;
    const sequence_group: u32 = p.sequence_id % 30;
    const sequence_number: u32 = 0;
    const n_cs_max: u32 = if (p.comb_size == 4) 12 else 8;
    const cyclic_shift_port: u32 =
        (@as(u32, p.cyclic_shift) + (n_cs_max * p.i_antenna_port) / p.nof_antenna_ports) % n_cs_max;

    var k_tc: u32 = p.comb_offset;
    if (@as(u32, p.cyclic_shift) >= n_cs_max / 2 and
        @as(u32, p.cyclic_shift) < n_cs_max and
        p.nof_antenna_ports == 4 and
        (p.i_antenna_port == 1 or p.i_antenna_port == 3))
    {
        k_tc = (k_tc + comb_size / 2) % comb_size;
    }
    const k0_bar: u32 = p.freq_shift * 12 + k_tc;
    var sum: u32 = 0;
    var b: u32 = 0;
    while (b <= p.bandwidth_index) : (b += 1) {
        var bw: SrsBandwidthConfig = undefined;
        if (srsran_ran_zig_srs_configuration_get(p.configuration_index, @intCast(b), &bw) == 0) {
            return 0;
        }
        const m_srs: u32 = (bw.m_srs * 12) / comb_size;
        const n_b: u32 = ((4 * @as(u32, p.freq_position)) / bw.m_srs) % bw.n;
        sum += comb_size * m_srs * n_b;
    }
    out.* = .{
        .sequence_length = sequence_length,
        .sequence_group = sequence_group,
        .sequence_number = sequence_number,
        .n_cs = cyclic_shift_port,
        .n_cs_max = n_cs_max,
        .mapping_initial_subcarrier = k0_bar + sum,
        .comb_size = comb_size,
    };
    return 1;
}

pub export fn srsran_ran_zig_srs_bw_param(nof_ul_rbs: u32) callconv(.c) i32 {
    var candidate_c: u32 = 0;
    var candidate_m: u32 = 0;
    var has_candidate = false;
    var c_srs: u32 = 0;
    while (c_srs < 64) : (c_srs += 1) {
        var cfg: SrsBandwidthConfig = .{ .m_srs = 0, .n = 0 };
        if (srsran_ran_zig_srs_configuration_get(@intCast(c_srs), 0, &cfg) == 0) return -1;
        if (!has_candidate) {
            candidate_c = c_srs;
            candidate_m = cfg.m_srs;
            has_candidate = true;
        } else if (cfg.m_srs <= nof_ul_rbs and cfg.m_srs > candidate_m) {
            candidate_c = c_srs;
            candidate_m = cfg.m_srs;
        }
        if (cfg.m_srs > nof_ul_rbs) break;
    }
    if (!has_candidate) return -1;
    return @intCast(candidate_c);
}

pub export fn srsran_ran_zig_srs_freq_shift(c_srs: u32, nof_ul_rbs: u32) callconv(.c) i32 {
    if (c_srs >= 64) return -1;
    var cfg: SrsBandwidthConfig = .{ .m_srs = 0, .n = 0 };
    if (srsran_ran_zig_srs_configuration_get(@intCast(c_srs), 0, &cfg) == 0) return -1;
    if (nof_ul_rbs < cfg.m_srs) return -1;
    return @intCast((nof_ul_rbs - cfg.m_srs) / 2);
}

pub export fn srsran_ran_zig_srs_configuration_get(
    c_srs: u8,
    b_srs: u8,
    out: ?*SrsBandwidthConfig,
) callconv(.c) c_int {
    const o = out orelse return 0;
    o.* = .{ .m_srs = 0, .n = 0 };
    if (c_srs >= 64) return 0;
    const table = switch (b_srs) {
        0 => &srs_bw_table0,
        1 => &srs_bw_table1,
        2 => &srs_bw_table2,
        3 => &srs_bw_table3,
        else => return 0,
    };
    const entry = table[c_srs];
    o.* = .{ .m_srs = entry[0], .n = entry[1] };
    return 1;
}
