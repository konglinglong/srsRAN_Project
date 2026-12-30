// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of FAPI validation and ABI layout helpers (M5).

const std = @import("std");

pub const DlSsbFields = extern struct {
    phys_cell_id: u32,
    beta_pss_profile_nr: u32,
    ssb_block_index: u32,
    ssb_subcarrier_offset: u32,
    ssb_offset_point_a: u32,
    bch_payload_is_phy_full: u32,
    dmrs_type_a_position: u32,
    case_type: u32,
    scs: u32,
    l_max: u32,
};

pub const SlotInfo = extern struct {
    sfn: u16,
    slot: u16,
};

comptime {
    if (@sizeOf(DlSsbFields) != 40) @compileError("unexpected DlSsbFields size");
    if (@alignOf(DlSsbFields) != 4) @compileError("unexpected DlSsbFields alignment");
    if (@offsetOf(DlSsbFields, "phys_cell_id") != 0) @compileError("bad offset");
    if (@offsetOf(DlSsbFields, "l_max") != 36) @compileError("bad offset");
    if (@sizeOf(SlotInfo) != 4) @compileError("unexpected SlotInfo size");
    if (@alignOf(SlotInfo) != 2) @compileError("unexpected SlotInfo alignment");
    if (@offsetOf(SlotInfo, "slot") != 2) @compileError("bad slot offset");
}

const SSB_ERR_PCI: u32 = 1 << 0;
const SSB_ERR_BETA_PSS: u32 = 1 << 1;
const SSB_ERR_BLOCK_IDX: u32 = 1 << 2;
const SSB_ERR_K_SSB: u32 = 1 << 3;
const SSB_ERR_OFFSET_A: u32 = 1 << 4;
const SSB_ERR_DMRS_POS: u32 = 1 << 5;
const SSB_ERR_CASE: u32 = 1 << 6;
const SSB_ERR_SCS: u32 = 1 << 7;
const SSB_ERR_L_MAX: u32 = 1 << 8;

fn rangeBad(value: u32, min: u32, max: u32) bool {
    return value < min or value > max;
}

pub export fn srsran_fapi_zig_validate_dl_ssb(fields_in: ?*const DlSsbFields) callconv(.c) u32 {
    const f = fields_in orelse return 0xffffffff;
    var mask: u32 = 0;
    if (rangeBad(f.phys_cell_id, 0, 1007)) mask |= SSB_ERR_PCI;
    if (rangeBad(f.beta_pss_profile_nr, 0, 1)) mask |= SSB_ERR_BETA_PSS;
    if (rangeBad(f.ssb_block_index, 0, 63)) mask |= SSB_ERR_BLOCK_IDX;
    if (rangeBad(f.ssb_subcarrier_offset, 0, 31)) mask |= SSB_ERR_K_SSB;
    if (rangeBad(f.ssb_offset_point_a, 0, 2199)) mask |= SSB_ERR_OFFSET_A;
    if (f.bch_payload_is_phy_full != 0 and rangeBad(f.dmrs_type_a_position, 0, 1)) {
        mask |= SSB_ERR_DMRS_POS;
    }
    if (rangeBad(f.case_type, 0, 4)) mask |= SSB_ERR_CASE;
    if (rangeBad(f.scs, 0, 4)) mask |= SSB_ERR_SCS;
    if (f.l_max != 4 and f.l_max != 8 and f.l_max != 64) mask |= SSB_ERR_L_MAX;
    return mask;
}

pub export fn srsran_fapi_zig_sfn_valid(sfn: u32) callconv(.c) c_int {
    return if (sfn <= 1023) 1 else 0;
}

pub export fn srsran_fapi_zig_slot_valid(slot: u32) callconv(.c) c_int {
    return if (slot <= 159) 1 else 0;
}

pub const DlPrsFields = extern struct {
    scs: u32,
    cp: u32,
    nid_prs: u32,
    comb_size: u32,
    comb_offset: u32,
    num_symbols: u32,
    first_symbol: u32,
    num_rbs: u32,
    start_rb: u32,
    power_offset_div1000: i32,
    has_power_offset: u32,
};

comptime {
    if (@sizeOf(DlPrsFields) != 44) @compileError("unexpected DlPrsFields size");
    if (@alignOf(DlPrsFields) != 4) @compileError("unexpected DlPrsFields alignment");
    if (@offsetOf(DlPrsFields, "has_power_offset") != 40) @compileError("bad DlPrsFields offset");
}

fn isPrsCombOrSym(v: u32) bool {
    return v == 2 or v == 4 or v == 6 or v == 12;
}

