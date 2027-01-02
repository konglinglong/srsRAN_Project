// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of M6 security, protocol and control-plane helpers.

const std = @import("std");
const HmacSha256 = std.crypto.auth.hmac.sha2.HmacSha256;

fn ptrSlice(ptr: ?[*]const u8, len: usize) ?[]const u8 {
    if (len == 0) return &[_]u8{};
    const p = ptr orelse return null;
    return p[0..len];
}

pub export fn srsran_proto_zig_security_select_algorithms(
    supported_int_opt: ?[*]const u8,
    supported_enc_opt: ?[*]const u8,
    pref_int_opt: ?[*]const u8,
    pref_ciph_opt: ?[*]const u8,
    out_integ_opt: ?*u32,
    out_ciph_opt: ?*u32,
) callconv(.c) c_int {
    const supp_int = supported_int_opt orelse return 1;
    const supp_enc = supported_enc_opt orelse return 1;
    const pref_int = pref_int_opt orelse return 1;
    const pref_ciph = pref_ciph_opt orelse return 1;
    const out_integ = out_integ_opt orelse return 1;
    const out_ciph = out_ciph_opt orelse return 1;

    var found_int = false;
    for (0..4) |i| {
        const algo: u32 = pref_int[i];
        if (algo == 0) break; // NIA0 selection is not allowed.
        if (algo <= 3 and supp_int[algo - 1] != 0) {
            out_integ.* = algo;
            found_int = true;
            break;
        }
    }
    if (!found_int) return 1;

    var found_ciph = false;
    for (0..4) |i| {
        const algo: u32 = pref_ciph[i];
        if (algo == 0) {
            out_ciph.* = 0;
            found_ciph = true;
            break;
        }
        if (algo <= 3 and supp_enc[algo - 1] != 0) {
            out_ciph.* = algo;
            found_ciph = true;
            break;
        }
    }
    if (!found_ciph) return 2;
    return 0;
}

fn genericKdfInternal(
    key_out: *[32]u8,
    key_in: *const [32]u8,
    fc: u8,
    p0: []const u8,
    p1: []const u8,
) bool {
    if (p0.len > 255 or p1.len > 255) return false;
    var s_buf: [2 + 255 + 2 + 255]u8 = undefined;
    var pos: usize = 0;
    s_buf[pos] = fc;
    pos += 1;
    @memcpy(s_buf[pos .. pos + p0.len], p0);
    pos += p0.len;
    s_buf[pos] = @intCast((p0.len >> 8) & 0xff);
    s_buf[pos + 1] = @intCast(p0.len & 0xff);
    pos += 2;
    @memcpy(s_buf[pos .. pos + p1.len], p1);
    pos += p1.len;
    s_buf[pos] = @intCast((p1.len >> 8) & 0xff);
    s_buf[pos + 1] = @intCast(p1.len & 0xff);
    pos += 2;
    HmacSha256.create(key_out, s_buf[0..pos], key_in);
    return true;
}

pub export fn srsran_proto_zig_security_generic_kdf(
    key_out_opt: ?[*]u8,
    key_in_opt: ?[*]const u8,
    fc: u32,
    p0_opt: ?[*]const u8,
    p0_len: usize,
    p1_opt: ?[*]const u8,
    p1_len: usize,
) callconv(.c) c_int {
    const key_out_ptr = key_out_opt orelse return -1;
    const key_in_ptr = key_in_opt orelse return -1;
    const p0 = ptrSlice(p0_opt, p0_len) orelse return -1;
    const p1 = ptrSlice(p1_opt, p1_len) orelse return -1;
    const key_in: *const [32]u8 = @ptrCast(key_in_ptr);
    var key_out: [32]u8 = undefined;
    if (!genericKdfInternal(&key_out, key_in, @intCast(fc & 0xff), p0, p1)) return -1;
    @memcpy(key_out_ptr[0..32], &key_out);
    return 0;
}

fn deriveAlgorithmKey(
    key_out: *[32]u8,
    key_in: *const [32]u8,
    distinguisher: u8,
    algorithm_id: u8,
) bool {
    const p0 = [_]u8{distinguisher};
    const p1 = [_]u8{algorithm_id};
    return genericKdfInternal(key_out, key_in, 0x69, &p0, &p1);
}

pub export fn srsran_proto_zig_security_generate_k_rrc(
    k_rrc_enc_opt: ?[*]u8,
    k_rrc_int_opt: ?[*]u8,
    k_gnb_opt: ?[*]const u8,
    enc_alg: u32,
    int_alg: u32,
) callconv(.c) c_int {
    const k_rrc_enc_ptr = k_rrc_enc_opt orelse return -1;
    const k_rrc_int_ptr = k_rrc_int_opt orelse return -1;
    const k_gnb_ptr = k_gnb_opt orelse return -1;
    const k_gnb: *const [32]u8 = @ptrCast(k_gnb_ptr);
    var enc: [32]u8 = undefined;
    var integ: [32]u8 = undefined;
    if (!deriveAlgorithmKey(&enc, k_gnb, 0x03, @intCast(enc_alg & 0xff))) return -1;
    if (!deriveAlgorithmKey(&integ, k_gnb, 0x04, @intCast(int_alg & 0xff))) return -1;
    @memcpy(k_rrc_enc_ptr[0..32], &enc);
    @memcpy(k_rrc_int_ptr[0..32], &integ);
    return 0;
}

pub export fn srsran_proto_zig_security_generate_k_up(
    k_up_enc_opt: ?[*]u8,
    k_up_int_opt: ?[*]u8,
    k_gnb_opt: ?[*]const u8,
    enc_alg: u32,
    int_alg: u32,
) callconv(.c) c_int {
    const k_up_enc_ptr = k_up_enc_opt orelse return -1;
    const k_up_int_ptr = k_up_int_opt orelse return -1;
    const k_gnb_ptr = k_gnb_opt orelse return -1;
    const k_gnb: *const [32]u8 = @ptrCast(k_gnb_ptr);
    var enc: [32]u8 = undefined;
    var integ: [32]u8 = undefined;
    if (!deriveAlgorithmKey(&enc, k_gnb, 0x05, @intCast(enc_alg & 0xff))) return -1;
    if (!deriveAlgorithmKey(&integ, k_gnb, 0x06, @intCast(int_alg & 0xff))) return -1;
    @memcpy(k_up_enc_ptr[0..32], &enc);
    @memcpy(k_up_int_ptr[0..32], &integ);
    return 0;
}

pub export fn srsran_proto_zig_security_generate_k_ng_ran_star(
    k_star_opt: ?[*]u8,
    k_opt: ?[*]const u8,
    target_pci: u32,
    target_ssb_arfcn: u32,
) callconv(.c) c_int {
    const k_star_ptr = k_star_opt orelse return -1;
    const k_ptr = k_opt orelse return -1;
    const k_in: *const [32]u8 = @ptrCast(k_ptr);
    const pci = [_]u8{ @intCast((target_pci >> 8) & 0xff), @intCast(target_pci & 0xff) };
    var arfcn_buf: [3]u8 = undefined;
    var arfcn_len: usize = 0;
    if (target_ssb_arfcn < (1 << 16)) {
        arfcn_buf[0] = @intCast((target_ssb_arfcn >> 8) & 0xff);
        arfcn_buf[1] = @intCast(target_ssb_arfcn & 0xff);
        arfcn_len = 2;
    } else if (target_ssb_arfcn < (1 << 24)) {
        arfcn_buf[0] = @intCast((target_ssb_arfcn >> 16) & 0xff);
        arfcn_buf[1] = @intCast((target_ssb_arfcn >> 8) & 0xff);
        arfcn_buf[2] = @intCast(target_ssb_arfcn & 0xff);
        arfcn_len = 3;
    } else {
        return -1;
    }
    var k_out: [32]u8 = undefined;
    if (!genericKdfInternal(&k_out, k_in, 0x70, &pci, arfcn_buf[0..arfcn_len])) return -1;
    @memcpy(k_star_ptr[0..32], &k_out);
    return 0;
}

pub export fn srsran_proto_zig_security_truncate_key(
    out_128_opt: ?[*]u8,
    key_256_opt: ?[*]const u8,
) callconv(.c) void {
    const out = out_128_opt orelse return;
    const in = key_256_opt orelse return;
    @memcpy(out[0..16], in[16..32]);
}

pub export fn srsran_proto_zig_security_nea2_nonce(
    out_opt: ?[*]u8,
    count: u32,
    bearer: u32,
    direction: u32,
) callconv(.c) void {
    const out = out_opt orelse return;
    var i: usize = 0;
    while (i < 16) : (i += 1) out[i] = 0;
    out[0] = @intCast((count >> 24) & 0xff);
    out[1] = @intCast((count >> 16) & 0xff);
    out[2] = @intCast((count >> 8) & 0xff);
    out[3] = @intCast(count & 0xff);
    out[4] = @intCast(((bearer & 0x1f) << 3) | ((direction & 0x01) << 2));
}

pub export fn srsran_proto_zig_security_nia2_derive_subkeys(
    l_opt: ?[*]const u8,
    k1_opt: ?[*]u8,
    k2_opt: ?[*]u8,
) callconv(.c) i32 {
    const l = l_opt orelse return -1;
    const k1 = k1_opt orelse return -1;
    const k2 = k2_opt orelse return -1;
    var i: usize = 0;
    while (i < 15) : (i += 1) {
        k1[i] = @intCast(((@as(u16, l[i]) << 1) | ((@as(u16, l[i + 1]) >> 7) & 1)) & 0xff);
    }
    k1[15] = @intCast((@as(u16, l[15]) << 1) & 0xff);
    if ((l[0] & 0x80) != 0) k1[15] ^= 0x87;
    i = 0;
    while (i < 15) : (i += 1) {
        k2[i] = @intCast(((@as(u16, k1[i]) << 1) | ((@as(u16, k1[i + 1]) >> 7) & 1)) & 0xff);
    }
    k2[15] = @intCast((@as(u16, k1[15]) << 1) & 0xff);
    if ((k1[0] & 0x80) != 0) k2[15] ^= 0x87;
    return 0;
}

pub export fn srsran_proto_zig_security_nia2_pad_info(
    len_bytes: u32,
    out_aligned: ?*u32,
    out_byte_offset: ?*u32,
    out_bit_mask: ?*u32,
) callconv(.c) i32 {
    const o_aligned = out_aligned orelse return -1;
    const o_byte = out_byte_offset orelse return -1;
    const o_mask = out_bit_mask orelse return -1;
    const pad_bits: u32 = @intCast((@as(u64, len_bytes) * 8 + 64) % 128);
    if (pad_bits == 0) {
        o_aligned.* = 1;
        o_byte.* = 0;
        o_mask.* = 0;
        return 0;
    }
    const p: u32 = (128 - pad_bits) - 1;
    o_aligned.* = 0;
    o_byte.* = 15 - (p / 8);
    o_mask.* = @as(u32, 1) << @intCast(p % 8);
    return 0;
}

comptime {
    _ = @import("security_zuc.zig");
    _ = @import("security_snow3g.zig");
    _ = @import("asn1_codec.zig");
    _ = @import("asn1_schema_pilot_generated.zig");
}

