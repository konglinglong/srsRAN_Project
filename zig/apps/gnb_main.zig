// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

extern "c" fn srsran_gnb_app_main(argc: c_int, argv: [*]?[*:0]u8) c_int;
extern "c" fn srsran_apps_zig_app_lifecycle_reset() c_int;

pub export fn main(argc: c_int, argv: [*]?[*:0]u8) callconv(.c) c_int {
    _ = srsran_apps_zig_app_lifecycle_reset();
    return srsran_gnb_app_main(argc, argv);
}