pub export fn srsran_fapi_zig_validate_dl_prs(fields_in: ?*const DlPrsFields) callconv(.c) u32 {
    const f = fields_in orelse return 0xffffffff;
    var mask: u32 = 0;
    if (rangeBad(f.scs, 0, 4)) mask |= 1 << 0;
    if (rangeBad(f.cp, 0, 1)) mask |= 1 << 1;
    if (rangeBad(f.nid_prs, 0, 4095)) mask |= 1 << 2;
    if (!isPrsCombOrSym(f.comb_size)) mask |= 1 << 3;
    if (f.comb_size == 0) {
        // Original C++ unsigned comb_size - 1 wraps to UINT_MAX and accepts any offset; preserve behavior.
    } else if (f.comb_offset > f.comb_size - 1) {
        mask |= 1 << 4;
    }
    if (!isPrsCombOrSym(f.num_symbols)) mask |= 1 << 5;
    if (rangeBad(f.first_symbol, 0, 12)) mask |= 1 << 6;
    if (f.num_rbs == 0 or (f.num_rbs % 4) != 0 or rangeBad(f.num_rbs, 24, 272)) mask |= 1 << 7;
    if (rangeBad(f.start_rb, 0, 2176)) mask |= 1 << 8;
    if (f.has_power_offset != 0 and (f.power_offset_div1000 < -32767 or f.power_offset_div1000 > 32767)) {
        mask |= 1 << 9;
    }
    return mask;
}

pub export fn srsran_fapi_zig_beta_pss_to_float(beta_pss_profile_nr: u8) callconv(.c) f32 {
    return switch (beta_pss_profile_nr) {
        0 => 0.0,
        1 => 3.0,
        else => 0.0,
    };
}

pub export fn srsran_fapi_zig_epre_to_beta_pss_profile(epre: u8) callconv(.c) u8 {
    return switch (epre) {
        0 => 0,
        1 => 1,
        else => 0,
    };
}

pub export fn srsran_fapi_zig_pdsch_four_port_precoding_matrix_index(
    i_1_1: c_uint,
    i_1_3: c_uint,
    i_2: c_uint,
) callconv(.c) c_uint {
    const max_i_1_3: c_uint = 2;
    const max_i_2: c_uint = 4;
    return max_i_2 * max_i_1_3 * i_1_1 + max_i_2 * i_1_3 + i_2;
}

pub export fn srsran_fapi_zig_uci_part2_correspondence_index(
    nof_csi_resources: c_uint,
    pmi_codebook: c_uint,
    ri_restriction: c_uint,
    quantities: c_uint,
) callconv(.c) c_uint {
    const max_ri: c_uint = 16;
    const max_csi_res: c_uint = 1;
    const max_codebooks: c_uint = 6;
    return (max_ri * max_csi_res * max_codebooks * quantities) +
        (max_csi_res * max_codebooks * ri_restriction) +
        (max_csi_res * pmi_codebook) + nof_csi_resources;
}

pub export fn srsran_fapi_zig_in_range_i64(value: i64, min: i64, max: i64) callconv(.c) c_int {
    return if (min <= value and value <= max) 1 else 0;
}

pub export fn srsran_fapi_zig_equal_i64(expected: i64, value: i64) callconv(.c) c_int {
    return if (expected == value) 1 else 0;
}

pub const PrachPhyContext = extern struct {
    sfn: u32,
    slot: u32,
    sector: u32,
    format: u32,
    nof_td_occasions: u32,
    nof_fd_occasions: u32,
    start_symbol: u32,
    start_preamble_index: u32,
    nof_preamble_indices: u32,
    pusch_scs: u32,
    restricted_set: u32,
    nof_prb_ul_grid: u32,
    rb_offset: u32,
    root_sequence_index: u32,
    zero_correlation_zone: u32,
};
comptime {
    if (@sizeOf(PrachPhyContext) != 60) @compileError("unexpected PrachPhyContext size");
}

pub export fn srsran_fapi_zig_convert_prach_fapi_to_phy(
    in_opt: ?*const PrachPhyContext,
    out_opt: ?*PrachPhyContext,
) callconv(.c) void {
    const in = in_opt orelse return;
    const out = out_opt orelse return;
    out.* = in.*;
}

pub export fn srsran_fapi_zig_convert_prach_mac_to_fapi(
    pci: u32,
    format: u32,
    is_long_preamble: c_int,
    nof_prach_occasions: u32,
    index_fd_ra: u32,
    start_symbol: u32,
    nof_cs: u32,
    nof_fd_ra: u32,
    start_preamble_index: u32,
    nof_preamble_indices: u32,
    out_nof_occasions: ?*u32,
    out_format: ?*u32,
    out_index_fd_ra: ?*u32,
    out_start_symbol: ?*u32,
    out_nof_cs: ?*u32,
    out_nof_fd_ra: ?*u32,
    out_start_preamble_index: ?*u32,
    out_nof_preamble_indices: ?*u32,
) callconv(.c) void {
    _ = pci;
    if (out_nof_occasions) |p| p.* = if (is_long_preamble != 0) 1 else nof_prach_occasions;
    if (out_format) |p| p.* = format;
    if (out_index_fd_ra) |p| p.* = index_fd_ra;
    if (out_start_symbol) |p| p.* = start_symbol;
    if (out_nof_cs) |p| p.* = nof_cs;
    if (out_nof_fd_ra) |p| p.* = nof_fd_ra;
    if (out_start_preamble_index) |p| p.* = start_preamble_index;
    if (out_nof_preamble_indices) |p| p.* = nof_preamble_indices;
}
