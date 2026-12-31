// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");
const dciFreqBits = root.dciFreqBits;
const srsran_ran_zig_log2_ceil = root.srsran_ran_zig_log2_ceil;

pub const DciSizeConfig = extern struct {
    dci_0_0_and_1_0_ue_ss: u32,
    dci_0_1_and_1_1_ue_ss: u32,
    dl_bwp_initial_bw: u32,
    dl_bwp_active_bw: u32,
    ul_bwp_initial_bw: u32,
    ul_bwp_active_bw: u32,
    coreset0_bw: u32,
    sul_configured: u32,
    cross_carrier_configured: u32,
    pdsch_harq_ack_dynamic: u32,
    dl_harq_process_number_field_size: u32,
    ul_harq_process_number_field_size: u32,
    nof_ul_bwp_rrc: u32,
    nof_ul_time_domain_res: u32,
    report_trigger_size: u32,
    frequency_hopping_configured: u32,
    pusch_tx_scheme_present: u32,
    pusch_tx_scheme_kind: u32,
    pusch_codebook_max_rank: u32,
    pusch_codebook_subset: u32,
    transform_precoding_enabled: u32,
    dynamic_beta_offsets: u32,
    dynamic_dual_harq_ack_cb_present: u32,
    dynamic_dual_harq_ack_cb: u32,
    pusch_res_allocation_type: u32,
    nof_ul_rb_groups_present: u32,
    nof_ul_rb_groups: u32,
    nof_srs_ports_present: u32,
    nof_srs_ports: u32,
    nof_srs_resources: u32,
    pusch_dmrs_A_type_present: u32,
    pusch_dmrs_A_type: u32,
    pusch_dmrs_A_max_len_present: u32,
    pusch_dmrs_A_max_len: u32,
    pusch_dmrs_B_type_present: u32,
    pusch_dmrs_B_type: u32,
    pusch_dmrs_B_max_len_present: u32,
    pusch_dmrs_B_max_len: u32,
    max_cbg_tb_pusch_present: u32,
    max_cbg_tb_pusch: u32,
    nof_dl_bwp_rrc: u32,
    nof_dl_time_domain_res: u32,
    nof_aperiodic_zp_csi: u32,
    nof_pdsch_ack_timings: u32,
    dynamic_prb_bundling: u32,
    rm_pattern_group1: u32,
    rm_pattern_group2: u32,
    pdsch_two_codewords: u32,
    multiple_scells: u32,
    pdsch_tci: u32,
    cbg_flush_indicator: u32,
    pdsch_res_allocation_type: u32,
    nof_dl_rb_groups_present: u32,
    nof_dl_rb_groups: u32,
    interleaved_vrb_prb_mapping_present: u32,
    interleaved_vrb_prb_mapping: u32,
    pdsch_dmrs_A_type_present: u32,
    pdsch_dmrs_A_type: u32,
    pdsch_dmrs_A_max_len_present: u32,
    pdsch_dmrs_A_max_len: u32,
    pdsch_dmrs_B_type_present: u32,
    pdsch_dmrs_B_type: u32,
    pdsch_dmrs_B_max_len_present: u32,
    pdsch_dmrs_B_max_len: u32,
    max_cbg_tb_pdsch_present: u32,
    max_cbg_tb_pdsch: u32,
};
comptime {
    if (@sizeOf(DciSizeConfig) != 264) @compileError("unexpected DciSizeConfig size");
}

