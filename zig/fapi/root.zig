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

pub const CsiRsPhyConfig = extern struct {
    sfn: u32,
    slot: u32,
    scs: u32,
    cp: u32,
    start_rb: u32,
    nof_rb: u32,
    cell_bandwidth_prb: u32,
    row: u32,
    freq_mask: u32,
    k_ref_count: u32,
    k_ref: [8]u32,
    symbol_l0: u32,
    symbol_l1: u32,
    cdm: u32,
    freq_density: u32,
    scrambling_id: u32,
    power_control_offset_ss: u32,
    amplitude_db: i32,
    nof_ports: u32,
};
comptime {
    if (@sizeOf(CsiRsPhyConfig) != 104) @compileError("unexpected CsiRsPhyConfig size");
}

pub export fn srsran_fapi_zig_convert_csi_rs_fapi_to_phy(
    in_opt: ?*const CsiRsPhyConfig,
    out_opt: ?*CsiRsPhyConfig,
) callconv(.c) void {
    const in = in_opt orelse return;
    const out = out_opt orelse return;
    out.* = in.*;
    if (in.start_rb >= in.cell_bandwidth_prb) {
        out.nof_rb = 0;
    } else {
        const remaining = in.cell_bandwidth_prb - in.start_rb;
        out.nof_rb = @min(in.nof_rb, remaining);
    }
    out.nof_ports = switch (in.row) {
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
    out.amplitude_db = switch (in.power_control_offset_ss) {
        0 => -3,
        1 => 0,
        2 => 3,
        else => 6,
    };
    out.k_ref_count = 0;
    for (&out.k_ref) |*k| k.* = 0;
    const scale: u32 = if (in.row == 1 or in.row == 2) 1 else if (in.row == 4) 4 else 2;
    var bit: u32 = 0;
    while (bit < 12) : (bit += 1) {
        if ((in.freq_mask & (@as(u32, 1) << @as(u5, @intCast(bit)))) != 0) {
            if (out.k_ref_count < 8) {
                out.k_ref[out.k_ref_count] = scale * bit;
                out.k_ref_count += 1;
            }
        }
    }
}

pub const SsbPhyConfig = extern struct {
    sfn: u32,
    slot: u32,
    scs: u32,
    phys_cell_id: u32,
    ssb_idx: u32,
    l_max: u32,
    subcarrier_offset: u32,
    offset_pointA: u32,
    pattern_case: u32,
    common_scs: u32,
    beta_pss: f32,
};
comptime {
    if (@sizeOf(SsbPhyConfig) != 44) @compileError("unexpected SsbPhyConfig size");
}

pub export fn srsran_fapi_zig_convert_ssb_fapi_to_phy(
    in_opt: ?*const SsbPhyConfig,
    out_opt: ?*SsbPhyConfig,
) callconv(.c) void {
    const in = in_opt orelse return;
    const out = out_opt orelse return;
    out.* = in.*;
    if (in.beta_pss == 1.0) {
        out.beta_pss = 3.0;
    } else if (in.beta_pss == 0.0) {
        out.beta_pss = 0.0;
    } else {
        out.beta_pss = 0.0;
    }
}

pub const PdschPhyConfig = extern struct {
    sfn: u32,
    slot: u32,
    scs: u32,
    rnti: u32,
    bwp_size: u32,
    bwp_start: u32,
    cp: u32,
    nid_pdsch: u32,
    nof_codewords: u32,
    cw_mod_order: [2]u32,
    cw_rv: [2]u32,
    dl_dmrs_symb_pos: u32,
    ref_point: u32,
    dmrs_type: u32,
    scrambling_id: u32,
    nscid: u32,
    nof_cdm_groups_without_data: u32,
    start_symbol_index: u32,
    nof_symbols: u32,
    resource_alloc: u32,
    rb_start: u32,
    rb_size: u32,
    vrb_to_prb_mapping: u32,
    rb_bitmap: [36]u8,
    coreset_start_point: u32,
    initial_dl_bwp_size: u32,
    trans_type: u32,
    power_kind: u32,
    power_control_offset_ss: u32,
    power_control_offset_profile_nr: i32,
    dmrs_power_offset_sss_db: f32,
    data_power_offset_sss_db: f32,
    ldpc_base_graph: u32,
    tb_size_lbrm_bytes: u32,
    out_n_scid: u32,
    out_ref_point: u32,
    out_dmrs_type: u32,
    out_cw_modulation: [2]u32,
    out_power_valid: u32,
    out_ratio_pdsch_data_to_sss_db: f32,
    out_ratio_pdsch_dmrs_to_sss_db: f32,
    out_rb_bitmap_words: [9]u32,
    out_vrb_kind: u32,
    out_n_start_coreset: u32,
    out_n_bwp_i_start: u32,
    out_n_bwp_i_size: u32,
    out_n_bwp_init_size: u32,
    out_l_i: u32,
};
comptime {
    if (@sizeOf(PdschPhyConfig) != 268) @compileError("unexpected PdschPhyConfig size");
}

fn schToDmrsRatioDb(nof_cdm_groups_without_data: u32) f32 {
    return switch (nof_cdm_groups_without_data) {
        1 => 0.0,
        2 => -3.0,
        3 => -4.77,
        else => std.math.nan(f32),
    };
}

fn powerControlOffsetSsDb(value: u32) f32 {
    return switch (value) {
        0 => -3.0,
        1 => 0.0,
        2 => 3.0,
        else => 6.0,
    };
}

pub export fn srsran_fapi_zig_convert_pdsch_fapi_to_phy(
    in_opt: ?*const PdschPhyConfig,
    out_opt: ?*PdschPhyConfig,
) callconv(.c) void {
    const in = in_opt orelse return;
    const out = out_opt orelse return;
    out.* = in.*;
    out.out_n_scid = if (in.nscid == 1) 1 else 0;
    out.out_ref_point = if (in.ref_point == 0) 0 else 1;
    out.out_dmrs_type = if (in.dmrs_type == 0) 0 else 1;
    for (0..2) |i| {
        out.out_cw_modulation[i] = in.cw_mod_order[i];
    }
    if (in.power_kind == 0) {
        const data = powerControlOffsetSsDb(in.power_control_offset_ss) +
            @as(f32, @floatFromInt(in.power_control_offset_profile_nr));
        out.out_power_valid = 1;
        out.out_ratio_pdsch_data_to_sss_db = data;
        out.out_ratio_pdsch_dmrs_to_sss_db = data + schToDmrsRatioDb(in.nof_cdm_groups_without_data);
    } else if (in.power_kind == 1) {
        out.out_power_valid = 1;
        out.out_ratio_pdsch_dmrs_to_sss_db = in.dmrs_power_offset_sss_db;
        out.out_ratio_pdsch_data_to_sss_db = in.data_power_offset_sss_db;
    } else {
        out.out_power_valid = 0;
        out.out_ratio_pdsch_dmrs_to_sss_db = 0.0;
        out.out_ratio_pdsch_data_to_sss_db = 0.0;
    }

    for (&out.out_rb_bitmap_words) |*w| w.* = 0;
    const bwp_bits = @min(in.bwp_size, 288);
    var vrb: u32 = 0;
    while (vrb < bwp_bits) : (vrb += 1) {
        const byte = in.rb_bitmap[vrb / 8];
        if (((byte >> @as(u3, @intCast(vrb % 8))) & 1) != 0) {
            out.out_rb_bitmap_words[vrb / 32] |= @as(u32, 1) << @as(u5, @intCast(vrb % 32));
        }
    }

    out.out_n_bwp_i_start = in.bwp_start;
    out.out_n_bwp_i_size = in.bwp_size;
    out.out_n_start_coreset = in.coreset_start_point -% in.bwp_start;
    out.out_n_bwp_init_size = in.initial_dl_bwp_size;
    out.out_l_i = switch (in.vrb_to_prb_mapping) {
        1 => 2,
        2 => 4,
        else => 0,
    };
    out.out_vrb_kind = switch (in.trans_type) {
        0 => 0,
        2 => 1,
        3 => 2,
        4 => 3,
        5 => 4,
        else => 5,
    };
}

pub export fn srsran_fapi_zig_pdsch_mac_trans_type(
    coreset_id_is_zero: u32,
    ss_type: u32,
    is_interleaved: u32,
    is_dci_1_0: u32,
    coreset0_configured: u32,
) callconv(.c) u32 {
    const is_common = ss_type != 5; // search_space_set_type::ue_specific == 5.
    if (is_interleaved == 0) {
        if (is_dci_1_0 != 0 and is_common) return 0; // non_interleaved_common_ss
        return 1; // non_interleaved_other
    }
    if (coreset_id_is_zero != 0 and is_common and is_dci_1_0 != 0) {
        if (ss_type == 0) return 2; // interleaved_common_type0_coreset0
        return if (coreset0_configured != 0) 3 else 4;
    }
    return 5; // interleaved_other
}

pub export fn srsran_fapi_zig_pdsch_mac_coreset_params(
    trans_type: u32,
    coreset_start_crb: u32,
    coreset0_len: u32,
    bwp_len: u32,
    is_coreset0_config: u32,
    out_coreset_start: ?*u32,
    out_initial_dl_bwp_size: ?*u32,
) callconv(.c) void {
    var coreset_start: u32 = 0;
    var initial_dl_bwp_size: u32 = 0;
    switch (trans_type) {
        0, 3, 4 => coreset_start = coreset_start_crb,
        else => {},
    }
    switch (trans_type) {
        3, 4 => initial_dl_bwp_size = if (is_coreset0_config != 0) coreset0_len else bwp_len,
        else => {},
    }
    if (out_coreset_start) |p| p.* = coreset_start;
    if (out_initial_dl_bwp_size) |p| p.* = initial_dl_bwp_size;
}

pub export fn srsran_fapi_zig_vrb_mapping_mac_to_fapi(vrb_mapping: u32) callconv(.c) u32 {
    return switch (vrb_mapping) {
        2 => 1, // interleaved_n2 -> interleaved_rb_size2
        4 => 2, // interleaved_n4 -> interleaved_rb_size4
        else => 0, // non_interleaved
    };
}

pub export fn srsran_fapi_zig_pack_rbg_bitmap(
    rbg_bitmap: u64,
    count: u32,
    out_opt: ?[*]u8,
    out_bytes: u32,
) callconv(.c) void {
    const out = out_opt orelse return;
    var b: u32 = 0;
    while (b < out_bytes) : (b += 1) out[b] = 0;
    const max_bits = out_bytes * 8;
    const n = @min(count, max_bits);
    var i: u32 = 0;
    while (i < n) : (i += 1) {
        if (((rbg_bitmap >> @as(u6, @intCast(i))) & 1) != 0) {
            out[i / 8] |= @as(u8, 1) << @as(u3, @intCast(i % 8));
        }
    }
}

pub export fn srsran_fapi_zig_bits_per_symbol(modulation: u32) callconv(.c) u32 {
    return if (modulation == 0) 1 else modulation;
}

pub export fn srsran_fapi_zig_ldpc_base_graph(code_rate: f32, tb_bits: u64) callconv(.c) u32 {
    if (tb_bits <= 292 or code_rate <= 0.25 or (tb_bits <= 3824 and code_rate <= 0.67)) return 2;
    return 1;
}

pub export fn srsran_fapi_zig_power_offset_ss_from_db(db: i32) callconv(.c) u32 {
    return switch (db) {
        -3 => 0,
        0 => 1,
        3 => 2,
        6 => 3,
        else => 1,
    };
}

pub const PuschPhyConfig = extern struct {
    sfn: u32,
    slot: u32,
    scs: u32,
    rnti: u32,
    bwp_start: u32,
    bwp_size: u32,
    cp: u32,
    qam_mod_order: u32,
    target_code_rate_tenths: u32,
    nid_pusch: u32,
    num_layers: u32,
    ul_dmrs_symb_pos: u32,
    transform_precoding: u32,
    pusch_dmrs_identity: u32,
    dmrs_type: u32,
    pusch_dmrs_scrambling_id: u32,
    nscid: u32,
    num_dmrs_cdm_grps_no_data: u32,
    start_symbol_index: u32,
    nr_of_symbols: u32,
    tb_size_lbrm_bytes: u32,
    tx_direct_current_location: u32,
    resource_alloc: u32,
    rb_start: u32,
    rb_size: u32,
    rb_bitmap: [36]u8,
    pusch_data_present: u32,
    rv_index: u32,
    ldpc_base_graph: u32,
    new_data: u32,
    harq_process_id: u32,
    tb_size: u32,
    uci_present: u32,
    harq_ack_bit_length: u32,
    csi_part1_bit_length: u32,
    alpha_scaling: u32,
    flags_csi_part2: u32,
    out_modulation: u32,
    out_target_code_rate: f32,
    out_dmrs_kind: u32,
    out_dmrs_type: u32,
    out_n_scid: u32,
    out_has_dc_position: u32,
    out_dc_position: u32,
    out_rb_bitmap_words: [9]u32,
    out_codeword_present: u32,
    out_rv: u32,
    out_ldpc_base_graph: u32,
    out_new_data: u32,
    out_harq_process_id: u32,
    out_tb_size: u32,
    out_uci_present: u32,
    out_nof_harq_ack: u32,
    out_nof_csi_part1: u32,
    out_alpha_scaling: f32,
    out_csi_part2_present: u32,
};
comptime {
    if (@sizeOf(PuschPhyConfig) != 288) @compileError("unexpected PuschPhyConfig size");
}

pub export fn srsran_fapi_zig_alpha_scaling_to_float(alpha_scaling: u32) callconv(.c) f32 {
    return switch (alpha_scaling) {
        0 => 0.5,
        1 => 0.65,
        2 => 0.8,
        else => 1.0,
    };
}

pub export fn srsran_fapi_zig_uci_part2_map_scope(scope: u32) callconv(.c) u32 {
    return if (scope == 1) 1 else 0;
}

pub export fn srsran_fapi_zig_convert_pusch_fapi_to_phy(
    in_opt: ?*const PuschPhyConfig,
    out_opt: ?*PuschPhyConfig,
) callconv(.c) void {
    const in = in_opt orelse return;
    const out = out_opt orelse return;
    out.* = in.*;
    out.out_modulation = in.qam_mod_order;
    out.out_target_code_rate = @as(f32, @floatFromInt(in.target_code_rate_tenths)) * 0.1;
    out.out_dmrs_kind = if (in.transform_precoding != 0) 0 else 1;
    out.out_dmrs_type = if (in.dmrs_type == 0) 0 else 1;
    out.out_n_scid = if (in.nscid == 1) 1 else 0;
    if (in.tx_direct_current_location < 3300) {
        out.out_has_dc_position = 1;
        out.out_dc_position = in.tx_direct_current_location;
    } else {
        out.out_has_dc_position = 0;
        out.out_dc_position = 0;
    }
    for (&out.out_rb_bitmap_words) |*w| w.* = 0;
    const bwp_bits = @min(in.bwp_size, 288);
    var vrb: u32 = 0;
    while (vrb < bwp_bits) : (vrb += 1) {
        const byte = in.rb_bitmap[vrb / 8];
        if (((byte >> @as(u3, @intCast(vrb % 8))) & 1) != 0) {
            out.out_rb_bitmap_words[vrb / 32] |= @as(u32, 1) << @as(u5, @intCast(vrb % 32));
        }
    }
    out.out_codeword_present = if (in.pusch_data_present != 0) 1 else 0;
    if (out.out_codeword_present != 0) {
        out.out_rv = in.rv_index;
        out.out_ldpc_base_graph = in.ldpc_base_graph;
        out.out_new_data = if (in.new_data != 0) 1 else 0;
        out.out_harq_process_id = in.harq_process_id;
        out.out_tb_size = in.tb_size;
    } else {
        out.out_rv = 0;
        out.out_ldpc_base_graph = 0;
        out.out_new_data = 0;
        out.out_harq_process_id = 0;
        out.out_tb_size = 0;
    }
    out.out_uci_present = if (in.uci_present != 0) 1 else 0;
    if (out.out_uci_present != 0) {
        out.out_nof_harq_ack = in.harq_ack_bit_length;
        out.out_nof_csi_part1 = in.csi_part1_bit_length;
        out.out_alpha_scaling = srsran_fapi_zig_alpha_scaling_to_float(in.alpha_scaling);
        out.out_csi_part2_present = if (in.flags_csi_part2 != 0) 1 else 0;
    } else {
        out.out_nof_harq_ack = 0;
        out.out_nof_csi_part1 = 0;
        out.out_alpha_scaling = 0.0;
        out.out_csi_part2_present = 0;
    }
}

pub const PucchPhyConfig = extern struct {
    sfn: u32,
    slot: u32,
    scs: u32,
    rnti: u32,
    bwp_size: u32,
    bwp_start: u32,
    cp: u32,
    format_type: u32,
    prb_start: u32,
    prb_size: u32,
    start_symbol_index: u32,
    nr_of_symbols: u32,
    intra_slot_frequency_hopping: u32,
    second_hop_prb: u32,
    nid_pucch_hopping: u32,
    initial_cyclic_shift: u32,
    nid_pucch_scrambling: u32,
    time_domain_occ_index: u32,
    nid0_pucch_dmrs_scrambling: u32,
    sr_bit_len: u32,
    bit_len_harq: u32,
    csi_part1_bit_length: u32,
    add_dmrs_flag: u32,
    pi2_bpsk: u32,
    pre_dft_occ_idx: u32,
    pre_dft_occ_len: u32,
    out_format: u32,
    out_second_hop_present: u32,
    out_second_hop_prb: u32,
    out_sr_opportunity: u32,
    out_context_has_f0_f1: u32,
    out_n_id: u32,
    out_n_id_0: u32,
    out_n_id_hopping: u32,
    out_n_id_scrambling: u32,
    out_nof_harq_ack: u32,
    out_nof_sr: u32,
    out_nof_csi_part1: u32,
    out_nof_csi_part2: u32,
    out_initial_cyclic_shift: u32,
    out_nof_symbols: u32,
    out_start_symbol_index: u32,
    out_time_domain_occ: u32,
    out_additional_dmrs: u32,
    out_pi2_bpsk: u32,
    out_occ_index: u32,
    out_occ_length: u32,
};
comptime {
    if (@sizeOf(PucchPhyConfig) != 188) @compileError("unexpected PucchPhyConfig size");
}

pub export fn srsran_fapi_zig_convert_pucch_fapi_to_phy(
    in_opt: ?*const PucchPhyConfig,
    out_opt: ?*PucchPhyConfig,
) callconv(.c) void {
    const in = in_opt orelse return;
    const out = out_opt orelse return;
    out.* = in.*;
    const fmt = in.format_type;
    out.out_format = fmt;
    out.out_second_hop_present = if (in.intra_slot_frequency_hopping != 0) 1 else 0;
    out.out_second_hop_prb = in.second_hop_prb;
    out.out_sr_opportunity = if (in.sr_bit_len == 1) 1 else 0;
    out.out_context_has_f0_f1 = if (fmt == 0 or fmt == 1) 1 else 0;
    out.out_n_id = switch (fmt) {
        0, 1, 3, 4 => in.nid_pucch_hopping,
        2 => in.nid_pucch_scrambling,
        else => 0,
    };
    out.out_n_id_0 = if (fmt == 2) in.nid0_pucch_dmrs_scrambling else 0;
    out.out_n_id_hopping = in.nid_pucch_hopping;
    out.out_n_id_scrambling = in.nid_pucch_scrambling;
    out.out_nof_harq_ack = in.bit_len_harq;
    out.out_nof_sr = in.sr_bit_len;
    out.out_nof_csi_part1 = if (fmt >= 2) in.csi_part1_bit_length else 0;
    out.out_nof_csi_part2 = 0;
    out.out_initial_cyclic_shift = in.initial_cyclic_shift;
    out.out_nof_symbols = in.nr_of_symbols;
    out.out_start_symbol_index = in.start_symbol_index;
    out.out_time_domain_occ = in.time_domain_occ_index;
    out.out_additional_dmrs = if (fmt == 3 or fmt == 4) (if (in.add_dmrs_flag != 0) @as(u32, 1) else 0) else 0;
    out.out_pi2_bpsk = if (fmt == 3 or fmt == 4) (if (in.pi2_bpsk != 0) @as(u32, 1) else 0) else 0;
    out.out_occ_index = if (fmt == 4) in.pre_dft_occ_idx else 0;
    out.out_occ_length = if (fmt == 4) in.pre_dft_occ_len else 0;
}

pub const PucchMacConfig = extern struct {
    format_type: u32,
    sr_bits: u32,
    harq_ack_nof_bits: u32,
    csi_part1_nof_bits: u32,
    second_hop_start: u32,
    second_hop_length: u32,
    f4_orthog_seq_idx: u32,
    out_intra_slot_frequency_hopping: u32,
    out_second_hop_prb: u32,
    out_sr_bits: u32,
    out_m0: u32,
};
comptime {
    if (@sizeOf(PucchMacConfig) != 44) @compileError("unexpected PucchMacConfig size");
}

pub export fn srsran_fapi_zig_convert_pucch_mac_to_fapi(
    in_opt: ?*const PucchMacConfig,
    out_opt: ?*PucchMacConfig,
) callconv(.c) void {
    const in = in_opt orelse return;
    const out = out_opt orelse return;
    out.* = in.*;
    out.out_intra_slot_frequency_hopping = if (in.second_hop_length != 0) 1 else 0;
    out.out_second_hop_prb = in.second_hop_start;
    out.out_sr_bits = switch (in.sr_bits) {
        0 => 0,
        1 => 1,
        2 => 2,
        3 => 3,
        4 => 4,
        else => 0,
    };
    if (in.format_type == 4) {
        out.out_m0 = switch (in.f4_orthog_seq_idx) {
            0 => 0,
            1 => 6,
            2 => 3,
            3 => 9,
            else => 0,
        };
    } else {
        out.out_m0 = 0;
    }
}
pub const srsran_fapi_zig_p4_decorator_mode = @import("p4.zig").srsran_fapi_zig_p4_decorator_mode;
pub const srsran_fapi_zig_p4_ptr_valid = @import("p4.zig").srsran_fapi_zig_p4_ptr_valid;
pub const srsran_fapi_zig_p4_factory_enabled = @import("p4.zig").srsran_fapi_zig_p4_factory_enabled;
pub const srsran_fapi_zig_p4_nonzero_u32 = @import("p4.zig").srsran_fapi_zig_p4_nonzero_u32;
pub const srsran_fapi_zig_p4_sinr_to_db = @import("p4.zig").srsran_fapi_zig_p4_sinr_to_db;
pub const srsran_fapi_zig_p4_rsrp_to_dbm = @import("p4.zig").srsran_fapi_zig_p4_rsrp_to_dbm;
pub const srsran_fapi_zig_p4_rssi_to_dbm = @import("p4.zig").srsran_fapi_zig_p4_rssi_to_dbm;
pub const srsran_fapi_zig_p4_slots_ahead_ns = @import("p4.zig").srsran_fapi_zig_p4_slots_ahead_ns;
pub const srsran_fapi_zig_p4_csi_start_rb_aligned = @import("p4.zig").srsran_fapi_zig_p4_csi_start_rb_aligned;
pub const srsran_fapi_zig_p4_reg_bundle_size_valid = @import("p4.zig").srsran_fapi_zig_p4_reg_bundle_size_valid;
pub const srsran_fapi_zig_p4_pdsch_dmrs_add_pos_valid = @import("p4.zig").srsran_fapi_zig_p4_pdsch_dmrs_add_pos_valid;
pub const srsran_fapi_zig_p4_or_flags = @import("p4.zig").srsran_fapi_zig_p4_or_flags;
pub const srsran_fapi_zig_p4_prach_start_preamble_linked = @import("p4.zig").srsran_fapi_zig_p4_prach_start_preamble_linked;
pub const srsran_fapi_zig_p4_pusch_dmrs_symbols_valid = @import("p4.zig").srsran_fapi_zig_p4_pusch_dmrs_symbols_valid;
pub const srsran_fapi_zig_p4_srs_comb_size_valid = @import("p4.zig").srsran_fapi_zig_p4_srs_comb_size_valid;
pub const srsran_fapi_zig_p4_pdsch_cw_is_first = @import("p4.zig").srsran_fapi_zig_p4_pdsch_cw_is_first;
pub const srsran_fapi_zig_p4_csi_type_supported = @import("p4.zig").srsran_fapi_zig_p4_csi_type_supported;
pub const srsran_fapi_zig_p4_prs_power_offset_or_zero = @import("p4.zig").srsran_fapi_zig_p4_prs_power_offset_or_zero;
pub const srsran_fapi_zig_p4_precoding_ports_case = @import("p4.zig").srsran_fapi_zig_p4_precoding_ports_case;
pub const srsran_fapi_zig_p4_index_exceeds = @import("p4.zig").srsran_fapi_zig_p4_index_exceeds;
pub const srsran_fapi_zig_p4_next_offset = @import("p4.zig").srsran_fapi_zig_p4_next_offset;
pub const srsran_fapi_zig_p4_add_offset = @import("p4.zig").srsran_fapi_zig_p4_add_offset;
pub const srsran_fapi_zig_p4_ta_is_negative = @import("p4.zig").srsran_fapi_zig_p4_ta_is_negative;

comptime {
    _ = @import("p4.zig");
}
pub const srsran_fapi_zig_p4_slot_diff_above_ahead = @import("p4.zig").srsran_fapi_zig_p4_slot_diff_above_ahead;
pub const srsran_fapi_zig_p4_slot_diff_current_or_past = @import("p4.zig").srsran_fapi_zig_p4_slot_diff_current_or_past;
pub const srsran_fapi_zig_p4_eq_u32 = @import("p4.zig").srsran_fapi_zig_p4_eq_u32;
pub const srsran_fapi_zig_p4_zero_u32 = @import("p4.zig").srsran_fapi_zig_p4_zero_u32;
pub const srsran_fapi_zig_p4_div_u32 = @import("p4.zig").srsran_fapi_zig_p4_div_u32;
pub const srsran_fapi_zig_p4_snr_to_db = @import("p4.zig").srsran_fapi_zig_p4_snr_to_db;
