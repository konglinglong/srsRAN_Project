// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of application configuration validation helpers (M4).

const std = @import("std");

fn isSpace(ch: u8) bool {
    return ch == ' ' or ch == '\t' or ch == '\n' or ch == '\r' or ch == 0x0b or ch == 0x0c;
}

fn lowerAscii(ch: u8) u8 {
    return if (ch >= 'A' and ch <= 'Z') ch + ('a' - 'A') else ch;
}

fn tokenIs(token: []const u8, expected: []const u8) bool {
    return std.mem.eql(u8, token, expected);
}

fn validateToken(token: []const u8, is_integrity: bool) c_int {
    if (is_integrity) {
        if (tokenIs(token, "nia0")) return 2;
        if (tokenIs(token, "nia1") or tokenIs(token, "nia2") or tokenIs(token, "nia3")) return 0;
        return 1;
    }
    if (tokenIs(token, "nea0") or tokenIs(token, "nea1") or tokenIs(token, "nea2") or tokenIs(token, "nea3")) {
        return 0;
    }
    return 1;
}

fn copyInvalid(out: ?[*]u8, out_cap: usize, out_len: ?*usize, token: []const u8) void {
    if (out_len) |p| p.* = token.len;
    const dst = out orelse return;
    const n = @min(token.len, out_cap);
    if (n > 0) @memcpy(dst[0..n], token[0..n]);
}

pub export fn srsran_config_zig_validate_security_algos(
    list: ?[*]const u8,
    len: usize,
    is_integrity: c_int,
    invalid_out: ?[*]u8,
    invalid_cap: usize,
    invalid_len: ?*usize,
) callconv(.c) c_int {
    if (invalid_len) |p| p.* = 0;
    const data = list orelse return 0;

    var token_buf: [128]u8 = undefined;
    var token_len: usize = 0;
    var had_nonspace = false;
    var last_was_comma = false;

    var i: usize = 0;
    while (i < len) : (i += 1) {
        const raw = data[i];
        if (isSpace(raw)) continue;
        had_nonspace = true;
        const ch = lowerAscii(raw);
        if (ch == ',') {
            const rc = validateToken(token_buf[0..token_len], is_integrity != 0);
            if (rc != 0) {
                copyInvalid(invalid_out, invalid_cap, invalid_len, token_buf[0..token_len]);
                return rc;
            }
            token_len = 0;
            last_was_comma = true;
            continue;
        }
        if (token_len < token_buf.len) {
            token_buf[token_len] = ch;
            token_len += 1;
        } else {
            token_len += 1;
        }
        last_was_comma = false;
    }

    if (had_nonspace and (!last_was_comma or token_len > 0)) {
        const token = if (token_len <= token_buf.len) token_buf[0..token_len] else token_buf[0..token_buf.len];
        const rc = validateToken(token, is_integrity != 0);
        if (rc != 0) {
            copyInvalid(invalid_out, invalid_cap, invalid_len, token);
            return rc;
        }
    }
    return 0;
}

fn securityAlgoCode(token: []const u8, is_integrity: bool) u32 {
    if (is_integrity) {
        if (tokenIs(token, "nia0")) return 0;
        if (tokenIs(token, "nia1")) return 1;
        if (tokenIs(token, "nia2")) return 2;
        if (tokenIs(token, "nia3")) return 3;
        return 0;
    }
    if (tokenIs(token, "nea0")) return 0;
    if (tokenIs(token, "nea1")) return 1;
    if (tokenIs(token, "nea2")) return 2;
    if (tokenIs(token, "nea3")) return 3;
    return 0;
}

pub export fn srsran_config_zig_security_algo_list(
    list: ?[*]const u8,
    len: usize,
    is_integrity: c_int,
    out_codes: ?[*]u32,
    out_cap: usize,
) callconv(.c) usize {
    if (out_codes) |out| {
        var j: usize = 0;
        while (j < out_cap) : (j += 1) out[j] = 0;
    }
    const data = list orelse return 0;

    var token_buf: [128]u8 = undefined;
    var token_len: usize = 0;
    var had_nonspace = false;
    var last_was_comma = false;
    var idx: usize = 0;

    var i: usize = 0;
    while (i < len) : (i += 1) {
        const raw = data[i];
        if (isSpace(raw)) continue;
        had_nonspace = true;
        const ch = lowerAscii(raw);
        if (ch == ',') {
            if (idx < out_cap) {
                if (out_codes) |out| {
                    const token = token_buf[0..@min(token_len, token_buf.len)];
                    out[idx] = if (token_len <= token_buf.len) securityAlgoCode(token, is_integrity != 0) else 0;
                }
            }
            idx += 1;
            token_len = 0;
            last_was_comma = true;
            continue;
        }
        if (token_len < token_buf.len) {
            token_buf[token_len] = ch;
            token_len += 1;
        } else {
            token_len += 1;
        }
        last_was_comma = false;
    }

    if (had_nonspace and (!last_was_comma or token_len > 0)) {
        if (idx < out_cap) {
            if (out_codes) |out| {
                const token = token_buf[0..@min(token_len, token_buf.len)];
                out[idx] = if (token_len <= token_buf.len) securityAlgoCode(token, is_integrity != 0) else 0;
            }
        }
        idx += 1;
    }
    return idx;
}

