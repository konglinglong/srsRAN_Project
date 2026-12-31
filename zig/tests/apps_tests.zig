// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");
const apps = @import("apps");

test "M11 CPU affinity parser" {
    const available_bits = [_]u8{0x0F};
    var ranges: [8]apps.CpuRange = undefined;
    var result: apps.CpuParseResult = undefined;
    var count: u32 = 0;

    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_parse_cpu_affinity("0", 1, &available_bits, available_bits.len, 8, &ranges, ranges.len, &count, &result));
    try std.testing.expectEqual(@as(u32, 1), count);
    try std.testing.expectEqual(@as(u32, 0), ranges[0].start);
    try std.testing.expectEqual(@as(u32, 1), ranges[0].end);

    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_parse_cpu_affinity("0,1,3", 5, &available_bits, available_bits.len, 8, &ranges, ranges.len, &count, &result));
    try std.testing.expectEqual(@as(u32, 3), count);
    try std.testing.expectEqual(@as(u32, 0), ranges[0].start);
    try std.testing.expectEqual(@as(u32, 1), ranges[1].start);
    try std.testing.expectEqual(@as(u32, 3), ranges[2].start);

    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_parse_cpu_affinity("0-2", 3, &available_bits, available_bits.len, 8, &ranges, ranges.len, &count, &result));
    try std.testing.expectEqual(@as(u32, 1), count);
    try std.testing.expectEqual(@as(u32, 0), ranges[0].start);
    try std.testing.expectEqual(@as(u32, 3), ranges[0].end);

    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_parse_cpu_affinity("0-1,3", 5, &available_bits, available_bits.len, 8, &ranges, ranges.len, &count, &result));
    try std.testing.expectEqual(@as(u32, 2), count);
    try std.testing.expectEqual(@as(u32, 2), ranges[0].end);
    try std.testing.expectEqual(@as(u32, 3), ranges[1].start);

    // Unavailable CPU.
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_parse_cpu_affinity("4", 1, &available_bits, available_bits.len, 8, &ranges, ranges.len, &count, &result));
    try std.testing.expectEqual(@as(u32, 2), result.code);
    try std.testing.expectEqual(@as(u32, 4), result.cpu);
    try std.testing.expectEqualStrings("4", result.token.?[0..result.token_len]);

    // Invalid integer.
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_parse_cpu_affinity("abc", 3, &available_bits, available_bits.len, 8, &ranges, ranges.len, &count, &result));
    try std.testing.expectEqual(@as(u32, 1), result.code);
    try std.testing.expectEqualStrings("abc", result.token.?[0..result.token_len]);

    // Invalid range order.
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_parse_cpu_affinity("2-2", 3, &available_bits, available_bits.len, 8, &ranges, ranges.len, &count, &result));
    try std.testing.expectEqual(@as(u32, 6), result.code);
    try std.testing.expectEqual(@as(u32, 2), result.range_start);
    try std.testing.expectEqual(@as(u32, 2), result.range_end);

    // Range with empty component.
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_parse_cpu_affinity("0-", 2, &available_bits, available_bits.len, 8, &ranges, ranges.len, &count, &result));
    try std.testing.expectEqual(@as(u32, 3), result.code);

    // Trailing comma yields an empty entry.
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_parse_cpu_affinity("0,", 2, &available_bits, available_bits.len, 8, &ranges, ranges.len, &count, &result));
    try std.testing.expectEqual(@as(u32, 1), result.code);
    try std.testing.expectEqual(@as(u32, 0), result.token_len);
}

test "M11 RU OFH application configuration validation" {
    var dl_ports = [_]u32{0};
    var ul_ports = [_]u32{0};
    var prach_ports = [_]u32{4};
    var params = apps.RuOfhCellParams{
        .syms_per_slot = 14,
        .slots_per_subframe = 2,
        .t1a_min_cp_dl_us = 258,
        .t1a_max_cp_dl_us = 500,
        .t1a_min_cp_ul_us = 285,
        .t1a_max_cp_ul_us = 500,
        .t1a_min_up_us = 85,
        .t1a_max_up_us = 300,
        .nof_antennas_dl = 1,
        .nof_antennas_ul = 1,
        .nof_prach_ports = 1,
        .dl_ports = &dl_ports,
        .nof_dl_ports = 1,
        .ul_ports = &ul_ports,
        .nof_ul_ports = 1,
        .prach_ports = &prach_ports,
        .nof_prach_port_ids = 1,
        .scaling_kind = 2,
        .has_backoff = 0,
        .ru_reference_level_dbfs = -12.0,
        .subcarrier_rms_backoff_db = 30.0,
        .iq_scaling = 0.1,
    };
    var symbol_duration: f64 = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    try std.testing.expectApproxEqAbs(@as(f64, 1000.0 / 28.0), symbol_duration, 1e-9);

    params.t1a_max_cp_dl_us = params.t1a_min_cp_dl_us + 10;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.t1a_max_cp_dl_us = 500;

    params.t1a_max_cp_ul_us = params.t1a_min_cp_ul_us + 10;
    try std.testing.expectEqual(@as(i32, 2), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.t1a_max_cp_ul_us = 500;

    params.t1a_max_up_us = params.t1a_min_up_us + 10;
    try std.testing.expectEqual(@as(i32, 3), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.t1a_max_up_us = 300;

    params.nof_dl_ports = 0;
    try std.testing.expectEqual(@as(i32, 4), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.nof_dl_ports = 1;

    var ul_ports2 = [_]u32{ 0, 1 };
    params.nof_antennas_ul = 2;
    try std.testing.expectEqual(@as(i32, 5), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.ul_ports = &ul_ports2;
    params.nof_ul_ports = 2;
    try std.testing.expectEqual(@as(i32, 6), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.nof_antennas_ul = 1;
    params.nof_ul_ports = 1;
    params.ul_ports = &ul_ports;
    params.nof_prach_ports = 2;
    try std.testing.expectEqual(@as(i32, 7), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.nof_prach_ports = 1;

    var dup_ports = [_]u32{ 0, 0 };
    params.dl_ports = &dup_ports;
    params.nof_dl_ports = 2;
    params.nof_antennas_dl = 2;
    try std.testing.expectEqual(@as(i32, 8), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.dl_ports = &dl_ports;
    params.nof_dl_ports = 1;
    params.nof_antennas_dl = 1;

    params.ul_ports = &dup_ports;
    params.nof_ul_ports = 2;
    try std.testing.expectEqual(@as(i32, 9), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.ul_ports = &ul_ports;
    params.nof_ul_ports = 1;

    params.prach_ports = &dup_ports;
    params.nof_prach_port_ids = 2;
    try std.testing.expectEqual(@as(i32, 10), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.prach_ports = &prach_ports;
    params.nof_prach_port_ids = 1;

    params.scaling_kind = 1;
    params.has_backoff = 1;
    params.ru_reference_level_dbfs = 0.0;
    params.subcarrier_rms_backoff_db = 0.0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.ru_reference_level_dbfs = 1.0;
    try std.testing.expectEqual(@as(i32, 11), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.ru_reference_level_dbfs = std.math.nan(f32);
    try std.testing.expectEqual(@as(i32, 11), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.ru_reference_level_dbfs = -12.0;
    params.subcarrier_rms_backoff_db = -1.0;
    try std.testing.expectEqual(@as(i32, 12), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.scaling_kind = 2;
    params.iq_scaling = -0.1;
    try std.testing.expectEqual(@as(i32, 13), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));
    params.scaling_kind = 0;
    try std.testing.expectEqual(@as(i32, 14), apps.srsran_apps_zig_validate_ru_ofh_cell(&params, &symbol_duration));

    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_ru_ofh_top(1, 2, 1, 1));
    try std.testing.expectEqual(@as(i32, 2), apps.srsran_apps_zig_validate_ru_ofh_top(1, 1, 2, 1));
    try std.testing.expectEqual(@as(i32, 3), apps.srsran_apps_zig_validate_ru_ofh_top(1, 1, 1, 2));
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_ofh_top(1, 1, 1, 1));
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_ru_ofh_hal(1, 0, 1));
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_ofh_hal(1, 5, 1));
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_ofh_hal(1, 0, 0));
}

test "M11 RU OFH translation helpers" {
    var sym_start: u32 = 0;
    var sym_end: u32 = 0;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_ru_ofh_rx_symbols(3, 5, 1000.0, &sym_start, &sym_end));
    try std.testing.expectEqual(@as(u32, 3), sym_start);
    try std.testing.expectEqual(@as(u32, 5), sym_end);
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_ru_ofh_rx_symbols(3, 4, 2000.0, &sym_start, &sym_end));
    try std.testing.expectEqual(@as(u32, 1), sym_start);
    try std.testing.expectEqual(@as(u32, 2), sym_end);
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_ru_ofh_rx_symbols(3, 4, 0.0, &sym_start, &sym_end));

    var out_syms: [6]u32 = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_ru_ofh_tx_symbols(6, 4, 10, 8, 14, 12, 2000.0, &out_syms));
    try std.testing.expectEqualSlices(u32, &[_]u32{ 3, 2, 5, 4, 7, 6 }, &out_syms);

    var mac: [6]u8 = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_parse_mac_address("70:b3:d5:e1:5b:06", 17, &mac));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0x70, 0xb3, 0xd5, 0xe1, 0x5b, 0x06 }, &mac);
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_parse_mac_address("a:b:c:d:e:f", 11, &mac));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0x0a, 0x0b, 0x0c, 0x0d, 0x0e, 0x0f }, &mac);
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_parse_mac_address("70:b3:d5:e1:5b", 14, &mac));
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_parse_mac_address("zz:b3:d5:e1:5b:06", 17, &mac));
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_parse_mac_address("", 0, &mac));
}

test "M11 gNB slice autoderivation" {
    const du_sst = [_]u32{ 1, 1, 2, 2 };
    const du_sd = [_]u32{ 0xffffff, 0xffffff, 5, 5 };
    const cu_sst = [_]u32{1};
    const cu_sd = [_]u32{0xffffff};
    var out_sst: [4]u32 = undefined;
    var out_sd: [4]u32 = undefined;
    var out_count: u32 = 0;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_autoderive_slices(&du_sst, &du_sd, du_sst.len, &cu_sst, &cu_sd, cu_sst.len, &out_sst, &out_sd, out_sst.len, &out_count));
    try std.testing.expectEqual(@as(u32, 1), out_count);
    try std.testing.expectEqual(@as(u32, 2), out_sst[0]);
    try std.testing.expectEqual(@as(u32, 5), out_sd[0]);

    const cu_sst_all = [_]u32{ 1, 2 };
    const cu_sd_all = [_]u32{ 0xffffff, 5 };
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_autoderive_slices(&du_sst, &du_sd, du_sst.len, &cu_sst_all, &cu_sd_all, cu_sst_all.len, &out_sst, &out_sd, out_sst.len, &out_count));
    try std.testing.expectEqual(@as(u32, 0), out_count);
}

test "M11 metrics and signal helpers" {
    var cpu_pct: f32 = 0;
    var util: f32 = 0;
    var memory_bytes: u32 = 0;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_measurements_to_metrics(1000, 1_000_000, 250, 250, 1024, &cpu_pct, &util, &memory_bytes));
    try std.testing.expectApproxEqAbs(@as(f32, 0.5), cpu_pct, 1e-6);
    try std.testing.expectApproxEqAbs(@as(f32, 0.0005), util, 1e-9);
    try std.testing.expectEqual(@as(u32, 1024 * 1024), memory_bytes);

    try std.testing.expectEqual(@as(u64, 10), apps.srsran_apps_zig_calculate_energy_diff(20, 10));
    try std.testing.expectEqual(@as(u64, std.math.maxInt(u64) - 5), apps.srsran_apps_zig_calculate_energy_diff(5, 10));
    try std.testing.expectApproxEqAbs(@as(f64, 10.0), apps.srsran_apps_zig_power_usage_watts(1000, 100), 1e-12);

    // Lifecycle state and command splitting.
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_app_lifecycle_reset());
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_is_app_running());
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_request_app_stop());
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_is_app_running());
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_wait_for_app_stop(1));
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_wait_for_app_stop(0));

    var offsets: [8]u32 = undefined;
    var lengths: [8]u32 = undefined;
    var token_count: u32 = 0;
    const cmd = "a;b;;c;";
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_split_command_list(cmd.ptr, cmd.len, ';', &offsets, &lengths, offsets.len, &token_count));
    try std.testing.expectEqual(@as(u32, 3), token_count);
    try std.testing.expectEqualStrings("a", cmd[offsets[0]..][0..lengths[0]]);
    try std.testing.expectEqualStrings("b", cmd[offsets[1]..][0..lengths[1]]);
    try std.testing.expectEqualStrings("c", cmd[offsets[2]..][0..lengths[2]]);
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_split_command_list(cmd.ptr, cmd.len, ';', null, null, 0, &token_count));
    try std.testing.expectEqual(@as(u32, 0), token_count);
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_split_command_list(cmd.ptr, cmd.len, ';', &offsets, &lengths, 2, &token_count));

    // Registering handlers should succeed; signals are not raised by this test.
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_register_cleanup_signal_handler(dummySignal));
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_register_interrupt_signal_handler(dummySignal));
}

fn dummySignal(sig: c_int) callconv(.c) void {
    _ = sig;
}

