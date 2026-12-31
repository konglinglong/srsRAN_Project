// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");
const srsran_ran_zig_log2_ceil = root.srsran_ran_zig_log2_ceil;

pub const CsiReportRiLiCqiCriSizes = extern struct {
    ri: u32,
    li: u32,
    wideband_cqi_first_tb: u32,
    wideband_cqi_second_tb: u32,
    subband_diff_cqi_first_tb: u32,
    subband_diff_cqi_second_tb: u32,
    cri: u32,
};

pub fn csiReportNofCsiRsAntennaPorts(codebook: u8) u32 {
    return switch (codebook) {
        0 => 1,
        1 => 2,
        2 => 4,
        else => 0,
    };
}

pub fn csiReportLog2Ceil(value: u32) u32 {
    return srsran_ran_zig_log2_ceil(value);
}

/// Returns 0 success, 1 invalid RI restriction, 2 invalid CSI-RS resource count.
pub export fn srsran_ran_zig_get_ri_li_cqi_cri_sizes(
    pmi_codebook: u8,
    ri_restriction_count: u32,
    ri: u8,
    nof_csi_rs_resources: u32,
    out_opt: ?*CsiReportRiLiCqiCriSizes,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    out.* = std.mem.zeroes(CsiReportRiLiCqiCriSizes);
    if (pmi_codebook >= 3) return 0;
    const ports = csiReportNofCsiRsAntennaPorts(pmi_codebook);
    if (ports == 1) {
        out.ri = 0;
    } else {
        if (ri_restriction_count == 0) return 1;
        const raw_ri_bits = csiReportLog2Ceil(ri_restriction_count);
        if (ports == 2) {
            out.ri = @min(@as(u32, 1), raw_ri_bits);
        } else if (ports == 4) {
            out.ri = @min(@as(u32, 2), raw_ri_bits);
        } else {
            out.ri = raw_ri_bits;
        }
    }

    if (ports == 1) {
        out.li = 0;
    } else if (ports == 2) {
        out.li = csiReportLog2Ceil(ri);
    } else {
        out.li = @min(@as(u32, 2), csiReportLog2Ceil(ri));
    }

    out.wideband_cqi_first_tb = 4;
    out.wideband_cqi_second_tb = if (ri > 4) 4 else 0;
    out.subband_diff_cqi_first_tb = 2;
    out.subband_diff_cqi_second_tb = if (ri > 4) 2 else 0;

    if (nof_csi_rs_resources < 1 or nof_csi_rs_resources > 64) return 2;
    out.cri = csiReportLog2Ceil(nof_csi_rs_resources);
    return 0;
}

/// Returns 0 success, 2 invalid RI for two-port codebook, 3 unhandled TypeI 4-port mode1 case.
pub export fn srsran_ran_zig_csi_report_get_size_pmi(
    codebook: u8,
    ri: u8,
    out_size_opt: ?*u32,
) callconv(.c) c_int {
    const out_size = out_size_opt orelse return 1;
    out_size.* = 0;
    if (codebook == 1) {
        if (ri > 2) return 2;
        out_size.* = if (ri == 2) 1 else 2;
        return 0;
    }
    if (codebook == 2) {
        if (ri == 1) {
            out_size.* = 5;
            return 0;
        }
        if (ri == 2) {
            out_size.* = 5;
            return 0;
        }
        if (ri == 3 or ri == 4) {
            out_size.* = 4;
            return 0;
        }
        return 3;
    }
    return 0;
}

/// Returns CSI PUCCH Part 1 report size (worst rank), matching get_csi_report_pucch_size.
/// Returns same error codes as srsran_ran_zig_get_ri_li_cqi_cri_sizes, plus 3 for null output.
pub export fn srsran_ran_zig_csi_report_pucch_part1_size(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    out_size_opt: ?*u32,
) callconv(.c) c_int {
    const out_size = out_size_opt orelse return 3;
    out_size.* = 0;
    if (quantities >= 3) return 0;
    const ports = csiReportNofCsiRsAntennaPorts(pmi_codebook);
    var max_size: u32 = 0;
    var ri: u8 = 1;
    while (ri <= ports) : (ri += 1) {
        var sizes: CsiReportRiLiCqiCriSizes = undefined;
        const rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
            pmi_codebook,
            ri_restriction_count,
            ri,
            nof_csi_rs_resources,
            &sizes,
        );
        if (rc != 0) return rc;
        var count = sizes.cri + sizes.ri;
        if (quantities == 2) count += sizes.li;
        if (quantities == 0 or quantities == 2) {
            var pmi_size: u32 = 0;
            const pmi_rc = srsran_ran_zig_csi_report_get_size_pmi(pmi_codebook, ri, &pmi_size);
            if (pmi_rc == 2) return 4;
            if (pmi_rc == 3) return 5;
            count += pmi_size;
        }
        count += sizes.wideband_cqi_first_tb + sizes.wideband_cqi_second_tb;
        if (count > max_size) max_size = count;
    }
    out_size.* = max_size;
    return 0;
}

