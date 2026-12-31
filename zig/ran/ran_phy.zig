// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");
const csi_mapping_table = root.csi_mapping_table;
const uciCrcSize = root.uciCrcSize;

pub export fn srsran_ran_zig_pbch_timing_pack(
    sfn: u32,
    hrf: c_int,
    ssb_block_index: u8,
    subcarrier_offset: u8,
    L_max: c_uint,
) callconv(.c) u8 {
    var payload: u8 = 0;
    payload |= @intCast((sfn & 0xf) << 4);
    payload |= @intCast((hrf & 1) << 3);
    if (L_max == 64) {
        payload |= @intCast((ssb_block_index >> 3) & 7);
    } else {
        payload |= @intCast(((subcarrier_offset >> 4) & 1) << 2);
    }
    return payload;
}

pub export fn srsran_ran_zig_pbch_mib_pack(
    sfn: u32,
    scs_common_flag: c_int,
    subcarrier_offset: u8,
    dmrs_typeA_pos: u8,
    pdcch_config_sib1: u8,
    cell_barred: c_int,
    intrafreq_reselection: c_int,
) callconv(.c) u32 {
    var payload: u32 = 0;
    payload |= ((sfn >> 4) & 0x3f) << 25;
    payload |= @as(u32, @intCast(scs_common_flag & 1)) << 24;
    payload |= @as(u32, subcarrier_offset & 0xf) << 20;
    payload |= @as(u32, dmrs_typeA_pos & 1) << 19;
    payload |= @as(u32, pdcch_config_sib1) << 11;
    payload |= @as(u32, if (cell_barred != 0) 0 else 1) << 10;
    payload |= @as(u32, if (intrafreq_reselection != 0) 0 else 1) << 9;
    return payload;
}

pub export fn srsran_ran_zig_pbch_mib_and_timing_pack(
    sfn: u32,
    hrf: c_int,
    ssb_block_index: u8,
    subcarrier_offset: u8,
    L_max: c_uint,
    scs_common_flag: c_int,
    dmrs_typeA_pos: u8,
    pdcch_config_sib1: u8,
    cell_barred: c_int,
    intrafreq_reselection: c_int,
) callconv(.c) u32 {
    return srsran_ran_zig_pbch_mib_pack(sfn, scs_common_flag, subcarrier_offset, dmrs_typeA_pos, pdcch_config_sib1, cell_barred, intrafreq_reselection) |
        srsran_ran_zig_pbch_timing_pack(sfn, hrf, ssb_block_index, subcarrier_offset, L_max);
}

pub export fn srsran_ran_zig_csi_rs_resource_mapping_row_number(
    nof_ports: u8,
    density: c_uint,
    cdm_type: c_uint,
    fd_alloc_size: c_uint,
    fd_alloc_count: c_uint,
) callconv(.c) c_uint {
    for (csi_mapping_table) |info| {
        if (info.ports == nof_ports and info.cdm == cdm_type and info.density == density) {
            if (info.row == 6 or info.row == 7) {
                if (fd_alloc_count == 2) return 7;
                if (fd_alloc_count == 4) return 6;
                continue;
            }
            if (info.row == 4 or info.row == 5) {
                if (fd_alloc_size == 3) return 4;
                if (fd_alloc_size == 6) return 5;
                continue;
            }
            return info.row;
        }
    }
    return 0;
}

pub export fn srsran_ran_zig_csi_rs_nof_ports(row_id: c_uint) callconv(.c) c_uint {
    return switch (row_id) {
        1, 2 => 1,
        3 => 2,
        4, 5 => 4,
        6, 7, 8 => 8,
        9, 10 => 12,
        11, 12 => 16,
        13, 14, 15 => 24,
        16, 17, 18 => 32,
        else => 0,
    };
}

pub export fn srsran_ran_zig_csi_rs_bitpos_scale(row: c_uint) callconv(.c) c_uint {
    if (row == 1 or row == 2) return 1;
    if (row == 4) return 4;
    return 2;
}

pub const DlschResult = extern struct { nof_dl_sch_bits: u32, nof_dc_overlap_bits: u32 };