test "M11 SDR Radio Unit configuration validation" {
    var cell = apps.RuSdrCellParams{
        .common_scs = 0,
        .prach_format = 4,
        .channel_bw_mhz = 20,
        .is_fdd = 0,
        .cp_length_tc = 1024,
    };
    var params = apps.RuSdrValidateParams{
        .nof_cell_affinities = 1,
        .nof_cells = 1,
        .cells = @ptrCast(&cell),
        .srate_mhz = 23.04,
        .transmission_mode = "continuous",
        .transmission_mode_len = 10,
        .device_driver = "uhd",
        .device_driver_len = 3,
        .lphy_dl_throttling = 0.5,
        .power_ramping_time_us = 0.0,
        .gain_backoff_db = 12.0,
        .power_ceiling_dbfs = -0.1,
    };
    var result: apps.RuSdrValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 0), result.code);
    try std.testing.expectApproxEqAbs(@as(f32, 1000.0), result.slot_duration_us, 1e-3);

    // Cell affinity count mismatch.
    params.nof_cell_affinities = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 1), result.code);
    params.nof_cell_affinities = 1;

    // Reference time sample accuracy.
    params.srate_mhz = 23.045;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 2), result.code);
    params.srate_mhz = 23.04;

    // Same-port transmission with FDD cell.
    params.transmission_mode = "same-port";
    params.transmission_mode_len = 9;
    cell.is_fdd = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 3), result.code);
    params.transmission_mode = "continuous";
    params.transmission_mode_len = 10;
    cell.is_fdd = 0;

    // PRACH preamble sample accuracy with alternative sampling rate list.
    cell.cp_length_tc = 256;
    params.srate_mhz = 11.52;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 4), result.code);
    try std.testing.expectEqual(@as(u32, 0), result.cell_index);
    try std.testing.expectEqual(@as(u32, 6), result.nof_valid_rates);
    try std.testing.expectApproxEqAbs(@as(f64, 23.04), result.valid_rates[0], 1e-9);
    try std.testing.expectApproxEqAbs(@as(f64, 184.32), result.valid_rates[5], 1e-9);
    cell.cp_length_tc = 1024;
    params.srate_mhz = 23.04;

    // Discontinuous transmission power ramping limit.
    params.transmission_mode = "discontinuous";
    params.transmission_mode_len = 13;
    params.power_ramping_time_us = 2000.5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 5), result.code);
    try std.testing.expectApproxEqAbs(@as(f32, 1000.0), result.slot_duration_us, 1e-3);
    params.power_ramping_time_us = 0.0;

    // Lower PHY throttling range [0, 1).
    params.transmission_mode = "continuous";
    params.transmission_mode_len = 10;
    params.lphy_dl_throttling = 1.0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 6), result.code);
    params.lphy_dl_throttling = std.math.nan(f32);
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 6), result.code);
    params.lphy_dl_throttling = 0.0;

    // Discontinuous transmission with ZMQ driver.
    params.transmission_mode = "same-port";
    params.transmission_mode_len = 9;
    params.device_driver = "zmq";
    params.device_driver_len = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 7), result.code);
    params.transmission_mode = "continuous";
    params.transmission_mode_len = 10;
    params.device_driver = "uhd";
    params.device_driver_len = 3;

    // Negative power ramping time.
    params.power_ramping_time_us = -1.0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 8), result.code);
    params.power_ramping_time_us = 0.0;

    // Amplitude control constraints report both invalid values.
    params.gain_backoff_db = -1.0;
    params.power_ceiling_dbfs = 0.1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 9), result.code);
    try std.testing.expectEqual(@as(u32, 3), result.amplitude_flags);
    params.gain_backoff_db = 0.0;
    params.power_ceiling_dbfs = 0.0;
    params.power_ceiling_dbfs = 0.1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 9), result.code);
    try std.testing.expectEqual(@as(u32, 2), result.amplitude_flags);
    params.gain_backoff_db = 12.0;
    params.power_ceiling_dbfs = -0.1;

    // Sampling rate below channel bandwidth.
    params.srate_mhz = 15.36;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 10), result.code);
    try std.testing.expectEqual(@as(u32, 20), result.channel_bw_mhz);

    // Null input validation.
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_ru_sdr_config(null, &result));
}

test "M11 DU low configuration validation" {
    var params = apps.DuLowValidateParams{
        .max_pucch_concurrency = 0,
        .max_pusch_and_srs_concurrency = 1,
        .max_pdsch_concurrency = 0,
        .max_concurrency = 8,
        .pdsch_processor_type = "auto",
        .pdsch_processor_type_len = 4,
        .pusch_sinr_calc_method = "post_equalization",
        .pusch_sinr_calc_method_len = 17,
        .pusch_decoder_max_iterations = 6,
        .phy_rx_symbols_filename_len = 0,
        .has_phy_rx_symbols_port = 1,
        .phy_rx_symbols_port = 0,
        .nof_antennas_ul_first_cell = 1,
    };
    var result: apps.DuLowValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_low_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 0), result.code);

    // IQ dump port out of range.
    params.phy_rx_symbols_filename_len = 1;
    params.has_phy_rx_symbols_port = 1;
    params.phy_rx_symbols_port = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_low_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 1), result.code);
    params.phy_rx_symbols_filename_len = 0;

    // Expert PHY validation reports both invalid fields.
    params.pusch_sinr_calc_method = "bad";
    params.pusch_sinr_calc_method_len = 3;
    params.pusch_decoder_max_iterations = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_low_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 2), result.code);
    try std.testing.expectEqual(@as(u32, 3), result.flags);
    params.pusch_sinr_calc_method = "evm";
    params.pusch_sinr_calc_method_len = 3;
    params.pusch_decoder_max_iterations = 1;

    // Thread configuration validation reports all invalid fields.
    params.max_pucch_concurrency = 9;
    params.max_pusch_and_srs_concurrency = 9;
    params.pdsch_processor_type = "bad";
    params.pdsch_processor_type_len = 3;
    params.max_pdsch_concurrency = 9;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_low_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 3), result.code);
    try std.testing.expectEqual(@as(u32, 15), result.flags);

    // Boundary values equal to max concurrency are accepted.
    params.max_pucch_concurrency = 8;
    params.max_pusch_and_srs_concurrency = 8;
    params.pdsch_processor_type = "flexible";
    params.pdsch_processor_type_len = 8;
    params.max_pdsch_concurrency = 8;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_low_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 0), result.code);

    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_low_config(null, &result));
}

test "M11 CU-UP configuration validation" {
    var qos = [_]apps.CuUpQosParams{
        .{ .five_qi = 9, .mode = "am", .mode_len = 2 },
        .{ .five_qi = 5, .mode = "um-bidir", .mode_len = 8 },
    };
    var params = apps.CuUpValidateParams{
        .qos = &qos,
        .nof_qos = qos.len,
        .cu_up_trace_enabled = 0,
        .tracing_enabled = 0,
        .attach_detach_period_ms = 0,
        .reestablish_period_ms = 0,
    };
    var result: apps.CuUpValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_up_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 0), result.code);

    // Invalid RLC mode reports the offending entry index.
    qos[1].mode = "um";
    qos[1].mode_len = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_up_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 1), result.code);
    try std.testing.expectEqual(@as(u32, 1), result.qos_index);
    qos[1].mode = "um-bidir";
    qos[1].mode_len = 8;

    // Trace requires tracing enabled.
    params.cu_up_trace_enabled = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_up_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 2), result.code);
    params.tracing_enabled = 1;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_up_config(&params, &result));

    // Attach-detach and re-establish test modes are mutually exclusive.
    params.attach_detach_period_ms = 100;
    params.reestablish_period_ms = 100;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_up_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 3), result.code);
    params.reestablish_period_ms = 0;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_up_config(&params, &result));

    // Invalid empty QoS vector is allowed, but null pointer with count is rejected.
    params.nof_qos = 0;
    params.qos = null;
    params.cu_up_trace_enabled = 0;
    params.attach_detach_period_ms = 0;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_up_config(&params, &result));
    params.nof_qos = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_up_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 11), result.code);

    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_up_config(null, &result));
}

test "M11 Split 6 O-DU low configuration validation" {
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_split6_o_du_low_config(1, 0));
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_split6_o_du_low_config(0, 1));
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_split6_o_du_low_config(1, 1));
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_split6_o_du_low_config(0, 0));
}

test "M11 CU-CP AMF configuration validation" {
    var amfs = [_]apps.CuCpAmfItemParams{
        .{ .ip_addr = "127.0.0.1", .ip_addr_len = 9, .tas_offset = 0, .nof_tas = 1 },
    };
    var tas = [_]apps.CuCpAmfTaParams{
        .{ .tac = 7, .plmns_offset = 0, .nof_plmns = 1 },
    };
    var plmns = [_]apps.CuCpAmfPlmnParams{
        .{ .plmn_id = "00101", .plmn_id_len = 5, .nof_slices = 1 },
    };
    var params = apps.CuCpAmfValidateParams{
        .amfs = &amfs,
        .nof_amfs = 1,
        .tas = &tas,
        .nof_tas = 1,
        .plmns = &plmns,
        .nof_plmns = 1,
    };
    var result: apps.CuCpAmfValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_cp_amf_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 0), result.code);

    // Empty AMF address.
    amfs[0].ip_addr_len = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_amf_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 1), result.code);
    amfs[0].ip_addr_len = 9;

    // Empty TAI slice support list.
    plmns[0].nof_slices = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_amf_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 4), result.code);
    try std.testing.expectEqual(@as(u32, 0), result.plmn_index);
    plmns[0].nof_slices = 1;

    // Duplicate PLMN across tracking areas within one AMF.
    var tas2 = [_]apps.CuCpAmfTaParams{
        .{ .tac = 7, .plmns_offset = 0, .nof_plmns = 1 },
        .{ .tac = 7, .plmns_offset = 0, .nof_plmns = 1 },
    };
    var plmns1 = [_]apps.CuCpAmfPlmnParams{
        .{ .plmn_id = "00101", .plmn_id_len = 5, .nof_slices = 1 },
    };
    var params_tas = apps.CuCpAmfValidateParams{
        .amfs = &amfs,
        .nof_amfs = 1,
        .tas = &tas2,
        .nof_tas = 2,
        .plmns = &plmns1,
        .nof_plmns = 1,
    };
    amfs[0].nof_tas = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_amf_config(&params_tas, &result));
    try std.testing.expectEqual(@as(u32, 2), result.code);
    amfs[0].nof_tas = 1;

    // Duplicate PLMN across AMFs.
    var amfs2 = [_]apps.CuCpAmfItemParams{
        .{ .ip_addr = "127.0.0.1", .ip_addr_len = 9, .tas_offset = 0, .nof_tas = 1 },
        .{ .ip_addr = "127.0.0.2", .ip_addr_len = 9, .tas_offset = 1, .nof_tas = 1 },
    };
    var tas_global = [_]apps.CuCpAmfTaParams{
        .{ .tac = 7, .plmns_offset = 0, .nof_plmns = 1 },
        .{ .tac = 8, .plmns_offset = 1, .nof_plmns = 1 },
    };
    var plmns_global = [_]apps.CuCpAmfPlmnParams{
        .{ .plmn_id = "00101", .plmn_id_len = 5, .nof_slices = 1 },
        .{ .plmn_id = "00101", .plmn_id_len = 5, .nof_slices = 1 },
    };
    var params_global = apps.CuCpAmfValidateParams{
        .amfs = &amfs2,
        .nof_amfs = 2,
        .tas = &tas_global,
        .nof_tas = 2,
        .plmns = &plmns_global,
        .nof_plmns = 2,
    };
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_amf_config(&params_global, &result));
    try std.testing.expectEqual(@as(u32, 3), result.code);
    try std.testing.expectEqual(@as(u32, 1), result.amf_index);

    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_amf_config(null, &result));
}

