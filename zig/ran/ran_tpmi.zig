// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");
const PrecodingComplex = root.PrecodingComplex;
const PrecodingMatrix = root.PrecodingMatrix;

pub const cb_zero = PrecodingComplex{ .real = 0.0, .imag = 0.0 };
pub const cb_dot5 = PrecodingComplex{ .real = 0.5, .imag = 0.0 };
pub const cb_dot5j = PrecodingComplex{ .real = 0.0, .imag = 0.5 };
pub const cb_dot25 = PrecodingComplex{ .real = 0.25, .imag = 0.0 };
pub const cb_dot25j = PrecodingComplex{ .real = 0.0, .imag = 0.25 };
pub const cb_sqrt1_2 = PrecodingComplex{ .real = 0.7071067811865475244, .imag = 0.0 };
pub const cb_sqrt1_2j = PrecodingComplex{ .real = 0.0, .imag = 0.7071067811865475244 };
pub const cb_sqrt1_8 = PrecodingComplex{ .real = 0.3535533905932737622, .imag = 0.0 };
pub const cb_sqrt1_8j = PrecodingComplex{ .real = 0.0, .imag = 0.3535533905932737622 };
pub const cb_sqrt1_12 = PrecodingComplex{ .real = 0.2886751345948129, .imag = 0.0 };
pub const cb_sqrt1_12j = PrecodingComplex{ .real = 0.0, .imag = 0.2886751345948129 };
pub const cb_neg_dot5 = PrecodingComplex{ .real = -0.5, .imag = -0.0 };
pub const cb_neg_dot5j = PrecodingComplex{ .real = -0.0, .imag = -0.5 };
pub const cb_neg_dot25 = PrecodingComplex{ .real = -0.25, .imag = -0.0 };
pub const cb_neg_dot25j = PrecodingComplex{ .real = -0.0, .imag = -0.25 };
pub const cb_neg_sqrt1_2 = PrecodingComplex{ .real = -0.7071067811865475244, .imag = -0.0 };
pub const cb_neg_sqrt1_2j = PrecodingComplex{ .real = -0.0, .imag = -0.7071067811865475244 };
pub const cb_neg_sqrt1_8 = PrecodingComplex{ .real = -0.3535533905932737622, .imag = -0.0 };
pub const cb_neg_sqrt1_8j = PrecodingComplex{ .real = -0.0, .imag = -0.3535533905932737622 };
pub const cb_neg_sqrt1_12 = PrecodingComplex{ .real = -0.2886751345948129, .imag = -0.0 };
pub const cb_neg_sqrt1_12j = PrecodingComplex{ .real = -0.0, .imag = -0.2886751345948129 };

pub fn tpmiCodebookMatrix(comptime layers: u32, comptime ports: u32, comptime coefs: []const PrecodingComplex) PrecodingMatrix {
    var m = std.mem.zeroes(PrecodingMatrix);
    m.nof_layers = layers;
    m.nof_ports = ports;
    for (coefs, 0..) |c, i| {
        m.coef[i] = c;
    }
    return m;
}

