// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub const SearchSpace0Params = extern struct {
    numerology_mu: u8,
    coreset0_nof_rb: u8,
    coreset0_nof_symb: u8,
    ss0_offset: u32,
    ss0_m: f64,
    ss0_start_symbol: [2]u32,
    nof_ss0_start_symbols: u8,
};

pub const SearchSpace0Result = extern struct {
    nof_candidates: [5]u8,
    monitoring_slot_periodicity: u32,
    duration: u32,
    monitoring_slot_offset: [8]u32,
    monitoring_symbol: [8]u32,
};

pub export fn srsran_ran_zig_get_search_space0_config(
    params: ?*const SearchSpace0Params,
    out_opt: ?*SearchSpace0Result,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{
        .nof_candidates = .{ 0, 0, 0, 0, 0 },
        .monitoring_slot_periodicity = 0,
        .duration = 0,
        .monitoring_slot_offset = .{ 0, 0, 0, 0, 0, 0, 0, 0 },
        .monitoring_symbol = .{ 0, 0, 0, 0, 0, 0, 0, 0 },
    };
    if (p.numerology_mu >= 5) return 0;
    if (p.coreset0_nof_rb == 0 or p.coreset0_nof_symb == 0) return 0;
    if (p.nof_ss0_start_symbols == 0 or p.nof_ss0_start_symbols > 2) return 0;

    const nof_cces: u32 = (@as(u32, p.coreset0_nof_rb) * @as(u32, p.coreset0_nof_symb)) / 6;
    var lidx: u32 = 2;
    while (lidx < 5) : (lidx += 1) {
        out.nof_candidates[lidx] = @intCast(nof_cces / (@as(u32, 1) << @intCast(lidx)));
    }
    out.monitoring_slot_periodicity = (@as(u32, 1) << @intCast(p.numerology_mu)) * 20;
    out.duration = 2;
    var ssb_idx: u32 = 0;
    while (ssb_idx < 8) : (ssb_idx += 1) {
        out.monitoring_slot_offset[ssb_idx] = srsran_ran_zig_get_type0_pdcch_css_n0(
            @floatFromInt(p.ss0_offset),
            p.ss0_m,
            p.numerology_mu,
            ssb_idx,
        );
        out.monitoring_symbol[ssb_idx] = p.ss0_start_symbol[ssb_idx % p.nof_ss0_start_symbols];
    }
    return 1;
}

pub const PdcchCoresetParams = extern struct {
    ssb_scs: u8,
    pdcch_scs: u8,
    min_bw: u8,
    is_for_shared_spectrum: u8,
    is_40mhz_min_ch_bw_equivalent: u8,
    coreset_zero_index: u8,
    subcarrier_offset: u8,
};

pub const PdcchCoresetDescription = extern struct {
    pattern: u8,
    nof_rb_coreset: u8,
    nof_symb_coreset: u8,
    offset: i8,
};

pub const PdcchCoresetRow = struct {
    pattern: u8,
    nof_rb: u8,
    nof_symb: u8,
    offset: i32,
};

pub const pdcch_coreset_table_13_1 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 38 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 38 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 3, .offset = 38 },
};

pub const pdcch_coreset_table_13_1_a = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 10 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 10 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 16 },
};

pub const pdcch_coreset_table_13_2 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 5 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 7 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 5 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 7 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 18 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 20 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 18 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 20 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 18 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 20 },
};

pub const pdcch_coreset_table_13_3 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 6 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 3, .offset = 28 },
};

pub const pdcch_coreset_table_13_4 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 1 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 3 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 1 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 3 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 12 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 16 },
};

pub const pdcch_coreset_table_13_4_a = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 1 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 3 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 1 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 2 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 3 },
};

pub const pdcch_coreset_table_13_5 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 56 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 56 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 3, .offset = 56 },
};

pub const pdcch_coreset_table_13_6 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 3, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 28 },
};

pub const pdcch_coreset_table_13_7 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 3, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 28 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 28 },
    .{ .pattern = 1, .nof_rb = 48, .nof_symb = 1, .offset = -41 },
    .{ .pattern = 1, .nof_rb = 48, .nof_symb = 1, .offset = 49 },
    .{ .pattern = 1, .nof_rb = 96, .nof_symb = 1, .offset = -41 },
    .{ .pattern = 1, .nof_rb = 96, .nof_symb = 1, .offset = 97 },
};