pub const CsiReportPuschSizeResult = extern struct {
    part1_size: u32,
    has_part2_entry: u32,
    parameter_offset: u32,
    parameter_width: u32,
    nof_map: u32,
    map: [16]u16,
    part2_min_size: u32,
    part2_max_size: u32,
};

pub fn csiReportPuschPart1Size(quantities: u8, sizes: CsiReportRiLiCqiCriSizes) u32 {
    if (quantities == 0 or quantities == 1 or quantities == 2) {
        return sizes.cri + sizes.ri + sizes.wideband_cqi_first_tb;
    }
    return 0;
}

pub fn csiReportPuschPart2Size(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    ri: u8,
) struct { rc: c_int, size: u32 } {
    var sizes: CsiReportRiLiCqiCriSizes = undefined;
    const rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        ri_restriction_count,
        ri,
        nof_csi_rs_resources,
        &sizes,
    );
    if (rc != 0) return .{ .rc = rc, .size = 0 };
    var part2_size: u32 = 0;
    if (quantities == 0 or quantities == 1 or quantities == 2) {
        part2_size += sizes.wideband_cqi_second_tb;
    }
    if (quantities == 2) {
        part2_size += sizes.li;
    }
    if (quantities == 0 or quantities == 2) {
        var pmi_size: u32 = 0;
        const pmi_rc = srsran_ran_zig_csi_report_get_size_pmi(pmi_codebook, ri, &pmi_size);
        if (pmi_rc == 2) return .{ .rc = 4, .size = 0 };
        if (pmi_rc == 3) return .{ .rc = 5, .size = 0 };
        part2_size += pmi_size;
    }
    return .{ .rc = 0, .size = part2_size };
}

/// Computes CSP PUSCH report size, including UCI Part 2 correspondence entry/table.
pub export fn srsran_ran_zig_csi_report_pusch_size(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_mask: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    out_opt: ?*CsiReportPuschSizeResult,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    out.* = std.mem.zeroes(CsiReportPuschSizeResult);
    const ports = csiReportNofCsiRsAntennaPorts(pmi_codebook);
    var part1_sizes: CsiReportRiLiCqiCriSizes = undefined;
    const rc1 = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        ri_restriction_count,
        1,
        nof_csi_rs_resources,
        &part1_sizes,
    );
    if (rc1 != 0) return rc1;
    out.part1_size = csiReportPuschPart1Size(quantities, part1_sizes);
    if (ports == 1 or (quantities != 2 and quantities != 0)) return 0;

    out.has_part2_entry = 1;
    out.parameter_offset = part1_sizes.cri;
    out.parameter_width = part1_sizes.ri;
    var i_rank: u8 = 1;
    while (i_rank <= ports) : (i_rank += 1) {
        const bit_index: u3 = @intCast(i_rank - 1);
        if (((ri_restriction_mask >> bit_index) & 1) == 0) continue;
        const part2 = csiReportPuschPart2Size(
            pmi_codebook,
            quantities,
            ri_restriction_count,
            nof_csi_rs_resources,
            i_rank,
        );
        if (part2.rc != 0) return part2.rc;
        out.map[out.nof_map] = @intCast(part2.size);
        out.nof_map += 1;
    }
    if (out.nof_map != 0) {
        var min_size: u32 = out.map[0];
        var max_size: u32 = out.map[0];
        var i: u32 = 1;
        while (i < out.nof_map) : (i += 1) {
            min_size = @min(min_size, @as(u32, out.map[i]));
            max_size = @max(max_size, @as(u32, out.map[i]));
        }
        out.part2_min_size = min_size;
        out.part2_max_size = max_size;
    }
    return 0;
}

