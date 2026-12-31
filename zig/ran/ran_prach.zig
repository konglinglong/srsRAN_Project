// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");
const srsran_ran_zig_tdd_nof_active_symbols = root.srsran_ran_zig_tdd_nof_active_symbols;
const TddConfig = root.TddConfig;

pub const PrachInterval = extern struct {
    start: u8,
    stop: u8,
};

pub fn prachConfigIndexIntervals(frequency_range: u8, duplex_mode: u8) []const PrachInterval {
    if (duplex_mode == 0) {
        return &[_]PrachInterval{ .{ .start = 0, .stop = 108 }, .{ .start = 198, .stop = 219 } };
    }
    if (frequency_range == 0) {
        return &[_]PrachInterval{ .{ .start = 0, .stop = 87 }, .{ .start = 145, .stop = 169 } };
    }
    return &[_]PrachInterval{.{ .start = 112, .stop = 144 }};
}

pub export fn srsran_ran_zig_prach_config_index_is_valid(
    prach_cfg_idx: u8,
    frequency_range: u8,
    duplex_mode: u8,
    out_intervals_opt: ?[*]PrachInterval,
    out_capacity: u32,
    out_nof_intervals_opt: ?*u32,
) callconv(.c) c_int {
    const intervals = prachConfigIndexIntervals(frequency_range, duplex_mode);
    if (out_nof_intervals_opt) |out_nof| out_nof.* = @intCast(intervals.len);
    if (out_intervals_opt) |out_intervals| {
        const n = @min(@as(u32, @intCast(intervals.len)), out_capacity);
        var i: u32 = 0;
        while (i < n) : (i += 1) out_intervals[i] = intervals[i];
    }
    for (intervals) |range| {
        if (prach_cfg_idx >= range.start and prach_cfg_idx < range.stop) return 1;
    }
    return 0;
}

/// Returns 0 valid, 1 invalid format, 2 invalid B4 zone for FDD, 3 invalid B4 zone for TDD.
pub export fn srsran_ran_zig_prach_zero_correlation_zone_is_valid(
    zero_correlation_zone: u8,
    format: u8,
    duplex_mode: u8,
) callconv(.c) u8 {
    if (format >= 14) return 1;
    if (format == 8) {
        if (duplex_mode == 0) {
            if (zero_correlation_zone != 0 and zero_correlation_zone != 11) return 2;
        } else {
            if (zero_correlation_zone != 0 and zero_correlation_zone != 14) return 3;
        }
    }
    return 0;
}

pub export fn srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(
    nof_ssb_per_ro: u8,
    nof_cb_preambles_per_ssb: u8,
) callconv(.c) c_int {
    if (nof_ssb_per_ro <= 3) {
        if (nof_cb_preambles_per_ssb < 4 or nof_cb_preambles_per_ssb > 64 or nof_cb_preambles_per_ssb % 4 != 0) return 0;
    } else if (nof_ssb_per_ro == 4) {
        if (nof_cb_preambles_per_ssb < 4 or nof_cb_preambles_per_ssb > 32 or nof_cb_preambles_per_ssb % 4 != 0) return 0;
    } else if (nof_ssb_per_ro == 5) {
        if (nof_cb_preambles_per_ssb < 1 or nof_cb_preambles_per_ssb > 16) return 0;
    } else if (nof_ssb_per_ro == 6) {
        if (nof_cb_preambles_per_ssb < 1 or nof_cb_preambles_per_ssb > 8) return 0;
    } else if (nof_ssb_per_ro == 7) {
        if (nof_cb_preambles_per_ssb < 1 or nof_cb_preambles_per_ssb > 4) return 0;
    }
    return 1;
}

/// Returns 0 valid, 1 invalid format, 2 root sequence index out of range.
pub export fn srsran_ran_zig_prach_root_sequence_index_is_valid(
    prach_root_seq_idx: u32,
    format: u8,
    out_max_opt: ?*u32,
) callconv(.c) c_int {
    if (format >= 14) return 1;
    const max_idx: u32 = if (format < 4) 837 else 137;
    if (out_max_opt) |out_max| out_max.* = max_idx;
    if (prach_root_seq_idx > max_idx) return 2;
    return 0;
}

/// Checks whether PRACH slots fit in full UL slots of a TDD pattern.
/// Returns 0 on success; 1 if a PRACH slot is not full UL (writes failed interval start/stop);
/// 2 for invalid input.
pub export fn srsran_ran_zig_prach_fits_in_tdd_pattern(
    tdd_cfg_opt: ?*const TddConfig,
    prach_slots_opt: ?[*]const u8,
    nof_prach_slots: u32,
    nof_slots_per_ref_slot: u32,
    start_slot_pusch_scs: u32,
    prach_length_slots: u32,
    out_start_opt: ?*u32,
    out_stop_opt: ?*u32,
) callconv(.c) c_int {
    const tdd_cfg = tdd_cfg_opt orelse return 2;
    if (nof_prach_slots != 0 and prach_slots_opt == null) return 2;
    if (prach_slots_opt == null and nof_prach_slots == 0) return 0;
    const out_start = out_start_opt orelse return 2;
    const out_stop = out_stop_opt orelse return 2;
    const prach_slots = prach_slots_opt.?;
    var slot_idx: u32 = 0;
    while (slot_idx < nof_prach_slots) : (slot_idx += 1) {
        const ref_slot_index = prach_slots[slot_idx];
        const start_slot_index = @as(u32, ref_slot_index) * nof_slots_per_ref_slot + start_slot_pusch_scs;
        var prach_slot_idx: u32 = 0;
        while (prach_slot_idx < prach_length_slots) : (prach_slot_idx += 1) {
            const slot_index = start_slot_index + prach_slot_idx;
            const nof_symbols = srsran_ran_zig_tdd_nof_active_symbols(tdd_cfg, slot_index, 0, 0);
            if (nof_symbols != 14) {
                out_start.* = start_slot_index;
                out_stop.* = start_slot_index + prach_length_slots;
                return 1;
            }
        }
    }
    return 0;
}
