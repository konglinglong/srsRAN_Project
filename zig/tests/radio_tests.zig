// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");
const radio = @import("radio");

fn makeChannel(center: f64, lo: f64, gain: f64, args: []const u8) radio.Channel {
    return .{
        .center_frequency_hz = center,
        .lo_frequency_hz = lo,
        .gain_db = gain,
        .args = args.ptr,
        .args_len = @intCast(args.len),
    };
}

fn makeStream(channels: []const radio.Channel, stream_args: []const u8, is_tx: u32) radio.Stream {
    return .{
        .channels = channels.ptr,
        .nof_channels = @intCast(channels.len),
        .args = stream_args.ptr,
        .args_len = @intCast(stream_args.len),
        .is_tx = is_tx,
    };
}

fn makeConfig(
    clock_src: u32,
    sync_src: u32,
    tx: []const radio.Stream,
    rx: []const radio.Stream,
    rate: f64,
    otw: u32,
    tx_mode: u32,
    power: f32,
    has_b2: u32,
) radio.Config {
    return .{
        .clock_src = clock_src,
        .sync_src = sync_src,
        .tx_streams = tx.ptr,
        .nof_tx_streams = @intCast(tx.len),
        .rx_streams = rx.ptr,
        .nof_rx_streams = @intCast(rx.len),
        .sampling_rate_hz = rate,
        .otw_format = otw,
        .tx_mode = tx_mode,
        .power_ramping_us = power,
        .has_b2_args = has_b2,
    };
}

