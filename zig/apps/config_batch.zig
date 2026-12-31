// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// P1 application configuration validation/translation batch helpers.

const std = @import("std");

pub const AppsStrSpan = extern struct {
    offset: u32,
    len: u32,
};

fn containsSub(hay: []const u8, needle: []const u8) bool {
    if (needle.len == 0) return true;
    if (needle.len > hay.len) return false;
    return std.mem.indexOf(u8, hay, needle) != null;
}

pub export fn srsran_apps_zig_ru_sdr_split_driver_args(
    args_opt: ?[*]const u8,
    args_len: u32,
    out_opt: ?[*]AppsStrSpan,
    out_cap: u32,
) callconv(.c) u32 {
    if (args_len == 0) return 0;
    const args = args_opt orelse return 0;
    const out = out_opt orelse return 0;
    const slice = args[0..@as(usize, @intCast(args_len))];
    var count: u32 = 0;
    var start: usize = 0;
    var i: usize = 0;
    while (i <= slice.len) : (i += 1) {
        if (i == slice.len or slice[i] == ',') {
            if (i > start) {
                if (count < out_cap) {
                    out[count] = .{ .offset = @intCast(start), .len = @intCast(i - start) };
                    count += 1;
                } else {
                    break;
                }
            }
            start = i + 1;
        }
    }
    return count;
}

pub export fn srsran_apps_zig_ru_sdr_extract_zmq_ports(
    args_opt: ?[*]const u8,
    args_len: u32,
    port_id_opt: ?[*]const u8,
    port_id_len: u32,
    out_opt: ?[*]AppsStrSpan,
    out_cap: u32,
) callconv(.c) u32 {
    if (args_len == 0 or port_id_len == 0) return 0;
    const args = args_opt orelse return 0;
    const port_id = port_id_opt orelse return 0;
    const out = out_opt orelse return 0;
    const slice = args[0..@as(usize, @intCast(args_len))];
    const port = port_id[0..@as(usize, @intCast(port_id_len))];
    var count: u32 = 0;
    var start: usize = 0;
    var i: usize = 0;
    while (i <= slice.len) : (i += 1) {
        if (i == slice.len or slice[i] == ',') {
            if (i > start) {
                const token = slice[start..i];
                if (containsSub(token, port)) {
                    if (count < out_cap) {
                        if (std.mem.indexOfScalar(u8, token, '=')) |eq| {
                            out[count] = .{ .offset = @intCast(start + eq + 1), .len = @intCast(token.len - eq - 1) };
                        } else {
                            out[count] = .{ .offset = @intCast(start), .len = @intCast(token.len) };
                        }
                        count += 1;
                    } else {
                        break;
                    }
                }
            }
            start = i + 1;
        }
    }
    return count;
}

pub export fn srsran_apps_zig_ru_sdr_calibrate_center_freq(
    center_freq_hz: f64,
    freq_offset_hz: f64,
    calibration_ppm: f64,
) callconv(.c) f64 {
    return (center_freq_hz + freq_offset_hz) * (1.0 + calibration_ppm * 1e-6);
}

pub export fn srsran_apps_zig_ru_sdr_lo_offset_normal(lo_offset_mhz: f64) callconv(.c) u32 {
    return if (std.math.isNormal(lo_offset_mhz)) 1 else 0;
}

pub const RuSdrLowerPhyParams = extern struct {
    bandwidth_rb: u32,
    has_time_alignment_calibration: u32,
    time_alignment_calibration: i32,
    max_processing_delay_slot: u32,
    is_zmq: u32,
    execution_profile: u32,
    gain_backoff_db: f32,
    power_ceiling_dbfs: f32,
    enable_clipping: u32,
};

pub const RuSdrLowerPhyResult = extern struct {
    time_alignment_calibration: i32,
    baseband_rx_buffer_size_policy: u32,
    max_nof_prach_concurrent_requests: u32,
    input_gain_db: f32,
    ceiling_dbfs: f32,
    enable_clipping: u32,
    full_scale_lin: f32,
};

pub export fn srsran_apps_zig_ru_sdr_lower_phy_config(
    params_opt: ?*const RuSdrLowerPhyParams,
    result_opt: ?*RuSdrLowerPhyResult,
) callconv(.c) u32 {
    const p = params_opt orelse return 1;
    const r = result_opt orelse return 1;
    const tac: i32 = if (p.has_time_alignment_calibration != 0) p.time_alignment_calibration else 0;
    const policy: u32 = if (p.is_zmq != 0)
        0 // lower_phy_baseband_buffer_size_policy::slot
    else if (p.execution_profile == 1)
        2 // single_packet
    else
        2; // single_packet
    const bandwidth_sc: f32 = @floatFromInt(12 * p.bandwidth_rb);
    r.* = .{
        .time_alignment_calibration = tac,
        .baseband_rx_buffer_size_policy = policy,
        .max_nof_prach_concurrent_requests = p.max_processing_delay_slot + 2,
        .input_gain_db = -10.0 * @log10(bandwidth_sc) - p.gain_backoff_db,
        .ceiling_dbfs = p.power_ceiling_dbfs,
        .enable_clipping = p.enable_clipping,
        .full_scale_lin = 1.0,
    };
    return 0;
}

