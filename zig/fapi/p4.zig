// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P4 FAPI/FAPI-adaptor migration helpers.

pub export fn srsran_fapi_zig_p4_decorator_mode(has_bufferer: c_int, has_logging: c_int) callconv(.c) u32 {
    if (has_bufferer != 0 and has_logging != 0) return 3;
    if (has_bufferer != 0) return 1;
    if (has_logging != 0) return 2;
    return 0;
}

pub export fn srsran_fapi_zig_p4_ptr_valid(ptr: ?*const anyopaque) callconv(.c) u32 {
    return if (ptr != null) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_factory_enabled() callconv(.c) u32 {
    return 1;
}

pub export fn srsran_fapi_zig_p4_nonzero_u32(value: u32) callconv(.c) u32 {
    return if (value != 0) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_sinr_to_db(sinr: u32) callconv(.c) f32 {
    return @as(f32, @floatFromInt(sinr)) * 0.002;
}

pub export fn srsran_fapi_zig_p4_rsrp_to_dbm(rsrp: i32) callconv(.c) f32 {
    return @as(f32, @floatFromInt(rsrp - 1280)) * 0.1;
}

pub export fn srsran_fapi_zig_p4_rssi_to_dbm(rssi: i32) callconv(.c) f32 {
    return @as(f32, @floatFromInt(rssi - 140000)) * 0.001;
}

pub export fn srsran_fapi_zig_p4_slots_ahead_ns(nof_slots: u32, slots_per_subframe: u32) callconv(.c) u32 {
    if (slots_per_subframe == 0) return 0;
    const total: u64 = @as(u64, nof_slots) * 1_000_000;
    return @intCast(total / slots_per_subframe);
}

pub export fn srsran_fapi_zig_p4_csi_start_rb_aligned(value: u32) callconv(.c) u32 {
    return if ((value % 4) == 0) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_reg_bundle_size_valid(
    interleaved: c_int,
    duration: u32,
    value: u32,
) callconv(.c) u32 {
    if (interleaved != 0) {
        if (duration == 3) {
            return if (value == 3 or value == 6) 1 else 0;
        }
        return if (value == 2 or value == 6) 1 else 0;
    }
    return if (value == 6) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_pdsch_dmrs_add_pos_valid(value: u32) callconv(.c) u32 {
    return if (value == 2 or value == 4 or value == 6 or value == 8) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_or_flags(a: c_int, b: c_int) callconv(.c) u32 {
    return if (a != 0 or b != 0) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_prach_start_preamble_linked(value: u32, linked_value: u32) callconv(.c) u32 {
    return if (value == linked_value) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_pusch_dmrs_symbols_valid(
    value: u32,
    transform_precoding: c_int,
) callconv(.c) u32 {
    if (value == 2 or value == 4 or value == 6 or value == 8) return 1;
    if (transform_precoding != 0 and value == 1) return 1;
    return 0;
}

pub export fn srsran_fapi_zig_p4_srs_comb_size_valid(value: u32) callconv(.c) u32 {
    return if (value == 1 or value == 2 or value == 4) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_pdsch_cw_is_first(cw_index: u32) callconv(.c) u32 {
    return if (cw_index == 0) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_csi_type_supported(is_nzp: c_int, is_zp: c_int) callconv(.c) u32 {
    return if (is_nzp != 0 or is_zp != 0) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_prs_power_offset_or_zero(has_value: c_int, value: f32) callconv(.c) f32 {
    return if (has_value != 0) value else 0.0;
}

pub export fn srsran_fapi_zig_p4_precoding_ports_case(nof_ports: u32) callconv(.c) u32 {
    if (nof_ports == 1) return 0;
    if (nof_ports == 2) return 1;
    if (nof_ports == 4) return 2;
    return 3;
}

pub export fn srsran_fapi_zig_p4_index_exceeds(index: u32, size: u32) callconv(.c) u32 {
    return if (index >= size) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_next_offset(offset: u32) callconv(.c) u32 {
    return offset + 1;
}

pub export fn srsran_fapi_zig_p4_add_offset(offset: u32, index: u32) callconv(.c) u32 {
    return offset + index;
}

pub export fn srsran_fapi_zig_p4_ta_is_negative(ta_seconds: f32) callconv(.c) u32 {
    return if (ta_seconds < 0.0) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_slot_diff_above_ahead(difference: i32, nof_slots_ahead: u32) callconv(.c) u32 {
    return if (difference > @as(i32, @intCast(nof_slots_ahead))) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_slot_diff_current_or_past(difference: i32) callconv(.c) u32 {
    return if (difference <= 0) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_eq_u32(a: u32, b: u32) callconv(.c) u32 {
    return if (a == b) 1 else 0;
}

pub export fn srsran_fapi_zig_p4_zero_u32() callconv(.c) u32 {
    return 0;
}

pub export fn srsran_fapi_zig_p4_div_u32(a: u32, b: u32) callconv(.c) u32 {
    if (b == 0) return 0;
    return a / b;
}

pub export fn srsran_fapi_zig_p4_snr_to_db(snr: i32) callconv(.c) f32 {
    return @as(f32, @floatFromInt(snr - 128)) * 0.5;
}
