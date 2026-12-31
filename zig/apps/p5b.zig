// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P5b app main/startup-chain and CLI/YAML binding migration helpers.

pub export fn srsran_apps_zig_p5b_factory_enabled() callconv(.c) u32 {
    return 1;
}

pub export fn srsran_apps_zig_p5b_anchor() callconv(.c) u32 {
    return 1;
}

pub export fn srsran_apps_zig_p5b_ptr_valid(ptr: ?*const anyopaque) callconv(.c) u32 {
    return if (ptr != null) 1 else 0;
}

pub export fn srsran_apps_zig_p5b_bool_identity(value: f64) callconv(.c) u32 {
    return if (value != 0.0) 1 else 0;
}

pub export fn srsran_apps_zig_p5b_nonzero_u32(value: u32) callconv(.c) u32 {
    return if (value != 0) 1 else 0;
}