pub const RuSdrRadioFreqParams = extern struct {
    cell_tx_freq_hz: f64,
    cell_rx_freq_hz: f64,
    center_freq_offset_hz: f64,
    lo_offset_mhz: f64,
    calibrate_clock_ppm: f64,
};

pub const RuSdrRadioFreqResult = extern struct {
    center_tx_freq_cal_hz: f64,
    center_rx_freq_cal_hz: f64,
    lo_tx_freq_cal_hz: f64,
    lo_rx_freq_cal_hz: f64,
    lo_offset_normal: u32,
};

pub export fn srsran_apps_zig_ru_sdr_radio_cell_freqs(
    params_opt: ?*const RuSdrRadioFreqParams,
    result_opt: ?*RuSdrRadioFreqResult,
) callconv(.c) void {
    const p = params_opt orelse return;
    const r = result_opt orelse return;
    const center_tx = srsran_apps_zig_ru_sdr_calibrate_center_freq(p.cell_tx_freq_hz, p.center_freq_offset_hz, p.calibrate_clock_ppm);
    const center_rx = srsran_apps_zig_ru_sdr_calibrate_center_freq(p.cell_rx_freq_hz, p.center_freq_offset_hz, p.calibrate_clock_ppm);
    const lo_tx = srsran_apps_zig_ru_sdr_calibrate_center_freq(p.cell_tx_freq_hz + p.lo_offset_mhz * 1e6, p.center_freq_offset_hz, p.calibrate_clock_ppm);
    const lo_rx = srsran_apps_zig_ru_sdr_calibrate_center_freq(p.cell_rx_freq_hz + p.lo_offset_mhz * 1e6, p.center_freq_offset_hz, p.calibrate_clock_ppm);
    r.* = .{
        .center_tx_freq_cal_hz = center_tx,
        .center_rx_freq_cal_hz = center_rx,
        .lo_tx_freq_cal_hz = lo_tx,
        .lo_rx_freq_cal_hz = lo_rx,
        .lo_offset_normal = srsran_apps_zig_ru_sdr_lo_offset_normal(p.lo_offset_mhz),
    };
}

pub export fn srsran_apps_zig_ru_sdr_zmq_addr_index(
    sector: u32,
    port: u32,
    nof_antennas: u32,
    nof_addrs: u32,
    out_index_opt: ?*u32,
) callconv(.c) u32 {
    const out_index = out_index_opt orelse return 1;
    out_index.* = 0;
    const idx = @as(u64, sector) * @as(u64, nof_antennas) + @as(u64, port);
    if (idx >= @as(u64, nof_addrs)) return 1;
    out_index.* = @intCast(idx);
    return 0;
}

pub export fn srsran_apps_zig_ru_sdr_worker_profile(is_zmq: u32, execution_profile: u32) callconv(.c) u32 {
    return if (is_zmq != 0) 0 else execution_profile;
}

pub export fn srsran_apps_zig_cu_up_e1ap_metrics_period(
    enable_e1ap: u32,
    enable_log_metrics: u32,
    report_period_ms: u32,
) callconv(.c) u32 {
    return if (enable_e1ap != 0 and enable_log_metrics != 0) report_period_ms else 0;
}

pub export fn srsran_apps_zig_cu_up_pdcp_metrics_period(
    enable_pdcp: u32,
    report_period_ms: u32,
) callconv(.c) u32 {
    return if (enable_pdcp != 0) report_period_ms else 0;
}

const cu_up_default_qos_list = [_]u16{
    1,  2,  3,  4,  65, 66, 67, 5,  6,  7,  8,  9,
    10, 69, 70, 82, 83, 84, 85, 86, 87, 88, 89, 90,
};

pub export fn srsran_apps_zig_cu_up_default_qos_list(
    out_opt: ?[*]u16,
    out_cap: u32,
) callconv(.c) u32 {
    const out = out_opt orelse return 0;
    var n: u32 = 0;
    while (n < out_cap and n < cu_up_default_qos_list.len) : (n += 1) {
        out[n] = cu_up_default_qos_list[n];
    }
    return n;
}

pub const CuUpQosInput = extern struct {
    five_qi: u16,
    t_notify_ms: i32,
    queue_size: u32,
    batch_size: u32,
};

pub const CuUpQosOutput = extern struct {
    five_qi: u16,
    pdcp_metrics_period_ms: u32,
    warn_on_drop: u32,
    test_mode: u32,
    dl_t_notif_timer_ms: i32,
    queue_size: u32,
    batch_size: u32,
};