test "M11 CU-CP mobility configuration validation" {
    var reports = [_]apps.CuCpReportParams{
        .{
            .report_cfg_id = 1,
            .report_type = "event_triggered",
            .report_type_len = 15,
            .has_event_triggered = 1,
            .event_triggered = "a1",
            .event_triggered_len = 2,
            .has_meas_trigger_quantity = 1,
            .has_threshold_db = 1,
            .has_threshold_2_db = 0,
            .has_offset_db = 0,
            .has_hysteresis = 1,
            .has_time_to_trigger = 1,
        },
        .{
            .report_cfg_id = 2,
            .report_type = "periodical",
            .report_type_len = 10,
            .has_event_triggered = 0,
            .event_triggered = null,
            .event_triggered_len = 0,
            .has_meas_trigger_quantity = 0,
            .has_threshold_db = 0,
            .has_threshold_2_db = 0,
            .has_offset_db = 0,
            .has_hysteresis = 0,
            .has_time_to_trigger = 0,
        },
    };
    var neighbors = [_]apps.CuCpNeighborParams{
        .{ .nr_cell_id = 2, .report_ids_offset = 0, .nof_report_ids = 1 },
    };
    var neighbor_report_ids = [_]u32{1};
    var cells = [_]apps.CuCpCellParams{
        .{
            .nr_cell_id = 1,
            .has_ssb_period = 1,
            .ssb_period = 20,
            .has_ssb_offset = 1,
            .ssb_offset = 1,
            .has_periodic_report_cfg_id = 1,
            .periodic_report_cfg_id = 2,
            .is_external = 0,
            .optional_present_mask = 0,
            .neighbors_offset = 0,
            .nof_neighbors = 1,
        },
        .{
            .nr_cell_id = 2,
            .has_ssb_period = 0,
            .ssb_period = 0,
            .has_ssb_offset = 0,
            .ssb_offset = 0,
            .has_periodic_report_cfg_id = 0,
            .periodic_report_cfg_id = 0,
            .is_external = 0,
            .optional_present_mask = 0,
            .neighbors_offset = 0,
            .nof_neighbors = 0,
        },
    };
    var params = apps.CuCpMobilityValidateParams{
        .reports = &reports,
        .nof_reports = reports.len,
        .cells = &cells,
        .nof_cells = cells.len,
        .neighbors = &neighbors,
        .nof_neighbors = neighbors.len,
        .neighbor_report_ids = &neighbor_report_ids,
        .nof_neighbor_report_ids = neighbor_report_ids.len,
    };
    var result: apps.CuCpMobilityValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 0), result.code);

    // Duplicate report config id.
    reports[1].report_cfg_id = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 1), result.code);
    reports[1].report_cfg_id = 2;

    // Event-triggered report validations.
    reports[0].has_event_triggered = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 2), result.code);
    reports[0].has_event_triggered = 1;
    reports[0].has_threshold_db = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 3), result.code);
    reports[0].has_threshold_db = 1;
    reports[0].event_triggered = "a3";
    reports[0].event_triggered_len = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 4), result.code);
    reports[0].event_triggered = "a5";
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 5), result.code);
    reports[0].event_triggered = "a1";

    // Duplicate cell and SSB offset checks.
    cells[1].nr_cell_id = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 6), result.code);
    cells[1].nr_cell_id = 2;
    cells[0].ssb_offset = 20;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 7), result.code);
    cells[0].ssb_offset = 1;

    // Periodic report must reference a periodical report config.
    cells[0].periodic_report_cfg_id = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 9), result.code);
    cells[0].periodic_report_cfg_id = 2;

    // External/local optional-field masks.
    cells[0].is_external = 1;
    cells[0].optional_present_mask = 0x7F;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 10), result.code);
    cells[0].optional_present_mask = 0xFF;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    cells[0].is_external = 0;
    cells[0].optional_present_mask = 0x02;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 11), result.code);
    cells[0].optional_present_mask = 0x01;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    cells[0].optional_present_mask = 0;

    // Neighbor periodic report and completeness checks.
    neighbor_report_ids[0] = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 13), result.code);
    neighbor_report_ids[0] = 1;
    neighbors[0].nr_cell_id = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_mobility_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 14), result.code);
    try std.testing.expectEqual(@as(u32, 0), result.neighbor_index);
}

test "M11 CU-CP QoS configuration validation" {
    var qos = [_]apps.CuCpQosParams{
        .{
            .five_qi = 9,
            .pdcp = .{
                .tx_sn_field_length = 12,
                .tx_status_report_required = 0,
                .rx_sn_field_length = 12,
                .rx_t_reordering = 100,
                .rx_out_of_order_delivery = 0,
            },
            .rlc_mode = "am",
            .rlc_mode_len = 2,
            .rlc_um = .{
                .tx_sn_field_length = 12,
                .tx_queue_size = 4096,
                .rx_sn_field_length = 12,
                .rx_t_reassembly = 40,
            },
            .rlc_am = .{
                .tx_sn_field_length = 18,
                .tx_t_poll_retx = 45,
                .tx_max_retx_thresh = 8,
                .tx_poll_pdu = 64,
                .tx_poll_byte = 1000,
                .tx_queue_size = 4096,
                .rx_sn_field_length = 18,
                .rx_t_reassembly = 100,
                .rx_t_status_prohibit = 0,
                .rx_max_sn_per_status = 0,
            },
        },
    };
    var params = apps.CuCpQosValidateParams{ .qos = &qos, .nof_qos = qos.len };
    var result: apps.CuCpQosValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 0), result.code);

    // PDCP validations.
    qos[0].pdcp.tx_sn_field_length = 16;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 1), result.code);
    qos[0].pdcp.tx_sn_field_length = 12;
    qos[0].pdcp.tx_status_report_required = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 2), result.code);
    qos[0].pdcp.tx_status_report_required = 0;
    qos[0].pdcp.rx_sn_field_length = 16;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 3), result.code);
    qos[0].pdcp.rx_sn_field_length = 12;
    qos[0].pdcp.rx_t_reordering = 7;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 4), result.code);
    qos[0].pdcp.rx_t_reordering = -1;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 1), result.infinity_warning);
    qos[0].pdcp.rx_out_of_order_delivery = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 5), result.code);
    try std.testing.expectEqual(@as(u32, 1), result.infinity_warning);
    qos[0].pdcp.rx_t_reordering = 100;
    qos[0].pdcp.rx_out_of_order_delivery = 0;

    // RLC mode and AM validations.
    qos[0].rlc_mode = "um";
    qos[0].rlc_mode_len = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 6), result.code);
    qos[0].rlc_mode = "am";
    qos[0].rlc_mode_len = 2;
    qos[0].rlc_am.tx_sn_field_length = 16;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 7), result.code);
    qos[0].rlc_am.tx_sn_field_length = 18;
    qos[0].rlc_am.tx_t_poll_retx = 7;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 8), result.code);
    qos[0].rlc_am.tx_t_poll_retx = 45;
    qos[0].rlc_am.tx_max_retx_thresh = 5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 9), result.code);
    qos[0].rlc_am.tx_max_retx_thresh = 8;
    qos[0].rlc_am.tx_poll_pdu = 10;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 10), result.code);
    qos[0].rlc_am.tx_poll_pdu = -1;
    qos[0].rlc_am.tx_poll_byte = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 11), result.code);
    qos[0].rlc_am.tx_poll_byte = 40000;
    qos[0].rlc_am.tx_queue_size = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 12), result.code);
    qos[0].rlc_am.tx_queue_size = 4096;
    qos[0].rlc_am.rx_sn_field_length = 16;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 13), result.code);
    qos[0].rlc_am.rx_sn_field_length = 18;
    qos[0].rlc_am.rx_t_reassembly = 7;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 14), result.code);
    qos[0].rlc_am.rx_t_reassembly = 100;
    qos[0].rlc_am.rx_t_status_prohibit = 7;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 15), result.code);
    qos[0].rlc_am.rx_t_status_prohibit = 2400;
    qos[0].rlc_am.rx_max_sn_per_status = 131072;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 16), result.code);
    qos[0].rlc_am.rx_max_sn_per_status = 0;

    // RLC UM validations.
    qos[0].rlc_mode = "um-bidir";
    qos[0].rlc_mode_len = 8;
    qos[0].rlc_um.tx_sn_field_length = 8;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 17), result.code);
    qos[0].rlc_um.tx_sn_field_length = 12;
    qos[0].rlc_um.tx_queue_size = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 18), result.code);
    qos[0].rlc_um.tx_queue_size = 4096;
    qos[0].rlc_um.rx_sn_field_length = 8;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 19), result.code);
    qos[0].rlc_um.rx_sn_field_length = 12;
    qos[0].rlc_um.rx_t_reassembly = 7;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));
    try std.testing.expectEqual(@as(u32, 20), result.code);
    qos[0].rlc_um.rx_t_reassembly = 40;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_cu_cp_qos_config(&params, &result));

    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_cu_cp_qos_config(null, &result));
}

test "M11 DU high cell configuration validation helpers" {
    // PCAP cell antenna checks.
    var pcap_cells = [_]apps.DuHighPcapCellParams{
        .{ .nof_antennas_dl = 1, .nof_antennas_ul = 1 },
        .{ .nof_antennas_dl = 2, .nof_antennas_ul = 2 },
    };
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pcap_configs(1, "dlt", 3, &pcap_cells, pcap_cells.len));
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pcap_configs(1, "udp", 3, &pcap_cells, pcap_cells.len));
    pcap_cells[1].nof_antennas_dl = 1;
    try std.testing.expectEqual(@as(i32, 2), apps.srsran_apps_zig_validate_du_high_pcap_configs(1, "udp", 3, &pcap_cells, pcap_cells.len));
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pcap_configs(0, null, 0, null, 0));

    // PDSCH validation and RV checks.
    var rv = [_]u32{ 0, 2, 3, 1 };
    var pdsch = apps.DuHighPdschValidateParams{
        .min_ue_mcs = 0,
        .max_ue_mcs = 28,
        .is_qam256 = 1,
        .rv_sequence = &rv,
        .rv_sequence_len = rv.len,
        .start_rb = 0,
        .end_rb = 275,
        .min_rb_size = 1,
        .max_rb_size = 275,
        .cell_bw_crbs = 106,
        .nof_antennas_dl = 1,
        .has_max_rank = 0,
        .max_rank = 0,
        .nof_harqs = 16,
        .is_ntn_band = 0,
        .harq_mode_b = 0,
    };
    var pdsch_res: apps.DuHighPdschValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    pdsch.min_ue_mcs = 20;
    pdsch.max_ue_mcs = 10;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 1), pdsch_res.code);
    pdsch.min_ue_mcs = 28;
    pdsch.max_ue_mcs = 28;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 2), pdsch_res.code);
    pdsch.min_ue_mcs = 0;
    pdsch.rv_sequence_len = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 3), pdsch_res.code);
    pdsch.rv_sequence_len = rv.len;
    rv[0] = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 4), pdsch_res.code);
    rv[0] = 0;
    pdsch.end_rb = pdsch.start_rb;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 5), pdsch_res.code);
    pdsch.end_rb = 275;
    pdsch.min_rb_size = 10;
    pdsch.max_rb_size = 5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 6), pdsch_res.code);
    pdsch.min_rb_size = 1;
    pdsch.max_rb_size = 275;
    pdsch.start_rb = 106;
    pdsch.end_rb = 200;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 7), pdsch_res.code);
    pdsch.start_rb = 0;
    pdsch.end_rb = 275;
    pdsch.has_max_rank = 1;
    pdsch.max_rank = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 8), pdsch_res.code);
    pdsch.max_rank = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 9), pdsch_res.code);
    pdsch.has_max_rank = 0;
    pdsch.nof_harqs = 32;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 10), pdsch_res.code);
    pdsch.nof_harqs = 16;
    pdsch.harq_mode_b = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdsch_config(&pdsch, &pdsch_res));
    try std.testing.expectEqual(@as(u32, 11), pdsch_res.code);

    // CSI and PUSCH validation including transform precoding bounds.
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_csi_config(10, 53));
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_csi_config(10, 52));
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_csi_config(20, 106));

    var rv_pusch = [_]u32{0};
    var pusch = apps.DuHighPuschValidateParams{
        .min_ue_mcs = 0,
        .max_ue_mcs = 28,
        .is_qam256 = 1,
        .enable_transform_precoding = 0,
        .rv_sequence = &rv_pusch,
        .rv_sequence_len = rv_pusch.len,
        .min_rb_size = 1,
        .max_rb_size = 275,
        .start_rb = 0,
        .end_rb = 275,
        .cell_crbs = 106,
        .min_k1 = 4,
        .min_k2 = 4,
        .nof_harqs = 16,
        .is_ntn_band = 0,
        .harq_mode_b = 0,
    };
    var pusch_res: apps.DuHighPuschValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pusch_config(&pusch, &pusch_res));
    pusch.min_ue_mcs = 28;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pusch_config(&pusch, &pusch_res));
    try std.testing.expectEqual(@as(u32, 2), pusch_res.code);
    pusch.min_ue_mcs = 0;
    pusch.enable_transform_precoding = 1;
    pusch.min_rb_size = 7;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pusch_config(&pusch, &pusch_res));
    try std.testing.expectEqual(@as(u32, 6), pusch_res.code);
    try std.testing.expectEqual(@as(u32, 1), pusch_res.has_lower_bound);
    try std.testing.expectEqual(@as(u32, 6), pusch_res.lower_bound);
    try std.testing.expectEqual(@as(u32, 1), pusch_res.has_upper_bound);
    try std.testing.expectEqual(@as(u32, 8), pusch_res.upper_bound);
    pusch.enable_transform_precoding = 0;
    pusch.min_rb_size = 1;
    pusch.min_k1 = 4;
    pusch.min_k2 = 5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pusch_config(&pusch, &pusch_res));
    try std.testing.expectEqual(@as(u32, 9), pusch_res.code);
    pusch.min_k2 = 4;
    pusch.nof_harqs = 32;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pusch_config(&pusch, &pusch_res));
    try std.testing.expectEqual(@as(u32, 10), pusch_res.code);

    // SRS and UL common validation.
    var srs = apps.DuHighSrsValidateParams{
        .has_srs_period = 0,
        .srs_period_ms = 0.0,
        .slots_per_subframe = 1,
        .is_scs30khz = 0,
        .nof_symbols = 1,
        .max_nof_symbols_per_slot = 2,
        .tx_comb = 4,
        .nof_ul_ports = 1,
        .cyclic_shift_reuse_factor = 1,
    };
    var srs_res: apps.DuHighSrsValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_srs_config(&srs, &srs_res));
    srs.has_srs_period = 1;
    srs.srs_period_ms = 2.5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_srs_config(&srs, &srs_res));
    try std.testing.expectEqual(@as(u32, 1), srs_res.code);
    srs.srs_period_ms = 1281.0;
    srs.slots_per_subframe = 2;
    srs.is_scs30khz = 1;
    srs.has_srs_period = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_srs_config(&srs, &srs_res));
    try std.testing.expectEqual(@as(u32, 2), srs_res.code);
    srs.has_srs_period = 0;
    srs.is_scs30khz = 0;
    srs.slots_per_subframe = 1;
    srs.nof_symbols = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_srs_config(&srs, &srs_res));
    try std.testing.expectEqual(@as(u32, 3), srs_res.code);
    srs.nof_symbols = 1;
    srs.tx_comb = 2;
    srs.nof_ul_ports = 2;
    srs.cyclic_shift_reuse_factor = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_srs_config(&srs, &srs_res));
    try std.testing.expectEqual(@as(u32, 4), srs_res.code);

    var ul_common = apps.DuHighUlCommonValidateParams{
        .max_ul_grants_per_slot = 32,
        .max_pucchs_per_slot = 31,
        .min_pucch_pusch_prb_distance = 1,
        .nof_crbs = 106,
    };
    var ul_res: apps.DuHighUlCommonValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_ul_common_config(&ul_common, &ul_res));
    ul_common.max_ul_grants_per_slot = 31;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_ul_common_config(&ul_common, &ul_res));
    try std.testing.expectEqual(@as(u32, 1), ul_res.code);
    ul_common.max_ul_grants_per_slot = 32;
    ul_common.min_pucch_pusch_prb_distance = 53;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_ul_common_config(&ul_common, &ul_res));
    try std.testing.expectEqual(@as(u32, 2), ul_res.code);
}

