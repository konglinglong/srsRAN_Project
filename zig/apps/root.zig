// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");

// ---------------------------------------------------------------------------
// CPU affinity parsing
// ---------------------------------------------------------------------------

pub const CpuRange = extern struct {
    start: u32,
    end: u32,
};

pub const CpuParseResult = extern struct {
    code: u32,
    cpu: u32,
    range_start: u32,
    range_end: u32,
    token: ?[*]const u8,
    token_len: u32,
    outer_token: ?[*]const u8,
    outer_token_len: u32,
};

const CpuParseError = enum(u32) {
    ok = 0,
    parse_int = 1,
    invalid_cpu = 2,
    range_parse_int = 3,
    range_invalid_cpu = 4,
    range_not_two = 5,
    range_order = 6,
    too_many_ranges = 7,
};

const ParseOneResult = union(enum) {
    ok: u32,
    parse_int,
    invalid_cpu: u32,
};

fn isSpace(c: u8) bool {
    return c == ' ' or c == '\t' or c == '\n' or c == '\r' or c == '\x0b' or c == '\x0c';
}

// Mimics std::stoi: leading whitespace, optional sign, decimal digits, ignores trailing characters.
fn parseStoi(token: []const u8) ?i32 {
    var i: usize = 0;
    while (i < token.len and isSpace(token[i])) i += 1;
    if (i >= token.len) return null;
    var negative = false;
    if (token[i] == '+' or token[i] == '-') {
        negative = token[i] == '-';
        i += 1;
    }
    const digits_start = i;
    var value: i64 = 0;
    const limit: i64 = if (negative) 2147483648 else 2147483647;
    while (i < token.len and token[i] >= '0' and token[i] <= '9') : (i += 1) {
        const digit: i64 = token[i] - '0';
        if (value > @divTrunc(limit - digit, 10)) return null;
        value = value * 10 + digit;
    }
    if (i == digits_start) return null;
    if (negative) {
        if (value == 2147483648) return std.math.minInt(i32);
        return @intCast(-value);
    }
    return @intCast(value);
}

fn isCpuAvailable(cpu_idx: u32, available_bits: ?[*]const u8, available_bits_len: u32, nof_cpus: u32) bool {
    if (cpu_idx >= nof_cpus) return false;
    const byte_idx: u32 = cpu_idx >> 3;
    if (byte_idx >= available_bits_len) return false;
    const bits = available_bits orelse return false;
    const mask: u8 = @as(u8, 1) << @intCast(cpu_idx & 7);
    return (bits[byte_idx] & mask) != 0;
}

fn parseOneCpu(token: []const u8, available_bits: ?[*]const u8, available_bits_len: u32, nof_cpus: u32) ParseOneResult {
    const parsed = parseStoi(token) orelse return .parse_int;
    const cpu_u32: u32 = @bitCast(parsed);
    if (!isCpuAvailable(cpu_u32, available_bits, available_bits_len, nof_cpus)) {
        return .{ .invalid_cpu = cpu_u32 };
    }
    return .{ .ok = cpu_u32 };
}

fn setTokenOut(result: *CpuParseResult, token: []const u8) void {
    result.token = token.ptr;
    result.token_len = @intCast(token.len);
}

fn setOuterTokenOut(result: *CpuParseResult, token: []const u8) void {
    result.outer_token = token.ptr;
    result.outer_token_len = @intCast(token.len);
}

pub export fn srsran_apps_zig_parse_cpu_affinity(
    value: ?[*]const u8,
    value_len: u32,
    available_bits: ?[*]const u8,
    available_bits_len: u32,
    nof_cpus: u32,
    out_ranges: ?[*]CpuRange,
    max_ranges: u32,
    out_nof_ranges: ?*u32,
    result: ?*CpuParseResult,
) callconv(.c) i32 {
    const out_res = result orelse return 0;
    const out_count = out_nof_ranges orelse return 0;
    out_res.* = .{
        .code = 0,
        .cpu = 0,
        .range_start = 0,
        .range_end = 0,
        .token = null,
        .token_len = 0,
        .outer_token = null,
        .outer_token_len = 0,
    };
    out_count.* = 0;
    if (value == null and value_len != 0) return 0;
    if (out_ranges == null and max_ranges != 0) return 0;
    const src: []const u8 = if (value_len == 0) "" else (value orelse return 0)[0..value_len];

    var count: u32 = 0;
    var pos: usize = 0;
    while (true) {
        const entry_start = pos;
        while (pos < src.len and src[pos] != ',') pos += 1;
        const entry = src[entry_start..pos];
        const at_end = pos >= src.len;

        // A '-' in the entry switches to range parsing, matching the original parser.
        if (std.mem.indexOfScalar(u8, entry, '-') != null) {
            var tokens: [3]?[]const u8 = .{ null, null, null };
            var token_count: usize = 0;
            var range_pos: usize = 0;
            while (true) {
                const component_start = range_pos;
                while (range_pos < entry.len and entry[range_pos] != '-') range_pos += 1;
                if (token_count < tokens.len) tokens[token_count] = entry[component_start..range_pos];
                token_count += 1;
                if (range_pos >= entry.len) break;
                range_pos += 1;
            }
            if (token_count != 2) {
                out_res.code = @backingInt(CpuParseError.range_not_two);
                setOuterTokenOut(out_res, entry);
                return 0;
            }
            const t0 = tokens[0].?;
            const t1 = tokens[1].?;
            const p0 = parseOneCpu(t0, available_bits, available_bits_len, nof_cpus);
            switch (p0) {
                .ok => {},
                .parse_int => {
                    out_res.code = @backingInt(CpuParseError.range_parse_int);
                    setTokenOut(out_res, t0);
                    setOuterTokenOut(out_res, entry);
                    return 0;
                },
                .invalid_cpu => |cpu| {
                    out_res.code = @backingInt(CpuParseError.range_invalid_cpu);
                    out_res.cpu = cpu;
                    setTokenOut(out_res, t0);
                    setOuterTokenOut(out_res, entry);
                    return 0;
                },
            }
            const p1 = parseOneCpu(t1, available_bits, available_bits_len, nof_cpus);
            switch (p1) {
                .ok => {},
                .parse_int => {
                    out_res.code = @backingInt(CpuParseError.range_parse_int);
                    setTokenOut(out_res, t1);
                    setOuterTokenOut(out_res, entry);
                    return 0;
                },
                .invalid_cpu => |cpu| {
                    out_res.code = @backingInt(CpuParseError.range_invalid_cpu);
                    out_res.cpu = cpu;
                    setTokenOut(out_res, t1);
                    setOuterTokenOut(out_res, entry);
                    return 0;
                },
            }
            const start = p0.ok;
            const stop = p1.ok;
            if (stop <= start) {
                out_res.code = @backingInt(CpuParseError.range_order);
                out_res.range_start = start;
                out_res.range_end = stop;
                return 0;
            }
            if (count >= max_ranges) {
                out_res.code = @backingInt(CpuParseError.too_many_ranges);
                return 0;
            }
            out_ranges.?[count] = .{ .start = start, .end = stop + 1 };
            count += 1;
        } else {
            switch (parseOneCpu(entry, available_bits, available_bits_len, nof_cpus)) {
                .ok => |cpu| {
                    if (count >= max_ranges) {
                        out_res.code = @backingInt(CpuParseError.too_many_ranges);
                        return 0;
                    }
                    out_ranges.?[count] = .{ .start = cpu, .end = cpu + 1 };
                    count += 1;
                },
                .parse_int => {
                    out_res.code = @backingInt(CpuParseError.parse_int);
                    setTokenOut(out_res, entry);
                    return 0;
                },
                .invalid_cpu => |cpu| {
                    out_res.code = @backingInt(CpuParseError.invalid_cpu);
                    out_res.cpu = cpu;
                    setTokenOut(out_res, entry);
                    return 0;
                },
            }
        }
        if (at_end) break;
        pos += 1;
    }
    out_count.* = count;
    return 1;
}

// ---------------------------------------------------------------------------
// RU OFH application validation
// ---------------------------------------------------------------------------

pub const RuOfhCellParams = extern struct {
    syms_per_slot: u32,
    slots_per_subframe: u32,
    t1a_min_cp_dl_us: i64,
    t1a_max_cp_dl_us: i64,
    t1a_min_cp_ul_us: i64,
    t1a_max_cp_ul_us: i64,
    t1a_min_up_us: i64,
    t1a_max_up_us: i64,
    nof_antennas_dl: u32,
    nof_antennas_ul: u32,
    nof_prach_ports: u32,
    dl_ports: ?[*]const u32,
    nof_dl_ports: u32,
    ul_ports: ?[*]const u32,
    nof_ul_ports: u32,
    prach_ports: ?[*]const u32,
    nof_prach_port_ids: u32,
    scaling_kind: u32,
    has_backoff: u32,
    ru_reference_level_dbfs: f32,
    subcarrier_rms_backoff_db: f32,
    iq_scaling: f32,
};

pub export fn srsran_apps_zig_validate_ru_ofh_top(
    config_cells: u32,
    cell_configs: u32,
    cell_affinities: u32,
    txrx_affinities: u32,
) callconv(.c) i32 {
    if (config_cells != cell_configs) return 1;
    if (cell_affinities != cell_configs) return 2;
    if (txrx_affinities > cell_configs) return 3;
    return 0;
}

fn windowExceeds(diff_us: i64, symbol_duration_us: f64) bool {
    return @as(f64, @floatFromInt(diff_us)) > symbol_duration_us;
}

fn hasDuplicates(ports: ?[*]const u32, nof_ports: u32) bool {
    if (nof_ports <= 1) return false;
    const p = ports orelse return true;
    var i: u32 = 0;
    while (i < nof_ports) : (i += 1) {
        var j: u32 = i + 1;
        while (j < nof_ports) : (j += 1) {
            if (p[i] == p[j]) return true;
        }
    }
    return false;
}

pub export fn srsran_apps_zig_validate_ru_ofh_cell(
    params: ?*const RuOfhCellParams,
    out_symbol_duration_us: ?*f64,
) callconv(.c) i32 {
    const p = params orelse return -1;
    if (p.syms_per_slot == 0 or p.slots_per_subframe == 0) return -1;
    const per_subframe: f64 = @floatFromInt(p.syms_per_slot * p.slots_per_subframe);
    const symbol_duration_us: f64 = 1e3 / per_subframe;
    if (out_symbol_duration_us) |out| out.* = symbol_duration_us;

    if (!windowExceeds(p.t1a_max_cp_dl_us - p.t1a_min_cp_dl_us, symbol_duration_us)) return 1;
    if (!windowExceeds(p.t1a_max_cp_ul_us - p.t1a_min_cp_ul_us, symbol_duration_us)) return 2;
    if (!windowExceeds(p.t1a_max_up_us - p.t1a_min_up_us, symbol_duration_us)) return 3;

    if (p.nof_antennas_dl != p.nof_dl_ports) return 4;
    if (p.nof_antennas_ul > p.nof_ul_ports) return 5;
    if (p.nof_antennas_ul > p.nof_prach_port_ids) return 6;
    if (p.nof_prach_ports > p.nof_prach_port_ids) return 7;
    if (hasDuplicates(p.dl_ports, p.nof_dl_ports)) return 8;
    if (hasDuplicates(p.ul_ports, p.nof_ul_ports)) return 9;
    if (hasDuplicates(p.prach_ports, p.nof_prach_port_ids)) return 10;

    switch (p.scaling_kind) {
        1 => {
            if (!(p.ru_reference_level_dbfs <= 0.0)) return 11;
            if (p.has_backoff != 0 and !(p.subcarrier_rms_backoff_db >= 0.0)) return 12;
        },
        2 => {
            if (!(p.iq_scaling >= 0.0)) return 13;
        },
        else => return 14,
    }
    return 0;
}

pub export fn srsran_apps_zig_validate_ru_ofh_hal(
    has_hal: u32,
    eal_args_len: u32,
    dpdk_compiled: u32,
) callconv(.c) i32 {
    if (dpdk_compiled != 0 and has_hal != 0 and eal_args_len == 0) return 1;
    return 0;
}

// ---------------------------------------------------------------------------
// RU OFH translation helpers
// ---------------------------------------------------------------------------

fn ratioUsToSymbols(us: i64, symbol_duration_ns: f64) f64 {
    return (@as(f64, @floatFromInt(us)) * 1000.0) / symbol_duration_ns;
}

fn floorToU32(ratio: f64, out: *u32) bool {
    if (!(ratio >= 0.0) or !std.math.isFinite(ratio)) return false;
    const rounded = @floor(ratio);
    if (rounded > 4294967295.0) return false;
    out.* = @intFromFloat(rounded);
    return true;
}

fn ceilToU32(ratio: f64, out: *u32) bool {
    if (!(ratio >= 0.0) or !std.math.isFinite(ratio)) return false;
    const rounded = @ceil(ratio);
    if (rounded > 4294967295.0) return false;
    out.* = @intFromFloat(rounded);
    return true;
}

pub export fn srsran_apps_zig_ru_ofh_rx_symbols(
    ta4_min_us: i64,
    ta4_max_us: i64,
    symbol_duration_ns: f64,
    out_sym_start: ?*u32,
    out_sym_end: ?*u32,
) callconv(.c) i32 {
    const o_start = out_sym_start orelse return 0;
    const o_end = out_sym_end orelse return 0;
    if (!(symbol_duration_ns > 0.0) or !std.math.isFinite(symbol_duration_ns)) return 0;
    var start_val: u32 = 0;
    var end_val: u32 = 0;
    if (!floorToU32(ratioUsToSymbols(ta4_min_us, symbol_duration_ns), &start_val)) return 0;
    if (!ceilToU32(ratioUsToSymbols(ta4_max_us, symbol_duration_ns), &end_val)) return 0;
    o_start.* = start_val;
    o_end.* = end_val;
    return 1;
}

pub export fn srsran_apps_zig_ru_ofh_tx_symbols(
    t1a_max_cp_dl_us: i64,
    t1a_min_cp_dl_us: i64,
    t1a_max_cp_ul_us: i64,
    t1a_min_cp_ul_us: i64,
    t1a_max_up_us: i64,
    t1a_min_up_us: i64,
    symbol_duration_ns: f64,
    out_syms: ?[*]u32,
) callconv(.c) i32 {
    const out = out_syms orelse return 0;
    if (!(symbol_duration_ns > 0.0) or !std.math.isFinite(symbol_duration_ns)) return 0;
    const inputs = [_]i64{
        t1a_max_cp_dl_us,
        t1a_min_cp_dl_us,
        t1a_max_cp_ul_us,
        t1a_min_cp_ul_us,
        t1a_max_up_us,
        t1a_min_up_us,
    };
    const use_floor = [_]bool{ true, false, true, false, true, false };
    var i: usize = 0;
    while (i < inputs.len) : (i += 1) {
        const ratio = ratioUsToSymbols(inputs[i], symbol_duration_ns);
        var value: u32 = 0;
        const ok = if (use_floor[i]) floorToU32(ratio, &value) else ceilToU32(ratio, &value);
        if (!ok) return 0;
        out[i] = value;
    }
    return 1;
}

fn hexDigit(c: u8) ?u8 {
    if (c >= '0' and c <= '9') return c - '0';
    if (c >= 'a' and c <= 'f') return c - 'a' + 10;
    if (c >= 'A' and c <= 'F') return c - 'A' + 10;
    return null;
}

pub export fn srsran_apps_zig_parse_mac_address(
    mac_str: ?[*]const u8,
    mac_len: u32,
    out_mac: ?[*]u8,
) callconv(.c) i32 {
    const out = out_mac orelse return 0;
    if (mac_str == null and mac_len != 0) return 0;
    const src: []const u8 = if (mac_len == 0) "" else (mac_str orelse return 0)[0..mac_len];
    var pos: usize = 0;
    var idx: usize = 0;
    while (idx < 6) : (idx += 1) {
        while (pos < src.len and (src[pos] == ' ' or src[pos] == '\t')) pos += 1;
        var count: usize = 0;
        var value: u32 = 0;
        while (pos < src.len and count < 2) {
            const digit = hexDigit(src[pos]) orelse break;
            value = value * 16 + digit;
            pos += 1;
            count += 1;
        }
        if (count == 0) return 0;
        out[idx] = @intCast(value);
        if (idx < 5) {
            if (pos >= src.len or src[pos] != ':') return 0;
            pos += 1;
        }
    }
    return 1;
}

// ---------------------------------------------------------------------------
// gNB slicing autoderivation
// ---------------------------------------------------------------------------

fn slicePairExists(sst: []const u32, sd: []const u32, count: usize, p_sst: u32, p_sd: u32) bool {
    var i: usize = 0;
    while (i < count) : (i += 1) {
        if (sst[i] == p_sst and sd[i] == p_sd) return true;
    }
    return false;
}