pub const tpmi_codebook_1layer_2port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_zero }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_zero, cb_sqrt1_2 }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_sqrt1_2 }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_neg_sqrt1_2 }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_sqrt1_2j }),
    tpmiCodebookMatrix(1, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_neg_sqrt1_2j }),
};
pub const tpmi_codebook_1layer_4port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_dot5, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_dot5, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_neg_dot5, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_dot5j, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_neg_dot5j, cb_zero }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_neg_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_zero, cb_dot5, cb_zero, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_dot5, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_dot5j, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_neg_dot5, cb_neg_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_neg_dot5j, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5j, cb_dot5, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5j, cb_dot5j, cb_neg_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5j, cb_neg_dot5, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_dot5j, cb_neg_dot5j, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5, cb_dot5, cb_neg_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5, cb_dot5j, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5, cb_neg_dot5, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5, cb_neg_dot5j, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5j, cb_dot5, cb_neg_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5j, cb_dot5j, cb_dot5 }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5j, cb_neg_dot5, cb_dot5j }),
    tpmiCodebookMatrix(1, 4, &[_]PrecodingComplex{ cb_dot5, cb_neg_dot5j, cb_neg_dot5j, cb_neg_dot5 }),
};
pub const tpmi_codebook_2layer_2port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(2, 2, &[_]PrecodingComplex{ cb_sqrt1_2, cb_zero, cb_zero, cb_sqrt1_2 }),
    tpmiCodebookMatrix(2, 2, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_dot5, cb_neg_dot5 }),
    tpmiCodebookMatrix(2, 2, &[_]PrecodingComplex{ cb_dot5, cb_dot5, cb_dot5j, cb_neg_dot5j }),
};
pub const tpmi_codebook_2layer_4port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_dot5, cb_zero, cb_zero, cb_neg_dot5j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_dot5, cb_zero, cb_zero, cb_dot5j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_neg_dot5j, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_neg_dot5j, cb_zero, cb_zero, cb_neg_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_neg_dot5, cb_zero, cb_zero, cb_neg_dot5j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_neg_dot5, cb_zero, cb_zero, cb_dot5j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_dot5j, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_dot5, cb_dot5j, cb_zero, cb_zero, cb_neg_dot5 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8j, cb_neg_sqrt1_8j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8j, cb_sqrt1_8j, cb_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8j, cb_neg_sqrt1_8j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8j, cb_sqrt1_8j, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_neg_sqrt1_8, cb_sqrt1_8 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8 }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_neg_sqrt1_8, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8, cb_neg_sqrt1_8, cb_neg_sqrt1_8j, cb_sqrt1_8j }),
    tpmiCodebookMatrix(2, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_sqrt1_8, cb_neg_sqrt1_8 }),
};
pub const tpmi_codebook_3layer_4port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_neg_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_neg_sqrt1_12 }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12j, cb_sqrt1_12j, cb_neg_sqrt1_12j, cb_sqrt1_12j, cb_neg_sqrt1_12j, cb_neg_sqrt1_12j }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12 }),
    tpmiCodebookMatrix(3, 4, &[_]PrecodingComplex{ cb_sqrt1_12, cb_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12, cb_neg_sqrt1_12, cb_sqrt1_12j, cb_sqrt1_12j, cb_neg_sqrt1_12j, cb_neg_sqrt1_12j, cb_sqrt1_12j, cb_sqrt1_12j }),
};
pub const tpmi_codebook_4layer_4port = [_]PrecodingMatrix{
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5, cb_zero, cb_zero, cb_zero, cb_zero, cb_dot5 }),
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_zero, cb_zero, cb_zero, cb_zero, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8, cb_neg_sqrt1_8, cb_zero, cb_zero, cb_zero, cb_zero, cb_sqrt1_8, cb_neg_sqrt1_8 }),
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_sqrt1_8, cb_sqrt1_8, cb_zero, cb_zero, cb_zero, cb_zero, cb_sqrt1_8, cb_sqrt1_8, cb_sqrt1_8j, cb_neg_sqrt1_8j, cb_zero, cb_zero, cb_zero, cb_zero, cb_sqrt1_8j, cb_neg_sqrt1_8j }),
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_dot25, cb_dot25, cb_dot25, cb_dot25, cb_dot25, cb_neg_dot25, cb_dot25, cb_neg_dot25, cb_dot25, cb_dot25, cb_neg_dot25, cb_neg_dot25, cb_dot25, cb_neg_dot25, cb_neg_dot25, cb_dot25 }),
    tpmiCodebookMatrix(4, 4, &[_]PrecodingComplex{ cb_dot25, cb_dot25, cb_dot25, cb_dot25, cb_dot25, cb_neg_dot25, cb_dot25, cb_neg_dot25, cb_dot25j, cb_dot25j, cb_neg_dot25j, cb_neg_dot25j, cb_dot25j, cb_neg_dot25j, cb_neg_dot25j, cb_dot25j }),
};

pub const TpmiCf = PrecodingComplex;

inline fn tpmiCfAdd(a: TpmiCf, b: TpmiCf) TpmiCf {
    return .{ .real = a.real + b.real, .imag = a.imag + b.imag };
}
inline fn tpmiCfSub(a: TpmiCf, b: TpmiCf) TpmiCf {
    return .{ .real = a.real - b.real, .imag = a.imag - b.imag };
}
inline fn tpmiCfMul(a: TpmiCf, b: TpmiCf) TpmiCf {
    return .{
        .real = a.real * b.real - a.imag * b.imag,
        .imag = a.real * b.imag + a.imag * b.real,
    };
}
inline fn tpmiCfConj(a: TpmiCf) TpmiCf {
    return .{ .real = a.real, .imag = -a.imag };
}
inline fn tpmiCfScale(a: TpmiCf, s: f32) TpmiCf {
    return .{ .real = a.real * s, .imag = a.imag * s };
}
inline fn tpmiCfAbsSq(a: TpmiCf) f32 {
    return a.real * a.real + a.imag * a.imag;
}
inline fn tpmiToDb(value: f32) f32 {
    return 10.0 * @log10(value);
}
inline fn tpmiZero() TpmiCf {
    return .{ .real = 0.0, .imag = 0.0 };
}

