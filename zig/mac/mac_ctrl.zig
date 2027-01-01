// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! MAC control-plane and scheduler-adapter helpers (M14 P32).

pub export fn srsran_mac_zig_hol_delay_slots(hol_delay_us: i64, slots_per_subframe: u32) callconv(.c) u32 {
    var delay_us = hol_delay_us;
    if (delay_us < 0) delay_us = 0;
    const half_system_frame_us: i64 = 5120000;
    if (delay_us > half_system_frame_us) delay_us = half_system_frame_us;
    const slots = @divTrunc(delay_us * @as(i64, slots_per_subframe), 1000);
    return @intCast(slots);
}

pub export fn srsran_mac_zig_bsr_short_zero(nof_bytes: u32) callconv(.c) u32 {
    return if (nof_bytes == 0) 1 else 0;
}

pub export fn srsran_mac_zig_ue_create_conflict(ue_exists: c_int) callconv(.c) u32 {
    return if (ue_exists != 0) 1 else 0;
}

pub export fn srsran_mac_zig_ue_create_crnti_valid(assigned: u32, invalid_rnti: u32) callconv(.c) u32 {
    return if (assigned != invalid_rnti) 1 else 0;
}

pub export fn srsran_mac_zig_ue_create_response_crnti(
    result: c_int,
    assigned: u32,
    invalid_rnti: u32,
) callconv(.c) u32 {
    return if (result != 0) assigned else invalid_rnti;
}

pub export fn srsran_mac_zig_ue_reconfig_bearers_present(bearer_count: u32) callconv(.c) u32 {
    return if (bearer_count != 0) 1 else 0;
}
