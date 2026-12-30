// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of the srsvec vector primitives.
//!
//! This is the first migration pilot. The public C ABI is declared in
//! include/srsran/zig/srsvec.h and preserves the existing srsvec span semantics.

const std = @import("std");
const builtin = @import("builtin");

const has_avx512_convert = builtin.os.tag == .linux and
    builtin.cpu.arch == .x86_64 and
    builtin.cpu.has(.x86, .avx512f) and
    builtin.cpu.has(.x86, .avx512bw);

comptime {
    if (has_avx512_convert) {
        asm (
            \\.text
            \\.globl srsvec_cvt_f32_i16_avx512
            \\.type srsvec_cvt_f32_i16_avx512, @function
            \\srsvec_cvt_f32_i16_avx512:
            \\  vbroadcastss %xmm0, %zmm0
            \\  movq %rdx, %r8
            \\  xorl %eax, %eax
            \\  xorl %ecx, %ecx
            \\1:
            \\  vmulps (%rsi,%rax), %zmm0, %zmm1
            \\  vmulps 64(%rsi,%rax), %zmm0, %zmm2
            \\  vmulps 128(%rsi,%rax), %zmm0, %zmm3
            \\  vmulps 192(%rsi,%rax), %zmm0, %zmm4
            \\  vcvtps2dq {rn-sae}, %zmm1, %zmm1
            \\  vcvtps2dq {rn-sae}, %zmm2, %zmm2
            \\  vcvtps2dq {rn-sae}, %zmm3, %zmm3
            \\  vcvtps2dq {rn-sae}, %zmm4, %zmm4
            \\  vpmovsdw %zmm1, (%rdi,%rcx)
            \\  vpmovsdw %zmm2, 32(%rdi,%rcx)
            \\  vpmovsdw %zmm3, 64(%rdi,%rcx)
            \\  vpmovsdw %zmm4, 96(%rdi,%rcx)
            \\  addq $256, %rax
            \\  addq $128, %rcx
            \\  decq %r8
            \\  jnz 1b
            \\  vzeroupper
            \\  ret
            \\.size srsvec_cvt_f32_i16_avx512, .-srsvec_cvt_f32_i16_avx512
            \\.section .note.GNU-stack,"",@progbits
        );
    }
}

extern fn srsvec_cvt_f32_i16_avx512(z: [*]i16, x: [*]const f32, blocks: usize, scale: f32) void;

const Vec8f = @Vector(8, f32);
const Vec16f = @Vector(16, f32);
const Vec4f = @Vector(4, f32);
const Vec8i16 = @Vector(8, i16);
const Vec16i16 = @Vector(16, i16);
const c_even_mask = @Vector(8, i32){ 0, 0, 2, 2, 4, 4, 6, 6 };
const c_odd_mask = @Vector(8, i32){ 1, 1, 3, 3, 5, 5, 7, 7 };
const c_swap_mask = @Vector(8, i32){ 1, 0, 3, 2, 5, 4, 7, 6 };
const c_conj_mask = @Vector(8, f32){ 1.0, -1.0, 1.0, -1.0, 1.0, -1.0, 1.0, -1.0 };
const c_mul_sign = @Vector(8, f32){ -1.0, 1.0, -1.0, 1.0, -1.0, 1.0, -1.0, 1.0 };
const c_compact_mask = @Vector(4, i32){ 0, 2, 4, 6 };
const c_compact8_mask = @Vector(8, i32){ 0, 2, 4, 6, ~@as(i32, 0), ~@as(i32, 2), ~@as(i32, 4), ~@as(i32, 6) };

fn loadVec8(p: [*]const f32) Vec8f {
    const q: *align(1) const Vec8f = @ptrCast(p);
    return q.*;
}

fn storeVec8(p: [*]f32, v: Vec8f) void {
    const q: *align(1) Vec8f = @ptrCast(p);
    q.* = v;
}

fn loadVec16(p: [*]const f32) Vec16f {
    const q: *align(1) const Vec16f = @ptrCast(p);
    return q.*;
}

fn storeVec16(p: [*]f32, v: Vec16f) void {
    const q: *align(1) Vec16f = @ptrCast(p);
    q.* = v;
}

fn loadVec4(p: [*]const f32) Vec4f {
    const q: *align(1) const Vec4f = @ptrCast(p);
    return q.*;
}

fn storeVec4(p: [*]f32, v: Vec4f) void {
    const q: *align(1) Vec4f = @ptrCast(p);
    q.* = v;
}

const simd_f32_len: usize = std.simd.suggestVectorLength(f32) orelse 4;
const FloatVec = if (simd_f32_len >= 16) Vec16f else if (simd_f32_len >= 8) Vec8f else Vec4f;
const float_vec_len: usize = if (simd_f32_len >= 16) 16 else if (simd_f32_len >= 8) 8 else 4;
const ComplexVec = if (simd_f32_len >= 8) Vec8f else Vec4f;
const complex_vec_len: usize = if (simd_f32_len >= 8) 8 else 4;

fn loadFloatVec(p: [*]const f32) FloatVec {
    const q: *align(1) const FloatVec = @ptrCast(p);
    return q.*;
}

fn storeFloatVec(p: [*]f32, v: FloatVec) void {
    const q: *align(1) FloatVec = @ptrCast(p);
    q.* = v;
}

fn loadComplexVec(p: [*]const f32) ComplexVec {
    const q: *align(1) const ComplexVec = @ptrCast(p);
    return q.*;
}

fn storeComplexVec(p: [*]f32, v: ComplexVec) void {
    const q: *align(1) ComplexVec = @ptrCast(p);
    q.* = v;
}

fn complexEvenMask(comptime N: usize) @Vector(N, i32) {
    var out: [N]i32 = undefined;
    for (0..N) |i| out[i] = @intCast(i & ~@as(usize, 1));
    return out;
}

fn complexOddMask(comptime N: usize) @Vector(N, i32) {
    var out: [N]i32 = undefined;
    for (0..N) |i| out[i] = @intCast((i & ~@as(usize, 1)) + 1);
    return out;
}

fn complexSwapMask(comptime N: usize) @Vector(N, i32) {
    var out: [N]i32 = undefined;
    for (0..N) |i| out[i] = @intCast(i ^ 1);
    return out;
}

fn complexSignMask(comptime N: usize) @Vector(N, f32) {
    var out: [N]f32 = undefined;
    for (0..N) |i| out[i] = if (i % 2 == 0) -1.0 else 1.0;
    return out;
}

fn complexConjMask(comptime N: usize) @Vector(N, f32) {
    var out: [N]f32 = undefined;
    for (0..N) |i| out[i] = if (i % 2 == 0) 1.0 else -1.0;
    return out;
}

const has_fast_fma = if (builtin.cpu.arch.isX86()) builtin.cpu.has(.x86, .fma) else false;

fn complexMulGeneric(comptime N: usize, x: @Vector(N, f32), y: @Vector(N, f32)) @Vector(N, f32) {
    const xr = @shuffle(f32, x, undefined, complexEvenMask(N));
    const xi = @shuffle(f32, x, undefined, complexOddMask(N));
    const y_swap = @shuffle(f32, y, undefined, complexSwapMask(N));
    const y_signed = y_swap * complexSignMask(N);
    if (comptime has_fast_fma) {
        return @mulAdd(@Vector(N, f32), xr, y, xi * y_signed);
    }
    return xr * y + xi * y_signed;
}

fn complexMulVec(x: ComplexVec, y: ComplexVec) ComplexVec {
    return complexMulGeneric(complex_vec_len, x, y);
}

fn complexConjMulVec(x: ComplexVec, y: ComplexVec) ComplexVec {
    return complexMulGeneric(complex_vec_len, x, y * comptime complexConjMask(complex_vec_len));
}

const FloatBinaryOp = enum { add, sub, mul };

inline fn applyFloatBinaryOp(comptime op: FloatBinaryOp, a: FloatVec, b: FloatVec) FloatVec {
    return switch (op) {
        .add => a + b,
        .sub => a - b,
        .mul => a * b,
    };
}

fn floatBinaryOpF32(comptime op: FloatBinaryOp, z: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    var i: usize = 0;
    const chunk = 4 * float_vec_len;
    while (i + chunk <= z.len) : (i += chunk) {
        const x0 = loadFloatVec(x.ptr + i);
        const y0 = loadFloatVec(y.ptr + i);
        const x1 = loadFloatVec(x.ptr + i + float_vec_len);
        const y1 = loadFloatVec(y.ptr + i + float_vec_len);
        const x2 = loadFloatVec(x.ptr + i + 2 * float_vec_len);
        const y2 = loadFloatVec(y.ptr + i + 2 * float_vec_len);
        const x3 = loadFloatVec(x.ptr + i + 3 * float_vec_len);
        const y3 = loadFloatVec(y.ptr + i + 3 * float_vec_len);
        storeFloatVec(z.ptr + i, applyFloatBinaryOp(op, x0, y0));
        storeFloatVec(z.ptr + i + float_vec_len, applyFloatBinaryOp(op, x1, y1));
        storeFloatVec(z.ptr + i + 2 * float_vec_len, applyFloatBinaryOp(op, x2, y2));
        storeFloatVec(z.ptr + i + 3 * float_vec_len, applyFloatBinaryOp(op, x3, y3));
    }
    while (i + float_vec_len <= z.len) : (i += float_vec_len) {
        storeFloatVec(z.ptr + i, applyFloatBinaryOp(op, loadFloatVec(x.ptr + i), loadFloatVec(y.ptr + i)));
    }
    while (i < z.len) : (i += 1) {
        z[i] = applyFloatBinaryOp(op, @splat(x[i]), @splat(y[i]))[0];
    }
}

/// Adds two float vectors: z[i] = x[i] + y[i].
pub fn addF32(z: []f32, x: []const f32, y: []const f32) void {
    floatBinaryOpF32(.add, z, x, y);
}

/// Adds two signed 16-bit integer vectors using wrapping two's-complement arithmetic.
pub fn addI16(z: []i16, x: []const i16, y: []const i16) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi +% yi;
    }
}

/// Adds two signed 8-bit integer vectors using wrapping two's-complement arithmetic.
pub fn addI8(z: []i8, x: []const i8, y: []const i8) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi +% yi;
    }
}

/// Subtracts two float vectors: z[i] = x[i] - y[i].
pub fn subtractF32(z: []f32, x: []const f32, y: []const f32) void {
    floatBinaryOpF32(.sub, z, x, y);
}

/// Subtracts two signed 16-bit integer vectors using wrapping two's-complement arithmetic.
pub fn subtractI16(z: []i16, x: []const i16, y: []const i16) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi -% yi;
    }
}

/// Subtracts two signed 8-bit integer vectors using wrapping two's-complement arithmetic.
pub fn subtractI8(z: []i8, x: []const i8, y: []const i8) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*zi, xi, yi| {
        zi.* = xi -% yi;
    }
}

/// Clips real samples to [-threshold, threshold], returning the number of clipped samples.
pub fn clipF32(y: []f32, x: []const f32, threshold: f32) u32 {
    std.debug.assert(x.len == y.len);

    var nof_clipped: u32 = 0;
    for (x, 0..) |v, i| {
        var out = v;
        if (v > threshold) {
            out = threshold;
            nof_clipped += 1;
        } else if (v < -threshold) {
            out = -threshold;
            nof_clipped += 1;
        }
        y[i] = out;
    }
    return nof_clipped;
}

