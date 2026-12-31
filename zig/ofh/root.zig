// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");

pub export fn srsran_ofh_zig_pack_bits(
    out: ?[*]u8,
    out_len: u32,
    samples: ?[*]const i16,
    nof_samples: u32,
    iq_width: u32,
) callconv(.c) i32 {
    if (out == null or iq_width == 0 or iq_width > 16) return 0;
    if (samples == null and nof_samples != 0) return 0;
    const total_bits: u64 = @as(u64, nof_samples) * @as(u64, iq_width);
    const needed_bytes: u64 = (total_bits + 7) / 8;
    if (needed_bytes > out_len) return 0;

    var sample_idx: u32 = 0;
    var bit_pos: u32 = 0;
    while (sample_idx < nof_samples) : (sample_idx += 1) {
        const raw: u16 = @bitCast(samples.?[sample_idx]);
        var k: i32 = @as(i32, @intCast(iq_width)) - 1;
        while (k >= 0) : (k -= 1) {
            const shift: u4 = @intCast(k);
            const bit: u16 = (raw >> shift) & 1;
            const byte_idx: u32 = bit_pos >> 3;
            const bit_in_byte: u3 = @intCast(7 - (bit_pos & 7));
            if (bit_in_byte == 7) out.?[byte_idx] = 0;
            if (bit != 0) out.?[byte_idx] |= @as(u8, 1) << bit_in_byte;
            bit_pos += 1;
        }
    }
    return 1;
}

pub export fn srsran_ofh_zig_unpack_bits(
    data: ?[*]const u8,
    data_len: u32,
    offset: u32,
    length: u32,
) callconv(.c) i32 {
    if (data == null) return -1;
    if (length > 16) return -1;
    const total_bits: u64 = @as(u64, data_len) * 8;
    const end: u64 = @as(u64, offset) + @as(u64, length);
    if (end > total_bits) return -1;
    var value: u32 = 0;
    var i: u32 = 0;
    while (i < length) : (i += 1) {
        const bit_index: u32 = offset + i;
        const byte_idx: u32 = bit_index >> 3;
        const bit_in_byte: u3 = @intCast(7 - (bit_index & 7));
        const bit: u32 = (@as(u32, data.?[byte_idx]) >> bit_in_byte) & 1;
        value = (value << 1) | bit;
    }
    return @intCast(value);
}

pub export fn srsran_ofh_zig_bfp_determine_exponent(sample: u32, data_width: u32) callconv(.c) i32 {
    if (data_width == 0 or data_width > 16) return -1;
    const max_shift: u32 = 16 - data_width;
    if (max_shift == 0 or sample == 0) return 0;
    const clz: u32 = @as(u32, @clz(sample));
    if (clz < 17) return 0;
    const lz: u32 = clz - 17;
    const raw_exp: u32 = @min(max_shift, lz);
    return @intCast(max_shift - raw_exp);
}

const ofh_nof_samples_per_prb: u32 = 24;
const ofh_nof_subcarriers_per_rb: u32 = 12;
const ofh_bfp_q_gain: f32 = 32767.0;

fn ofhFloatToBf16Bits(value: f32) u16 {
    const bits: u32 = @bitCast(value);
    const rounded: u32 = bits +% 0x7fff +% ((bits >> 16) & 1);
    return @intCast(rounded >> 16);
}

fn ofhSignExtend(value: i32, bit_width: u32) i32 {
    const mask: u32 = (@as(u32, 1) << @intCast(bit_width)) - 1;
    const sign_mask: u32 = @as(u32, 1) << @intCast(bit_width - 1);
    var masked: u32 = @as(u32, @bitCast(value)) & mask;
    if ((masked & sign_mask) != 0) {
        masked |= ~mask;
    }
    return @bitCast(masked);
}

pub export fn srsran_ofh_zig_bfp_compress_prb(
    out: ?[*]u8,
    out_len: u32,
    input: ?[*]const i16,
    input_len: u32,
    data_width: u32,
) callconv(.c) i32 {
    if (out == null or input == null or data_width == 0 or data_width > 16) return 0;
    if (input_len < ofh_nof_samples_per_prb) return 0;
    const prb_size: u32 = 1 + (ofh_nof_samples_per_prb * data_width + 7) / 8;
    if (out_len < prb_size) return 0;

    var max_v: i32 = input.?[0];
    var min_v: i32 = input.?[0];
    var i: u32 = 1;
    while (i < ofh_nof_samples_per_prb) : (i += 1) {
        const v: i32 = input.?[i];
        if (v > max_v) max_v = v;
        if (v < min_v) min_v = v;
    }
    const abs_max: u32 = @intCast(if (max_v < 0) -max_v else max_v);
    const abs_min_raw: u32 = @intCast(if (min_v < 0) -min_v else min_v);
    const abs_min_minus1: u32 = if (abs_min_raw > 0) abs_min_raw - 1 else 0;
    const max_abs: u32 = @max(abs_max, abs_min_minus1);
    const exponent_i: i32 = srsran_ofh_zig_bfp_determine_exponent(max_abs, data_width);
    if (exponent_i < 0) return 0;
    const exponent: u32 = @intCast(exponent_i);
    if (exponent >= 16) return 0;
    out.?[0] = @intCast(exponent);

    var samples: [ofh_nof_samples_per_prb]i16 = undefined;
    i = 0;
    while (i < ofh_nof_samples_per_prb) : (i += 1) {
        samples[i] = input.?[i] >> @intCast(exponent);
    }
    return if (srsran_ofh_zig_pack_bits(out.? + 1, out_len - 1, &samples, ofh_nof_samples_per_prb, data_width) == 1) 1 else 0;
}

pub export fn srsran_ofh_zig_bfp_decompress_prb(
    out: ?[*]u16,
    out_len: u32,
    comp_prb: ?[*]const u8,
    comp_prb_len: u32,
    data_width: u32,
) callconv(.c) i32 {
    if (out == null or comp_prb == null or data_width == 0 or data_width > 16) return 0;
    if (out_len < ofh_nof_subcarriers_per_rb * 2) return 0;
    const prb_size: u32 = 1 + (ofh_nof_samples_per_prb * data_width + 7) / 8;
    if (comp_prb_len < prb_size) return 0;
    const exponent: u32 = comp_prb.?[0];
    const scaler_bits: u16 = @truncate(@as(u32, 1) << @intCast(exponent & 31));
    const scaler: i16 = @bitCast(scaler_bits);
    var i: u32 = 0;
    while (i < ofh_nof_subcarriers_per_rb) : (i += 1) {
        const read_pos: u32 = i * data_width * 2;
        const re_raw: i32 = srsran_ofh_zig_unpack_bits(comp_prb.? + 1, comp_prb_len - 1, read_pos, data_width);
        const im_raw: i32 = srsran_ofh_zig_unpack_bits(comp_prb.? + 1, comp_prb_len - 1, read_pos + data_width, data_width);
        if (re_raw < 0 or im_raw < 0) return 0;
        const re: i32 = ofhSignExtend(re_raw, data_width);
        const im: i32 = ofhSignExtend(im_raw, data_width);
        const re_scaled: f32 = @as(f32, @floatFromInt(re * @as(i32, scaler))) / ofh_bfp_q_gain;
        const im_scaled: f32 = @as(f32, @floatFromInt(im * @as(i32, scaler))) / ofh_bfp_q_gain;
        out.?[i * 2] = ofhFloatToBf16Bits(re_scaled);
        out.?[i * 2 + 1] = ofhFloatToBf16Bits(im_scaled);
    }
    return 1;
}