pub export fn srsran_apps_zig_autoderive_slices(
    du_sst: ?[*]const u32,
    du_sd: ?[*]const u32,
    nof_du: u32,
    cu_sst: ?[*]const u32,
    cu_sd: ?[*]const u32,
    nof_cu: u32,
    out_sst: ?[*]u32,
    out_sd: ?[*]u32,
    out_cap: u32,
    out_count: ?*u32,
) callconv(.c) i32 {
    const count_out = out_count orelse return 0;
    count_out.* = 0;
    if (nof_du != 0 and (du_sst == null or du_sd == null)) return 0;
    if (nof_cu != 0 and (cu_sst == null or cu_sd == null)) return 0;
    if (out_cap != 0 and (out_sst == null or out_sd == null)) return 0;

    const d_sst: []const u32 = if (nof_du == 0) &.{} else du_sst.?[0..nof_du];
    const d_sd: []const u32 = if (nof_du == 0) &.{} else du_sd.?[0..nof_du];
    const c_sst: []const u32 = if (nof_cu == 0) &.{} else cu_sst.?[0..nof_cu];
    const c_sd: []const u32 = if (nof_cu == 0) &.{} else cu_sd.?[0..nof_cu];
    const o_sst: []u32 = if (out_cap == 0) &.{} else out_sst.?[0..out_cap];
    const o_sd: []u32 = if (out_cap == 0) &.{} else out_sd.?[0..out_cap];

    var count: usize = 0;
    var i: usize = 0;
    while (i < d_sst.len) : (i += 1) {
        const sst = d_sst[i];
        const sd = d_sd[i];
        if (slicePairExists(c_sst, c_sd, c_sst.len, sst, sd)) continue;
        if (slicePairExists(o_sst, o_sd, count, sst, sd)) continue;
        if (count >= out_cap) return 0;
        o_sst[count] = sst;
        o_sd[count] = sd;
        count += 1;
    }
    count_out.* = @intCast(count);
    return 1;
}

// ---------------------------------------------------------------------------
// Application metrics helpers
// ---------------------------------------------------------------------------

pub export fn srsran_apps_zig_measurements_to_metrics(
    period_us: u64,
    duration_ns: u64,
    user_us: u64,
    system_us: u64,
    max_rss_kb: i64,
    out_cpu_usage_percentage: ?*f32,
    out_cpu_utilization_nof_cpus: ?*f32,
    out_memory_bytes: ?*u32,
) callconv(.c) i32 {
    const o_pct = out_cpu_usage_percentage orelse return 0;
    const o_util = out_cpu_utilization_nof_cpus orelse return 0;
    const o_mem = out_memory_bytes orelse return 0;
    const total_cpu_us: u64 = user_us +% system_us;
    const total_f: f64 = @floatFromInt(total_cpu_us);
    o_pct.* = @floatCast(total_f / @as(f64, @floatFromInt(period_us)));
    o_util.* = @floatCast(total_f / @as(f64, @floatFromInt(duration_ns)));
    const rss_u: u64 = @bitCast(max_rss_kb);
    const mem_u64: u64 = rss_u *% 1024;
    o_mem.* = @truncate(mem_u64);
    return 1;
}

pub export fn srsran_apps_zig_calculate_energy_diff(current_uj: u64, previous_uj: u64) callconv(.c) u64 {
    const diff_u: u64 = current_uj -% previous_uj;
    const diff_i: i64 = @bitCast(diff_u);
    if (diff_i < 0) {
        const max_u: u64 = ~@as(u64, 0);
        return (max_u - previous_uj) +% current_uj;
    }
    return diff_u;
}

pub export fn srsran_apps_zig_power_usage_watts(consumed_energy_uj: u64, time_diff_us: u64) callconv(.c) f64 {
    const energy_f: f64 = @floatFromInt(consumed_energy_uj);
    const time_f: f64 = @floatFromInt(time_diff_us);
    return energy_f / time_f;
}

// ---------------------------------------------------------------------------
// Process lifecycle and command line helpers
// ---------------------------------------------------------------------------

var app_running_state = std.atomic.Value(u32).init(1);

extern "c" fn usleep(usec: c_uint) c_int;

pub export fn srsran_apps_zig_app_lifecycle_reset() callconv(.c) i32 {
    app_running_state.store(1, .monotonic);
    return 1;
}

pub export fn srsran_apps_zig_request_app_stop() callconv(.c) i32 {
    app_running_state.store(0, .release);
    return 1;
}

pub export fn srsran_apps_zig_is_app_running() callconv(.c) i32 {
    return @intCast(app_running_state.load(.acquire));
}

pub export fn srsran_apps_zig_wait_for_app_stop(poll_ms: u32) callconv(.c) i32 {
    if (poll_ms == 0) return 0;
    while (app_running_state.load(.acquire) != 0) {
        _ = usleep(poll_ms * 1000);
    }
    return 1;
}

pub export fn srsran_apps_zig_split_command_list(
    input: ?[*]const u8,
    input_len: u32,
    delimiter: u8,
    out_offsets: ?[*]u32,
    out_lengths: ?[*]u32,
    max_tokens: u32,
    out_count: ?*u32,
) callconv(.c) i32 {
    const count_out = out_count orelse return 0;
    count_out.* = 0;
    if (input == null and input_len != 0) return 0;
    if (max_tokens != 0 and (out_offsets == null or out_lengths == null)) return 0;
    const src: []const u8 = if (input_len == 0) "" else (input orelse return 0)[0..input_len];
    var count: u32 = 0;
    var i: usize = 0;
    while (i < src.len) {
        while (i < src.len and src[i] == delimiter) i += 1;
        if (i >= src.len) break;
        const start = i;
        while (i < src.len and src[i] != delimiter) i += 1;
        const len = i - start;
        if (len != 0) {
            if (count >= max_tokens) return 0;
            out_offsets.?[count] = @intCast(start);
            out_lengths.?[count] = @intCast(len);
            count += 1;
        }
    }
    count_out.* = count;
    return 1;
}

// ---------------------------------------------------------------------------
// DU low and SDR Radio Unit configuration validation
// ---------------------------------------------------------------------------

pub const RuSdrCellParams = extern struct {
    common_scs: u32,
    prach_format: u32,
    channel_bw_mhz: u32,
    is_fdd: u32,
    cp_length_tc: i64,
};

pub const RuSdrValidateParams = extern struct {
    nof_cell_affinities: u32,
    nof_cells: u32,
    cells: ?[*]const RuSdrCellParams,
    srate_mhz: f64,
    transmission_mode: ?[*]const u8,
    transmission_mode_len: u32,
    device_driver: ?[*]const u8,
    device_driver_len: u32,
    lphy_dl_throttling: f32,
    power_ramping_time_us: f32,
    gain_backoff_db: f32,
    power_ceiling_dbfs: f32,
};

pub const RuSdrValidateResult = extern struct {
    code: u32,
    cell_index: u32,
    channel_bw_mhz: u32,
    amplitude_flags: u32,
    slot_duration_us: f32,
    nof_valid_rates: u32,
    valid_rates: [10]f64,
};

fn sampleRateHzFromMHz(mhz: f64) ?i64 {
    if (!std.math.isFinite(mhz)) return null;
    const hz = mhz * 1e6;
    if (!(hz >= -9223372036854775808.0) or !(hz < 9223372036854775808.0)) return null;
    return @intFromFloat(hz);
}

fn isSampleAccurate(time_tc: i64, sampling_rate_hz: i64) bool {
    const abs_time: i128 = if (time_tc < 0) -@as(i128, time_tc) else @as(i128, time_tc);
    const product: i128 = abs_time * @as(i128, sampling_rate_hz);
    const denominator: i128 = 15_000 * 2_048 * 64;
    return @mod(product, denominator) == 0;
}

fn sliceOrNull(ptr: ?[*]const u8, len: u32) ?[]const u8 {
    if (len == 0) return "";
    const p = ptr orelse return null;
    return p[0..len];
}

pub export fn srsran_apps_zig_validate_ru_sdr_config(
    params: ?*const RuSdrValidateParams,
    result: ?*RuSdrValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{
        .code = 0,
        .cell_index = 0,
        .channel_bw_mhz = 0,
        .amplitude_flags = 0,
        .slot_duration_us = 0.0,
        .nof_valid_rates = 0,
        .valid_rates = .{ 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0 },
    };
    const mode = sliceOrNull(p.transmission_mode, p.transmission_mode_len) orelse {
        out.code = 11;
        return 0;
    };
    const driver = sliceOrNull(p.device_driver, p.device_driver_len) orelse {
        out.code = 11;
        return 0;
    };
    if (p.nof_cells != 0 and p.cells == null) {
        out.code = 11;
        return 0;
    }
    const cells: []const RuSdrCellParams = if (p.nof_cells == 0) &.{} else p.cells.?[0..p.nof_cells];
    if (cells.len == 0) {
        out.code = 11;
        return 0;
    }
    out.channel_bw_mhz = cells[0].channel_bw_mhz;

    if (p.nof_cell_affinities != p.nof_cells) {
        out.code = 1;
        return 0;
    }

    const srate_hz = sampleRateHzFromMHz(p.srate_mhz) orelse {
        out.code = 11;
        return 0;
    };
    const reference_tc: i64 = 16 * 64;
    if (!isSampleAccurate(reference_tc, srate_hz)) {
        out.code = 2;
        return 0;
    }

    const discontinuous = !std.mem.eql(u8, mode, "continuous");
    for (cells, 0..) |cell, idx| {
        if (std.mem.eql(u8, mode, "same-port") and cell.is_fdd != 0) {
            out.cell_index = @intCast(idx);
            out.code = 3;
            return 0;
        }

        if (!isSampleAccurate(cell.cp_length_tc, srate_hz)) {
            const sampling_rates = [_]f64{
                7.68, 11.52, 15.36, 23.04, 30.76, 46.08, 61.44, 92.16, 122.88, 184.32,
            };
            var count: u32 = 0;
            for (sampling_rates) |sr| {
                const sr_hz = sampleRateHzFromMHz(sr) orelse continue;
                const bw_mhz: f64 = @floatFromInt(cell.channel_bw_mhz);
                if (sr > bw_mhz and isSampleAccurate(cell.cp_length_tc, sr_hz)) {
                    out.valid_rates[count] = sr;
                    count += 1;
                }
            }
            out.nof_valid_rates = count;
            out.cell_index = @intCast(idx);
            out.code = 4;
            return 0;
        }

        if (cell.common_scs >= 31) {
            out.cell_index = @intCast(idx);
            out.code = 11;
            return 0;
        }
        const slots_per_subframe: f32 = @floatFromInt(@as(u32, 1) << @intCast(cell.common_scs));
        const slot_duration_us: f32 = @as(f32, 1e3) / slots_per_subframe;
        out.slot_duration_us = slot_duration_us;
        if (discontinuous and p.power_ramping_time_us > 2.0 * slot_duration_us) {
            out.cell_index = @intCast(idx);
            out.code = 5;
            return 0;
        }
    }

    // interval<float>(0.0F, 1.0F) is [0, 1).
    if (!(p.lphy_dl_throttling >= 0.0 and p.lphy_dl_throttling < 1.0)) {
        out.code = 6;
        return 0;
    }

    if (discontinuous and std.mem.eql(u8, driver, "zmq")) {
        out.code = 7;
        return 0;
    }

    if (p.power_ramping_time_us < 0.0) {
        out.code = 8;
        return 0;
    }

    var amp_flags: u32 = 0;
    if (p.gain_backoff_db < 0.0) amp_flags |= 1;
    if (p.power_ceiling_dbfs > 0.0) amp_flags |= 2;
    if (amp_flags != 0) {
        out.amplitude_flags = amp_flags;
        out.code = 9;
        return 0;
    }

    if (p.srate_mhz < @as(f64, @floatFromInt(cells[0].channel_bw_mhz))) {
        out.code = 10;
        return 0;
    }
    return 1;
}

pub const DuLowValidateParams = extern struct {
    max_pucch_concurrency: u32,
    max_pusch_and_srs_concurrency: u32,
    max_pdsch_concurrency: u32,
    max_concurrency: u32,
    pdsch_processor_type: ?[*]const u8,
    pdsch_processor_type_len: u32,
    pusch_sinr_calc_method: ?[*]const u8,
    pusch_sinr_calc_method_len: u32,
    pusch_decoder_max_iterations: u32,
    phy_rx_symbols_filename_len: u32,
    has_phy_rx_symbols_port: u32,
    phy_rx_symbols_port: u32,
    nof_antennas_ul_first_cell: u32,
};

pub const DuLowValidateResult = extern struct {
    code: u32,
    flags: u32,
};

fn oneOf(value: []const u8, options: []const []const u8) bool {
    for (options) |option| {
        if (std.mem.eql(u8, value, option)) return true;
    }
    return false;
}

pub export fn srsran_apps_zig_validate_du_low_config(
    params: ?*const DuLowValidateParams,
    result: ?*DuLowValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .flags = 0 };

    if (p.phy_rx_symbols_filename_len != 0 and p.has_phy_rx_symbols_port != 0 and
        p.phy_rx_symbols_port >= p.nof_antennas_ul_first_cell)
    {
        out.code = 1;
        return 0;
    }

    const sinr = sliceOrNull(p.pusch_sinr_calc_method, p.pusch_sinr_calc_method_len) orelse {
        out.code = 11;
        return 0;
    };
    const pdsch_type = sliceOrNull(p.pdsch_processor_type, p.pdsch_processor_type_len) orelse {
        out.code = 11;
        return 0;
    };

    var phy_flags: u32 = 0;
    if (!oneOf(sinr, &.{ "channel_estimator", "post_equalization", "evm" })) phy_flags |= 1;
    if (p.pusch_decoder_max_iterations == 0) phy_flags |= 2;
    if (phy_flags != 0) {
        out.code = 2;
        out.flags = phy_flags;
        return 0;
    }

    var thread_flags: u32 = 0;
    if (p.max_pucch_concurrency > p.max_concurrency) thread_flags |= 1;
    if (p.max_pusch_and_srs_concurrency > p.max_concurrency) thread_flags |= 2;
    if (!oneOf(pdsch_type, &.{ "auto", "flexible", "generic" })) thread_flags |= 4;
    if (p.max_pdsch_concurrency > p.max_concurrency) thread_flags |= 8;
    if (thread_flags != 0) {
        out.code = 3;
        out.flags = thread_flags;
        return 0;
    }

    return 1;
}

// ---------------------------------------------------------------------------
// CU-UP and Split 6 configuration validation
// ---------------------------------------------------------------------------

pub const CuUpQosParams = extern struct {
    five_qi: u32,
    mode: ?[*]const u8,
    mode_len: u32,
};

pub const CuUpValidateParams = extern struct {
    qos: ?[*]const CuUpQosParams,
    nof_qos: u32,
    cu_up_trace_enabled: u32,
    tracing_enabled: u32,
    attach_detach_period_ms: i64,
    reestablish_period_ms: i64,
};

pub const CuUpValidateResult = extern struct {
    code: u32,
    qos_index: u32,
};

pub export fn srsran_apps_zig_validate_cu_up_config(
    params: ?*const CuUpValidateParams,
    result: ?*CuUpValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .qos_index = 0 };
    if (p.nof_qos != 0 and p.qos == null) {
        out.code = 11;
        return 0;
    }
    const qos: []const CuUpQosParams = if (p.nof_qos == 0) &.{} else p.qos.?[0..p.nof_qos];
    for (qos, 0..) |entry, idx| {
        const mode = sliceOrNull(entry.mode, entry.mode_len) orelse {
            out.code = 11;
            return 0;
        };
        if (!std.mem.eql(u8, mode, "am") and !std.mem.eql(u8, mode, "um-bidir")) {
            out.code = 1;
            out.qos_index = @intCast(idx);
            return 0;
        }
    }
    if (p.cu_up_trace_enabled != 0 and p.tracing_enabled == 0) {
        out.code = 2;
        return 0;
    }
    if (p.attach_detach_period_ms != 0 and p.reestablish_period_ms != 0) {
        out.code = 3;
        return 0;
    }
    return 1;
}

pub export fn srsran_apps_zig_validate_split6_o_du_low_config(
    is_ru_sdr: u32,
    is_zmq_driver: u32,
) callconv(.c) i32 {
    if (is_ru_sdr != 0 and is_zmq_driver != 0) return 0;
    return 1;
}

// ---------------------------------------------------------------------------
// CU-CP AMF and mobility configuration validation
// ---------------------------------------------------------------------------

pub const CuCpAmfItemParams = extern struct {
    ip_addr: ?[*]const u8,
    ip_addr_len: u32,
    tas_offset: u32,
    nof_tas: u32,
};

pub const CuCpAmfTaParams = extern struct {
    tac: u32,
    plmns_offset: u32,
    nof_plmns: u32,
};

pub const CuCpAmfPlmnParams = extern struct {
    plmn_id: ?[*]const u8,
    plmn_id_len: u32,
    nof_slices: u32,
};

pub const CuCpAmfValidateParams = extern struct {
    amfs: ?[*]const CuCpAmfItemParams,
    nof_amfs: u32,
    tas: ?[*]const CuCpAmfTaParams,
    nof_tas: u32,
    plmns: ?[*]const CuCpAmfPlmnParams,
    nof_plmns: u32,
};

pub const CuCpAmfValidateResult = extern struct {
    code: u32,
    amf_index: u32,
    ta_index: u32,
    plmn_index: u32,
};

fn checkBounds(offset: u32, count: u32, total: u32) bool {
    return @as(u64, offset) + @as(u64, count) <= @as(u64, total);
}

fn plmnEqual(a: CuCpAmfPlmnParams, b: CuCpAmfPlmnParams) bool {
    const a_slice = sliceOrNull(a.plmn_id, a.plmn_id_len) orelse return false;
    const b_slice = sliceOrNull(b.plmn_id, b.plmn_id_len) orelse return false;
    return std.mem.eql(u8, a_slice, b_slice);
}