pub const srsran_proto_zig_asn1_bit_writer_init = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_writer_init;
pub const srsran_proto_zig_asn1_bit_writer_pack = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_writer_pack;
pub const srsran_proto_zig_asn1_bit_writer_pack_bytes = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_writer_pack_bytes;
pub const srsran_proto_zig_asn1_bit_writer_align = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_writer_align;
pub const srsran_proto_zig_asn1_bit_writer_distance_bytes = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_writer_distance_bytes;
pub const srsran_proto_zig_asn1_bit_writer_distance_bits = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_writer_distance_bits;
pub const srsran_proto_zig_asn1_bit_reader_init = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_reader_init;
pub const srsran_proto_zig_asn1_bit_reader_unpack = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_reader_unpack;
pub const srsran_proto_zig_asn1_bit_reader_unpack_bytes = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_reader_unpack_bytes;
pub const srsran_proto_zig_asn1_bit_reader_align = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_reader_align;
pub const srsran_proto_zig_asn1_bit_reader_advance_bits = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_reader_advance_bits;
pub const srsran_proto_zig_asn1_bit_reader_advance_bytes = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_reader_advance_bytes;
pub const srsran_proto_zig_asn1_bit_reader_distance = @import("asn1_codec.zig").srsran_proto_zig_asn1_bit_reader_distance;
pub const srsran_proto_zig_asn1_pack_constrained_whole_number = @import("asn1_codec.zig").srsran_proto_zig_asn1_pack_constrained_whole_number;
pub const srsran_proto_zig_asn1_unpack_constrained_whole_number = @import("asn1_codec.zig").srsran_proto_zig_asn1_unpack_constrained_whole_number;
pub const srsran_proto_zig_asn1_pack_norm_small_non_neg_whole_number = @import("asn1_codec.zig").srsran_proto_zig_asn1_pack_norm_small_non_neg_whole_number;
pub const srsran_proto_zig_asn1_unpack_norm_small_non_neg_whole_number = @import("asn1_codec.zig").srsran_proto_zig_asn1_unpack_norm_small_non_neg_whole_number;
pub const srsran_proto_zig_asn1_pack_unconstrained_whole_number = @import("asn1_codec.zig").srsran_proto_zig_asn1_pack_unconstrained_whole_number;
pub const srsran_proto_zig_asn1_unpack_unconstrained_whole_number = @import("asn1_codec.zig").srsran_proto_zig_asn1_unpack_unconstrained_whole_number;
pub const srsran_proto_zig_asn1_pack_length_determinant = @import("asn1_codec.zig").srsran_proto_zig_asn1_pack_length_determinant;
pub const srsran_proto_zig_asn1_unpack_length_determinant = @import("asn1_codec.zig").srsran_proto_zig_asn1_unpack_length_determinant;
pub const srsran_proto_zig_asn1_schema_ngap_cause_pack = @import("asn1_codec.zig").srsran_proto_zig_asn1_schema_ngap_cause_pack;
pub const srsran_proto_zig_asn1_schema_ngap_cause_unpack = @import("asn1_codec.zig").srsran_proto_zig_asn1_schema_ngap_cause_unpack;
pub const srsran_proto_zig_asn1_schema_e1ap_cause_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_e1ap_cause_pack;
pub const srsran_proto_zig_asn1_schema_e1ap_cause_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_e1ap_cause_unpack;
pub const srsran_proto_zig_asn1_schema_f1ap_cause_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_cause_pack;
pub const srsran_proto_zig_asn1_schema_f1ap_cause_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_cause_unpack;
pub const srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_pack;
pub const srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_unpack;
pub const srsran_proto_zig_asn1_schema_f1ap_nr_cgi_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_nr_cgi_pack;
pub const srsran_proto_zig_asn1_schema_f1ap_nr_cgi_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_nr_cgi_unpack;
pub const srsran_proto_zig_asn1_schema_e1ap_drb_failed_item_ng_ran_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_e1ap_drb_failed_item_ng_ran_pack;
pub const srsran_proto_zig_asn1_schema_e1ap_drb_failed_item_ng_ran_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_e1ap_drb_failed_item_ng_ran_unpack;
pub const srsran_proto_zig_asn1_schema_selftest_var_octs_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_var_octs_pack;
pub const srsran_proto_zig_asn1_schema_selftest_var_octs_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_var_octs_unpack;
pub const srsran_proto_zig_asn1_schema_selftest_var_bits_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_var_bits_pack;
pub const srsran_proto_zig_asn1_schema_selftest_var_bits_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_var_bits_unpack;
pub const srsran_proto_zig_asn1_schema_selftest_seqof_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_seqof_pack;
pub const srsran_proto_zig_asn1_schema_selftest_seqof_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_seqof_unpack;
pub const srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_pack;
pub const srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_unpack;
pub const srsran_proto_zig_asn1_schema_selftest_nested_leaf_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_nested_leaf_pack;
pub const srsran_proto_zig_asn1_schema_selftest_nested_leaf_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_nested_leaf_unpack;
pub const srsran_proto_zig_asn1_schema_selftest_nested_mid_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_nested_mid_pack;
pub const srsran_proto_zig_asn1_schema_selftest_nested_mid_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_nested_mid_unpack;
pub const srsran_proto_zig_asn1_schema_selftest_nested_root_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_nested_root_pack;
pub const srsran_proto_zig_asn1_schema_selftest_nested_root_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_nested_root_unpack;
pub const srsran_proto_zig_asn1_schema_selftest_top_container_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_top_container_pack;
pub const srsran_proto_zig_asn1_schema_selftest_top_container_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_selftest_top_container_unpack;
pub const srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_pack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_pack;
pub const srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_unpack = @import("asn1_schema_pilot_generated.zig").srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_unpack;
pub const srsran_proto_zig_s3g_initialize = @import("security_snow3g.zig").srsran_proto_zig_s3g_initialize;
pub const srsran_proto_zig_s3g_generate_keystream = @import("security_snow3g.zig").srsran_proto_zig_s3g_generate_keystream;
pub const srsran_proto_zig_s3g_f9 = @import("security_snow3g.zig").srsran_proto_zig_s3g_f9;
pub const srsran_proto_zig_zuc_initialize = @import("security_zuc.zig").srsran_proto_zig_zuc_initialize;
pub const srsran_proto_zig_zuc_generate_keystream = @import("security_zuc.zig").srsran_proto_zig_zuc_generate_keystream;

pub export fn srsran_proto_zig_security_integrity_action(algorithm: u32) callconv(.c) u32 {
    return switch (algorithm) {
        0 => 0,
        1 => 1,
        2 => 2,
        3 => 3,
        else => 4,
    };
}

pub export fn srsran_proto_zig_security_mac_equal(
    a_opt: ?[*]const u8,
    b_opt: ?[*]const u8,
    len: u32,
) callconv(.c) u32 {
    if (len == 0) return 1;
    const a = a_opt orelse return 0;
    const b = b_opt orelse return 0;
    const n: usize = @intCast(len);
    var i: usize = 0;
    while (i < n) : (i += 1) {
        if (a[i] != b[i]) return 0;
    }
    return 1;
}

pub export fn srsran_proto_zig_security_integrity_engine_kind(
    enabled: c_int,
    algorithm: u32,
    cmac_available: c_int,
) callconv(.c) u32 {
    if (enabled == 0) return 0;
    if (algorithm == 2) return if (cmac_available != 0) 2 else 3;
    return 1;
}

pub export fn srsran_proto_zig_security_ciphering_engine_kind(enabled: c_int, algorithm: u32) callconv(.c) u32 {
    if (enabled == 0) return 0;
    if (algorithm == 1) return 1;
    if (algorithm == 2) return 2;
    if (algorithm == 3) return 3;
    return 0;
}

pub export fn srsran_proto_zig_security_nia2_preamble(
    out_opt: ?[*]u8,
    count: u32,
    bearer: u32,
    direction: u32,
) callconv(.c) void {
    const out = out_opt orelse return;
    var i: usize = 0;
    while (i < 8) : (i += 1) out[i] = 0;
    out[0] = @intCast((count >> 24) & 0xff);
    out[1] = @intCast((count >> 16) & 0xff);
    out[2] = @intCast((count >> 8) & 0xff);
    out[3] = @intCast(count & 0xff);
    out[4] = @intCast((bearer << 3) | (direction << 2));
}

pub export fn srsran_proto_zig_security_zero_tail_byte(
    tail_opt: ?*u8,
    length_bits: u32,
) callconv(.c) void {
    const tail = tail_opt orelse return;
    const bits: u8 = @intCast((8 - (length_bits & 0x07)) & 0x07);
    tail.* &= @as(u8, 0xff) << @as(u3, @intCast(bits));
}

pub const NgapSetupItem = extern struct {
    pdu_session_id: u32,
    is_ipv4v6: u32,
    has_non_gbr_qos_flow: u32,
};
comptime {
    if (@sizeOf(NgapSetupItem) != 12) @compileError("unexpected NgapSetupItem size");
}

pub const NgapFailure = extern struct {
    pdu_session_id: u32,
    cause_code: u32,
};
comptime {
    if (@sizeOf(NgapFailure) != 8) @compileError("unexpected NgapFailure size");
}

fn failureIndex(failures: []const NgapFailure, count: usize, psi: u32) ?usize {
    for (failures[0..count], 0..) |f, i| {
        if (f.pdu_session_id == psi) return i;
    }
    return null;
}

fn appendFailure(
    failures_out: ?[*]NgapFailure,
    max_failures: usize,
    count: *usize,
    psi: u32,
    cause_code: u32,
) void {
    if (count.* >= max_failures) return;
    if (failures_out) |ptr| {
        ptr[count.*] = .{ .pdu_session_id = psi, .cause_code = cause_code };
    }
    count.* += 1;
}

pub export fn srsran_proto_zig_ngap_validate_setup_items(
    asn1_psis_opt: ?[*]const u32,
    asn1_count: usize,
    items_opt: ?[*]const NgapSetupItem,
    item_count: usize,
    ue_aggr_max_bit_rate_present: c_int,
    failures_opt: ?[*]NgapFailure,
    max_failures: usize,
) callconv(.c) usize {
    // The working storage is bounded to match the maximum number of NGAP PDU sessions (256).
    const max_items: usize = 256;
    var psis_buf: [max_items]u32 = undefined;
    var causes_buf: [max_items]u32 = undefined;
    var failed_count: usize = 0;

    // 1. Duplicate PDU Session IDs from the ASN.1 setup list.
    if (asn1_psis_opt) |asn1_psis| {
        const n = @min(asn1_count, max_items);
        for (0..n) |i| {
            const psi = asn1_psis[i];
            var seen_before = false;
            for (0..i) |j| {
                if (asn1_psis[j] == psi) {
                    seen_before = true;
                    break;
                }
            }
            if (seen_before) {
                var already_failed = false;
                for (0..failed_count) |k| {
                    if (psis_buf[k] == psi) {
                        already_failed = true;
                        break;
                    }
                }
                if (!already_failed and failed_count < max_items) {
                    psis_buf[failed_count] = psi;
                    causes_buf[failed_count] = 1;
                    failed_count += 1;
                }
            }
        }
    }

    // 2. Unsupported PDU session types.
    if (items_opt) |items| {
        const n = @min(item_count, max_items);
        for (0..n) |i| {
            if (items[i].is_ipv4v6 != 0) {
                const psi = items[i].pdu_session_id;
                if (!containsPsi(psis_buf[0..failed_count], psi) and failed_count < max_items) {
                    psis_buf[failed_count] = psi;
                    causes_buf[failed_count] = 2;
                    failed_count += 1;
                }
            }
        }

        // 3. Non-GBR QoS flow requires aggregate maximum bit rate.
        if (ue_aggr_max_bit_rate_present == 0) {
            for (0..n) |i| {
                const psi = items[i].pdu_session_id;
                if (containsPsi(psis_buf[0..failed_count], psi)) continue;
                if (items[i].has_non_gbr_qos_flow != 0) {
                    if (failed_count < max_items) {
                        psis_buf[failed_count] = psi;
                        causes_buf[failed_count] = 3;
                        failed_count += 1;
                    }
                }
            }
        }
    }

    const out_n = @min(failed_count, max_failures);
    if (failures_opt) |out| {
        for (0..out_n) |i| {
            out[i] = .{ .pdu_session_id = psis_buf[i], .cause_code = causes_buf[i] };
        }
    }
    return failed_count;
}

fn containsPsi(psis: []const u32, psi: u32) bool {
    for (psis) |p| {
        if (p == psi) return true;
    }
    return false;
}

pub export fn srsran_proto_zig_ngap_find_duplicate_psis(
    psis_opt: ?[*]const u32,
    count: usize,
    out_duplicates_opt: ?[*]u32,
    max_duplicates: usize,
) callconv(.c) usize {
    const psis = psis_opt orelse return 0;
    const out = out_duplicates_opt orelse return 0;
    var out_count: usize = 0;
    var i: usize = 0;
    while (i < count) : (i += 1) {
        const psi = psis[i];
        var seen_before = false;
        var j: usize = 0;
        while (j < i) : (j += 1) {
            if (psis[j] == psi) {
                seen_before = true;
                break;
            }
        }
        if (!seen_before) continue;
        var already = false;
        for (out[0..out_count]) |x| {
            if (x == psi) {
                already = true;
                break;
            }
        }
        if (!already) {
            if (out_count >= max_duplicates) break;
            out[out_count] = psi;
            out_count += 1;
        }
    }
    return out_count;
}

pub const ErrorIndicationIds = extern struct {
    transaction_id: u32,
    has_peer_id: u32,
    peer_id: u32,
    has_local_id: u32,
    local_id: u32,
};
comptime {
    if (@sizeOf(ErrorIndicationIds) != 20) @compileError("unexpected ErrorIndicationIds size");
}

pub export fn srsran_proto_zig_normalize_error_indication_ids(
    transaction_id: u32,
    peer_present: c_int,
    peer_id: u32,
    local_present: c_int,
    local_id: u32,
    out_opt: ?*ErrorIndicationIds,
) callconv(.c) void {
    const out = out_opt orelse return;
    out.* = .{
        .transaction_id = transaction_id & 0xff,
        .has_peer_id = if (peer_present != 0) 1 else 0,
        .peer_id = if (peer_present != 0) peer_id else 0,
        .has_local_id = if (local_present != 0) 1 else 0,
        .local_id = if (local_present != 0) local_id else 0,
    };
}