/// Clips complex sample magnitudes to threshold, where input/output are interleaved (real, imag) pairs.
pub fn clipMagnitudeF32(y: []f32, x: []const f32, threshold: f32) u32 {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len % 2 == 0);

    var nof_clipped: u32 = 0;
    var i: usize = 0;
    const n_vec = x.len - (x.len % 8);
    const threshold_vec: Vec8f = @splat(threshold);
    const one_vec: Vec8f = @splat(1.0);
    while (i < n_vec) : (i += 8) {
        const xv = loadVec8(x.ptr + i);
        const abs2 = xv * xv;
        const re2 = @shuffle(f32, abs2, undefined, c_even_mask);
        const im2 = @shuffle(f32, abs2, undefined, c_odd_mask);
        const mag = @sqrt(re2 + im2);
        const mask = mag > threshold_vec;
        const scale = @select(f32, mask, threshold_vec / mag, one_vec);
        storeVec8(y.ptr + i, xv * scale);
        inline for (0..8) |k| {
            if ((k % 2 == 0) and mask[k]) {
                nof_clipped += 1;
            }
        }
    }
    while (i < x.len) : (i += 2) {
        const re = x[i];
        const im = x[i + 1];
        const magnitude = @sqrt(re * re + im * im);
        if (magnitude > threshold) {
            const scale = threshold / magnitude;
            y[i] = re * scale;
            y[i + 1] = im * scale;
            nof_clipped += 1;
        } else {
            y[i] = re;
            y[i + 1] = im;
        }
    }
    return nof_clipped;
}

pub const MaxResult = struct {
    index: usize,
    value: f32,
};

/// Finds the first occurrence of value in input, returning input.len when not found.
pub fn findU8(input: []const u8, value: u8) usize {
    for (input, 0..) |v, i| {
        if (v == value) {
            return i;
        }
    }
    return input.len;
}

/// Finds the first complex sample with maximum squared magnitude.
pub fn maxAbsElementCf32(x: []const f32) MaxResult {
    std.debug.assert(x.len % 2 == 0);

    var max_index: usize = 0;
    var max_abs2: f32 = 0.0;
    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const re = x[2 * i];
        const im = x[2 * i + 1];
        const abs2 = re * re + im * im;
        if (abs2 > max_abs2) {
            max_index = i;
            max_abs2 = abs2;
        }
    }
    return .{ .index = max_index, .value = max_abs2 };
}

/// Finds the first float with maximum value, matching the C++ baseline (initial maximum is zero).
pub fn maxElementF32(x: []const f32) MaxResult {
    var max_index: usize = 0;
    var max_value: f32 = 0.0;
    for (x, 0..) |v, i| {
        if (v > max_value) {
            max_index = i;
            max_value = v;
        }
    }
    return .{ .index = max_index, .value = max_value };
}

/// Counts complex samples where either the real or imaginary part exceeds threshold in absolute value.
pub fn countIfPartAbsGreaterThanCf32(x: []const f32, threshold: f32) u32 {
    std.debug.assert(x.len % 2 == 0);

    var count: u32 = 0;
    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const re = x[2 * i];
        const im = x[2 * i + 1];
        const abs_re = if (re < 0.0) -re else re;
        const abs_im = if (im < 0.0) -im else im;
        if (abs_re > threshold or abs_im > threshold) {
            count += 1;
        }
    }
    return count;
}

/// Sums all float samples, returning 0 for empty input.
pub fn accumulateF32(x: []const f32) f32 {
    var result: f32 = 0.0;
    for (x) |v| {
        result += v;
    }
    return result;
}

/// Divides two float vectors entry-wise, producing zero for abnormal inputs.
pub fn divideF32(result: []f32, numerator: []const f32, denominator: []const f32) void {
    std.debug.assert(result.len == numerator.len);
    std.debug.assert(result.len == denominator.len);

    for (result, numerator, denominator) |*out, num, den| {
        if (!std.math.isNormal(num) or !std.math.isNormal(den)) {
            out.* = 0.0;
            continue;
        }
        out.* = num / den;
    }
}

pub fn bf16ToF32(bits: u16) f32 {
    const raw: u32 = @as(u32, bits) << 16;
    return @bitCast(raw);
}

/// Converts a float to bf16 using the same round-to-nearest-even rule as the C++ baseline.
pub fn f32ToBf16Bits(value: f32) u16 {
    var bits: u32 = @bitCast(value);
    bits +%= 0x7fff + ((bits >> 16) & 1);
    return @intCast(bits >> 16);
}

/// Computes element-wise squared modulus of interleaved complex float input.
pub fn modulusSquareF32(result: []f32, input: []const f32) void {
    std.debug.assert(input.len == result.len * 2);

    var i: usize = 0;
    var oi: usize = 0;
    const n_vec16 = input.len - (input.len % 16);
    while (i < n_vec16) : ({
        i += 16;
        oi += 8;
    }) {
        const x0 = loadVec8(input.ptr + i);
        const x1 = loadVec8(input.ptr + i + 8);
        const s0 = x0 * x0;
        const s1 = x1 * x1;
        const sum0 = @shuffle(f32, s0, undefined, c_even_mask) + @shuffle(f32, s0, undefined, c_odd_mask);
        const sum1 = @shuffle(f32, s1, undefined, c_even_mask) + @shuffle(f32, s1, undefined, c_odd_mask);
        storeVec8(result.ptr + oi, @shuffle(f32, sum0, sum1, c_compact8_mask));
    }
    const n_vec8 = input.len - (input.len % 8);
    while (i < n_vec8) : ({
        i += 8;
        oi += 4;
    }) {
        const x = loadVec8(input.ptr + i);
        const x2 = x * x;
        const even = @shuffle(f32, x2, undefined, c_even_mask);
        const odd = @shuffle(f32, x2, undefined, c_odd_mask);
        const sums = even + odd;
        storeVec4(result.ptr + oi, @shuffle(f32, sums, undefined, c_compact_mask));
    }
    while (i < input.len) : ({
        i += 2;
        oi += 1;
    }) {
        const re = input[i];
        const im = input[i + 1];
        result[oi] = re * re + im * im;
    }
}

/// Computes element-wise squared modulus of interleaved complex float input plus offset.
pub fn modulusSquareAndAddF32(result: []f32, input: []const f32, offset: []const f32) void {
    std.debug.assert(input.len == result.len * 2);
    std.debug.assert(offset.len == result.len);

    var i: usize = 0;
    var oi: usize = 0;
    const n_vec16 = input.len - (input.len % 16);
    while (i < n_vec16) : ({
        i += 16;
        oi += 8;
    }) {
        const x0 = loadVec8(input.ptr + i);
        const x1 = loadVec8(input.ptr + i + 8);
        const s0 = x0 * x0;
        const s1 = x1 * x1;
        const sum0 = @shuffle(f32, s0, undefined, c_even_mask) + @shuffle(f32, s0, undefined, c_odd_mask);
        const sum1 = @shuffle(f32, s1, undefined, c_even_mask) + @shuffle(f32, s1, undefined, c_odd_mask);
        const compact = @shuffle(f32, sum0, sum1, c_compact8_mask);
        storeVec8(result.ptr + oi, compact + loadVec8(offset.ptr + oi));
    }
    const n_vec8 = input.len - (input.len % 8);
    while (i < n_vec8) : ({
        i += 8;
        oi += 4;
    }) {
        const x = loadVec8(input.ptr + i);
        const x2 = x * x;
        const even = @shuffle(f32, x2, undefined, c_even_mask);
        const odd = @shuffle(f32, x2, undefined, c_odd_mask);
        const sums = even + odd;
        const compact = @shuffle(f32, sums, undefined, c_compact_mask);
        storeVec4(result.ptr + oi, compact + loadVec4(offset.ptr + oi));
    }
    while (i < input.len) : ({
        i += 2;
        oi += 1;
    }) {
        const re = input[i];
        const im = input[i + 1];
        result[oi] = re * re + im * im + offset[oi];
    }
}

/// Computes element-wise squared modulus of interleaved complex bf16 input.
pub fn modulusSquareBf16(result: []f32, input: []const u16) void {
    std.debug.assert(input.len == result.len * 2);

    for (result, 0..) |*out, i| {
        const re = bf16ToF32(input[2 * i]);
        const im = bf16ToF32(input[2 * i + 1]);
        out.* = re * re + im * im;
    }
}

/// Computes element-wise squared modulus of interleaved complex bf16 input plus offset.
pub fn modulusSquareAndAddBf16(result: []f32, input: []const u16, offset: []const f32) void {
    std.debug.assert(input.len == result.len * 2);
    std.debug.assert(offset.len == result.len);

    for (result, offset, 0..) |*out, off, i| {
        const re = bf16ToF32(input[2 * i]);
        const im = bf16ToF32(input[2 * i + 1]);
        out.* = re * re + im * im + off;
    }
}

/// Computes and unwraps the arguments of interleaved complex float samples.
pub fn unwrapArgumentsF32(arguments: []f32, cplx_numbers: []const f32) void {
    std.debug.assert(cplx_numbers.len == arguments.len * 2);
    if (arguments.len == 0) {
        return;
    }

    for (arguments, 0..) |*arg, i| {
        arg.* = std.math.atan2(cplx_numbers[2 * i + 1], cplx_numbers[2 * i]);
    }

    const width: f32 = std.math.pi;
    var k: f32 = 0.0;
    for (arguments[0 .. arguments.len - 1], 1..) |*arg, i| {
        const old_a = arg.*;
        const next_a = arguments[i];
        arg.* += 2.0 * k * width;
        const jump = next_a - old_a;
        if (@abs(jump) > width) {
            k -= if (jump < 0.0) -1.0 else 1.0;
        }
    }
    arguments[arguments.len - 1] += 2.0 * k * width;
}

/// Multiplies two float vectors entry-wise.
pub fn prodF32(z: []f32, x: []const f32, y: []const f32) void {
    floatBinaryOpF32(.mul, z, x, y);
}

/// Multiplies two signed 16-bit integer vectors using wrapping two's-complement arithmetic.
pub fn prodI16(z: []i16, x: []const i16, y: []const i16) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);

    for (z, x, y) |*out, xi, yi| {
        out.* = xi *% yi;
    }
}

fn complexBinaryOpF32(comptime conj: bool, z: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    var i: usize = 0;
    const chunk = 4 * complex_vec_len;
    while (i + chunk <= x.len) : (i += chunk) {
        const x0 = loadComplexVec(x.ptr + i);
        const y0 = loadComplexVec(y.ptr + i);
        const x1 = loadComplexVec(x.ptr + i + complex_vec_len);
        const y1 = loadComplexVec(y.ptr + i + complex_vec_len);
        const x2 = loadComplexVec(x.ptr + i + 2 * complex_vec_len);
        const y2 = loadComplexVec(y.ptr + i + 2 * complex_vec_len);
        const x3 = loadComplexVec(x.ptr + i + 3 * complex_vec_len);
        const y3 = loadComplexVec(y.ptr + i + 3 * complex_vec_len);
        const y0m = if (comptime conj) y0 * comptime complexConjMask(complex_vec_len) else y0;
        const y1m = if (comptime conj) y1 * comptime complexConjMask(complex_vec_len) else y1;
        const y2m = if (comptime conj) y2 * comptime complexConjMask(complex_vec_len) else y2;
        const y3m = if (comptime conj) y3 * comptime complexConjMask(complex_vec_len) else y3;
        storeComplexVec(z.ptr + i, complexMulVec(x0, y0m));
        storeComplexVec(z.ptr + i + complex_vec_len, complexMulVec(x1, y1m));
        storeComplexVec(z.ptr + i + 2 * complex_vec_len, complexMulVec(x2, y2m));
        storeComplexVec(z.ptr + i + 3 * complex_vec_len, complexMulVec(x3, y3m));
    }
    while (i + complex_vec_len <= x.len) : (i += complex_vec_len) {
        const xv = loadComplexVec(x.ptr + i);
        const yv = loadComplexVec(y.ptr + i);
        const yvm = if (comptime conj) yv * comptime complexConjMask(complex_vec_len) else yv;
        storeComplexVec(z.ptr + i, complexMulVec(xv, yvm));
    }
    while (i < x.len) : (i += 2) {
        const xr = x[i];
        const xi = x[i + 1];
        const yr = y[i];
        const yi = if (conj) -y[i + 1] else y[i + 1];
        z[i] = xr * yr - xi * yi;
        z[i + 1] = xr * yi + xi * yr;
    }
}

