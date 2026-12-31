// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P5a app/unit/helper/service orchestration migration helpers.

pub export fn srsran_apps_zig_p5_factory_enabled() callconv(.c) u32 {
    return 1;
}

pub export fn srsran_apps_zig_p5_anchor() callconv(.c) u32 {
    return 1;
}

pub export fn srsran_apps_zig_p5_ptr_valid(ptr: ?*const anyopaque) callconv(.c) u32 {
    return if (ptr != null) 1 else 0;
}

pub export fn srsran_apps_zig_p5_bool_identity(value: f64) callconv(.c) u32 {
    return if (value != 0.0) 1 else 0;
}

pub export fn srsran_apps_zig_p5_nonzero_u32(value: u32) callconv(.c) u32 {
    return if (value != 0) 1 else 0;
}

pub export fn srsran_apps_zig_p5_index_exceeds(index: u32, size: u32) callconv(.c) u32 {
    return if (index >= size) 1 else 0;
}

pub export fn srsran_apps_zig_p5_eq_u32(a: u32, b: u32) callconv(.c) u32 {
    return if (a == b) 1 else 0;
}

pub export fn srsran_apps_zig_p5_clamp_u32(value: u32, max_value: u32) callconv(.c) u32 {
    return @min(value, max_value);
}
