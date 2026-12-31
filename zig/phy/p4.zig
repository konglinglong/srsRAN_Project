// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P4 PHY migration helpers.

pub export fn srsran_phy_zig_p4_eq_f64(a: f64, b: f64) callconv(.c) u32 {
    return if (a == b) 1 else 0;
}
pub export fn srsran_phy_zig_p4_ne_f64(a: f64, b: f64) callconv(.c) u32 {
    return if (a != b) 1 else 0;
}
pub export fn srsran_phy_zig_p4_lt_f64(a: f64, b: f64) callconv(.c) u32 {
    return if (a < b) 1 else 0;
}
pub export fn srsran_phy_zig_p4_le_f64(a: f64, b: f64) callconv(.c) u32 {
    return if (a <= b) 1 else 0;
}
pub export fn srsran_phy_zig_p4_gt_f64(a: f64, b: f64) callconv(.c) u32 {
    return if (a > b) 1 else 0;
}
pub export fn srsran_phy_zig_p4_ge_f64(a: f64, b: f64) callconv(.c) u32 {
    return if (a >= b) 1 else 0;
}
pub export fn srsran_phy_zig_p4_bool_identity(value: f64) callconv(.c) u32 {
    return if (value != 0.0) 1 else 0;
}
pub export fn srsran_phy_zig_p4_factory_enabled() callconv(.c) u32 {
    return 1;
}
pub export fn srsran_phy_zig_p4_anchor() callconv(.c) u32 {
    return 1;
}