pub const Dci00Size = extern struct { total: u32, frequency_resource: u32, padding_incl_ul_sul: u32 };
pub const Dci10Size = extern struct { total: u32, frequency_resource: u32, padding: u32 };
pub const Dci01Size = extern struct {
    total: u32,
    carrier_indicator: u32,
    ul_sul_indicator: u32,
    bwp_indicator: u32,
    frequency_resource: u32,
    time_resource: u32,
    harq_process_number: u32,
    freq_hopping_flag: u32,
    first_dl_assignment_idx: u32,
    second_dl_assignment_idx: u32,
    srs_resource_indicator: u32,
    precoding_info_nof_layers: u32,
    antenna_ports: u32,
    srs_request: u32,
    csi_request: u32,
    cbg_transmission_info: u32,
    ptrs_dmrs_association: u32,
    beta_offset_indicator: u32,
    dmrs_seq_initialization: u32,
    padding: u32,
};
pub const Dci11Size = extern struct {
    total: u32,
    carrier_indicator: u32,
    bwp_indicator: u32,
    harq_process_number: u32,
    frequency_resource: u32,
    time_resource: u32,
    vrb_prb_mapping: u32,
    prb_bundling_size_indicator: u32,
    rate_matching_indicator: u32,
    zp_csi_rs_trigger: u32,
    tb2_modulation_coding_scheme: u32,
    tb2_new_data_indicator: u32,
    tb2_redundancy_version: u32,
    downlink_assignment_index: u32,
    pdsch_harq_fb_timing_indicator: u32,
    antenna_ports: u32,
    tx_config_indication: u32,
    srs_request: u32,
    cbg_transmission_info: u32,
    cbg_flushing_info: u32,
    padding: u32,
};
pub const DciSizes = extern struct {
    format0_0_common_size: Dci00Size,
    format1_0_common_size: Dci10Size,
    has_format0_0_ue_size: u32,
    has_format1_0_ue_size: u32,
    has_format0_1_ue_size: u32,
    has_format1_1_ue_size: u32,
    format0_0_ue_size: Dci00Size,
    format1_0_ue_size: Dci10Size,
    format0_1_ue_size: Dci01Size,
    format1_1_ue_size: Dci11Size,
};
comptime {
    if (@sizeOf(Dci00Size) != 12) @compileError("unexpected Dci00Size size");
    if (@sizeOf(Dci10Size) != 12) @compileError("unexpected Dci10Size size");
    if (@sizeOf(Dci01Size) != 80) @compileError("unexpected Dci01Size size");
    if (@sizeOf(Dci11Size) != 84) @compileError("unexpected Dci11Size size");
    if (@sizeOf(DciSizes) != 228) @compileError("unexpected DciSizes size");
}

pub fn dciF00Bits(n_rb_ul_bwp: u32) Dci00Size {
    const freq = dciFreqBits(n_rb_ul_bwp);
    return .{ .total = 20 + freq, .frequency_resource = freq, .padding_incl_ul_sul = 0 };
}

pub fn dciF10Bits(n_rb_dl_bwp: u32) Dci10Size {
    const freq = dciFreqBits(n_rb_dl_bwp);
    return .{ .total = 28 + freq, .frequency_resource = freq, .padding = 0 };
}

pub fn bwpIndicatorSize(nof_bwp_rrc: u32) error{InvalidBwpIndicator}!u32 {
    if (nof_bwp_rrc == 0) return 0;
    var n_bwp = nof_bwp_rrc;
    if (n_bwp <= 3) n_bwp += 1;
    const size = srsran_ran_zig_log2_ceil(n_bwp);
    if (size > 2) return error.InvalidBwpIndicator;
    return size;
}

pub fn freqResourceAssignmentSize(
    res_allocation_type: u32,
    nof_rb_groups_present: u32,
    nof_rb_groups: u32,
    nof_prb_bwp: u32,
) u32 {
    const type1 = dciFreqBits(nof_prb_bwp);
    const rbg: u32 = if (nof_rb_groups_present != 0) nof_rb_groups else 0;
    return switch (res_allocation_type) {
        0 => rbg,
        1 => type1,
        2 => 1 + @max(rbg, type1),
        else => 0,
    };
}

pub fn ulPrecodingInfoSize4Port(subset: u32) u32 {
    return switch (subset) {
        0 => 6,
        1 => 5,
        else => 4,
    };
}

pub fn ulPrecodingInfoSize4PortMaxRank1(subset: u32) u32 {
    return switch (subset) {
        0 => 5,
        1 => 4,
        else => 2,
    };
}

