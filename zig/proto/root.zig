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