pub export fn srsran_ran_zig_dlsch_calculate(
    nof_rb: c_uint,
    nof_symbols: c_uint,
    nof_symbols_dmrs: c_uint,
    nof_cdm_groups_without_data: c_uint,
    nof_re_per_prb_dmrs: c_uint,
    nof_layers: c_uint,
    modulation_order: c_uint,
    contains_dc: c_int,
    out: ?*DlschResult,
) callconv(.c) void {
    const nof_re_dmrs_per_rb = nof_symbols_dmrs * nof_cdm_groups_without_data * nof_re_per_prb_dmrs;
    const nof_re_dl_sch = nof_rb * (nof_symbols * 12 - nof_re_dmrs_per_rb);
    const dst = out orelse return;
    dst.* = .{
        .nof_dl_sch_bits = nof_re_dl_sch * nof_layers * modulation_order,
        .nof_dc_overlap_bits = if (contains_dc != 0) nof_symbols * modulation_order else 0,
    };
}

pub const UlschResult = extern struct {
    nof_ul_sch_bits: u32,
    nof_harq_ack_bits: u32,
    nof_harq_ack_rvd: u32,
    nof_csi_part1_bits: u32,
    nof_csi_part2_bits: u32,
    nof_harq_ack_re: u32,
    nof_csi_part1_re: u32,
    nof_csi_part2_re: u32,
    nof_dc_overlap_bits: u32,
};

pub fn ceilF32(v: f32) u32 {
    const c: f32 = @ceil(v);
    if (c <= 0) return 0;
    return @intFromFloat(c);
}