pub fn ulPrecodingInfoSize2Port(subset: u32) error{InvalidCodebookSubset}!u32 {
    if (subset == 1) return error.InvalidCodebookSubset;
    return if (subset == 0) 4 else 2;
}

pub fn ulPrecodingInfoSize2PortMaxRank1(subset: u32) error{InvalidCodebookSubset}!u32 {
    if (subset == 1) return error.InvalidCodebookSubset;
    return if (subset == 0) 3 else 1;
}

pub fn ulPrecodingInfoSize(
    present: u32,
    kind: u32,
    max_rank: u32,
    subset: u32,
    nof_antenna_ports: u32,
) error{InvalidCodebookSubset}!u32 {
    if (present == 0) return 0;
    if (kind != 0) return 0; // Non-codebook transmission.
    if (nof_antenna_ports == 1) return 0;
    if (nof_antenna_ports == 4 and max_rank == 1) return ulPrecodingInfoSize4PortMaxRank1(subset);
    if (nof_antenna_ports == 4) return ulPrecodingInfoSize4Port(subset);
    if (nof_antenna_ports == 2 and max_rank == 1) return ulPrecodingInfoSize2PortMaxRank1(subset);
    return ulPrecodingInfoSize2Port(subset);
}

pub fn ulDmrsPortsSize(dmrs_type: u32, dmrs_len: u32, transform_precoding: bool) error{InvalidUlDmrs}!u32 {
    if (transform_precoding and dmrs_type == 1 and dmrs_len == 1) return 2;
    if (transform_precoding and dmrs_type == 1 and dmrs_len == 2) return 4;
    if (!transform_precoding and dmrs_type == 1 and dmrs_len == 1) return 3;
    if (!transform_precoding and dmrs_type == 1 and dmrs_len == 2) return 4;
    if (!transform_precoding and dmrs_type == 2 and dmrs_len == 1) return 4;
    if (!transform_precoding and dmrs_type == 2 and dmrs_len == 2) return 5;
    return error.InvalidUlDmrs;
}

pub fn dlDmrsPortsSize(dmrs_type: u32, dmrs_len: u32) u32 {
    var ports_size: u32 = 4;
    if (dmrs_type == 2) ports_size += 1;
    if (dmrs_len == 2) ports_size += 1;
    return ports_size;
}

pub fn ulPortsSize(cfg: DciSizeConfig) error{InvalidUlDmrs}!u32 {
    const transform = cfg.transform_precoding_enabled != 0;
    const a_configured = cfg.pusch_dmrs_A_type_present != 0 and cfg.pusch_dmrs_A_max_len_present != 0;
    const b_configured = cfg.pusch_dmrs_B_type_present != 0 and cfg.pusch_dmrs_B_max_len_present != 0;
    const a_size: u32 = if (a_configured)
        try ulDmrsPortsSize(cfg.pusch_dmrs_A_type, cfg.pusch_dmrs_A_max_len, transform)
    else
        0;
    const b_size: u32 = if (b_configured)
        try ulDmrsPortsSize(cfg.pusch_dmrs_B_type, cfg.pusch_dmrs_B_max_len, transform)
    else
        0;
    return @max(a_size, b_size);
}

pub fn dlPortsSize(cfg: DciSizeConfig) u32 {
    const a_configured = cfg.pdsch_dmrs_A_type_present != 0 and cfg.pdsch_dmrs_A_max_len_present != 0;
    const b_configured = cfg.pdsch_dmrs_B_type_present != 0 and cfg.pdsch_dmrs_B_max_len_present != 0;
    const a_size: u32 = if (a_configured) dlDmrsPortsSize(cfg.pdsch_dmrs_A_type, cfg.pdsch_dmrs_A_max_len) else 0;
    const b_size: u32 = if (b_configured) dlDmrsPortsSize(cfg.pdsch_dmrs_B_type, cfg.pdsch_dmrs_B_max_len) else 0;
    return @max(a_size, b_size);
}