pub const TpmiLayerInfo = extern struct {
    tpmi: u32,
    avg_sinr_db: f32,
    sinr_db_layer: [4]f32,
    nof_layers: u32,
};

pub const TpmiSelectInfo = extern struct {
    nof_layers: u32,
    layers: [4]TpmiLayerInfo,
};

pub fn tpmiProductChannelWeight(
    nof_rx: u32,
    h: *const [4][4]TpmiCf,
    weights: *const PrecodingMatrix,
    out: *[4][4]TpmiCf,
) void {
    const nof_tx_ports = weights.nof_ports;
    const nof_layers = weights.nof_layers;
    out.* = std.mem.zeroes([4][4]TpmiCf);
    var layer: u32 = 0;
    while (layer < nof_layers) : (layer += 1) {
        var rx: u32 = 0;
        while (rx < nof_rx) : (rx += 1) {
            var sum: TpmiCf = tpmiZero();
            var tx: u32 = 0;
            while (tx < nof_tx_ports) : (tx += 1) {
                sum = tpmiCfAdd(sum, tpmiCfMul(h[rx][tx], weights.coef[tx * nof_layers + layer]));
            }
            out[layer][rx] = sum;
        }
    }
}

pub fn tpmiGramChannelMatrix(comptime N: u32, out: *[4][4]TpmiCf, h: *const [4][4]TpmiCf, nof_rx: u32) void {
    var i: u32 = 0;
    while (i < N) : (i += 1) {
        var j: u32 = 0;
        while (j < N) : (j += 1) {
            var sum: TpmiCf = tpmiZero();
            var k: u32 = 0;
            while (k < nof_rx) : (k += 1) {
                sum = tpmiCfAdd(sum, tpmiCfMul(h[i][k], tpmiCfConj(h[j][k])));
            }
            out[j][i] = sum;
        }
    }
}

pub fn tpmiSubchannelMatrix(
    comptime N: u32,
    out: *[4][4]TpmiCf,
    in: *const [4][4]TpmiCf,
    skip_row: u32,
    skip_col: u32,
) void {
    var row_count: u32 = 0;
    var row: u32 = 0;
    while (row < N) : (row += 1) {
        if (row == skip_row) continue;
        var col_count: u32 = 0;
        var col: u32 = 0;
        while (col < N) : (col += 1) {
            if (col == skip_col) continue;
            out[col_count][row_count] = in[col][row];
            col_count += 1;
        }
        row_count += 1;
    }
}

pub fn tpmiDetChannelMatrix(comptime N: u32, in: *const [4][4]TpmiCf) TpmiCf {
    if (N == 1) {
        return in[0][0];
    }
    if (N == 2) {
        return tpmiCfSub(tpmiCfMul(in[0][0], in[1][1]), tpmiCfMul(in[0][1], in[1][0]));
    }
    if (N == 3) {
        const t0 = tpmiCfMul(in[0][0], tpmiCfSub(tpmiCfMul(in[1][1], in[2][2]), tpmiCfMul(in[1][2], in[2][1])));
        const t1 = tpmiCfMul(in[0][1], tpmiCfSub(tpmiCfMul(in[1][2], in[2][0]), tpmiCfMul(in[2][2], in[1][0])));
        const t2 = tpmiCfMul(in[0][2], tpmiCfSub(tpmiCfMul(in[1][0], in[2][1]), tpmiCfMul(in[1][1], in[2][0])));
        return tpmiCfAdd(tpmiCfAdd(t0, t1), t2);
    }
    var sub = std.mem.zeroes([4][4]TpmiCf);
    var sum: TpmiCf = tpmiZero();
    var sign: f32 = 1.0;
    var i: u32 = 0;
    while (i < N) : (i += 1) {
        tpmiSubchannelMatrix(N, &sub, in, i, 0);
        const subdet = tpmiDetChannelMatrix(N - 1, &sub);
        sum = tpmiCfAdd(sum, tpmiCfMul(tpmiCfScale(in[0][i], sign), subdet));
        sign *= -1.0;
    }
    return sum;
}