pub export fn srsran_ran_zig_ulsch_calculate(
    has_sch: c_int,
    sum_nof_cb_size: c_uint,
    nof_harq_ack_bits: c_uint,
    nof_csi_part1_bits: c_uint,
    nof_csi_part2_bits: c_uint,
    alpha_scaling: f32,
    beta_offset_harq_ack: f32,
    beta_offset_csi_part1: f32,
    beta_offset_csi_part2: f32,
    nof_rb: c_uint,
    start_symbol_index: c_uint,
    nof_symbols: c_uint,
    dmrs_mask: c_uint,
    nof_cdm_groups_without_data: c_uint,
    nof_re_per_prb_dmrs: c_uint,
    nof_layers: c_uint,
    modulation_order: c_uint,
    target_code_rate: f32,
    contains_dc: c_int,
    out: ?*UlschResult,
) callconv(.c) void {
    const dst = out orelse return;
    var nof_symbols_dmrs: u32 = 0;
    var sym: u5 = 0;
    while (sym < 14) : (sym += 1) {
        if ((dmrs_mask & (@as(u32, 1) << sym)) != 0) nof_symbols_dmrs += 1;
    }
    const nof_re_dmrs_per_rb = nof_symbols_dmrs * nof_cdm_groups_without_data * nof_re_per_prb_dmrs;
    const nof_re_total = nof_rb * (nof_symbols * 12 - nof_re_dmrs_per_rb);
    const nof_re_uci = (nof_symbols - nof_symbols_dmrs) * nof_rb * 12;

    var nof_re_uci_l0: u32 = 0;
    var lowest: u32 = 0;
    while (lowest < 32 and (dmrs_mask & (@as(u32, 1) << @intCast(lowest))) == 0) : (lowest += 1) {}
    const end_sym = start_symbol_index + nof_symbols;
    var i_sym: u32 = lowest;
    while (i_sym < end_sym) : (i_sym += 1) {
        if (i_sym < 32 and (dmrs_mask & (@as(u32, 1) << @intCast(i_sym))) != 0) continue;
        nof_re_uci_l0 += nof_rb * 12;
    }

    const sch_present = has_sch != 0;
    const cb_size_f: f32 = if (sum_nof_cb_size == 0) 1.0 else @floatFromInt(sum_nof_cb_size);
    var nof_harq_ack_re: u32 = 0;
    if (nof_harq_ack_bits != 0) {
        const crc = uciCrcSize(nof_harq_ack_bits);
        var left: u32 = 0;
        if (sch_present) {
            left = ceilF32(@as(f32, @floatFromInt(nof_harq_ack_bits + crc)) * beta_offset_harq_ack *
                @as(f32, @floatFromInt(nof_re_uci)) / cb_size_f);
        } else {
            left = ceilF32(@as(f32, @floatFromInt(nof_harq_ack_bits + crc)) * beta_offset_harq_ack /
                (target_code_rate * @as(f32, @floatFromInt(modulation_order))));
        }
        const right = ceilF32(alpha_scaling * @as(f32, @floatFromInt(nof_re_uci_l0)));
        nof_harq_ack_re = @min(left, right);
    }

    var nof_harq_ack_rvd_re: u32 = 0;
    if (nof_harq_ack_bits < 2) {
        var crc2 = uciCrcSize(2);
        var left2: u32 = 0;
        if (sch_present) {
            left2 = ceilF32(2.0 * beta_offset_harq_ack * @as(f32, @floatFromInt(nof_re_uci)) / cb_size_f);
        } else {
            left2 = ceilF32((@as(f32, @floatFromInt(2 + crc2))) * beta_offset_harq_ack /
                (target_code_rate * @as(f32, @floatFromInt(modulation_order))));
        }
        const right2 = ceilF32(alpha_scaling * @as(f32, @floatFromInt(nof_re_uci_l0)));
        nof_harq_ack_rvd_re = @min(left2, right2);
        _ = &crc2;
    } else if (nof_harq_ack_bits == 2) {
        nof_harq_ack_rvd_re = nof_harq_ack_re;
    }

    const nof_harq_ack_re_csi1 = if (nof_harq_ack_bits <= 2) nof_harq_ack_rvd_re else nof_harq_ack_re;
    var nof_csi1_re: u32 = 0;
    if (nof_csi_part1_bits != 0) {
        if (sch_present) {
            const crc = uciCrcSize(nof_csi_part1_bits);
            const left = ceilF32(@as(f32, @floatFromInt(nof_csi_part1_bits + crc)) * beta_offset_csi_part1 *
                @as(f32, @floatFromInt(nof_re_uci)) / cb_size_f);
            const right = ceilF32(alpha_scaling * @as(f32, @floatFromInt(nof_re_uci))) -| nof_harq_ack_re_csi1;
            nof_csi1_re = @min(left, right);
        } else if (nof_csi_part2_bits == 0) {
            nof_csi1_re = nof_re_uci -| nof_harq_ack_re_csi1;
        } else {
            const crc = uciCrcSize(nof_csi_part1_bits);
            const left = ceilF32(@as(f32, @floatFromInt(nof_csi_part1_bits + crc)) * beta_offset_csi_part1 /
                (target_code_rate * @as(f32, @floatFromInt(modulation_order))));
            const right = nof_re_uci -| nof_harq_ack_re_csi1;
            nof_csi1_re = @min(left, right);
        }
    }

    const nof_harq_ack_re_csi2 = if (nof_harq_ack_bits <= 2) 0 else nof_harq_ack_re;
    var nof_csi2_re: u32 = 0;
    if (nof_csi_part2_bits != 0) {
        if (sch_present) {
            const crc = uciCrcSize(nof_csi_part2_bits);
            const left = ceilF32(@as(f32, @floatFromInt(nof_csi_part2_bits + crc)) * beta_offset_csi_part2 *
                @as(f32, @floatFromInt(nof_re_uci)) / cb_size_f);
            const right = ceilF32(alpha_scaling * @as(f32, @floatFromInt(nof_re_uci))) -| nof_harq_ack_re_csi2 -| nof_csi1_re;
            nof_csi2_re = @min(left, right);
        } else {
            nof_csi2_re = nof_re_uci -| nof_harq_ack_re_csi2 -| nof_csi1_re;
        }
    }

    const actual_harq_ack_re = if (nof_harq_ack_bits > 2) nof_harq_ack_re else 0;
    const nof_re_ul_sch = if (sch_present) nof_re_total -| actual_harq_ack_re -| nof_csi1_re -| nof_csi2_re else 0;
    dst.* = .{
        .nof_ul_sch_bits = nof_re_ul_sch * nof_layers * modulation_order,
        .nof_harq_ack_bits = nof_harq_ack_re * nof_layers * modulation_order,
        .nof_harq_ack_rvd = nof_harq_ack_rvd_re * nof_layers * modulation_order,
        .nof_csi_part1_bits = nof_csi1_re * nof_layers * modulation_order,
        .nof_csi_part2_bits = nof_csi2_re * nof_layers * modulation_order,
        .nof_harq_ack_re = nof_harq_ack_re,
        .nof_csi_part1_re = nof_csi1_re,
        .nof_csi_part2_re = nof_csi2_re,
        .nof_dc_overlap_bits = if (contains_dc != 0) nof_symbols * modulation_order else 0,
    };
}

pub const CsiRsPatternConfig = extern struct {
    start_rb: u32,
    nof_rb: u32,
    row: u32,
    symbol_l0: u32,
    k_ref_count: u32,
    k_ref: [8]u32,
    cdm: u32,
    density: u32,
};