pub const pdcch_coreset_table_13_8 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 24, .nof_symb = 2, .offset = 4 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 14 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 14 },
    .{ .pattern = 2, .nof_rb = 24, .nof_symb = 2, .offset = -20 },
    .{ .pattern = 2, .nof_rb = 24, .nof_symb = 2, .offset = 24 },
    .{ .pattern = 2, .nof_rb = 48, .nof_symb = 2, .offset = -20 },
    .{ .pattern = 2, .nof_rb = 48, .nof_symb = 2, .offset = 48 },
};

pub const pdcch_coreset_table_13_9 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 1, .offset = 16 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 96, .nof_symb = 2, .offset = 16 },
};

pub const pdcch_coreset_table_13_10 = [_]PdcchCoresetRow{
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 1, .offset = 8 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 0 },
    .{ .pattern = 0, .nof_rb = 48, .nof_symb = 2, .offset = 8 },
    .{ .pattern = 1, .nof_rb = 24, .nof_symb = 1, .offset = -41 },
    .{ .pattern = 1, .nof_rb = 24, .nof_symb = 1, .offset = 25 },
    .{ .pattern = 1, .nof_rb = 48, .nof_symb = 1, .offset = -41 },
    .{ .pattern = 1, .nof_rb = 48, .nof_symb = 1, .offset = 49 },
};

pub export fn srsran_ran_zig_pdcch_type0_css_coreset_get(
    params: ?*const PdcchCoresetParams,
    out_opt: ?*PdcchCoresetDescription,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{ .pattern = 3, .nof_rb_coreset = 0, .nof_symb_coreset = 0, .offset = 0 };

    var table: []const PdcchCoresetRow = &[_]PdcchCoresetRow{};
    const ssb = p.ssb_scs;
    const pdcch = p.pdcch_scs;
    const min_bw = p.min_bw;
    const shared = p.is_for_shared_spectrum != 0;
    const is_40 = min_bw == 3 or p.is_40mhz_min_ch_bw_equivalent != 0;
    const is_5_or_10 = min_bw == 0 or min_bw == 1;

    if (ssb == 1 and pdcch == 0 and is_40) {
        table = pdcch_coreset_table_13_5[0..];
    } else if (ssb == 1 and pdcch == 1 and is_40) {
        table = pdcch_coreset_table_13_6[0..];
    } else if (ssb == 0 and pdcch == 0 and shared) {
        table = pdcch_coreset_table_13_1_a[0..];
    } else if (ssb == 0 and pdcch == 0 and is_5_or_10) {
        table = pdcch_coreset_table_13_1[0..];
    } else if (ssb == 0 and pdcch == 1 and is_5_or_10) {
        table = pdcch_coreset_table_13_2[0..];
    } else if (ssb == 1 and pdcch == 0 and is_5_or_10) {
        table = pdcch_coreset_table_13_3[0..];
    } else if (ssb == 1 and pdcch == 1 and shared) {
        table = pdcch_coreset_table_13_4_a[0..];
    } else if (ssb == 1 and pdcch == 1 and is_5_or_10) {
        table = pdcch_coreset_table_13_4[0..];
    } else if (ssb == 3 and pdcch == 2) {
        table = pdcch_coreset_table_13_7[0..];
    } else if (ssb == 3 and pdcch == 3) {
        table = pdcch_coreset_table_13_8[0..];
    } else if (ssb == 4 and pdcch == 2) {
        table = pdcch_coreset_table_13_9[0..];
    } else if (ssb == 4 and pdcch == 3) {
        table = pdcch_coreset_table_13_10[0..];
    }

    if (p.coreset_zero_index < table.len) {
        const row = table[p.coreset_zero_index];
        var offset: i32 = row.offset;
        if (offset < 0 and p.subcarrier_offset != 0) {
            offset -= 1;
        }
        out.* = .{
            .pattern = row.pattern,
            .nof_rb_coreset = row.nof_rb,
            .nof_symb_coreset = row.nof_symb,
            .offset = @intCast(offset),
        };
        return 1;
    }
    return 0;
}

pub const Type0CssOccasion = extern struct {
    offset: f64,
    m: f64,
    start_symbol: [2]u32,
    nof_start_symbols: u32,
};

pub const Type0CssRow = struct {
    offset: f64,
    m: f64,
    sym0: u32,
    sym1: u32,
    count: u32,
};