pub fn tpmiCalculateMeanLayerSinr(
    comptime N: u32,
    channel_weights: *const [4][4]TpmiCf,
    nof_rx: u32,
    noise_variance: f32,
    out: *[4]f32,
) void {
    var gram = std.mem.zeroes([4][4]TpmiCf);
    tpmiGramChannelMatrix(N, &gram, channel_weights, nof_rx);
    var i: u32 = 0;
    while (i < N) : (i += 1) {
        gram[i][i].real += noise_variance;
    }
    const det = tpmiDetChannelMatrix(N, &gram).real;
    var inv_diag = std.mem.zeroes([4]f32);
    var temp_sub = std.mem.zeroes([4][4]TpmiCf);
    i = 0;
    while (i < N) : (i += 1) {
        tpmiSubchannelMatrix(N, &temp_sub, &gram, i, i);
        inv_diag[i] = tpmiDetChannelMatrix(N - 1, &temp_sub).real / det;
    }
    i = 0;
    while (i < N) : (i += 1) {
        out[i] = 1.0 / (inv_diag[i] * noise_variance) - 1.0;
    }
}

pub fn tpmiSelect1Layer(
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    nof_tx: u32,
    noise_variance: f32,
    codebook_subset: u32,
) TpmiLayerInfo {
    var codebook: []const PrecodingMatrix = undefined;
    var tpmi_end: u32 = 0;
    if (nof_tx == 2) {
        codebook = tpmi_codebook_1layer_2port[0..];
        if (codebook_subset == 2) {
            tpmi_end = 2;
        } else if (codebook_subset == 0 or codebook_subset == 1) {
            tpmi_end = @intCast(codebook.len);
        }
    } else {
        codebook = tpmi_codebook_1layer_4port[0..];
        if (codebook_subset == 0) {
            tpmi_end = @intCast(codebook.len);
        } else if (codebook_subset == 1) {
            tpmi_end = 12;
        } else if (codebook_subset == 2) {
            tpmi_end = 4;
        }
    }
    var best_sinr: f32 = -std.math.inf(f32);
    var best_tpmi: u32 = 0;
    var tpmi: u32 = 0;
    while (tpmi != tpmi_end) : (tpmi += 1) {
        const weights = &codebook[tpmi];
        var signal_power: f32 = 0.0;
        var rx: u32 = 0;
        while (rx < nof_rx) : (rx += 1) {
            var sum: TpmiCf = tpmiZero();
            var tx: u32 = 0;
            while (tx < nof_tx) : (tx += 1) {
                const w = weights.coef[tx * weights.nof_layers];
                const coeff = h[rx][tx];
                sum = tpmiCfAdd(sum, tpmiCfMul(coeff, w));
            }
            signal_power += tpmiCfAbsSq(sum);
        }
        const sinr = signal_power / noise_variance;
        if (sinr > best_sinr) {
            best_sinr = sinr;
            best_tpmi = tpmi;
        }
    }
    const sinr_db = tpmiToDb(best_sinr);
    var info = std.mem.zeroes(TpmiLayerInfo);
    info.tpmi = best_tpmi;
    info.avg_sinr_db = sinr_db;
    info.sinr_db_layer[0] = sinr_db;
    info.nof_layers = 1;
    return info;
}

pub fn tpmiSelectMultiLayer(
    comptime N: u32,
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    noise_variance: f32,
    codebook: []const PrecodingMatrix,
    tpmi_end: u32,
) TpmiLayerInfo {
    var best_sinr_layer = std.mem.zeroes([4]f32);
    var best_sinr: f32 = -std.math.inf(f32);
    var best_tpmi: u32 = 0;
    var tpmi: u32 = 0;
    while (tpmi != tpmi_end) : (tpmi += 1) {
        const weights = &codebook[tpmi];
        var channel_weights = std.mem.zeroes([4][4]TpmiCf);
        tpmiProductChannelWeight(nof_rx, h, weights, &channel_weights);
        var layer_sinr = std.mem.zeroes([4]f32);
        tpmiCalculateMeanLayerSinr(N, &channel_weights, nof_rx, noise_variance, &layer_sinr);
        var sum: f32 = 0.0;
        var i: u32 = 0;
        while (i < N) : (i += 1) {
            sum += layer_sinr[i];
        }
        const avg_sinr = sum / @as(f32, @floatFromInt(N));
        if (avg_sinr > best_sinr) {
            best_sinr_layer = layer_sinr;
            best_sinr = avg_sinr;
            best_tpmi = tpmi;
        }
    }
    var info = std.mem.zeroes(TpmiLayerInfo);
    info.tpmi = best_tpmi;
    info.avg_sinr_db = tpmiToDb(best_sinr);
    var i: u32 = 0;
    while (i < N) : (i += 1) {
        info.sinr_db_layer[i] = tpmiToDb(best_sinr_layer[i]);
    }
    info.nof_layers = N;
    return info;
}