pub export fn srsran_apps_zig_validate_cu_cp_amf_config(
    params: ?*const CuCpAmfValidateParams,
    result: ?*CuCpAmfValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .amf_index = 0, .ta_index = 0, .plmn_index = 0 };
    if (p.nof_amfs != 0 and p.amfs == null) {
        out.code = 255;
        return 0;
    }
    if (p.nof_tas != 0 and p.tas == null) {
        out.code = 255;
        return 0;
    }
    if (p.nof_plmns != 0 and p.plmns == null) {
        out.code = 255;
        return 0;
    }
    const amfs: []const CuCpAmfItemParams = if (p.nof_amfs == 0) &.{} else p.amfs.?[0..p.nof_amfs];
    const tas: []const CuCpAmfTaParams = if (p.nof_tas == 0) &.{} else p.tas.?[0..p.nof_tas];
    const plmns: []const CuCpAmfPlmnParams = if (p.nof_plmns == 0) &.{} else p.plmns.?[0..p.nof_plmns];

    for (amfs, 0..) |amf, amf_idx| {
        const ip = sliceOrNull(amf.ip_addr, amf.ip_addr_len) orelse {
            out.code = 255;
            return 0;
        };
        if (ip.len == 0) {
            out.code = 1;
            out.amf_index = @intCast(amf_idx);
            return 0;
        }
        if (!checkBounds(amf.tas_offset, amf.nof_tas, p.nof_tas)) {
            out.code = 255;
            return 0;
        }
        const amf_tas = tas[amf.tas_offset .. amf.tas_offset + amf.nof_tas];

        if (amf_tas.len > 1) {
            for (amf_tas, 0..) |outer_ta, outer_idx| {
                if (!checkBounds(outer_ta.plmns_offset, outer_ta.nof_plmns, p.nof_plmns)) {
                    out.code = 255;
                    return 0;
                }
                const outer_plmns = plmns[outer_ta.plmns_offset .. outer_ta.plmns_offset + outer_ta.nof_plmns];
                var inner_idx = outer_idx + 1;
                while (inner_idx < amf_tas.len) : (inner_idx += 1) {
                    const inner_ta = amf_tas[inner_idx];
                    if (!checkBounds(inner_ta.plmns_offset, inner_ta.nof_plmns, p.nof_plmns)) {
                        out.code = 255;
                        return 0;
                    }
                    if (outer_ta.tac == inner_ta.tac) {
                        const inner_plmns = plmns[inner_ta.plmns_offset .. inner_ta.plmns_offset + inner_ta.nof_plmns];
                        for (inner_plmns) |inner_plmn| {
                            for (outer_plmns) |outer_plmn| {
                                if (plmnEqual(outer_plmn, inner_plmn)) {
                                    out.code = 2;
                                    out.amf_index = @intCast(amf_idx);
                                    return 0;
                                }
                            }
                        }
                    }
                }
            }
        }

        for (amf_tas, 0..) |ta, ta_idx| {
            if (!checkBounds(ta.plmns_offset, ta.nof_plmns, p.nof_plmns)) {
                out.code = 255;
                return 0;
            }
            var plmn_idx: u32 = 0;
            while (plmn_idx < ta.nof_plmns) : (plmn_idx += 1) {
                const cur = plmns[ta.plmns_offset + plmn_idx];
                const cur_id = sliceOrNull(cur.plmn_id, cur.plmn_id_len) orelse {
                    out.code = 255;
                    return 0;
                };
                const cur_global_idx = ta.plmns_offset + plmn_idx;
                var prev_idx: u32 = 0;
                while (prev_idx < cur_global_idx) : (prev_idx += 1) {
                    const prev = plmns[prev_idx];
                    const prev_id = sliceOrNull(prev.plmn_id, prev.plmn_id_len) orelse {
                        out.code = 255;
                        return 0;
                    };
                    if (std.mem.eql(u8, cur_id, prev_id)) {
                        out.code = 3;
                        out.amf_index = @intCast(amf_idx);
                        out.ta_index = @intCast(ta_idx);
                        out.plmn_index = plmn_idx;
                        return 0;
                    }
                }
                if (cur.nof_slices == 0) {
                    out.code = 4;
                    out.amf_index = @intCast(amf_idx);
                    out.ta_index = @intCast(ta_idx);
                    out.plmn_index = plmn_idx;
                    return 0;
                }
            }
        }
    }
    return 1;
}

pub const CuCpReportParams = extern struct {
    report_cfg_id: u32,
    report_type: ?[*]const u8,
    report_type_len: u32,
    has_event_triggered: u32,
    event_triggered: ?[*]const u8,
    event_triggered_len: u32,
    has_meas_trigger_quantity: u32,
    has_threshold_db: u32,
    has_threshold_2_db: u32,
    has_offset_db: u32,
    has_hysteresis: u32,
    has_time_to_trigger: u32,
};

pub const CuCpCellParams = extern struct {
    nr_cell_id: u64,
    has_ssb_period: u32,
    ssb_period: u32,
    has_ssb_offset: u32,
    ssb_offset: u32,
    has_periodic_report_cfg_id: u32,
    periodic_report_cfg_id: u32,
    is_external: u32,
    optional_present_mask: u32,
    neighbors_offset: u32,
    nof_neighbors: u32,
};

pub const CuCpNeighborParams = extern struct {
    nr_cell_id: u64,
    report_ids_offset: u32,
    nof_report_ids: u32,
};

pub const CuCpMobilityValidateParams = extern struct {
    reports: ?[*]const CuCpReportParams,
    nof_reports: u32,
    cells: ?[*]const CuCpCellParams,
    nof_cells: u32,
    neighbors: ?[*]const CuCpNeighborParams,
    nof_neighbors: u32,
    neighbor_report_ids: ?[*]const u32,
    nof_neighbor_report_ids: u32,
};

pub const CuCpMobilityValidateResult = extern struct {
    code: u32,
    report_index: u32,
    cell_index: u32,
    neighbor_index: u32,
    report_cfg_id: u32,
};

fn findReportType(reports: []const CuCpReportParams, id: u32) ?[]const u8 {
    for (reports) |report| {
        if (report.report_cfg_id == id) {
            return sliceOrNull(report.report_type, report.report_type_len);
        }
    }
    return null;
}

pub export fn srsran_apps_zig_validate_cu_cp_mobility_config(
    params: ?*const CuCpMobilityValidateParams,
    result: ?*CuCpMobilityValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .report_index = 0, .cell_index = 0, .neighbor_index = 0, .report_cfg_id = 0 };
    if (p.nof_reports != 0 and p.reports == null) {
        out.code = 255;
        return 0;
    }
    if (p.nof_cells != 0 and p.cells == null) {
        out.code = 255;
        return 0;
    }
    if (p.nof_neighbors != 0 and p.neighbors == null) {
        out.code = 255;
        return 0;
    }
    if (p.nof_neighbor_report_ids != 0 and p.neighbor_report_ids == null) {
        out.code = 255;
        return 0;
    }
    const reports: []const CuCpReportParams = if (p.nof_reports == 0) &.{} else p.reports.?[0..p.nof_reports];
    const cells: []const CuCpCellParams = if (p.nof_cells == 0) &.{} else p.cells.?[0..p.nof_cells];
    const neighbors: []const CuCpNeighborParams = if (p.nof_neighbors == 0) &.{} else p.neighbors.?[0..p.nof_neighbors];
    const neighbor_report_ids: []const u32 = if (p.nof_neighbor_report_ids == 0) &.{} else p.neighbor_report_ids.?[0..p.nof_neighbor_report_ids];

    for (reports, 0..) |report, idx| {
        var prev_idx: usize = 0;
        while (prev_idx < idx) : (prev_idx += 1) {
            if (reports[prev_idx].report_cfg_id == report.report_cfg_id) {
                out.code = 1;
                out.report_index = @intCast(idx);
                return 0;
            }
        }
        const report_type = sliceOrNull(report.report_type, report.report_type_len) orelse {
            out.code = 255;
            return 0;
        };
        if (std.mem.eql(u8, report_type, "event_triggered")) {
            if (report.has_event_triggered == 0) {
                out.code = 2;
                out.report_index = @intCast(idx);
                return 0;
            }
            const event_type = sliceOrNull(report.event_triggered, report.event_triggered_len) orelse {
                out.code = 255;
                return 0;
            };
            if (std.mem.eql(u8, event_type, "a1") or std.mem.eql(u8, event_type, "a2") or
                std.mem.eql(u8, event_type, "a4"))
            {
                if (report.has_meas_trigger_quantity == 0 or report.has_threshold_db == 0 or
                    report.has_hysteresis == 0 or report.has_time_to_trigger == 0)
                {
                    out.code = 3;
                    out.report_index = @intCast(idx);
                    return 0;
                }
            }
            if (std.mem.eql(u8, event_type, "a3") or std.mem.eql(u8, event_type, "a6")) {
                if (report.has_meas_trigger_quantity == 0 or report.has_offset_db == 0 or
                    report.has_hysteresis == 0 or report.has_time_to_trigger == 0)
                {
                    out.code = 4;
                    out.report_index = @intCast(idx);
                    return 0;
                }
            }
            if (std.mem.eql(u8, event_type, "a5")) {
                if (report.has_meas_trigger_quantity == 0 or report.has_threshold_db == 0 or
                    report.has_threshold_2_db == 0 or report.has_hysteresis == 0 or
                    report.has_time_to_trigger == 0)
                {
                    out.code = 5;
                    out.report_index = @intCast(idx);
                    return 0;
                }
            }
        }
    }

    for (cells, 0..) |cell, cell_idx| {
        var prev_cell: usize = 0;
        while (prev_cell < cell_idx) : (prev_cell += 1) {
            if (cells[prev_cell].nr_cell_id == cell.nr_cell_id) {
                out.code = 6;
                out.cell_index = @intCast(cell_idx);
                return 0;
            }
        }
        if (cell.has_ssb_period != 0 and cell.has_ssb_offset != 0 and cell.ssb_offset >= cell.ssb_period) {
            out.code = 7;
            out.cell_index = @intCast(cell_idx);
            return 0;
        }
        if (cell.has_periodic_report_cfg_id != 0) {
            const report_type = findReportType(reports, cell.periodic_report_cfg_id) orelse {
                out.code = 8;
                out.cell_index = @intCast(cell_idx);
                out.report_cfg_id = cell.periodic_report_cfg_id;
                return 0;
            };
            if (!std.mem.eql(u8, report_type, "periodical")) {
                out.code = 9;
                out.cell_index = @intCast(cell_idx);
                out.report_cfg_id = cell.periodic_report_cfg_id;
                return 0;
            }
        }
        if (cell.is_external != 0) {
            if ((cell.optional_present_mask & 0xFF) != 0xFF) {
                out.code = 10;
                out.cell_index = @intCast(cell_idx);
                return 0;
            }
        } else {
            if ((cell.optional_present_mask & 0xFE) != 0) {
                out.code = 11;
                out.cell_index = @intCast(cell_idx);
                return 0;
            }
        }
        if (!checkBounds(cell.neighbors_offset, cell.nof_neighbors, p.nof_neighbors)) {
            out.code = 255;
            return 0;
        }
        const cell_neighbors = neighbors[cell.neighbors_offset .. cell.neighbors_offset + cell.nof_neighbors];
        for (cell_neighbors, 0..) |neighbor, neighbor_idx| {
            if (!checkBounds(neighbor.report_ids_offset, neighbor.nof_report_ids, p.nof_neighbor_report_ids)) {
                out.code = 255;
                return 0;
            }
            const report_ids = neighbor_report_ids[neighbor.report_ids_offset .. neighbor.report_ids_offset + neighbor.nof_report_ids];
            for (report_ids) |report_id| {
                const report_type = findReportType(reports, report_id) orelse {
                    out.code = 12;
                    out.cell_index = @intCast(cell_idx);
                    out.neighbor_index = @intCast(neighbor_idx);
                    out.report_cfg_id = report_id;
                    return 0;
                };
                if (std.mem.eql(u8, report_type, "periodical")) {
                    out.code = 13;
                    out.cell_index = @intCast(cell_idx);
                    out.neighbor_index = @intCast(neighbor_idx);
                    out.report_cfg_id = report_id;
                    return 0;
                }
            }
        }
    }

    for (cells, 0..) |cell, cell_idx| {
        const cell_neighbors = neighbors[cell.neighbors_offset .. cell.neighbors_offset + cell.nof_neighbors];
        for (cell_neighbors, 0..) |neighbor, neighbor_idx| {
            var found = false;
            for (cells) |candidate| {
                if (candidate.nr_cell_id == neighbor.nr_cell_id) {
                    found = true;
                    break;
                }
            }
            if (!found) {
                out.code = 14;
                out.cell_index = @intCast(cell_idx);
                out.neighbor_index = @intCast(neighbor_idx);
                return 0;
            }
        }
    }
    return 1;
}

// ---------------------------------------------------------------------------
// CU-CP QoS (PDCP / RLC) configuration validation
// ---------------------------------------------------------------------------

pub const CuCpPdcpParams = extern struct {
    tx_sn_field_length: u32,
    tx_status_report_required: u32,
    rx_sn_field_length: u32,
    rx_t_reordering: i32,
    rx_out_of_order_delivery: u32,
};

pub const CuCpRlcUmParams = extern struct {
    tx_sn_field_length: u32,
    tx_queue_size: u32,
    rx_sn_field_length: u32,
    rx_t_reassembly: i32,
};

pub const CuCpRlcAmParams = extern struct {
    tx_sn_field_length: u32,
    tx_t_poll_retx: i32,
    tx_max_retx_thresh: u32,
    tx_poll_pdu: i32,
    tx_poll_byte: i32,
    tx_queue_size: u32,
    rx_sn_field_length: u32,
    rx_t_reassembly: i32,
    rx_t_status_prohibit: i32,
    rx_max_sn_per_status: u32,
};

pub const CuCpQosParams = extern struct {
    five_qi: u32,
    pdcp: CuCpPdcpParams,
    rlc_mode: ?[*]const u8,
    rlc_mode_len: u32,
    rlc_um: CuCpRlcUmParams,
    rlc_am: CuCpRlcAmParams,
};

pub const CuCpQosValidateParams = extern struct {
    qos: ?[*]const CuCpQosParams,
    nof_qos: u32,
};

pub const CuCpQosValidateResult = extern struct {
    code: u32,
    qos_index: u32,
    infinity_warning: u32,
};

const pdcp_t_reordering_values = [_]i32{
    0,    1,    2,    4,    5,   8,   10,  15,  20,  30,  40,  50,   60,   80,   100,  120,
    140,  160,  180,  200,  220, 240, 260, 280, 300, 500, 750, 1000, 1250, 1500, 1750, 2000,
    2250, 2500, 2750, 3000, -1,
};

const rlc_t_reassembly_values = [_]i32{
    0,   5,   10,  15,  20,  25,  30,  35,  40,  45,  50, 55, 60, 65, 70, 75, 80, 85, 90, 95, 100,
    110, 120, 130, 140, 150, 160, 170, 180, 190, 200,
};

const rlc_max_retx_values = [_]u32{ 1, 2, 3, 4, 6, 8, 16, 32 };

const rlc_poll_pdu_values = [_]i32{
    4,    8,     16,    32,    64,    128,   256,   512,   1024,  2048,  4096,  6144,
    8192, 12288, 16384, 20480, 24576, 28672, 32768, 40960, 49152, 57344, 65536, -1,
};

const rlc_poll_kilo_bytes_values = [_]i32{
    1,     2,    5,     8,     10,    15,    25,    50,    75,    100,   125,   250,   375,   500,
    750,   1000, 1250,  1500,  2000,  3000,  4000,  4500,  5000,  5500,  6000,  6500,  7000,  7500,
    8000,  9000, 10000, 11000, 12000, 13000, 14000, 15000, 16000, 17000, 18000, 20000, 25000, 30000,
    40000, -1,
};

fn containsI32(value: i32, list: []const i32) bool {
    return std.mem.indexOfScalar(i32, list, value) != null;
}

fn containsU32(value: u32, list: []const u32) bool {
    return std.mem.indexOfScalar(u32, list, value) != null;
}

fn isValidPollRetransmit(value: i32) bool {
    if (value >= 5 and value <= 250 and @mod(value, 5) == 0) return true;
    return switch (value) {
        300, 350, 400, 450, 500, 800, 1000, 2000, 4000 => true,
        else => false,
    };
}

fn isValidStatusProhibit(value: i32) bool {
    if (value >= 0 and value <= 250 and @mod(value, 5) == 0) return true;
    return switch (value) {
        300, 350, 400, 450, 500, 800, 1000, 1200, 1600, 2000, 2400 => true,
        else => false,
    };
}

fn validatePdcp(pdcp: CuCpPdcpParams, out: *CuCpQosValidateResult) bool {
    if (pdcp.tx_sn_field_length != 12 and pdcp.tx_sn_field_length != 18) {
        out.code = 1;
        return false;
    }
    if (pdcp.tx_status_report_required != 0) {
        out.code = 2;
        return false;
    }
    if (pdcp.rx_sn_field_length != 12 and pdcp.rx_sn_field_length != 18) {
        out.code = 3;
        return false;
    }
    if (!containsI32(pdcp.rx_t_reordering, &pdcp_t_reordering_values)) {
        out.code = 4;
        return false;
    }
    if (pdcp.rx_t_reordering == -1) {
        out.infinity_warning = 1;
    }
    if (pdcp.rx_out_of_order_delivery != 0) {
        out.code = 5;
        return false;
    }
    return true;
}