/// Multiplies two interleaved complex float vectors.
pub fn prodCf32(z: []f32, x: []const f32, y: []const f32) void {
    complexBinaryOpF32(false, z, x, y);
}

/// Multiplies two interleaved complex float vectors, conjugating the second operand.
pub fn prodConjCf32(z: []f32, x: []const f32, y: []const f32) void {
    complexBinaryOpF32(true, z, x, y);
}

/// Multiplies complex samples by a complex exponential.
pub fn prodCexpF32(out: []f32, input: []const f32, norm_freq: f32, initial_phase: f32) void {
    std.debug.assert(out.len == input.len);
    std.debug.assert(input.len % 2 == 0);

    const two_pi: f32 = 2.0 * std.math.pi;
    const osc_angle = two_pi * norm_freq;
    const osc_re = std.math.cos(osc_angle);
    const osc_im = std.math.sin(osc_angle);
    var phase_re = std.math.cos(initial_phase);
    var phase_im = std.math.sin(initial_phase);

    const nof_samples = input.len / 2;
    for (0..nof_samples) |i| {
        const xr = input[2 * i];
        const xi = input[2 * i + 1];
        out[2 * i] = xr * phase_re - xi * phase_im;
        out[2 * i + 1] = xr * phase_im + xi * phase_re;

        const next_re = phase_re * osc_re - phase_im * osc_im;
        const next_im = phase_re * osc_im + phase_im * osc_re;
        phase_re = next_re;
        phase_im = next_im;
    }
}

/// Multiplies a float vector by a scalar.
pub fn scProdF32(z: []f32, x: []const f32, h: f32) void {
    std.debug.assert(x.len == z.len);
    var i: usize = 0;
    const hv: FloatVec = @splat(h);
    const chunk = 4 * float_vec_len;
    while (i + chunk <= z.len) : (i += chunk) {
        const x0 = loadFloatVec(x.ptr + i);
        const x1 = loadFloatVec(x.ptr + i + float_vec_len);
        const x2 = loadFloatVec(x.ptr + i + 2 * float_vec_len);
        const x3 = loadFloatVec(x.ptr + i + 3 * float_vec_len);
        storeFloatVec(z.ptr + i, x0 * hv);
        storeFloatVec(z.ptr + i + float_vec_len, x1 * hv);
        storeFloatVec(z.ptr + i + 2 * float_vec_len, x2 * hv);
        storeFloatVec(z.ptr + i + 3 * float_vec_len, x3 * hv);
    }
    while (i + float_vec_len <= z.len) : (i += float_vec_len) {
        storeFloatVec(z.ptr + i, loadFloatVec(x.ptr + i) * hv);
    }
    while (i < z.len) : (i += 1) {
        z[i] = x[i] * h;
    }
}

/// Multiplies an i16 vector by a scalar using wrapping arithmetic.
pub fn scProdI16(z: []i16, x: []const i16, h: i16) void {
    std.debug.assert(x.len == z.len);
    for (z, x) |*out, xi| {
        out.* = xi *% h;
    }
}

/// Multiplies interleaved complex float samples by a complex scalar.
pub fn scProdCf32(z: []f32, x: []const f32, h_re: f32, h_im: f32) void {
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    var hv: ComplexVec = undefined;
    inline for (0..complex_vec_len) |k| {
        hv[k] = if (k % 2 == 0) h_re else h_im;
    }
    var i: usize = 0;
    const chunk = 4 * complex_vec_len;
    while (i + chunk <= x.len) : (i += chunk) {
        const x0 = loadComplexVec(x.ptr + i);
        const x1 = loadComplexVec(x.ptr + i + complex_vec_len);
        const x2 = loadComplexVec(x.ptr + i + 2 * complex_vec_len);
        const x3 = loadComplexVec(x.ptr + i + 3 * complex_vec_len);
        storeComplexVec(z.ptr + i, complexMulVec(x0, hv));
        storeComplexVec(z.ptr + i + complex_vec_len, complexMulVec(x1, hv));
        storeComplexVec(z.ptr + i + 2 * complex_vec_len, complexMulVec(x2, hv));
        storeComplexVec(z.ptr + i + 3 * complex_vec_len, complexMulVec(x3, hv));
    }
    while (i + complex_vec_len <= x.len) : (i += complex_vec_len) {
        storeComplexVec(z.ptr + i, complexMulVec(loadComplexVec(x.ptr + i), hv));
    }
    while (i < x.len) : (i += 2) {
        const xr = x[i];
        const xi = x[i + 1];
        z[i] = xr * h_re - xi * h_im;
        z[i + 1] = xr * h_im + xi * h_re;
    }
}

/// Multiplies interleaved complex bf16 samples by a complex float scalar.
pub fn scProdBf16Cf32(z: []u16, x: []const u16, h_re: f32, h_im: f32) void {
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const xr = bf16ToF32(x[2 * i]);
        const xi = bf16ToF32(x[2 * i + 1]);
        const zr = xr * h_re - xi * h_im;
        const zi = xr * h_im + xi * h_re;
        z[2 * i] = f32ToBf16Bits(zr);
        z[2 * i + 1] = f32ToBf16Bits(zi);
    }
}

/// Multiplies interleaved complex bf16 samples by a float scalar.
pub fn scProdBf16F32(z: []u16, x: []const u16, h: f32) void {
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    for (x, 0..) |sample, i| {
        z[i] = f32ToBf16Bits(bf16ToF32(sample) * h);
    }
}

/// Scales interleaved complex float samples and converts them to complex bf16.
pub fn scProdCf32ToBf16F32(z: []u16, x: []const f32, h: f32) void {
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len % 2 == 0);

    for (x, 0..) |sample, i| {
        z[i] = f32ToBf16Bits(sample * h);
    }
}

fn readBit(buf: []const u8, pos: usize) u8 {
    const shift: u3 = @intCast(7 - (pos % 8));
    return (buf[pos / 8] >> shift) & 1;
}

fn writeBit(buf: []u8, pos: usize, value: u8) void {
    const shift: u3 = @intCast(7 - (pos % 8));
    const mask: u8 = @as(u8, 1) << shift;
    if ((value & 1) != 0) {
        buf[pos / 8] |= mask;
    } else {
        buf[pos / 8] &= ~mask;
    }
}

/// Unpacks the lowest nof_bits of value, most-significant bit first, into byte-per-bit output.
pub fn bitUnpackU32(bits: []u8, value: u32, nof_bits: u32) void {
    std.debug.assert(nof_bits <= 32);
    std.debug.assert(bits.len >= nof_bits);
    for (0..nof_bits) |i| {
        const shift: u5 = @intCast(nof_bits - i - 1);
        bits[i] = @intCast((value >> shift) & 1);
    }
}

/// Packs byte-per-bit input into the lowest nof_bits of value, most-significant bit first.
pub fn bitPackU32(bits: []const u8, nof_bits: u32, out: *u32) void {
    std.debug.assert(nof_bits <= 32);
    std.debug.assert(bits.len >= nof_bits);
    var value: u32 = 0;
    for (0..nof_bits) |i| {
        const shift: u5 = @intCast(nof_bits - i - 1);
        value |= @as(u32, bits[i] & 1) << shift;
    }
    out.* = value;
}

/// Unpacks packed_bits from a packed_buf byte buffer into byte-per-bit output.
pub fn bitUnpackBytes(unpacked: []u8, packed_buf: []const u8, packed_bits: usize, offset: usize) void {
    std.debug.assert(offset <= packed_bits and unpacked.len <= packed_bits - offset);
    std.debug.assert(packed_buf.len >= (packed_bits + 7) / 8);
    for (0..unpacked.len) |i| {
        unpacked[i] = readBit(packed_buf, offset + i);
    }
}

/// Packs byte-per-bit input into a packed_buf byte buffer at the given bit offset, preserving other bits.
pub fn bitPackBytes(packed_buf: []u8, packed_bits: usize, offset: usize, unpacked: []const u8) void {
    std.debug.assert(offset <= packed_bits and unpacked.len <= packed_bits - offset);
    std.debug.assert(packed_buf.len >= (packed_bits + 7) / 8);
    for (unpacked, 0..) |bit, i| {
        writeBit(packed_buf, offset + i, bit);
    }
}

/// Copies output_bits bits from input byte buffer starting at startpos into output starting at bit zero.
pub fn bitCopyFromBytes(
    output: []u8,
    output_bits: usize,
    input: []const u8,
    input_bits: usize,
    startpos: usize,
) void {
    std.debug.assert(startpos <= input_bits and output_bits <= input_bits - startpos);
    std.debug.assert(output.len >= (output_bits + 7) / 8);
    std.debug.assert(input.len >= (input_bits + 7) / 8);

    const nof_output_bytes = (output_bits + 7) / 8;
    for (0..nof_output_bytes) |i| {
        output[i] = 0;
    }
    for (0..output_bits) |i| {
        writeBit(output, i, readBit(input, startpos + i));
    }
}

/// Copies nof_bits between bit buffers at arbitrary offsets, preserving bits outside the destination range.
pub fn bitCopyBuffers(
    output: []u8,
    output_bits: usize,
    out_offset: usize,
    input: []const u8,
    input_bits: usize,
    in_offset: usize,
    nof_bits: usize,
) void {
    std.debug.assert(in_offset <= input_bits and nof_bits <= input_bits - in_offset);
    std.debug.assert(out_offset <= output_bits and nof_bits <= output_bits - out_offset);
    std.debug.assert(output.len >= (output_bits + 7) / 8);
    std.debug.assert(input.len >= (input_bits + 7) / 8);

    for (0..nof_bits) |i| {
        writeBit(output, out_offset + i, readBit(input, in_offset + i));
    }
}

fn bitUnpackU32Raw(bits: ?[*]u8, bits_len: usize, value: u32, nof_bits: u32) c_int {
    if (nof_bits > 32 or bits_len < nof_bits) return -1;
    if (nof_bits == 0) return 0;
    const out = bits orelse return -1;
    bitUnpackU32(out[0..bits_len], value, nof_bits);
    return 0;
}

fn bitPackU32Raw(bits: ?[*]const u8, bits_len: usize, nof_bits: u32, out: ?*u32) c_int {
    if (nof_bits > 32 or bits_len < nof_bits) return -1;
    const result = out orelse return -1;
    if (nof_bits == 0) {
        result.* = 0;
        return 0;
    }
    const in = bits orelse return -1;
    bitPackU32(in[0..bits_len], nof_bits, result);
    return 0;
}