fn ofhRoundClampI16(value: f32) i16 {
    const rounded = @round(value);
    if (rounded >= 32767.0) return std.math.maxInt(i16);
    if (rounded <= -32768.0) return std.math.minInt(i16);
    return @intFromFloat(rounded);
}

pub export fn srsran_ofh_zig_none_compress(
    out: ?[*]u8,
    out_len: u32,
    iq_data: ?[*]const u16,
    iq_data_u16_len: u32,
    nof_prbs: u32,
    data_width: u32,
    iq_scaling: f32,
) callconv(.c) i32 {
    if (out == null or iq_data == null or data_width == 0 or data_width > 16) return 0;
    if (nof_prbs == 0) return 1;
    const nof_u16_per_prb: u32 = ofh_nof_subcarriers_per_rb * 2;
    if (iq_data_u16_len < nof_prbs * nof_u16_per_prb) return 0;
    const prb_size: u32 = (ofh_nof_samples_per_prb * data_width + 7) / 8;
    if (out_len < nof_prbs * prb_size) return 0;
    const gain: f32 = @floatFromInt((@as(u32, 1) << @intCast(data_width - 1)) - 1);
    const scale: f32 = gain * iq_scaling;
    var rb: u32 = 0;
    while (rb < nof_prbs) : (rb += 1) {
        var conv: [ofh_nof_samples_per_prb]i16 = undefined;
        var sample: u32 = 0;
        while (sample < ofh_nof_samples_per_prb) : (sample += 1) {
            const u16_idx: u32 = rb * nof_u16_per_prb + sample;
            const bf16_bits: u16 = iq_data.?[u16_idx];
            const f32_bits: u32 = @as(u32, bf16_bits) << 16;
            const value: f32 = @bitCast(f32_bits);
            conv[sample] = ofhRoundClampI16(value * scale);
        }
        const dst = out.? + rb * prb_size;
        if (srsran_ofh_zig_pack_bits(dst, prb_size, &conv, ofh_nof_samples_per_prb, data_width) != 1) return 0;
    }
    return 1;
}

pub export fn srsran_ofh_zig_none_decompress(
    out: ?[*]u16,
    out_len_u16: u32,
    input: ?[*]const u8,
    input_len: u32,
    nof_prbs: u32,
    data_width: u32,
) callconv(.c) i32 {
    if (out == null or input == null or data_width == 0 or data_width > 16) return 0;
    if (nof_prbs == 0) return 1;
    const nof_u16_per_prb: u32 = ofh_nof_subcarriers_per_rb * 2;
    if (out_len_u16 < nof_prbs * nof_u16_per_prb) return 0;
    const prb_size: u32 = (ofh_nof_samples_per_prb * data_width + 7) / 8;
    if (input_len < nof_prbs * prb_size) return 0;
    const gain: f32 = @floatFromInt((@as(u32, 1) << @intCast(data_width - 1)) - 1);
    var rb: u32 = 0;
    while (rb < nof_prbs) : (rb += 1) {
        const src = input.? + rb * prb_size;
        var i: u32 = 0;
        while (i < ofh_nof_subcarriers_per_rb) : (i += 1) {
            const read_pos: u32 = i * data_width * 2;
            const re_raw: i32 = srsran_ofh_zig_unpack_bits(src, prb_size, read_pos, data_width);
            const im_raw: i32 = srsran_ofh_zig_unpack_bits(src, prb_size, read_pos + data_width, data_width);
            if (re_raw < 0 or im_raw < 0) return 0;
            const re: i32 = ofhSignExtend(re_raw, data_width);
            const im: i32 = ofhSignExtend(im_raw, data_width);
            const re_scaled: f32 = @as(f32, @floatFromInt(re)) / gain;
            const im_scaled: f32 = @as(f32, @floatFromInt(im)) / gain;
            const out_idx: u32 = (rb * ofh_nof_subcarriers_per_rb + i) * 2;
            out.?[out_idx] = ofhFloatToBf16Bits(re_scaled);
            out.?[out_idx + 1] = ofhFloatToBf16Bits(im_scaled);
        }
    }
    return 1;
}

pub export fn srsran_ofh_zig_impl_type_class(name: ?[*]const u8, name_len: u32) callconv(.c) i32 {
    if (name == null) return 0;
    const s = name.?[0..name_len];
    if (std.mem.eql(u8, s, "auto")) return 1;
    if (std.mem.eql(u8, s, "avx512")) return 2;
    if (std.mem.eql(u8, s, "avx2")) return 3;
    if (std.mem.eql(u8, s, "neon")) return 4;
    return 0;
}

pub export fn srsran_ofh_zig_compression_impl_select(
    compr_type: u32,
    impl_class: u32,
    supports_avx2: c_int,
    supports_avx512: c_int,
    supports_neon: c_int,
) callconv(.c) i32 {
    if (compr_type <= 1) {
        if ((impl_class == 2 or impl_class == 1) and supports_avx512 != 0) return 1;
        if ((impl_class == 3 or impl_class == 1) and supports_avx2 != 0) return 2;
        if ((impl_class == 4 or impl_class == 1) and supports_neon != 0) return 3;
        return 0;
    }
    if (compr_type <= 6) return 4;
    return -1;
}

pub export fn srsran_ofh_zig_type_index_valid(compr_type: u32, nof_types: u32) callconv(.c) i32 {
    return if (compr_type < nof_types) 1 else 0;
}

pub const OfhCompressionHeaderDecoded = extern struct {
    data_width: u32,
    compr_type: u32,
};

fn ofhBuildDynamicComprHeaderByte(data_width: u32, compr_type: u32) u8 {
    const width_nibble: u32 = if (data_width == 16) 0 else (data_width & 0x0f);
    return @intCast(((width_nibble << 4) | (compr_type & 0x0f)) & 0xff);
}