fn validateRlcAm(am: CuCpRlcAmParams, out: *CuCpQosValidateResult) bool {
    if (am.tx_sn_field_length != 12 and am.tx_sn_field_length != 18) {
        out.code = 7;
        return false;
    }
    if (!isValidPollRetransmit(am.tx_t_poll_retx)) {
        out.code = 8;
        return false;
    }
    if (!containsU32(am.tx_max_retx_thresh, &rlc_max_retx_values)) {
        out.code = 9;
        return false;
    }
    if (!containsI32(am.tx_poll_pdu, &rlc_poll_pdu_values)) {
        out.code = 10;
        return false;
    }
    if (!containsI32(am.tx_poll_byte, &rlc_poll_kilo_bytes_values)) {
        out.code = 11;
        return false;
    }
    if (am.tx_queue_size == 0) {
        out.code = 12;
        return false;
    }
    if (am.rx_sn_field_length != 12 and am.rx_sn_field_length != 18) {
        out.code = 13;
        return false;
    }
    if (!containsI32(am.rx_t_reassembly, &rlc_t_reassembly_values)) {
        out.code = 14;
        return false;
    }
    if (!isValidStatusProhibit(am.rx_t_status_prohibit)) {
        out.code = 15;
        return false;
    }
    const window_size: u32 = @as(u32, 1) << @intCast(am.rx_sn_field_length - 1);
    if (am.rx_max_sn_per_status >= window_size) {
        out.code = 16;
        return false;
    }
    return true;
}

fn validateRlcUm(um: CuCpRlcUmParams, out: *CuCpQosValidateResult) bool {
    if (um.tx_sn_field_length != 6 and um.tx_sn_field_length != 12) {
        out.code = 17;
        return false;
    }
    if (um.tx_queue_size == 0) {
        out.code = 18;
        return false;
    }
    if (um.rx_sn_field_length != 6 and um.rx_sn_field_length != 12) {
        out.code = 19;
        return false;
    }
    if (!containsI32(um.rx_t_reassembly, &rlc_t_reassembly_values)) {
        out.code = 20;
        return false;
    }
    return true;
}

pub export fn srsran_apps_zig_validate_cu_cp_qos_config(
    params: ?*const CuCpQosValidateParams,
    result: ?*CuCpQosValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .qos_index = 0, .infinity_warning = 0 };
    if (p.nof_qos != 0 and p.qos == null) {
        out.code = 255;
        return 0;
    }
    const qos: []const CuCpQosParams = if (p.nof_qos == 0) &.{} else p.qos.?[0..p.nof_qos];
    for (qos, 0..) |entry, idx| {
        out.qos_index = @intCast(idx);
        out.infinity_warning = 0;
        if (!validatePdcp(entry.pdcp, out)) return 0;
        const mode = sliceOrNull(entry.rlc_mode, entry.rlc_mode_len) orelse {
            out.code = 255;
            return 0;
        };
        if (std.mem.eql(u8, mode, "am")) {
            if (!validateRlcAm(entry.rlc_am, out)) return 0;
        } else if (std.mem.eql(u8, mode, "um-bidir")) {
            if (!validateRlcUm(entry.rlc_um, out)) return 0;
        } else {
            out.code = 6;
            return 0;
        }
    }
    return 1;
}

// ---------------------------------------------------------------------------
// DU-high cell configuration validation
// ---------------------------------------------------------------------------

pub const DuHighPcapCellParams = extern struct {
    nof_antennas_dl: u32,
    nof_antennas_ul: u32,
};

pub export fn srsran_apps_zig_validate_du_high_pcap_configs(
    mac_enabled: u32,
    mac_type: ?[*]const u8,
    mac_type_len: u32,
    cells: ?[*]const DuHighPcapCellParams,
    nof_cells: u32,
) callconv(.c) i32 {
    if (mac_enabled == 0) return 0;
    const pcap_type = sliceOrNull(mac_type, mac_type_len) orelse return 3;
    if (nof_cells != 0 and cells == null) return 3;
    const cell_slice: []const DuHighPcapCellParams = if (nof_cells == 0) &.{} else cells.?[0..nof_cells];
    for (cell_slice) |cell| {
        if (cell.nof_antennas_dl >= 2 and !std.mem.eql(u8, pcap_type, "dlt")) return 1;
        if (cell.nof_antennas_ul >= 2 and !std.mem.eql(u8, pcap_type, "dlt")) return 2;
    }
    return 0;
}

fn validateRvSequence(seq: ?[*]const u32, len: u32) ?u32 {
    if (len != 0 and seq == null) return 255;
    if (len == 0) return 1;
    if (seq.?[0] != 0) return 2;
    return null;
}

pub const DuHighPdschValidateParams = extern struct {
    min_ue_mcs: u32,
    max_ue_mcs: u32,
    is_qam256: u32,
    rv_sequence: ?[*]const u32,
    rv_sequence_len: u32,
    start_rb: u32,
    end_rb: u32,
    min_rb_size: u32,
    max_rb_size: u32,
    cell_bw_crbs: u32,
    nof_antennas_dl: u32,
    has_max_rank: u32,
    max_rank: u32,
    nof_harqs: u32,
    is_ntn_band: u32,
    harq_mode_b: u32,
};

pub const DuHighPdschValidateResult = extern struct {
    code: u32,
};

pub export fn srsran_apps_zig_validate_du_high_pdsch_config(
    params: ?*const DuHighPdschValidateParams,
    result: ?*DuHighPdschValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0 };
    if (p.min_ue_mcs > p.max_ue_mcs) {
        out.code = 1;
        return 0;
    }
    const max_ue_mcs: u32 = if (p.is_qam256 != 0) 27 else 28;
    if (p.min_ue_mcs > max_ue_mcs) {
        out.code = 2;
        return 0;
    }
    if (validateRvSequence(p.rv_sequence, p.rv_sequence_len)) |rv_code| {
        out.code = switch (rv_code) {
            1 => 3,
            2 => 4,
            else => 255,
        };
        return 0;
    }
    if (p.end_rb <= p.start_rb) {
        out.code = 5;
        return 0;
    }
    if (p.max_rb_size < p.min_rb_size) {
        out.code = 6;
        return 0;
    }
    if (p.start_rb >= p.cell_bw_crbs) {
        out.code = 7;
        return 0;
    }
    if (p.has_max_rank != 0) {
        if (p.max_rank > p.nof_antennas_dl) {
            out.code = 8;
            return 0;
        }
        if (p.max_rank == 0) {
            out.code = 9;
            return 0;
        }
    }
    if (p.nof_harqs == 32 and p.is_ntn_band == 0) {
        out.code = 10;
        return 0;
    }
    if (p.harq_mode_b != 0 and p.is_ntn_band == 0) {
        out.code = 11;
        return 0;
    }
    return 1;
}

pub const DuHighPuschValidateParams = extern struct {
    min_ue_mcs: u32,
    max_ue_mcs: u32,
    is_qam256: u32,
    enable_transform_precoding: u32,
    rv_sequence: ?[*]const u32,
    rv_sequence_len: u32,
    min_rb_size: u32,
    max_rb_size: u32,
    start_rb: u32,
    end_rb: u32,
    cell_crbs: u32,
    min_k1: u32,
    min_k2: u32,
    nof_harqs: u32,
    is_ntn_band: u32,
    harq_mode_b: u32,
};

pub const DuHighPuschValidateResult = extern struct {
    code: u32,
    has_lower_bound: u32,
    lower_bound: u32,
    has_upper_bound: u32,
    upper_bound: u32,
};

const MAX_NOF_PRBS: u32 = 275;

fn isNofPrbsValid(nof_prb: u32) bool {
    if (nof_prb == 0 or nof_prb > MAX_NOF_PRBS) return false;
    var value = nof_prb;
    while (@mod(value, 2) == 0) value /= 2;
    while (@mod(value, 3) == 0) value /= 3;
    while (@mod(value, 5) == 0) value /= 5;
    return value == 1;
}

fn nofPrbsLowerBound(nof_prb: u32) ?u32 {
    if (nof_prb > MAX_NOF_PRBS) return null;
    var candidate = nof_prb;
    while (true) {
        if (isNofPrbsValid(candidate)) return candidate;
        if (candidate == 0) return null;
        candidate -= 1;
    }
}

fn nofPrbsUpperBound(nof_prb: u32) ?u32 {
    if (nof_prb > MAX_NOF_PRBS) return null;
    var candidate = nof_prb;
    while (candidate <= MAX_NOF_PRBS) : (candidate += 1) {
        if (isNofPrbsValid(candidate)) return candidate;
    }
    return null;
}

pub export fn srsran_apps_zig_validate_du_high_pusch_config(
    params: ?*const DuHighPuschValidateParams,
    result: ?*DuHighPuschValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .has_lower_bound = 0, .lower_bound = 0, .has_upper_bound = 0, .upper_bound = 0 };
    if (p.min_ue_mcs > p.max_ue_mcs) {
        out.code = 1;
        return 0;
    }
    const max_ue_mcs: u32 = if (p.is_qam256 != 0 or p.enable_transform_precoding != 0) 27 else 28;
    if (p.min_ue_mcs > max_ue_mcs) {
        out.code = 2;
        return 0;
    }
    if (validateRvSequence(p.rv_sequence, p.rv_sequence_len)) |rv_code| {
        out.code = switch (rv_code) {
            1 => 3,
            2 => 4,
            else => 255,
        };
        return 0;
    }
    if (p.max_rb_size < p.min_rb_size) {
        out.code = 5;
        return 0;
    }
    if (p.enable_transform_precoding != 0 and !isNofPrbsValid(p.min_rb_size)) {
        if (nofPrbsLowerBound(p.min_rb_size)) |v| {
            out.has_lower_bound = 1;
            out.lower_bound = v;
        }
        if (nofPrbsUpperBound(p.min_rb_size)) |v| {
            out.has_upper_bound = 1;
            out.upper_bound = v;
        }
        out.code = 6;
        return 0;
    }
    if (p.end_rb <= p.start_rb) {
        out.code = 7;
        return 0;
    }
    if (p.start_rb >= p.cell_crbs) {
        out.code = 8;
        return 0;
    }
    if (p.min_k1 < p.min_k2) {
        out.code = 9;
        return 0;
    }
    if (p.nof_harqs == 32 and p.is_ntn_band == 0) {
        out.code = 10;
        return 0;
    }
    if (p.harq_mode_b != 0 and p.is_ntn_band == 0) {
        out.code = 11;
        return 0;
    }
    return 1;
}

pub export fn srsran_apps_zig_validate_du_high_csi_config(
    csi_rs_period_msec: u32,
    cell_bw_crbs: u32,
) callconv(.c) i32 {
    if (csi_rs_period_msec == 10 and cell_bw_crbs > 52) return 0;
    return 1;
}

pub const DuHighSrsValidateParams = extern struct {
    has_srs_period: u32,
    srs_period_ms: f32,
    slots_per_subframe: u32,
    is_scs30khz: u32,
    nof_symbols: u32,
    max_nof_symbols_per_slot: u32,
    tx_comb: u32,
    nof_ul_ports: u32,
    cyclic_shift_reuse_factor: u32,
};

pub const DuHighSrsValidateResult = extern struct {
    code: u32,
};

pub export fn srsran_apps_zig_validate_du_high_srs_config(
    params: ?*const DuHighSrsValidateParams,
    result: ?*DuHighSrsValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0 };
    if (p.has_srs_period != 0) {
        const slots_f: f32 = @floatFromInt(p.slots_per_subframe);
        const raw: f32 = slots_f * p.srs_period_ms;
        if (!std.math.isFinite(raw) or raw < 0.0 or raw > 4294967295.0) {
            out.code = 1;
            return 0;
        }
        const sr_slots: u32 = @intFromFloat(raw);
        if (raw != @as(f32, @floatFromInt(sr_slots))) {
            out.code = 1;
            return 0;
        }
        if (p.is_scs30khz != 0 and p.srs_period_ms > 1280.0) {
            out.code = 2;
            return 0;
        }
    }
    if (p.nof_symbols > p.max_nof_symbols_per_slot) {
        out.code = 3;
        return 0;
    }
    if (p.tx_comb == 2) {
        if (p.nof_ul_ports == 2 and (p.cyclic_shift_reuse_factor == 3 or p.cyclic_shift_reuse_factor == 6)) {
            out.code = 4;
            return 0;
        }
        if (p.nof_ul_ports == 4 and (p.cyclic_shift_reuse_factor == 3 or p.cyclic_shift_reuse_factor == 4 or
            p.cyclic_shift_reuse_factor == 6))
        {
            out.code = 5;
            return 0;
        }
    } else {
        if (p.nof_ul_ports == 4 and (p.cyclic_shift_reuse_factor == 2 or p.cyclic_shift_reuse_factor == 4 or
            p.cyclic_shift_reuse_factor == 6))
        {
            out.code = 6;
            return 0;
        }
    }
    return 1;
}

pub const DuHighUlCommonValidateParams = extern struct {
    max_ul_grants_per_slot: u32,
    max_pucchs_per_slot: u32,
    min_pucch_pusch_prb_distance: u32,
    nof_crbs: u32,
};

pub const DuHighUlCommonValidateResult = extern struct {
    code: u32,
};

pub export fn srsran_apps_zig_validate_du_high_ul_common_config(
    params: ?*const DuHighUlCommonValidateParams,
    result: ?*DuHighUlCommonValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0 };
    if (p.max_ul_grants_per_slot <= p.max_pucchs_per_slot) {
        out.code = 1;
        return 0;
    }
    if (p.min_pucch_pusch_prb_distance >= p.nof_crbs / 2) {
        out.code = 2;
        return 0;
    }
    return 1;
}

// ---------------------------------------------------------------------------
// DU-high SRB and QoS RLC configuration validation
// ---------------------------------------------------------------------------

pub const DuHighRlcAmParams = extern struct {
    tx_sn_field_length: u32,
    tx_t_poll_retx: i32,
    tx_max_retx_thresh: u32,
    tx_poll_pdu: i32,
    tx_poll_byte: i32,
    tx_queue_size: u32,
    tx_queue_size_bytes: u32,
    rx_sn_field_length: u32,
    rx_t_reassembly: i32,
    rx_t_status_prohibit: i32,
    rx_max_sn_per_status: u32,
};

pub const DuHighRlcUmParams = extern struct {
    tx_sn_field_length: u32,
    tx_queue_size: u32,
    rx_sn_field_length: u32,
    rx_t_reassembly: i32,
};

pub const DuHighSrbParams = extern struct {
    srb_id: u32,
    rlc: DuHighRlcAmParams,
};

pub const DuHighSrbValidateParams = extern struct {
    srbs: ?[*]const DuHighSrbParams,
    nof_srbs: u32,
};

pub const DuHighSrbValidateResult = extern struct {
    code: u32,
    srb_index: u32,
    srb_id: u32,
};

fn validateDuHighRlcAm(am: DuHighRlcAmParams, check_queue_bytes: bool, code_out: *u32) bool {
    if (am.tx_sn_field_length != 12 and am.tx_sn_field_length != 18) {
        code_out.* = 2;
        return false;
    }
    if (!isValidPollRetransmit(am.tx_t_poll_retx)) {
        code_out.* = 3;
        return false;
    }
    if (!containsU32(am.tx_max_retx_thresh, &rlc_max_retx_values)) {
        code_out.* = 4;
        return false;
    }
    if (!containsI32(am.tx_poll_pdu, &rlc_poll_pdu_values)) {
        code_out.* = 5;
        return false;
    }
    if (!containsI32(am.tx_poll_byte, &rlc_poll_kilo_bytes_values)) {
        code_out.* = 6;
        return false;
    }
    if (am.tx_queue_size == 0) {
        code_out.* = 7;
        return false;
    }
    if (check_queue_bytes and am.tx_queue_size_bytes == 0) {
        code_out.* = 8;
        return false;
    }
    if (am.rx_sn_field_length != 12 and am.rx_sn_field_length != 18) {
        code_out.* = 9;
        return false;
    }
    if (!containsI32(am.rx_t_reassembly, &rlc_t_reassembly_values)) {
        code_out.* = 10;
        return false;
    }
    if (!isValidStatusProhibit(am.rx_t_status_prohibit)) {
        code_out.* = 11;
        return false;
    }
    const window_size: u32 = @as(u32, 1) << @intCast(am.rx_sn_field_length - 1);
    if (am.rx_max_sn_per_status >= window_size) {
        code_out.* = 12;
        return false;
    }
    return true;
}

fn validateDuHighRlcUm(um: DuHighRlcUmParams, code_out: *u32) bool {
    if (um.tx_sn_field_length != 6 and um.tx_sn_field_length != 12) {
        code_out.* = 13;
        return false;
    }
    if (um.tx_queue_size == 0) {
        code_out.* = 14;
        return false;
    }
    if (um.rx_sn_field_length != 6 and um.rx_sn_field_length != 12) {
        code_out.* = 15;
        return false;
    }
    if (!containsI32(um.rx_t_reassembly, &rlc_t_reassembly_values)) {
        code_out.* = 16;
        return false;
    }
    return true;
}

pub export fn srsran_apps_zig_validate_du_high_srb_config(
    params: ?*const DuHighSrbValidateParams,
    result: ?*DuHighSrbValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .srb_index = 0, .srb_id = 0 };
    if (p.nof_srbs != 0 and p.srbs == null) {
        out.code = 255;
        return 0;
    }
    const srbs: []const DuHighSrbParams = if (p.nof_srbs == 0) &.{} else p.srbs.?[0..p.nof_srbs];
    for (srbs, 0..) |srb, idx| {
        out.srb_index = @intCast(idx);
        out.srb_id = srb.srb_id;
        if (srb.srb_id != 1 and srb.srb_id != 2 and srb.srb_id != 3) {
            out.code = 1;
            return 0;
        }
        if (!validateDuHighRlcAm(srb.rlc, false, &out.code)) {
            return 0;
        }
    }
    return 1;
}