test "M11 DU high SRB and QoS RLC configuration validation" {
    var am = apps.DuHighRlcAmParams{
        .tx_sn_field_length = 18,
        .tx_t_poll_retx = 45,
        .tx_max_retx_thresh = 8,
        .tx_poll_pdu = 64,
        .tx_poll_byte = 1000,
        .tx_queue_size = 4096,
        .tx_queue_size_bytes = 0,
        .rx_sn_field_length = 18,
        .rx_t_reassembly = 100,
        .rx_t_status_prohibit = 0,
        .rx_max_sn_per_status = 0,
    };
    var srbs = [_]apps.DuHighSrbParams{
        .{ .srb_id = 1, .rlc = am },
        .{ .srb_id = 2, .rlc = am },
        .{ .srb_id = 3, .rlc = am },
    };
    var srb_params = apps.DuHighSrbValidateParams{ .srbs = &srbs, .nof_srbs = srbs.len };
    var srb_res: apps.DuHighSrbValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_srb_config(&srb_params, &srb_res));

    srbs[1].srb_id = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_srb_config(&srb_params, &srb_res));
    try std.testing.expectEqual(@as(u32, 1), srb_res.code);
    try std.testing.expectEqual(@as(u32, 1), srb_res.srb_index);
    try std.testing.expectEqual(@as(u32, 0), srb_res.srb_id);
    srbs[1].srb_id = 2;

    // SRB AM validation ignores queue_size_bytes (0 is accepted).
    srbs[0].rlc.tx_sn_field_length = 16;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_srb_config(&srb_params, &srb_res));
    try std.testing.expectEqual(@as(u32, 2), srb_res.code);
    srbs[0].rlc.tx_sn_field_length = 18;
    srbs[0].rlc.rx_max_sn_per_status = 131072;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_srb_config(&srb_params, &srb_res));
    try std.testing.expectEqual(@as(u32, 12), srb_res.code);
    am.tx_queue_size_bytes = 4096;

    const um = apps.DuHighRlcUmParams{
        .tx_sn_field_length = 12,
        .tx_queue_size = 4096,
        .rx_sn_field_length = 12,
        .rx_t_reassembly = 40,
    };
    var qos = [_]apps.DuHighQosParams{
        .{
            .five_qi = 9,
            .rlc_mode = "am",
            .rlc_mode_len = 2,
            .rlc_um = um,
            .rlc_am = am,
        },
    };
    var qos_params = apps.DuHighQosValidateParams{ .qos = &qos, .nof_qos = qos.len };
    var qos_res: apps.DuHighQosValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_qos_config(&qos_params, &qos_res));

    qos[0].rlc_mode = "bad";
    qos[0].rlc_mode_len = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_qos_config(&qos_params, &qos_res));
    try std.testing.expectEqual(@as(u32, 1), qos_res.code);
    qos[0].rlc_mode = "am";
    qos[0].rlc_mode_len = 2;
    qos[0].rlc_am.tx_queue_size_bytes = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_qos_config(&qos_params, &qos_res));
    try std.testing.expectEqual(@as(u32, 8), qos_res.code);
    qos[0].rlc_am.tx_queue_size_bytes = 4096;
    qos[0].rlc_am.rx_sn_field_length = 16;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_qos_config(&qos_params, &qos_res));
    try std.testing.expectEqual(@as(u32, 9), qos_res.code);
    qos[0].rlc_am.rx_sn_field_length = 18;

    qos[0].rlc_mode = "um-bidir";
    qos[0].rlc_mode_len = 8;
    qos[0].rlc_um.tx_sn_field_length = 8;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_qos_config(&qos_params, &qos_res));
    try std.testing.expectEqual(@as(u32, 13), qos_res.code);
    qos[0].rlc_um.tx_sn_field_length = 12;
    qos[0].rlc_um.tx_queue_size = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_qos_config(&qos_params, &qos_res));
    try std.testing.expectEqual(@as(u32, 14), qos_res.code);
    qos[0].rlc_um.tx_queue_size = 4096;
    qos[0].rlc_um.rx_sn_field_length = 8;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_qos_config(&qos_params, &qos_res));
    try std.testing.expectEqual(@as(u32, 15), qos_res.code);
    qos[0].rlc_um.rx_sn_field_length = 12;
    qos[0].rlc_um.rx_t_reassembly = 7;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_qos_config(&qos_params, &qos_res));
    try std.testing.expectEqual(@as(u32, 16), qos_res.code);
    qos[0].rlc_um.rx_t_reassembly = 40;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_qos_config(&qos_params, &qos_res));
}

test "M11 DU high TDD and SIB configuration validation" {
    const valid_pattern = apps.DuHighTddPatternParams{
        .dl_ul_period_slots = 10,
        .nof_dl_slots = 6,
        .nof_dl_symbols = 8,
        .nof_ul_slots = 3,
        .nof_ul_symbols = 0,
    };
    var tdd = apps.DuHighTddValidateParams{
        .common_scs = 0,
        .pattern1 = valid_pattern,
        .has_pattern2 = 0,
        .pattern2 = valid_pattern,
        .has_dmrs_add_pos = 0,
        .dmrs_add_pos = 0,
    };
    var tdd_res: apps.DuHighTddValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_tdd_config(&tdd, &tdd_res));
    tdd.common_scs = 4;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_tdd_config(&tdd, &tdd_res));
    try std.testing.expectEqual(@as(u32, 1), tdd_res.code);
    tdd.common_scs = 0;
    tdd.pattern1.nof_dl_slots = 7;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_tdd_config(&tdd, &tdd_res));
    try std.testing.expectEqual(@as(u32, 2), tdd_res.code);
    tdd.pattern1 = valid_pattern;
    tdd.pattern1.nof_ul_slots = 0;
    tdd.pattern1.nof_dl_slots = 4;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_tdd_config(&tdd, &tdd_res));
    try std.testing.expectEqual(@as(u32, 3), tdd_res.code);
    tdd.pattern1 = valid_pattern;
    tdd.pattern1.nof_ul_symbols = 5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_tdd_config(&tdd, &tdd_res));
    try std.testing.expectEqual(@as(u32, 4), tdd_res.code);
    tdd.pattern1 = .{
        .dl_ul_period_slots = 11,
        .nof_dl_slots = 5,
        .nof_dl_symbols = 8,
        .nof_ul_slots = 5,
        .nof_ul_symbols = 0,
    };
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_tdd_config(&tdd, &tdd_res));
    try std.testing.expectEqual(@as(u32, 5), tdd_res.code);
    tdd.pattern1 = valid_pattern;
    tdd.has_dmrs_add_pos = 1;
    tdd.dmrs_add_pos = 2;
    tdd.pattern1.nof_dl_slots = 1;
    tdd.pattern1.nof_ul_slots = 8;
    tdd.pattern1.nof_dl_symbols = 8;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_tdd_config(&tdd, &tdd_res));
    try std.testing.expectEqual(@as(u32, 6), tdd_res.code);
    try std.testing.expectEqual(@as(u32, 8), tdd_res.max_csi_rs_symbol);
    tdd.has_dmrs_add_pos = 0;
    tdd.pattern1 = valid_pattern;
    tdd.has_pattern2 = 1;
    tdd.pattern2 = valid_pattern;
    tdd.pattern2.nof_ul_symbols = 5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_tdd_config(&tdd, &tdd_res));
    try std.testing.expectEqual(@as(u32, 4), tdd_res.code);
    try std.testing.expectEqual(@as(u32, 2), tdd_res.pattern_index);
    tdd.pattern2 = .{
        .dl_ul_period_slots = 3,
        .nof_dl_slots = 2,
        .nof_dl_symbols = 8,
        .nof_ul_slots = 0,
        .nof_ul_symbols = 0,
    };
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_tdd_config(&tdd, &tdd_res));
    try std.testing.expectEqual(@as(u32, 7), tdd_res.code);
    try std.testing.expectEqual(@as(u32, 13), tdd_res.period_msec);

    var sib_values = [2]u8{ 2, 0 };
    var sib_messages = [2]apps.DuHighSiMsgParams{
        .{
            .si_period_rf = 32,
            .has_window_position = 0,
            .window_position = 0,
            .sib_mapping_offset = 0,
            .nof_sib_mappings = 1,
        },
        .{
            .si_period_rf = 32,
            .has_window_position = 0,
            .window_position = 0,
            .sib_mapping_offset = 1,
            .nof_sib_mappings = 1,
        },
    };
    var sib = apps.DuHighSibValidateParams{
        .slots_per_subframe = 1,
        .si_window_len_slots = 321,
        .has_ntn_cfg = 0,
        .messages = &sib_messages,
        .nof_messages = 1,
        .sib_mappings = &sib_values,
        .nof_sib_mappings = 1,
    };
    var sib_res: apps.DuHighSibValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_sib_config(&sib, &sib_res));
    try std.testing.expectEqual(@as(u32, 1), sib_res.code);
    sib.messages = null;
    sib.nof_messages = 0;
    sib.sib_mappings = null;
    sib.nof_sib_mappings = 0;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_sib_config(&sib, &sib_res));

    sib = .{
        .slots_per_subframe = 1,
        .si_window_len_slots = 10,
        .has_ntn_cfg = 0,
        .messages = &sib_messages,
        .nof_messages = 1,
        .sib_mappings = &sib_values,
        .nof_sib_mappings = 1,
    };
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_sib_config(&sib, &sib_res));
    sib_values[0] = 2;
    sib_values[1] = 19;
    sib_messages[0].nof_sib_mappings = 2;
    sib.nof_sib_mappings = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_sib_config(&sib, &sib_res));
    try std.testing.expectEqual(@as(u32, 2), sib_res.code);
    sib_messages[0].nof_sib_mappings = 1;
    sib.nof_sib_mappings = 1;
    sib_messages[0].has_window_position = 1;
    sib_messages[0].window_position = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_sib_config(&sib, &sib_res));
    try std.testing.expectEqual(@as(u32, 3), sib_res.code);
    sib_messages[0].has_window_position = 0;
    sib_values[0] = 2;
    sib_values[1] = 2;
    sib_messages[0].nof_sib_mappings = 2;
    sib.nof_sib_mappings = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_sib_config(&sib, &sib_res));
    try std.testing.expectEqual(@as(u32, 5), sib_res.code);
    try std.testing.expectEqual(@as(u32, 2), sib_res.sib_value);
    sib.has_ntn_cfg = 1;
    sib_values[0] = 3;
    sib_messages[0].nof_sib_mappings = 1;
    sib.nof_sib_mappings = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_sib_config(&sib, &sib_res));
    try std.testing.expectEqual(@as(u32, 6), sib_res.code);
    sib.has_ntn_cfg = 0;
    sib_messages[0].has_window_position = 1;
    sib_messages[0].window_position = 5;
    sib_messages[1].has_window_position = 1;
    sib_messages[1].window_position = 3;
    sib_values[0] = 16;
    sib_values[1] = 17;
    sib = .{
        .slots_per_subframe = 1,
        .si_window_len_slots = 10,
        .has_ntn_cfg = 0,
        .messages = &sib_messages,
        .nof_messages = 2,
        .sib_mappings = &sib_values,
        .nof_sib_mappings = 2,
    };
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_sib_config(&sib, &sib_res));
    try std.testing.expectEqual(@as(u32, 7), sib_res.code);
    try std.testing.expectEqual(@as(u32, 5), sib_res.prev_window);
    try std.testing.expectEqual(@as(u32, 3), sib_res.cur_window);
}

test "M11 DU high slicing and test-mode validation" {
    var slice = apps.DuHighSliceValidateParams{
        .sst = 1,
        .sd = 0xffffff,
        .min_prb_policy_ratio = 0,
        .max_prb_policy_ratio = 100,
        .ded_prb_policy_ratio = 0,
    };
    var slice_res: apps.DuHighSliceValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_slice_config(&slice, &slice_res));
    slice.min_prb_policy_ratio = 101;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_slice_config(&slice, &slice_res));
    try std.testing.expectEqual(@as(u32, 1), slice_res.code);
    slice.min_prb_policy_ratio = 50;
    slice.ded_prb_policy_ratio = 51;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_slice_config(&slice, &slice_res));
    try std.testing.expectEqual(@as(u32, 2), slice_res.code);

    var tm = apps.DuHighTestModeValidateParams{
        .ri = 1,
        .i_1_3 = 0,
        .i_2 = 1,
        .dci_format_0_1_and_1_1 = 1,
        .nof_antennas_dl = 1,
    };
    var tm_res: apps.DuHighTestModeValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_test_mode_config(&tm, &tm_res));
    tm.ri = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_test_mode_config(&tm, &tm_res));
    try std.testing.expectEqual(@as(u32, 2), tm_res.code);
    tm.nof_antennas_dl = 4;
    tm.dci_format_0_1_and_1_1 = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_test_mode_config(&tm, &tm_res));
    try std.testing.expectEqual(@as(u32, 1), tm_res.code);
    tm.dci_format_0_1_and_1_1 = 1;
    tm.ri = 1;
    tm.i_1_3 = 1;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_test_mode_config(&tm, &tm_res));
    try std.testing.expectEqual(@as(u32, 1), tm_res.warning_flags);
    tm.i_2 = 2;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_test_mode_config(&tm, &tm_res));
    try std.testing.expectEqual(@as(u32, 1), tm_res.warning_flags);
    tm.ri = 2;
    tm.i_2 = 2;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_test_mode_config(&tm, &tm_res));
    try std.testing.expectEqual(@as(u32, 2), tm_res.warning_flags);
}