pub export fn srsran_ofh_zig_cplane_dynamic_compr_header(
    is_downlink: c_int,
    data_width: u32,
    compr_type: u32,
) callconv(.c) i32 {
    if (is_downlink != 0) return 0;
    return @intCast(ofhBuildDynamicComprHeaderByte(data_width, compr_type));
}

pub export fn srsran_ofh_zig_uplane_dynamic_compr_header(data_width: u32, compr_type: u32) callconv(.c) i32 {
    return @intCast(ofhBuildDynamicComprHeaderByte(data_width, compr_type));
}

pub export fn srsran_ofh_zig_uplane_compr_header_size(is_static: c_int, compr_type: u32) callconv(.c) i32 {
    if (compr_type > 6) return -1;
    const base: u32 = if (is_static != 0) 8 else 10;
    const selective_extra: u32 = if (compr_type == 5 or compr_type == 6) 2 else 0;
    return @intCast(base + selective_extra);
}

pub export fn srsran_ofh_zig_decode_dynamic_compr_header(
    value: u8,
    out: ?*OfhCompressionHeaderDecoded,
) callconv(.c) i32 {
    const o = out orelse return 2;
    const compr_type: u32 = value & 0x0f;
    if (compr_type > 6) return 1;
    const width_nibble: u32 = value >> 4;
    o.* = .{
        .data_width = if (width_nibble == 0) 16 else width_nibble,
        .compr_type = compr_type,
    };
    return 0;
}

pub export fn srsran_ofh_zig_uplane_compr_length_present(compr_type: u32) callconv(.c) i32 {
    return if (compr_type <= 4) 0 else 1;
}

pub export fn srsran_ofh_zig_uplane_prb_iq_data_size(data_width: u32, compr_type: u32) callconv(.c) i32 {
    if (data_width > 16) return -1;
    const bits_base: u64 = @as(u64, 24) * @as(u64, data_width);
    const param_present = compr_type == 1 or compr_type == 3 or compr_type == 5 or compr_type == 6;
    const bits_total: u64 = bits_base + (if (param_present) @as(u64, 8) else 0);
    return @intCast((bits_total + 7) / 8);
}

pub export fn srsran_ofh_zig_uplane_ud_comp_len_present(
    ud_comp_length_support: c_int,
    compr_type: u32,
) callconv(.c) i32 {
    if (ud_comp_length_support == 0) return 0;
    return if (compr_type == 5 or compr_type == 6) 1 else 0;
}

pub export fn srsran_ofh_zig_uplane_ud_comp_len(data_width: u32) callconv(.c) i32 {
    if (data_width > 16) return -1;
    const bits: u64 = @as(u64, 24) * @as(u64, data_width);
    return @intCast((bits + 7) / 8);
}

pub export fn srsran_ofh_zig_uplane_rg_section_clip(
    start_prb: u32,
    section_nof_prbs: u32,
    du_nof_prbs: u32,
    out_nof_prbs_to_write: ?*u32,
) callconv(.c) i32 {
    const out = out_nof_prbs_to_write orelse return -1;
    const start: u64 = start_prb;
    const count: u64 = section_nof_prbs;
    const du: u64 = du_nof_prbs;
    if (start >= du) {
        out.* = 0;
        return 0;
    }
    const remaining = du - start;
    const write_count = if (start + count < du) count else remaining;
    out.* = @intCast(write_count);
    return 1;
}

pub export fn srsran_ofh_zig_prach_section_window(
    prach_nof_res: u32,
    nof_re_to_prach_data: u32,
    section_start_prb: u32,
    section_nof_prbs: u32,
    out_start_re: ?*u32,
    out_iq_start_re: ?*u32,
    out_iq_size_re: ?*u32,
) callconv(.c) i32 {
    const o_start = out_start_re orelse return -1;
    const o_iq_start = out_iq_start_re orelse return -1;
    const o_iq_size = out_iq_size_re orelse return -1;
    const res: u64 = prach_nof_res;
    const offset: u64 = nof_re_to_prach_data;
    const total_re = res + offset;
    const prach_nof_prbs = (total_re + 11) / 12;
    const nof_re_after = prach_nof_prbs * 12 - total_re;
    const prach_data_start_prb = offset / 12;
    const sec_start: u64 = section_start_prb;
    const sec_end = sec_start + @as(u64, section_nof_prbs);
    if (sec_start >= prach_nof_prbs) return 0;
    if (sec_end <= prach_data_start_prb) return 0;

    var nof_prbs_to_write = prach_nof_prbs - sec_start;
    if (sec_end < prach_nof_prbs) {
        nof_prbs_to_write = section_nof_prbs;
    }
    const sec_start_re = sec_start * 12;
    const start_re = if (sec_start_re > offset) sec_start_re - offset else 0;
    var section_nof_re = nof_prbs_to_write * 12;
    if (sec_end >= prach_nof_prbs) {
        if (section_nof_re < nof_re_after) return -1;
        section_nof_re -= nof_re_after;
    }
    var iq_start_re: u64 = 0;
    if (sec_start_re < offset) {
        iq_start_re = offset - sec_start_re;
        if (section_nof_re < iq_start_re) return -1;
        section_nof_re -= iq_start_re;
    }
    const iq_size_re = @min(section_nof_re, res);
    if (start_re > 0xffffffff or iq_start_re > 0xffffffff or iq_size_re > 0xffffffff) return -1;
    o_start.* = @intCast(start_re);
    o_iq_start.* = @intCast(iq_start_re);
    o_iq_size.* = @intCast(iq_size_re);
    return 1;
}

pub export fn srsran_ofh_zig_uplane_filter_class(filter_index: u32) callconv(.c) i32 {
    if (filter_index == 0) return 0;
    if (filter_index >= 1 and filter_index <= 7) return 1;
    return 2;
}

pub export fn srsran_ofh_zig_cplane_symbol_valid(
    start_symbol: u32,
    cp_start_symbol: u32,
    cp_nof_symbols: u32,
) callconv(.c) i32 {
    const start: u64 = start_symbol;
    const cp_start: u64 = cp_start_symbol;
    const cp_end = cp_start + @as(u64, cp_nof_symbols);
    return if (start >= cp_start and start < cp_end) 1 else 0;
}

pub export fn srsran_ofh_zig_prach_start_symbol_valid(
    start_symbol: u32,
    cp_start_symbol: u32,
    cp_nof_symbols: u32,
    filter_is_1p25khz: c_int,
    ignore_prach_start_symbol: c_int,
) callconv(.c) i32 {
    if (ignore_prach_start_symbol != 0 and filter_is_1p25khz != 0) {
        var adjusted: u32 = start_symbol;
        if (adjusted >= cp_start_symbol) {
            adjusted -= cp_start_symbol;
        }
        return if (adjusted < cp_nof_symbols) 1 else 0;
    }
    return srsran_ofh_zig_cplane_symbol_valid(start_symbol, cp_start_symbol, cp_nof_symbols);
}