pub fn csiExtractBits(raw_bits: u64, start: u32, nof_bits: u32) u32 {
    if (nof_bits == 0) return 0;
    var value: u32 = 0;
    var bit_index: u32 = 0;
    while (bit_index < nof_bits) : (bit_index += 1) {
        const raw_pos = start + bit_index;
        if (((raw_bits >> @intCast(raw_pos)) & 1) != 0) {
            value |= @as(u32, 1) << @intCast(nof_bits - 1 - bit_index);
        }
    }
    return value;
}

/// Returns 0 success, 1 range error.
pub export fn srsran_ran_zig_csi_report_extract_bits(
    raw_bits: u64,
    packed_size: u32,
    start: u32,
    nof_bits: u32,
    out_opt: ?*u32,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    if (nof_bits > 32) return 1;
    if (@as(u64, start) + @as(u64, nof_bits) > packed_size) return 1;
    out.* = csiExtractBits(raw_bits, start, nof_bits);
    return 0;
}

pub const CsiPmiTypeIUnpackResult = extern struct {
    i_1_1: u32,
    i_1_3: u32,
    i_2: u32,
    has_i_1_3: u32,
    field_size: u32,
};

/// Returns 0 success, 2 packed size mismatch, 3 invalid/unhandled RI.
pub export fn srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(
    raw_bits: u64,
    packed_size: u32,
    ri: u8,
    out_opt: ?*CsiPmiTypeIUnpackResult,
) callconv(.c) c_int {
    const out = out_opt orelse return 3;
    out.* = std.mem.zeroes(CsiPmiTypeIUnpackResult);
    var i13_width: u32 = 0;
    var i2_width: u32 = 1;
    var has_i13 = false;
    if (ri == 1) {
        i2_width = 2;
    } else if (ri == 2) {
        i13_width = 1;
        i2_width = 1;
        has_i13 = true;
    } else if (ri == 3 or ri == 4) {
        i13_width = 0;
        i2_width = 1;
        has_i13 = true;
    } else {
        return 3;
    }
    var count: u32 = 0;
    const i_1_1 = csiExtractBits(raw_bits, count, 3);
    count += 3;
    const i_1_3 = csiExtractBits(raw_bits, count, i13_width);
    count += i13_width;
    const i_2 = csiExtractBits(raw_bits, count, i2_width);
    count += i2_width;
    out.field_size = count;
    if (count != packed_size) return 2;
    out.i_1_1 = i_1_1;
    out.i_1_3 = i_1_3;
    out.i_2 = i_2;
    out.has_i_1_3 = if (has_i13) 1 else 0;
    return 0;
}

/// Unpacks RI given packed RI bits and RI restriction mask. Returns 0 success, 1 packed RI out of bounds.
pub export fn srsran_ran_zig_csi_report_unpack_ri(
    raw_bits: u64,
    packed_size: u32,
    restriction_mask: u8,
    restriction_count: u32,
    out_ri_opt: ?*u8,
    out_packed_ri_opt: ?*u32,
) callconv(.c) c_int {
    const out_ri = out_ri_opt orelse return 1;
    const out_packed_ri = out_packed_ri_opt orelse return 1;
    if (packed_size == 0) {
        out_ri.* = 1;
        out_packed_ri.* = 0;
        return 0;
    }
    if (packed_size > 32) return 1;
    const packed_ri = csiExtractBits(raw_bits, 0, packed_size);
    out_packed_ri.* = packed_ri;
    if (packed_ri >= restriction_count) return 1;
    var seen: u32 = 0;
    var bit_pos: u32 = 0;
    while (bit_pos < 8) : (bit_pos += 1) {
        if (((restriction_mask >> @intCast(bit_pos)) & 1) != 0) {
            if (seen == packed_ri) {
                out_ri.* = @intCast(bit_pos + 1);
                return 0;
            }
            seen += 1;
        }
    }
    return 1;
}