pub export fn srsran_config_zig_f1u_pair_valid(has_sst: c_int, has_five_qi: c_int) callconv(.c) c_int {
    return if ((has_sst != 0) == (has_five_qi != 0)) 1 else 0;
}

pub const PlmnTacApi = extern struct {
    ctx: ?*anyopaque,
    no_core: ?*const fn (?*anyopaque) callconv(.c) c_int,
    supported_ta_count: ?*const fn (?*anyopaque) callconv(.c) usize,
    supported_ta_tac: ?*const fn (?*anyopaque, usize, *u32) callconv(.c) c_int,
    supported_ta_plmn_count: ?*const fn (?*anyopaque, usize) callconv(.c) usize,
    supported_plmn: ?*const fn (?*anyopaque, usize, usize, *?[*]const u8, *usize) callconv(.c) c_int,
    cell_count: ?*const fn (?*anyopaque) callconv(.c) usize,
    cell_info: ?*const fn (?*anyopaque, usize, *u32, *?[*]const u8, *usize) callconv(.c) c_int,
};

pub export fn srsran_config_zig_validate_plmn_and_tacs(api_in: ?*const PlmnTacApi) callconv(.c) c_int {
    const api = api_in orelse return 0;
    const ctx = api.ctx;
    if ((api.no_core orelse return 0)(ctx) != 0) return 1;

    const ta_count = (api.supported_ta_count orelse return 0)(ctx);
    const ta_tac = api.supported_ta_tac orelse return 0;
    const ta_plmn_count = api.supported_ta_plmn_count orelse return 0;
    const get_plmn = api.supported_plmn orelse return 0;
    const cells = (api.cell_count orelse return 0)(ctx);
    const get_cell = api.cell_info orelse return 0;

    var ret_val = false;
    var cell_idx: usize = 0;
    while (cell_idx < cells) : (cell_idx += 1) {
        var cell_tac: u32 = 0;
        var cell_plmn_ptr: ?[*]const u8 = null;
        var cell_plmn_len: usize = 0;
        if (get_cell(ctx, cell_idx, &cell_tac, &cell_plmn_ptr, &cell_plmn_len) == 0) return 0;
        const cell_plmn: []const u8 = if (cell_plmn_ptr) |p| p[0..cell_plmn_len] else "";

        var ta_idx: usize = 0;
        while (ta_idx < ta_count) : (ta_idx += 1) {
            var supported_tac: u32 = 0;
            if (ta_tac(ctx, ta_idx, &supported_tac) == 0) continue;
            if (supported_tac != cell_tac) continue;
            const plmn_count = ta_plmn_count(ctx, ta_idx);
            var plmn_idx: usize = 0;
            while (plmn_idx < plmn_count) : (plmn_idx += 1) {
                var plmn_ptr: ?[*]const u8 = null;
                var plmn_len: usize = 0;
                if (get_plmn(ctx, ta_idx, plmn_idx, &plmn_ptr, &plmn_len) == 0) continue;
                const plmn: []const u8 = if (plmn_ptr) |p| p[0..plmn_len] else "";
                if (std.mem.eql(u8, plmn, cell_plmn)) {
                    ret_val = true;
                }
            }
        }
        if (!ret_val) return 0;
    }
    return if (ret_val) 1 else 0;
}

pub export fn srsran_config_zig_non_empty(data: ?[*]const u8, len: usize) callconv(.c) c_int {
    const ptr = data orelse return 0;
    return if (ptr[0..len].len != 0) 1 else 0;
}

pub export fn srsran_config_zig_nof_threads_valid(has_value: c_int, nof_threads: u64, host_nof_cpus: u32) callconv(.c) c_int {
    if (has_value == 0) return 1;
    return if (nof_threads <= host_nof_cpus) 1 else 0;
}

pub const AutoderiveTasApi = extern struct {
    ctx: ?*anyopaque,
    cell_count: ?*const fn (?*anyopaque) callconv(.c) usize,
    cell_info: ?*const fn (?*anyopaque, usize, *u32, *?[*]const u8, *usize) callconv(.c) c_int,
    clear_supported_tas: ?*const fn (?*anyopaque) callconv(.c) void,
    add_supported_ta: ?*const fn (?*anyopaque, u32, ?[*]const u8, usize) callconv(.c) void,
};

pub export fn srsran_config_zig_autoderive_supported_tas_from_cells(api_in: ?*const AutoderiveTasApi) callconv(.c) void {
    const api = api_in orelse return;
    const ctx = api.ctx;
    const count = (api.cell_count orelse return)(ctx);
    if (count == 0) return;
    (api.clear_supported_tas orelse return)(ctx);
    const get_cell = api.cell_info orelse return;
    const add_ta = api.add_supported_ta orelse return;
    var idx: usize = 0;
    while (idx < count) : (idx += 1) {
        var tac: u32 = 0;
        var plmn_ptr: ?[*]const u8 = null;
        var plmn_len: usize = 0;
        if (get_cell(ctx, idx, &tac, &plmn_ptr, &plmn_len) == 0) continue;
        add_ta(ctx, tac, plmn_ptr, plmn_len);
    }
}