pub const CsiRsPatternResult = extern struct {
    rb_begin: u32,
    rb_end: u32,
    rb_stride: u32,
    nof_ports: u32,
    re_mask: [32]u16,
    symbol_mask: [32]u16,
};

comptime {
    if (@sizeOf(CsiRsPatternConfig) != 60) @compileError("unexpected CsiRsPatternConfig size");
    if (@sizeOf(CsiRsPatternResult) != 144) @compileError("unexpected CsiRsPatternResult size");
}

pub fn csiCdmGroupSize(cdm: u32) u32 {
    return switch (cdm) {
        0 => 1,
        1 => 2,
        2 => 4,
        3 => 8,
        else => 0,
    };
}

pub export fn srsran_ran_zig_csi_rs_pattern(
    in_opt: ?*const CsiRsPatternConfig,
    out_opt: ?*CsiRsPatternResult,
) callconv(.c) c_int {
    const cfg = in_opt orelse return 0;
    const out = out_opt orelse return 0;
    const row = cfg.row;
    if (row == 0 or row > 12) return 0;
    const nof_ports: usize = switch (row) {
        1, 2 => 1,
        3 => 2,
        4, 5 => 4,
        6, 7, 8 => 8,
        9, 10 => 12,
        11, 12 => 16,
        else => return 0,
    };
    const k_ref = cfg.k_ref[0..8];
    var k_bar: [32]u32 = @splat(0);
    var l_bar: [32]u32 = @splat(0);

    switch (row) {
        1 => {
            if (cfg.k_ref_count != 1 or k_ref[0] > 3) return 0;
            if (cfg.density != 3 or cfg.cdm != 0) return 0;
            k_bar[0] = k_ref[0];
            l_bar[0] = cfg.symbol_l0;
        },
        2 => {
            if (cfg.k_ref_count != 1 or k_ref[0] >= 12) return 0;
            if (cfg.density != 2 and cfg.density != 0 and cfg.density != 1) return 0;
            if (cfg.cdm != 0) return 0;
            k_bar[0] = k_ref[0];
            l_bar[0] = cfg.symbol_l0;
        },
        3 => {
            if (cfg.k_ref_count != 1 or k_ref[0] >= 11) return 0;
            if (cfg.density != 2 and cfg.density != 0 and cfg.density != 1) return 0;
            if (cfg.cdm != 1) return 0;
            k_bar[0] = k_ref[0];
            k_bar[1] = k_ref[0];
            l_bar[0] = cfg.symbol_l0;
            l_bar[1] = cfg.symbol_l0;
        },
        4 => {
            if (cfg.k_ref_count != 1 or k_ref[0] >= 9) return 0;
            if (cfg.density != 2 or cfg.cdm != 1) return 0;
            for (0..4) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[0] + 2 * @as(u32, @intCast(p / 2));
            }
        },
        5 => {
            if (cfg.k_ref_count != 1 or k_ref[0] >= 11) return 0;
            if (cfg.density != 2 or cfg.cdm != 1) return 0;
            for (0..4) |p| {
                l_bar[p] = cfg.symbol_l0 + @as(u32, @intCast(p / 2));
                k_bar[p] = k_ref[0];
            }
        },
        6 => {
            if (cfg.k_ref_count != 4 or cfg.density != 2 or cfg.cdm != 1) return 0;
            for (k_ref[0..4]) |k| if (k >= 11) return 0;
            for (0..8) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 2];
            }
        },
        7 => {
            if (cfg.k_ref_count != 2 or cfg.density != 2 or cfg.cdm != 1) return 0;
            for (k_ref[0..2]) |k| if (k >= 11) return 0;
            var port: usize = 0;
            for (0..4) |group| {
                for (0..2) |_| {
                    l_bar[port] = cfg.symbol_l0 + @as(u32, @intCast(group / 2));
                    k_bar[port] = k_ref[group % 2];
                    port += 1;
                }
            }
        },
        8 => {
            if (cfg.k_ref_count != 2 or cfg.density != 2 or cfg.cdm != 2) return 0;
            for (k_ref[0..2]) |k| if (k >= 11) return 0;
            for (0..8) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 4];
            }
        },
        9 => {
            if (cfg.k_ref_count != 6 or cfg.density != 2 or cfg.cdm != 1) return 0;
            for (k_ref[0..6]) |k| if (k >= 11) return 0;
            for (0..12) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 2];
            }
        },
        10 => {
            if (cfg.k_ref_count != 3 or cfg.density != 2 or cfg.cdm != 2) return 0;
            for (k_ref[0..3]) |k| if (k >= 11) return 0;
            for (0..12) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 4];
            }
        },
        11 => {
            if (cfg.k_ref_count != 4) return 0;
            if (cfg.density != 2 and cfg.density != 0 and cfg.density != 1) return 0;
            if (cfg.cdm != 1) return 0;
            for (k_ref[0..4]) |k| if (k >= 11) return 0;
            var port: usize = 0;
            for (0..8) |group| {
                for (0..2) |_| {
                    l_bar[port] = cfg.symbol_l0 + @as(u32, @intCast(group / 4));
                    k_bar[port] = k_ref[group % 4];
                    port += 1;
                }
            }
        },
        12 => {
            if (cfg.k_ref_count != 4 or cfg.cdm != 2) return 0;
            if (cfg.density != 2 and cfg.density != 0 and cfg.density != 1) return 0;
            for (k_ref[0..4]) |k| if (k >= 11) return 0;
            for (0..16) |p| {
                l_bar[p] = cfg.symbol_l0;
                k_bar[p] = k_ref[p / 4];
            }
        },
        else => return 0,
    }

    out.* = .{
        .rb_begin = cfg.start_rb,
        .rb_end = cfg.start_rb + cfg.nof_rb,
        .rb_stride = 1,
        .nof_ports = @intCast(nof_ports),
        .re_mask = @splat(0),
        .symbol_mask = @splat(0),
    };
    if (cfg.density == 0 or cfg.density == 1) {
        out.rb_stride = 2;
        const start_odd = (cfg.start_rb % 2) != 0;
        if ((start_odd and cfg.density == 0) or (!start_odd and cfg.density == 1)) {
            out.rb_begin +%= 1;
        }
    }
    for (0..nof_ports) |p| {
        var re: u16 = 0;
        var sym: u16 = 0;
        const k = k_bar[p];
        const l = l_bar[p];
        if (row == 1) {
            sym |= @as(u16, 1) << @intCast(l);
            re |= (@as(u16, 1) << @intCast(k)) | (@as(u16, 1) << @intCast(k + 4)) | (@as(u16, 1) << @intCast(k + 8));
        } else if (cfg.cdm == 0) {
            sym |= @as(u16, 1) << @intCast(l);
            re |= @as(u16, 1) << @intCast(k);
        } else if (cfg.cdm == 1) {
            sym |= @as(u16, 1) << @intCast(l);
            re |= (@as(u16, 1) << @intCast(k)) | (@as(u16, 1) << @intCast(k + 1));
        } else if (cfg.cdm == 2) {
            sym |= (@as(u16, 1) << @intCast(l)) | (@as(u16, 1) << @intCast(l + 1));
            re |= (@as(u16, 1) << @intCast(k)) | (@as(u16, 1) << @intCast(k + 1));
        } else {
            sym |= (@as(u16, 1) << @intCast(l)) | (@as(u16, 1) << @intCast(l + 1)) |
                (@as(u16, 1) << @intCast(l + 2)) | (@as(u16, 1) << @intCast(l + 3));
            re |= (@as(u16, 1) << @intCast(k)) | (@as(u16, 1) << @intCast(k + 1));
        }
        out.re_mask[p] = re;
        out.symbol_mask[p] = sym;
    }
    return 1;
}