pub const DuHighQosParams = extern struct {
    five_qi: u32,
    rlc_mode: ?[*]const u8,
    rlc_mode_len: u32,
    rlc_um: DuHighRlcUmParams,
    rlc_am: DuHighRlcAmParams,
};

pub const DuHighQosValidateParams = extern struct {
    qos: ?[*]const DuHighQosParams,
    nof_qos: u32,
};

pub const DuHighQosValidateResult = extern struct {
    code: u32,
    qos_index: u32,
};

pub export fn srsran_apps_zig_validate_du_high_qos_config(
    params: ?*const DuHighQosValidateParams,
    result: ?*DuHighQosValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .qos_index = 0 };
    if (p.nof_qos != 0 and p.qos == null) {
        out.code = 255;
        return 0;
    }
    const qos: []const DuHighQosParams = if (p.nof_qos == 0) &.{} else p.qos.?[0..p.nof_qos];
    for (qos, 0..) |entry, idx| {
        out.qos_index = @intCast(idx);
        const mode = sliceOrNull(entry.rlc_mode, entry.rlc_mode_len) orelse {
            out.code = 255;
            return 0;
        };
        if (std.mem.eql(u8, mode, "am")) {
            if (!validateDuHighRlcAm(entry.rlc_am, true, &out.code)) return 0;
        } else if (std.mem.eql(u8, mode, "um-bidir")) {
            if (!validateDuHighRlcUm(entry.rlc_um, &out.code)) return 0;
        } else {
            out.code = 1;
            return 0;
        }
    }
    return 1;
}

// ---------------------------------------------------------------------------
// DU-high TDD, SIB, slicing and test-mode configuration validation
// ---------------------------------------------------------------------------

pub const DuHighTddPatternParams = extern struct {
    dl_ul_period_slots: u32,
    nof_dl_slots: u32,
    nof_dl_symbols: u32,
    nof_ul_slots: u32,
    nof_ul_symbols: u32,
};

pub const DuHighTddValidateParams = extern struct {
    common_scs: u32,
    pattern1: DuHighTddPatternParams,
    has_pattern2: u32,
    pattern2: DuHighTddPatternParams,
    has_dmrs_add_pos: u32,
    dmrs_add_pos: u32,
};

pub const DuHighTddValidateResult = extern struct {
    code: u32,
    pattern_index: u32,
    period_msec: u32,
    max_csi_rs_symbol: u32,
    dmrs_add_pos: u32,
};

const valid_tdd_periods = [_]f32{ 0.5, 0.625, 1.0, 1.25, 2.0, 2.5, 3.0, 4.0, 5.0, 10.0 };

fn validateTddPattern(
    pattern: DuHighTddPatternParams,
    scs: u32,
    slots_per_subframe: u32,
    has_dmrs_add_pos: bool,
    dmrs_add_pos: u32,
    pattern_index: u32,
    out: *DuHighTddValidateResult,
) bool {
    out.pattern_index = pattern_index;
    if (scs > 3) {
        out.code = 1;
        return false;
    }
    if (pattern.nof_ul_slots != 0) {
        if (pattern.nof_dl_slots + pattern.nof_ul_slots > pattern.dl_ul_period_slots -% 1) {
            out.code = 2;
            return false;
        }
    } else {
        if (pattern.nof_dl_slots < pattern.dl_ul_period_slots -% 1 or pattern.nof_dl_slots > pattern.dl_ul_period_slots) {
            out.code = 3;
            return false;
        }
    }
    if (pattern.nof_dl_symbols + pattern.nof_ul_symbols > 12) {
        out.code = 4;
        return false;
    }
    const period_msec: u32 = pattern.dl_ul_period_slots / slots_per_subframe;
    out.period_msec = period_msec;
    const period_f: f32 = @floatFromInt(period_msec);
    var period_valid = false;
    for (valid_tdd_periods) |valid_period| {
        if (@abs(period_f - valid_period) < 1e-3) {
            period_valid = true;
            break;
        }
    }
    if (!period_valid) {
        out.code = 5;
        return false;
    }
    if (has_dmrs_add_pos) {
        const max_csi_rs_symbol: u32 = if (dmrs_add_pos != 3) 8 else 10;
        out.max_csi_rs_symbol = max_csi_rs_symbol;
        out.dmrs_add_pos = dmrs_add_pos;
        if (pattern.nof_dl_slots < 2 and pattern.nof_dl_symbols <= max_csi_rs_symbol) {
            out.code = 6;
            return false;
        }
    }
    return true;
}

pub export fn srsran_apps_zig_validate_du_high_tdd_config(
    params: ?*const DuHighTddValidateParams,
    result: ?*DuHighTddValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .pattern_index = 0, .period_msec = 0, .max_csi_rs_symbol = 0, .dmrs_add_pos = 0 };
    if (p.common_scs > 3) {
        out.code = 1;
        out.pattern_index = 1;
        return 0;
    }
    const slots_per_subframe: u32 = @as(u32, 1) << @intCast(p.common_scs);
    if (!validateTddPattern(
        p.pattern1,
        p.common_scs,
        slots_per_subframe,
        p.has_dmrs_add_pos != 0,
        p.dmrs_add_pos,
        1,
        out,
    )) return 0;
    if (p.has_pattern2 != 0) {
        if (!validateTddPattern(p.pattern2, p.common_scs, slots_per_subframe, false, 0, 2, out)) return 0;
    }
    const total_period_slots: u32 = p.pattern1.dl_ul_period_slots +
        (if (p.has_pattern2 != 0) p.pattern2.dl_ul_period_slots else 0);
    const total_period_msec: u32 = total_period_slots / slots_per_subframe;
    out.period_msec = total_period_msec;
    if (total_period_msec == 0 or @mod(20, total_period_msec) != 0) {
        out.code = 7;
        out.pattern_index = 0;
        return 0;
    }
    return 1;
}

pub const DuHighSiMsgParams = extern struct {
    si_period_rf: u32,
    has_window_position: u32,
    window_position: u32,
    sib_mapping_offset: u32,
    nof_sib_mappings: u32,
};

pub const DuHighSibValidateParams = extern struct {
    slots_per_subframe: u32,
    si_window_len_slots: u32,
    has_ntn_cfg: u32,
    messages: ?[*]const DuHighSiMsgParams,
    nof_messages: u32,
    sib_mappings: ?[*]const u8,
    nof_sib_mappings: u32,
};

pub const DuHighSibValidateResult = extern struct {
    code: u32,
    msg_index: u32,
    sib_value: u32,
    prev_window: u32,
    cur_window: u32,
};

pub export fn srsran_apps_zig_validate_du_high_sib_config(
    params: ?*const DuHighSibValidateParams,
    result: ?*DuHighSibValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .msg_index = 0, .sib_value = 0, .prev_window = 0, .cur_window = 0 };
    if (p.nof_messages != 0 and p.messages == null) {
        out.code = 255;
        return 0;
    }
    if (p.nof_sib_mappings != 0 and p.sib_mappings == null) {
        out.code = 255;
        return 0;
    }
    const messages: []const DuHighSiMsgParams = if (p.nof_messages == 0) &.{} else p.messages.?[0..p.nof_messages];
    const sib_mappings: []const u8 = if (p.nof_sib_mappings == 0) &.{} else p.sib_mappings.?[0..p.nof_sib_mappings];

    for (messages, 0..) |msg, idx| {
        if (!checkBounds(msg.sib_mapping_offset, msg.nof_sib_mappings, p.nof_sib_mappings)) {
            out.code = 255;
            return 0;
        }
        _ = idx;
    }

    const all_si_msg_slots: u64 = @as(u64, p.nof_messages) * @as(u64, p.si_window_len_slots);
    for (messages, 0..) |msg, idx| {
        const si_period_slots: u64 = @as(u64, msg.si_period_rf) * @as(u64, p.slots_per_subframe) * 10;
        if (all_si_msg_slots > si_period_slots) {
            out.code = 1;
            out.msg_index = @intCast(idx);
            return 0;
        }
        const msg_sibs = sib_mappings[msg.sib_mapping_offset .. msg.sib_mapping_offset + msg.nof_sib_mappings];
        if (msg_sibs.len > 1) {
            for (msg_sibs) |sib| {
                if (sib == 19) {
                    out.code = 2;
                    out.msg_index = @intCast(idx);
                    return 0;
                }
            }
        }
    }

    for (messages, 0..) |msg, idx| {
        const msg_sibs = sib_mappings[msg.sib_mapping_offset .. msg.sib_mapping_offset + msg.nof_sib_mappings];
        for (msg_sibs) |sib| {
            if (sib < 15 and msg.has_window_position != 0) {
                out.code = 3;
                out.msg_index = @intCast(idx);
                out.sib_value = sib;
                return 0;
            }
            if (sib >= 15 and msg.has_window_position == 0) {
                out.code = 4;
                out.msg_index = @intCast(idx);
                out.sib_value = sib;
                return 0;
            }
        }
    }

    // Duplicate SIBs: report the smallest duplicated SIB value, matching sorted adjacent_find.
    var duplicate_sib: ?u32 = null;
    var i: usize = 0;
    while (i < sib_mappings.len) : (i += 1) {
        var j: usize = i + 1;
        while (j < sib_mappings.len) : (j += 1) {
            if (sib_mappings[i] == sib_mappings[j]) {
                const val: u32 = sib_mappings[i];
                if (duplicate_sib == null or val < duplicate_sib.?) duplicate_sib = val;
            }
        }
    }
    if (duplicate_sib) |dup| {
        out.code = 5;
        out.sib_value = dup;
        return 0;
    }

    var sib19_present = false;
    for (sib_mappings) |sib| {
        if (sib == 19) {
            sib19_present = true;
            break;
        }
    }
    if (p.has_ntn_cfg != 0 and !sib19_present) {
        out.code = 6;
        return 0;
    }

    var has_prev = false;
    var prev_window: u32 = 0;
    for (messages) |msg| {
        if (msg.has_window_position != 0) {
            const cur = msg.window_position;
            if (has_prev and prev_window > cur) {
                out.code = 7;
                out.prev_window = prev_window;
                out.cur_window = cur;
                return 0;
            }
            prev_window = cur;
            has_prev = true;
        }
    }
    return 1;
}

pub const DuHighSliceValidateParams = extern struct {
    sst: u32,
    sd: u32,
    min_prb_policy_ratio: u32,
    max_prb_policy_ratio: u32,
    ded_prb_policy_ratio: u32,
};

pub const DuHighSliceValidateResult = extern struct {
    code: u32,
};

pub export fn srsran_apps_zig_validate_du_high_slice_config(
    params: ?*const DuHighSliceValidateParams,
    result: ?*DuHighSliceValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0 };
    if (p.min_prb_policy_ratio > p.max_prb_policy_ratio) {
        out.code = 1;
        return 0;
    }
    if (p.ded_prb_policy_ratio > p.min_prb_policy_ratio) {
        out.code = 2;
        return 0;
    }
    return 1;
}

pub const DuHighTestModeValidateParams = extern struct {
    ri: u32,
    i_1_3: u32,
    i_2: u32,
    dci_format_0_1_and_1_1: u32,
    nof_antennas_dl: u32,
};

pub const DuHighTestModeValidateResult = extern struct {
    code: u32,
    warning_flags: u32,
};

pub export fn srsran_apps_zig_validate_du_high_test_mode_config(
    params: ?*const DuHighTestModeValidateParams,
    result: ?*DuHighTestModeValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .warning_flags = 0 };
    if (p.ri > 1 and p.dci_format_0_1_and_1_1 == 0) {
        out.code = 1;
        return 0;
    }
    if (p.ri > p.nof_antennas_dl) {
        out.code = 2;
        return 0;
    }
    if (p.ri != 2 and p.i_1_3 != 0) out.warning_flags |= 1;
    if (p.ri != 1 and p.i_2 > 1) out.warning_flags |= 2;
    return 1;
}

// ---------------------------------------------------------------------------
// DU-high PRACH and NTN configuration validation
// ---------------------------------------------------------------------------

pub const DuHighPrachValidateParams = extern struct {
    nof_ssb_per_ro: u32,
    nof_cb_preambles_per_ssb: u32,
    cfra_enabled: u32,
    total_nof_ra_preambles: u32,
    ports: ?[*]const u8,
    nof_ports: u32,
    nof_rx_antennas: u32,
};

pub const DuHighPrachValidateResult = extern struct {
    code: u32,
    port_id: u32,
};

fn ssbPerRachOccToFloat(nof_ssb_per_ro: u32) f32 {
    return switch (nof_ssb_per_ro) {
        0 => 0.125,
        1 => 0.25,
        2 => 0.5,
        3 => 1.0,
        4 => 2.0,
        5 => 4.0,
        6 => 8.0,
        7 => 16.0,
        else => 0.0,
    };
}

pub export fn srsran_apps_zig_validate_du_high_prach_config(
    params: ?*const DuHighPrachValidateParams,
    result: ?*DuHighPrachValidateResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .port_id = 0 };
    if (p.nof_ports != 0 and p.ports == null) {
        out.code = 255;
        return 0;
    }
    if (p.cfra_enabled != 0 and p.total_nof_ra_preambles == p.nof_cb_preambles_per_ssb) {
        out.code = 1;
        return 0;
    }
    var total_valid = true;
    const ssb_factor = ssbPerRachOccToFloat(p.nof_ssb_per_ro);
    if (p.nof_ssb_per_ro >= 3) {
        const factor_int: u32 = @intFromFloat(ssb_factor);
        if (@mod(p.total_nof_ra_preambles, factor_int) != 0) total_valid = false;
        if (p.nof_cb_preambles_per_ssb * factor_int > p.total_nof_ra_preambles) total_valid = false;
    } else {
        const product: f32 = @as(f32, @floatFromInt(p.total_nof_ra_preambles)) * ssb_factor;
        if (product < 0.0 or product > 255.0) {
            total_valid = false;
        } else {
            const truncated: u32 = @intFromFloat(product);
            if (product - @as(f32, @floatFromInt(truncated)) > 0.0) total_valid = false;
        }
        if (p.nof_cb_preambles_per_ssb > p.total_nof_ra_preambles) total_valid = false;
    }
    if (!total_valid) {
        out.code = 2;
        return 0;
    }
    if (p.nof_ports > p.nof_rx_antennas) {
        out.code = 3;
        return 0;
    }
    const ports: []const u8 = if (p.nof_ports == 0) &.{} else p.ports.?[0..p.nof_ports];
    var i: usize = 0;
    while (i < ports.len) : (i += 1) {
        var j: usize = i + 1;
        while (j < ports.len) : (j += 1) {
            if (ports[i] == ports[j]) {
                out.code = 4;
                return 0;
            }
        }
    }
    for (ports) |port_id| {
        if (port_id >= p.nof_rx_antennas) {
            out.code = 5;
            out.port_id = port_id;
            return 0;
        }
    }
    return 1;
}

pub export fn srsran_apps_zig_validate_du_high_ntn_config(
    is_ecef: u32,
    position_x: f64,
    position_y: f64,
    position_z: f64,
    velocity_vx: f64,
    velocity_vy: f64,
    velocity_vz: f64,
) callconv(.c) i32 {
    if (is_ecef == 0) return 1;
    if (position_x == 0.0 and position_y == 0.0 and position_z == 0.0 and
        velocity_vx == 0.0 and velocity_vy == 0.0 and velocity_vz == 0.0) return 0;
    return 1;
}

// ---------------------------------------------------------------------------
// DU-high cell aggregation validation
// ---------------------------------------------------------------------------

pub const DuHighCellCommonParams = extern struct {
    tac_ref: u32,
    tac: u32,
    has_sector_id: u32,
    sector_id: u32,
    gnb_id_id: u32,
    gnb_id_bit_length: u32,
    ra_resp_window: u32,
    common_scs: u32,
    is_unlicensed: u32,
};

pub const DuHighCellCommonResult = extern struct {
    code: u32,
    ra_resp_window_ms: u32,
    max_ra_resp_window_ms: u32,
};

pub export fn srsran_apps_zig_validate_du_high_cell_common(
    params: ?*const DuHighCellCommonParams,
    result: ?*DuHighCellCommonResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .ra_resp_window_ms = 0, .max_ra_resp_window_ms = 0 };
    if (p.tac != p.tac_ref) {
        out.code = 1;
        return 0;
    }
    if (p.has_sector_id != 0) {
        var sector_valid = false;
        if (p.gnb_id_bit_length >= 22 and p.gnb_id_bit_length <= 32) {
            const sector_bits: u32 = 36 - p.gnb_id_bit_length;
            const max_sector: u64 = @as(u64, 1) << @intCast(sector_bits);
            sector_valid = @as(u64, p.sector_id) < max_sector;
        }
        if (!sector_valid) {
            out.code = 2;
            return 0;
        }
    }
    if (p.common_scs >= 32) return 0;
    const ra_resp_window_ms: u32 = p.ra_resp_window >> @intCast(p.common_scs);
    const max_ra_resp_window: u32 = if (p.is_unlicensed != 0) 40 else 10;
    out.ra_resp_window_ms = ra_resp_window_ms;
    out.max_ra_resp_window_ms = max_ra_resp_window;
    if (ra_resp_window_ms > max_ra_resp_window) {
        out.code = 3;
        return 0;
    }
    return 1;
}