pub export fn srsran_ofh_zig_uplane_section_prb_status(
    start_prb: u32,
    nof_prbs: u32,
    is_every_rb_used: c_int,
    use_current_symbol: c_int,
    cp_prb_start: u32,
    cp_nof_prb: u32,
) callconv(.c) i32 {
    if (start_prb > 274) return 1;
    const start: u64 = start_prb;
    const end = start + @as(u64, nof_prbs);
    if (end > 275) return 2;
    if (is_every_rb_used == 0) return 3;
    if (use_current_symbol == 0) return 4;
    const cp_start: u64 = cp_prb_start;
    const cp_end = cp_start + @as(u64, cp_nof_prb);
    if (start < cp_start or end > cp_end) return 5;
    return 0;
}

pub export fn srsran_ofh_zig_cplane_prach_scs_convert(prach_scs: u32) callconv(.c) i32 {
    if (prach_scs == 4) return 12;
    if (prach_scs == 5) return 14;
    if (prach_scs <= 3) return @intCast(prach_scs);
    return -1;
}

pub export fn srsran_ofh_zig_cplane_prach_frequency_offset(
    prach_start_re: u32,
    prach_scs_hz: u32,
    scs_khz: u32,
    ru_nof_prb: u32,
) callconv(.c) i32 {
    if (prach_scs_hz == 0 or scs_khz == 0 or ru_nof_prb == 0) return 0;
    const offset_to_prach_hz: f64 =
        @as(f64, @floatFromInt(prach_start_re)) * @as(f64, @floatFromInt(prach_scs_hz));
    const total_bw_hz: f64 = 1000.0 * @as(f64, @floatFromInt(scs_khz)) *
        @as(f64, @floatFromInt(ru_nof_prb)) * 12.0;
    const freq_offset_hz = -(total_bw_hz / 2.0 - offset_to_prach_hz);
    const freq_offset = freq_offset_hz / (@as(f64, @floatFromInt(prach_scs_hz)) / 2.0);
    return @intFromFloat(freq_offset);
}

pub export fn srsran_ofh_zig_ecpri_control_seq_id(seq_id: u32) callconv(.c) i32 {
    return @intCast(((seq_id & 0xff) << 8) | (1 << 7));
}

pub export fn srsran_ofh_zig_prach_cplane_filter_index(
    format: u32,
    preamble_scs: u32,
) callconv(.c) i32 {
    if (format == 3) return 2;
    if (format <= 3) return 1;
    if (format == 9 or format == 10) return if (preamble_scs == 0) 6 else 7;
    return 3;
}

pub export fn srsran_ofh_zig_prach_start_symbol_offset(
    cp_length_seconds: f64,
    symbol_duration_seconds: f64,
) callconv(.c) i32 {
    if (cp_length_seconds < 0 or symbol_duration_seconds <= 0) return -1;
    return @intFromFloat(cp_length_seconds / symbol_duration_seconds);
}

pub export fn srsran_ofh_zig_ecpri_data_seq_id(seq_id: u32) callconv(.c) i32 {
    return @intCast(((seq_id & 0xff) << 8) | (1 << 7));
}

pub export fn srsran_ofh_zig_uplane_dl_bandwidth_mismatch(ru_nof_prbs: u32, grid_nof_subc: u32) callconv(.c) i32 {
    const ru_nof_subc: u64 = @as(u64, ru_nof_prbs) * 12;
    return if (ru_nof_subc != @as(u64, grid_nof_subc)) 1 else 0;
}

pub export fn srsran_ofh_zig_eth_frame_filter_status(
    detected_src: ?[*]const u8,
    expected_src: ?[*]const u8,
    detected_dst: ?[*]const u8,
    expected_dst: ?[*]const u8,
    detected_eth_type: u32,
    expected_eth_type: u32,
) callconv(.c) i32 {
    const ds = detected_src orelse return -1;
    const es = expected_src orelse return -1;
    const dd = detected_dst orelse return -1;
    const ed = expected_dst orelse return -1;
    var i: usize = 0;
    while (i < 6) : (i += 1) {
        if (ds[i] != es[i]) return 1;
    }
    i = 0;
    while (i < 6) : (i += 1) {
        if (dd[i] != ed[i]) return 2;
    }
    if (detected_eth_type != expected_eth_type) return 3;
    return 0;
}

pub export fn srsran_ofh_zig_ecpri_rx_filter_status(
    msg_type: u32,
    eaxc: u32,
    ul_eaxc: ?[*]const u32,
    ul_eaxc_len: u32,
    prach_eaxc: ?[*]const u32,
    prach_eaxc_len: u32,
) callconv(.c) i32 {
    if (msg_type != 0) return 1;
    if (ul_eaxc_len > 0 and ul_eaxc == null) return -1;
    if (prach_eaxc_len > 0 and prach_eaxc == null) return -1;
    if (ul_eaxc) |ptr| {
        var i: u32 = 0;
        while (i < ul_eaxc_len) : (i += 1) {
            if (ptr[i] == eaxc) return 0;
        }
    }
    if (prach_eaxc) |ptr| {
        var i: u32 = 0;
        while (i < prach_eaxc_len) : (i += 1) {
            if (ptr[i] == eaxc) return 0;
        }
    }
    return 2;
}

pub export fn srsran_ofh_zig_timing_symbol_index(
    fractional_ns: u64,
    symbol_duration_ns: f64,
) callconv(.c) i32 {
    if (symbol_duration_ns <= 0) return -1;
    const value = @as(f64, @floatFromInt(fractional_ns)) / symbol_duration_ns;
    if (value < 0 or value > 4294967295.0) return -1;
    return @intFromFloat(value);
}

pub export fn srsran_ofh_zig_timing_circular_distance(
    cur: u32,
    prev: u32,
    size: u32,
) callconv(.c) i32 {
    const c: i64 = @intCast(cur);
    const p: i64 = @intCast(prev);
    const s: i64 = @intCast(size);
    const result = if (c >= p) c - p else s + c - p;
    if (result < 0 or result > 2147483647) return -1;
    return @intCast(result);
}