pub const TddConfig = extern struct {
    p1_period_slots: u32,
    p1_dl_slots: u32,
    p1_dl_symbols: u32,
    p1_ul_slots: u32,
    p1_ul_symbols: u32,
    has_p2: u32,
    p2_period_slots: u32,
    p2_dl_slots: u32,
    p2_dl_symbols: u32,
    p2_ul_slots: u32,
    p2_ul_symbols: u32,
};

pub fn tddActiveSymbols(cfg: *const TddConfig, slot_index: u32, cp_extended: bool, is_dl: bool) u32 {
    const p2_period: u32 = if (cfg.has_p2 != 0) cfg.p2_period_slots else 0;
    const period_slots: u32 = cfg.p1_period_slots + p2_period;
    if (period_slots == 0) return 0;
    var slot_idx_period: u32 = slot_index % period_slots;

    var pat_period: u32 = cfg.p1_period_slots;
    var dl_slots: u32 = cfg.p1_dl_slots;
    var dl_symbols: u32 = cfg.p1_dl_symbols;
    var ul_slots: u32 = cfg.p1_ul_slots;
    var ul_symbols: u32 = cfg.p1_ul_symbols;

    if (slot_idx_period >= cfg.p1_period_slots) {
        if (cfg.has_p2 == 0) return 0;
        slot_idx_period -= cfg.p1_period_slots;
        pat_period = cfg.p2_period_slots;
        dl_slots = cfg.p2_dl_slots;
        dl_symbols = cfg.p2_dl_symbols;
        ul_slots = cfg.p2_ul_slots;
        ul_symbols = cfg.p2_ul_symbols;
    }

    const symbols_per_slot: u32 = if (cp_extended) 12 else 14;
    if (is_dl) {
        if (slot_idx_period < dl_slots) return symbols_per_slot;
        if (slot_idx_period == dl_slots) return dl_symbols;
        return 0;
    }
    const ul_pattern_start: u32 = pat_period - ul_slots;
    if (slot_idx_period >= ul_pattern_start) return symbols_per_slot;
    if (ul_pattern_start > 0 and slot_idx_period == ul_pattern_start - 1) return ul_symbols;
    return 0;
}