pub const DuHighCellPairParams = extern struct {
    dl_f_ref_arfcn: u32,
    pci: u32,
    has_sector_id: u32,
    sector_id: u32,
    plmn: ?[*]const u8,
    plmn_len: u32,
    has_prach_frequency_start: u32,
    prach_frequency_start: u32,
    prach_root_sequence_index: u32,
};

pub const DuHighCellPairResult = extern struct {
    warning_flags: u32,
    error_flags: u32,
};

pub export fn srsran_apps_zig_validate_du_high_cell_pair(
    first: ?*const DuHighCellPairParams,
    second: ?*const DuHighCellPairParams,
    result: ?*DuHighCellPairResult,
) callconv(.c) i32 {
    const a = first orelse return 0;
    const b = second orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .warning_flags = 0, .error_flags = 0 };
    if (a.dl_f_ref_arfcn != b.dl_f_ref_arfcn) {
        return 1;
    }
    if (a.pci == b.pci) {
        out.warning_flags |= 1;
    }
    if (a.has_sector_id != 0 and b.has_sector_id != 0 and a.sector_id == b.sector_id) {
        const a_plmn = sliceOrNull(a.plmn, a.plmn_len) orelse return 0;
        const b_plmn = sliceOrNull(b.plmn, b.plmn_len) orelse return 0;
        if (std.mem.eql(u8, a_plmn, b_plmn)) {
            out.error_flags |= 2;
        }
    }
    if (a.has_prach_frequency_start == b.has_prach_frequency_start and
        a.prach_frequency_start == b.prach_frequency_start and
        a.prach_root_sequence_index == b.prach_root_sequence_index)
    {
        out.warning_flags |= 4;
    }
    return 1;
}

// ---------------------------------------------------------------------------
// DU-high base-cell scalar, ARFCN/band and PDCCH dedicated validation
// ---------------------------------------------------------------------------

pub const DuHighBaseCellScalarParams = extern struct {
    pci: u32,
    nof_antennas_dl: u32,
    nof_antennas_ul: u32,
    common_scs: u32,
    channel_bw_mhz: u32,
};

pub const DuHighBaseCellScalarResult = extern struct {
    code: u32,
};

pub export fn srsran_apps_zig_validate_du_high_base_cell_scalars(
    params: ?*const DuHighBaseCellScalarParams,
    result: ?*DuHighBaseCellScalarResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0 };
    if (p.pci >= 1008) {
        out.code = 1;
        return 0;
    }
    if (p.nof_antennas_dl == 0) {
        out.code = 2;
        return 0;
    }
    if (p.nof_antennas_ul == 0) {
        out.code = 3;
        return 0;
    }
    if (p.common_scs == 0 and p.channel_bw_mhz > 50) {
        out.code = 4;
        return 0;
    }
    if (p.common_scs == 1 and p.channel_bw_mhz < 10) {
        out.code = 5;
        return 0;
    }
    if (p.common_scs == 1 and p.channel_bw_mhz > 100) {
        out.code = 6;
        return 0;
    }
    if (p.common_scs == 2 and p.channel_bw_mhz > 200) {
        out.code = 7;
        return 0;
    }
    if (p.common_scs == 3 and p.channel_bw_mhz > 400) {
        out.code = 8;
        return 0;
    }
    return 1;
}

pub const DuHighArfcnBandParams = extern struct {
    is_n46: u32,
    channel_bw_mhz: u32,
    common_scs: u32,
    freq_range: u32,
    min_bw_valid: u32,
    min_bw_mhz: u32,
    has_band: u32,
    band_invalid: u32,
    dl_valid: u32,
    ul_valid: u32,
};

pub const DuHighArfcnBandResult = extern struct {
    code: u32,
};

pub export fn srsran_apps_zig_validate_du_high_arfcn_band(
    params: ?*const DuHighArfcnBandParams,
    result: ?*DuHighArfcnBandResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0 };
    if (p.is_n46 != 0 and p.channel_bw_mhz < 20) {
        out.code = 1;
        return 0;
    }
    if (p.freq_range == 0 and p.common_scs > 2) {
        out.code = 2;
        return 0;
    }
    if (p.freq_range == 1 and p.common_scs < 2) {
        out.code = 3;
        return 0;
    }
    if (p.min_bw_valid == 0) {
        out.code = 4;
        return 0;
    }
    if (p.channel_bw_mhz < p.min_bw_mhz) {
        out.code = 5;
        return 0;
    }
    if (p.has_band != 0) {
        if (p.dl_valid == 0) {
            out.code = 6;
            return 0;
        }
        if (p.ul_valid == 0) {
            out.code = 7;
            return 0;
        }
    } else if (p.band_invalid != 0) {
        out.code = 8;
        return 0;
    }
    return 1;
}

pub const DuHighPdcchDedicatedParams = extern struct {
    nof_crbs: u32,
    has_coreset1_rb_start: u32,
    coreset1_rb_start: u32,
    has_coreset1_l_crb: u32,
    coreset1_l_crb: u32,
    is_ss2_common: u32,
    dci_format_0_1_and_1_1: u32,
};

pub const DuHighPdcchDedicatedResult = extern struct {
    code: u32,
    range_end: u32,
};

pub export fn srsran_apps_zig_validate_du_high_pdcch_dedicated(
    params: ?*const DuHighPdcchDedicatedParams,
    result: ?*DuHighPdcchDedicatedResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .range_end = 0 };
    if (p.has_coreset1_rb_start != 0 and p.coreset1_rb_start > p.nof_crbs) {
        out.code = 1;
        return 0;
    }
    if (p.has_coreset1_l_crb != 0 and p.coreset1_l_crb > p.nof_crbs) {
        out.code = 2;
        return 0;
    }
    if (p.has_coreset1_rb_start != 0 and p.has_coreset1_l_crb != 0) {
        const end: u64 = @as(u64, p.coreset1_rb_start) + @as(u64, p.coreset1_l_crb);
        out.range_end = @truncate(end);
        if (end > p.nof_crbs) {
            out.code = 3;
            return 0;
        }
    }
    if (p.is_ss2_common != 0 and p.dci_format_0_1_and_1_1 != 0) {
        out.code = 4;
        return 0;
    }
    return 1;
}

// ---------------------------------------------------------------------------
// DU-high PUCCH early and PDCCH CORESET#0 validation
// ---------------------------------------------------------------------------

pub const DuHighPucchEarlyParams = extern struct {
    csi_rs_enabled: u32,
    nof_cell_csi_resources: u32,
    slots_per_subframe: u32,
    sr_period_msec: f32,
    has_ntn_cfg: u32,
    ntn_is_ecef: u32,
    ntn_position_x: f64,
    ntn_position_y: f64,
    ntn_position_z: f64,
    ntn_velocity_vx: f64,
    ntn_velocity_vy: f64,
    ntn_velocity_vz: f64,
    scs: u32,
    res_set_size: u32,
    nof_cell_res_set_configs: u32,
    nof_cell_sr_resources: u32,
    has_pucch_resource_common: u32,
    pucch_resource_common: u32,
    f0f1_format: u32,
};

pub const DuHighPucchEarlyResult = extern struct {
    code: u32,
    sr_period_slots: u32,
};

const valid_sr_period_slots_mu0 = [_]u32{ 1, 2, 4, 5, 8, 10, 16, 20, 40, 80 };
const valid_sr_period_slots_mu1 = [_]u32{ 1, 2, 4, 8, 10, 16, 20, 40, 80, 160 };
const valid_sr_period_slots_mu2 = [_]u32{ 1, 2, 4, 8, 16, 20, 40, 80, 160, 320 };
const valid_sr_period_slots_mu3 = [_]u32{ 1, 2, 4, 8, 16, 40, 80, 160, 320, 640 };

pub export fn srsran_apps_zig_validate_du_high_pucch_early(
    params: ?*const DuHighPucchEarlyParams,
    result: ?*DuHighPucchEarlyResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0, .sr_period_slots = 0 };
    if (p.csi_rs_enabled == 0 and p.nof_cell_csi_resources > 0) {
        out.code = 1;
        return 0;
    }
    if (p.csi_rs_enabled != 0 and p.nof_cell_csi_resources == 0) {
        out.code = 2;
        return 0;
    }
    const raw: f32 = @as(f32, @floatFromInt(p.slots_per_subframe)) * p.sr_period_msec;
    if (!std.math.isFinite(raw) or raw < 0.0 or raw > 4294967295.0) {
        out.code = 3;
        return 0;
    }
    const sr_period_slots: u32 = @intFromFloat(raw);
    if (raw != @as(f32, @floatFromInt(sr_period_slots))) {
        out.code = 3;
        return 0;
    }
    out.sr_period_slots = sr_period_slots;
    if (p.has_ntn_cfg != 0) {
        if (p.ntn_is_ecef != 0 and
            p.ntn_position_x == 0.0 and p.ntn_position_y == 0.0 and p.ntn_position_z == 0.0 and
            p.ntn_velocity_vx == 0.0 and p.ntn_velocity_vy == 0.0 and p.ntn_velocity_vz == 0.0)
        {
            out.code = 4;
            return 0;
        }
    } else {
        const list: []const u32 = switch (p.scs) {
            0 => &valid_sr_period_slots_mu0,
            1 => &valid_sr_period_slots_mu1,
            2 => &valid_sr_period_slots_mu2,
            3 => &valid_sr_period_slots_mu3,
            else => {
                out.code = 255;
                return 0;
            },
        };
        if (std.mem.indexOfScalar(u32, list, sr_period_slots) == null) {
            out.code = 5;
            return 0;
        }
    }
    const total_resources: u64 = @as(u64, p.res_set_size) * 2 * @as(u64, p.nof_cell_res_set_configs) +
        @as(u64, p.nof_cell_sr_resources) + @as(u64, p.nof_cell_csi_resources);
    if (total_resources > 256) {
        out.code = 6;
        return 0;
    }
    if (p.has_pucch_resource_common != 0) {
        if (p.f0f1_format == 0 and p.pucch_resource_common > 2) {
            out.code = 7;
            return 0;
        }
        if (p.f0f1_format == 1 and p.pucch_resource_common <= 2) {
            out.code = 8;
            return 0;
        }
    }
    return 1;
}

pub const DuHighPdcchCoreset0Params = extern struct {
    has_freq_loc: u32,
    has_max_coreset0_duration: u32,
    max_coreset0_duration: u32,
    desc_not_reserved: u32,
    desc_nof_symb_coreset: u32,
};

pub const DuHighPdcchCoreset0Result = extern struct {
    code: u32,
};

pub export fn srsran_apps_zig_validate_du_high_pdcch_coreset0(
    params: ?*const DuHighPdcchCoreset0Params,
    result: ?*DuHighPdcchCoreset0Result,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0 };
    if (p.has_freq_loc == 0) {
        out.code = 1;
        return 0;
    }
    if (p.desc_not_reserved != 0 and p.desc_nof_symb_coreset == 3) {
        out.code = 2;
        return 0;
    }
    if (p.has_max_coreset0_duration != 0 and p.desc_not_reserved != 0 and
        p.desc_nof_symb_coreset > p.max_coreset0_duration)
    {
        out.code = 3;
        return 0;
    }
    return 1;
}

// ---------------------------------------------------------------------------
// DU-high PUCCH resource computation
// ---------------------------------------------------------------------------

pub const DuHighPucchResourceParams = extern struct {
    has_srs_period: u32,
    max_srs_symbols_per_slot: u32,
    f0f1_format: u32,
    f2f3f4_format: u32,
    res_set_size: u32,
    nof_cell_res_set_configs: u32,
    nof_cell_sr_resources: u32,
    nof_cell_csi_resources: u32,
    f0_intraslot_freq_hopping: u32,
    f1_enable_occ: u32,
    f1_nof_cyclic_shifts: u32,
    f1_intraslot_freq_hopping: u32,
    f2_max_rbs: u32,
    f2_max_payload: u32,
    f2_intraslot_freq_hopping: u32,
    f3_max_rbs: u32,
    f3_max_payload: u32,
    f3_intraslot_freq_hopping: u32,
    f4_max_payload: u32,
    f4_intraslot_freq_hopping: u32,
    nof_antennas_dl: u32,
    nof_crbs: u32,
    skip_prb_usage_check: u32,
};

pub const DuHighPucchResourceResult = extern struct {
    code: u32,
};

fn ceilF32ToU32(value: f32) u32 {
    return @intFromFloat(@ceil(value));
}

pub export fn srsran_apps_zig_validate_du_high_pucch_resources(
    params: ?*const DuHighPucchResourceParams,
    result: ?*DuHighPucchResourceResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{ .code = 0 };
    const max_srs_symbols: u32 = if (p.has_srs_period != 0) p.max_srs_symbols_per_slot else 0;
    if (max_srs_symbols > 14) {
        out.code = 255;
        return 0;
    }
    const max_nof_pucch_symbols: u32 = 14 - max_srs_symbols;
    const total_f0f1: u32 = p.res_set_size * p.nof_cell_res_set_configs + p.nof_cell_sr_resources;
    var nof_f0_f1_rbs: u32 = 0;
    if (p.f0f1_format == 0) {
        const nof_f0_per_block: u32 = max_nof_pucch_symbols / 2;
        if (nof_f0_per_block == 0) {
            out.code = 255;
            return 0;
        }
        nof_f0_f1_rbs = ceilF32ToU32(@as(f32, @floatFromInt(total_f0f1)) / @as(f32, @floatFromInt(nof_f0_per_block)));
        if (p.f0_intraslot_freq_hopping != 0) {
            nof_f0_f1_rbs = ceilF32ToU32(@as(f32, @floatFromInt(nof_f0_f1_rbs)) / 2.0) * 2;
        }
    } else {
        const nof_occ_codes: u32 = if (p.f1_enable_occ != 0) max_nof_pucch_symbols / 2 else 1;
        const nof_f1_per_block: u32 = nof_occ_codes * p.f1_nof_cyclic_shifts;
        if (nof_f1_per_block == 0) {
            out.code = 255;
            return 0;
        }
        nof_f0_f1_rbs = ceilF32ToU32(@as(f32, @floatFromInt(total_f0f1)) / @as(f32, @floatFromInt(nof_f1_per_block)));
        if (p.f1_intraslot_freq_hopping != 0) {
            nof_f0_f1_rbs = ceilF32ToU32(@as(f32, @floatFromInt(nof_f0_f1_rbs)) / 2.0) * 2;
        }
    }

    const nof_res_f2_f3_f4: u32 = p.res_set_size * p.nof_cell_res_set_configs + p.nof_cell_csi_resources;
    var nof_f2_f3_f4_rbs: u32 = 0;
    var max_payload: u32 = 0;
    switch (p.f2f3f4_format) {
        2 => {
            const nof_blocks: u32 = max_nof_pucch_symbols / 2;
            if (nof_blocks == 0) {
                out.code = 255;
                return 0;
            }
            nof_f2_f3_f4_rbs = ceilF32ToU32(@as(f32, @floatFromInt(nof_res_f2_f3_f4)) / @as(f32, @floatFromInt(nof_blocks))) *
                p.f2_max_rbs;
            if (p.f2_intraslot_freq_hopping != 0) {
                nof_f2_f3_f4_rbs = ceilF32ToU32(@as(f32, @floatFromInt(nof_f2_f3_f4_rbs)) / 2.0) * 2;
            }
            max_payload = p.f2_max_payload;
        },
        3 => {
            nof_f2_f3_f4_rbs = nof_res_f2_f3_f4 * p.f3_max_rbs;
            if (p.f3_intraslot_freq_hopping != 0) {
                nof_f2_f3_f4_rbs = ceilF32ToU32(@as(f32, @floatFromInt(nof_f2_f3_f4_rbs)) / 2.0) * 2;
            }
            max_payload = p.f3_max_payload;
        },
        4 => {
            nof_f2_f3_f4_rbs = nof_res_f2_f3_f4;
            if (p.f4_intraslot_freq_hopping != 0) {
                nof_f2_f3_f4_rbs = ceilF32ToU32(@as(f32, @floatFromInt(nof_f2_f3_f4_rbs)) / 2.0) * 2;
            }
            max_payload = p.f4_max_payload;
        },
        else => {
            out.code = 1;
            return 0;
        },
    }

    if (p.nof_antennas_dl == 1 and max_payload < 4) {
        out.code = 2;
        return 0;
    }
    if (p.nof_antennas_dl == 2 and max_payload < 7) {
        out.code = 3;
        return 0;
    }
    if (p.nof_antennas_dl == 4 and max_payload < 11) {
        out.code = 4;
        return 0;
    }
    if (p.skip_prb_usage_check == 0) {
        if (p.nof_crbs == 0) {
            out.code = 255;
            return 0;
        }
        const used: f32 = @as(f32, @floatFromInt(nof_f0_f1_rbs + nof_f2_f3_f4_rbs));
        const total: f32 = @as(f32, @floatFromInt(p.nof_crbs));
        if (used / total >= 0.5) {
            out.code = 5;
            return 0;
        }
    }
    return 1;
}

// ---------------------------------------------------------------------------
// DU-low configuration translation computations
// ---------------------------------------------------------------------------

