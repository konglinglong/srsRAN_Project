// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub export fn srsran_ran_zig_get_pusch_antenna_port_mapping_row_index(transform_precoder: u8) callconv(.c) u32 {
    if (transform_precoder != 0) return 0;
    return 2;
}

pub export fn srsran_ran_zig_get_pusch_precoding_info_row_index(tpmi: u32) callconv(.c) u32 {
    return tpmi;
}

pub const PrachPreambleInfo = extern struct {
    sequence_length: u32,
    scs: u32,
    nof_symbols: u32,
    cp_kappa: u32,
    support_restricted_sets: u8,
};

pub export fn srsran_ran_zig_get_prach_preamble_long_info(
    format: u8,
    out_opt: ?*PrachPreambleInfo,
) callconv(.c) c_int {
    const out = out_opt orelse return 0;
    out.* = .{ .sequence_length = 0, .scs = 0, .nof_symbols = 0, .cp_kappa = 0, .support_restricted_sets = 0 };
    switch (format) {
        0 => out.* = .{ .sequence_length = 839, .scs = 4, .nof_symbols = 1, .cp_kappa = 3168, .support_restricted_sets = 1 },
        1 => out.* = .{ .sequence_length = 839, .scs = 4, .nof_symbols = 2, .cp_kappa = 21024, .support_restricted_sets = 1 },
        2 => out.* = .{ .sequence_length = 839, .scs = 4, .nof_symbols = 4, .cp_kappa = 4688, .support_restricted_sets = 1 },
        3 => out.* = .{ .sequence_length = 839, .scs = 5, .nof_symbols = 4, .cp_kappa = 3168, .support_restricted_sets = 1 },
        else => return 0,
    }
    return 1;
}

pub export fn srsran_ran_zig_get_prach_preamble_short_info(
    format: u8,
    ra_scs: u8,
    last_occasion: u8,
    out_opt: ?*PrachPreambleInfo,
) callconv(.c) c_int {
    const out = out_opt orelse return 0;
    out.* = .{ .sequence_length = 0, .scs = 0, .nof_symbols = 0, .cp_kappa = 0, .support_restricted_sets = 0 };
    if (format < 4 or format >= 14) return 0;
    if (ra_scs >= 4) return 0;
    const mu: u5 = @intCast(ra_scs);
    const a1: u32 = @as(u32, 288) >> mu;
    const a2: u32 = @as(u32, 576) >> mu;
    const a3: u32 = @as(u32, 864) >> mu;
    const b1: u32 = @as(u32, 216) >> mu;
    const b2: u32 = @as(u32, 360) >> mu;
    const b3: u32 = @as(u32, 504) >> mu;
    const b4: u32 = @as(u32, 936) >> mu;
    const c0: u32 = @as(u32, 1240) >> mu;
    const c2: u32 = @as(u32, 2048) >> mu;
    const nof_symbols: u32 = switch (format) {
        4, 7, 11 => 2,
        5, 10, 12 => 4,
        6, 13 => 6,
        8 => 12,
        9 => 1,
        else => return 0,
    };
    const cp_kappa: u32 = switch (format) {
        4 => a1,
        5 => a2,
        6 => a3,
        7 => b1,
        8 => b4,
        9 => c0,
        10 => c2,
        11 => if (last_occasion != 0) b1 else a1,
        12 => if (last_occasion != 0) b2 else a2,
        13 => if (last_occasion != 0) b3 else a3,
        else => return 0,
    };
    out.* = .{
        .sequence_length = 139,
        .scs = ra_scs,
        .nof_symbols = nof_symbols,
        .cp_kappa = cp_kappa,
        .support_restricted_sets = 0,
    };
    return 1;
}

pub const PdschAntennaPortMappingData = struct {
    nof_cdm_groups_without_data: u8,
    nof_front_load_symbols: u8,
    ports: []const u8,
};

pub const PdschAntennaPortMappingRow = extern struct {
    nof_dmrs_cdm_groups_without_data: u32,
    nof_front_load_symbols: u32,
    nof_ports: u32,
    ports: [8]u8,
    row_index: u32,
    table_id: u32,
};

pub const pdsch_ant_type1_len1 = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 2 } },
};

pub const pdsch_ant_type1_len2_one_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{4} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{5} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{6} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{7} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 4, 5 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 6, 7 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 4 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 4 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 4, 5 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3, 6, 7 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 2, 4, 6 } },
};

pub const pdsch_ant_type1_len2_two_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 4 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 4, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 4, 5, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 4, 5, 6, 7 } },
};

pub const pdsch_ant_type2_len1_one_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{4} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{5} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 3, 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 2 } },
};

pub const pdsch_ant_type2_len1_two_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3, 4 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3, 4, 5 } },
};

pub const pdsch_ant_type2_len2_one_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{4} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{5} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 3, 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 2 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{2} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{3} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{4} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{5} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{6} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{7} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{8} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{9} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{10} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{11} },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 4, 5 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 6, 7 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 8, 9 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 10, 11 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 6 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3, 8 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 4, 5, 10 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 6, 7 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3, 8, 9 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 2, .ports = &[_]u8{ 4, 5, 10, 11 } },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{0} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{1} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{6} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{7} },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 1, .nof_front_load_symbols = 2, .ports = &[_]u8{ 6, 7 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 2, 3 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 6, 7 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 8, 9 } },
};