pub export fn srsran_ofh_zig_timing_slot_components(
    gps_seconds: u64,
    fractional_us: u32,
    slot_duration_us: u32,
    nof_slots_per_subframe: u32,
    out_sfn: ?*u32,
    out_subframe: ?*u32,
    out_slot_subframe: ?*u32,
) callconv(.c) i32 {
    const o_sfn = out_sfn orelse return -1;
    const o_subframe = out_subframe orelse return -1;
    const o_slot = out_slot_subframe orelse return -1;
    if (slot_duration_us == 0 or nof_slots_per_subframe == 0) return -1;
    const frac: u64 = fractional_us;
    const subframe: u64 = (frac / 1000) % 10;
    const slot_subframe: u64 = (frac / @as(u64, slot_duration_us)) % @as(u64, nof_slots_per_subframe);
    const sfn: u64 = (gps_seconds * 100 + frac / 10000) % 1024;
    o_sfn.* = @intCast(sfn);
    o_subframe.* = @intCast(subframe);
    o_slot.* = @intCast(slot_subframe);
    return 0;
}

pub export fn srsran_ofh_zig_timing_poll_flags(
    time_delta_ns: i64,
    delta_symbols: u32,
    nof_symbols_per_slot: u32,
) callconv(.c) i32 {
    if (time_delta_ns < 0) return 1;
    var flags: u32 = 0;
    if (delta_symbols == 0) flags |= 2;
    if (delta_symbols > 1) flags |= 4;
    if (delta_symbols >= 3) flags |= 8;
    if (delta_symbols >= nof_symbols_per_slot) flags |= 16;
    return @intCast(flags);
}

pub export fn srsran_ofh_zig_prb_data_size(compr_type: u32, data_width: u32) callconv(.c) i32 {
    if (data_width > 16) return -1;
    const base: u32 = data_width * 3;
    const extra: u32 = if (compr_type != 0 and compr_type != 4) 1 else 0;
    return @intCast(base + extra);
}

pub export fn srsran_ofh_zig_ecpri_build_header(
    out: ?[*]u8,
    out_len: u32,
    msg_type: u32,
    payload_size: u32,
    id: u32,
    seq_id: u32,
) callconv(.c) i32 {
    if (out == null or out_len < 8) return 0;
    out.?[0] = 0x10;
    out.?[1] = @intCast(msg_type & 0xff);
    out.?[2] = @intCast((payload_size >> 8) & 0xff);
    out.?[3] = @intCast(payload_size & 0xff);
    out.?[4] = @intCast((id >> 8) & 0xff);
    out.?[5] = @intCast(id & 0xff);
    out.?[6] = @intCast((seq_id >> 8) & 0xff);
    out.?[7] = @intCast(seq_id & 0xff);
    return 8;
}

pub const EcpriDecoded = extern struct {
    revision: u32,
    is_last_packet: u32,
    msg_type: u32,
    payload_size: u32,
    payload_offset: u32,
    payload_len: u32,
    id: u32,
    seq_id: u32,
};

pub export fn srsran_ofh_zig_ecpri_decode(
    packet: ?[*]const u8,
    packet_len: u32,
    use_header_payload_size: u32,
    out: ?*EcpriDecoded,
) callconv(.c) i32 {
    const outp = out orelse return 9;
    if (packet == null and packet_len != 0) return 9;
    if (packet_len < 4) return 1;
    const pkt = packet orelse return 9;
    const b0 = pkt[0];
    const revision: u32 = b0 >> 4;
    const is_last: u32 = if ((b0 & 1) == 0) 1 else 0;
    const msg_type: u32 = pkt[1];
    const payload_size: u32 = (@as(u32, pkt[2]) << 8) | @as(u32, pkt[3]);
    outp.* = .{
        .revision = revision,
        .is_last_packet = is_last,
        .msg_type = msg_type,
        .payload_size = payload_size,
        .payload_offset = 0,
        .payload_len = 0,
        .id = 0,
        .seq_id = 0,
    };
    if (revision != 1) return 2;
    if (is_last == 0) return 3;

    const after_common: u32 = packet_len - 4;
    if (use_header_payload_size != 0) {
        if (payload_size > after_common) return 4;
        if (msg_type != 0 and msg_type != 2) return 5;
        if (payload_size < 4 or after_common < 4) return 6;
        const id: u32 = (@as(u32, pkt[4]) << 8) | @as(u32, pkt[5]);
        const seq_id: u32 = (@as(u32, pkt[6]) << 8) | @as(u32, pkt[7]);
        outp.id = id;
        outp.seq_id = seq_id;
        outp.payload_offset = 8;
        outp.payload_len = payload_size - 4;
        return 0;
    }

    if (msg_type != 0 and msg_type != 2) return 5;
    if (after_common < 4) return 6;
    const id: u32 = (@as(u32, pkt[4]) << 8) | @as(u32, pkt[5]);
    const seq_id: u32 = (@as(u32, pkt[6]) << 8) | @as(u32, pkt[7]);
    outp.id = id;
    outp.seq_id = seq_id;
    outp.payload_offset = 8;
    outp.payload_len = after_common - 4;
    return 0;
}

pub export fn srsran_ofh_zig_build_eth_header(
    out: ?[*]u8,
    out_len: u32,
    dst_mac: ?[*]const u8,
    src_mac: ?[*]const u8,
    has_vlan: u32,
    tci: u32,
    eth_type: u32,
) callconv(.c) i32 {
    if (out == null or dst_mac == null or src_mac == null) return 0;
    const header_len: u32 = if (has_vlan != 0) 18 else 14;
    if (out_len < header_len) return 0;
    var i: u32 = 0;
    while (i < 6) : (i += 1) {
        out.?[i] = dst_mac.?[i];
        out.?[6 + i] = src_mac.?[i];
    }
    if (has_vlan != 0) {
        out.?[12] = 0x81;
        out.?[13] = 0x00;
        out.?[14] = @intCast((tci >> 8) & 0xff);
        out.?[15] = @intCast(tci & 0xff);
        out.?[16] = @intCast((eth_type >> 8) & 0xff);
        out.?[17] = @intCast(eth_type & 0xff);
    } else {
        out.?[12] = @intCast((eth_type >> 8) & 0xff);
        out.?[13] = @intCast(eth_type & 0xff);
    }
    return @intCast(header_len);
}

pub const EthHeader = extern struct {
    dst_mac: [6]u8,
    src_mac: [6]u8,
    eth_type: u32,
    payload_offset: u32,
};

pub export fn srsran_ofh_zig_decode_eth_header(
    frame: ?[*]const u8,
    frame_len: u32,
    out: ?*EthHeader,
) callconv(.c) i32 {
    if (frame == null or out == null or frame_len < 64) return 0;
    const f = frame.?;
    var hdr: EthHeader = .{
        .dst_mac = undefined,
        .src_mac = undefined,
        .eth_type = 0,
        .payload_offset = 14,
    };
    var i: u32 = 0;
    while (i < 6) : (i += 1) {
        hdr.dst_mac[i] = f[i];
        hdr.src_mac[i] = f[6 + i];
    }
    hdr.eth_type = (@as(u32, f[12]) << 8) | @as(u32, f[13]);
    out.?.* = hdr;
    return 1;
}