pub export fn srsran_proto_zig_e2sm_kpm_label_str(label: u32) callconv(.c) [*:0]const u8 {
    return switch (label) {
        0x00000001 => "NO_LABEL",
        0x00000002 => "PLMN_ID_LABEL",
        0x00000004 => "SLICE_ID_LABEL",
        0x00000008 => "FIVE_QI_LABEL",
        0x00000010 => "QFI_LABEL",
        0x00000020 => "QCI_LABEL",
        0x00000040 => "QCI_MAX_LABEL",
        0x00000080 => "QCI_MIN_LABEL",
        0x00000100 => "ARP_MAX_LABEL",
        0x00000200 => "ARP_MIN_LABEL",
        0x00000400 => "BITRATE_RANGE_LABEL",
        0x00000800 => "LAYER_MU_MIMO_LABEL",
        0x00001000 => "SUM_LABEL",
        0x00002000 => "DIST_BIN_X_LABEL",
        0x00004000 => "DIST_BIN_Y_LABEL",
        0x00008000 => "DIST_BIN_Z_LABEL",
        0x00010000 => "PRE_LABEL_OVERRIDE_LABEL",
        0x00020000 => "START_END_IND_LABEL",
        0x00040000 => "MIN_LABEL",
        0x00080000 => "MAX_LABEL",
        0x00100000 => "AVG_LABEL",
        0x00200000 => "SSB_IDX_LABEL",
        0x00400000 => "NON_GO_B_BFMODE_IDX_LABEL",
        0x00800000 => "MIMO_MODE_IDX_LABEL",
        0x001c1000 => "ALL_VALUE_TYPE_LABELS",
        0x00e3effe => "ALL_SUBCOUNTER_LABELS",
        0x00ffffff => "ALL_LABELS",
        else => "UNKNOWN_LABEL",
    };
}

pub export fn srsran_proto_zig_e2sm_kpm_scope_str(level: u32) callconv(.c) [*:0]const u8 {
    return switch (level) {
        0x01 => "E2_NODE_LEVEL",
        0x02 => "UE_LEVEL",
        0x04 => "QOS_FLOW_LEVEL",
        0x07 => "ALL_LEVELS",
        else => "UNKNOWN_LEVEL",
    };
}

pub export fn srsran_proto_zig_e2sm_kpm_label_from_presence(presence_mask: u32) callconv(.c) u32 {
    const priority_labels = [_]u32{
        0x00000001, // no_label
        0x00001000, // sum
        0x00040000, // min
        0x00080000, // max
        0x00100000, // avg
        0x00000002, // plmn_id
        0x00000004, // slice_id
        0x00000008, // five_qi
        0x00000010, // qfi
        0x00000020, // qci
        0x00000040, // qci_max
        0x00000080, // qci_min
        0x00000100, // arp_max
        0x00000200, // arp_min
        0x00000400, // bitrate_range
        0x00000800, // layer_mu_mimo
        0x00002000, // dist_bin_x
        0x00004000, // dist_bin_y
        0x00008000, // dist_bin_z
        0x00010000, // pre_label_override
        0x00020000, // start_end_ind
        0x00200000, // ssb_idx
        0x00400000, // non_go_b_bfmode_idx
        0x00800000, // mimo_mode_idx
    };
    for (priority_labels, 0..) |label, i| {
        if ((presence_mask & (@as(u32, 1) << @as(u5, @intCast(i)))) != 0) return label;
    }
    return 0x10000000; // UNKNOWN_LABEL
}

pub export fn srsran_proto_zig_rrc_validate_meas_quant_offset(
    has_rsrp: c_int,
    has_rsrq: c_int,
    has_sinr: c_int,
) callconv(.c) c_int {
    return if (has_rsrp != 0 or has_rsrq != 0 or has_sinr != 0) 1 else 0;
}

pub export fn srsran_proto_zig_rrc_amf_identifier_from_uint24(
    value: u32,
    amf_region_id: ?*u32,
    amf_set_id: ?*u32,
    amf_pointer: ?*u32,
) callconv(.c) void {
    const v = value & 0x00ffffff;
    if (amf_region_id) |p| p.* = (v >> 16) & 0xff;
    if (amf_set_id) |p| p.* = (v >> 6) & 0x3ff;
    if (amf_pointer) |p| p.* = v & 0x3f;
}

pub export fn srsran_proto_zig_rrc_combine_tmsi_parts(part1_39: u64, part2_9: u32) callconv(.c) u64 {
    return ((@as(u64, part2_9 & 0x1ff) << 39) | (part1_39 & 0x7fffffffff));
}

pub export fn srsran_proto_zig_allocate_drb_id(
    max_nof_drbs: u32,
    context_drbs_opt: ?[*]const u32,
    context_n: usize,
    config_drbs_opt: ?[*]const u32,
    config_n: usize,
    new_session_drbs_opt: ?[*]const u32,
    new_session_n: usize,
    dirty_mask: u32,
) callconv(.c) u32 {
    _ = max_nof_drbs;
    var id: u32 = 1;
    while (id <= 29) : (id += 1) {
        if (((dirty_mask >> @as(u5, @intCast(id - 1))) & 1) != 0) continue;
        var used = false;
        if (context_drbs_opt) |arr| {
            for (arr[0..context_n]) |x| {
                if (x == id) {
                    used = true;
                    break;
                }
            }
        }
        if (!used) if (config_drbs_opt) |arr| {
            for (arr[0..config_n]) |x| {
                if (x == id) {
                    used = true;
                    break;
                }
            }
        };
        if (!used) if (new_session_drbs_opt) |arr| {
            for (arr[0..new_session_n]) |x| {
                if (x == id) {
                    used = true;
                    break;
                }
            }
        };
        if (!used) return id;
    }
    return 0;
}

pub export fn srsran_proto_zig_get_dirty_drb_index(drb_id: u32, out_index: ?*u32) callconv(.c) c_int {
    if (drb_id == 0 or drb_id > 29) return -1;
    if (out_index) |p| p.* = drb_id - 1;
    return 0;
}

pub export fn srsran_proto_zig_serving_cell_meas_complete(
    has_pci: c_int,
    has_band: c_int,
    has_ssb_mtc: c_int,
    has_ssb_arfcn: c_int,
    has_ssb_scs: c_int,
    ssb_scs: u32,
) callconv(.c) c_int {
    if (has_pci == 0 or has_band == 0 or has_ssb_mtc == 0 or has_ssb_arfcn == 0 or has_ssb_scs == 0) return 0;
    return if (ssb_scs <= 4) 1 else 0; // kHz15..kHz240
}

pub export fn srsran_proto_zig_next_round_robin_index(next: ?*u32, gateway_count: u32) callconv(.c) u32 {
    const next_ptr = next orelse return 0;
    if (gateway_count == 0) return 0;
    const index = next_ptr.* % gateway_count;
    next_ptr.* +%= 1;
    return index;
}

pub export fn srsran_proto_zig_security_result_required(
    integrity_ind: u32,
    confidentiality_ind: u32,
) callconv(.c) c_int {
    return if (integrity_ind == 1 or confidentiality_ind == 1) 1 else 0;
}

pub const RetryDecision = extern struct {
    retry_required: u32,
    retry_no: u32,
    time_to_wait_sec: u32,
    reason: u32,
};
comptime {
    if (@sizeOf(RetryDecision) != 16) @compileError("unexpected RetryDecision size");
}

pub export fn srsran_proto_zig_ng_setup_retry_decision(
    successful: c_int,
    timeout_expired: c_int,
    failed: c_int,
    cause_type: u32,
    cause_value: u32,
    time_to_wait_present: u32,
    time_to_wait_value: u32,
    retry_no: u32,
    max_retries: u32,
    out_opt: ?*RetryDecision,
) callconv(.c) void {
    const out = out_opt orelse return;
    var d = RetryDecision{ .retry_required = 0, .retry_no = retry_no, .time_to_wait_sec = 0, .reason = 0 };
    if (successful != 0) {
        d.reason = 0; // success
        out.* = d;
        return;
    }
    if (timeout_expired != 0) {
        d.reason = 1; // timeout
        out.* = d;
        return;
    }
    if (failed == 0) {
        d.reason = 2; // no response
        out.* = d;
        return;
    }
    if (cause_type == 4 and cause_value == 4) { // cause_misc + unknown_plmn_or_sn_pn
        d.reason = 3; // misconfiguration
        out.* = d;
        return;
    }
    if (time_to_wait_present == 0) {
        d.reason = 4; // no wait time
        out.* = d;
        return;
    }
    if (retry_no >= max_retries) {
        d.reason = 5; // max retries
        d.retry_no = retry_no +% 1;
        out.* = d;
        return;
    }
    d.retry_required = 1;
    d.retry_no = retry_no + 1;
    d.time_to_wait_sec = time_to_wait_value;
    d.reason = 6; // retry
    out.* = d;
}

pub export fn srsran_proto_zig_protocol_outcome_valid(
    is_success: u32,
    type_value: u32,
    expected_success_type: u32,
    expected_fail_type: u32,
) callconv(.c) c_int {
    if (is_success != 0) return if (type_value == expected_success_type) 1 else 0;
    return if (type_value == expected_fail_type) 1 else 0;
}

pub export fn srsran_proto_zig_setup_retry_decision(
    aborted: c_int,
    has_value: c_int,
    type_value: u32,
    expected_success_type: u32,
    expected_fail_type: u32,
    time_to_wait_present: u32,
    time_to_wait_value: u32,
    retry_no: u32,
    max_retries: u32,
    out_opt: ?*RetryDecision,
) callconv(.c) void {
    _ = expected_success_type;
    const out = out_opt orelse return;
    var d = RetryDecision{ .retry_required = 0, .retry_no = retry_no, .time_to_wait_sec = 0, .reason = 0 };
    if (aborted != 0) {
        d.reason = 1; // timeout/cancel
        out.* = d;
        return;
    }
    if (has_value != 0) {
        d.reason = 0; // success
        out.* = d;
        return;
    }
    if (type_value != expected_fail_type) {
        d.reason = 2; // invalid response type
        out.* = d;
        return;
    }
    if (time_to_wait_present == 0) {
        d.reason = 4; // no wait time
        out.* = d;
        return;
    }
    if (retry_no >= max_retries) {
        d.reason = 5; // max retries
        d.retry_no = retry_no +% 1;
        out.* = d;
        return;
    }
    d.retry_required = 1;
    d.retry_no = retry_no + 1;
    d.time_to_wait_sec = time_to_wait_value;
    d.reason = 6; // retry
    out.* = d;
}

pub export fn srsran_proto_zig_e2_setup_retry_decision(
    aborted: c_int,
    has_value: c_int,
    error_type_value: u32,
    expected_fail_type: u32,
    retry_no: u32,
    max_retries: u32,
    out_opt: ?*RetryDecision,
) callconv(.c) void {
    const out = out_opt orelse return;
    var d = RetryDecision{ .retry_required = 0, .retry_no = retry_no, .time_to_wait_sec = 0, .reason = 0 };
    if (aborted != 0) {
        d.reason = 1;
        out.* = d;
        return;
    }
    if (has_value != 0) {
        d.reason = 0;
        out.* = d;
        return;
    }
    if (error_type_value == expected_fail_type) {
        d.reason = 2;
        out.* = d;
        return;
    }
    if (retry_no >= max_retries) {
        d.reason = 5;
        d.retry_no = retry_no +% 1;
        out.* = d;
        return;
    }
    d.retry_required = 1;
    d.retry_no = retry_no + 1;
    d.reason = 6;
    out.* = d;
}

pub export fn srsran_proto_zig_rrc_setup_complete_validate(
    is_c1: u32,
    is_setup_complete: u32,
    sel_plmn_id: u32,
    plmn_list_size: u32,
) callconv(.c) u32 {
    if (is_c1 == 0 or is_setup_complete == 0) return 2;
    if (sel_plmn_id == 0 or sel_plmn_id > plmn_list_size) return 3;
    return 0;
}

pub export fn srsran_proto_zig_rrc_can_reconfigure(rrc_state: u32) callconv(.c) c_int {
    return if (rrc_state == 1) 1 else 0; // rrc_state::connected == 1
}

