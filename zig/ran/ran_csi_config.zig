// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub const CsiReportMeasParams = extern struct {
    has_codebook: u8,
    report_qty_type: u8,
    nof_ports_variant: u8,
};

pub const CsiReportConfigMapping = extern struct {
    pmi_codebook: u8,
    quantities: u8,
};

pub export fn srsran_ran_zig_csi_report_config_from_meas(
    params: ?*const CsiReportMeasParams,
    out_opt: ?*CsiReportConfigMapping,
) callconv(.c) c_int {
    const p = params orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{ .pmi_codebook = 0, .quantities = 0 };
    if (p.has_codebook != 0) {
        out.pmi_codebook = switch (p.nof_ports_variant) {
            0 => 1,
            1 => 2,
            else => 3,
        };
    }
    out.quantities = switch (p.report_qty_type) {
        1 => 0,
        4 => 1,
        7 => 2,
        0 => 0,
        else => 3,
    };
    return 1;
}

pub const CsiReportConfigValidationParams = extern struct {
    nof_csi_rs_resources: u32,
    pmi_codebook: u8,
    ri_restriction_size: u32,
    ri_restriction_highest: i32,
    quantities: u8,
};

pub export fn srsran_ran_zig_csi_report_config_is_valid(
    params: ?*const CsiReportConfigValidationParams,
) callconv(.c) c_int {
    const p = params orelse return 0;
    if (p.nof_csi_rs_resources < 1 or p.nof_csi_rs_resources > 64) return 0;
    if (p.pmi_codebook == 3) return 0;
    if (p.pmi_codebook != 0) {
        const nof_ports: u32 = switch (p.pmi_codebook) {
            1 => 2,
            2 => 4,
            else => 0,
        };
        if (p.ri_restriction_size < nof_ports) return 0;
        if (p.ri_restriction_highest >= @as(i32, @intCast(nof_ports))) return 0;
    }
    if (p.quantities == 3) return 0;
    return 1;
}

pub export fn srsran_ran_zig_csi_report_is_pusch_configured(config_index: u8) callconv(.c) c_int {
    if (config_index == 0) return 0;
    return 1;
}