pub fn tpmiSelect2Layer(
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    nof_tx: u32,
    noise_variance: f32,
    codebook_subset: u32,
) TpmiLayerInfo {
    var codebook: []const PrecodingMatrix = undefined;
    var tpmi_end: u32 = 0;
    if (nof_tx == 2) {
        codebook = tpmi_codebook_2layer_2port[0..];
        if (codebook_subset == 2) {
            tpmi_end = 1;
        } else if (codebook_subset == 0 or codebook_subset == 1) {
            tpmi_end = @intCast(codebook.len);
        }
    } else {
        codebook = tpmi_codebook_2layer_4port[0..];
        if (codebook_subset == 0) {
            tpmi_end = @intCast(codebook.len);
        } else if (codebook_subset == 1) {
            tpmi_end = 14;
        } else if (codebook_subset == 2) {
            tpmi_end = 6;
        }
    }
    return tpmiSelectMultiLayer(2, h, nof_rx, noise_variance, codebook, tpmi_end);
}

pub fn tpmiSelect3Layer(
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    noise_variance: f32,
    codebook_subset: u32,
) TpmiLayerInfo {
    const codebook = tpmi_codebook_3layer_4port[0..];
    var tpmi_end: u32 = 0;
    if (codebook_subset == 0) {
        tpmi_end = @intCast(codebook.len);
    } else if (codebook_subset == 1) {
        tpmi_end = 3;
    } else if (codebook_subset == 2) {
        tpmi_end = 1;
    }
    return tpmiSelectMultiLayer(3, h, nof_rx, noise_variance, codebook, tpmi_end);
}

pub fn tpmiSelect4Layer(
    h: *const [4][4]TpmiCf,
    nof_rx: u32,
    noise_variance: f32,
    codebook_subset: u32,
) TpmiLayerInfo {
    const codebook = tpmi_codebook_4layer_4port[0..];
    var tpmi_end: u32 = 0;
    if (codebook_subset == 0) {
        tpmi_end = @intCast(codebook.len);
    } else if (codebook_subset == 1) {
        tpmi_end = 3;
    } else if (codebook_subset == 2) {
        tpmi_end = 1;
    }
    return tpmiSelectMultiLayer(4, h, nof_rx, noise_variance, codebook, tpmi_end);
}

pub export fn srsran_ran_zig_pusch_tpmi_select(
    nof_rx_ports: u32,
    nof_tx_ports: u32,
    channel_opt: ?[*]const TpmiCf,
    noise_variance: f32,
    max_rank: u32,
    codebook_subset: u32,
    out_opt: ?*TpmiSelectInfo,
) callconv(.c) c_int {
    const out = out_opt orelse return 1;
    out.* = std.mem.zeroes(TpmiSelectInfo);
    if (nof_rx_ports < 1 or nof_rx_ports > 4 or nof_tx_ports < 1 or nof_tx_ports > 4) return 2;
    const channel = channel_opt orelse return 1;
    var h = std.mem.zeroes([4][4]TpmiCf);
    var rx: u32 = 0;
    while (rx < nof_rx_ports) : (rx += 1) {
        var tx: u32 = 0;
        while (tx < nof_tx_ports) : (tx += 1) {
            h[rx][tx] = channel[rx * 4 + tx];
        }
    }
    var max_nof_layers = @min(nof_tx_ports, nof_rx_ports);
    max_nof_layers = @min(max_nof_layers, max_rank);
    var count: u32 = 0;
    if (max_nof_layers >= 1) {
        out.layers[count] = tpmiSelect1Layer(&h, nof_rx_ports, nof_tx_ports, noise_variance, codebook_subset);
        count += 1;
    }
    if (max_nof_layers >= 2) {
        out.layers[count] = tpmiSelect2Layer(&h, nof_rx_ports, nof_tx_ports, noise_variance, codebook_subset);
        count += 1;
    }
    if (max_nof_layers >= 3 and nof_tx_ports == 4 and nof_rx_ports == 4) {
        out.layers[count] = tpmiSelect3Layer(&h, nof_rx_ports, noise_variance, codebook_subset);
        count += 1;
    }
    if (max_nof_layers >= 4 and nof_tx_ports == 4 and nof_rx_ports == 4) {
        out.layers[count] = tpmiSelect4Layer(&h, nof_rx_ports, noise_variance, codebook_subset);
        count += 1;
    }
    out.nof_layers = count;
    return 0;
}