pub fn srsResourceIndicatorSize(cfg: DciSizeConfig) u32 {
    if (cfg.pusch_tx_scheme_present == 0) return 0;
    if (cfg.pusch_tx_scheme_kind != 0) {
        return switch (cfg.nof_srs_resources) {
            1 => 0,
            2 => 1,
            else => 2,
        };
    }
    return srsran_ran_zig_log2_ceil(cfg.nof_srs_resources);
}

pub fn dciF01Bits(cfg: DciSizeConfig) error{ InvalidBwpIndicator, InvalidCodebookSubset, InvalidUlDmrs }!Dci01Size {
    var s = std.mem.zeroes(Dci01Size);
    s.total = 1;
    s.carrier_indicator = if (cfg.cross_carrier_configured != 0) 3 else 0;
    s.total += s.carrier_indicator;
    s.ul_sul_indicator = if (cfg.sul_configured != 0) 1 else 0;
    s.total += s.ul_sul_indicator;
    s.bwp_indicator = try bwpIndicatorSize(cfg.nof_ul_bwp_rrc);
    s.total += s.bwp_indicator;
    s.frequency_resource = freqResourceAssignmentSize(
        cfg.pusch_res_allocation_type,
        cfg.nof_ul_rb_groups_present,
        cfg.nof_ul_rb_groups,
        cfg.ul_bwp_active_bw,
    );
    s.total += s.frequency_resource;
    s.time_resource = srsran_ran_zig_log2_ceil(cfg.nof_ul_time_domain_res);
    s.total += s.time_resource;
    s.freq_hopping_flag = if (cfg.pusch_res_allocation_type != 0 and cfg.frequency_hopping_configured != 0) 1 else 0;
    s.total += s.freq_hopping_flag;
    s.total += 5;
    s.total += 1;
    s.total += 2;
    s.harq_process_number = cfg.ul_harq_process_number_field_size;
    s.total += s.harq_process_number;
    s.first_dl_assignment_idx = if (cfg.pdsch_harq_ack_dynamic != 0) 2 else 1;
    s.total += s.first_dl_assignment_idx;
    s.second_dl_assignment_idx = if (cfg.pdsch_harq_ack_dynamic != 0 and
        cfg.dynamic_dual_harq_ack_cb_present != 0 and cfg.dynamic_dual_harq_ack_cb != 0) 2 else 0;
    s.total += s.second_dl_assignment_idx;
    s.total += 2;
    s.srs_resource_indicator = srsResourceIndicatorSize(cfg);
    s.total += s.srs_resource_indicator;
    if (cfg.nof_srs_ports_present != 0 and cfg.pusch_tx_scheme_present != 0) {
        s.precoding_info_nof_layers = try ulPrecodingInfoSize(
            cfg.pusch_tx_scheme_present,
            cfg.pusch_tx_scheme_kind,
            cfg.pusch_codebook_max_rank,
            cfg.pusch_codebook_subset,
            cfg.nof_srs_ports,
        );
        s.total += s.precoding_info_nof_layers;
    }
    s.antenna_ports = try ulPortsSize(cfg);
    s.total += s.antenna_ports;
    s.srs_request = if (cfg.sul_configured != 0) 3 else 2;
    s.total += s.srs_request;
    s.csi_request = cfg.report_trigger_size;
    s.total += s.csi_request;
    if (cfg.max_cbg_tb_pusch_present != 0) {
        s.cbg_transmission_info = cfg.max_cbg_tb_pusch;
        s.total += s.cbg_transmission_info;
    }
    s.beta_offset_indicator = if (cfg.dynamic_beta_offsets != 0) 2 else 0;
    s.total += s.beta_offset_indicator;
    s.dmrs_seq_initialization = if (cfg.transform_precoding_enabled != 0) 0 else 1;
    s.total += s.dmrs_seq_initialization;
    s.total += 1;
    return s;
}