fn bitUnpackBytesRaw(
    unpacked: ?[*]u8,
    unpacked_len: usize,
    packed_buf: ?[*]const u8,
    packed_bits: usize,
    offset: usize,
) c_int {
    if (offset > packed_bits or unpacked_len > packed_bits - offset) return -1;
    if (unpacked_len == 0) return 0;
    const out = unpacked orelse return -1;
    const in = packed_buf orelse return -1;
    const packed_len = (packed_bits + 7) / 8;
    bitUnpackBytes(out[0..unpacked_len], in[0..packed_len], packed_bits, offset);
    return 0;
}

fn bitPackBytesRaw(
    packed_buf: ?[*]u8,
    packed_bits: usize,
    offset: usize,
    unpacked: ?[*]const u8,
    unpacked_len: usize,
) c_int {
    if (offset > packed_bits or unpacked_len > packed_bits - offset) return -1;
    if (unpacked_len == 0) return 0;
    const out = packed_buf orelse return -1;
    const in = unpacked orelse return -1;
    const packed_len = (packed_bits + 7) / 8;
    bitPackBytes(out[0..packed_len], packed_bits, offset, in[0..unpacked_len]);
    return 0;
}

fn bitCopyFromBytesRaw(
    output: ?[*]u8,
    output_bits: usize,
    input: ?[*]const u8,
    input_bits: usize,
    startpos: usize,
) c_int {
    if (startpos > input_bits or output_bits > input_bits - startpos) return -1;
    if (output_bits == 0) return 0;
    const out = output orelse return -1;
    const in = input orelse return -1;
    bitCopyFromBytes(
        out[0 .. (output_bits + 7) / 8],
        output_bits,
        in[0 .. (input_bits + 7) / 8],
        input_bits,
        startpos,
    );
    return 0;
}

fn bitCopyBuffersRaw(
    output: ?[*]u8,
    output_bits: usize,
    out_offset: usize,
    input: ?[*]const u8,
    input_bits: usize,
    in_offset: usize,
    nof_bits: usize,
) c_int {
    if (in_offset > input_bits or nof_bits > input_bits - in_offset) return -1;
    if (out_offset > output_bits or nof_bits > output_bits - out_offset) return -1;
    if (nof_bits == 0) return 0;
    const out = output orelse return -1;
    const in = input orelse return -1;
    bitCopyBuffers(
        out[0 .. (output_bits + 7) / 8],
        output_bits,
        out_offset,
        in[0 .. (input_bits + 7) / 8],
        input_bits,
        in_offset,
        nof_bits,
    );
    return 0;
}

fn roundClampI16(value: f32) i16 {
    const rounded = @round(value);
    if (rounded >= 32767.0) {
        return std.math.maxInt(i16);
    }
    if (rounded <= -32768.0) {
        return std.math.minInt(i16);
    }
    return @intFromFloat(rounded);
}

fn convertVec16F32ToI16(v: Vec16f, scale: f32) Vec16i16 {
    const scale_v: Vec16f = @splat(scale);
    const magic_v: Vec16f = @splat(12582912.0);
    const min_v: Vec16f = @splat(12582912.0 - 32768.0);
    const max_v: Vec16f = @splat(12582912.0 + 32767.0);
    // Multiply and add 1.5 * 2^23 separately to match the C++ SIMD rounding
    // (single-precision product followed by round-to-nearest-even), then
    // saturate to the int16 range. The low 16 mantissa bits hold the result.
    const scaled = v * scale_v;
    const biased = @min(@max(scaled + magic_v, min_v), max_v);
    const rounded_bits: @Vector(16, i32) = @bitCast(biased);
    return @truncate(rounded_bits);
}

/// Converts scaled float samples to i16 using rounding.
pub fn convertF32ToI16(z: []i16, x: []const f32, scale: f32) void {
    std.debug.assert(x.len == z.len);
    var i: usize = 0;
    if (comptime has_avx512_convert) {
        const blocks = x.len / 64;
        if (blocks != 0) {
            srsvec_cvt_f32_i16_avx512(z.ptr, x.ptr, blocks, scale);
            i = blocks * 64;
        }
    }
    const n_vec16 = x.len - (x.len % 16);
    while (i < n_vec16) : (i += 16) {
        const q: *align(1) Vec16i16 = @ptrCast(z.ptr + i);
        q.* = convertVec16F32ToI16(loadVec16(x.ptr + i), scale);
    }
    while (i < x.len) : (i += 1) {
        z[i] = roundClampI16(x[i] * scale);
    }
}

/// Converts i16 samples to scaled float using reciprocal gain.
pub fn convertI16ToF32(z: []f32, x: []const i16, scale: f32) void {
    std.debug.assert(x.len == z.len);
    const gain: f32 = 1.0 / scale;
    const gain_v: Vec16f = @splat(gain);
    var i: usize = 0;
    if (comptime simd_f32_len >= 16) {
        while (i + 64 <= x.len) : (i += 64) {
            const q0: *align(1) const Vec16i16 = @ptrCast(x.ptr + i);
            const q1: *align(1) const Vec16i16 = @ptrCast(x.ptr + i + 16);
            const q2: *align(1) const Vec16i16 = @ptrCast(x.ptr + i + 32);
            const q3: *align(1) const Vec16i16 = @ptrCast(x.ptr + i + 48);
            const f0: Vec16f = @floatFromInt(@as(@Vector(16, i32), @intCast(q0.*)));
            const f1: Vec16f = @floatFromInt(@as(@Vector(16, i32), @intCast(q1.*)));
            const f2: Vec16f = @floatFromInt(@as(@Vector(16, i32), @intCast(q2.*)));
            const f3: Vec16f = @floatFromInt(@as(@Vector(16, i32), @intCast(q3.*)));
            storeVec16(z.ptr + i, f0 * gain_v);
            storeVec16(z.ptr + i + 16, f1 * gain_v);
            storeVec16(z.ptr + i + 32, f2 * gain_v);
            storeVec16(z.ptr + i + 48, f3 * gain_v);
        }
    }
    const n_vec32 = x.len - (x.len % 32);
    while (i < n_vec32) : (i += 32) {
        const q0: *align(1) const Vec16i16 = @ptrCast(x.ptr + i);
        const q1: *align(1) const Vec16i16 = @ptrCast(x.ptr + i + 16);
        const f0: Vec16f = @floatFromInt(@as(@Vector(16, i32), @intCast(q0.*)));
        const f1: Vec16f = @floatFromInt(@as(@Vector(16, i32), @intCast(q1.*)));
        storeVec16(z.ptr + i, f0 * gain_v);
        storeVec16(z.ptr + i + 16, f1 * gain_v);
    }
    const n_vec16 = x.len - (x.len % 16);
    while (i < n_vec16) : (i += 16) {
        const q: *align(1) const Vec16i16 = @ptrCast(x.ptr + i);
        const as_i32: @Vector(16, i32) = @intCast(q.*);
        const as_f: Vec16f = @floatFromInt(as_i32);
        storeVec16(z.ptr + i, as_f * gain_v);
    }
    while (i < x.len) : (i += 1) {
        z[i] = @as(f32, @floatFromInt(x[i])) * gain;
    }
}

/// Converts float samples to bf16 bit patterns.
pub fn convertF32ToBf16(z: []u16, x: []const f32) void {
    std.debug.assert(x.len == z.len);
    for (z, x) |*out, xi| {
        out.* = f32ToBf16Bits(xi);
    }
}

/// Converts bf16 bit patterns to float samples.
pub fn convertBf16ToF32(z: []f32, x: []const u16) void {
    std.debug.assert(x.len == z.len);
    for (z, x) |*out, xi| {
        out.* = bf16ToF32(xi);
    }
}

/// Converts scaled bf16 samples to i16 using rounding.
pub fn convertBf16ToI16(z: []i16, x: []const u16, scale: f32) void {
    std.debug.assert(x.len == z.len);
    for (z, x) |*out, xi| {
        out.* = roundClampI16(bf16ToF32(xi) * scale);
    }
}

/// Converts i16 samples to bf16 using reciprocal scale.
pub fn convertI16ToBf16(z: []u16, x: []const i16, scale: f32) void {
    std.debug.assert(x.len == z.len);
    const gain: f32 = 1.0 / scale;
    for (z, x) |*out, xi| {
        out.* = f32ToBf16Bits(@as(f32, @floatFromInt(xi)) * gain);
    }
}

/// Converts i16 samples to bf16 using a per-element scale.
pub fn convertI16ToBf16Scaled(z: []u16, x: []const i16, scale: []const f32) void {
    std.debug.assert(x.len == z.len);
    std.debug.assert(x.len == scale.len);
    for (z, x, scale) |*out, xi, si| {
        out.* = f32ToBf16Bits(@as(f32, @floatFromInt(xi)) * si);
    }
}

fn convertF32ToI16Raw(z: ?[*]i16, x: ?[*]const f32, len: usize, scale: f32) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const in = x orelse return -1;
    convertF32ToI16(out[0..len], in[0..len], scale);
    return 0;
}

fn convertI16ToF32Raw(z: ?[*]f32, x: ?[*]const i16, len: usize, scale: f32) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const in = x orelse return -1;
    convertI16ToF32(out[0..len], in[0..len], scale);
    return 0;
}

fn convertF32ToBf16Raw(z: ?[*]u16, x: ?[*]const f32, len: usize) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const in = x orelse return -1;
    convertF32ToBf16(out[0..len], in[0..len]);
    return 0;
}

fn convertBf16ToF32Raw(z: ?[*]f32, x: ?[*]const u16, len: usize) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const in = x orelse return -1;
    convertBf16ToF32(out[0..len], in[0..len]);
    return 0;
}

fn convertBf16ToI16Raw(z: ?[*]i16, x: ?[*]const u16, len: usize, scale: f32) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const in = x orelse return -1;
    convertBf16ToI16(out[0..len], in[0..len], scale);
    return 0;
}

fn convertI16ToBf16Raw(z: ?[*]u16, x: ?[*]const i16, len: usize, scale: f32) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const in = x orelse return -1;
    convertI16ToBf16(out[0..len], in[0..len], scale);
    return 0;
}

fn convertI16ToBf16ScaledRaw(
    z: ?[*]u16,
    x: ?[*]const i16,
    scale: ?[*]const f32,
    len: usize,
) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const in = x orelse return -1;
    const sc = scale orelse return -1;
    convertI16ToBf16Scaled(out[0..len], in[0..len], sc[0..len]);
    return 0;
}

/// Accumulates x * y into out using the central/valid convolution alignment.
pub fn multiplyAndAccumulateF32(out: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(out.len == x.len);
    std.debug.assert(y.len <= x.len);
    if (y.len == 0) {
        return;
    }

    const y_mid = y.len / 2;
    const out_start = y_mid - (if (y.len % 2 == 0) @as(usize, 1) else 0);
    for (0..y.len) |m| {
        const y_index = y.len - 1 - m;
        const x_end = @min(x.len, x.len - y.len + m + 1);
        const x_chunk = x[m..x_end];
        for (x_chunk, 0..) |xv, i| {
            out[i + out_start] += xv * y[y_index];
        }
    }
}