pub export fn srsran_ran_zig_tdd_nof_active_symbols(
    cfg: ?*const TddConfig,
    slot_index: u32,
    cp_extended: u32,
    is_dl: u32,
) callconv(.c) u32 {
    const c = cfg orelse return 0;
    return tddActiveSymbols(c, slot_index, cp_extended != 0, is_dl != 0);
}

pub export fn srsran_ran_zig_tdd_find_next(
    cfg: ?*const TddConfig,
    kind: u32,
    start_slot: u32,
    out_slot: ?*u32,
) callconv(.c) i32 {
    const c = cfg orelse return 0;
    const out = out_slot orelse return 0;
    const p2_period: u32 = if (c.has_p2 != 0) c.p2_period_slots else 0;
    const period: u32 = c.p1_period_slots + p2_period;
    var i: u32 = start_slot;
    while (i < period) : (i += 1) {
        const nof_symbols = tddActiveSymbols(c, i, false, kind == 0 or kind == 1);
        const matched = switch (kind) {
            0, 2 => nof_symbols > 0,
            1, 3 => nof_symbols == 14,
            else => false,
        };
        if (matched) {
            out.* = i;
            return 1;
        }
    }
    return 0;
}

pub const SrsBandwidthConfig = extern struct {
    m_srs: u32,
    n: u32,
};

pub const srs_bw_table0 = [_][2]u32{
    .{ 4, 1 }, .{ 8, 1 }, .{ 12, 1 }, .{ 16, 1 }, .{ 16, 1 }, .{ 20, 1 }, .{ 24, 1 }, .{ 24, 1 }, .{ 28, 1 }, .{ 32, 1 }, .{ 36, 1 }, .{ 40, 1 }, .{ 48, 1 }, .{ 48, 1 }, .{ 52, 1 }, .{ 56, 1 }, .{ 60, 1 }, .{ 64, 1 }, .{ 72, 1 }, .{ 72, 1 }, .{ 76, 1 }, .{ 80, 1 }, .{ 88, 1 }, .{ 96, 1 }, .{ 96, 1 }, .{ 104, 1 }, .{ 112, 1 }, .{ 120, 1 }, .{ 120, 1 }, .{ 120, 1 }, .{ 128, 1 }, .{ 128, 1 }, .{ 128, 1 }, .{ 132, 1 }, .{ 136, 1 }, .{ 144, 1 }, .{ 144, 1 }, .{ 144, 1 }, .{ 144, 1 }, .{ 152, 1 }, .{ 160, 1 }, .{ 160, 1 }, .{ 160, 1 }, .{ 168, 1 }, .{ 176, 1 }, .{ 184, 1 }, .{ 192, 1 }, .{ 192, 1 }, .{ 192, 1 }, .{ 192, 1 }, .{ 208, 1 }, .{ 216, 1 }, .{ 224, 1 }, .{ 240, 1 }, .{ 240, 1 }, .{ 240, 1 }, .{ 240, 1 }, .{ 256, 1 }, .{ 256, 1 }, .{ 256, 1 }, .{ 264, 1 }, .{ 272, 1 }, .{ 272, 1 }, .{ 272, 1 },
};