pub const DuLowCellPipelineParams = extern struct {
    bw_rb: u32,
    nof_slots_per_subframe: u32,
    max_processing_delay_slots: u32,
    is_tdd: u32,
    has_tdd_pattern: u32,
    p1_period_slots: u32,
    p1_nof_ul_slots: u32,
    p1_nof_ul_symbols: u32,
    p2_present: u32,
    p2_period_slots: u32,
    p2_nof_ul_slots: u32,
    p2_nof_ul_symbols: u32,
    max_puschs_per_slot: u32,
    max_nre_per_rb: u32,
    bits_per_symbol: u32,
    ldpc_max_message_size: u32,
    nof_subframes_per_frame: u32,
    nof_sfns: u32,
};

pub const DuLowCellPipelineResult = extern struct {
    nof_slots_per_frame: u32,
    expire_pusch_harq_timeout_slots: u32,
    nof_ul_slots_in_harq_lifetime: u32,
    max_nof_pusch_cb_slot: u32,
    nof_buffers: u32,
    max_rx_nof_codeblocks: u32,
    dl_pipeline_depth: u32,
    ul_pipeline_depth: u32,
    nof_dl_rg: u32,
    nof_ul_rg: u32,
    nof_dl_processors: u32,
    nof_prach_buffer: u32,
};

fn ceilDivU64(numerator: u64, denominator: u64) u64 {
    if (denominator == 0) return 0;
    return (numerator + denominator - 1) / denominator;
}

pub export fn srsran_apps_zig_compute_du_low_cell_pipeline(
    params: ?*const DuLowCellPipelineParams,
    result: ?*DuLowCellPipelineResult,
) callconv(.c) i32 {
    const p = params orelse return 0;
    const out = result orelse return 0;
    out.* = .{
        .nof_slots_per_frame = 0,
        .expire_pusch_harq_timeout_slots = 0,
        .nof_ul_slots_in_harq_lifetime = 0,
        .max_nof_pusch_cb_slot = 0,
        .nof_buffers = 0,
        .max_rx_nof_codeblocks = 0,
        .dl_pipeline_depth = 0,
        .ul_pipeline_depth = 0,
        .nof_dl_rg = 0,
        .nof_ul_rg = 0,
        .nof_dl_processors = 0,
        .nof_prach_buffer = 0,
    };
    if (p.max_processing_delay_slots == 0 or p.ldpc_max_message_size == 0) return 0;

    const nof_slots_per_frame: u32 = p.nof_slots_per_subframe * p.nof_subframes_per_frame;
    const nof_slots_per_hyper_system_frame: u64 = @as(u64, nof_slots_per_frame) * p.nof_sfns;
    const expire_pusch_harq_timeout_slots: u32 = 100 * p.nof_slots_per_subframe + p.max_processing_delay_slots;
    var nof_ul_slots_in_harq_lifetime: u32 = expire_pusch_harq_timeout_slots;

    if (p.is_tdd != 0 and p.has_tdd_pattern != 0) {
        var period_slots: u64 = p.p1_period_slots;
        var nof_ul_slots: u64 = @as(u64, p.p1_nof_ul_slots) + (if (p.p1_nof_ul_symbols != 0) @as(u64, 1) else 0);
        if (p.p2_present != 0) {
            period_slots += p.p2_period_slots;
            nof_ul_slots += @as(u64, p.p2_nof_ul_slots) + (if (p.p2_nof_ul_symbols != 0) @as(u64, 1) else 0);
        }
        if (period_slots == 0) return 0;
        const lifetime: u64 = ceilDivU64(expire_pusch_harq_timeout_slots, period_slots) * nof_ul_slots;
        if (lifetime > std.math.maxInt(u32)) return 0;
        nof_ul_slots_in_harq_lifetime = @intCast(lifetime);
    }

    const pusch_re_bits: u64 = @as(u64, p.max_nre_per_rb) * p.bw_rb * p.bits_per_symbol;
    const max_cb_slot_64: u64 = ceilDivU64(pusch_re_bits, p.ldpc_max_message_size);
    if (max_cb_slot_64 > std.math.maxInt(u32)) return 0;
    const max_nof_pusch_cb_slot: u32 = @intCast(max_cb_slot_64);

    const nof_buffers_64: u64 = @as(u64, p.max_puschs_per_slot) * nof_ul_slots_in_harq_lifetime;
    const max_rx_cbs_64: u64 = @as(u64, nof_ul_slots_in_harq_lifetime) * max_nof_pusch_cb_slot;
    if (nof_buffers_64 > std.math.maxInt(u32) or max_rx_cbs_64 > std.math.maxInt(u32)) return 0;

    var dl_pipeline_depth: u32 = 4 * p.max_processing_delay_slots;
    while (nof_slots_per_hyper_system_frame % dl_pipeline_depth != 0) {
        dl_pipeline_depth += 1;
        if (dl_pipeline_depth == 0) return 0;
    }
    const ul_pipeline_depth: u32 = nof_slots_per_frame;

    out.* = .{
        .nof_slots_per_frame = nof_slots_per_frame,
        .expire_pusch_harq_timeout_slots = expire_pusch_harq_timeout_slots,
        .nof_ul_slots_in_harq_lifetime = nof_ul_slots_in_harq_lifetime,
        .max_nof_pusch_cb_slot = max_nof_pusch_cb_slot,
        .nof_buffers = @intCast(nof_buffers_64),
        .max_rx_nof_codeblocks = @intCast(max_rx_cbs_64),
        .dl_pipeline_depth = dl_pipeline_depth,
        .ul_pipeline_depth = ul_pipeline_depth,
        .nof_dl_rg = dl_pipeline_depth + 2,
        .nof_ul_rg = ul_pipeline_depth,
        .nof_dl_processors = dl_pipeline_depth,
        .nof_prach_buffer = p.nof_slots_per_subframe,
    };
    return 1;
}

pub const DuLowConcurrencyParams = extern struct {
    max_pdsch_concurrency: u32,
    max_pusch_and_srs_concurrency: u32,
    has_hal: u32,
    has_bbdev: u32,
    has_pdsch_enc: u32,
    pdsch_nof_hwacc: u32,
    has_pusch_dec: u32,
    pusch_nof_hwacc: u32,
};

pub const DuLowConcurrencyResult = extern struct {
    max_pdsch_concurrency: u32,
    max_pusch_and_srs_concurrency: u32,
    pdsch_overridden: u32,
    pusch_overridden: u32,
};

pub export fn srsran_apps_zig_select_du_low_concurrency(
    params: ?*const DuLowConcurrencyParams,
    result: ?*DuLowConcurrencyResult,
) callconv(.c) void {
    const p = params orelse return;
    const out = result orelse return;
    out.* = .{
        .max_pdsch_concurrency = p.max_pdsch_concurrency,
        .max_pusch_and_srs_concurrency = p.max_pusch_and_srs_concurrency,
        .pdsch_overridden = 0,
        .pusch_overridden = 0,
    };
    if (p.has_hal == 0 or p.has_bbdev == 0) return;
    if (p.has_pdsch_enc != 0 and out.max_pdsch_concurrency != p.pdsch_nof_hwacc) {
        out.max_pdsch_concurrency = p.pdsch_nof_hwacc;
        out.pdsch_overridden = 1;
    }
    if (p.has_pusch_dec != 0 and out.max_pusch_and_srs_concurrency != p.pusch_nof_hwacc) {
        out.max_pusch_and_srs_concurrency = p.pusch_nof_hwacc;
        out.pusch_overridden = 1;
    }
}

// ---------------------------------------------------------------------------
// CU-CP event-triggered report classification
// ---------------------------------------------------------------------------

pub const CuCpEventTriggerParams = extern struct {
    event_type: ?[*]const u8,
    event_type_len: u32,
    meas_trigger_quantity: ?[*]const u8,
    meas_trigger_quantity_len: u32,
    threshold_db: i32,
    threshold_2_db: i32,
    offset_db: i32,
};

pub const CuCpEventTriggerResult = extern struct {
    event_id: u32,
    threshold_quant: u32,
    threshold_value: i32,
    threshold_2_present: u32,
    threshold_2_quant: u32,
    threshold_2_value: i32,
    use_allowed_cell_list_present: u32,
};

fn ptrSlice(ptr: ?[*]const u8, len: u32) []const u8 {
    const p = ptr orelse return &.{};
    return p[0..len];
}

pub export fn srsran_apps_zig_build_cu_cp_event_trigger_report(
    params: ?*const CuCpEventTriggerParams,
    result: ?*CuCpEventTriggerResult,
) callconv(.c) void {
    const p = params orelse return;
    const out = result orelse return;
    out.* = .{
        .event_id = 0,
        .threshold_quant = 0,
        .threshold_value = 0,
        .threshold_2_present = 0,
        .threshold_2_quant = 0,
        .threshold_2_value = 0,
        .use_allowed_cell_list_present = 0,
    };

    const event_type = ptrSlice(p.event_type, p.event_type_len);
    var event_id: u32 = 0;
    if (std.mem.eql(u8, event_type, "a1")) {
        event_id = 0;
    } else if (std.mem.eql(u8, event_type, "a2")) {
        event_id = 1;
    } else if (std.mem.eql(u8, event_type, "a3")) {
        event_id = 2;
    } else if (std.mem.eql(u8, event_type, "a4")) {
        event_id = 3;
    } else if (std.mem.eql(u8, event_type, "a5")) {
        event_id = 4;
    } else if (std.mem.eql(u8, event_type, "a6")) {
        event_id = 5;
    }
    out.event_id = event_id;

    const quantity = ptrSlice(p.meas_trigger_quantity, p.meas_trigger_quantity_len);
    var quant_kind: u32 = 0;
    if (std.mem.eql(u8, quantity, "rsrp")) {
        quant_kind = 1;
    } else if (std.mem.eql(u8, quantity, "rsrq")) {
        quant_kind = 2;
    } else if (std.mem.eql(u8, quantity, "sinr")) {
        quant_kind = 3;
    }

    const is_threshold_event = event_id == 0 or event_id == 1 or event_id == 3 or event_id == 4;
    const is_offset_event = event_id == 2 or event_id == 5;
    if (quant_kind != 0) {
        out.threshold_quant = quant_kind;
        if (is_threshold_event) {
            out.threshold_value = p.threshold_db;
        } else if (is_offset_event) {
            out.threshold_value = p.offset_db;
        }
    }

    if (event_id == 4) {
        out.threshold_2_present = 1;
        if (quant_kind != 0) {
            out.threshold_2_quant = quant_kind;
            out.threshold_2_value = p.threshold_2_db;
        }
    }
    if (event_id >= 2 and event_id <= 5) {
        out.use_allowed_cell_list_present = 1;
    }
}

// ---------------------------------------------------------------------------
// CU-CP QoS -> PDCP/RLC translation
// ---------------------------------------------------------------------------

pub const CuCpQosItemParams = extern struct {
    rlc_mode: ?[*]const u8,
    rlc_mode_len: u32,
    pdcp_tx_sn_field_length: u32,
    pdcp_tx_discard_timer: i32,
    pdcp_tx_status_report_required: u32,
    pdcp_rx_sn_field_length: u32,
    pdcp_rx_t_reordering: i32,
    pdcp_rx_out_of_order_delivery: u32,
};

pub const CuCpQosItemResult = extern struct {
    code: u32,
    rlc_mode: u32,
    tx_sn_size: u32,
    tx_discard_timer: i32,
    tx_status_report_required: u32,
    rx_sn_size: u32,
    rx_t_reordering: i32,
    rx_out_of_order_delivery: u32,
};

pub export fn srsran_apps_zig_translate_cu_cp_qos_item(
    params: ?*const CuCpQosItemParams,
    result: ?*CuCpQosItemResult,
) callconv(.c) void {
    const p = params orelse return;
    const out = result orelse return;
    out.* = .{
        .code = 0,
        .rlc_mode = 0,
        .tx_sn_size = 0,
        .tx_discard_timer = 0,
        .tx_status_report_required = 0,
        .rx_sn_size = 0,
        .rx_t_reordering = 0,
        .rx_out_of_order_delivery = 0,
    };
    const mode = ptrSlice(p.rlc_mode, p.rlc_mode_len);
    if (std.mem.eql(u8, mode, "am")) {
        out.rlc_mode = 1;
    } else if (std.mem.eql(u8, mode, "um-bidir") or
        std.mem.eql(u8, mode, "um-unidir-ul") or
        std.mem.eql(u8, mode, "um-unidir-dl"))
    {
        out.rlc_mode = 0;
    } else {
        out.code = 1;
        return;
    }

    if (p.pdcp_tx_sn_field_length != 12 and p.pdcp_tx_sn_field_length != 18) {
        out.code = 2;
        return;
    }
    out.tx_sn_size = p.pdcp_tx_sn_field_length;

    const discard_valid = switch (p.pdcp_tx_discard_timer) {
        10, 20, 30, 40, 50, 60, 75, 100, 150, 200, 250, 300, 500, 750, 1500, -1 => true,
        else => false,
    };
    if (!discard_valid) {
        out.code = 3;
        return;
    }
    out.tx_discard_timer = p.pdcp_tx_discard_timer;
    out.tx_status_report_required = if (p.pdcp_tx_status_report_required != 0) 1 else 0;

    if (p.pdcp_rx_sn_field_length != 12 and p.pdcp_rx_sn_field_length != 18) {
        out.code = 4;
        return;
    }
    out.rx_sn_size = p.pdcp_rx_sn_field_length;
    out.rx_out_of_order_delivery = if (p.pdcp_rx_out_of_order_delivery != 0) 1 else 0;

    const treordering_valid = switch (p.pdcp_rx_t_reordering) {
        0, 1, 2, 4, 5, 8, 10, 15, 20, 30, 40, 50, 60, 80, 100, 120, 140, 160, 180, 200, 220, 240, 260, 280, 300, 500, 750, 1000, 1250, 1500, 1750, 2000, 2250, 2500, 2750, 3000, -1 => true,
        else => false,
    };
    if (!treordering_valid) {
        out.code = 5;
        return;
    }
    out.rx_t_reordering = p.pdcp_rx_t_reordering;
}

// ---------------------------------------------------------------------------
// DU-high RLC AM translation and NTN t-poll augmentation
// ---------------------------------------------------------------------------

pub const DuHighRlcAmTranslateParams = extern struct {
    tx_sn_field_length: u32,
    t_poll_retx: i32,
    max_retx_thresh: u32,
    poll_pdu: i32,
    poll_byte: i32,
    max_window: u32,
    queue_size: u32,
    queue_size_bytes: u32,
    rx_sn_field_length: u32,
    t_reassembly: i32,
    t_status_prohibit: i32,
    max_sn_per_status: u32,
};

pub const DuHighRlcAmTranslateResult = extern struct {
    code: u32,
    tx_sn_field_length: u32,
    t_poll_retx: i32,
    max_retx_thresh: u32,
    poll_pdu: i32,
    poll_byte: i32,
    max_window: u32,
    queue_size: u32,
    queue_size_bytes: u32,
    rx_sn_field_length: u32,
    t_reassembly: i32,
    t_status_prohibit: i32,
    has_max_sn_per_status: u32,
    max_sn_per_status: u32,
};

pub export fn srsran_apps_zig_translate_du_high_rlc_am_config(
    params: ?*const DuHighRlcAmTranslateParams,
    result: ?*DuHighRlcAmTranslateResult,
) callconv(.c) void {
    const p = params orelse return;
    const out = result orelse return;
    out.* = .{
        .code = 0,
        .tx_sn_field_length = 0,
        .t_poll_retx = 0,
        .max_retx_thresh = 0,
        .poll_pdu = 0,
        .poll_byte = 0,
        .max_window = 0,
        .queue_size = 0,
        .queue_size_bytes = 0,
        .rx_sn_field_length = 0,
        .t_reassembly = 0,
        .t_status_prohibit = 0,
        .has_max_sn_per_status = 0,
        .max_sn_per_status = 0,
    };
    if (p.tx_sn_field_length != 12 and p.tx_sn_field_length != 18) {
        out.code = 1;
        return;
    }
    out.tx_sn_field_length = p.tx_sn_field_length;
    out.t_poll_retx = p.t_poll_retx;
    out.max_retx_thresh = p.max_retx_thresh;
    out.poll_pdu = p.poll_pdu;
    out.poll_byte = p.poll_byte;
    out.max_window = p.max_window;
    out.queue_size = p.queue_size;
    out.queue_size_bytes = p.queue_size_bytes;

    if (p.rx_sn_field_length != 12 and p.rx_sn_field_length != 18) {
        out.code = 2;
        return;
    }
    out.rx_sn_field_length = p.rx_sn_field_length;
    out.t_reassembly = p.t_reassembly;
    out.t_status_prohibit = p.t_status_prohibit;
    if (p.max_sn_per_status != 0) {
        out.has_max_sn_per_status = 1;
        out.max_sn_per_status = p.max_sn_per_status;
    }
}

pub export fn srsran_apps_zig_ntn_rlc_t_poll_retx(
    cell_specific_koffset: u32,
    existing: i32,
) callconv(.c) i32 {
    var floor: i32 = 50;
    if (cell_specific_koffset > 1000) {
        floor = 4000;
    } else if (cell_specific_koffset > 800) {
        floor = 2000;
    } else if (cell_specific_koffset > 500) {
        floor = 2000;
    } else if (cell_specific_koffset > 300) {
        floor = 1000;
    } else if (cell_specific_koffset > 200) {
        floor = 800;
    } else if (cell_specific_koffset > 100) {
        floor = 400;
    } else if (cell_specific_koffset > 50) {
        floor = 200;
    } else if (cell_specific_koffset > 10) {
        floor = 100;
    }
    return if (existing > floor) existing else floor;
}