pub const type0_css_table_fr1 = [16]Type0CssRow{
    .{ .offset = 0, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 0, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 2, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 2, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 5, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 5, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 7, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 7, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 0, .m = 2.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 5, .m = 2.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 0, .m = 1.0, .sym0 = 1, .sym1 = 0, .count = 1 },
    .{ .offset = 0, .m = 1.0, .sym0 = 2, .sym1 = 0, .count = 1 },
    .{ .offset = 2, .m = 1.0, .sym0 = 1, .sym1 = 0, .count = 1 },
    .{ .offset = 2, .m = 1.0, .sym0 = 2, .sym1 = 0, .count = 1 },
    .{ .offset = 5, .m = 1.0, .sym0 = 1, .sym1 = 0, .count = 1 },
    .{ .offset = 5, .m = 1.0, .sym0 = 2, .sym1 = 0, .count = 1 },
};

pub const type0_css_table_fr2 = [14]Type0CssRow{
    .{ .offset = 0, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 0, .m = 0.5, .sym0 = 0, .sym1 = 7, .count = 2 },
    .{ .offset = 2.5, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 2.5, .m = 0.5, .sym0 = 0, .sym1 = 7, .count = 2 },
    .{ .offset = 5.0, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 5.0, .m = 0.5, .sym0 = 0, .sym1 = 7, .count = 2 },
    .{ .offset = 0.0, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 2.5, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 5.0, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 7.5, .m = 1.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 7.5, .m = 0.5, .sym0 = 0, .sym1 = 7, .count = 2 },
    .{ .offset = 7.5, .m = 0.5, .sym0 = 0, .sym1 = 0xFFFFFFFF, .count = 2 },
    .{ .offset = 0.0, .m = 2.0, .sym0 = 0, .sym1 = 0, .count = 1 },
    .{ .offset = 5.0, .m = 2.0, .sym0 = 0, .sym1 = 0, .count = 1 },
};

pub export fn srsran_ran_zig_type0_css_occasions_get_pattern1(
    is_fr2: c_int,
    ss_zero_index: u8,
    nof_symb_coreset: u32,
    out_opt: ?*Type0CssOccasion,
) callconv(.c) c_int {
    const out = out_opt orelse return 0;
    out.* = .{
        .offset = 0,
        .m = 0,
        .start_symbol = .{ 0, 0 },
        .nof_start_symbols = 0,
    };
    const fr2 = is_fr2 != 0;
    const max_index: u8 = if (fr2) 13 else 15;
    if (ss_zero_index > max_index) return 0;
    const row = if (fr2) type0_css_table_fr2[ss_zero_index] else type0_css_table_fr1[ss_zero_index];
    out.offset = row.offset;
    out.m = row.m;
    out.nof_start_symbols = row.count;
    out.start_symbol[0] = row.sym0;
    if (row.count == 2) {
        out.start_symbol[1] = if (row.sym1 == 0xFFFFFFFF) nof_symb_coreset else row.sym1;
    }
    return 1;
}

pub export fn srsran_ran_zig_type0_pdcch_css_n0_is_even_frame(
    o: f64,
    m: f64,
    numerology_mu: u8,
    ssb_index: u32,
) callconv(.c) u32 {
    if (numerology_mu >= 5) return 0;
    const pow2_mu: u32 = @as(u32, 1) << @intCast(numerology_mu);
    const nof_slots_per_frame: f64 = @floatFromInt(pow2_mu * 10);
    const val = o * @as(f64, @floatFromInt(pow2_mu)) +
        @floor(@as(f64, @floatFromInt(ssb_index)) * m);
    const q: u32 = @intFromFloat(@floor(val / nof_slots_per_frame));
    return q % 2;
}

pub export fn srsran_ran_zig_get_type0_pdcch_css_n0(
    o: f64,
    m: f64,
    numerology_mu: u8,
    ssb_index: u32,
) callconv(.c) u32 {
    if (numerology_mu >= 5) return 0;
    const pow2_mu: u32 = @as(u32, 1) << @intCast(numerology_mu);
    const nof_slots: u32 = pow2_mu * 10;
    const val = o * @as(f64, @floatFromInt(pow2_mu)) +
        @floor(@as(f64, @floatFromInt(ssb_index)) * m);
    const val_u32: u32 = @intFromFloat(val);
    const mod_val: u32 = val_u32 % nof_slots;
    const is_even = srsran_ran_zig_type0_pdcch_css_n0_is_even_frame(o, m, numerology_mu, ssb_index);
    return mod_val + is_even * nof_slots;
}