fn writeBe16(out: [*]u8, offset: u32, value: u32) void {
    out[offset] = @intCast((value >> 8) & 0xff);
    out[offset + 1] = @intCast(value & 0xff);
}

fn encodeDataDirection(direction: u32, filter_index: u32) u8 {
    const payload_version: u32 = 1;
    return @intCast(((direction & 1) << 7) | ((payload_version & 0x7) << 4) | (filter_index & 0xf));
}

pub const CplaneType1Params = extern struct {
    direction: u32,
    filter_index: u32,
    sfn: u32,
    subframe: u32,
    slot_subframe: u32,
    start_symbol: u32,
    section_id: u32,
    prb_start: u32,
    nof_prb: u32,
    re_mask: u32,
    nof_symbols: u32,
    compr_hdr: u32,
};

pub export fn srsran_ofh_zig_cplane_build_type1(
    out: ?[*]u8,
    out_len: u32,
    params: ?*const CplaneType1Params,
) callconv(.c) i32 {
    const p = params orelse return 0;
    if (out == null or out_len < 16) return 0;
    const o = out.?;
    o[0] = encodeDataDirection(p.direction, p.filter_index);
    o[1] = @intCast(p.sfn & 0xff);
    o[2] = @intCast(((p.subframe & 0xf) << 4) | ((p.slot_subframe >> 2) & 0xf));
    o[3] = @intCast(((p.slot_subframe & 0x3) << 6) | (p.start_symbol & 0x3f));
    o[4] = 1;
    o[5] = 1;
    o[6] = @intCast(p.compr_hdr & 0xff);
    o[7] = 0;
    o[8] = @intCast((p.section_id >> 4) & 0xff);
    o[9] = @intCast(((p.section_id & 0xf) << 4) | ((p.prb_start >> 8) & 0x3));
    o[10] = @intCast(p.prb_start & 0xff);
    o[11] = if (p.nof_prb > 255) 0 else @intCast(p.nof_prb & 0xff);
    o[12] = @intCast((p.re_mask >> 4) & 0xff);
    o[13] = @intCast(((p.re_mask & 0xf) << 4) | (p.nof_symbols & 0xf));
    o[14] = 0;
    o[15] = 0;
    return 16;
}

pub const CplaneType0Params = extern struct {
    direction: u32,
    filter_index: u32,
    sfn: u32,
    subframe: u32,
    slot_subframe: u32,
    start_symbol: u32,
    time_offset: u32,
    scs: u32,
    section_id: u32,
    prb_start: u32,
    nof_prb: u32,
    re_mask: u32,
    nof_symbols: u32,
};

pub export fn srsran_ofh_zig_cplane_build_type0(
    out: ?[*]u8,
    out_len: u32,
    params: ?*const CplaneType0Params,
) callconv(.c) i32 {
    const p = params orelse return 0;
    if (out == null or out_len < 20) return 0;
    const o = out.?;
    o[0] = encodeDataDirection(p.direction, p.filter_index);
    o[1] = @intCast(p.sfn & 0xff);
    o[2] = @intCast(((p.subframe & 0xf) << 4) | ((p.slot_subframe >> 2) & 0xf));
    o[3] = @intCast(((p.slot_subframe & 0x3) << 6) | (p.start_symbol & 0x3f));
    o[4] = 1;
    o[5] = 0;
    writeBe16(o, 6, p.time_offset);
    o[8] = @intCast((p.scs & 0xf) | (0 << 4));
    o[9] = 0;
    o[10] = 0;
    o[11] = 0;
    o[12] = @intCast((p.section_id >> 4) & 0xff);
    o[13] = @intCast(((p.section_id & 0xf) << 4) | ((p.prb_start >> 8) & 0x3));
    o[14] = @intCast(p.prb_start & 0xff);
    o[15] = if (p.nof_prb > 255) 0 else @intCast(p.nof_prb & 0xff);
    o[16] = @intCast((p.re_mask >> 4) & 0xff);
    o[17] = @intCast(((p.re_mask & 0xf) << 4) | (p.nof_symbols & 0xf));
    o[18] = 0;
    o[19] = 0;
    return 20;
}

pub const CplaneType3Params = extern struct {
    direction: u32,
    filter_index: u32,
    sfn: u32,
    subframe: u32,
    slot_subframe: u32,
    start_symbol: u32,
    time_offset: u32,
    scs: u32,
    fft_size: u32,
    cp_length: u32,
    compr_hdr: u32,
    section_id: u32,
    prb_start: u32,
    nof_prb: u32,
    re_mask: u32,
    nof_symbols: u32,
    frequency_offset: i32,
};

pub export fn srsran_ofh_zig_cplane_build_type3(
    out: ?[*]u8,
    out_len: u32,
    params: ?*const CplaneType3Params,
) callconv(.c) i32 {
    const p = params orelse return 0;
    if (out == null or out_len < 24) return 0;
    const o = out.?;
    o[0] = encodeDataDirection(p.direction, p.filter_index);
    o[1] = @intCast(p.sfn & 0xff);
    o[2] = @intCast(((p.subframe & 0xf) << 4) | ((p.slot_subframe >> 2) & 0xf));
    o[3] = @intCast(((p.slot_subframe & 0x3) << 6) | (p.start_symbol & 0x3f));
    o[4] = 1;
    o[5] = 3;
    writeBe16(o, 6, p.time_offset);
    o[8] = @intCast((p.scs & 0xf) | ((p.fft_size & 0xf) << 4));
    writeBe16(o, 9, p.cp_length);
    o[11] = @intCast(p.compr_hdr & 0xff);
    o[12] = @intCast((p.section_id >> 4) & 0xff);
    o[13] = @intCast(((p.section_id & 0xf) << 4) | ((p.prb_start >> 8) & 0x3));
    o[14] = @intCast(p.prb_start & 0xff);
    o[15] = if (p.nof_prb > 255) 0 else @intCast(p.nof_prb & 0xff);
    o[16] = @intCast((p.re_mask >> 4) & 0xff);
    o[17] = @intCast(((p.re_mask & 0xf) << 4) | (p.nof_symbols & 0xf));
    o[18] = 0;
    o[19] = 0;
    const foff: u32 = @bitCast(p.frequency_offset);
    o[20] = @intCast((foff >> 16) & 0xff);
    o[21] = @intCast((foff >> 8) & 0xff);
    o[22] = @intCast(foff & 0xff);
    o[23] = 0;
    return 24;
}