test "M10 radio ZMQ validator" {
    const tx_ch = [_]radio.Channel{makeChannel(3.5e9, 0.0, 20.0, "tcp://*:1234")};
    const rx_ch = [_]radio.Channel{makeChannel(3.5e9, 0.0, 10.0, "tcp://localhost:1234")};
    const tx_streams = [_]radio.Stream{makeStream(&tx_ch, "", 0)};
    const rx_streams = [_]radio.Stream{makeStream(&rx_ch, "", 0)};
    var result: radio.ValidationResult = undefined;

    const valid = makeConfig(0, 0, &tx_streams, &rx_streams, 1.92e6, 0, 0, 0.0, 0);
    try std.testing.expectEqual(@as(i32, 0), radio.srsran_radio_zig_validate_zmq(&valid, &result));

    var cfg = valid;
    cfg.clock_src = 1;
    try std.testing.expectEqual(@as(i32, 1), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    cfg = valid;
    cfg.sync_src = 1;
    try std.testing.expectEqual(@as(i32, 2), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    cfg = valid;
    cfg.nof_tx_streams = 0;
    try std.testing.expectEqual(@as(i32, 3), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    cfg = valid;
    cfg.nof_tx_streams = 0;
    cfg.nof_rx_streams = 0;
    try std.testing.expectEqual(@as(i32, 4), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    cfg = valid;
    const empty_streams = [_]radio.Stream{makeStream(&[_]radio.Channel{}, "", 0)};
    cfg.tx_streams = &empty_streams;
    try std.testing.expectEqual(@as(i32, 5), radio.srsran_radio_zig_validate_zmq(&cfg, &result));

    var bad_ch = tx_ch;
    bad_ch[0].center_frequency_hz = 0.0;
    const bad_center = [_]radio.Stream{makeStream(&bad_ch, "", 0)};
    cfg = valid;
    cfg.tx_streams = &bad_center;
    try std.testing.expectEqual(@as(i32, 6), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    bad_ch = tx_ch;
    bad_ch[0].lo_frequency_hz = 1.0;
    const bad_lo = [_]radio.Stream{makeStream(&bad_ch, "", 0)};
    cfg.tx_streams = &bad_lo;
    try std.testing.expectEqual(@as(i32, 7), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    bad_ch = tx_ch;
    bad_ch[0].gain_db = std.math.nan(f64);
    const bad_gain = [_]radio.Stream{makeStream(&bad_ch, "", 0)};
    cfg.tx_streams = &bad_gain;
    try std.testing.expectEqual(@as(i32, 8), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    bad_ch = tx_ch;
    bad_ch[0].args = "auto".ptr;
    bad_ch[0].args_len = 4;
    const bad_args = [_]radio.Stream{makeStream(&bad_ch, "", 0)};
    cfg.tx_streams = &bad_args;
    try std.testing.expectEqual(@as(i32, 9), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    const bad_stream_args = [_]radio.Stream{makeStream(&tx_ch, "some args", 0)};
    cfg.tx_streams = &bad_stream_args;
    try std.testing.expectEqual(@as(i32, 10), radio.srsran_radio_zig_validate_zmq(&cfg, &result));

    cfg = valid;
    cfg.sampling_rate_hz = 0.0;
    try std.testing.expectEqual(@as(i32, 11), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    cfg.sampling_rate_hz = -1.0;
    try std.testing.expectEqual(@as(i32, 12), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    cfg = valid;
    cfg.otw_format = 1;
    try std.testing.expectEqual(@as(i32, 13), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    cfg = valid;
    cfg.tx_mode = 1;
    try std.testing.expectEqual(@as(i32, 14), radio.srsran_radio_zig_validate_zmq(&cfg, &result));
    cfg = valid;
    cfg.power_ramping_us = 1.0;
    try std.testing.expectEqual(@as(i32, 15), radio.srsran_radio_zig_validate_zmq(&cfg, &result));

    // TCP socket argument forms.
    const good_cases = [_][]const u8{ "tcp://*:1234", "tcp://localhost:1234", "tcp://:1234", "tcp://host-name_1.:999" };
    for (good_cases) |text| {
        const ch = [_]radio.Channel{makeChannel(3.5e9, 0.0, 20.0, text)};
        const st = [_]radio.Stream{makeStream(&ch, "", 0)};
        var ok_cfg = valid;
        ok_cfg.tx_streams = &st;
        ok_cfg.nof_tx_streams = 1;
        try std.testing.expectEqual(@as(i32, 0), radio.srsran_radio_zig_validate_zmq(&ok_cfg, &result));
    }
    const bad_cases = [_][]const u8{ "tcp://.host:1", "tcp://host:12a", "tcp://host:1:2", "http://*:1", "tcp://host" };
    for (bad_cases) |text| {
        const ch = [_]radio.Channel{makeChannel(3.5e9, 0.0, 20.0, text)};
        const st = [_]radio.Stream{makeStream(&ch, "", 0)};
        var bad_cfg = valid;
        bad_cfg.tx_streams = &st;
        bad_cfg.nof_tx_streams = 1;
        try std.testing.expectEqual(@as(i32, 9), radio.srsran_radio_zig_validate_zmq(&bad_cfg, &result));
    }
}

test "M10 radio UHD validator" {
    const tx_ch = [_]radio.Channel{makeChannel(3.5e9, 0.0, 20.0, "channel_arg0=123")};
    const rx_ch = [_]radio.Channel{makeChannel(3.5e9, 0.0, 10.0, "")};
    const tx_streams = [_]radio.Stream{makeStream(&tx_ch, "", 1)};
    const rx_streams = [_]radio.Stream{makeStream(&rx_ch, "", 0)};
    var result: radio.ValidationResult = undefined;
    const valid = makeConfig(1, 3, &tx_streams, &rx_streams, 1.92e6, 3, 0, 0.0, 0);
    try std.testing.expectEqual(@as(i32, 0), radio.srsran_radio_zig_validate_uhd(&valid, &result));

    var cfg = valid;
    cfg.clock_src = 4;
    try std.testing.expectEqual(@as(i32, 1), radio.srsran_radio_zig_validate_uhd(&cfg, &result));
    cfg = valid;
    cfg.sync_src = 4;
    try std.testing.expectEqual(@as(i32, 2), radio.srsran_radio_zig_validate_uhd(&cfg, &result));
    cfg = valid;
    cfg.nof_tx_streams = 0;
    try std.testing.expectEqual(@as(i32, 3), radio.srsran_radio_zig_validate_uhd(&cfg, &result));
    cfg.nof_rx_streams = 0;
    try std.testing.expectEqual(@as(i32, 4), radio.srsran_radio_zig_validate_uhd(&cfg, &result));

    var bad_ch = tx_ch;
    bad_ch[0].center_frequency_hz = 0.0;
    const bad_center_tx = [_]radio.Stream{makeStream(&bad_ch, "", 1)};
    cfg = valid;
    cfg.tx_streams = &bad_center_tx;
    try std.testing.expectEqual(@as(i32, 6), radio.srsran_radio_zig_validate_uhd(&cfg, &result));
    const bad_center_rx = [_]radio.Stream{makeStream(&bad_ch, "", 0)};
    cfg = valid;
    cfg.rx_streams = &bad_center_rx;
    try std.testing.expectEqual(@as(i32, 7), radio.srsran_radio_zig_validate_uhd(&cfg, &result));

    bad_ch = tx_ch;
    bad_ch[0].gain_db = std.math.inf(f64);
    const bad_gain = [_]radio.Stream{makeStream(&bad_ch, "", 1)};
    cfg = valid;
    cfg.tx_streams = &bad_gain;
    try std.testing.expectEqual(@as(i32, 8), radio.srsran_radio_zig_validate_uhd(&cfg, &result));

    bad_ch = tx_ch;
    const bad_text = "arguments 'invalid";
    bad_ch[0].args = bad_text.ptr;
    bad_ch[0].args_len = @intCast(bad_text.len);
    const bad_args = [_]radio.Stream{makeStream(&bad_ch, "", 1)};
    cfg = valid;
    cfg.tx_streams = &bad_args;
    try std.testing.expectEqual(@as(i32, 9), radio.srsran_radio_zig_validate_uhd(&cfg, &result));
    try std.testing.expectEqual(@as(u32, bad_text.len), result.args_len);
    try std.testing.expectEqualStrings(bad_text, result.args.?[0..result.args_len]);

    const two_ch = [_]radio.Channel{
        makeChannel(3.5e9, 0.0, 20.0, "a=b"),
        makeChannel(3.5e9, 0.0, 20.0, ""),
    };
    const tx_two = [_]radio.Stream{makeStream(&two_ch, "", 1)};
    cfg = valid;
    cfg.tx_streams = &tx_two;
    cfg.has_b2_args = 1;
    try std.testing.expectEqual(@as(i32, 10), radio.srsran_radio_zig_validate_uhd(&cfg, &result));
    cfg.has_b2_args = 0;
    try std.testing.expectEqual(@as(i32, 0), radio.srsran_radio_zig_validate_uhd(&cfg, &result));

    cfg = valid;
    cfg.sampling_rate_hz = 0.0;
    try std.testing.expectEqual(@as(i32, 11), radio.srsran_radio_zig_validate_uhd(&cfg, &result));
    cfg.sampling_rate_hz = -1.0;
    try std.testing.expectEqual(@as(i32, 12), radio.srsran_radio_zig_validate_uhd(&cfg, &result));
    cfg = valid;
    cfg.otw_format = 4;
    try std.testing.expectEqual(@as(i32, 13), radio.srsran_radio_zig_validate_uhd(&cfg, &result));
    cfg = valid;
    cfg.power_ramping_us = -1.0;
    try std.testing.expectEqual(@as(i32, 14), radio.srsran_radio_zig_validate_uhd(&cfg, &result));

    const good_args = [_][]const u8{ "", "a=b", "channel_arg0=123,channel_arg2=foo", "a=b,", "a=b,,c=d", "a=b=c" };
    for (good_args) |text| {
        const ch = [_]radio.Channel{makeChannel(3.5e9, 0.0, 20.0, text)};
        const st = [_]radio.Stream{makeStream(&ch, "", 1)};
        var ok_cfg = valid;
        ok_cfg.tx_streams = &st;
        try std.testing.expectEqual(@as(i32, 0), radio.srsran_radio_zig_validate_uhd(&ok_cfg, &result));
    }
    const bad_cases = [_][]const u8{ ",a=b", "a-b", "a=b c", "a=b; c=d" };
    for (bad_cases) |text| {
        const ch = [_]radio.Channel{makeChannel(3.5e9, 0.0, 20.0, text)};
        const st = [_]radio.Stream{makeStream(&ch, "", 1)};
        var bad_cfg = valid;
        bad_cfg.tx_streams = &st;
        try std.testing.expectEqual(@as(i32, 9), radio.srsran_radio_zig_validate_uhd(&bad_cfg, &result));
    }
}

test "M13 P23 ZMQ socket validation and timestamp helpers" {
    try std.testing.expectEqual(@as(u32, 1), radio.srsran_radio_zig_zmq_socket_type_valid(1, 1));
    try std.testing.expectEqual(@as(u32, 0), radio.srsran_radio_zig_zmq_socket_type_valid(1, 3));
    try std.testing.expectEqual(@as(u32, 1), radio.srsran_radio_zig_zmq_tx_needs_align(5, 10));
    try std.testing.expectEqual(@as(u32, 0), radio.srsran_radio_zig_zmq_tx_needs_align(10, 10));
    try std.testing.expectEqual(@as(u32, 1), radio.srsran_radio_zig_zmq_tx_late(11, 10));
    try std.testing.expectEqual(@as(u32, 0), radio.srsran_radio_zig_zmq_tx_late(10, 10));
    try std.testing.expectEqual(@as(u64, 25), radio.srsran_radio_zig_zmq_timestamp_add(10, 15));
}