pub const srs_bw_table1 = [_][2]u32{
    .{ 4, 1 }, .{ 4, 2 }, .{ 4, 3 }, .{ 4, 4 }, .{ 8, 2 }, .{ 4, 5 }, .{ 4, 6 }, .{ 12, 2 }, .{ 4, 7 }, .{ 16, 2 }, .{ 12, 3 }, .{ 20, 2 }, .{ 16, 3 }, .{ 24, 2 }, .{ 4, 13 }, .{ 28, 2 }, .{ 20, 3 }, .{ 32, 2 }, .{ 24, 3 }, .{ 36, 2 }, .{ 4, 19 }, .{ 40, 2 }, .{ 44, 2 }, .{ 32, 3 }, .{ 48, 2 }, .{ 52, 2 }, .{ 56, 2 }, .{ 60, 2 }, .{ 40, 3 }, .{ 24, 5 }, .{ 64, 2 }, .{ 64, 2 }, .{ 16, 8 }, .{ 44, 3 }, .{ 68, 2 }, .{ 72, 2 }, .{ 48, 3 }, .{ 48, 3 }, .{ 16, 9 }, .{ 76, 2 }, .{ 80, 2 }, .{ 80, 2 }, .{ 32, 5 }, .{ 84, 2 }, .{ 88, 2 }, .{ 92, 2 }, .{ 96, 2 }, .{ 96, 2 }, .{ 64, 3 }, .{ 24, 8 }, .{ 104, 2 }, .{ 108, 2 }, .{ 112, 2 }, .{ 120, 2 }, .{ 80, 3 }, .{ 48, 5 }, .{ 24, 10 }, .{ 128, 2 }, .{ 128, 2 }, .{ 16, 16 }, .{ 132, 2 }, .{ 136, 2 }, .{ 68, 4 }, .{ 16, 17 },
};

pub const srs_bw_table2 = [_][2]u32{
    .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 2 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 3 }, .{ 4, 1 }, .{ 8, 2 }, .{ 4, 3 }, .{ 4, 5 }, .{ 8, 2 }, .{ 12, 2 }, .{ 4, 1 }, .{ 4, 7 }, .{ 4, 5 }, .{ 16, 2 }, .{ 12, 2 }, .{ 12, 3 }, .{ 4, 1 }, .{ 20, 2 }, .{ 4, 11 }, .{ 16, 2 }, .{ 24, 2 }, .{ 4, 13 }, .{ 28, 2 }, .{ 20, 3 }, .{ 8, 5 }, .{ 12, 2 }, .{ 32, 2 }, .{ 16, 4 }, .{ 8, 2 }, .{ 4, 11 }, .{ 4, 17 }, .{ 36, 2 }, .{ 24, 2 }, .{ 16, 3 }, .{ 8, 2 }, .{ 4, 19 }, .{ 40, 2 }, .{ 20, 4 }, .{ 16, 2 }, .{ 28, 3 }, .{ 44, 2 }, .{ 4, 23 }, .{ 48, 2 }, .{ 24, 4 }, .{ 16, 4 }, .{ 8, 3 }, .{ 52, 2 }, .{ 36, 3 }, .{ 56, 2 }, .{ 60, 2 }, .{ 20, 4 }, .{ 16, 3 }, .{ 12, 2 }, .{ 64, 2 }, .{ 32, 4 }, .{ 8, 2 }, .{ 44, 3 }, .{ 68, 2 }, .{ 4, 17 }, .{ 8, 2 },
};

pub const srs_bw_table3 = [_][2]u32{
    .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 2 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 2 }, .{ 4, 3 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 4 }, .{ 4, 3 }, .{ 4, 3 }, .{ 4, 1 }, .{ 4, 5 }, .{ 4, 1 }, .{ 4, 4 }, .{ 4, 6 }, .{ 4, 1 }, .{ 4, 7 }, .{ 4, 5 }, .{ 4, 2 }, .{ 4, 3 }, .{ 4, 8 }, .{ 4, 4 }, .{ 4, 2 }, .{ 4, 1 }, .{ 4, 1 }, .{ 4, 9 }, .{ 12, 2 }, .{ 4, 4 }, .{ 4, 2 }, .{ 4, 1 }, .{ 4, 10 }, .{ 4, 5 }, .{ 4, 4 }, .{ 4, 7 }, .{ 4, 11 }, .{ 4, 1 }, .{ 4, 12 }, .{ 4, 6 }, .{ 4, 4 }, .{ 4, 2 }, .{ 4, 13 }, .{ 4, 9 }, .{ 4, 14 }, .{ 4, 15 }, .{ 4, 5 }, .{ 8, 2 }, .{ 4, 3 }, .{ 4, 16 }, .{ 4, 8 }, .{ 4, 2 }, .{ 4, 11 }, .{ 4, 17 }, .{ 4, 1 }, .{ 4, 2 },
};