pub export fn srsran_apps_zig_cu_up_translate_qos(
    in_opt: ?[*]const CuUpQosInput,
    count: u32,
    enable_pdcp: u32,
    report_period_ms: u32,
    warn_on_drop: u32,
    test_mode: u32,
    out_opt: ?[*]CuUpQosOutput,
    out_duplicate_index_opt: ?*u32,
) callconv(.c) u32 {
    const in = in_opt orelse return 1;
    const out = out_opt orelse return 1;
    const dup_idx = out_duplicate_index_opt orelse return 1;
    dup_idx.* = 0;
    const metrics_period = srsran_apps_zig_cu_up_pdcp_metrics_period(enable_pdcp, report_period_ms);
    var i: u32 = 0;
    while (i < count) : (i += 1) {
        var j: u32 = 0;
        while (j < i) : (j += 1) {
            if (in[j].five_qi == in[i].five_qi) {
                dup_idx.* = i;
                return 1;
            }
        }
        out[i] = .{
            .five_qi = in[i].five_qi,
            .pdcp_metrics_period_ms = metrics_period,
            .warn_on_drop = warn_on_drop,
            .test_mode = test_mode,
            .dl_t_notif_timer_ms = in[i].t_notify_ms,
            .queue_size = in[i].queue_size,
            .batch_size = in[i].batch_size,
        };
    }
    return 0;
}

pub export fn srsran_apps_zig_cu_up_pcap_flags(
    e1ap_enabled: u32,
    n3_enabled: u32,
    f1u_enabled: u32,
) callconv(.c) u32 {
    var flags: u32 = 0;
    if (e1ap_enabled != 0) flags |= 1;
    if (n3_enabled != 0) flags |= 2;
    if (f1u_enabled != 0) flags |= 4;
    return flags;
}

pub const E2ConfigFlags = extern struct {
    kpm_enabled: u32,
    rc_enabled: u32,
    ccc_enabled: u32,
    pcap_e2ap_enabled: u32,
};

pub export fn srsran_apps_zig_e2_config_flags(
    kpm_enabled: u32,
    rc_enabled: u32,
    ccc_input_enabled: u32,
    force_ccc_disabled: u32,
    pcap_enabled: u32,
    out_opt: ?*E2ConfigFlags,
) callconv(.c) u32 {
    const out = out_opt orelse return 1;
    out.* = .{
        .kpm_enabled = if (kpm_enabled != 0) 1 else 0,
        .rc_enabled = if (rc_enabled != 0) 1 else 0,
        .ccc_enabled = if (force_ccc_disabled != 0) 0 else if (ccc_input_enabled != 0) 1 else 0,
        .pcap_e2ap_enabled = if (pcap_enabled != 0) 1 else 0,
    };
    return 0;
}

pub export fn srsran_apps_zig_fapi_worker_config(
    l2_nof_slots_ahead: u32,
    nof_cells: u32,
    out_nof_cells_opt: ?*u32,
) callconv(.c) u32 {
    const out_nof_cells = out_nof_cells_opt orelse return 0;
    out_nof_cells.* = 0;
    if (l2_nof_slots_ahead == 0) return 0;
    out_nof_cells.* = nof_cells;
    return 1;
}

pub const RuDummyConfigParams = extern struct {
    metrics_enabled: u32,
    scs: u32,
    nof_sectors: u32,
    max_processing_delay_slots: u32,
    dl_processing_delay: u32,
    time_scaling: f32,
};

pub export fn srsran_apps_zig_ru_dummy_config(
    metrics_enabled: u32,
    scs: u32,
    nof_sectors: u32,
    max_processing_delay_slots: u32,
    dl_processing_delay: u32,
    time_scaling: f32,
    out_opt: ?*RuDummyConfigParams,
) callconv(.c) u32 {
    const out = out_opt orelse return 1;
    out.* = .{
        .metrics_enabled = if (metrics_enabled != 0) 1 else 0,
        .scs = scs,
        .nof_sectors = nof_sectors,
        .max_processing_delay_slots = max_processing_delay_slots,
        .dl_processing_delay = dl_processing_delay,
        .time_scaling = time_scaling,
    };
    return 0;
}

pub export fn srsran_apps_zig_dynamic_worker_blocking_mode(
    ru_is_sdr: u32,
    ru_is_zmq: u32,
) callconv(.c) u32 {
    return if (ru_is_sdr != 0 and ru_is_zmq != 0) 1 else 0;
}

pub export fn srsran_apps_zig_validate_compose3(a: u32, b: u32, c: u32) callconv(.c) u32 {
    return if (a != 0 and b != 0 and c != 0) 1 else 0;
}

pub export fn srsran_apps_zig_validate_compose1(a: u32) callconv(.c) u32 {
    return if (a != 0) 1 else 0;
}

pub const WorkerMainPoolConfig = extern struct {
    has_nof_main_pool_threads: u32,
    nof_main_pool_threads: u32,
    main_pool_task_queue_size: u32,
    main_pool_backoff_period_us: u32,
};

pub export fn srsran_apps_zig_translate_worker_main_pool_config(
    has_nof_threads: u32,
    nof_threads: u32,
    task_queue_size: u32,
    backoff_period_us: u32,
    out_opt: ?*WorkerMainPoolConfig,
) callconv(.c) u32 {
    const out = out_opt orelse return 1;
    out.* = .{
        .has_nof_main_pool_threads = if (has_nof_threads != 0) 1 else 0,
        .nof_main_pool_threads = if (has_nof_threads != 0) nof_threads else 0,
        .main_pool_task_queue_size = task_queue_size,
        .main_pool_backoff_period_us = backoff_period_us,
    };
    return 0;
}
