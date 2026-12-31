// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// P3 MAC DL/UL assembly, parsing and state-machine helper functions.

pub export fn srsran_mac_zig_ssb_pdcch_config_sib1(coreset0: u32, searchspace0: u32) callconv(.c) u32 {
    return (coreset0 << 4) + searchspace0;
}

pub export fn srsran_mac_zig_paging_tbs_fits(tbs: u32, payload_len: u32) callconv(.c) u32 {
    return if (tbs >= payload_len) 1 else 0;
}

pub export fn srsran_mac_zig_paging_padding_bytes(tbs: u32, payload_len: u32) callconv(.c) u32 {
    return if (tbs >= payload_len) tbs - payload_len else 0;
}

pub export fn srsran_mac_zig_sib_tbs_fits(len: u32, tbs: u32) callconv(.c) u32 {
    return if (len <= tbs) 1 else 0;
}

pub export fn srsran_mac_zig_sib_segment_advance(is_repetition: u32, nof_txs: u32) callconv(.c) u32 {
    return if (is_repetition == 0 and nof_txs > 0) 1 else 0;
}

pub export fn srsran_mac_zig_sib_version_match(expected: u32, current: u32) callconv(.c) u32 {
    return if (expected == current) 1 else 0;
}

pub export fn srsran_mac_zig_dl_symbols_present(nof_dl_symbols: u32) callconv(.c) u32 {
    return if (nof_dl_symbols != 0) 1 else 0;
}

pub export fn srsran_mac_zig_is_msg3_lcid(lcid: u32) callconv(.c) u32 {
    // CRNTI (58), CCCH_SIZE_48 (52), CCCH_SIZE_64 (0).
    return if (lcid == 58 or lcid == 52 or lcid == 0) 1 else 0;
}

pub export fn srsran_mac_zig_is_bsr_lcid(lcid: u32) callconv(.c) u32 {
    // SHORT_BSR (57), SHORT_TRUNC_BSR (59), LONG_BSR (61), LONG_TRUNC_BSR (60).
    return if (lcid == 57 or lcid == 59 or lcid == 61 or lcid == 60) 1 else 0;
}

pub export fn srsran_mac_zig_bsr_is_positive(buffer_size: u8) callconv(.c) u32 {
    return if (buffer_size > 0) 1 else 0;
}

pub export fn srsran_mac_zig_pdu_empty(len: u32) callconv(.c) u32 {
    return if (len == 0) 1 else 0;
}

pub export fn srsran_mac_zig_list_empty(count: u32) callconv(.c) u32 {
    return if (count == 0) 1 else 0;
}

pub export fn srsran_mac_zig_conres_len_valid(len: u32, min_len: u32) callconv(.c) u32 {
    return if (len >= min_len) 1 else 0;
}

pub export fn srsran_mac_zig_slot_duration_ns(scs_mu: u32) callconv(.c) u32 {
    if (scs_mu >= 5) return 0;
    return 1_000_000 / (@as(u32, 1) << @intCast(scs_mu));
}

pub const MacLatencyUpdate = extern struct {
    count: u32,
    min_ns: i64,
    max_ns: i64,
    sum_ns: i64,
    update_max_slot: u32,
};

pub export fn srsran_mac_zig_latency_save_sample(
    count: u32,
    min_ns: i64,
    max_ns: i64,
    sum_ns: i64,
    tdiff_ns: i64,
    out_opt: ?*MacLatencyUpdate,
) callconv(.c) u32 {
    const out = out_opt orelse return 1;
    const update_max = max_ns < tdiff_ns;
    out.* = .{
        .count = count + 1,
        .min_ns = @min(min_ns, tdiff_ns),
        .max_ns = if (update_max) tdiff_ns else max_ns,
        .sum_ns = sum_ns + tdiff_ns,
        .update_max_slot = if (update_max) 1 else 0,
    };
    return 0;
}

pub const MacLatencyReport = extern struct {
    has_data: u32,
    average_ns: i64,
    min_ns: i64,
    max_ns: i64,
};

pub export fn srsran_mac_zig_latency_report(
    count: u32,
    min_ns: i64,
    max_ns: i64,
    sum_ns: i64,
    out_opt: ?*MacLatencyReport,
) callconv(.c) u32 {
    const out = out_opt orelse return 1;
    out.* = if (count > 0)
        .{ .has_data = 1, .average_ns = @divTrunc(sum_ns, @as(i64, count)), .min_ns = min_ns, .max_ns = max_ns }
    else
        .{ .has_data = 0, .average_ns = 0, .min_ns = min_ns, .max_ns = max_ns };
    return 0;
}