/// Accumulates complex x * real y into complex out.
pub fn multiplyAndAccumulateCf32F32(out: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(out.len == x.len);
    std.debug.assert(x.len % 2 == 0);
    std.debug.assert(y.len <= x.len / 2);
    if (y.len == 0) {
        return;
    }

    const nof_x = x.len / 2;
    const y_mid = y.len / 2;
    const out_start = y_mid - (if (y.len % 2 == 0) @as(usize, 1) else 0);
    for (0..y.len) |m| {
        const y_index = y.len - 1 - m;
        const x_end = @min(nof_x, nof_x - y.len + m + 1);
        const x_chunk = x[2 * m .. 2 * x_end];
        for (0..x_chunk.len / 2) |i| {
            const out_index = out_start + i;
            out[2 * out_index] += x_chunk[2 * i] * y[y_index];
            out[2 * out_index + 1] += x_chunk[2 * i + 1] * y[y_index];
        }
    }
}

/// Accumulates real x * complex y into complex out.
pub fn multiplyAndAccumulateF32Cf32(out: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(out.len == 2 * x.len);
    std.debug.assert(y.len % 2 == 0);
    std.debug.assert(y.len / 2 <= x.len);
    if (y.len == 0) {
        return;
    }

    const nof_y = y.len / 2;
    const y_mid = nof_y / 2;
    const out_start = y_mid - (if (nof_y % 2 == 0) @as(usize, 1) else 0);
    for (0..nof_y) |m| {
        const y_index = nof_y - 1 - m;
        const x_end = @min(x.len, x.len - nof_y + m + 1);
        const x_chunk = x[m..x_end];
        for (x_chunk, 0..) |xv, i| {
            const out_index = out_start + i;
            out[2 * out_index] += xv * y[2 * y_index];
            out[2 * out_index + 1] += xv * y[2 * y_index + 1];
        }
    }
}

/// Full convolution central/valid section for real input and kernel.
pub fn convolutionSameF32(out: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(out.len == x.len);
    @memset(out, 0.0);
    if (y.len == 0 or x.len == 0) return;
    std.debug.assert(y.len <= x.len);

    const y_mid = y.len / 2;
    var out_end = x.len - y_mid;
    var i_out: usize = 0;
    var n_els = y_mid + 1;
    while (n_els < y.len) : (n_els += 1) {
        var acc: f32 = 0.0;
        for (0..n_els) |i| {
            acc += x[i] * y[n_els - 1 - i];
        }
        out[i_out] = acc;
        i_out += 1;
    }

    multiplyAndAccumulateF32(out, x, y);

    const start = i_out;
    var k = x.len - out_end + start;
    while (k > start) : (k -= 1) {
        var acc: f32 = 0.0;
        const x_off = x.len - k;
        const y_off = y.len - k;
        for (0..k) |i| {
            acc += x[x_off + i] * y[y_off + (k - 1 - i)];
        }
        out[out_end] = acc;
        out_end += 1;
    }
}

/// Full convolution central/valid section for real input and complex kernel.
pub fn convolutionSameF32Cf32(out: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(out.len == 2 * x.len);
    std.debug.assert(y.len % 2 == 0);
    @memset(out, 0.0);
    const y_len = y.len / 2;
    if (y_len == 0 or x.len == 0) return;
    std.debug.assert(y_len <= x.len);

    const y_mid = y_len / 2;
    var out_end = x.len - y_mid;
    var i_out: usize = 0;
    var n_els = y_mid + 1;
    while (n_els < y_len) : (n_els += 1) {
        var re: f32 = 0.0;
        var im: f32 = 0.0;
        for (0..n_els) |i| {
            const xv = x[i];
            const yi = n_els - 1 - i;
            re += xv * y[2 * yi];
            im += xv * y[2 * yi + 1];
        }
        out[2 * i_out] = re;
        out[2 * i_out + 1] = im;
        i_out += 1;
    }

    multiplyAndAccumulateF32Cf32(out, x, y);

    const start = i_out;
    var k = x.len - out_end + start;
    while (k > start) : (k -= 1) {
        var re: f32 = 0.0;
        var im: f32 = 0.0;
        const x_off = x.len - k;
        const y_off = y_len - k;
        for (0..k) |i| {
            const xv = x[x_off + i];
            const yi = y_off + (k - 1 - i);
            re += xv * y[2 * yi];
            im += xv * y[2 * yi + 1];
        }
        out[2 * out_end] = re;
        out[2 * out_end + 1] = im;
        out_end += 1;
    }
}

/// Full convolution central/valid section for complex input and real kernel.
pub fn convolutionSameCf32F32(out: []f32, x: []const f32, y: []const f32) void {
    std.debug.assert(out.len == x.len);
    std.debug.assert(x.len % 2 == 0);
    @memset(out, 0.0);
    const x_len = x.len / 2;
    if (y.len == 0 or x_len == 0) return;
    std.debug.assert(y.len <= x_len);

    const y_mid = y.len / 2;
    var out_end = x_len - y_mid;
    var i_out: usize = 0;
    var n_els = y_mid + 1;
    while (n_els < y.len) : (n_els += 1) {
        var re: f32 = 0.0;
        var im: f32 = 0.0;
        for (0..n_els) |i| {
            const xr = x[2 * i];
            const xi = x[2 * i + 1];
            const yv = y[n_els - 1 - i];
            re += xr * yv;
            im += xi * yv;
        }
        out[2 * i_out] = re;
        out[2 * i_out + 1] = im;
        i_out += 1;
    }

    multiplyAndAccumulateCf32F32(out, x, y);

    const start = i_out;
    var k = x_len - out_end + start;
    while (k > start) : (k -= 1) {
        var re: f32 = 0.0;
        var im: f32 = 0.0;
        const x_off = x_len - k;
        const y_off = y.len - k;
        for (0..k) |i| {
            const xr = x[2 * (x_off + i)];
            const xi = x[2 * (x_off + i) + 1];
            const yv = y[y_off + (k - 1 - i)];
            re += xr * yv;
            im += xi * yv;
        }
        out[2 * out_end] = re;
        out[2 * out_end + 1] = im;
        out_end += 1;
    }
}

fn convolutionSameF32Raw(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) c_int {
    if (y_len > x_len) return -1;
    if (x_len == 0) return 0;
    const out_ptr = out orelse return -1;
    const x_ptr = if (x) |p| p else return -1;
    const y_ptr = if (y_len == 0) null else (y orelse return -1);
    convolutionSameF32(out_ptr[0..x_len], x_ptr[0..x_len], if (y_ptr) |p| p[0..y_len] else &.{});
    return 0;
}

fn convolutionSameF32Cf32Raw(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) c_int {
    if (y_len > x_len or x_len > std.math.maxInt(usize) / 2 or y_len > std.math.maxInt(usize) / 2) return -1;
    if (x_len == 0) return 0;
    const out_ptr = out orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = if (y_len == 0) null else (y orelse return -1);
    convolutionSameF32Cf32(
        out_ptr[0 .. x_len * 2],
        x_ptr[0..x_len],
        if (y_ptr) |p| p[0 .. y_len * 2] else &.{},
    );
    return 0;
}

fn convolutionSameCf32F32Raw(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) c_int {
    if (y_len > x_len or x_len > std.math.maxInt(usize) / 2) return -1;
    if (x_len == 0) return 0;
    const out_ptr = out orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = if (y_len == 0) null else (y orelse return -1);
    convolutionSameCf32F32(
        out_ptr[0 .. x_len * 2],
        x_ptr[0 .. x_len * 2],
        if (y_ptr) |p| p[0..y_len] else &.{},
    );
    return 0;
}

fn macF32Raw(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) c_int {
    if (y_len > x_len) {
        return -1;
    }
    if (x_len == 0) {
        return 0;
    }

    const out_ptr = out orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse if (y_len == 0) null else return -1;
    multiplyAndAccumulateF32(out_ptr[0..x_len], x_ptr[0..x_len], if (y_ptr) |p| p[0..y_len] else &.{});
    return 0;
}

fn macCf32F32Raw(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) c_int {
    if (y_len > x_len or x_len > std.math.maxInt(usize) / 2) {
        return -1;
    }
    if (x_len == 0) {
        return 0;
    }

    const out_ptr = out orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse if (y_len == 0) null else return -1;
    multiplyAndAccumulateCf32F32(out_ptr[0 .. x_len * 2], x_ptr[0 .. x_len * 2], if (y_ptr) |p| p[0..y_len] else &.{});
    return 0;
}

fn macF32Cf32Raw(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) c_int {
    if (y_len > x_len or x_len > std.math.maxInt(usize) / 2) {
        return -1;
    }
    if (x_len == 0) {
        return 0;
    }

    const out_ptr = out orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse if (y_len == 0) null else return -1;
    multiplyAndAccumulateF32Cf32(out_ptr[0 .. x_len * 2], x_ptr[0..x_len], if (y_ptr) |p| p[0 .. y_len * 2] else &.{});
    return 0;
}

pub const ComplexF32 = struct {
    re: f32,
    im: f32,
};

/// Computes sum(x[i] * conj(y[i])) for interleaved complex float vectors.
pub fn dotProdCf32(x: []const f32, y: []const f32) ComplexF32 {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len % 2 == 0);

    var acc: ComplexVec = @splat(0.0);
    var i: usize = 0;
    const n_vec = x.len - (x.len % complex_vec_len);
    while (i < n_vec) : (i += complex_vec_len) {
        acc += complexConjMulVec(loadComplexVec(x.ptr + i), loadComplexVec(y.ptr + i));
    }
    var re: f32 = 0.0;
    var im: f32 = 0.0;
    inline for (0..complex_vec_len / 2) |k| {
        re += acc[2 * k];
        im += acc[2 * k + 1];
    }
    while (i < x.len) : (i += 2) {
        const xr = x[i];
        const xi = x[i + 1];
        const yr = y[i];
        const yi = y[i + 1];
        re += xr * yr + xi * yi;
        im += xi * yr - xr * yi;
    }
    return .{ .re = re, .im = im };
}

/// Computes sum(x[i] * conj(y[i])) where x is complex float and y is complex bf16.
pub fn dotProdCf32Bf16(x: []const f32, y: []const u16) ComplexF32 {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len % 2 == 0);

    var re: f32 = 0.0;
    var im: f32 = 0.0;
    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        const xr = x[2 * i];
        const xi = x[2 * i + 1];
        const yr = bf16ToF32(y[2 * i]);
        const yi = bf16ToF32(y[2 * i + 1]);
        re += xr * yr + xi * yi;
        im += xi * yr - xr * yi;
    }
    return .{ .re = re, .im = im };
}

/// Computes average complex sample power.
pub fn averagePowerCf32(x: []const f32) f32 {
    std.debug.assert(x.len % 2 == 0);
    const nof_samples = x.len / 2;
    if (nof_samples == 0) {
        return 0.0;
    }

    var acc: Vec8f = @splat(0.0);
    var i: usize = 0;
    const n_vec = x.len - (x.len % 8);
    while (i < n_vec) : (i += 8) {
        const xv = loadVec8(x.ptr + i);
        const x2 = xv * xv;
        acc += @shuffle(f32, x2, undefined, c_even_mask) + @shuffle(f32, x2, undefined, c_odd_mask);
    }
    var result: f32 = 0.0;
    inline for (0..4) |k| {
        result += acc[2 * k];
    }
    while (i < x.len) : (i += 2) {
        const re = x[i];
        const im = x[i + 1];
        result += re * re + im * im;
    }
    return result / @as(f32, @floatFromInt(nof_samples));
}

/// Computes average complex sample power for bf16 input.
pub fn averagePowerCbf16(x: []const u16) f32 {
    std.debug.assert(x.len % 2 == 0);
    const nof_samples = x.len / 2;
    if (nof_samples == 0) {
        return 0.0;
    }

    var result: f32 = 0.0;
    for (0..nof_samples) |i| {
        const re = bf16ToF32(x[2 * i]);
        const im = bf16ToF32(x[2 * i + 1]);
        result += re * re + im * im;
    }
    return result / @as(f32, @floatFromInt(nof_samples));
}

