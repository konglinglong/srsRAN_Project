// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub const drx_valid_long_cycle_values = [_]u64{
    10,  20,  32,  40,  60,   64,   70,   80,   128,  160,
    256, 320, 512, 640, 1024, 1280, 2048, 2560, 5120, 10240,
};

pub const drx_valid_on_duration_timer_values = [_]u64{
    1,  2,  3,   4,   5,   6,   8,   10,  20,  30,   40,   50,
    60, 80, 100, 200, 300, 400, 500, 600, 800, 1000, 1200, 1600,
};

pub const drx_valid_inactivity_timer_values = [_]u64{
    0,  1,  2,  3,   4,   5,   6,   8,   10,   20,   30,   40,
    50, 60, 80, 100, 200, 300, 500, 750, 1280, 1920, 2560,
};

pub const drx_valid_retx_timer_values = [_]u64{
    0, 1, 2, 4, 6, 8, 16, 24, 33, 40, 64, 80, 96, 112, 128, 160, 320,
};

pub export fn srsran_ran_zig_drx_valid_long_cycle_values(out_len_opt: ?*u32) callconv(.c) ?[*]const u64 {
    const out_len = out_len_opt orelse return null;
    out_len.* = @intCast(drx_valid_long_cycle_values.len);
    return &drx_valid_long_cycle_values;
}

pub export fn srsran_ran_zig_drx_valid_on_duration_timer_values(out_len_opt: ?*u32) callconv(.c) ?[*]const u64 {
    const out_len = out_len_opt orelse return null;
    out_len.* = @intCast(drx_valid_on_duration_timer_values.len);
    return &drx_valid_on_duration_timer_values;
}

pub export fn srsran_ran_zig_drx_valid_inactivity_timer_values(out_len_opt: ?*u32) callconv(.c) ?[*]const u64 {
    const out_len = out_len_opt orelse return null;
    out_len.* = @intCast(drx_valid_inactivity_timer_values.len);
    return &drx_valid_inactivity_timer_values;
}

pub export fn srsran_ran_zig_drx_valid_retx_timer_values(out_len_opt: ?*u32) callconv(.c) ?[*]const u64 {
    const out_len = out_len_opt orelse return null;
    out_len.* = @intCast(drx_valid_retx_timer_values.len);
    return &drx_valid_retx_timer_values;
}