pub const PtrsPatternParams = extern struct {
    rnti: u32,
    dmrs_type: u32,
    dmrs_symbol_mask: u32,
    rb_begin: u32,
    rb_count: u32,
    time_start: u32,
    time_stop: u32,
    freq_density: u32,
    time_density: u32,
    re_offset: u32,
    nof_ports: u32,
};

pub const PtrsPatternResult = extern struct {
    rb_begin: u32,
    rb_end: u32,
    rb_stride: u32,
    nof_re_offsets: u32,
    re_offset: [6]u8,
    symbol_mask: u32,
};

pub const ptrs_k_re_ref_type1 = [4][4]u8{
    .{ 0, 2, 1, 3 },
    .{ 2, 4, 3, 5 },
    .{ 6, 8, 7, 9 },
    .{ 8, 10, 9, 11 },
};
pub const ptrs_k_re_ref_type2 = [4][6]u8{
    .{ 0, 1, 2, 3, 4, 5 },
    .{ 1, 6, 3, 8, 5, 10 },
    .{ 6, 7, 8, 9, 10, 11 },
    .{ 7, 0, 9, 2, 11, 4 },
};

pub export fn srsran_ran_zig_get_ptrs_pattern(
    params: ?*const PtrsPatternParams,
    out_opt: ?*PtrsPatternResult,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{
        .rb_begin = 0,
        .rb_end = 0,
        .rb_stride = 0,
        .nof_re_offsets = 0,
        .re_offset = [_]u8{ 0, 0, 0, 0, 0, 0 },
        .symbol_mask = 0,
    };
    if (p.dmrs_type != 1 and p.dmrs_type != 2) return 0;
    if (p.re_offset > 3) return 0;
    if (p.freq_density != 2 and p.freq_density != 4) return 0;
    if (p.time_density != 1 and p.time_density != 2 and p.time_density != 4) return 0;
    if (p.rb_count == 0) return 0;

    const max_ports: u32 = if (p.dmrs_type == 1) 4 else 6;
    if (p.nof_ports == 0 or p.nof_ports > max_ports) return 0;
    const row: []const u8 = if (p.dmrs_type == 1)
        ptrs_k_re_ref_type1[p.re_offset][0..]
    else
        ptrs_k_re_ref_type2[p.re_offset][0..];
    var k: u32 = 0;
    while (k < p.nof_ports) : (k += 1) out.re_offset[k] = row[k];
    out.nof_re_offsets = p.nof_ports;

    var k_rb_ref: u32 = p.rnti % p.freq_density;
    if (p.rb_count % p.freq_density != 0) {
        k_rb_ref = p.rnti % (p.rb_count % p.freq_density);
    }
    out.rb_begin = k_rb_ref + p.rb_begin;
    out.rb_end = p.rb_begin + p.rb_count;
    out.rb_stride = p.freq_density;

    const l_ptrs: i32 = @intCast(p.time_density);
    const stop: i32 = @intCast(p.time_stop);
    var i: i32 = 0;
    var l_ref: i32 = @intCast(p.time_start);
    var symbol_mask: u32 = 0;
    while (l_ref + i * l_ptrs < stop) {
        const startpos: i32 = @max(l_ref + (i - 1) * l_ptrs + 1, l_ref);
        const endpos: i32 = l_ref + i * l_ptrs;
        var dmrs_pos: i32 = -1;
        var pos: i32 = endpos;
        while (pos >= startpos) : (pos -= 1) {
            if (pos >= 0 and pos < 32 and ((p.dmrs_symbol_mask >> @intCast(pos)) & 1) != 0) {
                dmrs_pos = pos;
                break;
            }
        }
        if (dmrs_pos >= 0) {
            i = 1;
            l_ref = dmrs_pos;
            continue;
        }
        const sym: i32 = l_ref + i * l_ptrs;
        if (sym < 0 or sym >= 32) return 0;
        symbol_mask |= @as(u32, 1) << @intCast(sym);
        i += 1;
    }
    out.symbol_mask = symbol_mask;
    return 1;
}