test "M11 DU high PRACH and NTN configuration validation" {
    var ports = [1]u8{0};
    var prach = apps.DuHighPrachValidateParams{
        .nof_ssb_per_ro = 3,
        .nof_cb_preambles_per_ssb = 64,
        .cfra_enabled = 0,
        .total_nof_ra_preambles = 64,
        .ports = &ports,
        .nof_ports = ports.len,
        .nof_rx_antennas = 1,
    };
    var prach_res: apps.DuHighPrachValidateResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_prach_config(&prach, &prach_res));
    prach.cfra_enabled = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_prach_config(&prach, &prach_res));
    try std.testing.expectEqual(@as(u32, 1), prach_res.code);
    prach.cfra_enabled = 0;
    prach.nof_ssb_per_ro = 4;
    prach.total_nof_ra_preambles = 63;
    prach.nof_cb_preambles_per_ssb = 32;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_prach_config(&prach, &prach_res));
    try std.testing.expectEqual(@as(u32, 2), prach_res.code);
    prach.nof_ssb_per_ro = 3;
    prach.total_nof_ra_preambles = 64;
    prach.nof_cb_preambles_per_ssb = 64;
    prach.nof_ports = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_prach_config(&prach, &prach_res));
    try std.testing.expectEqual(@as(u32, 3), prach_res.code);
    var ports2 = [2]u8{ 0, 0 };
    prach.ports = &ports2;
    prach.nof_rx_antennas = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_prach_config(&prach, &prach_res));
    try std.testing.expectEqual(@as(u32, 4), prach_res.code);
    ports2[1] = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_prach_config(&prach, &prach_res));
    try std.testing.expectEqual(@as(u32, 5), prach_res.code);
    try std.testing.expectEqual(@as(u32, 2), prach_res.port_id);

    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_ntn_config(1, 0, 0, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_ntn_config(1, 1, 0, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_ntn_config(0, 0, 0, 0, 0, 0, 0));
}

test "M11 DU high cell aggregation validation" {
    var common = apps.DuHighCellCommonParams{
        .tac_ref = 7,
        .tac = 7,
        .has_sector_id = 1,
        .sector_id = 16383,
        .gnb_id_id = 411,
        .gnb_id_bit_length = 22,
        .ra_resp_window = 1,
        .common_scs = 0,
        .is_unlicensed = 0,
    };
    var common_res: apps.DuHighCellCommonResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_cell_common(&common, &common_res));
    common.tac = 8;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_cell_common(&common, &common_res));
    try std.testing.expectEqual(@as(u32, 1), common_res.code);
    common.tac = 7;
    common.sector_id = 16384;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_cell_common(&common, &common_res));
    try std.testing.expectEqual(@as(u32, 2), common_res.code);
    common.sector_id = 16383;
    common.ra_resp_window = 11;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_cell_common(&common, &common_res));
    try std.testing.expectEqual(@as(u32, 3), common_res.code);
    try std.testing.expectEqual(@as(u32, 11), common_res.ra_resp_window_ms);
    try std.testing.expectEqual(@as(u32, 10), common_res.max_ra_resp_window_ms);
    common.ra_resp_window = 41;
    common.is_unlicensed = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_cell_common(&common, &common_res));
    try std.testing.expectEqual(@as(u32, 3), common_res.code);
    try std.testing.expectEqual(@as(u32, 40), common_res.max_ra_resp_window_ms);

    var a = apps.DuHighCellPairParams{
        .dl_f_ref_arfcn = 643264,
        .pci = 1,
        .has_sector_id = 1,
        .sector_id = 0,
        .plmn = "00101",
        .plmn_len = 5,
        .has_prach_frequency_start = 1,
        .prach_frequency_start = 0,
        .prach_root_sequence_index = 1,
    };
    var b = a;
    var pair_res: apps.DuHighCellPairResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_cell_pair(&a, &b, &pair_res));
    try std.testing.expectEqual(@as(u32, 5), pair_res.warning_flags);
    try std.testing.expectEqual(@as(u32, 2), pair_res.error_flags);
    b.dl_f_ref_arfcn = 620000;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_cell_pair(&a, &b, &pair_res));
    try std.testing.expectEqual(@as(u32, 0), pair_res.warning_flags);
    try std.testing.expectEqual(@as(u32, 0), pair_res.error_flags);
}

test "M11 DU high base-cell, ARFCN and PDCCH validation" {
    var base = apps.DuHighBaseCellScalarParams{
        .pci = 1,
        .nof_antennas_dl = 1,
        .nof_antennas_ul = 1,
        .common_scs = 0,
        .channel_bw_mhz = 20,
    };
    var base_res: apps.DuHighBaseCellScalarResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_base_cell_scalars(&base, &base_res));
    base.pci = 1008;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_base_cell_scalars(&base, &base_res));
    try std.testing.expectEqual(@as(u32, 1), base_res.code);
    base.pci = 1;
    base.nof_antennas_dl = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_base_cell_scalars(&base, &base_res));
    try std.testing.expectEqual(@as(u32, 2), base_res.code);
    base.nof_antennas_dl = 1;
    base.nof_antennas_ul = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_base_cell_scalars(&base, &base_res));
    try std.testing.expectEqual(@as(u32, 3), base_res.code);
    base.nof_antennas_ul = 1;
    base.channel_bw_mhz = 60;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_base_cell_scalars(&base, &base_res));
    try std.testing.expectEqual(@as(u32, 4), base_res.code);
    base.common_scs = 1;
    base.channel_bw_mhz = 5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_base_cell_scalars(&base, &base_res));
    try std.testing.expectEqual(@as(u32, 5), base_res.code);
    base.channel_bw_mhz = 200;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_base_cell_scalars(&base, &base_res));
    try std.testing.expectEqual(@as(u32, 6), base_res.code);
    base.common_scs = 2;
    base.channel_bw_mhz = 201;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_base_cell_scalars(&base, &base_res));
    try std.testing.expectEqual(@as(u32, 7), base_res.code);
    base.common_scs = 3;
    base.channel_bw_mhz = 401;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_base_cell_scalars(&base, &base_res));
    try std.testing.expectEqual(@as(u32, 8), base_res.code);

    var ab = apps.DuHighArfcnBandParams{
        .is_n46 = 0,
        .channel_bw_mhz = 20,
        .common_scs = 1,
        .freq_range = 0,
        .min_bw_valid = 1,
        .min_bw_mhz = 10,
        .has_band = 1,
        .band_invalid = 0,
        .dl_valid = 1,
        .ul_valid = 1,
    };
    var ab_res: apps.DuHighArfcnBandResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_arfcn_band(&ab, &ab_res));
    ab.is_n46 = 1;
    ab.channel_bw_mhz = 10;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_arfcn_band(&ab, &ab_res));
    try std.testing.expectEqual(@as(u32, 1), ab_res.code);
    ab.is_n46 = 0;
    ab.channel_bw_mhz = 20;
    ab.common_scs = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_arfcn_band(&ab, &ab_res));
    try std.testing.expectEqual(@as(u32, 2), ab_res.code);
    ab.freq_range = 1;
    ab.common_scs = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_arfcn_band(&ab, &ab_res));
    try std.testing.expectEqual(@as(u32, 3), ab_res.code);
    ab.freq_range = 0;
    ab.common_scs = 1;
    ab.min_bw_valid = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_arfcn_band(&ab, &ab_res));
    try std.testing.expectEqual(@as(u32, 4), ab_res.code);
    ab.min_bw_valid = 1;
    ab.channel_bw_mhz = 5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_arfcn_band(&ab, &ab_res));
    try std.testing.expectEqual(@as(u32, 5), ab_res.code);
    ab.channel_bw_mhz = 20;
    ab.dl_valid = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_arfcn_band(&ab, &ab_res));
    try std.testing.expectEqual(@as(u32, 6), ab_res.code);
    ab.dl_valid = 1;
    ab.ul_valid = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_arfcn_band(&ab, &ab_res));
    try std.testing.expectEqual(@as(u32, 7), ab_res.code);
    ab.has_band = 0;
    ab.band_invalid = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_arfcn_band(&ab, &ab_res));
    try std.testing.expectEqual(@as(u32, 8), ab_res.code);

    var pdcch = apps.DuHighPdcchDedicatedParams{
        .nof_crbs = 100,
        .has_coreset1_rb_start = 1,
        .coreset1_rb_start = 10,
        .has_coreset1_l_crb = 1,
        .coreset1_l_crb = 20,
        .is_ss2_common = 0,
        .dci_format_0_1_and_1_1 = 1,
    };
    var pdcch_res: apps.DuHighPdcchDedicatedResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pdcch_dedicated(&pdcch, &pdcch_res));
    pdcch.coreset1_rb_start = 101;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdcch_dedicated(&pdcch, &pdcch_res));
    try std.testing.expectEqual(@as(u32, 1), pdcch_res.code);
    pdcch.coreset1_rb_start = 10;
    pdcch.coreset1_l_crb = 101;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdcch_dedicated(&pdcch, &pdcch_res));
    try std.testing.expectEqual(@as(u32, 2), pdcch_res.code);
    pdcch.coreset1_rb_start = 90;
    pdcch.coreset1_l_crb = 20;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdcch_dedicated(&pdcch, &pdcch_res));
    try std.testing.expectEqual(@as(u32, 3), pdcch_res.code);
    try std.testing.expectEqual(@as(u32, 110), pdcch_res.range_end);
    pdcch.coreset1_rb_start = 10;
    pdcch.coreset1_l_crb = 20;
    pdcch.is_ss2_common = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdcch_dedicated(&pdcch, &pdcch_res));
    try std.testing.expectEqual(@as(u32, 4), pdcch_res.code);
    pdcch.dci_format_0_1_and_1_1 = 0;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pdcch_dedicated(&pdcch, &pdcch_res));
}

test "M11 DU high PUCCH early and PDCCH CORESET#0 validation" {
    var pucch = apps.DuHighPucchEarlyParams{
        .csi_rs_enabled = 1,
        .nof_cell_csi_resources = 8,
        .slots_per_subframe = 1,
        .sr_period_msec = 20.0,
        .has_ntn_cfg = 0,
        .ntn_is_ecef = 0,
        .ntn_position_x = 0.0,
        .ntn_position_y = 0.0,
        .ntn_position_z = 0.0,
        .ntn_velocity_vx = 0.0,
        .ntn_velocity_vy = 0.0,
        .ntn_velocity_vz = 0.0,
        .scs = 0,
        .res_set_size = 8,
        .nof_cell_res_set_configs = 2,
        .nof_cell_sr_resources = 8,
        .has_pucch_resource_common = 1,
        .pucch_resource_common = 3,
        .f0f1_format = 1,
    };
    var pucch_res: apps.DuHighPucchEarlyResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pucch_early(&pucch, &pucch_res));
    try std.testing.expectEqual(@as(u32, 20), pucch_res.sr_period_slots);
    pucch.csi_rs_enabled = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_early(&pucch, &pucch_res));
    try std.testing.expectEqual(@as(u32, 1), pucch_res.code);
    pucch.csi_rs_enabled = 1;
    pucch.nof_cell_csi_resources = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_early(&pucch, &pucch_res));
    try std.testing.expectEqual(@as(u32, 2), pucch_res.code);
    pucch.nof_cell_csi_resources = 8;
    pucch.sr_period_msec = 2.5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_early(&pucch, &pucch_res));
    try std.testing.expectEqual(@as(u32, 3), pucch_res.code);
    pucch.sr_period_msec = 3.0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_early(&pucch, &pucch_res));
    try std.testing.expectEqual(@as(u32, 5), pucch_res.code);
    pucch.sr_period_msec = 20.0;
    pucch.has_ntn_cfg = 1;
    pucch.ntn_is_ecef = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_early(&pucch, &pucch_res));
    try std.testing.expectEqual(@as(u32, 4), pucch_res.code);
    pucch.has_ntn_cfg = 0;
    pucch.ntn_is_ecef = 0;
    pucch.res_set_size = 100;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_early(&pucch, &pucch_res));
    try std.testing.expectEqual(@as(u32, 6), pucch_res.code);
    pucch.res_set_size = 8;
    pucch.f0f1_format = 0;
    pucch.pucch_resource_common = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_early(&pucch, &pucch_res));
    try std.testing.expectEqual(@as(u32, 7), pucch_res.code);
    pucch.f0f1_format = 1;
    pucch.pucch_resource_common = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_early(&pucch, &pucch_res));
    try std.testing.expectEqual(@as(u32, 8), pucch_res.code);

    var cs0 = apps.DuHighPdcchCoreset0Params{
        .has_freq_loc = 1,
        .has_max_coreset0_duration = 0,
        .max_coreset0_duration = 0,
        .desc_not_reserved = 1,
        .desc_nof_symb_coreset = 2,
    };
    var cs0_res: apps.DuHighPdcchCoreset0Result = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pdcch_coreset0(&cs0, &cs0_res));
    cs0.has_freq_loc = 0;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdcch_coreset0(&cs0, &cs0_res));
    try std.testing.expectEqual(@as(u32, 1), cs0_res.code);
    cs0.has_freq_loc = 1;
    cs0.desc_nof_symb_coreset = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdcch_coreset0(&cs0, &cs0_res));
    try std.testing.expectEqual(@as(u32, 2), cs0_res.code);
    cs0.desc_nof_symb_coreset = 4;
    cs0.has_max_coreset0_duration = 1;
    cs0.max_coreset0_duration = 2;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pdcch_coreset0(&cs0, &cs0_res));
    try std.testing.expectEqual(@as(u32, 3), cs0_res.code);
}