pub const pdsch_ant_type2_len2_two_cw = [_]PdschAntennaPortMappingData{
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3, 4 } },
    .{ .nof_cdm_groups_without_data = 3, .nof_front_load_symbols = 1, .ports = &[_]u8{ 0, 1, 2, 3, 4, 5 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 6 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 6, 8 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 6, 7, 8 } },
    .{ .nof_cdm_groups_without_data = 2, .nof_front_load_symbols = 2, .ports = &[_]u8{ 0, 1, 2, 3, 6, 7, 8, 9 } },
};

pub fn pdschAntennaPortMappingTableId(dmrs_cfg_type: u8, dmrs_max_len: u8, are_both_cws_enabled: bool) i32 {
    if (dmrs_cfg_type == 1 and dmrs_max_len == 1) return 0;
    if (dmrs_cfg_type == 1 and dmrs_max_len == 2) return if (are_both_cws_enabled) 2 else 1;
    if (dmrs_cfg_type == 2 and dmrs_max_len == 1) return if (are_both_cws_enabled) 4 else 3;
    if (dmrs_cfg_type == 2 and dmrs_max_len == 2) return if (are_both_cws_enabled) 6 else 5;
    return -1;
}

pub fn pdschAntennaPortMappingTable(table_id: usize) []const PdschAntennaPortMappingData {
    return switch (table_id) {
        0 => pdsch_ant_type1_len1[0..],
        1 => pdsch_ant_type1_len2_one_cw[0..],
        2 => pdsch_ant_type1_len2_two_cw[0..],
        3 => pdsch_ant_type2_len1_one_cw[0..],
        4 => pdsch_ant_type2_len1_two_cw[0..],
        5 => pdsch_ant_type2_len2_one_cw[0..],
        6 => pdsch_ant_type2_len2_two_cw[0..],
        else => unreachable,
    };
}

pub export fn srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(
    dmrs_cfg_type: u8,
    dmrs_max_len: u8,
    are_both_cws_enabled: u8,
) callconv(.c) c_int {
    const table_id = pdschAntennaPortMappingTableId(dmrs_cfg_type, dmrs_max_len, are_both_cws_enabled != 0);
    if (table_id < 0) return -1;
    return @intCast(table_id);
}

pub export fn srsran_ran_zig_select_pdsch_antenna_port_mapping(
    dmrs_cfg_type: u8,
    dmrs_max_len: u8,
    are_both_cws_enabled: u8,
    nof_layers: u32,
    nof_dl_antenna_ports: u32,
    out_opt: ?*PdschAntennaPortMappingRow,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    out.* = std.mem.zeroes(PdschAntennaPortMappingRow);
    if (nof_layers > nof_dl_antenna_ports) return 2;
    const table_id = pdschAntennaPortMappingTableId(dmrs_cfg_type, dmrs_max_len, are_both_cws_enabled != 0);
    if (table_id < 0) return 1;
    const table = pdschAntennaPortMappingTable(@intCast(table_id));
    for (table, 0..) |row, row_idx| {
        if (@as(u32, @intCast(row.ports.len)) != nof_layers) continue;
        var max_port: u8 = 0;
        for (row.ports) |port| {
            if (port > max_port) max_port = port;
        }
        if (@as(u32, max_port) < nof_dl_antenna_ports) {
            var ports: [8]u8 = @splat(0);
            for (row.ports, 0..) |port, port_idx| {
                ports[port_idx] = port;
            }
            out.* = .{
                .nof_dmrs_cdm_groups_without_data = row.nof_cdm_groups_without_data,
                .nof_front_load_symbols = row.nof_front_load_symbols,
                .nof_ports = @intCast(row.ports.len),
                .ports = ports,
                .row_index = @intCast(row_idx),
                .table_id = @intCast(table_id),
            };
            return 0;
        }
    }
    return 3;
}

pub const PrachValidationInfo = extern struct {
    format: u8,
    preamble_scs: u32,
    sequence_length: u32,
    nof_symbols: u32,
    cp_kappa: u32,
    support_restricted_sets: u8,
};

pub export fn srsran_ran_zig_prach_validation_info(
    frequency_range: u8,
    duplex_mode: u8,
    prach_config_index: u8,
    common_scs: u8,
    out_opt: ?*PrachValidationInfo,
) callconv(.c) c_int {
    const out = out_opt orelse return 0;
    out.* = .{ .format = 0, .preamble_scs = 0, .sequence_length = 0, .nof_symbols = 0, .cp_kappa = 0, .support_restricted_sets = 0 };
    var prach_cfg: root.PrachConfigurationZig = undefined;
    _ = root.srsran_ran_zig_prach_configuration_get(frequency_range, duplex_mode, prach_config_index, &prach_cfg);
    out.format = prach_cfg.format;
    var pre: PrachPreambleInfo = undefined;
    if (prach_cfg.format < 4) {
        if (srsran_ran_zig_get_prach_preamble_long_info(prach_cfg.format, &pre) == 0) return 0;
    } else {
        if (srsran_ran_zig_get_prach_preamble_short_info(prach_cfg.format, common_scs, 0, &pre) == 0) return 0;
    }
    out.preamble_scs = pre.scs;
    out.sequence_length = pre.sequence_length;
    out.nof_symbols = pre.nof_symbols;
    out.cp_kappa = pre.cp_kappa;
    out.support_restricted_sets = pre.support_restricted_sets;
    return 1;
}