pub const UplaneHeaderParams = extern struct {
    direction: u32,
    sfn: u32,
    subframe: u32,
    slot_subframe: u32,
    symbol_id: u32,
    start_prb: u32,
    nof_prb: u32,
    compr_hdr_len: u32,
    compr_hdr: [2]u8,
    has_ud_comp_len: u32,
    ud_comp_len: u32,
};

pub export fn srsran_ofh_zig_uplane_build_header(
    out: ?[*]u8,
    out_len: u32,
    params: ?*const UplaneHeaderParams,
) callconv(.c) i32 {
    const p = params orelse return 0;
    if (out == null) return 0;
    if (p.compr_hdr_len > 2) return 0;
    const total_len: u32 = 8 + p.compr_hdr_len + (if (p.has_ud_comp_len != 0) @as(u32, 2) else 0);
    if (out_len < total_len) return 0;
    const o = out.?;
    o[0] = encodeDataDirection(p.direction, 0);
    o[1] = @intCast(p.sfn & 0xff);
    o[2] = @intCast(((p.subframe & 0xf) << 4) | ((p.slot_subframe >> 2) & 0xf));
    o[3] = @intCast(((p.slot_subframe & 0x3) << 6) | (p.symbol_id & 0x3f));
    o[4] = 0;
    o[5] = @intCast((p.start_prb >> 8) & 0x3);
    o[6] = @intCast(p.start_prb & 0xff);
    o[7] = if (p.nof_prb > 255) 0 else @intCast(p.nof_prb & 0xff);
    var i: u32 = 0;
    while (i < p.compr_hdr_len) : (i += 1) {
        o[8 + i] = p.compr_hdr[i];
    }
    var pos: u32 = 8 + p.compr_hdr_len;
    if (p.has_ud_comp_len != 0) {
        writeBe16(o, pos, p.ud_comp_len);
        pos += 2;
    }
    return @intCast(total_len);
}

pub const UplaneDecodedHeader = extern struct {
    direction: u32,
    filter_index: u32,
    version: u32,
    symbol_id: u32,
    sfn: u32,
    subframe: u32,
    slot_id: u32,
};

pub export fn srsran_ofh_zig_uplane_decode_header(
    msg: ?[*]const u8,
    msg_len: u32,
    nof_slots_per_subframe: u32,
    nof_symbols: u32,
    out: ?*UplaneDecodedHeader,
) callconv(.c) i32 {
    const outp = out orelse return 9;
    if (msg == null and msg_len != 0) return 9;
    if (msg_len < 4) return 1;
    const m = msg orelse return 9;
    const b0 = m[0];
    const direction: u32 = b0 >> 7;
    const version: u32 = (b0 >> 4) & 7;
    const filter_raw: u32 = b0 & 0xf;
    const filter_index: u32 = if (filter_raw > 7) 8 else filter_raw;
    const sfn: u32 = m[1];
    const subframe: u32 = m[2] >> 4;
    var slot_id: u32 = (@as(u32, m[2]) & 0xf) << 2;
    const symbol_id: u32 = m[3] & 0x3f;
    slot_id |= @as(u32, m[3]) >> 6;
    outp.* = .{
        .direction = direction,
        .filter_index = filter_index,
        .version = version,
        .symbol_id = symbol_id,
        .sfn = sfn,
        .subframe = subframe,
        .slot_id = slot_id,
    };
    if (subframe >= 10) return 5;
    if (slot_id >= nof_slots_per_subframe) return 6;
    if (direction != 0) return 2;
    if (version != 1) return 3;
    if (filter_index == 8) return 4;
    if (symbol_id >= nof_symbols) return 7;
    return 0;
}

pub const UplaneSectionHeader = extern struct {
    section_id: u32,
    is_every_rb_used: u32,
    use_current_symbol_number: u32,
    start_prb: u32,
    nof_prbs: u32,
};

pub export fn srsran_ofh_zig_uplane_decode_section_header(
    msg: ?[*]const u8,
    msg_len: u32,
    ru_nof_prbs: u32,
    out: ?*UplaneSectionHeader,
) callconv(.c) i32 {
    const outp = out orelse return 9;
    if (msg == null and msg_len != 0) return 9;
    if (msg_len < 4) return 1;
    const m = msg orelse return 9;
    var section_id: u32 = @as(u32, m[0]) << 4;
    section_id |= @as(u32, m[1]) >> 4;
    const is_every_rb_used: u32 = if (((m[1] >> 3) & 1) == 0) 1 else 0;
    const use_current_symbol: u32 = if (((m[1] >> 2) & 1) == 0) 1 else 0;
    var start_prb: u32 = (@as(u32, m[1]) & 0x3) << 8;
    start_prb |= @as(u32, m[2]);
    var nof_prbs: u32 = m[3];
    if (nof_prbs == 0) {
        nof_prbs = ru_nof_prbs;
        start_prb = 0;
    }
    outp.* = .{
        .section_id = section_id,
        .is_every_rb_used = is_every_rb_used,
        .use_current_symbol_number = use_current_symbol,
        .start_prb = start_prb,
        .nof_prbs = nof_prbs,
    };
    return 0;
}

pub export fn srsran_ofh_zig_uplane_peek_filter_index(
    msg: ?[*]const u8,
    msg_len: u32,
    out_filter_index: ?*u32,
) callconv(.c) i32 {
    const out = out_filter_index orelse return 0;
    if (msg == null and msg_len != 0) return 0;
    if (msg_len == 0) return 0;
    const raw: u32 = @as(u32, msg.?[0]) & 0xf;
    out.* = if (raw > 7) 8 else raw;
    return 1;
}

pub export fn srsran_ofh_zig_uplane_peek_slot_symbol(
    msg: ?[*]const u8,
    msg_len: u32,
    nof_symbols: u32,
    nof_slots_per_subframe: u32,
    out_sfn: ?*u32,
    out_subframe: ?*u32,
    out_slot_id: ?*u32,
    out_symbol_id: ?*u32,
) callconv(.c) i32 {
    if (msg == null and msg_len != 0) return 0;
    if (msg_len < 4) return 0;
    const o_sfn = out_sfn orelse return 0;
    const o_subframe = out_subframe orelse return 0;
    const o_slot = out_slot_id orelse return 0;
    const o_symbol = out_symbol_id orelse return 0;
    const m = msg orelse return 0;
    const sfn: u32 = m[1];
    const subframe: u32 = m[2] >> 4;
    var slot_id: u32 = (@as(u32, m[2]) & 0xf) << 2;
    const symbol_id: u32 = m[3] & 0x3f;
    slot_id |= @as(u32, m[3]) >> 6;
    if (subframe >= 10) return 0;
    if (slot_id >= nof_slots_per_subframe) return 0;
    if (symbol_id >= nof_symbols) return 0;
    o_sfn.* = sfn;
    o_subframe.* = subframe;
    o_slot.* = slot_id;
    o_symbol.* = symbol_id;
    return 1;
}

