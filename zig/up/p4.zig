// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P4 UP (PDCP/RLC) migration helpers.

pub export fn srsran_up_zig_pdcp_factory_nof_crypto_workers(max_nof_crypto_workers: u32) callconv(.c) u32 {
    return max_nof_crypto_workers;
}

pub export fn srsran_up_zig_pdcp_metrics_should_report(
    same_report: c_int,
    tx_counter: u32,
    rx_counter: u32,
) callconv(.c) u32 {
    if (same_report == 0) return 1;
    return if (tx_counter == rx_counter) 1 else 0;
}

pub export fn srsran_up_zig_pdcp_pdu_dc_mask() callconv(.c) u32 {
    return 0x80;
}

pub export fn srsran_up_zig_rlc_mode_class(mode: u32) callconv(.c) u32 {
    // rlc_mode: tm=0, um_bidir=1, um_unidir_ul=2, um_unidir_dl=3, am=4.
    return switch (mode) {
        0 => 0,
        1, 2, 3 => 1,
        4 => 2,
        else => 3,
    };
}

pub export fn srsran_up_zig_rlc_metrics_should_report(
    lower_counter: u32,
    higher_counter: u32,
    rx_high_counter: u32,
) callconv(.c) u32 {
    return if (lower_counter == higher_counter and lower_counter == rx_high_counter) 1 else 0;
}

pub export fn srsran_up_zig_rlc_tm_rx_sdu_length(pdu_len: u32) callconv(.c) u32 {
    return pdu_len;
}

pub export fn srsran_up_zig_rlc_tm_tx_sdu_fits(sdu_len: u32, grant_len: u32) callconv(.c) u32 {
    return if (sdu_len <= grant_len) 1 else 0;
}

pub export fn srsran_up_zig_rlc_tm_tx_sdu_empty(buf_len: u32) callconv(.c) u32 {
    return if (buf_len == 0) 1 else 0;
}

pub export fn srsran_up_zig_rlc_am_pdu_empty(buf_len: u32) callconv(.c) u32 {
    return if (buf_len == 0) 1 else 0;
}

pub export fn srsran_up_zig_rlc_am_has_payload(buf_len: u32, header_len: u32) callconv(.c) u32 {
    return if (buf_len > header_len) 1 else 0;
}

pub export fn srsran_up_zig_rlc_am_poll_requested(poll_bit: u32) callconv(.c) u32 {
    return if (poll_bit != 0) 1 else 0;
}

pub export fn srsran_up_zig_rlc_am_status_needed(status_changed: c_int, status_requested: c_int) callconv(.c) u32 {
    return if (status_changed != 0 or status_requested != 0) 1 else 0;
}