test "M11 DU high PUCCH resource computation" {
    var p = apps.DuHighPucchResourceParams{
        .has_srs_period = 0,
        .max_srs_symbols_per_slot = 0,
        .f0f1_format = 1,
        .f2f3f4_format = 2,
        .res_set_size = 8,
        .nof_cell_res_set_configs = 2,
        .nof_cell_sr_resources = 8,
        .nof_cell_csi_resources = 8,
        .f0_intraslot_freq_hopping = 0,
        .f1_enable_occ = 0,
        .f1_nof_cyclic_shifts = 2,
        .f1_intraslot_freq_hopping = 0,
        .f2_max_rbs = 1,
        .f2_max_payload = 10,
        .f2_intraslot_freq_hopping = 0,
        .f3_max_rbs = 1,
        .f3_max_payload = 10,
        .f3_intraslot_freq_hopping = 0,
        .f4_max_payload = 10,
        .f4_intraslot_freq_hopping = 0,
        .nof_antennas_dl = 1,
        .nof_crbs = 106,
        .skip_prb_usage_check = 0,
    };
    var res: apps.DuHighPucchResourceResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pucch_resources(&p, &res));
    p.f2f3f4_format = 5;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_resources(&p, &res));
    try std.testing.expectEqual(@as(u32, 1), res.code);
    p.f2f3f4_format = 2;
    p.f2_max_payload = 3;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_resources(&p, &res));
    try std.testing.expectEqual(@as(u32, 2), res.code);
    p.nof_antennas_dl = 2;
    p.f2_max_payload = 6;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_resources(&p, &res));
    try std.testing.expectEqual(@as(u32, 3), res.code);
    p.nof_antennas_dl = 4;
    p.f2_max_payload = 10;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_resources(&p, &res));
    try std.testing.expectEqual(@as(u32, 4), res.code);
    p.nof_antennas_dl = 1;
    p.f2_max_payload = 10;
    p.nof_crbs = 20;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_validate_du_high_pucch_resources(&p, &res));
    try std.testing.expectEqual(@as(u32, 5), res.code);
    p.skip_prb_usage_check = 1;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pucch_resources(&p, &res));
    p.skip_prb_usage_check = 0;
    p.nof_crbs = 106;
    p.has_srs_period = 1;
    p.max_srs_symbols_per_slot = 2;
    p.f0f1_format = 0;
    p.f0_intraslot_freq_hopping = 1;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_validate_du_high_pucch_resources(&p, &res));
}

test "M11 DU low cell pipeline calculations" {
    var p = apps.DuLowCellPipelineParams{
        .bw_rb = 51,
        .nof_slots_per_subframe = 2,
        .max_processing_delay_slots = 5,
        .is_tdd = 0,
        .has_tdd_pattern = 0,
        .p1_period_slots = 0,
        .p1_nof_ul_slots = 0,
        .p1_nof_ul_symbols = 0,
        .p2_present = 0,
        .p2_period_slots = 0,
        .p2_nof_ul_slots = 0,
        .p2_nof_ul_symbols = 0,
        .max_puschs_per_slot = 2,
        .max_nre_per_rb = 156,
        .bits_per_symbol = 8,
        .ldpc_max_message_size = 8448,
        .nof_subframes_per_frame = 10,
        .nof_sfns = 1024,
    };
    var r: apps.DuLowCellPipelineResult = undefined;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_compute_du_low_cell_pipeline(&p, &r));
    try std.testing.expectEqual(@as(u32, 205), r.expire_pusch_harq_timeout_slots);
    try std.testing.expectEqual(@as(u32, 205), r.nof_ul_slots_in_harq_lifetime);
    try std.testing.expectEqual(@as(u32, 8), r.max_nof_pusch_cb_slot);
    try std.testing.expectEqual(@as(u32, 410), r.nof_buffers);
    try std.testing.expectEqual(@as(u32, 1640), r.max_rx_nof_codeblocks);
    try std.testing.expectEqual(@as(u32, 20), r.dl_pipeline_depth);
    try std.testing.expectEqual(@as(u32, 20), r.ul_pipeline_depth);
    try std.testing.expectEqual(@as(u32, 22), r.nof_dl_rg);
    try std.testing.expectEqual(@as(u32, 20), r.nof_ul_rg);
    try std.testing.expectEqual(@as(u32, 20), r.nof_dl_processors);
    try std.testing.expectEqual(@as(u32, 2), r.nof_prach_buffer);

    p.is_tdd = 1;
    p.has_tdd_pattern = 1;
    p.p1_period_slots = 10;
    p.p1_nof_ul_slots = 3;
    p.p1_nof_ul_symbols = 0;
    p.p2_present = 1;
    p.p2_period_slots = 10;
    p.p2_nof_ul_slots = 2;
    p.p2_nof_ul_symbols = 4;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_compute_du_low_cell_pipeline(&p, &r));
    try std.testing.expectEqual(@as(u32, 66), r.nof_ul_slots_in_harq_lifetime);
    try std.testing.expectEqual(@as(u32, 132), r.nof_buffers);
    try std.testing.expectEqual(@as(u32, 528), r.max_rx_nof_codeblocks);

    p.max_processing_delay_slots = 3;
    p.is_tdd = 0;
    p.has_tdd_pattern = 0;
    try std.testing.expectEqual(@as(i32, 1), apps.srsran_apps_zig_compute_du_low_cell_pipeline(&p, &r));
    try std.testing.expectEqual(@as(u32, 16), r.dl_pipeline_depth);

    p.p1_period_slots = 0;
    p.p2_present = 0;
    p.is_tdd = 1;
    p.has_tdd_pattern = 1;
    try std.testing.expectEqual(@as(i32, 0), apps.srsran_apps_zig_compute_du_low_cell_pipeline(&p, &r));
}

test "M11 DU low concurrency override selection" {
    var p = apps.DuLowConcurrencyParams{
        .max_pdsch_concurrency = 4,
        .max_pusch_and_srs_concurrency = 3,
        .has_hal = 0,
        .has_bbdev = 0,
        .has_pdsch_enc = 0,
        .pdsch_nof_hwacc = 0,
        .has_pusch_dec = 0,
        .pusch_nof_hwacc = 0,
    };
    var r: apps.DuLowConcurrencyResult = undefined;
    apps.srsran_apps_zig_select_du_low_concurrency(&p, &r);
    try std.testing.expectEqual(@as(u32, 4), r.max_pdsch_concurrency);
    try std.testing.expectEqual(@as(u32, 3), r.max_pusch_and_srs_concurrency);
    try std.testing.expectEqual(@as(u32, 0), r.pdsch_overridden);
    try std.testing.expectEqual(@as(u32, 0), r.pusch_overridden);

    p.has_hal = 1;
    p.has_bbdev = 1;
    p.has_pdsch_enc = 1;
    p.pdsch_nof_hwacc = 2;
    p.has_pusch_dec = 1;
    p.pusch_nof_hwacc = 3;
    apps.srsran_apps_zig_select_du_low_concurrency(&p, &r);
    try std.testing.expectEqual(@as(u32, 2), r.max_pdsch_concurrency);
    try std.testing.expectEqual(@as(u32, 3), r.max_pusch_and_srs_concurrency);
    try std.testing.expectEqual(@as(u32, 1), r.pdsch_overridden);
    try std.testing.expectEqual(@as(u32, 0), r.pusch_overridden);

    p.pusch_nof_hwacc = 5;
    apps.srsran_apps_zig_select_du_low_concurrency(&p, &r);
    try std.testing.expectEqual(@as(u32, 5), r.max_pusch_and_srs_concurrency);
    try std.testing.expectEqual(@as(u32, 1), r.pusch_overridden);
}

test "M11 CU-CP event trigger report classification" {
    const run = struct {
        fn check(
            event_type: []const u8,
            quantity: []const u8,
            thr: i32,
            thr2: i32,
            offset: i32,
            expected_event: u32,
            expected_kind: u32,
            expected_value: i32,
            expected_has_thr2: u32,
            expected_use_allowed: u32,
        ) !void {
            const p = apps.CuCpEventTriggerParams{
                .event_type = event_type.ptr,
                .event_type_len = @intCast(event_type.len),
                .meas_trigger_quantity = quantity.ptr,
                .meas_trigger_quantity_len = @intCast(quantity.len),
                .threshold_db = thr,
                .threshold_2_db = thr2,
                .offset_db = offset,
            };
            var r: apps.CuCpEventTriggerResult = undefined;
            apps.srsran_apps_zig_build_cu_cp_event_trigger_report(&p, &r);
            try std.testing.expectEqual(expected_event, r.event_id);
            try std.testing.expectEqual(expected_kind, r.threshold_quant);
            try std.testing.expectEqual(expected_value, r.threshold_value);
            try std.testing.expectEqual(expected_has_thr2, r.threshold_2_present);
            try std.testing.expectEqual(expected_use_allowed, r.use_allowed_cell_list_present);
        }
    };

    try run.check("a1", "rsrp", -100, 0, 0, 0, 1, -100, 0, 0);
    try run.check("a2", "rsrq", -90, 0, 0, 1, 2, -90, 0, 0);
    try run.check("a3", "rsrq", 0, 0, -6, 2, 2, -6, 0, 1);
    try run.check("a4", "sinr", 15, 0, 0, 3, 3, 15, 0, 1);
    try run.check("a5", "sinr", -80, -70, 0, 4, 3, -80, 1, 1);
    try run.check("a6", "rsrp", 0, 0, 5, 5, 1, 5, 0, 1);

    const p = apps.CuCpEventTriggerParams{
        .event_type = "a5",
        .event_type_len = 2,
        .meas_trigger_quantity = "rsrp",
        .meas_trigger_quantity_len = 4,
        .threshold_db = -100,
        .threshold_2_db = -88,
        .offset_db = 0,
    };
    var r: apps.CuCpEventTriggerResult = undefined;
    apps.srsran_apps_zig_build_cu_cp_event_trigger_report(&p, &r);
    try std.testing.expectEqual(@as(u32, 1), r.threshold_2_present);
    try std.testing.expectEqual(@as(u32, 1), r.threshold_2_quant);
    try std.testing.expectEqual(@as(i32, -88), r.threshold_2_value);
}

test "M11 CU-CP QoS item translation" {
    var p = apps.CuCpQosItemParams{
        .rlc_mode = "am",
        .rlc_mode_len = 2,
        .pdcp_tx_sn_field_length = 18,
        .pdcp_tx_discard_timer = 1500,
        .pdcp_tx_status_report_required = 1,
        .pdcp_rx_sn_field_length = 18,
        .pdcp_rx_t_reordering = -1,
        .pdcp_rx_out_of_order_delivery = 1,
    };
    var r: apps.CuCpQosItemResult = undefined;
    apps.srsran_apps_zig_translate_cu_cp_qos_item(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 1), r.rlc_mode);
    try std.testing.expectEqual(@as(u32, 18), r.tx_sn_size);
    try std.testing.expectEqual(@as(i32, 1500), r.tx_discard_timer);
    try std.testing.expectEqual(@as(u32, 1), r.tx_status_report_required);
    try std.testing.expectEqual(@as(u32, 18), r.rx_sn_size);
    try std.testing.expectEqual(@as(i32, -1), r.rx_t_reordering);
    try std.testing.expectEqual(@as(u32, 1), r.rx_out_of_order_delivery);

    p.rlc_mode = "um-bidir";
    p.rlc_mode_len = 8;
    p.pdcp_tx_sn_field_length = 12;
    p.pdcp_tx_discard_timer = 10;
    p.pdcp_tx_status_report_required = 0;
    p.pdcp_rx_sn_field_length = 12;
    p.pdcp_rx_t_reordering = 3000;
    p.pdcp_rx_out_of_order_delivery = 0;
    apps.srsran_apps_zig_translate_cu_cp_qos_item(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 0), r.rlc_mode);
    try std.testing.expectEqual(@as(u32, 12), r.tx_sn_size);
    try std.testing.expectEqual(@as(i32, 10), r.tx_discard_timer);
    try std.testing.expectEqual(@as(u32, 12), r.rx_sn_size);
    try std.testing.expectEqual(@as(i32, 3000), r.rx_t_reordering);

    p.rlc_mode = "tm";
    p.rlc_mode_len = 2;
    apps.srsran_apps_zig_translate_cu_cp_qos_item(&p, &r);
    try std.testing.expectEqual(@as(u32, 1), r.code);

    p.rlc_mode = "am";
    p.rlc_mode_len = 2;
    p.pdcp_tx_sn_field_length = 13;
    apps.srsran_apps_zig_translate_cu_cp_qos_item(&p, &r);
    try std.testing.expectEqual(@as(u32, 2), r.code);

    p.pdcp_tx_sn_field_length = 12;
    p.pdcp_tx_discard_timer = 70;
    apps.srsran_apps_zig_translate_cu_cp_qos_item(&p, &r);
    try std.testing.expectEqual(@as(u32, 3), r.code);

    p.pdcp_tx_discard_timer = 100;
    p.pdcp_rx_sn_field_length = 7;
    apps.srsran_apps_zig_translate_cu_cp_qos_item(&p, &r);
    try std.testing.expectEqual(@as(u32, 4), r.code);

    p.pdcp_rx_sn_field_length = 18;
    p.pdcp_rx_t_reordering = 3;
    apps.srsran_apps_zig_translate_cu_cp_qos_item(&p, &r);
    try std.testing.expectEqual(@as(u32, 5), r.code);
}