pub export fn srsran_ofh_zig_uplane_fragment_next(
    start_prb: u32,
    nof_prbs: u32,
    prb_size: u32,
    frame_size: u32,
    next_prb: ?*u32,
    fragment_start_prb: ?*u32,
    fragment_nof_prbs: ?*u32,
) callconv(.c) i32 {
    const next = next_prb orelse return -1;
    const f_start = fragment_start_prb orelse return -1;
    const f_nof = fragment_nof_prbs orelse return -1;
    if (prb_size == 0) return -1;
    const current_next = next.*;
    if (current_next < start_prb) return -1;
    const consumed = current_next - start_prb;
    if (consumed > nof_prbs) return -1;
    if (frame_size < prb_size) {
        f_start.* = current_next;
        f_nof.* = 0;
        return 0;
    }
    const fit: u32 = frame_size / prb_size;
    f_start.* = current_next;
    const remaining: u32 = nof_prbs - consumed;
    if (fit >= remaining) {
        f_nof.* = remaining;
        next.* = current_next + remaining;
        return 1;
    }
    f_nof.* = fit;
    next.* = current_next + fit;
    return 0;
}

pub export fn srsran_ofh_zig_uplane_nof_segments(
    frame_size: u32,
    nof_prbs: u32,
    compr_type: u32,
    data_width: u32,
    headers_size: u32,
) callconv(.c) i32 {
    const prb_size = srsran_ofh_zig_prb_data_size(compr_type, data_width);
    if (prb_size <= 0) return -1;
    if (frame_size < headers_size) return -1;
    const data_bytes: u32 = frame_size - headers_size;
    const fit: u32 = data_bytes / @as(u32, @intCast(prb_size));
    if (fit == 0) return -1;
    const nf: f32 = @floatFromInt(nof_prbs);
    const ff: f32 = @floatFromInt(fit);
    const segments = @ceil(nf / ff);
    if (!(segments >= 0)) return -1;
    return @intFromFloat(segments);
}

pub export fn srsran_ofh_zig_sequence_id_update(
    counters: ?[*]u8,
    counters_len: u32,
    initialized: ?[*]u8,
    initialized_len: u32,
    eaxc: u32,
    seq_id: u32,
) callconv(.c) i32 {
    if (counters == null or initialized == null) return -32768;
    if (eaxc >= counters_len or eaxc >= initialized_len) return -32768;
    const ctr = counters.?;
    const init = initialized.?;
    const sid: u8 = @intCast(seq_id & 0xff);
    if (init[eaxc] == 0) {
        init[eaxc] = 1;
        ctr[eaxc] = sid;
        return 0;
    }
    const expected: u8 = ctr[eaxc] +% 1;
    if (sid == expected) {
        ctr[eaxc] = expected;
        return 0;
    }
    var a: i32 = @as(i32, sid) - @as(i32, expected);
    if (a >= 128) {
        a -= 256;
    } else if (a < -128) {
        a += 256;
    }
    if (a > 0) ctr[eaxc] = sid;
    return a;
}

pub export fn srsran_ofh_zig_rx_window_distance(lhs: u32, rhs: u32, wrap: u32) callconv(.c) i32 {
    if (wrap == 0) return 0;
    var a: i64 = @as(i64, lhs) - @as(i64, rhs);
    const wrap64: i64 = @intCast(wrap);
    if (a >= @divTrunc(wrap64, 2)) {
        a -= wrap64;
    } else if (a < -@divTrunc(wrap64, 2)) {
        a += wrap64;
    }
    return @intCast(a);
}

pub export fn srsran_ofh_zig_rx_window_classify(
    ota: u32,
    msg: u32,
    wrap: u32,
    sym_start: i32,
    sym_end: i32,
) callconv(.c) i32 {
    const diff = srsran_ofh_zig_rx_window_distance(ota, msg, wrap);
    if (diff > sym_end) return 2;
    if (diff < sym_start) return 1;
    return 0;
}

pub export fn srsran_ofh_zig_symbols_before_ota(
    nof_symbols_per_slot: u32,
    nof_slots_per_subframe: u32,
    processing_time_us: u32,
    sym_cp_dl_end: u32,
    sym_cp_ul_end: u32,
    sym_up_dl_end: u32,
) callconv(.c) i32 {
    if (nof_symbols_per_slot == 0 or nof_slots_per_subframe == 0) return -1;
    const per_subframe: f64 = @floatFromInt(nof_symbols_per_slot * nof_slots_per_subframe);
    const symbol_duration_ns: f64 = 1e6 / per_subframe;
    const duration_ns: f64 = @as(f64, @floatFromInt(processing_time_us)) * 1000.0;
    const ratio = duration_ns / symbol_duration_ns;
    if (!std.math.isFinite(ratio)) return -1;
    var processing_symbols: u32 = if (ratio <= 0) 0 else @intFromFloat(std.math.floor(ratio));
    if (processing_symbols < 1) processing_symbols = 1;
    const biggest = @max(sym_cp_dl_end, @max(sym_cp_ul_end, sym_up_dl_end));
    return @intCast(processing_symbols + biggest);
}

pub export fn srsran_ofh_zig_ru_ofh_validate_sector(
    compr_types: ?[*]const u32,
    compr_widths: ?[*]const u32,
    nof_compr: u32,
    eaxcs: ?[*]const u32,
    nof_eaxcs: u32,
    out_bad_value: ?*u32,
) callconv(.c) i32 {
    if (nof_compr != 0 and (compr_types == null or compr_widths == null)) return 4;
    if (nof_eaxcs != 0 and eaxcs == null) return 4;
    const out = out_bad_value orelse return 4;
    var i: u32 = 0;
    while (i < nof_compr) : (i += 1) {
        const ctype = compr_types.?[i];
        const width = compr_widths.?[i];
        if (ctype != 0 and ctype != 1) {
            out.* = ctype;
            return 1;
        }
        if (ctype == 1 and width != 8 and width != 9 and width != 12 and width != 14 and width != 16) {
            out.* = width;
            return 2;
        }
    }
    i = 0;
    while (i < nof_eaxcs) : (i += 1) {
        const eaxc = eaxcs.?[i];
        if (eaxc >= 32) {
            out.* = eaxc;
            return 3;
        }
    }
    return 0;
}
