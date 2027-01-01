// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M13 P20 DU-high CBS encoder helpers.

pub export fn srsran_ran_zig_ra_cfra_nof_preambles(
    total_nof_ra_preambles: u32,
    nof_cb_preambles_per_ssb: u32,
) callconv(.c) u32 {
    if (total_nof_ra_preambles <= nof_cb_preambles_per_ssb) return 0;
    return total_nof_ra_preambles - nof_cb_preambles_per_ssb;
}

pub export fn srsran_ran_zig_du_clock_rollover_delta(diff: i32, max_slot_diff: i32) callconv(.c) i32 {
    if (diff < -max_slot_diff) return 1;
    if (diff > max_slot_diff) return -1;
    return 0;
}

pub export fn srsran_ran_zig_du_clock_skipped_subframes(diff_slots: i32, slots_per_subframe: u32) callconv(.c) i32 {
    if (slots_per_subframe == 0) return 0;
    return @divTrunc(diff_slots, @as(i32, @intCast(slots_per_subframe)));
}

pub export fn srsran_ran_zig_mac_test_mode_cell_index(
    rnti: u32,
    rnti_start: u32,
    nof_ues: u32,
) callconv(.c) i32 {
    if (nof_ues == 0 or rnti < rnti_start) return -1;
    return @intCast((rnti - rnti_start) / nof_ues);
}

pub export fn srsran_ran_zig_mac_metrics_report_offset(last_sl_count: u64, period_slots: u32) callconv(.c) u32 {
    if (period_slots == 0) return 0;
    const period: u64 = period_slots;
    const slot_mod: u64 = last_sl_count % period;
    return @intCast(period - slot_mod);
}

pub export fn srsran_ran_zig_ru_ofh_half_slot_symbol(nof_symbols_per_slot: u32) callconv(.c) u32 {
    if (nof_symbols_per_slot < 2) return 0;
    return nof_symbols_per_slot / 2 - 1;
}

pub export fn srsran_ran_zig_ru_ofh_full_slot_symbol(nof_symbols_per_slot: u32) callconv(.c) u32 {
    if (nof_symbols_per_slot == 0) return 0;
    return nof_symbols_per_slot - 1;
}

pub export fn srsran_ran_zig_ru_ofh_slot_offset_ns(
    nof_slot_offset_du_ru: u32,
    nof_slots_per_subframe: u32,
) callconv(.c) u64 {
    if (nof_slots_per_subframe == 0) return 0;
    return (@as(u64, nof_slot_offset_du_ru) * 1000000) / @as(u64, nof_slots_per_subframe);
}

pub export fn srsran_ran_zig_ru_ofh_symbol_boundary_kind(
    symbol_index: u32,
    half_slot_symbol: u32,
    full_slot_symbol: u32,
) callconv(.c) u32 {
    var kind: u32 = 0;
    if (symbol_index == half_slot_symbol) kind |= 1;
    if (symbol_index == full_slot_symbol) kind |= 2;
    if (symbol_index == 0) kind |= 4;
    return kind;
}

const Gsm7Char = struct { code: u8, ext: bool };

fn gsm7Lookup(ascii: u8) ?Gsm7Char {
    return switch (ascii) {
        '@' => .{ .code = 0x00, .ext = false },
        '$' => .{ .code = 0x02, .ext = false },
        '\n' => .{ .code = 0x0a, .ext = false },
        '_' => .{ .code = 0x11, .ext = false },
        ' '...'#' => .{ .code = ascii, .ext = false },
        '%' => .{ .code = 0x25, .ext = false },
        '&' => .{ .code = 0x26, .ext = false },
        '\'' => .{ .code = 0x27, .ext = false },
        '('...'?' => .{ .code = ascii, .ext = false },
        'A'...'Z' => .{ .code = ascii, .ext = false },
        'a'...'z' => .{ .code = ascii, .ext = false },
        '^' => .{ .code = 0x14, .ext = true },
        '{' => .{ .code = 0x28, .ext = true },
        '}' => .{ .code = 0x29, .ext = true },
        '\\' => .{ .code = 0x2f, .ext = true },
        '[' => .{ .code = 0x3c, .ext = true },
        '~' => .{ .code = 0x3d, .ext = true },
        ']' => .{ .code = 0x3e, .ext = true },
        '|' => .{ .code = 0x40, .ext = true },
        else => null,
    };
}