// ---------------------------------------------------------------------------
// DU-high QoS configuration translation
// ---------------------------------------------------------------------------

pub const DuHighQosTranslateParams = extern struct {
    rlc_mode: ?[*]const u8,
    rlc_mode_len: u32,
    um_tx_sn_field_length: u32,
    um_tx_queue_size: u32,
    um_tx_queue_size_bytes: u32,
    um_rx_sn_field_length: u32,
    um_rx_t_reassembly: i32,
    am_tx_queue_size_bytes: u32,
    enable_rlc_metrics: u32,
    du_report_period_ms: u32,
};

pub const DuHighQosTranslateResult = extern struct {
    code: u32,
    rlc_mode: u32,
    um_rx_sn_field_length: u32,
    um_rx_t_reassembly: i32,
    um_tx_sn_field_length: u32,
    um_tx_queue_size: u32,
    um_tx_queue_size_bytes: u32,
    metrics_period_ms: u32,
    f1u_rlc_queue_bytes_limit: u32,
};

pub export fn srsran_apps_zig_translate_du_high_qos_config(
    params: ?*const DuHighQosTranslateParams,
    result: ?*DuHighQosTranslateResult,
) callconv(.c) void {
    const p = params orelse return;
    const out = result orelse return;
    out.* = .{
        .code = 0,
        .rlc_mode = 0,
        .um_rx_sn_field_length = 0,
        .um_rx_t_reassembly = 0,
        .um_tx_sn_field_length = 0,
        .um_tx_queue_size = 0,
        .um_tx_queue_size_bytes = 0,
        .metrics_period_ms = 0,
        .f1u_rlc_queue_bytes_limit = 0,
    };
    const mode_str = ptrSlice(p.rlc_mode, p.rlc_mode_len);
    if (std.mem.eql(u8, mode_str, "tm")) {
        out.rlc_mode = 0;
    } else if (std.mem.eql(u8, mode_str, "um-bidir")) {
        out.rlc_mode = 1;
    } else if (std.mem.eql(u8, mode_str, "um-unidir-ul")) {
        out.rlc_mode = 2;
    } else if (std.mem.eql(u8, mode_str, "um-unidir-dl")) {
        out.rlc_mode = 3;
    } else if (std.mem.eql(u8, mode_str, "am")) {
        out.rlc_mode = 4;
    } else {
        out.code = 1;
        return;
    }

    if (out.rlc_mode == 1) {
        if (p.um_rx_sn_field_length != 6 and p.um_rx_sn_field_length != 12) {
            out.code = 2;
            return;
        }
        out.um_rx_sn_field_length = p.um_rx_sn_field_length;
        out.um_rx_t_reassembly = p.um_rx_t_reassembly;
        if (p.um_tx_sn_field_length != 6 and p.um_tx_sn_field_length != 12) {
            out.code = 3;
            return;
        }
        out.um_tx_sn_field_length = p.um_tx_sn_field_length;
        out.um_tx_queue_size = p.um_tx_queue_size;
        out.um_tx_queue_size_bytes = p.um_tx_queue_size_bytes;
    }

    out.metrics_period_ms = if (p.enable_rlc_metrics != 0) p.du_report_period_ms else 0;
    out.f1u_rlc_queue_bytes_limit = if (std.mem.eql(u8, mode_str, "am"))
        p.am_tx_queue_size_bytes
    else
        p.um_tx_queue_size_bytes;
}

// ---------------------------------------------------------------------------
// DU-high PCCH and slice RRM translation
// ---------------------------------------------------------------------------

pub const DuHighPcchParams = extern struct {
    default_paging_cycle: u32,
    nof_pf: u32,
    pf_offset: u32,
    nof_po_per_pf: u32,
};

pub const DuHighPcchResult = extern struct {
    code: u32,
    default_paging_cycle: u32,
    paging_frame_offset: u32,
    ns: u32,
};

pub export fn srsran_apps_zig_translate_du_high_pcch_config(
    params: ?*const DuHighPcchParams,
    result: ?*DuHighPcchResult,
) callconv(.c) void {
    const p = params orelse return;
    const out = result orelse return;
    out.* = .{
        .code = 0,
        .default_paging_cycle = 0,
        .paging_frame_offset = 0,
        .ns = 0,
    };

    if (p.default_paging_cycle == 32 or p.default_paging_cycle == 64 or
        p.default_paging_cycle == 128 or p.default_paging_cycle == 256)
    {
        out.default_paging_cycle = p.default_paging_cycle;
    } else {
        out.code = 1;
        return;
    }

    if (p.nof_pf != 0 and p.pf_offset > p.nof_pf - 1) {
        out.code = 2;
        return;
    }
    out.paging_frame_offset = p.pf_offset;

    if (p.nof_po_per_pf == 1 or p.nof_po_per_pf == 2 or p.nof_po_per_pf == 4) {
        out.ns = p.nof_po_per_pf;
    } else {
        out.code = 3;
        return;
    }
}

pub const SliceRrmRbsParams = extern struct {
    nof_cell_crbs: u32,
    min_prb_policy_ratio: u32,
    max_prb_policy_ratio: u32,
    ded_prb_policy_ratio: u32,
};

pub const SliceRrmRbsResult = extern struct {
    ded_rbs: u32,
    min_rbs: u32,
    max_rbs: u32,
};

pub export fn srsran_apps_zig_compute_slice_rrm_rbs(
    params: ?*const SliceRrmRbsParams,
    result: ?*SliceRrmRbsResult,
) callconv(.c) void {
    const p = params orelse return;
    const out = result orelse return;
    const crbs: u64 = p.nof_cell_crbs;
    out.* = .{
        .ded_rbs = @intCast((crbs * p.ded_prb_policy_ratio) / 100),
        .min_rbs = @intCast((crbs * p.min_prb_policy_ratio) / 100),
        .max_rbs = @intCast((crbs * p.max_prb_policy_ratio) / 100),
    };
}

// ---------------------------------------------------------------------------
// DU-high SRB configuration translation
// ---------------------------------------------------------------------------

pub const DuHighSrbTranslateParams = extern struct {
    has_custom: u32,
    has_ntn_koffset: u32,
    max_ntn_koffset: u32,
    tx_sn_field_length: u32,
    tx_t_poll_retx: i32,
    tx_max_retx_thresh: u32,
    tx_poll_pdu: i32,
    tx_poll_byte: i32,
    tx_max_window: u32,
    tx_queue_size: u32,
    tx_queue_size_bytes: u32,
    rx_sn_field_length: u32,
    rx_t_reassembly: i32,
    rx_t_status_prohibit: i32,
    rx_max_sn_per_status: u32,
};

pub const DuHighSrbTranslateResult = extern struct {
    code: u32,
    rlc_mode: u32,
    pdcp_sn_len: u32,
    tx_sn_field_length: u32,
    tx_t_poll_retx: i32,
    tx_max_retx_thresh: u32,
    tx_poll_pdu: i32,
    tx_poll_byte: i32,
    tx_max_window: u32,
    tx_queue_size: u32,
    tx_queue_size_bytes: u32,
    rx_sn_field_length: u32,
    rx_t_reassembly: i32,
    rx_t_status_prohibit: i32,
    has_max_sn_per_status: u32,
    max_sn_per_status: u32,
    metrics_period_ms: u32,
};

pub export fn srsran_apps_zig_translate_du_high_srb_config(
    params: ?*const DuHighSrbTranslateParams,
    result: ?*DuHighSrbTranslateResult,
) callconv(.c) void {
    const p = params orelse return;
    const out = result orelse return;
    out.* = .{
        .code = 0,
        .rlc_mode = 4,
        .pdcp_sn_len = 12,
        .tx_sn_field_length = 12,
        .tx_t_poll_retx = 45,
        .tx_max_retx_thresh = 8,
        .tx_poll_pdu = -1,
        .tx_poll_byte = -1,
        .tx_max_window = 0,
        .tx_queue_size = 32,
        .tx_queue_size_bytes = 64000,
        .rx_sn_field_length = 12,
        .rx_t_reassembly = 35,
        .rx_t_status_prohibit = 0,
        .has_max_sn_per_status = 0,
        .max_sn_per_status = 0,
        .metrics_period_ms = 0,
    };

    if (p.has_custom != 0) {
        if (p.tx_sn_field_length != 12 and p.tx_sn_field_length != 18) {
            out.code = 1;
            return;
        }
        out.tx_sn_field_length = p.tx_sn_field_length;
        out.tx_t_poll_retx = p.tx_t_poll_retx;
        out.tx_max_retx_thresh = p.tx_max_retx_thresh;
        out.tx_poll_pdu = p.tx_poll_pdu;
        out.tx_poll_byte = p.tx_poll_byte;
        out.tx_max_window = p.tx_max_window;
        out.tx_queue_size = p.tx_queue_size;
        out.tx_queue_size_bytes = p.tx_queue_size_bytes;

        if (p.rx_sn_field_length != 12 and p.rx_sn_field_length != 18) {
            out.code = 2;
            return;
        }
        out.rx_sn_field_length = p.rx_sn_field_length;
        out.rx_t_reassembly = p.rx_t_reassembly;
        out.rx_t_status_prohibit = p.rx_t_status_prohibit;
        if (p.rx_max_sn_per_status != 0) {
            out.has_max_sn_per_status = 1;
            out.max_sn_per_status = p.rx_max_sn_per_status;
        }
    }

    if (p.has_ntn_koffset != 0) {
        out.tx_t_poll_retx = srsran_apps_zig_ntn_rlc_t_poll_retx(p.max_ntn_koffset, out.tx_t_poll_retx);
    }
}

// ---------------------------------------------------------------------------
// P1 application configuration validation/translation batch
// ---------------------------------------------------------------------------
comptime {
    _ = @import("config_batch.zig");
}

const config_batch = @import("config_batch.zig");
pub const AppsStrSpan = config_batch.AppsStrSpan;
pub const srsran_apps_zig_ru_sdr_split_driver_args = config_batch.srsran_apps_zig_ru_sdr_split_driver_args;
pub const srsran_apps_zig_ru_sdr_extract_zmq_ports = config_batch.srsran_apps_zig_ru_sdr_extract_zmq_ports;
pub const srsran_apps_zig_ru_sdr_calibrate_center_freq = config_batch.srsran_apps_zig_ru_sdr_calibrate_center_freq;
pub const srsran_apps_zig_ru_sdr_lo_offset_normal = config_batch.srsran_apps_zig_ru_sdr_lo_offset_normal;
pub const RuSdrLowerPhyParams = config_batch.RuSdrLowerPhyParams;
pub const RuSdrLowerPhyResult = config_batch.RuSdrLowerPhyResult;
pub const srsran_apps_zig_ru_sdr_lower_phy_config = config_batch.srsran_apps_zig_ru_sdr_lower_phy_config;
pub const RuSdrRadioFreqParams = config_batch.RuSdrRadioFreqParams;
pub const RuSdrRadioFreqResult = config_batch.RuSdrRadioFreqResult;
pub const srsran_apps_zig_ru_sdr_radio_cell_freqs = config_batch.srsran_apps_zig_ru_sdr_radio_cell_freqs;
pub const srsran_apps_zig_ru_sdr_zmq_addr_index = config_batch.srsran_apps_zig_ru_sdr_zmq_addr_index;
pub const srsran_apps_zig_ru_sdr_worker_profile = config_batch.srsran_apps_zig_ru_sdr_worker_profile;
pub const srsran_apps_zig_cu_up_e1ap_metrics_period = config_batch.srsran_apps_zig_cu_up_e1ap_metrics_period;
pub const srsran_apps_zig_cu_up_pdcp_metrics_period = config_batch.srsran_apps_zig_cu_up_pdcp_metrics_period;
pub const srsran_apps_zig_cu_up_default_qos_list = config_batch.srsran_apps_zig_cu_up_default_qos_list;
pub const CuUpQosInput = config_batch.CuUpQosInput;
pub const CuUpQosOutput = config_batch.CuUpQosOutput;
pub const srsran_apps_zig_cu_up_translate_qos = config_batch.srsran_apps_zig_cu_up_translate_qos;
pub const srsran_apps_zig_cu_up_pcap_flags = config_batch.srsran_apps_zig_cu_up_pcap_flags;
pub const E2ConfigFlags = config_batch.E2ConfigFlags;
pub const srsran_apps_zig_e2_config_flags = config_batch.srsran_apps_zig_e2_config_flags;
pub const srsran_apps_zig_fapi_worker_config = config_batch.srsran_apps_zig_fapi_worker_config;
pub const RuDummyConfigParams = config_batch.RuDummyConfigParams;
pub const srsran_apps_zig_ru_dummy_config = config_batch.srsran_apps_zig_ru_dummy_config;
pub const srsran_apps_zig_dynamic_worker_blocking_mode = config_batch.srsran_apps_zig_dynamic_worker_blocking_mode;
pub const srsran_apps_zig_validate_compose3 = config_batch.srsran_apps_zig_validate_compose3;
pub const srsran_apps_zig_validate_compose1 = config_batch.srsran_apps_zig_validate_compose1;
pub const WorkerMainPoolConfig = config_batch.WorkerMainPoolConfig;
pub const srsran_apps_zig_translate_worker_main_pool_config = config_batch.srsran_apps_zig_translate_worker_main_pool_config;

// ---------------------------------------------------------------------------
// Signal handling
// ---------------------------------------------------------------------------

const SignalHandler = *const fn (c_int) callconv(.c) void;

const SIGINT: c_int = 2;
const SIGHUP: c_int = 1;
const SIGKILL: c_int = 9;
const SIGALRM: c_int = 14;
const SIGTERM: c_int = 15;
const TERMINATION_TIMEOUT_S: c_uint = 5;

extern "c" fn signal(sig: c_int, handler: ?*const fn (c_int) callconv(.c) void) ?*const fn (c_int) callconv(.c) void;
extern "c" fn alarm(seconds: c_uint) c_uint;
extern "c" fn raise(sig: c_int) c_int;
extern "c" fn write(fd: c_int, buf: [*]const u8, count: usize) isize;

var interrupt_handler = std.atomic.Value(usize).init(0);
var cleanup_handler = std.atomic.Value(usize).init(0);

fn signalHandler(sig: c_int) callconv(.c) void {
    if (sig == SIGALRM) {
        const msg = "Could not stop application after 5 seconds. Forcing exit.\n";
        _ = write(2, msg.ptr, msg.len);
        const cleanup_raw = cleanup_handler.swap(0, .monotonic);
        if (cleanup_raw != 0) {
            const handler: SignalHandler = @ptrFromInt(cleanup_raw);
            handler(sig);
        }
        _ = raise(SIGKILL);
        return;
    }
    const handler_raw = interrupt_handler.swap(0, .monotonic);
    if (handler_raw != 0) {
        const handler: SignalHandler = @ptrFromInt(handler_raw);
        handler(sig);
        _ = alarm(TERMINATION_TIMEOUT_S);
    }
}

pub export fn srsran_apps_zig_register_interrupt_signal_handler(
    handler: ?*const fn (c_int) callconv(.c) void,
) callconv(.c) i32 {
    const value: usize = if (handler) |h| @intFromPtr(h) else 0;
    interrupt_handler.store(value, .monotonic);
    _ = signal(SIGINT, &signalHandler);
    _ = signal(SIGTERM, &signalHandler);
    _ = signal(SIGHUP, &signalHandler);
    _ = signal(SIGALRM, &signalHandler);
    return 1;
}

pub export fn srsran_apps_zig_register_cleanup_signal_handler(
    handler: ?*const fn (c_int) callconv(.c) void,
) callconv(.c) i32 {
    const value: usize = if (handler) |h| @intFromPtr(h) else 0;
    cleanup_handler.store(value, .monotonic);
    return 1;
}
pub const srsran_apps_zig_p5_factory_enabled = @import("p5a.zig").srsran_apps_zig_p5_factory_enabled;
pub const srsran_apps_zig_p5_anchor = @import("p5a.zig").srsran_apps_zig_p5_anchor;
pub const srsran_apps_zig_p5_ptr_valid = @import("p5a.zig").srsran_apps_zig_p5_ptr_valid;
pub const srsran_apps_zig_p5_bool_identity = @import("p5a.zig").srsran_apps_zig_p5_bool_identity;
pub const srsran_apps_zig_p5_nonzero_u32 = @import("p5a.zig").srsran_apps_zig_p5_nonzero_u32;
pub const srsran_apps_zig_p5_index_exceeds = @import("p5a.zig").srsran_apps_zig_p5_index_exceeds;
pub const srsran_apps_zig_p5_eq_u32 = @import("p5a.zig").srsran_apps_zig_p5_eq_u32;
pub const srsran_apps_zig_p5_clamp_u32 = @import("p5a.zig").srsran_apps_zig_p5_clamp_u32;

comptime {
    _ = @import("p5a.zig");
}
pub const srsran_apps_zig_p5b_factory_enabled = @import("p5b.zig").srsran_apps_zig_p5b_factory_enabled;
pub const srsran_apps_zig_p5b_anchor = @import("p5b.zig").srsran_apps_zig_p5b_anchor;
pub const srsran_apps_zig_p5b_ptr_valid = @import("p5b.zig").srsran_apps_zig_p5b_ptr_valid;
pub const srsran_apps_zig_p5b_bool_identity = @import("p5b.zig").srsran_apps_zig_p5b_bool_identity;
pub const srsran_apps_zig_p5b_nonzero_u32 = @import("p5b.zig").srsran_apps_zig_p5b_nonzero_u32;

comptime {
    _ = @import("p5b.zig");
}