pub fn dciF11Bits(cfg: DciSizeConfig) error{InvalidBwpIndicator}!Dci11Size {
    var s = std.mem.zeroes(Dci11Size);
    s.total = 1;
    s.carrier_indicator = if (cfg.cross_carrier_configured != 0) 3 else 0;
    s.total += s.carrier_indicator;
    s.bwp_indicator = try bwpIndicatorSize(cfg.nof_dl_bwp_rrc);
    s.total += s.bwp_indicator;
    s.frequency_resource = freqResourceAssignmentSize(
        cfg.pdsch_res_allocation_type,
        cfg.nof_dl_rb_groups_present,
        cfg.nof_dl_rb_groups,
        cfg.dl_bwp_active_bw,
    );
    s.total += s.frequency_resource;
    s.time_resource = srsran_ran_zig_log2_ceil(cfg.nof_dl_time_domain_res);
    s.total += s.time_resource;
    s.vrb_prb_mapping = if (cfg.pdsch_res_allocation_type != 0 and
        cfg.interleaved_vrb_prb_mapping_present != 0 and cfg.interleaved_vrb_prb_mapping != 0) 1 else 0;
    s.total += s.vrb_prb_mapping;
    s.prb_bundling_size_indicator = if (cfg.dynamic_prb_bundling != 0) 1 else 0;
    s.total += s.prb_bundling_size_indicator;
    s.rate_matching_indicator = @as(u32, if (cfg.rm_pattern_group1 != 0) 1 else 0) +
        @as(u32, if (cfg.rm_pattern_group2 != 0) 1 else 0);
    s.total += s.rate_matching_indicator;
    s.zp_csi_rs_trigger = srsran_ran_zig_log2_ceil(cfg.nof_aperiodic_zp_csi + 1);
    s.total += s.zp_csi_rs_trigger;
    s.total += 5;
    s.total += 1;
    s.total += 2;
    if (cfg.pdsch_two_codewords != 0) {
        s.tb2_modulation_coding_scheme = 5;
        s.total += s.tb2_modulation_coding_scheme;
        s.tb2_new_data_indicator = 1;
        s.total += s.tb2_new_data_indicator;
        s.tb2_redundancy_version = 2;
        s.total += s.tb2_redundancy_version;
    }
    s.harq_process_number = cfg.dl_harq_process_number_field_size;
    s.total += s.harq_process_number;
    if (cfg.pdsch_harq_ack_dynamic != 0) {
        s.downlink_assignment_index = if (cfg.multiple_scells != 0) 4 else 2;
        s.total += s.downlink_assignment_index;
    }
    s.total += 2;
    s.total += 3;
    s.pdsch_harq_fb_timing_indicator = srsran_ran_zig_log2_ceil(cfg.nof_pdsch_ack_timings);
    s.total += s.pdsch_harq_fb_timing_indicator;
    s.antenna_ports = dlPortsSize(cfg);
    s.total += s.antenna_ports;
    s.tx_config_indication = if (cfg.pdsch_tci != 0) 3 else 0;
    s.total += s.tx_config_indication;
    s.srs_request = if (cfg.sul_configured != 0) 3 else 2;
    s.total += s.srs_request;
    if (cfg.max_cbg_tb_pdsch_present != 0) {
        s.cbg_transmission_info = cfg.max_cbg_tb_pdsch;
        s.total += s.cbg_transmission_info;
    }
    s.cbg_flushing_info = if (cfg.cbg_flush_indicator != 0) 1 else 0;
    s.total += s.cbg_flushing_info;
    s.total += 1;
    return s;
}

pub const DciSizeError = error{ InvalidBwpIndicator, InvalidCodebookSubset, InvalidUlDmrs };