pub export fn srsran_ran_zig_cbs_select_encoding(data_coding_scheme: u32) callconv(.c) i32 {
    const group: u32 = (data_coding_scheme >> 4) & 0xf;
    const bits: u32 = data_coding_scheme & 0xf;
    switch (group) {
        0x0 => return 0,
        0x4, 0x5 => {
            const coding_bits = (bits >> 2) & 0x3;
            if (coding_bits == 0) return 0;
            if (coding_bits == 2) return 1;
            return 2;
        },
        0xf => {
            if (((bits >> 2) & 1) == 0) return 0;
            return 2;
        },
        else => return 2,
    }
}

pub export fn srsran_ran_zig_cbs_nof_gsm7_chars(data: ?[*]const u8, data_len: u32) callconv(.c) i32 {
    if (data == null and data_len != 0) return -1;
    const p = data orelse return 0;
    var count: u32 = 0;
    var i: u32 = 0;
    while (i < data_len) : (i += 1) {
        if (gsm7Lookup(p[i])) |c| {
            count += if (c.ext) 2 else 1;
        } else {
            count += 1;
        }
    }
    return @intCast(count);
}

pub export fn srsran_ran_zig_cbs_gsm7_encode(
    out: ?[*]u8,
    out_len: u32,
    data: ?[*]const u8,
    data_len: u32,
) callconv(.c) i32 {
    if (out == null or (data == null and data_len != 0)) return -1;
    const dst = out.?;
    const src = data orelse return 0;
    var bit_count: u32 = 0;
    var bit_queue: u32 = 0;
    var out_pos: u32 = 0;
    var i: u32 = 0;
    while (i < data_len) : (i += 1) {
        const c = gsm7Lookup(src[i]) orelse return -1;
        if (c.ext) {
            bit_queue |= @as(u32, 0x1b) << @intCast(bit_count);
            bit_count += 7;
        }
        bit_queue |= @as(u32, c.code & 0x7f) << @intCast(bit_count);
        bit_count += 7;
        while (bit_count >= 8) {
            if (out_pos >= out_len) return -2;
            dst[out_pos] = @truncate(bit_queue);
            out_pos += 1;
            bit_count -= 8;
            bit_queue >>= 8;
        }
    }
    if (bit_count == 1) {
        bit_queue |= @as(u32, 0x0d) << 1;
    }
    if (bit_count > 0) {
        if (out_pos >= out_len) return -2;
        dst[out_pos] = @truncate(bit_queue);
        out_pos += 1;
    }
    return @intCast(out_pos);
}

pub export fn srsran_ran_zig_cbs_ucs2_encode(
    out: ?[*]u8,
    out_len: u32,
    data: ?[*]const u8,
    data_len: u32,
) callconv(.c) i32 {
    if (out == null or (data == null and data_len != 0)) return -1;
    const dst = out.?;
    const src = data orelse return 0;
    var i: u32 = 0;
    var out_pos: u32 = 0;
    while (i < data_len) {
        const lead = src[i];
        var symbol: u32 = 0;
        var nof_bytes: u32 = 0;
        if (lead <= 0x7f) {
            symbol = lead;
            nof_bytes = 1;
        } else if ((lead & 0xe0) == 0xc0) {
            symbol = lead & 0x1f;
            nof_bytes = 2;
        } else if ((lead & 0xf0) == 0xe0) {
            symbol = lead & 0x0f;
            nof_bytes = 3;
        } else {
            return -1;
        }
        if (data_len - i < nof_bytes) return -1;
        var j: u32 = 1;
        while (j < nof_bytes) : (j += 1) {
            symbol = (symbol << 6) | (@as(u32, src[i + j]) & 0x3f);
        }
        if (symbol > 0xffff) return -1;
        if (out_len - out_pos < 2) return -2;
        dst[out_pos] = @intCast((symbol >> 8) & 0xff);
        dst[out_pos + 1] = @intCast(symbol & 0xff);
        out_pos += 2;
        i += nof_bytes;
    }
    return @intCast(out_pos);
}
