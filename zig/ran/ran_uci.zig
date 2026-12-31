// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub const UciPart2Parameter = extern struct {
    offset: u32,
    width: u32,
};

pub const UciPart2Entry = extern struct {
    nof_parameters: u32,
    parameters: [2]UciPart2Parameter,
    nof_map: u32,
    map: [16]u16,
};

pub fn uciPart2ExtractParameter(
    payload_words: [*]const u64,
    nof_payload_words: u32,
    payload_nof_bits: u32,
    offset: u32,
    width: u32,
) ?u32 {
    const end = @as(u64, offset) + @as(u64, width);
    if (end > payload_nof_bits) return null;
    if (width == 0) return 0;
    var value: u32 = 0;
    var k: u32 = 0;
    while (k < width) : (k += 1) {
        const bit_index = offset + k;
        const word_index = bit_index / 64;
        if (word_index >= nof_payload_words) return null;
        const word = payload_words[word_index];
        const bit: u32 = @intCast((word >> @intCast(bit_index % 64)) & 1);
        value |= bit << @intCast(width - 1 - k);
    }
    return value;
}

/// Returns 0 on success, 1 invalid input/pointer, 2 payload range error, 3 map size mismatch,
/// 4 index out of map, 5 invalid parameter width/count.
pub export fn srsran_ran_zig_uci_part2_get_size(
    payload_words_opt: ?[*]const u64,
    nof_payload_words: u32,
    payload_nof_bits: u32,
    entries_opt: ?[*]const UciPart2Entry,
    nof_entries: u32,
    out_size_opt: ?*u32,
) callconv(.c) c_int {
    const out_size = out_size_opt orelse return 1;
    if (nof_entries != 0 and entries_opt == null) return 1;
    if (nof_payload_words != 0 and payload_words_opt == null) return 1;
    if (@as(u64, payload_nof_bits) > @as(u64, nof_payload_words) * 64) return 2;

    const entries = entries_opt orelse undefined;
    const payload_words = payload_words_opt orelse undefined;
    var result: u32 = 0;
    var entry_idx: u32 = 0;
    while (entry_idx < nof_entries) : (entry_idx += 1) {
        const entry = entries[entry_idx];
        if (entry.nof_parameters > 2 or entry.nof_map > 16) return 5;
        var index: u32 = 0;
        var index_bitwidth: u32 = 0;
        var parameter_idx: u32 = 0;
        while (parameter_idx < entry.nof_parameters) : (parameter_idx += 1) {
            const parameter = entry.parameters[parameter_idx];
            if (parameter.width > 31) return 5;
            const value = uciPart2ExtractParameter(
                payload_words,
                nof_payload_words,
                payload_nof_bits,
                parameter.offset,
                parameter.width,
            ) orelse return 2;
            index = (index << @intCast(parameter.width)) | value;
            index_bitwidth += parameter.width;
            if (index_bitwidth > 31) return 5;
        }
        const expected_map_size = @as(u32, 1) << @intCast(index_bitwidth);
        if (entry.nof_map != expected_map_size) return 3;
        if (index >= entry.nof_map) return 4;
        result += entry.map[index];
    }
    out_size.* = result;
    return 0;
}