pub fn computeDciSizes(cfg: DciSizeConfig) DciSizeError!DciSizes {
    var final = std.mem.zeroes(DciSizes);

    const f00_common = dciF00Bits(cfg.ul_bwp_initial_bw);
    const f10_common = dciF10Bits(if (cfg.coreset0_bw != 0) cfg.coreset0_bw else cfg.dl_bwp_initial_bw);
    final.format0_0_common_size = f00_common;
    final.format1_0_common_size = f10_common;

    if (final.format0_0_common_size.total < final.format1_0_common_size.total) {
        final.format0_0_common_size.padding_incl_ul_sul =
            final.format1_0_common_size.total - final.format0_0_common_size.total;
        final.format0_0_common_size.total += final.format0_0_common_size.padding_incl_ul_sul;
    } else if (final.format0_0_common_size.total > final.format1_0_common_size.total) {
        const truncated = final.format0_0_common_size.total - final.format1_0_common_size.total;
        final.format0_0_common_size.frequency_resource -|= truncated;
        final.format0_0_common_size.total -|= truncated;
    }

    if (cfg.dci_0_0_and_1_0_ue_ss != 0) {
        final.has_format0_0_ue_size = 1;
        final.has_format1_0_ue_size = 1;
        final.format0_0_ue_size = dciF00Bits(cfg.ul_bwp_active_bw);
        final.format1_0_ue_size = dciF10Bits(cfg.dl_bwp_active_bw);
        if (final.format0_0_ue_size.total < final.format1_0_ue_size.total) {
            final.format0_0_ue_size.padding_incl_ul_sul =
                final.format1_0_ue_size.total - final.format0_0_ue_size.total;
            final.format0_0_ue_size.total += final.format0_0_ue_size.padding_incl_ul_sul;
        } else if (final.format1_0_ue_size.total < final.format0_0_ue_size.total) {
            final.format1_0_ue_size.padding = final.format0_0_ue_size.total - final.format1_0_ue_size.total;
            final.format1_0_ue_size.total += final.format1_0_ue_size.padding;
        }
    }

    if (cfg.dci_0_1_and_1_1_ue_ss != 0) {
        final.has_format0_1_ue_size = 1;
        final.has_format1_1_ue_size = 1;
        final.format0_1_ue_size = try dciF01Bits(cfg);
        final.format1_1_ue_size = try dciF11Bits(cfg);
        if (cfg.dci_0_0_and_1_0_ue_ss != 0 and
            final.format0_1_ue_size.total == final.format0_0_ue_size.total)
        {
            final.format0_1_ue_size.padding = 1;
            final.format0_1_ue_size.total += 1;
        }
        if (cfg.dci_0_0_and_1_0_ue_ss != 0 and
            final.format1_1_ue_size.total == final.format1_0_ue_size.total)
        {
            final.format1_1_ue_size.padding = 1;
            final.format1_1_ue_size.total += 1;
        }
    }

    var unique: [4]u32 = .{ 0, 0, 0, 0 };
    var unique_count: usize = 0;
    const candidates = [_]u32{
        final.format0_0_common_size.total,
        if (cfg.dci_0_0_and_1_0_ue_ss != 0) final.format0_0_ue_size.total else 0,
        if (cfg.dci_0_1_and_1_1_ue_ss != 0) final.format0_1_ue_size.total else 0,
        if (cfg.dci_0_1_and_1_1_ue_ss != 0) final.format1_1_ue_size.total else 0,
    };
    for (candidates, 0..) |candidate, idx| {
        if (idx > 0 and ((idx == 1 and cfg.dci_0_0_and_1_0_ue_ss == 0) or
            (idx >= 2 and cfg.dci_0_1_and_1_1_ue_ss == 0)))
        {
            continue;
        }
        var found = false;
        for (unique[0..unique_count]) |value| {
            if (value == candidate) {
                found = true;
                break;
            }
        }
        if (!found) {
            if (unique_count < unique.len) {
                unique[unique_count] = candidate;
                unique_count += 1;
            }
        }
    }

    if (unique_count > 3) {
        final.format0_0_ue_size = final.format0_0_common_size;
        final.format1_0_ue_size = final.format1_0_common_size;
    }
    return final;
}

pub export fn srsran_ran_zig_get_dci_sizes(
    config_opt: ?*const DciSizeConfig,
    out_opt: ?*DciSizes,
) callconv(.c) c_int {
    const cfg = config_opt orelse return 4;
    const out = out_opt orelse return 4;
    const result = computeDciSizes(cfg.*) catch |err| switch (err) {
        error.InvalidBwpIndicator => return 1,
        error.InvalidCodebookSubset => return 2,
        error.InvalidUlDmrs => return 3,
    };
    out.* = result;
    return 0;
}