test "M11 DU-high RLC AM translation and NTN t-poll" {
    const polls = [_][2]u32{
        .{ 0, 50 },      .{ 10, 50 },     .{ 11, 100 },   .{ 50, 100 },   .{ 51, 200 },
        .{ 100, 200 },   .{ 101, 400 },   .{ 200, 400 },  .{ 201, 800 },  .{ 300, 800 },
        .{ 301, 1000 },  .{ 500, 1000 },  .{ 501, 2000 }, .{ 800, 2000 }, .{ 801, 2000 },
        .{ 1000, 2000 }, .{ 1001, 4000 },
    };
    for (polls) |p| {
        try std.testing.expectEqual(@as(i32, @intCast(p[1])), apps.srsran_apps_zig_ntn_rlc_t_poll_retx(p[0], 0));
    }
    try std.testing.expectEqual(@as(i32, 5000), apps.srsran_apps_zig_ntn_rlc_t_poll_retx(1001, 5000));

    var p = apps.DuHighRlcAmTranslateParams{
        .tx_sn_field_length = 18,
        .t_poll_retx = 45,
        .max_retx_thresh = 8,
        .poll_pdu = 64,
        .poll_byte = 1000,
        .max_window = 32,
        .queue_size = 4096,
        .queue_size_bytes = 4096 * 1507,
        .rx_sn_field_length = 18,
        .t_reassembly = 100,
        .t_status_prohibit = 10,
        .max_sn_per_status = 0,
    };
    var r: apps.DuHighRlcAmTranslateResult = undefined;
    apps.srsran_apps_zig_translate_du_high_rlc_am_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 18), r.tx_sn_field_length);
    try std.testing.expectEqual(@as(i32, 45), r.t_poll_retx);
    try std.testing.expectEqual(@as(u32, 8), r.max_retx_thresh);
    try std.testing.expectEqual(@as(i32, 64), r.poll_pdu);
    try std.testing.expectEqual(@as(i32, 1000), r.poll_byte);
    try std.testing.expectEqual(@as(u32, 32), r.max_window);
    try std.testing.expectEqual(@as(u32, 4096), r.queue_size);
    try std.testing.expectEqual(@as(u32, 4096 * 1507), r.queue_size_bytes);
    try std.testing.expectEqual(@as(u32, 18), r.rx_sn_field_length);
    try std.testing.expectEqual(@as(i32, 100), r.t_reassembly);
    try std.testing.expectEqual(@as(i32, 10), r.t_status_prohibit);
    try std.testing.expectEqual(@as(u32, 0), r.has_max_sn_per_status);

    p.max_sn_per_status = 131072;
    p.rx_sn_field_length = 12;
    apps.srsran_apps_zig_translate_du_high_rlc_am_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 1), r.has_max_sn_per_status);
    try std.testing.expectEqual(@as(u32, 131072), r.max_sn_per_status);
    try std.testing.expectEqual(@as(u32, 12), r.rx_sn_field_length);

    p.tx_sn_field_length = 16;
    apps.srsran_apps_zig_translate_du_high_rlc_am_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 1), r.code);
    p.tx_sn_field_length = 18;
    p.rx_sn_field_length = 6;
    apps.srsran_apps_zig_translate_du_high_rlc_am_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 2), r.code);
}

test "M11 DU-high QoS item translation" {
    var p = apps.DuHighQosTranslateParams{
        .rlc_mode = "am",
        .rlc_mode_len = 2,
        .um_tx_sn_field_length = 12,
        .um_tx_queue_size = 100,
        .um_tx_queue_size_bytes = 200,
        .um_rx_sn_field_length = 12,
        .um_rx_t_reassembly = 40,
        .am_tx_queue_size_bytes = 1234,
        .enable_rlc_metrics = 1,
        .du_report_period_ms = 500,
    };
    var r: apps.DuHighQosTranslateResult = undefined;
    apps.srsran_apps_zig_translate_du_high_qos_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 4), r.rlc_mode);
    try std.testing.expectEqual(@as(u32, 500), r.metrics_period_ms);
    try std.testing.expectEqual(@as(u32, 1234), r.f1u_rlc_queue_bytes_limit);

    p.rlc_mode = "um-bidir";
    p.rlc_mode_len = 8;
    p.um_tx_sn_field_length = 6;
    p.um_tx_queue_size = 100;
    p.um_tx_queue_size_bytes = 200;
    p.um_rx_sn_field_length = 12;
    p.um_rx_t_reassembly = 40;
    p.am_tx_queue_size_bytes = 999;
    p.enable_rlc_metrics = 0;
    apps.srsran_apps_zig_translate_du_high_qos_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 1), r.rlc_mode);
    try std.testing.expectEqual(@as(u32, 6), r.um_tx_sn_field_length);
    try std.testing.expectEqual(@as(u32, 100), r.um_tx_queue_size);
    try std.testing.expectEqual(@as(u32, 200), r.um_tx_queue_size_bytes);
    try std.testing.expectEqual(@as(u32, 12), r.um_rx_sn_field_length);
    try std.testing.expectEqual(@as(i32, 40), r.um_rx_t_reassembly);
    try std.testing.expectEqual(@as(u32, 0), r.metrics_period_ms);
    try std.testing.expectEqual(@as(u32, 200), r.f1u_rlc_queue_bytes_limit);

    p.rlc_mode = "um-unidir-ul";
    p.rlc_mode_len = 12;
    p.um_tx_sn_field_length = 5;
    apps.srsran_apps_zig_translate_du_high_qos_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 2), r.rlc_mode);

    p.rlc_mode = "bogus";
    p.rlc_mode_len = 5;
    apps.srsran_apps_zig_translate_du_high_qos_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 1), r.code);

    p.rlc_mode = "um-bidir";
    p.rlc_mode_len = 8;
    p.um_rx_sn_field_length = 5;
    apps.srsran_apps_zig_translate_du_high_qos_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 2), r.code);

    p.um_rx_sn_field_length = 12;
    p.um_tx_sn_field_length = 5;
    apps.srsran_apps_zig_translate_du_high_qos_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 3), r.code);
}

test "M11 DU-high PCCH and slice RRM translation" {
    var p = apps.DuHighPcchParams{
        .default_paging_cycle = 128,
        .nof_pf = 4,
        .pf_offset = 3,
        .nof_po_per_pf = 2,
    };
    var r: apps.DuHighPcchResult = undefined;
    apps.srsran_apps_zig_translate_du_high_pcch_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 128), r.default_paging_cycle);
    try std.testing.expectEqual(@as(u32, 3), r.paging_frame_offset);
    try std.testing.expectEqual(@as(u32, 2), r.ns);

    p.default_paging_cycle = 96;
    apps.srsran_apps_zig_translate_du_high_pcch_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 1), r.code);

    p.default_paging_cycle = 32;
    p.nof_pf = 4;
    p.pf_offset = 4;
    p.nof_po_per_pf = 2;
    apps.srsran_apps_zig_translate_du_high_pcch_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 2), r.code);

    p.pf_offset = 3;
    p.nof_po_per_pf = 3;
    apps.srsran_apps_zig_translate_du_high_pcch_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 3), r.code);

    p.nof_po_per_pf = 4;
    apps.srsran_apps_zig_translate_du_high_pcch_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 32), r.default_paging_cycle);
    try std.testing.expectEqual(@as(u32, 4), r.ns);

    var slice_p = apps.SliceRrmRbsParams{
        .nof_cell_crbs = 106,
        .min_prb_policy_ratio = 20,
        .max_prb_policy_ratio = 80,
        .ded_prb_policy_ratio = 10,
    };
    var slice_r: apps.SliceRrmRbsResult = undefined;
    apps.srsran_apps_zig_compute_slice_rrm_rbs(&slice_p, &slice_r);
    try std.testing.expectEqual(@as(u32, 10), slice_r.ded_rbs);
    try std.testing.expectEqual(@as(u32, 21), slice_r.min_rbs);
    try std.testing.expectEqual(@as(u32, 84), slice_r.max_rbs);

    slice_p.nof_cell_crbs = 51;
    slice_p.min_prb_policy_ratio = 33;
    slice_p.max_prb_policy_ratio = 100;
    slice_p.ded_prb_policy_ratio = 0;
    apps.srsran_apps_zig_compute_slice_rrm_rbs(&slice_p, &slice_r);
    try std.testing.expectEqual(@as(u32, 0), slice_r.ded_rbs);
    try std.testing.expectEqual(@as(u32, 16), slice_r.min_rbs);
    try std.testing.expectEqual(@as(u32, 51), slice_r.max_rbs);
}

test "M11 DU-high SRB configuration translation" {
    var p = apps.DuHighSrbTranslateParams{
        .has_custom = 0,
        .has_ntn_koffset = 0,
        .max_ntn_koffset = 0,
        .tx_sn_field_length = 0,
        .tx_t_poll_retx = 0,
        .tx_max_retx_thresh = 0,
        .tx_poll_pdu = 0,
        .tx_poll_byte = 0,
        .tx_max_window = 0,
        .tx_queue_size = 0,
        .tx_queue_size_bytes = 0,
        .rx_sn_field_length = 0,
        .rx_t_reassembly = 0,
        .rx_t_status_prohibit = 0,
        .rx_max_sn_per_status = 0,
    };
    var r: apps.DuHighSrbTranslateResult = undefined;
    apps.srsran_apps_zig_translate_du_high_srb_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 4), r.rlc_mode);
    try std.testing.expectEqual(@as(u32, 12), r.pdcp_sn_len);
    try std.testing.expectEqual(@as(u32, 12), r.tx_sn_field_length);
    try std.testing.expectEqual(@as(i32, 45), r.tx_t_poll_retx);
    try std.testing.expectEqual(@as(u32, 8), r.tx_max_retx_thresh);
    try std.testing.expectEqual(@as(i32, -1), r.tx_poll_pdu);
    try std.testing.expectEqual(@as(i32, -1), r.tx_poll_byte);
    try std.testing.expectEqual(@as(u32, 0), r.tx_max_window);
    try std.testing.expectEqual(@as(u32, 32), r.tx_queue_size);
    try std.testing.expectEqual(@as(u32, 64000), r.tx_queue_size_bytes);
    try std.testing.expectEqual(@as(u32, 12), r.rx_sn_field_length);
    try std.testing.expectEqual(@as(i32, 35), r.rx_t_reassembly);
    try std.testing.expectEqual(@as(i32, 0), r.rx_t_status_prohibit);
    try std.testing.expectEqual(@as(u32, 0), r.has_max_sn_per_status);
    try std.testing.expectEqual(@as(u32, 0), r.metrics_period_ms);

    p.has_ntn_koffset = 1;
    p.max_ntn_koffset = 1001;
    apps.srsran_apps_zig_translate_du_high_srb_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(i32, 4000), r.tx_t_poll_retx);

    p.has_custom = 1;
    p.has_ntn_koffset = 0;
    p.tx_sn_field_length = 18;
    p.tx_t_poll_retx = 4500;
    p.tx_max_retx_thresh = 16;
    p.tx_poll_pdu = 32;
    p.tx_poll_byte = 500;
    p.tx_max_window = 512;
    p.tx_queue_size = 256;
    p.tx_queue_size_bytes = 128000;
    p.rx_sn_field_length = 18;
    p.rx_t_reassembly = 50;
    p.rx_t_status_prohibit = 10;
    p.rx_max_sn_per_status = 1234;
    apps.srsran_apps_zig_translate_du_high_srb_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 0), r.code);
    try std.testing.expectEqual(@as(u32, 18), r.tx_sn_field_length);
    try std.testing.expectEqual(@as(i32, 4500), r.tx_t_poll_retx);
    try std.testing.expectEqual(@as(u32, 16), r.tx_max_retx_thresh);
    try std.testing.expectEqual(@as(i32, 32), r.tx_poll_pdu);
    try std.testing.expectEqual(@as(i32, 500), r.tx_poll_byte);
    try std.testing.expectEqual(@as(u32, 512), r.tx_max_window);
    try std.testing.expectEqual(@as(u32, 256), r.tx_queue_size);
    try std.testing.expectEqual(@as(u32, 128000), r.tx_queue_size_bytes);
    try std.testing.expectEqual(@as(u32, 18), r.rx_sn_field_length);
    try std.testing.expectEqual(@as(i32, 50), r.rx_t_reassembly);
    try std.testing.expectEqual(@as(i32, 10), r.rx_t_status_prohibit);
    try std.testing.expectEqual(@as(u32, 1), r.has_max_sn_per_status);
    try std.testing.expectEqual(@as(u32, 1234), r.max_sn_per_status);

    p.has_ntn_koffset = 1;
    p.max_ntn_koffset = 500;
    apps.srsran_apps_zig_translate_du_high_srb_config(&p, &r);
    try std.testing.expectEqual(@as(i32, 4500), r.tx_t_poll_retx);

    p.tx_sn_field_length = 16;
    apps.srsran_apps_zig_translate_du_high_srb_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 1), r.code);
    p.tx_sn_field_length = 18;
    p.rx_sn_field_length = 6;
    apps.srsran_apps_zig_translate_du_high_srb_config(&p, &r);
    try std.testing.expectEqual(@as(u32, 2), r.code);
}