fn dotProdCf32Raw(
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
    out_re: ?*f32,
    out_im: ?*f32,
) c_int {
    if (len == 0) {
        if (out_re) |out| out.* = 0.0;
        if (out_im) |out| out.* = 0.0;
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    const re = out_re orelse return -1;
    const im = out_im orelse return -1;
    const result = dotProdCf32(x_ptr[0 .. len * 2], y_ptr[0 .. len * 2]);
    re.* = result.re;
    im.* = result.im;
    return 0;
}

fn dotProdCf32Bf16Raw(
    x: ?[*]const f32,
    y: ?[*]const u16,
    len: usize,
    out_re: ?*f32,
    out_im: ?*f32,
) c_int {
    if (len == 0) {
        if (out_re) |out| out.* = 0.0;
        if (out_im) |out| out.* = 0.0;
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    const re = out_re orelse return -1;
    const im = out_im orelse return -1;
    const result = dotProdCf32Bf16(x_ptr[0 .. len * 2], y_ptr[0 .. len * 2]);
    re.* = result.re;
    im.* = result.im;
    return 0;
}

fn averagePowerCf32Raw(x: ?[*]const f32, len: usize, out: ?*f32) c_int {
    if (len == 0) {
        if (out) |result| result.* = 0.0;
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const x_ptr = x orelse return -1;
    const result = out orelse return -1;
    result.* = averagePowerCf32(x_ptr[0 .. len * 2]);
    return 0;
}

fn averagePowerCbf16Raw(x: ?[*]const u16, len: usize, out: ?*f32) c_int {
    if (len == 0) {
        if (out) |result| result.* = 0.0;
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const x_ptr = x orelse return -1;
    const result = out orelse return -1;
    result.* = averagePowerCbf16(x_ptr[0 .. len * 2]);
    return 0;
}

fn scProdF32Raw(z: ?[*]f32, x: ?[*]const f32, h: f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdF32(out[0..len], x_ptr[0..len], h);
    return 0;
}

fn scProdI16Raw(z: ?[*]i16, x: ?[*]const i16, h: i16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdI16(out[0..len], x_ptr[0..len], h);
    return 0;
}

fn scProdCf32Raw(
    z: ?[*]f32,
    x: ?[*]const f32,
    h_re: f32,
    h_im: f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdCf32(out[0 .. len * 2], x_ptr[0 .. len * 2], h_re, h_im);
    return 0;
}

fn scProdBf16Cf32Raw(
    z: ?[*]u16,
    x: ?[*]const u16,
    h_re: f32,
    h_im: f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdBf16Cf32(out[0 .. len * 2], x_ptr[0 .. len * 2], h_re, h_im);
    return 0;
}

fn scProdBf16F32Raw(z: ?[*]u16, x: ?[*]const u16, h: f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdBf16F32(out[0 .. len * 2], x_ptr[0 .. len * 2], h);
    return 0;
}

fn scProdCf32ToBf16F32Raw(z: ?[*]u16, x: ?[*]const f32, h: f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    scProdCf32ToBf16F32(out[0 .. len * 2], x_ptr[0 .. len * 2], h);
    return 0;
}

fn prodF32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    prodF32(out[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn prodI16Raw(z: ?[*]i16, x: ?[*]const i16, y: ?[*]const i16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    prodI16(out[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn prodCf32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    prodCf32(out[0 .. len * 2], x_ptr[0 .. len * 2], y_ptr[0 .. len * 2]);
    return 0;
}

fn prodConjCf32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;
    prodConjCf32(out[0 .. len * 2], x_ptr[0 .. len * 2], y_ptr[0 .. len * 2]);
    return 0;
}

fn prodCexpF32Raw(
    out: ?[*]f32,
    input: ?[*]const f32,
    len: usize,
    norm_freq: f32,
    initial_phase: f32,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out_ptr = out orelse return -1;
    const in_ptr = input orelse return -1;
    prodCexpF32(out_ptr[0 .. len * 2], in_ptr[0 .. len * 2], norm_freq, initial_phase);
    return 0;
}

fn divideF32Raw(
    result: ?[*]f32,
    numerator: ?[*]const f32,
    denominator: ?[*]const f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }

    const out = result orelse return -1;
    const num = numerator orelse return -1;
    const den = denominator orelse return -1;

    divideF32(out[0..len], num[0..len], den[0..len]);
    return 0;
}

fn modulusSquareF32Raw(result: ?[*]f32, input: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = result orelse return -1;
    const in = input orelse return -1;
    modulusSquareF32(out[0..len], in[0 .. len * 2]);
    return 0;
}

fn modulusSquareAndAddF32Raw(
    result: ?[*]f32,
    input: ?[*]const f32,
    offset: ?[*]const f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = result orelse return -1;
    const in = input orelse return -1;
    const off = offset orelse return -1;
    modulusSquareAndAddF32(out[0..len], in[0 .. len * 2], off[0..len]);
    return 0;
}

fn modulusSquareBf16Raw(result: ?[*]f32, input: ?[*]const u16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = result orelse return -1;
    const in = input orelse return -1;
    modulusSquareBf16(out[0..len], in[0 .. len * 2]);
    return 0;
}

fn modulusSquareAndAddBf16Raw(
    result: ?[*]f32,
    input: ?[*]const u16,
    offset: ?[*]const f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const out = result orelse return -1;
    const in = input orelse return -1;
    const off = offset orelse return -1;
    modulusSquareAndAddBf16(out[0..len], in[0 .. len * 2], off[0..len]);
    return 0;
}

fn unwrapArgumentsF32Raw(
    arguments: ?[*]f32,
    cplx_numbers: ?[*]const f32,
    len: usize,
) c_int {
    if (len == 0) {
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const args = arguments orelse return -1;
    const cplx = cplx_numbers orelse return -1;
    unwrapArgumentsF32(args[0..len], cplx[0 .. len * 2]);
    return 0;
}

fn accumulateF32Raw(x: ?[*]const f32, len: usize, result: ?*f32) c_int {
    if (len == 0) {
        if (result) |out| {
            out.* = 0.0;
        }
        return 0;
    }

    const x_ptr = x orelse return -1;
    const out = result orelse return -1;
    out.* = accumulateF32(x_ptr[0..len]);
    return 0;
}

/// Sums interleaved complex float samples.
pub fn accumulateCf32(x: []const f32) ComplexF32 {
    std.debug.assert(x.len % 2 == 0);

    var re: f32 = 0.0;
    var im: f32 = 0.0;
    const nof_samples = x.len / 2;
    for (0..nof_samples) |i| {
        re += x[2 * i];
        im += x[2 * i + 1];
    }
    return .{ .re = re, .im = im };
}

fn accumulateCf32Raw(
    x: ?[*]const f32,
    len: usize,
    out_re: ?*f32,
    out_im: ?*f32,
) c_int {
    if (len == 0) {
        if (out_re) |out| out.* = 0.0;
        if (out_im) |out| out.* = 0.0;
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const x_ptr = x orelse return -1;
    const re = out_re orelse return -1;
    const im = out_im orelse return -1;
    const result = accumulateCf32(x_ptr[0 .. len * 2]);
    re.* = result.re;
    im.* = result.im;
    return 0;
}

pub fn copyBytes(dst: []u8, src: []const u8) void {
    std.debug.assert(dst.len == src.len);
    @memcpy(dst, src);
}

pub fn zeroBytes(buf: []u8) void {
    @memset(buf, 0);
}

/// Circularly shifts elements forward by shift positions (element size given in bytes).
pub fn circShiftForwardBytes(out: []u8, in: []const u8, elem_size: usize, shift: usize) void {
    std.debug.assert(out.len == in.len);
    std.debug.assert(elem_size > 0);
    std.debug.assert(out.len % elem_size == 0);
    const nof_elements = out.len / elem_size;
    std.debug.assert(shift <= nof_elements);

    const head_bytes = shift * elem_size;
    copyBytes(out[0..head_bytes], in[in.len - head_bytes ..]);
    copyBytes(out[head_bytes..], in[0 .. in.len - head_bytes]);
}

/// Circularly shifts elements backward by shift positions (element size given in bytes).
pub fn circShiftBackwardBytes(out: []u8, in: []const u8, elem_size: usize, shift: usize) void {
    std.debug.assert(out.len == in.len);
    std.debug.assert(elem_size > 0);
    std.debug.assert(out.len % elem_size == 0);
    const nof_elements = out.len / elem_size;
    std.debug.assert(shift <= nof_elements);

    const first_bytes = (nof_elements - shift) * elem_size;
    copyBytes(out[0..first_bytes], in[shift * elem_size ..]);
    copyBytes(out[first_bytes..], in[0 .. shift * elem_size]);
}

/// Returns true when two byte buffers have identical contents.
pub fn equalBytes(x: []const u8, y: []const u8) bool {
    if (x.len != y.len) return false;
    for (x, y) |xv, yv| {
        if (xv != yv) return false;
    }
    return true;
}

fn circShiftForwardBytesRaw(
    out: ?[*]u8,
    in: ?[*]const u8,
    nof_bytes: usize,
    elem_size: usize,
    shift: usize,
) c_int {
    if (elem_size == 0 or nof_bytes % elem_size != 0) return -1;
    if (shift > nof_bytes / elem_size) return -1;
    if (nof_bytes == 0) return 0;
    const out_ptr = out orelse return -1;
    const in_ptr = in orelse return -1;
    circShiftForwardBytes(out_ptr[0..nof_bytes], in_ptr[0..nof_bytes], elem_size, shift);
    return 0;
}

fn circShiftBackwardBytesRaw(
    out: ?[*]u8,
    in: ?[*]const u8,
    nof_bytes: usize,
    elem_size: usize,
    shift: usize,
) c_int {
    if (elem_size == 0 or nof_bytes % elem_size != 0) return -1;
    if (shift > nof_bytes / elem_size) return -1;
    if (nof_bytes == 0) return 0;
    const out_ptr = out orelse return -1;
    const in_ptr = in orelse return -1;
    circShiftBackwardBytes(out_ptr[0..nof_bytes], in_ptr[0..nof_bytes], elem_size, shift);
    return 0;
}

fn equalBytesRaw(
    x: ?[*]const u8,
    y: ?[*]const u8,
    len: usize,
    result: ?*u8,
) c_int {
    const out = result orelse return -1;
    if (len == 0) {
        out.* = 1;
        return 0;
    }
    const xp = x orelse return -1;
    const yp = y orelse return -1;
    out.* = @intFromBool(equalBytes(xp[0..len], yp[0..len]));
    return 0;
}

/// Fills dst by repeating the bytes of pattern.
pub fn fillPattern(dst: []u8, pattern: []const u8) void {
    std.debug.assert(pattern.len > 0);
    std.debug.assert(dst.len % pattern.len == 0);
    var i: usize = 0;
    while (i < dst.len) : (i += pattern.len) {
        @memcpy(dst[i .. i + pattern.len], pattern);
    }
}

fn fillBytesRaw(dst: ?[*]u8, len: usize, value: ?*const anyopaque, value_size: usize) c_int {
    if (value_size == 0) return -1;
    if (len == 0) return 0;
    if (len % value_size != 0) return -1;
    const out = dst orelse return -1;
    const val = value orelse return -1;
    const value_bytes: [*]const u8 = @ptrCast(val);
    fillPattern(out[0..len], value_bytes[0..value_size]);
    return 0;
}

/// Computes the mean of non-empty float samples.
pub fn meanF32(x: []const f32) f32 {
    std.debug.assert(x.len > 0);
    return accumulateF32(x) / @as(f32, @floatFromInt(x.len));
}

/// Computes the mean of non-empty interleaved complex float samples.
pub fn meanCf32(x: []const f32) ComplexF32 {
    std.debug.assert(x.len > 0);
    std.debug.assert(x.len % 2 == 0);
    const sum = accumulateCf32(x);
    const nof_samples: f32 = @floatFromInt(x.len / 2);
    return .{ .re = sum.re / nof_samples, .im = sum.im / nof_samples };
}

fn meanF32Raw(x: ?[*]const f32, len: usize, out: ?*f32) c_int {
    if (len == 0) {
        if (out) |result| result.* = 0.0;
        return 0;
    }
    const xp = x orelse return -1;
    const result = out orelse return -1;
    result.* = meanF32(xp[0..len]);
    return 0;
}

fn meanCf32Raw(x: ?[*]const f32, len: usize, out_re: ?*f32, out_im: ?*f32) c_int {
    if (len == 0) {
        if (out_re) |result| result.* = 0.0;
        if (out_im) |result| result.* = 0.0;
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) return -1;
    const xp = x orelse return -1;
    const re = out_re orelse return -1;
    const im = out_im orelse return -1;
    const result = meanCf32(xp[0 .. len * 2]);
    re.* = result.re;
    im.* = result.im;
    return 0;
}

fn copyBytesRaw(dst: ?[*]u8, src: ?[*]const u8, len: usize) c_int {
    if (len == 0) return 0;
    const out = dst orelse return -1;
    const in = src orelse return -1;
    copyBytes(out[0..len], in[0..len]);
    return 0;
}

fn zeroBytesRaw(buf: ?[*]u8, len: usize) c_int {
    if (len == 0) return 0;
    const out = buf orelse return -1;
    zeroBytes(out[0..len]);
    return 0;
}

pub fn binaryXorBytes(z: []u8, x: []const u8, y: []const u8) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);
    for (z, x, y) |*out, xi, yi| {
        out.* = xi ^ yi;
    }
}

pub fn binaryAndBytes(z: []u8, x: []const u8, y: []const u8) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);
    for (z, x, y) |*out, xi, yi| {
        out.* = xi & yi;
    }
}

pub fn binaryOrBytes(z: []u8, x: []const u8, y: []const u8) void {
    std.debug.assert(x.len == y.len);
    std.debug.assert(x.len == z.len);
    for (z, x, y) |*out, xi, yi| {
        out.* = xi | yi;
    }
}

fn binaryXorBytesRaw(z: ?[*]u8, x: ?[*]const u8, y: ?[*]const u8, len: usize) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const xp = x orelse return -1;
    const yp = y orelse return -1;
    binaryXorBytes(out[0..len], xp[0..len], yp[0..len]);
    return 0;
}

fn binaryAndBytesRaw(z: ?[*]u8, x: ?[*]const u8, y: ?[*]const u8, len: usize) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const xp = x orelse return -1;
    const yp = y orelse return -1;
    binaryAndBytes(out[0..len], xp[0..len], yp[0..len]);
    return 0;
}

fn binaryOrBytesRaw(z: ?[*]u8, x: ?[*]const u8, y: ?[*]const u8, len: usize) c_int {
    if (len == 0) return 0;
    const out = z orelse return -1;
    const xp = x orelse return -1;
    const yp = y orelse return -1;
    binaryOrBytes(out[0..len], xp[0..len], yp[0..len]);
    return 0;
}

fn findU8Raw(input: ?[*]const u8, len: usize, value: u8, index: ?*usize) c_int {
    if (len == 0) {
        if (index) |out| {
            out.* = 0;
        }
        return 0;
    }

    const input_ptr = input orelse return -1;
    const out = index orelse return -1;
    out.* = findU8(input_ptr[0..len], value);
    return 0;
}

fn maxAbsElementCf32Raw(
    x: ?[*]const f32,
    len: usize,
    index: ?*c_uint,
    value: ?*f32,
) c_int {
    if (len == 0) {
        if (index) |out| {
            out.* = 0;
        }
        if (value) |out| {
            out.* = 0.0;
        }
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const x_ptr = x orelse return -1;
    const out_index = index orelse return -1;
    const out_value = value orelse return -1;
    const result = maxAbsElementCf32(x_ptr[0 .. len * 2]);
    out_index.* = @intCast(result.index);
    out_value.* = result.value;
    return 0;
}

fn maxElementF32Raw(
    x: ?[*]const f32,
    len: usize,
    index: ?*c_uint,
    value: ?*f32,
) c_int {
    if (len == 0) {
        if (index) |out| {
            out.* = 0;
        }
        if (value) |out| {
            out.* = 0.0;
        }
        return 0;
    }

    const x_ptr = x orelse return -1;
    const out_index = index orelse return -1;
    const out_value = value orelse return -1;
    const result = maxElementF32(x_ptr[0..len]);
    out_index.* = @intCast(result.index);
    out_value.* = result.value;
    return 0;
}

fn countIfPartAbsGreaterThanCf32Raw(
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    count: ?*c_uint,
) c_int {
    if (len == 0) {
        if (count) |out| {
            out.* = 0;
        }
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const x_ptr = x orelse return -1;
    const out = count orelse return -1;
    out.* = @intCast(countIfPartAbsGreaterThanCf32(x_ptr[0 .. len * 2], threshold));
    return 0;
}

fn clipF32Raw(
    y: ?[*]f32,
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    nof_clipped: ?*c_uint,
) c_int {
    if (len == 0) {
        if (nof_clipped) |out| {
            out.* = 0;
        }
        return 0;
    }

    const y_ptr = y orelse return -1;
    const x_ptr = x orelse return -1;
    const out = nof_clipped orelse return -1;

    out.* = @intCast(clipF32(y_ptr[0..len], x_ptr[0..len], threshold));
    return 0;
}

fn clipMagnitudeF32Raw(
    y: ?[*]f32,
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    nof_clipped: ?*c_uint,
) c_int {
    if (len == 0) {
        if (nof_clipped) |out| {
            out.* = 0;
        }
        return 0;
    }
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }

    const y_ptr = y orelse return -1;
    const x_ptr = x orelse return -1;
    const out = nof_clipped orelse return -1;
    const n = len * 2;

    out.* = @intCast(clipMagnitudeF32(y_ptr[0..n], x_ptr[0..n], threshold));
    return 0;
}

fn addF32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    addF32(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn subtractF32Raw(z: ?[*]f32, x: ?[*]const f32, y: ?[*]const f32, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    subtractF32(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn subtractI16Raw(z: ?[*]i16, x: ?[*]const i16, y: ?[*]const i16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    subtractI16(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn subtractI8Raw(z: ?[*]i8, x: ?[*]const i8, y: ?[*]const i8, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    subtractI8(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn addI16Raw(z: ?[*]i16, x: ?[*]const i16, y: ?[*]const i16, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    addI16(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

fn addI8Raw(z: ?[*]i8, x: ?[*]const i8, y: ?[*]const i8, len: usize) c_int {
    if (len == 0) {
        return 0;
    }

    const z_ptr = z orelse return -1;
    const x_ptr = x orelse return -1;
    const y_ptr = y orelse return -1;

    addI8(z_ptr[0..len], x_ptr[0..len], y_ptr[0..len]);
    return 0;
}

pub export fn srsvec_zig_add_f32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return addF32Raw(z, x, y, len);
}

pub export fn srsvec_zig_add_i16(
    z: ?[*]i16,
    x: ?[*]const i16,
    y: ?[*]const i16,
    len: usize,
) callconv(.c) c_int {
    return addI16Raw(z, x, y, len);
}

pub export fn srsvec_zig_add_i8(
    z: ?[*]i8,
    x: ?[*]const i8,
    y: ?[*]const i8,
    len: usize,
) callconv(.c) c_int {
    return addI8Raw(z, x, y, len);
}

pub export fn srsvec_zig_add_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }
    return addF32Raw(z, x, y, len * 2);
}

pub export fn srsvec_zig_sub_f32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return subtractF32Raw(z, x, y, len);
}

pub export fn srsvec_zig_sub_i16(
    z: ?[*]i16,
    x: ?[*]const i16,
    y: ?[*]const i16,
    len: usize,
) callconv(.c) c_int {
    return subtractI16Raw(z, x, y, len);
}

pub export fn srsvec_zig_sub_i8(
    z: ?[*]i8,
    x: ?[*]const i8,
    y: ?[*]const i8,
    len: usize,
) callconv(.c) c_int {
    return subtractI8Raw(z, x, y, len);
}

pub export fn srsvec_zig_sub_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    if (len > std.math.maxInt(usize) / 2) {
        return -1;
    }
    return subtractF32Raw(z, x, y, len * 2);
}

pub export fn srsvec_zig_clip_f32(
    y: ?[*]f32,
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    nof_clipped: ?*c_uint,
) callconv(.c) c_int {
    return clipF32Raw(y, x, len, threshold, nof_clipped);
}

pub export fn srsvec_zig_clip_magnitude_f32(
    y: ?[*]f32,
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    nof_clipped: ?*c_uint,
) callconv(.c) c_int {
    return clipMagnitudeF32Raw(y, x, len, threshold, nof_clipped);
}

pub export fn srsvec_zig_accumulate_f32(
    x: ?[*]const f32,
    len: usize,
    result: ?*f32,
) callconv(.c) c_int {
    return accumulateF32Raw(x, len, result);
}

pub export fn srsvec_zig_accumulate_cf32(
    x: ?[*]const f32,
    len: usize,
    out_re: ?*f32,
    out_im: ?*f32,
) callconv(.c) c_int {
    return accumulateCf32Raw(x, len, out_re, out_im);
}

pub export fn srsvec_zig_copy_bytes(
    dst: ?[*]u8,
    src: ?[*]const u8,
    len: usize,
) callconv(.c) c_int {
    return copyBytesRaw(dst, src, len);
}

pub export fn srsvec_zig_fill_bytes(
    dst: ?[*]u8,
    len: usize,
    value: ?*const anyopaque,
    value_size: usize,
) callconv(.c) c_int {
    return fillBytesRaw(dst, len, value, value_size);
}

pub export fn srsvec_zig_mean_f32(
    x: ?[*]const f32,
    len: usize,
    out: ?*f32,
) callconv(.c) c_int {
    return meanF32Raw(x, len, out);
}

pub export fn srsvec_zig_mean_cf32(
    x: ?[*]const f32,
    len: usize,
    out_re: ?*f32,
    out_im: ?*f32,
) callconv(.c) c_int {
    return meanCf32Raw(x, len, out_re, out_im);
}

pub export fn srsvec_zig_zero_bytes(buf: ?[*]u8, len: usize) callconv(.c) c_int {
    return zeroBytesRaw(buf, len);
}

pub export fn srsvec_zig_circ_shift_forward_bytes(
    out: ?[*]u8,
    in: ?[*]const u8,
    nof_bytes: usize,
    elem_size: usize,
    shift: usize,
) callconv(.c) c_int {
    return circShiftForwardBytesRaw(out, in, nof_bytes, elem_size, shift);
}

pub export fn srsvec_zig_circ_shift_backward_bytes(
    out: ?[*]u8,
    in: ?[*]const u8,
    nof_bytes: usize,
    elem_size: usize,
    shift: usize,
) callconv(.c) c_int {
    return circShiftBackwardBytesRaw(out, in, nof_bytes, elem_size, shift);
}

pub export fn srsvec_zig_equal_bytes(
    x: ?[*]const u8,
    y: ?[*]const u8,
    len: usize,
    result: ?*u8,
) callconv(.c) c_int {
    return equalBytesRaw(x, y, len, result);
}

pub export fn srsvec_zig_binary_xor_bytes(
    z: ?[*]u8,
    x: ?[*]const u8,
    y: ?[*]const u8,
    len: usize,
) callconv(.c) c_int {
    return binaryXorBytesRaw(z, x, y, len);
}

pub export fn srsvec_zig_binary_and_bytes(
    z: ?[*]u8,
    x: ?[*]const u8,
    y: ?[*]const u8,
    len: usize,
) callconv(.c) c_int {
    return binaryAndBytesRaw(z, x, y, len);
}

pub export fn srsvec_zig_binary_or_bytes(
    z: ?[*]u8,
    x: ?[*]const u8,
    y: ?[*]const u8,
    len: usize,
) callconv(.c) c_int {
    return binaryOrBytesRaw(z, x, y, len);
}

pub export fn srsvec_zig_bit_unpack_u32(
    bits: ?[*]u8,
    bits_len: usize,
    value: u32,
    nof_bits: u32,
) callconv(.c) c_int {
    return bitUnpackU32Raw(bits, bits_len, value, nof_bits);
}

pub export fn srsvec_zig_bit_pack_u32(
    bits: ?[*]const u8,
    bits_len: usize,
    nof_bits: u32,
    value: ?*u32,
) callconv(.c) c_int {
    return bitPackU32Raw(bits, bits_len, nof_bits, value);
}

pub export fn srsvec_zig_bit_unpack_bytes(
    unpacked: ?[*]u8,
    unpacked_len: usize,
    packed_buf: ?[*]const u8,
    packed_bits: usize,
    offset: usize,
) callconv(.c) c_int {
    return bitUnpackBytesRaw(unpacked, unpacked_len, packed_buf, packed_bits, offset);
}

pub export fn srsvec_zig_bit_pack_bytes(
    packed_buf: ?[*]u8,
    packed_bits: usize,
    offset: usize,
    unpacked: ?[*]const u8,
    unpacked_len: usize,
) callconv(.c) c_int {
    return bitPackBytesRaw(packed_buf, packed_bits, offset, unpacked, unpacked_len);
}

pub export fn srsvec_zig_bit_copy_from_bytes(
    output: ?[*]u8,
    output_bits: usize,
    input: ?[*]const u8,
    input_bits: usize,
    startpos: usize,
) callconv(.c) c_int {
    return bitCopyFromBytesRaw(output, output_bits, input, input_bits, startpos);
}

pub export fn srsvec_zig_bit_copy_buffers(
    output: ?[*]u8,
    output_bits: usize,
    out_offset: usize,
    input: ?[*]const u8,
    input_bits: usize,
    in_offset: usize,
    nof_bits: usize,
) callconv(.c) c_int {
    return bitCopyBuffersRaw(output, output_bits, out_offset, input, input_bits, in_offset, nof_bits);
}

pub export fn srsvec_zig_convert_f32_to_i16(
    z: ?[*]i16,
    x: ?[*]const f32,
    len: usize,
    scale: f32,
) callconv(.c) c_int {
    return convertF32ToI16Raw(z, x, len, scale);
}

pub export fn srsvec_zig_convert_i16_to_f32(
    z: ?[*]f32,
    x: ?[*]const i16,
    len: usize,
    scale: f32,
) callconv(.c) c_int {
    return convertI16ToF32Raw(z, x, len, scale);
}

pub export fn srsvec_zig_convert_f32_to_bf16(
    z: ?[*]u16,
    x: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return convertF32ToBf16Raw(z, x, len);
}

pub export fn srsvec_zig_convert_bf16_to_f32(
    z: ?[*]f32,
    x: ?[*]const u16,
    len: usize,
) callconv(.c) c_int {
    return convertBf16ToF32Raw(z, x, len);
}

pub export fn srsvec_zig_convert_bf16_to_i16(
    z: ?[*]i16,
    x: ?[*]const u16,
    len: usize,
    scale: f32,
) callconv(.c) c_int {
    return convertBf16ToI16Raw(z, x, len, scale);
}

pub export fn srsvec_zig_convert_i16_to_bf16(
    z: ?[*]u16,
    x: ?[*]const i16,
    len: usize,
    scale: f32,
) callconv(.c) c_int {
    return convertI16ToBf16Raw(z, x, len, scale);
}

pub export fn srsvec_zig_convert_i16_to_bf16_scaled(
    z: ?[*]u16,
    x: ?[*]const i16,
    scale: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return convertI16ToBf16ScaledRaw(z, x, scale, len);
}

pub export fn srsvec_zig_convolution_same_f32(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) callconv(.c) c_int {
    return convolutionSameF32Raw(out, x, y, x_len, y_len);
}

pub export fn srsvec_zig_convolution_same_f32_cf32(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) callconv(.c) c_int {
    return convolutionSameF32Cf32Raw(out, x, y, x_len, y_len);
}

pub export fn srsvec_zig_convolution_same_cf32_f32(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) callconv(.c) c_int {
    return convolutionSameCf32F32Raw(out, x, y, x_len, y_len);
}

pub export fn srsvec_zig_mac_f32(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) callconv(.c) c_int {
    return macF32Raw(out, x, y, x_len, y_len);
}

pub export fn srsvec_zig_mac_cf32_f32(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) callconv(.c) c_int {
    return macCf32F32Raw(out, x, y, x_len, y_len);
}

pub export fn srsvec_zig_mac_f32_cf32(
    out: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    x_len: usize,
    y_len: usize,
) callconv(.c) c_int {
    return macF32Cf32Raw(out, x, y, x_len, y_len);
}

pub export fn srsvec_zig_dot_prod_cf32(
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
    out_re: ?*f32,
    out_im: ?*f32,
) callconv(.c) c_int {
    return dotProdCf32Raw(x, y, len, out_re, out_im);
}

pub export fn srsvec_zig_dot_prod_cf32_bf16(
    x: ?[*]const f32,
    y: ?[*]const u16,
    len: usize,
    out_re: ?*f32,
    out_im: ?*f32,
) callconv(.c) c_int {
    return dotProdCf32Bf16Raw(x, y, len, out_re, out_im);
}

pub export fn srsvec_zig_average_power_cf32(
    x: ?[*]const f32,
    len: usize,
    out: ?*f32,
) callconv(.c) c_int {
    return averagePowerCf32Raw(x, len, out);
}

pub export fn srsvec_zig_average_power_cbf16(
    x: ?[*]const u16,
    len: usize,
    out: ?*f32,
) callconv(.c) c_int {
    return averagePowerCbf16Raw(x, len, out);
}

pub export fn srsvec_zig_sc_prod_f32(
    z: ?[*]f32,
    x: ?[*]const f32,
    h: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdF32Raw(z, x, h, len);
}

pub export fn srsvec_zig_sc_prod_i16(
    z: ?[*]i16,
    x: ?[*]const i16,
    h: i16,
    len: usize,
) callconv(.c) c_int {
    return scProdI16Raw(z, x, h, len);
}

pub export fn srsvec_zig_sc_prod_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    h_re: f32,
    h_im: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdCf32Raw(z, x, h_re, h_im, len);
}

pub export fn srsvec_zig_sc_prod_bf16_cf32(
    z: ?[*]u16,
    x: ?[*]const u16,
    h_re: f32,
    h_im: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdBf16Cf32Raw(z, x, h_re, h_im, len);
}

pub export fn srsvec_zig_sc_prod_bf16_f32(
    z: ?[*]u16,
    x: ?[*]const u16,
    h: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdBf16F32Raw(z, x, h, len);
}

pub export fn srsvec_zig_sc_prod_cf32_to_bf16_f32(
    z: ?[*]u16,
    x: ?[*]const f32,
    h: f32,
    len: usize,
) callconv(.c) c_int {
    return scProdCf32ToBf16F32Raw(z, x, h, len);
}

pub export fn srsvec_zig_prod_f32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return prodF32Raw(z, x, y, len);
}

pub export fn srsvec_zig_prod_i16(
    z: ?[*]i16,
    x: ?[*]const i16,
    y: ?[*]const i16,
    len: usize,
) callconv(.c) c_int {
    return prodI16Raw(z, x, y, len);
}

pub export fn srsvec_zig_prod_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return prodCf32Raw(z, x, y, len);
}

pub export fn srsvec_zig_prod_conj_cf32(
    z: ?[*]f32,
    x: ?[*]const f32,
    y: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return prodConjCf32Raw(z, x, y, len);
}

pub export fn srsvec_zig_prod_cexp_cf32(
    out: ?[*]f32,
    input: ?[*]const f32,
    len: usize,
    norm_freq: f32,
    initial_phase: f32,
) callconv(.c) c_int {
    return prodCexpF32Raw(out, input, len, norm_freq, initial_phase);
}

pub export fn srsvec_zig_divide_f32(
    result: ?[*]f32,
    numerator: ?[*]const f32,
    denominator: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return divideF32Raw(result, numerator, denominator, len);
}

pub export fn srsvec_zig_modulus_square_f32(
    result: ?[*]f32,
    input: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return modulusSquareF32Raw(result, input, len);
}

pub export fn srsvec_zig_modulus_square_and_add_f32(
    result: ?[*]f32,
    input: ?[*]const f32,
    offset: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return modulusSquareAndAddF32Raw(result, input, offset, len);
}

pub export fn srsvec_zig_modulus_square_bf16(
    result: ?[*]f32,
    input: ?[*]const u16,
    len: usize,
) callconv(.c) c_int {
    return modulusSquareBf16Raw(result, input, len);
}

pub export fn srsvec_zig_modulus_square_and_add_bf16(
    result: ?[*]f32,
    input: ?[*]const u16,
    offset: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return modulusSquareAndAddBf16Raw(result, input, offset, len);
}

pub export fn srsvec_zig_unwrap_arguments_f32(
    arguments: ?[*]f32,
    cplx_numbers: ?[*]const f32,
    len: usize,
) callconv(.c) c_int {
    return unwrapArgumentsF32Raw(arguments, cplx_numbers, len);
}

pub export fn srsvec_zig_find_u8(
    input: ?[*]const u8,
    len: usize,
    value: u8,
    index: ?*usize,
) callconv(.c) c_int {
    return findU8Raw(input, len, value, index);
}

pub export fn srsvec_zig_max_abs_element_cf32(
    x: ?[*]const f32,
    len: usize,
    index: ?*c_uint,
    value: ?*f32,
) callconv(.c) c_int {
    return maxAbsElementCf32Raw(x, len, index, value);
}

pub export fn srsvec_zig_max_element_f32(
    x: ?[*]const f32,
    len: usize,
    index: ?*c_uint,
    value: ?*f32,
) callconv(.c) c_int {
    return maxElementF32Raw(x, len, index, value);
}

pub export fn srsvec_zig_count_if_part_abs_gt_cf32(
    x: ?[*]const f32,
    len: usize,
    threshold: f32,
    count: ?*c_uint,
) callconv(.c) c_int {
    return countIfPartAbsGreaterThanCf32Raw(x, len, threshold, count);
}