pub fn csiReportPucchSizeForRi(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    ri: u8,
) struct { rc: c_int, size: u32 } {
    var sizes: CsiReportRiLiCqiCriSizes = undefined;
    const rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        ri_restriction_count,
        ri,
        nof_csi_rs_resources,
        &sizes,
    );
    if (rc != 0) return .{ .rc = rc, .size = 0 };
    var count: u32 = sizes.cri + sizes.ri;
    if (quantities == 2) count += sizes.li;
    if (quantities == 0 or quantities == 2) {
        var pmi_size: u32 = 0;
        const pmi_rc = srsran_ran_zig_csi_report_get_size_pmi(pmi_codebook, ri, &pmi_size);
        if (pmi_rc == 2) return .{ .rc = 4, .size = 0 };
        if (pmi_rc == 3) return .{ .rc = 5, .size = 0 };
        count += pmi_size;
    }
    if (quantities == 0 or quantities == 1 or quantities == 2) {
        count += sizes.wideband_cqi_first_tb + sizes.wideband_cqi_second_tb;
    }
    return .{ .rc = 0, .size = count };
}

/// Size of CSI PUCCH report for a specific rank (excluding padding).
pub export fn srsran_ran_zig_csi_report_pucch_size_for_ri(
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    ri: u8,
    out_size_opt: ?*u32,
) callconv(.c) c_int {
    const out_size = out_size_opt orelse return 3;
    const res = csiReportPucchSizeForRi(pmi_codebook, quantities, ri_restriction_count, nof_csi_rs_resources, ri);
    if (res.rc != 0) return res.rc;
    out_size.* = res.size;
    return 0;
}

/// Validates PUCCH CSI payload size and packed RI range.
/// Returns 0 with out_valid set to 0/1; nonzero on invalid config/calculation error.
pub export fn srsran_ran_zig_csi_report_validate_pucch_payload(
    raw_bits: u64,
    packed_size: u32,
    pmi_codebook: u8,
    quantities: u8,
    ri_restriction_count: u32,
    nof_csi_rs_resources: u32,
    out_valid_opt: ?*u32,
) callconv(.c) c_int {
    const out_valid = out_valid_opt orelse return 3;
    out_valid.* = 0;
    var expected_size: u32 = 0;
    const rc = srsran_ran_zig_csi_report_pucch_part1_size(
        pmi_codebook,
        quantities,
        ri_restriction_count,
        nof_csi_rs_resources,
        &expected_size,
    );
    if (rc != 0) return rc;
    if (packed_size != expected_size) return 0;
    var sizes: CsiReportRiLiCqiCriSizes = undefined;
    const rc2 = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        ri_restriction_count,
        1,
        nof_csi_rs_resources,
        &sizes,
    );
    if (rc2 != 0) return rc2;
    const ri_packed = csiExtractBits(raw_bits, sizes.cri, sizes.ri);
    if (ri_packed >= ri_restriction_count) return 0;
    out_valid.* = 1;
    return 0;
}

pub const CsiReportPucchUnpackResult = extern struct {
    cri: u32,
    ri: u32,
    has_li: u32,
    li: u32,
    has_first_tb_cqi: u32,
    first_tb_cqi: u32,
    has_second_tb_cqi: u32,
    second_tb_cqi: u32,
    has_pmi: u32,
    pmi_kind: u32,
    pmi_two: u32,
    pmi_i_1_1: u32,
    pmi_i_1_3: u32,
    pmi_has_i_1_3: u32,
    pmi_i_2: u32,
    packed_ri: u32,
    part1_size: u32,
    size_without_padding: u32,
    final_count: u32,
};