test "M11 P1 app config translation batch" {
    const args = "tx_port=tcp://a,rx_port=tcp://b,,tx_port=tcp://c";
    var spans: [8]apps.AppsStrSpan = undefined;
    const nof_all = apps.srsran_apps_zig_ru_sdr_split_driver_args(args, args.len, &spans, spans.len);
    try std.testing.expectEqual(@as(u32, 3), nof_all);
    try std.testing.expectEqualStrings("tx_port=tcp://a", args[spans[0].offset..][0..spans[0].len]);
    try std.testing.expectEqualStrings("rx_port=tcp://b", args[spans[1].offset..][0..spans[1].len]);
    try std.testing.expectEqualStrings("tx_port=tcp://c", args[spans[2].offset..][0..spans[2].len]);

    const nof_tx = apps.srsran_apps_zig_ru_sdr_extract_zmq_ports(args, args.len, "tx_port", 7, &spans, spans.len);
    try std.testing.expectEqual(@as(u32, 2), nof_tx);
    try std.testing.expectEqualStrings("tcp://a", args[spans[0].offset..][0..spans[0].len]);
    try std.testing.expectEqualStrings("tcp://c", args[spans[1].offset..][0..spans[1].len]);

    const calibrated = apps.srsran_apps_zig_ru_sdr_calibrate_center_freq(100e6, 2e6, 1.0);
    try std.testing.expectApproxEqAbs(@as(f64, 102e6 * 1.000001), calibrated, 1e-3);
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_ru_sdr_lo_offset_normal(0.0));
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_ru_sdr_lo_offset_normal(1.5));

    const lp = apps.RuSdrLowerPhyParams{
        .bandwidth_rb = 273,
        .has_time_alignment_calibration = 1,
        .time_alignment_calibration = -123,
        .max_processing_delay_slot = 7,
        .is_zmq = 1,
        .execution_profile = 3,
        .gain_backoff_db = 12.0,
        .power_ceiling_dbfs = -0.1,
        .enable_clipping = 1,
    };
    var lr: apps.RuSdrLowerPhyResult = undefined;
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_ru_sdr_lower_phy_config(&lp, &lr));
    try std.testing.expectEqual(@as(i32, -123), lr.time_alignment_calibration);
    try std.testing.expectEqual(@as(u32, 0), lr.baseband_rx_buffer_size_policy);
    try std.testing.expectEqual(@as(u32, 9), lr.max_nof_prach_concurrent_requests);
    try std.testing.expectApproxEqAbs(-10.0 * @log10(@as(f32, 12.0 * 273.0)) - 12.0, lr.input_gain_db, 1e-4);
    try std.testing.expectEqual(@as(f32, 1.0), lr.full_scale_lin);
    var lp2 = lp;
    lp2.is_zmq = 0;
    lp2.has_time_alignment_calibration = 0;
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_ru_sdr_lower_phy_config(&lp2, &lr));
    try std.testing.expectEqual(@as(i32, 0), lr.time_alignment_calibration);
    try std.testing.expectEqual(@as(u32, 2), lr.baseband_rx_buffer_size_policy);

    const fp = apps.RuSdrRadioFreqParams{
        .cell_tx_freq_hz = 3.5e9,
        .cell_rx_freq_hz = 3.6e9,
        .center_freq_offset_hz = 1000.0,
        .lo_offset_mhz = 10.0,
        .calibrate_clock_ppm = 2.0,
    };
    var fr: apps.RuSdrRadioFreqResult = undefined;
    apps.srsran_apps_zig_ru_sdr_radio_cell_freqs(&fp, &fr);
    try std.testing.expectApproxEqAbs(@as(f64, 3.5e9 * 1.000002 + 1000.0), fr.center_tx_freq_cal_hz, 0.5);
    try std.testing.expectEqual(@as(u32, 1), fr.lo_offset_normal);
    try std.testing.expectApproxEqAbs(@as(f64, (3.5e9 + 10e6) * 1.000002 + 1000.0), fr.lo_tx_freq_cal_hz, 0.5);

    var idx: u32 = 0;
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_ru_sdr_zmq_addr_index(1, 1, 2, 4, &idx));
    try std.testing.expectEqual(@as(u32, 3), idx);
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_ru_sdr_zmq_addr_index(1, 1, 2, 3, &idx));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_ru_sdr_worker_profile(1, 3));
    try std.testing.expectEqual(@as(u32, 3), apps.srsran_apps_zig_ru_sdr_worker_profile(0, 3));

    try std.testing.expectEqual(@as(u32, 1000), apps.srsran_apps_zig_cu_up_e1ap_metrics_period(1, 1, 1000));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_cu_up_e1ap_metrics_period(1, 0, 1000));
    try std.testing.expectEqual(@as(u32, 1000), apps.srsran_apps_zig_cu_up_pdcp_metrics_period(1, 1000));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_cu_up_pdcp_metrics_period(0, 1000));

    var qos_list: [32]u16 = undefined;
    const nof_qos = apps.srsran_apps_zig_cu_up_default_qos_list(&qos_list, qos_list.len);
    try std.testing.expectEqual(@as(u32, 24), nof_qos);
    try std.testing.expectEqual(@as(u16, 1), qos_list[0]);
    try std.testing.expectEqual(@as(u16, 65), qos_list[4]);
    try std.testing.expectEqual(@as(u16, 90), qos_list[23]);

    const qin = [_]apps.CuUpQosInput{
        .{ .five_qi = 9, .t_notify_ms = 10, .queue_size = 8192, .batch_size = 256 },
        .{ .five_qi = 5, .t_notify_ms = 12, .queue_size = 4096, .batch_size = 128 },
    };
    var qout: [2]apps.CuUpQosOutput = undefined;
    var dup: u32 = 0;
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_cu_up_translate_qos(&qin, 2, 1, 1000, 1, 0, &qout, &dup));
    try std.testing.expectEqual(@as(u32, 1000), qout[0].pdcp_metrics_period_ms);
    try std.testing.expectEqual(@as(i32, 12), qout[1].dl_t_notif_timer_ms);
    try std.testing.expectEqual(@as(u32, 4096), qout[1].queue_size);
    const qdup = [_]apps.CuUpQosInput{
        .{ .five_qi = 9, .t_notify_ms = 10, .queue_size = 8192, .batch_size = 256 },
        .{ .five_qi = 9, .t_notify_ms = 10, .queue_size = 8192, .batch_size = 256 },
    };
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_cu_up_translate_qos(&qdup, 2, 0, 1000, 0, 0, &qout, &dup));
    try std.testing.expectEqual(@as(u32, 1), dup);
    try std.testing.expectEqual(@as(u32, 5), apps.srsran_apps_zig_cu_up_pcap_flags(1, 0, 1));
}

test "M11 P1 E2/FAPI/dynamic config batch" {
    var e2: apps.E2ConfigFlags = undefined;
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_e2_config_flags(1, 0, 1, 0, 1, &e2));
    try std.testing.expectEqual(@as(u32, 1), e2.kpm_enabled);
    try std.testing.expectEqual(@as(u32, 0), e2.rc_enabled);
    try std.testing.expectEqual(@as(u32, 1), e2.ccc_enabled);
    try std.testing.expectEqual(@as(u32, 1), e2.pcap_e2ap_enabled);
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_e2_config_flags(1, 1, 1, 1, 0, &e2));
    try std.testing.expectEqual(@as(u32, 0), e2.ccc_enabled);
    try std.testing.expectEqual(@as(u32, 0), e2.pcap_e2ap_enabled);

    var nof_cells: u32 = 99;
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_fapi_worker_config(0, 3, &nof_cells));
    try std.testing.expectEqual(@as(u32, 0), nof_cells);
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_fapi_worker_config(2, 3, &nof_cells));
    try std.testing.expectEqual(@as(u32, 3), nof_cells);

    var rd: apps.RuDummyConfigParams = undefined;
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_ru_dummy_config(1, 1, 2, 5, 3, 2.5, &rd));
    try std.testing.expectEqual(@as(u32, 1), rd.metrics_enabled);
    try std.testing.expectEqual(@as(u32, 1), rd.scs);
    try std.testing.expectEqual(@as(u32, 2), rd.nof_sectors);
    try std.testing.expectEqual(@as(u32, 5), rd.max_processing_delay_slots);
    try std.testing.expectEqual(@as(u32, 3), rd.dl_processing_delay);
    try std.testing.expectEqual(@as(f32, 2.5), rd.time_scaling);
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_dynamic_worker_blocking_mode(1, 1));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_dynamic_worker_blocking_mode(0, 1));
}

test "M11 P1 app C ABI struct layout static checks" {
    try std.testing.expectEqual(@as(usize, 8), @sizeOf(apps.AppsStrSpan));
    try std.testing.expectEqual(@as(usize, 4), @offsetOf(apps.AppsStrSpan, "len"));
    try std.testing.expectEqual(@as(usize, 36), @sizeOf(apps.RuSdrLowerPhyParams));
    try std.testing.expectEqual(@as(usize, 24), @offsetOf(apps.RuSdrLowerPhyParams, "gain_backoff_db"));
    try std.testing.expectEqual(@as(usize, 32), @offsetOf(apps.RuSdrLowerPhyParams, "enable_clipping"));
    try std.testing.expectEqual(@as(usize, 28), @sizeOf(apps.RuSdrLowerPhyResult));
    try std.testing.expectEqual(@as(usize, 24), @offsetOf(apps.RuSdrLowerPhyResult, "full_scale_lin"));
    try std.testing.expectEqual(@as(usize, 40), @sizeOf(apps.RuSdrRadioFreqParams));
    try std.testing.expectEqual(@as(usize, 32), @offsetOf(apps.RuSdrRadioFreqParams, "calibrate_clock_ppm"));
    try std.testing.expectEqual(@as(usize, 40), @sizeOf(apps.RuSdrRadioFreqResult));
    try std.testing.expectEqual(@as(usize, 32), @offsetOf(apps.RuSdrRadioFreqResult, "lo_offset_normal"));
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(apps.CuUpQosInput));
    try std.testing.expectEqual(@as(usize, 4), @offsetOf(apps.CuUpQosInput, "t_notify_ms"));
    try std.testing.expectEqual(@as(usize, 28), @sizeOf(apps.CuUpQosOutput));
    try std.testing.expectEqual(@as(usize, 16), @offsetOf(apps.CuUpQosOutput, "dl_t_notif_timer_ms"));
    try std.testing.expectEqual(@as(usize, 24), @offsetOf(apps.CuUpQosOutput, "batch_size"));
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(apps.E2ConfigFlags));
    try std.testing.expectEqual(@as(usize, 12), @offsetOf(apps.E2ConfigFlags, "pcap_e2ap_enabled"));
    try std.testing.expectEqual(@as(usize, 24), @sizeOf(apps.RuDummyConfigParams));
    try std.testing.expectEqual(@as(usize, 20), @offsetOf(apps.RuDummyConfigParams, "time_scaling"));
}

test "M11 P1 remaining validator and worker config helpers" {
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_validate_compose3(1, 1, 1));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_validate_compose3(1, 0, 1));
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_validate_compose1(1));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_validate_compose1(0));

    var wp: apps.WorkerMainPoolConfig = undefined;
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_translate_worker_main_pool_config(1, 4, 128, 50, &wp));
    try std.testing.expectEqual(@as(u32, 1), wp.has_nof_main_pool_threads);
    try std.testing.expectEqual(@as(u32, 4), wp.nof_main_pool_threads);
    try std.testing.expectEqual(@as(u32, 128), wp.main_pool_task_queue_size);
    try std.testing.expectEqual(@as(u32, 50), wp.main_pool_backoff_period_us);
    try std.testing.expectEqual(@as(usize, 16), @sizeOf(apps.WorkerMainPoolConfig));
    try std.testing.expectEqual(@as(usize, 12), @offsetOf(apps.WorkerMainPoolConfig, "main_pool_backoff_period_us"));
}

test "M11 P5a app/unit/helper/service helpers" {
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5_factory_enabled());
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5_anchor());
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5_ptr_valid(&apps.srsran_apps_zig_p5_anchor));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_p5_ptr_valid(null));
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5_bool_identity(1));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_p5_bool_identity(0));
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5_nonzero_u32(3));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_p5_nonzero_u32(0));
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5_index_exceeds(4, 4));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_p5_index_exceeds(3, 4));
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5_eq_u32(7, 7));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_p5_eq_u32(7, 8));
    try std.testing.expectEqual(@as(u32, 5), apps.srsran_apps_zig_p5_clamp_u32(8, 5));
    try std.testing.expectEqual(@as(u32, 3), apps.srsran_apps_zig_p5_clamp_u32(3, 5));
}

test "M11 P5b app main/startup helpers" {
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5b_factory_enabled());
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5b_anchor());
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5b_ptr_valid(&apps.srsran_apps_zig_p5b_anchor));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_p5b_ptr_valid(null));
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5b_bool_identity(1));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_p5b_bool_identity(0));
    try std.testing.expectEqual(@as(u32, 1), apps.srsran_apps_zig_p5b_nonzero_u32(5));
    try std.testing.expectEqual(@as(u32, 0), apps.srsran_apps_zig_p5b_nonzero_u32(0));
}
