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