/// Unpacks a PUCCH CSI report following TS38.212 Table 6.3.1.1.2-7.
/// Returns 0 success; 2 padding assertion, 3 final count mismatch, 4 packed RI out of bounds,
/// 10+rc internal field-size errors, 40+rc PMI errors, 50 invalid PMI codebook.
pub export fn srsran_ran_zig_csi_report_unpack_pucch(
    raw_bits: u64,
    packed_size: u32,
    pmi_codebook: u8,
    quantities: u8,
    restriction_mask: u8,
    restriction_count: u32,
    nof_csi_rs_resources: u32,
    out_opt: ?*CsiReportPucchUnpackResult,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    out.* = std.mem.zeroes(CsiReportPucchUnpackResult);
    var part1_size: u32 = 0;
    const size_rc = srsran_ran_zig_csi_report_pucch_part1_size(
        pmi_codebook,
        quantities,
        restriction_count,
        nof_csi_rs_resources,
        &part1_size,
    );
    if (size_rc != 0) return 10 + size_rc;
    if (packed_size != part1_size) return 6;
    out.part1_size = part1_size;

    var sizes: CsiReportRiLiCqiCriSizes = undefined;
    const sizes_rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
        pmi_codebook,
        restriction_count,
        1,
        nof_csi_rs_resources,
        &sizes,
    );
    if (sizes_rc != 0) return 10 + sizes_rc;

    var count: u32 = 0;
    var cri: u32 = 0;
    if (sizes.cri > 0) cri = csiExtractBits(raw_bits, count, sizes.cri);
    out.cri = cri;
    count += sizes.cri;

    var ri: u8 = 1;
    if (sizes.ri > 0) {
        const packed_ri = csiExtractBits(raw_bits, count, sizes.ri);
        out.packed_ri = packed_ri;
        if (packed_ri >= restriction_count) return 4;
        var seen: u32 = 0;
        var bit_pos: u32 = 0;
        var found = false;
        while (bit_pos < 8) : (bit_pos += 1) {
            if (((restriction_mask >> @intCast(bit_pos)) & 1) != 0) {
                if (seen == packed_ri) {
                    ri = @intCast(bit_pos + 1);
                    found = true;
                    break;
                }
                seen += 1;
            }
        }
        if (!found) return 4;
    }
    out.ri = ri;
    count += sizes.ri;

    if (quantities == 2) {
        var sizes_ri: CsiReportRiLiCqiCriSizes = undefined;
        const rc = srsran_ran_zig_get_ri_li_cqi_cri_sizes(
            pmi_codebook,
            restriction_count,
            ri,
            nof_csi_rs_resources,
            &sizes_ri,
        );
        if (rc != 0) return 10 + rc;
        var li: u32 = 0;
        if (sizes_ri.li != 0) li = csiExtractBits(raw_bits, count, sizes_ri.li);
        out.has_li = 1;
        out.li = li;
        count += sizes_ri.li;
    }

    const size_ri = csiReportPucchSizeForRi(pmi_codebook, quantities, restriction_count, nof_csi_rs_resources, ri);
    if (size_ri.rc != 0) return 10 + size_ri.rc;
    out.size_without_padding = size_ri.size;
    if (part1_size < size_ri.size) return 2;
    count += part1_size - size_ri.size;

    if (quantities == 0 or quantities == 2) {
        var pmi_size: u32 = 0;
        const pmi_rc = srsran_ran_zig_csi_report_get_size_pmi(pmi_codebook, ri, &pmi_size);
        if (pmi_rc != 0) return 40 + pmi_rc;
        if (pmi_size != 0) {
            out.has_pmi = 1;
            if (pmi_codebook == 1) {
                out.pmi_kind = 0;
                out.pmi_two = csiExtractBits(raw_bits, count, pmi_size);
            } else if (pmi_codebook == 2) {
                out.pmi_kind = 1;
                const shifted = raw_bits >> @intCast(count);
                var pmi_res: CsiPmiTypeIUnpackResult = undefined;
                const rc = srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(shifted, pmi_size, ri, &pmi_res);
                if (rc != 0) return 40 + rc;
                out.pmi_i_1_1 = pmi_res.i_1_1;
                out.pmi_i_1_3 = pmi_res.i_1_3;
                out.pmi_has_i_1_3 = pmi_res.has_i_1_3;
                out.pmi_i_2 = pmi_res.i_2;
            } else {
                return 50;
            }
            count += pmi_size;
        }
    }

    if (quantities == 0 or quantities == 1 or quantities == 2) {
        out.has_first_tb_cqi = 1;
        out.first_tb_cqi = csiExtractBits(raw_bits, count, sizes.wideband_cqi_first_tb);
        count += sizes.wideband_cqi_first_tb;
        if (sizes.wideband_cqi_second_tb != 0) {
            out.has_second_tb_cqi = 1;
            out.second_tb_cqi = csiExtractBits(raw_bits, count, sizes.wideband_cqi_second_tb);
            count += sizes.wideband_cqi_second_tb;
        }
    }

    out.final_count = count;
    if (count != part1_size) return 3;
    return 0;
}