pub export fn srsran_proto_zig_f1ap_requires_ue_ran_config_update(
    srbs_present: c_int,
    drbs_present: c_int,
    scells_present: c_int,
) callconv(.c) u32 {
    return if (srbs_present != 0 or drbs_present != 0 or scells_present != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_validate_drb_to_be_setup_item(ie_exts_present: c_int) callconv(.c) c_int {
    return if (ie_exts_present != 0) 0 else -1;
}

pub export fn srsran_proto_zig_rrc_reest_accept_reason(
    force_fallback: u32,
    reest_cause_is_recfg_fail: u32,
    old_ue_found: u32,
    reest_ongoing: u32,
    fully_attached: u32,
) callconv(.c) u32 {
    if (force_fallback != 0) return 1;
    if (reest_cause_is_recfg_fail != 0) return 2;
    if (old_ue_found == 0) return 3;
    if (reest_ongoing != 0) return 4;
    if (fully_attached == 0) return 5;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_pdu_session_setup_decision(
    request_valid: u32,
    has_setup_items: u32,
    initial_context_creation: u32,
) callconv(.c) u32 {
    if (request_valid == 0) return 1;
    if (has_setup_items == 0) return 2;
    return if (initial_context_creation != 0) 3 else 4;
}

pub export fn srsran_proto_zig_cu_up_qos_flow_setup_decision(
    already_mapped: u32,
    same_five_qi: u32,
) callconv(.c) u32 {
    if (already_mapped != 0) return 2; // multiple_qos_flow_id_instances
    if (same_five_qi == 0) return 3; // not_supported_5qi_value
    return 1; // success
}

pub export fn srsran_proto_zig_cu_up_drb_setup_precheck(
    flow_count: u32,
    has_five_qi_config: u32,
) callconv(.c) u32 {
    if (flow_count == 0) return 1; // empty QoS flow list
    if (has_five_qi_config == 0) return 2; // 5QI not supported
    return 0;
}

pub export fn srsran_proto_zig_rrc_map_security_algorithm(algo: u32, is_integrity: u32) callconv(.c) u32 {
    _ = is_integrity;
    if (algo > 3) return 0xffffffff;
    return algo; // srsran NEA/NIA values match ASN.1 nea0..3 / nia0..3 values.
}

pub export fn srsran_proto_zig_rrc_map_sdap_hdr(hdr_cfg: u32) callconv(.c) u32 {
    return if (hdr_cfg == 1) 1 else 0; // absent=1, present=0
}

pub export fn srsran_proto_zig_rrc_map_establishment_cause(asn1_cause: u32) callconv(.c) u32 {
    return if (asn1_cause <= 9) asn1_cause else 10; // 10 = unknown
}

pub export fn srsran_proto_zig_cu_cp_handover_setup_response_reason(
    ue_valid: u32,
    srbs_failed_empty: u32,
    drbs_failed_empty: u32,
    has_crnti: u32,
) callconv(.c) u32 {
    if (ue_valid == 0) return 1;
    if (srbs_failed_empty == 0) return 2;
    if (drbs_failed_empty == 0) return 3;
    if (has_crnti == 0) return 4;
    return 0;
}

pub const CuCpSessionValidationItem = extern struct {
    session_exists: u32,
    add_flow_5qi_all_valid: u32,
    release_flow_missing: u32,
    release_flow_count: u32,
};
comptime {
    if (@sizeOf(CuCpSessionValidationItem) != 16) @compileError("unexpected CuCpSessionValidationItem size");
}

pub export fn srsran_proto_zig_cu_cp_validate_setup_items(
    items_opt: ?[*]const CuCpSessionValidationItem,
    count: usize,
) callconv(.c) u32 {
    if (count == 0) return 1;
    const items = items_opt orelse return 1;
    for (items[0..count]) |item| {
        if (item.session_exists != 0) return 2;
        if (item.add_flow_5qi_all_valid == 0) return 3;
    }
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_validate_modify_items(
    items_opt: ?[*]const CuCpSessionValidationItem,
    count: usize,
    context_qos_flow_count: u32,
) callconv(.c) u32 {
    if (count == 0) return 1;
    const items = items_opt orelse return 1;
    for (items[0..count]) |item| {
        if (item.session_exists == 0) return 2;
        if (item.add_flow_5qi_all_valid == 0) return 3;
        if (item.release_flow_missing != 0) return 4;
        if (item.release_flow_count >= context_qos_flow_count) return 5;
    }
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_validate_release_items(
    items_opt: ?[*]const CuCpSessionValidationItem,
    count: usize,
) callconv(.c) u32 {
    if (count == 0) return 1;
    const items = items_opt orelse return 1;
    for (items[0..count]) |item| {
        if (item.session_exists == 0) return 2;
    }
    return 0;
}

pub export fn srsran_proto_zig_rrc_subcarrier_spacing_from_asn1(asn1_value: u32) callconv(.c) u32 {
    if (asn1_value <= 4) return asn1_value; // kHz15..kHz240
    return 5; // invalid
}

pub export fn srsran_proto_zig_rrc_subcarrier_spacing_to_asn1(scs_value: u32) callconv(.c) u32 {
    if (scs_value <= 4) return scs_value;
    return 8; // nulltype in ASN.1 subcarrier_spacing_opts
}

pub export fn srsran_proto_zig_f1ap_rlc_mode_from_asn1(asn1_value: u32) callconv(.c) u32 {
    return switch (asn1_value) {
        0 => 4, // rlc_am -> am
        1 => 1, // rlc_um_bidirectional -> um_bidir
        2 => 2, // rlc_um_unidirectional_ul -> um_unidir_ul
        3 => 3, // rlc_um_unidirectional_dl -> um_unidir_dl
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_f1ap_rlc_mode_to_asn1(mode_value: u32) callconv(.c) u32 {
    return switch (mode_value) {
        4 => 0, // am -> rlc_am
        1 => 1, // um_bidir -> rlc_um_bidirectional
        2 => 2, // um_unidir_ul -> rlc_um_unidirectional_ul
        3 => 3, // um_unidir_dl -> rlc_um_unidirectional_dl
        else => 4, // nulltype
    };
}

pub export fn srsran_proto_zig_f1ap_pdcp_sn_from_asn1(asn1_value: u32) callconv(.c) u32 {
    return switch (asn1_value) {
        0 => 12,
        1 => 18,
        else => 19, // pdcp_sn_size::invalid
    };
}

pub export fn srsran_proto_zig_f1ap_pdcp_sn_to_asn1(sn_value: u32) callconv(.c) u32 {
    return switch (sn_value) {
        12 => 0,
        18 => 1,
        else => 2, // nulltype
    };
}

pub export fn srsran_proto_zig_f1ap_cause_normalize(
    asn1_tag: u32,
    value: u32,
    out_value_opt: ?*u32,
) callconv(.c) u32 {
    if (asn1_tag > 3) return 0xffffffff;
    if (out_value_opt) |p| p.* = value;
    return asn1_tag; // 0 radio_network, 1 transport, 2 protocol, 3 misc
}

pub export fn srsran_proto_zig_e1ap_validate_cu_up_modification_request(
    has_sys_mod_request: c_int,
    type_is_ng_ran: c_int,
) callconv(.c) c_int {
    if (has_sys_mod_request != 0 and type_is_ng_ran == 0) return 0;
    return 1;
}

pub export fn srsran_proto_zig_e2_ric_control_response_action(
    ack_request_present: c_int,
    ack_request: c_int,
    e2_success: c_int,
) callconv(.c) u32 {
    if (ack_request_present == 0 or ack_request == 0) return 0;
    return if (e2_success != 0) 1 else 2;
}

pub export fn srsran_proto_zig_cu_up_pdu_session_setup_precheck(
    already_exists: u32,
    session_count: u32,
    max_sessions: u32,
) callconv(.c) u32 {
    if (already_exists != 0) return 1;
    if (session_count >= max_sessions) return 2;
    return 0;
}

pub export fn srsran_proto_zig_allocate_wrapped_id(
    next: u32,
    min_id: u32,
    max_id: u32,
    used_ids_opt: ?[*]const u32,
    used_count: usize,
    out_id_opt: ?*u32,
    out_next_opt: ?*u32,
) callconv(.c) c_int {
    if (min_id > max_id) return 0;
    const out_id = out_id_opt orelse return 0;
    const out_next = out_next_opt orelse return 0;
    const used: []const u32 = if (used_count == 0) &[_]u32{} else (used_ids_opt orelse return 0)[0..used_count];
    const range: u64 = @as(u64, max_id) - @as(u64, min_id) + 1;
    var candidate: u32 = if (next < min_id or next > max_id) min_id else next;
    const max_attempts: u64 = @min(range, @as(u64, used_count) + 1);
    var attempt: u64 = 0;
    while (attempt < max_attempts) : (attempt += 1) {
        var in_use = false;
        for (used) |x| {
            if (x == candidate) {
                in_use = true;
                break;
            }
        }
        if (!in_use) {
            out_id.* = candidate;
            out_next.* = if (candidate == max_id) min_id else candidate + 1;
            return 1;
        }
        candidate = if (candidate == max_id) min_id else candidate + 1;
    }
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_plan_drb_ids(
    existing_drb_count: u32,
    max_nof_drbs: u32,
    context_drbs_opt: ?[*]const u32,
    context_count: usize,
    config_drbs_opt: ?[*]const u32,
    config_count: usize,
    new_session_drbs_opt: ?[*]const u32,
    new_session_count: usize,
    dirty_mask: u32,
    flow_count: usize,
    out_ids_opt: ?[*]u32,
) callconv(.c) usize {
    const out = out_ids_opt orelse return 0;
    if (flow_count == 0) return 0;
    if (existing_drb_count >= max_nof_drbs) {
        for (0..flow_count) |i| out[i] = 0;
        return flow_count;
    }
    const context_drbs: []const u32 = if (context_count == 0) &[_]u32{} else if (context_drbs_opt) |p| p[0..context_count] else return 0;
    const config_drbs: []const u32 = if (config_count == 0) &[_]u32{} else if (config_drbs_opt) |p| p[0..config_count] else return 0;
    const new_session_drbs: []const u32 = if (new_session_count == 0) &[_]u32{} else if (new_session_drbs_opt) |p| p[0..new_session_count] else return 0;
    for (0..flow_count) |i| {
        var assigned: u32 = 0;
        var id: u32 = 1;
        while (id <= 29) : (id += 1) {
            if (((dirty_mask >> @as(u5, @intCast(id - 1))) & 1) != 0) continue;
            var used = false;
            for (context_drbs) |x| {
                if (x == id) {
                    used = true;
                    break;
                }
            }
            if (!used) for (config_drbs) |x| {
                if (x == id) {
                    used = true;
                    break;
                }
            };
            if (!used) for (new_session_drbs) |x| {
                if (x == id) {
                    used = true;
                    break;
                }
            };
            if (!used) for (out[0..i]) |x| {
                if (x == id) {
                    used = true;
                    break;
                }
            };
            if (!used) {
                assigned = id;
                break;
            }
        }
        out[i] = assigned;
    }
    return flow_count;
}

pub export fn srsran_proto_zig_classify_outcome(
    aborted: c_int,
    has_value: c_int,
    type_value: u32,
    expected_success: u32,
    expected_fail: u32,
) callconv(.c) u32 {
    if (aborted != 0) return 0;
    if (has_value != 0) return if (type_value == expected_success) 1 else 3;
    return if (type_value == expected_fail) 2 else 3;
}

pub export fn srsran_proto_zig_rrc_tmsi_value_decision(
    has_tmsi_value: c_int,
    is_full_tmsi: c_int,
    has_setup_part1: c_int,
) callconv(.c) u32 {
    if (has_tmsi_value == 0) return 0;
    if (is_full_tmsi != 0) return 1;
    if (has_setup_part1 != 0) return 2;
    return 3;
}

pub export fn srsran_proto_zig_rrc_report_interv_to_asn1(report_interv_ms: u32) callconv(.c) u32 {
    return switch (report_interv_ms) {
        120 => 0,
        240 => 1,
        480 => 2,
        640 => 3,
        1024 => 4,
        2048 => 5,
        5120 => 6,
        10240 => 7,
        20480 => 8,
        40960 => 9,
        60000 => 10,
        360000 => 11,
        720000 => 12,
        1800000 => 13,
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_rrc_ssb_mtc_periodicity_to_asn1(periodicity_sf: u32) callconv(.c) u32 {
    return switch (periodicity_sf) {
        5 => 0,
        10 => 1,
        20 => 2,
        40 => 3,
        80 => 4,
        160 => 5,
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_rrc_ssb_mtc_periodicity_from_asn1(asn1_tag: u32) callconv(.c) u32 {
    return switch (asn1_tag) {
        0 => 5,
        1 => 10,
        2 => 20,
        3 => 40,
        4 => 80,
        5 => 160,
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_e1ap_validate_cu_up_setup_request(
    is_ng_ran: c_int,
    ue_dl_ambr: u64,
    activity_level: u32,
    ue_inactivity_timer_present: c_int,
) callconv(.c) u32 {
    if (is_ng_ran == 0) return 1;
    if (ue_dl_ambr == 0) return 2;
    if (activity_level != 2) return 3;
    if (ue_inactivity_timer_present == 0) return 4;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_cu_ue_context_rrc_creation_decision(
    setup_success: c_int,
    ue_index_valid: c_int,
    c_rnti_present: c_int,
) callconv(.c) u32 {
    if (setup_success == 0 or ue_index_valid == 0) return 0;
    return if (c_rnti_present != 0) 2 else 1;
}

pub export fn srsran_proto_zig_e1ap_map_security_algorithm(algo: u32, is_integrity: c_int) callconv(.c) u32 {
    _ = is_integrity;
    return if (algo <= 3) algo else 0xffffffff;
}

pub export fn srsran_proto_zig_e1ap_rlc_mode_to_asn1(mode_value: u32) callconv(.c) u32 {
    return switch (mode_value) {
        0 => 2, // UM -> RLC-UM-bidirectional
        1 => 1, // AM -> RLC-AM
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_e1ap_rlc_mode_from_asn1(asn1_value: u32) callconv(.c) u32 {
    return switch (asn1_value) {
        1 => 1, // RLC-AM
        2, 3, 4 => 0, // UM variants -> UM
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_e1ap_pdcp_sn_to_asn1(sn_bits: u32) callconv(.c) u32 {
    return switch (sn_bits) {
        12 => 0,
        18 => 1,
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_e1ap_pdcp_sn_from_asn1(asn1_value: u32) callconv(.c) u32 {
    return switch (asn1_value) {
        0 => 12,
        1 => 18,
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_e1ap_discard_timer_to_asn1(timer_ms: i32) callconv(.c) u32 {
    return switch (timer_ms) {
        10 => 0,
        20 => 1,
        30 => 2,
        40 => 3,
        50 => 4,
        60 => 5,
        75 => 6,
        100 => 7,
        150 => 8,
        200 => 9,
        250 => 10,
        300 => 11,
        500 => 12,
        750 => 13,
        1500 => 14,
        -1 => 15,
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_e1ap_discard_timer_from_asn1(asn1_value: u32, out_timer_ms_opt: ?*i32) callconv(.c) c_int {
    const out = out_timer_ms_opt orelse return 0;
    out.* = switch (asn1_value) {
        0 => 10,
        1 => 20,
        2 => 30,
        3 => 40,
        4 => 50,
        5 => 60,
        6 => 75,
        7 => 100,
        8 => 150,
        9 => 200,
        10 => 250,
        11 => 300,
        12 => 500,
        13 => 750,
        14 => 1500,
        15 => -1,
        else => return 0,
    };
    return 1;
}

pub export fn srsran_proto_zig_e1ap_t_reordering_to_asn1(timer_ms: i32) callconv(.c) u32 {
    return switch (timer_ms) {
        0 => 0,
        1 => 1,
        2 => 2,
        4 => 3,
        5 => 4,
        8 => 5,
        10 => 6,
        15 => 7,
        20 => 8,
        30 => 9,
        40 => 10,
        50 => 11,
        60 => 12,
        80 => 13,
        100 => 14,
        120 => 15,
        140 => 16,
        160 => 17,
        180 => 18,
        200 => 19,
        220 => 20,
        240 => 21,
        260 => 22,
        280 => 23,
        300 => 24,
        500 => 25,
        750 => 26,
        1000 => 27,
        1250 => 28,
        1500 => 29,
        1750 => 30,
        2000 => 31,
        2250 => 32,
        2500 => 33,
        2750 => 34,
        3000 => 35,
        -1 => 0xfffffffe, // infinity maps to ASN.1 nulltype in existing adapter
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_e1ap_t_reordering_from_asn1(asn1_value: u32, out_timer_ms_opt: ?*i32) callconv(.c) c_int {
    const out = out_timer_ms_opt orelse return 0;
    out.* = switch (asn1_value) {
        0 => 0,
        1 => 1,
        2 => 2,
        3 => 4,
        4 => 5,
        5 => 8,
        6 => 10,
        7 => 15,
        8 => 20,
        9 => 30,
        10 => 40,
        11 => 50,
        12 => 60,
        13 => 80,
        14 => 100,
        15 => 120,
        16 => 140,
        17 => 160,
        18 => 180,
        19 => 200,
        20 => 220,
        21 => 240,
        22 => 260,
        23 => 280,
        24 => 300,
        25 => 500,
        26 => 750,
        27 => 1000,
        28 => 1250,
        29 => 1500,
        30 => 1750,
        31 => 2000,
        32 => 2250,
        33 => 2500,
        34 => 2750,
        35 => 3000,
        else => return 0,
    };
    return 1;
}

pub export fn srsran_proto_zig_e1ap_activity_level_from_asn1(asn1_value: u32) callconv(.c) u32 {
    return switch (asn1_value) {
        0 => 2, // drb
        1 => 1, // pdu_session
        2 => 0, // ue
        else => 3, // invalid
    };
}

pub export fn srsran_proto_zig_e1ap_pdu_session_type_from_asn1(asn1_value: u32) callconv(.c) u32 {
    return if (asn1_value <= 3) asn1_value else 0xffffffff;
}

pub export fn srsran_proto_zig_e1ap_sdap_hdr_to_asn1(cfg_value: u32) callconv(.c) u32 {
    return if (cfg_value <= 1) cfg_value else 0xffffffff;
}

pub export fn srsran_proto_zig_e1ap_sdap_hdr_from_asn1(asn1_value: u32) callconv(.c) u32 {
    return if (asn1_value <= 1) asn1_value else 0xffffffff;
}

pub export fn srsran_proto_zig_cu_cp_validate_intra_cu_ho_request(
    target_pci_valid: c_int,
    target_du_valid: c_int,
    source_ue_valid: c_int,
    source_ue_found: c_int,
) callconv(.c) u32 {
    if (target_pci_valid == 0) return 1;
    if (target_du_valid == 0) return 2;
    if (source_ue_valid == 0) return 3;
    if (source_ue_found == 0) return 4;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_validate_e1ap_drb_modification(
    flow_failed_count: u32,
    ul_up_transport_count: u32,
) callconv(.c) u32 {
    if (flow_failed_count != 0) return 1;
    if (ul_up_transport_count != 1) return 2;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_validate_setup_request(
    has_gnb_du_name: c_int,
    served_cells_list_present: c_int,
    served_cells_count: u32,
) callconv(.c) u32 {
    if (has_gnb_du_name == 0) return 1;
    if (served_cells_list_present == 0 or served_cells_count == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_du_ue_context_mod_response_presence(
    drbs_setup_count: u32,
    drbs_failed_setup_count: u32,
    drbs_modified_count: u32,
    drbs_failed_mod_count: u32,
    cell_group_cfg_present: c_int,
    meas_gap_cfg_present: c_int,
    full_cfg_present: c_int,
    serving_cell_mo_list_present: c_int,
) callconv(.c) u32 {
    var mask: u32 = 0;
    if (drbs_setup_count != 0) mask |= 1 << 0;
    if (drbs_failed_setup_count != 0) mask |= 1 << 1;
    if (drbs_modified_count != 0) mask |= 1 << 2;
    if (drbs_failed_mod_count != 0) mask |= 1 << 3;
    if (cell_group_cfg_present != 0 or meas_gap_cfg_present != 0) mask |= 1 << 4;
    if (full_cfg_present != 0) mask |= 1 << 5;
    if (serving_cell_mo_list_present != 0) mask |= 1 << 6;
    return mask;
}

pub export fn srsran_proto_zig_e1ap_pdu_session_type_to_asn1(common_type: u32) callconv(.c) u32 {
    return if (common_type <= 3) common_type else 3;
}

pub export fn srsran_proto_zig_e1ap_cause_normalize(
    asn1_tag: u32,
    value: u32,
    out_value_opt: ?*u32,
) callconv(.c) u32 {
    return srsran_proto_zig_f1ap_cause_normalize(asn1_tag, value, out_value_opt);
}

pub export fn srsran_proto_zig_rrc_nr_rs_type_to_asn1(rs_type: u32) callconv(.c) u32 {
    return if (rs_type <= 1) rs_type else 0xffffffff;
}

pub export fn srsran_proto_zig_f1ap_validate_ue_context_release_complete(
    transaction_success: c_int,
    expected_du_id_present: c_int,
    expected_du_id: u32,
    received_du_id: u32,
) callconv(.c) u32 {
    if (transaction_success == 0) return 2;
    if (expected_du_id_present == 0 or received_du_id != expected_du_id) return 1;
    return 0;
}

pub export fn srsran_proto_zig_e2sm_kpm_no_meas_record_action(ues_empty: c_int, value_type: u32) callconv(.c) u32 {
    if (ues_empty == 0) return 0;
    return switch (value_type) {
        0 => 1, // integer
        1 => 2, // real
        3 => 3, // not_satisfied
        else => 4, // no_value
    };
}

pub const srsran_proto_zig_cu_cp_security_setup_decision = extern struct {
    integrity_enabled: u32,
    ciphering_enabled: u32,
    use_ngap_result: u32,
    missing_security_result: u32,
};

pub export fn srsran_proto_zig_cu_cp_compute_security_setup_decision(
    has_ngap_security_ind: c_int,
    ngap_integrity_ind: u32,
    ngap_confidentiality_ind: u32,
    default_integrity_ind: u32,
    default_confidentiality_ind: u32,
    has_e1ap_security_result: c_int,
    e1ap_integrity_result: u32,
    e1ap_confidentiality_result: u32,
    out_opt: ?*srsran_proto_zig_cu_cp_security_setup_decision,
) callconv(.c) void {
    const out = out_opt orelse return;
    out.* = .{ .integrity_enabled = 0, .ciphering_enabled = 0, .use_ngap_result = 0, .missing_security_result = 0 };
    const use_ngap = has_ngap_security_ind != 0;
    const integrity_ind = if (use_ngap) ngap_integrity_ind else default_integrity_ind;
    const confidentiality_ind = if (use_ngap) ngap_confidentiality_ind else default_confidentiality_ind;
    const result_required = integrity_ind == 1 or confidentiality_ind == 1;
    if (result_required) {
        if (has_e1ap_security_result == 0) {
            out.missing_security_result = 1;
            return;
        }
        out.integrity_enabled = if (e1ap_integrity_result == 0) 1 else 0;
        out.ciphering_enabled = if (e1ap_confidentiality_result == 0) 1 else 0;
        out.use_ngap_result = if (use_ngap) 1 else 0;
    } else {
        out.integrity_enabled = if (integrity_ind == 0) 1 else 0;
        out.ciphering_enabled = if (confidentiality_ind == 0) 1 else 0;
    }
}

pub export fn srsran_proto_zig_cu_cp_validate_meas_neighbor(neighbor_exists: c_int, neighbor_complete: c_int) callconv(.c) c_int {
    if (neighbor_exists == 0) return 1;
    if (neighbor_complete == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_find_strongest_neighbor(
    has_serving_rsrp: c_int,
    serving_rsrp: u32,
    neighbor_has_rsrp_opt: ?[*]const u32,
    neighbor_rsrp_opt: ?[*]const u32,
    neighbor_has_pci_opt: ?[*]const u32,
    neighbor_pci_opt: ?[*]const u32,
    neighbor_count: usize,
    rsrp_offset: u32,
    out_pci_opt: ?*u32,
    out_max_rsrp_opt: ?*u32,
) callconv(.c) c_int {
    const out_pci = out_pci_opt orelse return 0;
    const out_max = out_max_rsrp_opt orelse return 0;
    if (has_serving_rsrp == 0) return 0;
    if (neighbor_count == 0) return 0;
    const has_rsrp = neighbor_has_rsrp_opt orelse return 0;
    const rsrp = neighbor_rsrp_opt orelse return 0;
    const has_pci = neighbor_has_pci_opt orelse return 0;
    const pci = neighbor_pci_opt orelse return 0;
    var max_rsrp = serving_rsrp;
    var found: c_int = 0;
    var strongest_pci: u32 = 0;
    for (0..neighbor_count) |i| {
        if (has_rsrp[i] == 0) continue;
        if (rsrp[i] > max_rsrp +| rsrp_offset) {
            max_rsrp = rsrp[i];
            if (has_pci[i] != 0) {
                strongest_pci = pci[i];
                found = 1;
            } else {
                strongest_pci = 0;
                found = 0;
            }
        }
    }
    if (found != 0) {
        out_pci.* = strongest_pci;
        out_max.* = max_rsrp;
    }
    return found;
}

pub export fn srsran_proto_zig_cu_cp_validate_du_cell_config(has_tac: c_int, has_sys_info: c_int) callconv(.c) u32 {
    if (has_tac == 0) return 1;
    if (has_sys_info == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_validate_add_ue(
    du_index_valid: c_int,
    has_du_id: c_int,
    du_id_valid: c_int,
    has_pci: c_int,
    pci_valid: c_int,
    has_rnti: c_int,
    rnti_valid: c_int,
    has_pcell_index: c_int,
    pcell_index_valid: c_int,
    ue_count: u32,
    max_nof_ues: u32,
) callconv(.c) u32 {
    if (du_index_valid == 0) return 1;
    if (has_du_id != 0 and du_id_valid == 0) return 2;
    if (has_pci != 0 and pci_valid == 0) return 3;
    if (has_rnti != 0 and rnti_valid == 0) return 4;
    if (has_pcell_index != 0 and pcell_index_valid == 0) return 5;
    if (ue_count == max_nof_ues) return 6;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_release_bearer_scope(
    current_session_count: u32,
    sessions_to_remove: u32,
) callconv(.c) u32 {
    return if (current_session_count == sessions_to_remove) 1 else 0;
}

pub export fn srsran_proto_zig_e1ap_validate_reset_item(
    item_type_valid: c_int,
    cu_up_id_present: c_int,
    cu_up_id_invalid: c_int,
) callconv(.c) u32 {
    if (item_type_valid == 0) return 1;
    if (cu_up_id_present == 0) return 2;
    if (cu_up_id_invalid != 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_ngap_ue_context_release_decision(
    ue_match: c_int,
    complete_sent: c_int,
    has_stored_error_indication: c_int,
) callconv(.c) u32 {
    if (ue_match == 0) return 0;
    if (complete_sent == 0) return 3;
    return if (has_stored_error_indication != 0) 2 else 1;
}

pub export fn srsran_proto_zig_f1ap_du_setup_result_action(
    transaction_valid: c_int,
    aborted: c_int,
    response_valid: c_int,
    response_has_value: c_int,
) callconv(.c) u32 {
    if (transaction_valid == 0) return 1;
    if (aborted != 0) return 2;
    if (response_valid == 0) return 3;
    return if (response_has_value != 0) 5 else 4;
}

pub export fn srsran_proto_zig_f1ap_cu_cfg_update_result_action(
    transaction_valid: c_int,
    aborted: c_int,
    has_response: c_int,
    response_has_value: c_int,
) callconv(.c) u32 {
    if (transaction_valid == 0 or aborted != 0 or has_response == 0) return 0;
    return if (response_has_value != 0) 1 else 2;
}

pub export fn srsran_proto_zig_e2sm_kpm_validate_metric_definition(
    supported_labels: u32,
    optional_labels: u32,
    supported_levels: u32,
    optional_levels: u32,
    cell_id_required: c_int,
    cell_scope_supported: c_int,
) callconv(.c) u32 {
    var mask: u32 = 0;
    const no_label: u32 = 1;
    if ((supported_labels & ~(optional_labels | no_label)) != 0) mask |= 1;
    if ((supported_levels & ~optional_levels) != 0) mask |= 2;
    if (cell_id_required != 0 and cell_scope_supported == 0) mask |= 4;
    return mask;
}

pub export fn srsran_proto_zig_e2sm_kpm_metric_in_level(
    requested_level: u32,
    supported_levels: u32,
) callconv(.c) u32 {
    const e2_node_match = (requested_level & 1) != 0 and (supported_levels & 1) != 0;
    const ue_match = (requested_level & 2) != 0 and (supported_levels & 2) != 0;
    return if (e2_node_match or ue_match) 1 else 0;
}

pub export fn srsran_proto_zig_e2_subscription_setup_precheck(
    ran_function_supported: c_int,
    e2sm_available: c_int,
) callconv(.c) u32 {
    if (ran_function_supported == 0) return 1;
    if (e2sm_available == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_e2_subscription_delete_found(subscription_exists: c_int) callconv(.c) u32 {
    return if (subscription_exists != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e2_indication_action_decision(action_type: u32, report_ready: c_int) callconv(.c) u32 {
    return switch (action_type) {
        0 => if (report_ready != 0) 1 else 3, // report
        1 => 2, // insert
        else => 0, // unknown
    };
}

pub export fn srsran_proto_zig_transaction_result_action(successful: c_int, failed: c_int) callconv(.c) u32 {
    if (successful != 0) return 1;
    if (failed != 0) return 2;
    return 3;
}

pub export fn srsran_proto_zig_f1ap_cu_ue_context_setup_result(
    ue_ctxt_present: c_int,
    successful: c_int,
    failed: c_int,
) callconv(.c) u32 {
    if (ue_ctxt_present == 0) return 0;
    return srsran_proto_zig_transaction_result_action(successful, failed);
}

pub export fn srsran_proto_zig_f1ap_cu_ue_context_mod_result(successful: c_int, failed: c_int) callconv(.c) u32 {
    return srsran_proto_zig_transaction_result_action(successful, failed);
}

pub export fn srsran_proto_zig_cu_cp_validate_du_cell_count(cell_count: u32, max_cells: u32) callconv(.c) u32 {
    return if (cell_count > max_cells) 1 else 0;
}

pub export fn srsran_proto_zig_cu_cp_plmn_supported(
    bcd_plmn: u32,
    plmns_opt: ?[*]const u32,
    count: usize,
) callconv(.c) u32 {
    if (count == 0) return 0;
    const plmns = plmns_opt orelse return 0;
    for (0..count) |i| {
        if (plmns[i] == bcd_plmn) return 1;
    }
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_any_plmn_supported(
    cell_plmns_opt: ?[*]const u32,
    cell_count: usize,
    cu_plmns_opt: ?[*]const u32,
    cu_count: usize,
) callconv(.c) u32 {
    if (cell_count == 0 or cu_count == 0) return 0;
    const cell_plmns = cell_plmns_opt orelse return 0;
    const cu_plmns = cu_plmns_opt orelse return 0;
    for (0..cell_count) |i| {
        if (srsran_proto_zig_cu_cp_plmn_supported(cell_plmns[i], cu_plmns, cu_count) != 0) return 1;
    }
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_meas_config_reason(
    cell_exists: c_int,
    serving_complete: c_int,
    has_ncells: c_int,
    periodic_report_enabled: c_int,
) callconv(.c) u32 {
    if (cell_exists == 0) return 1;
    if (serving_complete == 0) return 2;
    if (has_ncells == 0 and periodic_report_enabled == 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_du_ue_context_setup_response_presence(
    srbs_setup_list_present: c_int,
    drbs_setup_count: u32,
    drbs_failed_count: u32,
    full_cfg_present: c_int,
    c_rnti_present: c_int,
    serving_cell_mo_list_present: c_int,
) callconv(.c) u32 {
    var mask: u32 = 0;
    if (srbs_setup_list_present != 0) mask |= 1 << 0;
    if (drbs_setup_count != 0) mask |= 1 << 1;
    if (drbs_failed_count != 0) mask |= 1 << 2;
    if (full_cfg_present != 0) mask |= 1 << 3;
    if (c_rnti_present != 0) mask |= 1 << 4;
    if (serving_cell_mo_list_present != 0) mask |= 1 << 5;
    return mask;
}

pub export fn srsran_proto_zig_f1ap_du_release_rrc_srb_decision(
    srb_id_present: c_int,
    srb_found: c_int,
) callconv(.c) u32 {
    if (srb_id_present == 0) return 0;
    if (srb_found == 0) return 1;
    return 2;
}

pub export fn srsran_proto_zig_cu_cp_validate_e1ap_response_item(
    session_in_request: c_int,
    session_in_next_config: c_int,
    drb_in_next_config: c_int,
) callconv(.c) u32 {
    if (session_in_request == 0) return 1;
    if (session_in_next_config == 0) return 2;
    if (drb_in_next_config == 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_cu_up_e1_reset_scope(is_full: c_int, ue_count: u32) callconv(.c) u32 {
    if (is_full != 0) return 1;
    if (ue_count == 0) return 3;
    return 2;
}

pub export fn srsran_proto_zig_f1ap_du_initiated_reset_result(
    transaction_valid: c_int,
    aborted: c_int,
    has_value: c_int,
    proc_code_match: c_int,
) callconv(.c) u32 {
    if (transaction_valid == 0) return 2;
    if (aborted != 0) return 3;
    if (has_value == 0 or proc_code_match == 0) return 4;
    return 1;
}

pub export fn srsran_proto_zig_f1ap_du_tx_action_decision(
    tx_action_present: c_int,
    is_stop: c_int,
) callconv(.c) u32 {
    if (tx_action_present == 0) return 0;
    return if (is_stop != 0) 1 else 2;
}

pub export fn srsran_proto_zig_ngap_ng_setup_result_action(successful: c_int, failed: c_int) callconv(.c) u32 {
    if (successful != 0) return 1;
    if (failed != 0) return 2;
    return 3;
}

pub export fn srsran_proto_zig_e1ap_ue_context_add_precheck(
    ue_index_exists: c_int,
    cu_cp_id_exists: c_int,
) callconv(.c) u32 {
    if (ue_index_exists != 0) return 1;
    if (cu_cp_id_exists != 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_du_full_config_required(
    cu_to_du_ie_exts_present: c_int,
    cell_group_cfg_present: c_int,
) callconv(.c) u32 {
    return if (cu_to_du_ie_exts_present == 0 or cell_group_cfg_present == 0) 1 else 0;
}

pub export fn srsran_proto_zig_cu_up_drb_setup_finalize(
    nof_flow_success: u32,
    five_qi_configured: c_int,
) callconv(.c) u32 {
    if (nof_flow_success == 0) return 1;
    if (five_qi_configured == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_should_release_bearer_context(
    e1ap_handler_present: c_int,
    pdu_session_count: u32,
) callconv(.c) c_int {
    return if (e1ap_handler_present != 0 and pdu_session_count != 0) 1 else 0;
}

pub export fn srsran_proto_zig_cu_cp_should_release_locally(
    ngap_handler_present: c_int,
    amf_release_requested: c_int,
) callconv(.c) c_int {
    return if (ngap_handler_present == 0 or amf_release_requested == 0) 1 else 0;
}

pub export fn srsran_proto_zig_cu_cp_f1ap_drb_failure_reason(
    failed_setup_count: u32,
    failed_mod_count: u32,
) callconv(.c) u32 {
    if (failed_setup_count != 0) return 1;
    if (failed_mod_count != 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_ngap_ng_reset_conn_flags(
    ue_exists: c_int,
    amf_id_valid: c_int,
    ran_id_valid: c_int,
) callconv(.c) u32 {
    if (ue_exists == 0) return 1;
    var flags: u32 = 0;
    if (amf_id_valid != 0) flags |= 1 << 1;
    if (ran_id_valid != 0) flags |= 1 << 2;
    return flags;
}

pub export fn srsran_proto_zig_rrc_q_offset_to_asn1(offset_db: i32) callconv(.c) u32 {
    return switch (offset_db) {
        -24 => 0,
        -22 => 1,
        -20 => 2,
        -18 => 3,
        -16 => 4,
        -14 => 5,
        -12 => 6,
        -10 => 7,
        -8 => 8,
        -6 => 9,
        -5 => 10,
        -4 => 11,
        -3 => 12,
        -2 => 13,
        -1 => 14,
        0 => 15,
        1 => 16,
        2 => 17,
        3 => 18,
        4 => 19,
        5 => 20,
        6 => 21,
        8 => 22,
        10 => 23,
        12 => 24,
        14 => 25,
        16 => 26,
        18 => 27,
        20 => 28,
        22 => 29,
        24 => 30,
        else => 0xffffffff,
    };
}

pub export fn srsran_proto_zig_e1ap_cu_cp_release_cmd_precheck(
    ue_context_exists: c_int,
    e1_release_in_progress: c_int,
) callconv(.c) u32 {
    if (ue_context_exists == 0) return 1;
    if (e1_release_in_progress != 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_rrc_s_measure_cfg_type(measure_type: u32) callconv(.c) u32 {
    return if (measure_type <= 1) measure_type else 0xffffffff;
}

pub export fn srsran_proto_zig_rrc_rohc_type(rohc_type: u32) callconv(.c) u32 {
    return if (rohc_type <= 1) rohc_type else 0xffffffff;
}

pub export fn srsran_proto_zig_ngap_pdu_session_request_precheck(
    ue_context_exists: c_int,
    release_scheduled: c_int,
) callconv(.c) u32 {
    if (ue_context_exists == 0) return 1;
    if (release_scheduled != 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_du_cu_id_update_action(
    id_same: c_int,
    local_id_invalid: c_int,
    peer_conflict: c_int,
) callconv(.c) u32 {
    if (id_same != 0) return 0;
    if (local_id_invalid != 0 and peer_conflict == 0) return 1;
    return if (peer_conflict != 0) 3 else 2;
}

pub export fn srsran_proto_zig_f1ap_du_dl_rrc_state_pending(no_config: c_int, old_id_present: c_int) callconv(.c) u32 {
    return if (no_config != 0 and old_id_present == 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_release_request_precheck(
    ue_found: c_int,
    gnb_cu_id_valid: c_int,
    marked_for_release: c_int,
) callconv(.c) u32 {
    if (ue_found == 0) return 1;
    if (gnb_cu_id_valid == 0) return 2;
    if (marked_for_release != 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_du_release_request_cause(is_rlf_mac: c_int, is_rlf_rlc: c_int) callconv(.c) u32 {
    if (is_rlf_rlc != 0) return 2;
    if (is_rlf_mac != 0) return 1;
    return 0;
}

pub export fn srsran_proto_zig_rrc_srb_create_action(srb_id: u32) callconv(.c) u32 {
    if (srb_id == 0) return 0;
    if (srb_id <= 2) return 1;
    return 2;
}

pub export fn srsran_proto_zig_ngap_should_update_amf_id(current_valid: c_int, current_matches: c_int) callconv(.c) u32 {
    return if (current_valid == 0 or current_matches == 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_ue_context_setup_dispatch(du_id_present: c_int, ue_found: c_int) callconv(.c) u32 {
    return if (du_id_present != 0 and ue_found != 0) 1 else 2;
}

pub export fn srsran_proto_zig_ngap_ue_release_request_precheck(
    ue_exists: c_int,
    amf_id_valid: c_int,
    release_pending: c_int,
) callconv(.c) u32 {
    if (ue_exists == 0) return 1;
    if (amf_id_valid == 0) return 2;
    if (release_pending != 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_ngap_rrc_inactive_report_precheck(ue_exists: c_int, release_pending: c_int) callconv(.c) u32 {
    if (ue_exists == 0) return 1;
    if (release_pending != 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_cu_ul_rrc_precheck(ue_found: c_int, bearer_found: c_int) callconv(.c) u32 {
    if (ue_found == 0) return 1;
    if (bearer_found == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_cu_release_request_precheck(ue_found: c_int, marked_for_release: c_int) callconv(.c) u32 {
    if (ue_found == 0) return 1;
    if (marked_for_release != 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_e1ap_cu_up_inactivity_action(activity_level: u32) callconv(.c) u32 {
    return switch (activity_level) {
        0 => 0,
        1 => 1,
        2 => 2,
        else => 3,
    };
}

pub export fn srsran_proto_zig_e2_subscription_action_precheck(
    e2sm_present: c_int,
    deep_copy_ok: c_int,
    action_supported: c_int,
) callconv(.c) u32 {
    if (e2sm_present == 0) return 1;
    if (deep_copy_ok == 0) return 2;
    if (action_supported == 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_rrc_reest_fallback_release_required(
    old_ue_valid: c_int,
    fully_attached: c_int,
) callconv(.c) u32 {
    return if (old_ue_valid != 0 and fully_attached == 0) 1 else 0;
}

pub export fn srsran_proto_zig_cu_up_security_enabled_flags(
    integrity_not_needed: c_int,
    ciphering_not_needed: c_int,
) callconv(.c) u32 {
    var flags: u32 = 0;
    if (integrity_not_needed == 0) flags |= 1;
    if (ciphering_not_needed == 0) flags |= 2;
    return flags;
}

pub export fn srsran_proto_zig_cu_up_pdu_session_lookup_precheck(session_exists: c_int) callconv(.c) u32 {
    return if (session_exists != 0) 0 else 1;
}

pub export fn srsran_proto_zig_cu_cp_rrc_context_creation_action(
    cell_found: c_int,
    ue_index_invalid: c_int,
) callconv(.c) u32 {
    if (cell_found == 0) return 0;
    return if (ue_index_invalid != 0) 1 else 2;
}

pub export fn srsran_proto_zig_rrc_transaction_outcome(has_response: c_int, timed_out: c_int) callconv(.c) u32 {
    if (has_response != 0) return 0;
    if (timed_out != 0) return 1;
    return 2;
}

pub export fn srsran_proto_zig_e1ap_activity_list_action(total_count: u32, inactive_count: u32) callconv(.c) u32 {
    if (inactive_count == 0) return 0;
    if (inactive_count == total_count) return 2;
    return 1;
}

pub export fn srsran_proto_zig_e2_setup_result_action(aborted: c_int, has_value: c_int) callconv(.c) u32 {
    if (aborted != 0) return 0;
    return if (has_value != 0) 1 else 2;
}

pub export fn srsran_proto_zig_cu_cp_cell_deactivation_action(
    remaining_plmns: u32,
    served_plmns: u32,
) callconv(.c) u32 {
    if (remaining_plmns == 0 or remaining_plmns < served_plmns) return 1;
    return 0;
}

pub export fn srsran_proto_zig_cu_up_drb_lookup_precheck(drb_exists: c_int) callconv(.c) u32 {
    return if (drb_exists != 0) 0 else 1;
}

pub export fn srsran_proto_zig_f1ap_du_paging_cell_action(cgi_valid: c_int, cell_found: c_int) callconv(.c) u32 {
    if (cgi_valid == 0) return 0;
    if (cell_found == 0) return 1;
    return 2;
}

pub export fn srsran_proto_zig_e1ap_ue_context_lookup_precheck(ue_context_exists: c_int) callconv(.c) u32 {
    return if (ue_context_exists != 0) 0 else 1;
}

pub export fn srsran_proto_zig_cu_cp_initial_context_setup_failure_action(
    response_success: c_int,
    cause_present: c_int,
) callconv(.c) u32 {
    if (response_success != 0) return 0;
    return if (cause_present != 0) 1 else 2;
}

pub export fn srsran_proto_zig_rrc_reest_context_mod_action(context_modification_success: c_int) callconv(.c) u32 {
    return if (context_modification_success != 0) 1 else 2;
}

pub export fn srsran_proto_zig_e1ap_cu_up_mod_result_action(ue_index_valid: c_int, success: c_int) callconv(.c) u32 {
    if (ue_index_valid == 0) return 1;
    return if (success != 0) 0 else 2;
}

pub export fn srsran_proto_zig_cu_cp_cell_activation_action(plmns_to_activate: u32) callconv(.c) u32 {
    return if (plmns_to_activate != 0) 1 else 0;
}

pub export fn srsran_proto_zig_ngap_release_cmd_precheck(release_scheduled: c_int) callconv(.c) u32 {
    return if (release_scheduled != 0) 1 else 0;
}

pub export fn srsran_proto_zig_ngap_pdu_timer_release_action(amf_ue_id_valid: c_int) callconv(.c) u32 {
    return if (amf_ue_id_valid != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_cfg_update_ack_decision(
    failed_count: u32,
    requested_count: u32,
) callconv(.c) u32 {
    if (failed_count != 0 and failed_count == requested_count) return 1;
    return 0;
}

pub export fn srsran_proto_zig_e2_ric_control_precheck(
    e2sm_present: c_int,
    service_present: c_int,
    request_supported: c_int,
) callconv(.c) u32 {
    if (e2sm_present == 0) return 1;
    if (service_present == 0) return 2;
    if (request_supported == 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_cu_up_ue_lookup_precheck(ue_exists: c_int) callconv(.c) u32 {
    return if (ue_exists != 0) 0 else 1;
}

pub export fn srsran_proto_zig_ue_capacity_available(current_ues: u32, max_ues: u32) callconv(.c) u32 {
    return if (current_ues < max_ues) 1 else 0;
}

pub export fn srsran_proto_zig_ngap_dl_nas_or_init_context_precheck(
    ue_exists: c_int,
    release_scheduled: c_int,
) callconv(.c) u32 {
    if (ue_exists == 0) return 1;
    if (release_scheduled != 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_set_du_context_precheck(
    ue_exists: c_int,
    pci_rnti_exists: c_int,
) callconv(.c) u32 {
    if (ue_exists == 0) return 1;
    if (pci_rnti_exists != 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_du_ue_lookup_precheck(ue_exists: c_int) callconv(.c) u32 {
    return if (ue_exists != 0) 0 else 1;
}

pub export fn srsran_proto_zig_rrc_reest_security_action(algos_selected: c_int) callconv(.c) u32 {
    return if (algos_selected != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_cu_initial_ul_rrc_action(
    cgi_valid: c_int,
    crnti_valid: c_int,
    cu_id_valid: c_int,
) callconv(.c) u32 {
    if (cgi_valid == 0) return 1;
    if (crnti_valid == 0) return 2;
    if (cu_id_valid == 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_ngap_ng_setup_misconfig_action(
    cause_is_misc: c_int,
    misc_is_unknown_plmn: c_int,
) callconv(.c) u32 {
    return if (cause_is_misc != 0 and misc_is_unknown_plmn != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_cfg_update_result_action(
    aborted: c_int,
    has_value: c_int,
    type_valid: c_int,
) callconv(.c) u32 {
    if (aborted != 0 or has_value == 0 or type_valid == 0) return 0;
    return 1;
}

pub export fn srsran_proto_zig_cu_cp_paging_tac_matches(
    tac: u32,
    tac_list: ?[*]const u32,
    tac_list_len: u32,
) callconv(.c) u32 {
    if (tac_list_len > 0 and tac_list == null) return 0;
    if (tac_list) |list| {
        var i: u32 = 0;
        while (i < tac_list_len) : (i += 1) {
            if (list[i] == tac) return 1;
        }
    }
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_paging_cell_add(
    tac_matches: c_int,
    already_present: c_int,
) callconv(.c) u32 {
    if (already_present != 0 or tac_matches == 0) return 0;
    return 1;
}

pub export fn srsran_proto_zig_f1ap_du_reset_scope(reset_type: u32) callconv(.c) u32 {
    if (reset_type == 0) return 0;
    if (reset_type == 1) return 1;
    if (reset_type == 2) return 2;
    return 3;
}

pub export fn srsran_proto_zig_f1ap_du_reset_select_ue(
    du_id_present: c_int,
    du_id_valid: c_int,
    du_ue_index: u32,
    cu_id_present: c_int,
    cu_id_valid: c_int,
    cu_ue_index: u32,
) callconv(.c) i32 {
    if (du_id_present != 0 and du_id_valid != 0) return @intCast(du_ue_index);
    if (cu_id_present != 0 and cu_id_valid != 0) return @intCast(cu_ue_index);
    return -1;
}

pub export fn srsran_proto_zig_e2sm_kpm_ntp_timestamp(seconds_since_epoch: u64, microseconds: u32) callconv(.c) u64 {
    const ntp_epoch_offset: u64 = 2208988800;
    const fractional_part: u64 = @as(u64, microseconds) * ((@as(u64, 1) << 32) / 1000000);
    return ((seconds_since_epoch + ntp_epoch_offset) << 32) | fractional_part;
}

pub export fn srsran_proto_zig_e2sm_kpm_prb_mean(sum_prbs: u64, nof_slots: u32) callconv(.c) u32 {
    if (nof_slots == 0) return 0;
    return @intCast(sum_prbs / @as(u64, nof_slots));
}

pub export fn srsran_proto_zig_e2sm_kpm_prb_percent(mean_prbs: u64, nof_cell_prbs: u32) callconv(.c) u32 {
    if (nof_cell_prbs == 0) return 0;
    return @intCast((mean_prbs * 100) / @as(u64, nof_cell_prbs));
}

pub export fn srsran_proto_zig_e2sm_kpm_rlc_drop_rate_percent(
    dropped_sdus: u32,
    total_tx_sdus: u32,
) callconv(.c) u32 {
    if (total_tx_sdus == 0) return 0;
    const ratio_f64: f64 =
        @as(f64, @floatFromInt(dropped_sdus)) / @as(f64, @floatFromInt(total_tx_sdus));
    const ratio_f32: f32 = @floatCast(ratio_f64);
    return @intFromFloat(ratio_f32 * 100.0);
}

pub export fn srsran_proto_zig_e2sm_kpm_bytes_to_kbits(bytes: u64) callconv(.c) u32 {
    return @intCast((bytes * 8) / 1000);
}

pub export fn srsran_proto_zig_e2sm_kpm_granul_period_valid(granul_period: u64) callconv(.c) u32 {
    return if (granul_period != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e2sm_kpm_action_style_supported(style: u32) callconv(.c) u32 {
    return if (style >= 1 and style <= 5) 1 else 0;
}

pub export fn srsran_proto_zig_e2sm_rc_prb_quota_param_action(param_id: u64) callconv(.c) u32 {
    return switch (param_id) {
        1, 3, 5, 8 => 0,
        2 => 1,
        6 => 2,
        7 => 3,
        9 => 4,
        10 => 5,
        11 => 6,
        12 => 7,
        13 => 8,
        else => 9,
    };
}

pub export fn srsran_proto_zig_e2sm_rc_prb_quota_validate(
    nof_policies: u32,
    missing_members: u32,
    missing_min: u32,
    missing_max: u32,
    missing_dedicated: u32,
) callconv(.c) u32 {
    if (nof_policies == 0) return 1;
    if (missing_members != 0) return 2;
    if (missing_min != 0) return 3;
    if (missing_max != 0) return 4;
    if (missing_dedicated != 0) return 5;
    return 0;
}

pub export fn srsran_proto_zig_e2sm_rc_prb_quota_result_success(
    harq_processes_ok: c_int,
    max_prb_ok: c_int,
    min_prb_ok: c_int,
) callconv(.c) u32 {
    return if (harq_processes_ok != 0 and max_prb_ok != 0 and min_prb_ok != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e2sm_rc_style_255_style_supported(style_type: u32) callconv(.c) u32 {
    return if (style_type <= 10) 1 else 0;
}

pub export fn srsran_proto_zig_e2sm_rc_aggregate_success(current: c_int, next: c_int) callconv(.c) u32 {
    return if (current != 0 and next != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e2sm_ccc_control_style_valid(style_id: u32) callconv(.c) u32 {
    return if (style_id >= 1 and style_id <= 2) 1 else 0;
}

pub export fn srsran_proto_zig_e2sm_ccc_cell_supported(is_nr_cgi: c_int, nr_cell_id: u64) callconv(.c) u32 {
    if (is_nr_cgi == 0) return 0;
    return if (nr_cell_id != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e2sm_ccc_rrm_res_type_supported(res_type: u32) callconv(.c) u32 {
    return if (res_type == 0 or res_type == 1) 1 else 0;
}

pub export fn srsran_proto_zig_e2sm_kpm_clear_rlc_metrics_action(elapsed_ms: i64) callconv(.c) u32 {
    return if (elapsed_ms > 1000) 1 else 0;
}

pub export fn srsran_proto_zig_rrc_capability_transfer_response_action(
    has_response: c_int,
    container_list_present: c_int,
) callconv(.c) u32 {
    if (has_response == 0) return 0;
    return if (container_list_present != 0) 2 else 1;
}

pub export fn srsran_proto_zig_e1ap_cu_cp_setup_response_action(success: c_int) callconv(.c) u32 {
    return if (success != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e1ap_cu_cp_bearer_setup_precheck(
    id_allocated: c_int,
    context_added: c_int,
) callconv(.c) u32 {
    if (id_allocated == 0) return 1;
    if (context_added == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_should_setup_srb2_before_drb(nof_drbs: u32) callconv(.c) u32 {
    return if (nof_drbs == 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_cu_ue_context_setup_alloc_action(
    context_exists: c_int,
    id_allocated: c_int,
) callconv(.c) u32 {
    if (context_exists != 0) return 0;
    return if (id_allocated != 0) 1 else 2;
}

pub export fn srsran_proto_zig_rrc_capability_present_action(capabilities_present: c_int) callconv(.c) u32 {
    return if (capabilities_present != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e2sm_kpm_metric_supported_action(
    no_label_present: c_int,
    metric_found: c_int,
) callconv(.c) u32 {
    if (no_label_present == 0) return 1;
    if (metric_found == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_ngap_pdu_session_items_present(item_count: u32) callconv(.c) u32 {
    return if (item_count != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_removal_success_action(type_valid: c_int, tx_match: c_int) callconv(.c) u32 {
    if (type_valid == 0) return 0;
    if (tx_match == 0) return 1;
    return 2;
}

pub export fn srsran_proto_zig_f1ap_du_removal_failure_action(type_valid: c_int) callconv(.c) u32 {
    return if (type_valid != 0) 1 else 0;
}

pub export fn srsran_proto_zig_ngap_error_ind_local_release_action(release_requested: c_int) callconv(.c) u32 {
    return if (release_requested != 0) 1 else 0;
}

pub export fn srsran_proto_zig_cu_cp_rrc_release_required_action(requires_rrc_release: c_int) callconv(.c) u32 {
    return if (requires_rrc_release != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_reset_scope_action(ues_reset_count: u32) callconv(.c) u32 {
    return if (ues_reset_count != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_reset_cause_action(cell_removal: c_int) callconv(.c) u32 {
    return if (cell_removal != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e1ap_partial_reset_items_action(item_count: u32) callconv(.c) u32 {
    return if (item_count != 0) 1 else 0;
}

pub export fn srsran_proto_zig_rrc_pdcp_config_flags(
    t_reordering_infinity: c_int,
    ciphering_required: c_int,
    is_srb: c_int,
) callconv(.c) u32 {
    var flags: u32 = 0;
    if (t_reordering_infinity == 0) flags |= 1;
    if (ciphering_required == 0) flags |= 2;
    if (is_srb == 0) flags |= 4;
    return flags;
}

pub export fn srsran_proto_zig_f1ap_du_ue_context_setup_cell_action(cell_found: c_int) callconv(.c) u32 {
    return if (cell_found != 0) 0 else 1;
}

pub export fn srsran_proto_zig_f1ap_du_ue_context_setup_ue_lookup_action(ue_found: c_int) callconv(.c) u32 {
    return if (ue_found != 0) 0 else 1;
}

pub export fn srsran_proto_zig_ngap_init_context_setup_outcome_action(has_value: c_int) callconv(.c) u32 {
    return if (has_value != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e1ap_cu_up_setup_request_precheck(
    valid: c_int,
    id_valid: c_int,
    fill_ok: c_int,
    ue_index_valid: c_int,
) callconv(.c) u32 {
    if (valid == 0) return 1;
    if (id_valid == 0) return 2;
    if (fill_ok == 0) return 3;
    if (ue_index_valid == 0) return 4;
    return 0;
}

pub export fn srsran_proto_zig_rrc_srb_enable_security_action(srb_id: u32, enable_security: c_int) callconv(.c) u32 {
    return if (srb_id == 2 or enable_security != 0) 1 else 0;
}

pub export fn srsran_proto_zig_rrc_inter_cu_handover_security_action(is_inter_cu_handover: c_int) callconv(.c) u32 {
    return if (is_inter_cu_handover != 0) 0 else 1;
}

pub export fn srsran_proto_zig_e2_report_service_precheck(report_service_present: c_int) callconv(.c) u32 {
    return if (report_service_present != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e1ap_cu_up_setup_result_action(success: c_int) callconv(.c) u32 {
    return if (success != 0) 1 else 0;
}

pub export fn srsran_proto_zig_ngap_ran_status_transfer_precheck(
    ue_exists: c_int,
    release_scheduled: c_int,
) callconv(.c) u32 {
    if (ue_exists == 0) return 1;
    if (release_scheduled != 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_pdcp_sn_already_notified(
    has_last_sn: c_int,
    last_sn: u32,
    pdcp_sn: u32,
) callconv(.c) u32 {
    if (has_last_sn == 0) return 0;
    return if (last_sn >= pdcp_sn) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_notification_event_ready(
    event_pdcp_sn: u32,
    highest_pdcp_sn: u32,
) callconv(.c) u32 {
    return if (event_pdcp_sn <= highest_pdcp_sn) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_rrc_delivery_report_due(
    trigger_pdcp_sn: u32,
    highest_pdcp_sn: u32,
) callconv(.c) u32 {
    return if (highest_pdcp_sn >= trigger_pdcp_sn) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_tx_epoch_match(epoch_ref: u32, epoch: u32) callconv(.c) u32 {
    return if (epoch_ref == epoch) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_transaction_loss_needed(nof_ues: u32) callconv(.c) u32 {
    return if (nof_ues != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_cu_ue_lookup_precheck(ue_exists: c_int) callconv(.c) u32 {
    return if (ue_exists != 0) 0 else 1;
}

pub export fn srsran_proto_zig_e2sm_kpm_metric_lookup_action(metric_found: c_int) callconv(.c) u32 {
    return if (metric_found != 0) 0 else 1;
}

pub export fn srsran_proto_zig_ngap_handover_request_precheck(
    convert_ok: c_int,
    ue_index_valid: c_int,
    security_ok: c_int,
    schedule_ok: c_int,
) callconv(.c) u32 {
    if (convert_ok == 0) return 1;
    if (ue_index_valid == 0) return 2;
    if (security_ok == 0) return 3;
    if (schedule_ok == 0) return 4;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_du_config_update_precheck(
    du_id_match: c_int,
    du_found: c_int,
    validation_ok: c_int,
) callconv(.c) u32 {
    if (du_id_match == 0) return 1;
    if (du_found == 0) return 2;
    if (validation_ok == 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_rrc_context_create_action(create_ok: c_int) callconv(.c) u32 {
    return if (create_ok != 0) 0 else 1;
}

pub export fn srsran_proto_zig_cu_up_ul_tunnel_action(teid_allocated: c_int, qos_configured: c_int) callconv(.c) u32 {
    if (teid_allocated == 0) return 1;
    if (qos_configured == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_cu_up_bind_address_action(has_bind_address: c_int) callconv(.c) u32 {
    return if (has_bind_address != 0) 0 else 1;
}

pub export fn srsran_proto_zig_cu_up_pdcp_status_request_action(present: c_int, requested: c_int) callconv(.c) u32 {
    return if (present != 0 and requested != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_ue_context_setup_failure_action(
    create_ok: c_int,
    cfg_ok: c_int,
    rrc_ok: c_int,
) callconv(.c) u32 {
    if (create_ok == 0) return 1;
    if (cfg_ok == 0) return 2;
    if (rrc_ok == 0) return 3;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_du_ue_context_mod_rrc_action(
    du_result: c_int,
    rrc_container_present: c_int,
) callconv(.c) u32 {
    return if (du_result != 0 and rrc_container_present != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_ue_context_mod_response_action(du_result: c_int) callconv(.c) u32 {
    return if (du_result != 0) 1 else 0;
}

pub export fn srsran_proto_zig_cu_up_dl_up_params_present(param_count: u32) callconv(.c) u32 {
    return if (param_count != 0) 1 else 0;
}

pub export fn srsran_proto_zig_cu_up_pdcp_reest_action(pdcp_cfg_present: c_int, reest_present: c_int) callconv(.c) u32 {
    return if (pdcp_cfg_present != 0 and reest_present != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_rrc_delivery_status_action(
    delivery_ok: c_int,
    status_requested: c_int,
) callconv(.c) u32 {
    return if (delivery_ok == 0 and status_requested != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_du_release_rrc_delivery_action(success: c_int) callconv(.c) u32 {
    return if (success != 0) 1 else 0;
}

pub export fn srsran_proto_zig_cu_cp_rrc_reconfig_flags(
    selected_algos_present: c_int,
    ncc_present: c_int,
    meas_gap_present: c_int,
    sib1_present: c_int,
    radio_bearer_has_values: c_int,
) callconv(.c) u32 {
    var flags: u32 = 0;
    if (selected_algos_present != 0) flags |= 1;
    if (ncc_present != 0) flags |= 2;
    if (meas_gap_present != 0) flags |= 4;
    if (sib1_present != 0) flags |= 8;
    if (radio_bearer_has_values != 0) flags |= 16;
    return flags;
}

pub export fn srsran_proto_zig_rrc_transaction_cancel_action(cancelled: c_int) callconv(.c) u32 {
    return if (cancelled != 0) 1 else 0;
}

pub export fn srsran_proto_zig_e1ap_outcome_transaction_action(has_id: c_int, set_ok: c_int) callconv(.c) u32 {
    if (has_id == 0) return 1;
    if (set_ok == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_f1ap_cu_f1_setup_result_action(accepted: c_int) callconv(.c) u32 {
    return if (accepted != 0) 1 else 0;
}

pub export fn srsran_proto_zig_cu_cp_ng_setup_result_success_action(has_ng_setup_response: c_int) callconv(.c) u32 {
    return if (has_ng_setup_response != 0) 1 else 0;
}

pub export fn srsran_proto_zig_f1ap_outcome_transaction_action(has_id: c_int, set_ok: c_int) callconv(.c) u32 {
    if (has_id == 0) return 1;
    if (set_ok == 0) return 2;
    return 0;
}

pub export fn srsran_proto_zig_cu_cp_pdu_session_release_response_action(success: c_int) callconv(.c) u32 {
    return if (success != 0) 1 else 0;
}

pub export fn srsran_proto_zig_ngap_paging_id_supported_action(is_five_g_s_tmsi: c_int) callconv(.c) u32 {
    return if (is_five_g_s_tmsi != 0) 0 else 1;
}
