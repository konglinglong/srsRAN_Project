// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");

pub const GscnRaster = struct { band: u8, scs: u8, first: u32, step: u32, last: u32 };
pub const gscn_raster_fr1 = [_]GscnRaster{
    .{ .band = 1, .scs = 0, .first = 5279, .step = 1, .last = 5419 },
    .{ .band = 2, .scs = 0, .first = 4829, .step = 1, .last = 4969 },
    .{ .band = 3, .scs = 0, .first = 4517, .step = 1, .last = 4693 },
    .{ .band = 5, .scs = 0, .first = 2177, .step = 1, .last = 2230 },
    .{ .band = 5, .scs = 1, .first = 2183, .step = 1, .last = 2224 },
    .{ .band = 7, .scs = 0, .first = 6554, .step = 1, .last = 6718 },
    .{ .band = 8, .scs = 0, .first = 2318, .step = 1, .last = 2395 },
    .{ .band = 12, .scs = 0, .first = 1828, .step = 1, .last = 1858 },
    .{ .band = 13, .scs = 0, .first = 1871, .step = 1, .last = 1885 },
    .{ .band = 14, .scs = 1, .first = 1901, .step = 1, .last = 1915 },
    .{ .band = 18, .scs = 0, .first = 2156, .step = 1, .last = 2182 },
    .{ .band = 20, .scs = 0, .first = 1982, .step = 1, .last = 2047 },
    .{ .band = 24, .scs = 0, .first = 3818, .step = 1, .last = 3892 },
    .{ .band = 24, .scs = 1, .first = 3824, .step = 1, .last = 3886 },
    .{ .band = 25, .scs = 0, .first = 4829, .step = 1, .last = 4981 },
    .{ .band = 26, .scs = 0, .first = 2153, .step = 1, .last = 2230 },
    .{ .band = 28, .scs = 0, .first = 1901, .step = 1, .last = 2002 },
    .{ .band = 29, .scs = 0, .first = 1798, .step = 1, .last = 1813 },
    .{ .band = 30, .scs = 0, .first = 5879, .step = 1, .last = 5893 },
    .{ .band = 34, .scs = 1, .first = 5036, .step = 1, .last = 5050 },
    .{ .band = 38, .scs = 1, .first = 6437, .step = 1, .last = 6538 },
    .{ .band = 39, .scs = 1, .first = 4712, .step = 1, .last = 4789 },
    .{ .band = 40, .scs = 1, .first = 5762, .step = 1, .last = 5989 },
    .{ .band = 41, .scs = 0, .first = 6246, .step = 3, .last = 6717 },
    .{ .band = 41, .scs = 1, .first = 6252, .step = 3, .last = 6714 },
    .{ .band = 48, .scs = 1, .first = 7884, .step = 1, .last = 7982 },
    .{ .band = 50, .scs = 1, .first = 3590, .step = 1, .last = 3781 },
    .{ .band = 51, .scs = 0, .first = 3572, .step = 1, .last = 3574 },
    .{ .band = 53, .scs = 0, .first = 6215, .step = 1, .last = 6232 },
    .{ .band = 65, .scs = 0, .first = 5279, .step = 1, .last = 5494 },
    .{ .band = 66, .scs = 0, .first = 5279, .step = 1, .last = 5494 },
    .{ .band = 66, .scs = 1, .first = 5285, .step = 1, .last = 5488 },
    .{ .band = 67, .scs = 0, .first = 1850, .step = 1, .last = 1888 },
    .{ .band = 70, .scs = 0, .first = 4993, .step = 1, .last = 5044 },
    .{ .band = 71, .scs = 0, .first = 1547, .step = 1, .last = 1624 },
    .{ .band = 74, .scs = 0, .first = 3692, .step = 1, .last = 3790 },
    .{ .band = 75, .scs = 0, .first = 3584, .step = 1, .last = 3787 },
    .{ .band = 76, .scs = 0, .first = 3572, .step = 1, .last = 3574 },
    .{ .band = 77, .scs = 1, .first = 7711, .step = 1, .last = 8329 },
    .{ .band = 78, .scs = 1, .first = 7711, .step = 1, .last = 8051 },
    .{ .band = 85, .scs = 0, .first = 1826, .step = 1, .last = 1858 },
    .{ .band = 90, .scs = 1, .first = 6252, .step = 1, .last = 6714 },
    .{ .band = 91, .scs = 0, .first = 3572, .step = 1, .last = 3574 },
    .{ .band = 92, .scs = 0, .first = 3584, .step = 1, .last = 3787 },
    .{ .band = 93, .scs = 0, .first = 3572, .step = 1, .last = 3574 },
    .{ .band = 94, .scs = 0, .first = 3584, .step = 1, .last = 3787 },
    .{ .band = 100, .scs = 0, .first = 2303, .step = 1, .last = 2307 },
    .{ .band = 101, .scs = 0, .first = 4754, .step = 1, .last = 4768 },
    .{ .band = 101, .scs = 1, .first = 4760, .step = 1, .last = 4764 },
    .{ .band = 104, .scs = 1, .first = 9882, .step = 7, .last = 10358 },
};
pub const gscn_n34 = [_]u32{ 5032, 5043, 5054 };
pub const gscn_n38 = [_]u32{ 6432, 6443, 6457, 6468, 6479, 6493, 6507, 6518, 6532, 6543 };
pub const gscn_n39 = [_]u32{ 4707, 4715, 4718, 4729, 4732, 4743, 4747, 4754, 4761, 4768, 4772, 4782, 4786, 4793 };
pub const gscn_n46 = [_]u32{ 8996, 9010, 9024, 9038, 9051, 9065, 9079, 9093, 9107, 9121, 9218, 9232, 9246, 9260, 9274, 9288, 9301, 9315, 9329, 9343, 9357, 9371, 9385, 9402, 9416, 9430, 9444, 9458, 9472, 9485, 9499, 9513 };
pub const gscn_n96 = [_]u32{ 9548, 9562, 9576, 9590, 9603, 9617, 9631, 9645, 9659, 9673, 9687, 9701, 9714, 9728, 9742, 9756, 9770, 9784, 9798, 9812, 9826, 9840, 9853, 9867, 9881, 9895, 9909, 9923, 9937, 9951, 9964, 9978, 9992, 10006, 10020, 10034, 10048, 10062, 10076, 10090, 10103, 10117, 10131, 10145, 10159, 10173, 10187, 10201, 10214, 10228, 10242, 10256, 10270, 10284, 10298, 10312, 10325, 10339, 10353 };
pub const gscn_n102 = [_]u32{ 9535, 9548, 9562, 9576, 9590, 9603, 9617, 9631, 9645, 9659, 9673, 9687, 9701, 9714, 9728, 9742, 9756, 9770, 9784, 9798, 9812, 9826, 9840, 9853, 9867 };

pub fn containsU32(arr: []const u32, v: u32) bool {
    for (arr) |x| if (x == v) return true;
    return false;
}

pub fn irregularGscnValid(gscn: u32, band: u32, ssb_scs: u32, bw_mhz: u32) bool {
    if (band == 34 and ssb_scs == 0) return containsU32(&gscn_n34, gscn);
    if (band == 38 and ssb_scs == 0) return containsU32(&gscn_n38, gscn);
    if (band == 39 and ssb_scs == 0) return containsU32(&gscn_n39, gscn);
    if (band == 46) return containsU32(&gscn_n46, gscn);
    if (band == 79) {
        if (bw_mhz < 40) return gscn >= 8475 and gscn <= 8884;
        return gscn >= 8480 and gscn <= 8880 and (gscn - 8480) % 16 == 0;
    }
    if (band == 90 and ssb_scs == 0) {
        if (bw_mhz < 10) return gscn >= 6245 and gscn <= 6718;
        return gscn >= 6246 and gscn <= 6717;
    }
    if (band == 96) return containsU32(&gscn_n96, gscn);
    if (band == 102) return containsU32(&gscn_n102, gscn);
    return false;
}

pub export fn srsran_ran_zig_gscn_band_check(
    gscn: c_uint,
    band: c_uint,
    ssb_scs: c_uint,
    bw_mhz: c_uint,
    out_first: ?*c_uint,
    out_last: ?*c_uint,
    out_step: ?*c_uint,
) callconv(.c) c_int {
    for (gscn_raster_fr1) |r| {
        if (r.band == band and r.scs == ssb_scs) {
            if (gscn >= r.first and gscn <= r.last and ((gscn - r.first) % r.step) == 0) return 0;
            if (out_first) |p| p.* = r.first;
            if (out_last) |p| p.* = r.last;
            if (out_step) |p| p.* = r.step;
            return 1;
        }
    }
    return if (irregularGscnValid(gscn, band, ssb_scs, bw_mhz)) 0 else 2;
}

pub export fn srsran_ran_zig_ss_ref_from_gscn(gscn: c_uint) callconv(.c) f64 {
    if (gscn >= 2 and gscn < 7499) {
        const g: i32 = @intCast(gscn);
        var m: i32 = 1;
        while (@mod(g - @divTrunc(m - 3, 2), 3) != 0) {
            m += 2;
            if (m > 5) return 0;
        }
        const n = @divTrunc(g - @divTrunc(m - 3, 2), 3);
        return @as(f64, @floatFromInt(n)) * 1200000.0 + @as(f64, @floatFromInt(m)) * 50000.0;
    }
    if (gscn < 22256) {
        const n: f64 = @floatFromInt(gscn - 7499);
        return (3000000.0 + n * 1440.0) * 1e3;
    }
    if (gscn < 26639) {
        const n: f64 = @floatFromInt(gscn - 22256);
        return (24250080.0 + n * 17280.0) * 1e3;
    }
    return 0;
}

pub export fn srsran_ran_zig_gscn_from_ss_ref(ss_ref_hz: f64, out_gscn: ?*c_uint) callconv(.c) c_int {
    if (ss_ref_hz < 3e9) {
        for ([_]i32{ 1, 3, 5 }) |m| {
            const est = (ss_ref_hz - @as(f64, @floatFromInt(m)) * 50e3) / 1200e3;
            if (est < 0) continue;
            const cast_val: u32 = @intFromFloat(est);
            if (@as(f64, @floatFromInt(cast_val)) == est) {
                const gscn: i32 = 3 * @as(i32, @intCast(cast_val)) + @divTrunc(m - 3, 2);
                if (out_gscn) |p| p.* = @intCast(gscn);
                return 1;
            }
        }
    } else if (ss_ref_hz < 24.25e9) {
        const est = (ss_ref_hz - 3e9) / 1440e3;
        if (est >= 0) {
            const cast_val: u32 = @intFromFloat(est);
            if (@as(f64, @floatFromInt(cast_val)) == est) {
                if (out_gscn) |p| p.* = 7499 + cast_val;
                return 1;
            }
        }
    } else if (ss_ref_hz <= 100e9) {
        const est = (ss_ref_hz - 24250.08e6) / 17280e3;
        if (est >= 0) {
            const cast_val: u32 = @intFromFloat(est);
            if (@as(f64, @floatFromInt(cast_val)) == est) {
                if (out_gscn) |p| p.* = 22256 + cast_val;
                return 1;
            }
        }
    }
    return 0;
}

pub export fn srsran_ran_zig_gscn_special_raster(band: c_uint, ssb_scs: c_uint, out_len: ?*usize) callconv(.c) ?[*]const c_uint {
    const arr: ?[]const u32 = switch (band) {
        34 => if (ssb_scs == 0) &gscn_n34 else null,
        38 => if (ssb_scs == 0) &gscn_n38 else null,
        39 => if (ssb_scs == 0) &gscn_n39 else null,
        46 => &gscn_n46,
        96 => &gscn_n96,
        102 => &gscn_n102,
        else => null,
    };
    const a = arr orelse {
        if (out_len) |p| p.* = 0;
        return null;
    };
    if (out_len) |p| p.* = a.len;
    return a.ptr;
}

pub export fn srsran_ran_zig_ssb_crbs_start(scs_common: c_uint, offset_to_pA: c_uint) callconv(.c) c_uint {
    return if (scs_common == 0) offset_to_pA else offset_to_pA / 2;
}

pub export fn srsran_ran_zig_ssb_l_max(ssb_case: c_uint, dl_arfcn: c_uint, paired_spectrum: c_int) callconv(.c) u8 {
    return switch (ssb_case) {
        0, 1 => if (dl_arfcn < 600000) 4 else 8,
        2 => blk: {
            const cutoff: u32 = if (paired_spectrum != 0) 600000 else 376000;
            break :blk if (dl_arfcn < cutoff) 4 else 8;
        },
        3, 4 => 64,
        else => 0,
    };
}

pub const SsbLocationResult = extern struct {
    valid: u8,
    pad: [7]u8 = .{ 0, 0, 0, 0, 0, 0, 0 },
    ss_ref_hz: f64,
    offset_to_point_a: u32,
    k_ssb: u32,
};

comptime {
    if (@sizeOf(SsbLocationResult) != 24) @compileError("unexpected SsbLocationResult size");
}

pub fn scsKhz(scs: u32) u32 {
    return @as(u32, 15) << @as(u5, @intCast(scs));
}

pub fn ssbRefScs(scs: u32) u32 {
    return if (scs >= 2) 2 else 0;
}

pub fn ssbF0(ss_ref: f64, scs_ssb: u32) f64 {
    return ss_ref - @as(f64, @floatFromInt(scsKhz(scs_ssb) * 1000 * 240 / 2));
}

pub fn ssbUb(ss_ref: f64, scs_ssb: u32) f64 {
    return ss_ref + @as(f64, @floatFromInt(scsKhz(scs_ssb) * 1000 * 240 / 2 - 1));
}

pub fn ssRefFromNM(dl_arfcn: u32, n: u32, m: u32) f64 {
    if (dl_arfcn >= 2016667) {
        return 24250.08e6 + @as(f64, @floatFromInt(n)) * 17280e3;
    }
    if (dl_arfcn >= 600000) {
        return 3e9 + @as(f64, @floatFromInt(n)) * 1440e3;
    }
    return @as(f64, @floatFromInt(n)) * 1200e3 + @as(f64, @floatFromInt(m)) * 50e3;
}

pub fn findMRaster(dl_arfcn: u32, scs_common: u32, scs_ssb: u32, point_a_hz: f64, bw_ub_hz: f64, n_raster: u32, m_raster: *u32) u32 {
    if (dl_arfcn >= 600000) return 0;
    if (m_raster.* > 0) return m_raster.*;
    for ([_]u32{ 1, 3, 5 }) |m| {
        const f0 = ssbF0(ssRefFromNM(dl_arfcn, n_raster, m), scs_ssb);
        const fub = ssbUb(ssRefFromNM(dl_arfcn, n_raster, m), scs_ssb);
        if (f0 >= point_a_hz and fub <= bw_ub_hz) {
            const diff: u32 = @intFromFloat(f0 - point_a_hz);
            const modv: u32 = if (scs_common == 1 and scs_ssb == 1) 30 * 1000 else 15 * 1000;
            if ((diff % modv) == 0) {
                m_raster.* = m;
                return m;
            }
        }
    }
    return 0;
}

pub fn isBand40MhzOrAbove(scs_common: u32, n_rbs: u32) bool {
    return (scs_common == 0 and n_rbs >= 216) or (scs_common == 1 and n_rbs >= 106) or (scs_common == 2 and n_rbs >= 51);
}

pub fn increaseNRaster(n_raster: *u32, band: u32, scs_common: u32, n_rbs: u32) void {
    if (band == 79 and isBand40MhzOrAbove(scs_common, n_rbs)) {
        n_raster.* += 16;
    } else if (band == 104) {
        n_raster.* += 7;
    } else {
        n_raster.* += 1;
    }
}

pub fn computeOffsetToPointA(f0: f64, point_a_hz: f64, scs_common: u32) u32 {
    const ref = ssbRefScs(scs_common);
    const ratio: u64 = @as(u64, 1) << @intCast(scs_common - ref);
    const diff_khz = (f0 - point_a_hz) * 1e-3;
    if (diff_khz <= 0) return 0;
    const diff: u64 = @intFromFloat(diff_khz);
    return @intCast(ratio * (diff / (ratio * 12 * scsKhz(ref))));
}

pub fn computeKssb(f0: f64, point_a_hz: f64, offset_to_pa: u32, scs_ssb: u32) u32 {
    const ref = ssbRefScs(scs_ssb);
    const f_crb_khz = point_a_hz * 1e-3 + @as(f64, @floatFromInt(12 * scsKhz(ref) * offset_to_pa));
    const diff = f0 * 1e-3 - f_crb_khz;
    if (diff <= 0) return 0;
    const val: u64 = @intFromFloat(diff);
    return @intCast(val / scsKhz(ref));
}

pub export fn srsran_ran_zig_ssb_next_location(
    dl_arfcn: u32,
    band: u32,
    n_rbs: u32,
    scs_common: u32,
    scs_ssb: u32,
    ssb_case: u32,
    point_a_hz: f64,
    bw_ub_hz: f64,
    n_raster_in: ?*u32,
    m_raster_in: ?*u32,
    gscn_idx_in: ?*usize,
    out_opt: ?*SsbLocationResult,
) callconv(.c) c_int {
    const n_raster = n_raster_in orelse return 0;
    const m_raster = m_raster_in orelse return 0;
    const gscn_idx = gscn_idx_in orelse return 0;
    const out = out_opt orelse return 0;
    out.* = .{ .valid = 0, .ss_ref_hz = 0, .offset_to_point_a = 0, .k_ssb = 0 };

    const is_special = band == 46 or band == 96 or band == 102 or
        (ssb_case == 0 and (band == 34 or band == 38 or band == 39));

    if (is_special) {
        var len: usize = 0;
        const arr = srsran_ran_zig_gscn_special_raster(band, scs_ssb, &len) orelse return 0;
        while (gscn_idx.* < len) : (gscn_idx.* += 1) {
            const gscn = arr[gscn_idx.*];
            const ss_ref = srsran_ran_zig_ss_ref_from_gscn(gscn);
            const f0 = ssbF0(ss_ref, scs_ssb);
            const fub = ssbUb(ss_ref, scs_ssb);
            if (f0 >= point_a_hz and fub <= bw_ub_hz) {
                const modv: u32 = if (scs_common == 1 and scs_ssb == 1) 30 * 1000 else 15 * 1000;
                const diff_f = f0 - point_a_hz;
                if (@mod(diff_f, @as(f64, @floatFromInt(modv))) == 0.0) {
                    const off = computeOffsetToPointA(f0, point_a_hz, scs_common);
                    out.* = .{
                        .valid = 1,
                        .ss_ref_hz = ss_ref,
                        .offset_to_point_a = off,
                        .k_ssb = computeKssb(f0, point_a_hz, off, scs_ssb),
                    };
                    gscn_idx.* += 1;
                    return 1;
                }
            }
        }
        return 0;
    }

    var n_max: u32 = 2500;
    if (dl_arfcn >= 2016667) {
        n_max = 4383;
    } else if (dl_arfcn >= 600000) {
        n_max = 14757;
    }
    while (n_raster.* < n_max) {
        if (m_raster.* == 0) {
            m_raster.* = findMRaster(dl_arfcn, scs_common, scs_ssb, point_a_hz, bw_ub_hz, n_raster.*, m_raster);
        }
        const ss_ref = ssRefFromNM(dl_arfcn, n_raster.*, m_raster.*);
        const f0 = ssbF0(ss_ref, scs_ssb);
        const fub = ssbUb(ss_ref, scs_ssb);
        if (f0 >= point_a_hz and fub <= bw_ub_hz) {
            const ref_scs = if (scs_common == scs_ssb) scs_ssb else ssbRefScs(scs_ssb);
            const modv = @as(f64, @floatFromInt(scsKhz(ref_scs) * 1000));
            if (@mod(f0 - point_a_hz, modv) == 0.0) {
                const off = computeOffsetToPointA(f0, point_a_hz, scs_common);
                out.* = .{
                    .valid = 1,
                    .ss_ref_hz = ss_ref,
                    .offset_to_point_a = off,
                    .k_ssb = computeKssb(f0, point_a_hz, off, scs_ssb),
                };
                increaseNRaster(n_raster, band, scs_common, n_rbs);
                return 1;
            }
        }
        increaseNRaster(n_raster, band, scs_common, n_rbs);
    }
    return 0;
}

pub const BandRaster = struct { band: u16, delta: u8, ul_first: u32, ul_step: u32, ul_last: u32, dl_first: u32, dl_step: u32, dl_last: u32 };
pub const band_rasters = [_]BandRaster{
    .{ .band = 1, .delta = 4, .ul_first = 384000, .ul_step = 20, .ul_last = 396000, .dl_first = 422000, .dl_step = 20, .dl_last = 434000 },
    .{ .band = 2, .delta = 4, .ul_first = 370000, .ul_step = 20, .ul_last = 382000, .dl_first = 386000, .dl_step = 20, .dl_last = 398000 },
    .{ .band = 3, .delta = 4, .ul_first = 342000, .ul_step = 20, .ul_last = 357000, .dl_first = 361000, .dl_step = 20, .dl_last = 376000 },
    .{ .band = 5, .delta = 4, .ul_first = 164800, .ul_step = 20, .ul_last = 169800, .dl_first = 173800, .dl_step = 20, .dl_last = 178800 },
    .{ .band = 7, .delta = 4, .ul_first = 500000, .ul_step = 20, .ul_last = 514000, .dl_first = 524000, .dl_step = 20, .dl_last = 538000 },
    .{ .band = 8, .delta = 4, .ul_first = 176000, .ul_step = 20, .ul_last = 183000, .dl_first = 185000, .dl_step = 20, .dl_last = 192000 },
    .{ .band = 12, .delta = 4, .ul_first = 139800, .ul_step = 20, .ul_last = 143200, .dl_first = 145800, .dl_step = 20, .dl_last = 149200 },
    .{ .band = 13, .delta = 4, .ul_first = 155400, .ul_step = 20, .ul_last = 157400, .dl_first = 149200, .dl_step = 20, .dl_last = 151200 },
    .{ .band = 14, .delta = 4, .ul_first = 157600, .ul_step = 20, .ul_last = 159600, .dl_first = 151600, .dl_step = 20, .dl_last = 153600 },
    .{ .band = 18, .delta = 4, .ul_first = 163000, .ul_step = 20, .ul_last = 166000, .dl_first = 172000, .dl_step = 20, .dl_last = 175000 },
    .{ .band = 20, .delta = 4, .ul_first = 166400, .ul_step = 20, .ul_last = 172400, .dl_first = 158200, .dl_step = 20, .dl_last = 164200 },
    .{ .band = 25, .delta = 4, .ul_first = 370000, .ul_step = 20, .ul_last = 383000, .dl_first = 386000, .dl_step = 20, .dl_last = 399000 },
    .{ .band = 24, .delta = 4, .ul_first = 325300, .ul_step = 20, .ul_last = 332100, .dl_first = 305000, .dl_step = 20, .dl_last = 311800 },
    .{ .band = 26, .delta = 4, .ul_first = 162800, .ul_step = 20, .ul_last = 169800, .dl_first = 171800, .dl_step = 20, .dl_last = 178800 },
    .{ .band = 28, .delta = 4, .ul_first = 140600, .ul_step = 20, .ul_last = 149600, .dl_first = 151600, .dl_step = 20, .dl_last = 160600 },
    .{ .band = 28, .delta = 4, .ul_first = 144608, .ul_step = 0, .ul_last = 144608, .dl_first = 155608, .dl_step = 0, .dl_last = 155608 },
    .{ .band = 29, .delta = 4, .ul_first = 0, .ul_step = 0, .ul_last = 0, .dl_first = 143400, .dl_step = 20, .dl_last = 145600 },
    .{ .band = 30, .delta = 4, .ul_first = 461000, .ul_step = 20, .ul_last = 463000, .dl_first = 470000, .dl_step = 20, .dl_last = 472000 },
    .{ .band = 34, .delta = 4, .ul_first = 402000, .ul_step = 20, .ul_last = 405000, .dl_first = 402000, .dl_step = 20, .dl_last = 405000 },
    .{ .band = 38, .delta = 4, .ul_first = 514000, .ul_step = 20, .ul_last = 524000, .dl_first = 514000, .dl_step = 20, .dl_last = 524000 },
    .{ .band = 39, .delta = 4, .ul_first = 376000, .ul_step = 20, .ul_last = 384000, .dl_first = 376000, .dl_step = 20, .dl_last = 384000 },
    .{ .band = 40, .delta = 4, .ul_first = 460000, .ul_step = 20, .ul_last = 480000, .dl_first = 460000, .dl_step = 20, .dl_last = 480000 },
    .{ .band = 41, .delta = 1, .ul_first = 499200, .ul_step = 3, .ul_last = 537999, .dl_first = 499200, .dl_step = 3, .dl_last = 537999 },
    .{ .band = 41, .delta = 2, .ul_first = 499200, .ul_step = 6, .ul_last = 537996, .dl_first = 499200, .dl_step = 6, .dl_last = 537996 },
    .{ .band = 46, .delta = 1, .ul_first = 743334, .ul_step = 1, .ul_last = 795000, .dl_first = 743334, .dl_step = 1, .dl_last = 795000 },
    .{ .band = 48, .delta = 1, .ul_first = 636667, .ul_step = 1, .ul_last = 646666, .dl_first = 636667, .dl_step = 1, .dl_last = 646666 },
    .{ .band = 48, .delta = 2, .ul_first = 636668, .ul_step = 2, .ul_last = 646666, .dl_first = 636668, .dl_step = 2, .dl_last = 646666 },
    .{ .band = 50, .delta = 4, .ul_first = 286400, .ul_step = 20, .ul_last = 303400, .dl_first = 286400, .dl_step = 20, .dl_last = 303400 },
    .{ .band = 51, .delta = 4, .ul_first = 285400, .ul_step = 20, .ul_last = 286400, .dl_first = 285400, .dl_step = 20, .dl_last = 286400 },
    .{ .band = 53, .delta = 4, .ul_first = 496700, .ul_step = 20, .ul_last = 499000, .dl_first = 496700, .dl_step = 20, .dl_last = 499000 },
    .{ .band = 65, .delta = 4, .ul_first = 384000, .ul_step = 20, .ul_last = 402000, .dl_first = 422000, .dl_step = 20, .dl_last = 440000 },
    .{ .band = 66, .delta = 4, .ul_first = 342000, .ul_step = 20, .ul_last = 356000, .dl_first = 422000, .dl_step = 20, .dl_last = 440000 },
    .{ .band = 67, .delta = 4, .ul_first = 0, .ul_step = 0, .ul_last = 0, .dl_first = 147600, .dl_step = 20, .dl_last = 151600 },
    .{ .band = 70, .delta = 4, .ul_first = 339000, .ul_step = 20, .ul_last = 342000, .dl_first = 399000, .dl_step = 20, .dl_last = 404000 },
    .{ .band = 71, .delta = 4, .ul_first = 132600, .ul_step = 20, .ul_last = 139600, .dl_first = 123400, .dl_step = 20, .dl_last = 130400 },
    .{ .band = 74, .delta = 4, .ul_first = 285400, .ul_step = 20, .ul_last = 294000, .dl_first = 295000, .dl_step = 20, .dl_last = 303600 },
    .{ .band = 75, .delta = 4, .ul_first = 0, .ul_step = 0, .ul_last = 0, .dl_first = 286400, .dl_step = 20, .dl_last = 303400 },
    .{ .band = 76, .delta = 4, .ul_first = 0, .ul_step = 0, .ul_last = 0, .dl_first = 285400, .dl_step = 20, .dl_last = 286400 },
    .{ .band = 77, .delta = 1, .ul_first = 620000, .ul_step = 1, .ul_last = 680000, .dl_first = 620000, .dl_step = 1, .dl_last = 680000 },
    .{ .band = 77, .delta = 2, .ul_first = 620000, .ul_step = 2, .ul_last = 680000, .dl_first = 620000, .dl_step = 2, .dl_last = 680000 },
    .{ .band = 78, .delta = 1, .ul_first = 620000, .ul_step = 1, .ul_last = 653333, .dl_first = 620000, .dl_step = 1, .dl_last = 653333 },
    .{ .band = 78, .delta = 2, .ul_first = 620000, .ul_step = 2, .ul_last = 653332, .dl_first = 620000, .dl_step = 2, .dl_last = 653332 },
    .{ .band = 79, .delta = 1, .ul_first = 693334, .ul_step = 1, .ul_last = 733333, .dl_first = 693334, .dl_step = 1, .dl_last = 733333 },
    .{ .band = 79, .delta = 2, .ul_first = 693334, .ul_step = 2, .ul_last = 733332, .dl_first = 693334, .dl_step = 2, .dl_last = 733332 },
    .{ .band = 80, .delta = 4, .ul_first = 342000, .ul_step = 20, .ul_last = 357000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 81, .delta = 4, .ul_first = 176000, .ul_step = 20, .ul_last = 183000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 82, .delta = 4, .ul_first = 166400, .ul_step = 20, .ul_last = 172400, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 83, .delta = 4, .ul_first = 140600, .ul_step = 20, .ul_last = 149600, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 84, .delta = 4, .ul_first = 384000, .ul_step = 20, .ul_last = 396000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 85, .delta = 4, .ul_first = 139600, .ul_step = 20, .ul_last = 143200, .dl_first = 145600, .dl_step = 20, .dl_last = 149200 },
    .{ .band = 86, .delta = 4, .ul_first = 342000, .ul_step = 20, .ul_last = 356000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 89, .delta = 4, .ul_first = 164800, .ul_step = 20, .ul_last = 169800, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 90, .delta = 1, .ul_first = 499200, .ul_step = 3, .ul_last = 537999, .dl_first = 499200, .dl_step = 3, .dl_last = 537999 },
    .{ .band = 90, .delta = 2, .ul_first = 499200, .ul_step = 6, .ul_last = 537996, .dl_first = 499200, .dl_step = 6, .dl_last = 537996 },
    .{ .band = 90, .delta = 4, .ul_first = 499200, .ul_step = 20, .ul_last = 538000, .dl_first = 499200, .dl_step = 20, .dl_last = 538000 },
    .{ .band = 91, .delta = 4, .ul_first = 166400, .ul_step = 20, .ul_last = 172400, .dl_first = 285400, .dl_step = 20, .dl_last = 286400 },
    .{ .band = 92, .delta = 4, .ul_first = 166400, .ul_step = 20, .ul_last = 172400, .dl_first = 286400, .dl_step = 20, .dl_last = 303400 },
    .{ .band = 93, .delta = 4, .ul_first = 176000, .ul_step = 20, .ul_last = 183000, .dl_first = 285400, .dl_step = 20, .dl_last = 286400 },
    .{ .band = 94, .delta = 4, .ul_first = 176000, .ul_step = 20, .ul_last = 183000, .dl_first = 286400, .dl_step = 20, .dl_last = 303400 },
    .{ .band = 95, .delta = 4, .ul_first = 402000, .ul_step = 20, .ul_last = 405000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 96, .delta = 1, .ul_first = 795000, .ul_step = 1, .ul_last = 875000, .dl_first = 795000, .dl_step = 1, .dl_last = 875000 },
    .{ .band = 97, .delta = 4, .ul_first = 460000, .ul_step = 20, .ul_last = 480000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 98, .delta = 4, .ul_first = 376000, .ul_step = 20, .ul_last = 384000, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 99, .delta = 4, .ul_first = 325300, .ul_step = 20, .ul_last = 332100, .dl_first = 0, .dl_step = 0, .dl_last = 0 },
    .{ .band = 100, .delta = 4, .ul_first = 174880, .ul_step = 20, .ul_last = 176000, .dl_first = 183880, .dl_step = 20, .dl_last = 185000 },
    .{ .band = 101, .delta = 4, .ul_first = 380000, .ul_step = 20, .ul_last = 382000, .dl_first = 380000, .dl_step = 20, .dl_last = 382000 },
    .{ .band = 102, .delta = 1, .ul_first = 796334, .ul_step = 1, .ul_last = 828333, .dl_first = 796334, .dl_step = 1, .dl_last = 828333 },
    .{ .band = 104, .delta = 1, .ul_first = 828334, .ul_step = 1, .ul_last = 875000, .dl_first = 828334, .dl_step = 1, .dl_last = 875000 },
    .{ .band = 104, .delta = 2, .ul_first = 828334, .ul_step = 2, .ul_last = 875000, .dl_first = 828334, .dl_step = 2, .dl_last = 875000 },
    .{ .band = 254, .delta = 4, .ul_first = 322000, .ul_step = 20, .ul_last = 325300, .dl_first = 496700, .dl_step = 20, .dl_last = 500000 },
    .{ .band = 255, .delta = 4, .ul_first = 325300, .ul_step = 20, .ul_last = 332100, .dl_first = 305000, .dl_step = 20, .dl_last = 311800 },
    .{ .band = 256, .delta = 4, .ul_first = 396000, .ul_step = 20, .ul_last = 402000, .dl_first = 434000, .dl_step = 20, .dl_last = 440000 },
    .{ .band = 257, .delta = 3, .ul_first = 2054166, .ul_step = 1, .ul_last = 2104165, .dl_first = 2054166, .dl_step = 1, .dl_last = 2104165 },
    .{ .band = 257, .delta = 5, .ul_first = 2054167, .ul_step = 2, .ul_last = 2104165, .dl_first = 2054167, .dl_step = 2, .dl_last = 2104165 },
    .{ .band = 258, .delta = 3, .ul_first = 2016667, .ul_step = 1, .ul_last = 2070832, .dl_first = 2016667, .dl_step = 1, .dl_last = 2070832 },
    .{ .band = 258, .delta = 5, .ul_first = 2016667, .ul_step = 2, .ul_last = 2070831, .dl_first = 2016667, .dl_step = 2, .dl_last = 2070831 },
    .{ .band = 259, .delta = 3, .ul_first = 2270833, .ul_step = 1, .ul_last = 2337499, .dl_first = 2270833, .dl_step = 1, .dl_last = 2337499 },
    .{ .band = 259, .delta = 5, .ul_first = 2270833, .ul_step = 2, .ul_last = 2337499, .dl_first = 2270833, .dl_step = 2, .dl_last = 2337499 },
    .{ .band = 260, .delta = 3, .ul_first = 2229166, .ul_step = 1, .ul_last = 2279165, .dl_first = 2229166, .dl_step = 1, .dl_last = 2279165 },
    .{ .band = 260, .delta = 5, .ul_first = 2229167, .ul_step = 2, .ul_last = 2279165, .dl_first = 2229167, .dl_step = 2, .dl_last = 2279165 },
    .{ .band = 261, .delta = 3, .ul_first = 2070833, .ul_step = 1, .ul_last = 2084999, .dl_first = 2070833, .dl_step = 1, .dl_last = 2084999 },
    .{ .band = 261, .delta = 5, .ul_first = 2070833, .ul_step = 2, .ul_last = 2084999, .dl_first = 2070833, .dl_step = 2, .dl_last = 2084999 },
    .{ .band = 262, .delta = 3, .ul_first = 2399166, .ul_step = 1, .ul_last = 2415832, .dl_first = 2399166, .dl_step = 1, .dl_last = 2415832 },
    .{ .band = 262, .delta = 5, .ul_first = 2399167, .ul_step = 2, .ul_last = 2415831, .dl_first = 2399167, .dl_step = 2, .dl_last = 2415831 },
};
pub const BandDuplex = struct { band: u16, duplex: u8 };
pub const band_duplex_table = [_]BandDuplex{
    .{ .band = 1, .duplex = 0 },
    .{ .band = 2, .duplex = 0 },
    .{ .band = 3, .duplex = 0 },
    .{ .band = 5, .duplex = 0 },
    .{ .band = 7, .duplex = 0 },
    .{ .band = 8, .duplex = 0 },
    .{ .band = 12, .duplex = 0 },
    .{ .band = 13, .duplex = 0 },
    .{ .band = 14, .duplex = 0 },
    .{ .band = 18, .duplex = 0 },
    .{ .band = 20, .duplex = 0 },
    .{ .band = 24, .duplex = 0 },
    .{ .band = 25, .duplex = 0 },
    .{ .band = 26, .duplex = 0 },
    .{ .band = 28, .duplex = 0 },
    .{ .band = 29, .duplex = 2 },
    .{ .band = 30, .duplex = 0 },
    .{ .band = 34, .duplex = 1 },
    .{ .band = 38, .duplex = 1 },
    .{ .band = 39, .duplex = 1 },
    .{ .band = 40, .duplex = 1 },
    .{ .band = 41, .duplex = 1 },
    .{ .band = 46, .duplex = 1 },
    .{ .band = 48, .duplex = 1 },
    .{ .band = 50, .duplex = 1 },
    .{ .band = 51, .duplex = 1 },
    .{ .band = 53, .duplex = 1 },
    .{ .band = 65, .duplex = 0 },
    .{ .band = 66, .duplex = 0 },
    .{ .band = 67, .duplex = 2 },
    .{ .band = 70, .duplex = 0 },
    .{ .band = 71, .duplex = 0 },
    .{ .band = 74, .duplex = 0 },
    .{ .band = 75, .duplex = 2 },
    .{ .band = 76, .duplex = 2 },
    .{ .band = 77, .duplex = 1 },
    .{ .band = 78, .duplex = 1 },
    .{ .band = 79, .duplex = 1 },
    .{ .band = 80, .duplex = 3 },
    .{ .band = 81, .duplex = 3 },
    .{ .band = 82, .duplex = 3 },
    .{ .band = 83, .duplex = 3 },
    .{ .band = 84, .duplex = 3 },
    .{ .band = 85, .duplex = 0 },
    .{ .band = 86, .duplex = 3 },
    .{ .band = 89, .duplex = 3 },
    .{ .band = 90, .duplex = 1 },
    .{ .band = 91, .duplex = 0 },
    .{ .band = 92, .duplex = 0 },
    .{ .band = 93, .duplex = 0 },
    .{ .band = 94, .duplex = 0 },
    .{ .band = 95, .duplex = 3 },
    .{ .band = 96, .duplex = 1 },
    .{ .band = 97, .duplex = 3 },
    .{ .band = 98, .duplex = 3 },
    .{ .band = 99, .duplex = 3 },
    .{ .band = 100, .duplex = 0 },
    .{ .band = 101, .duplex = 1 },
    .{ .band = 102, .duplex = 1 },
    .{ .band = 104, .duplex = 1 },
    .{ .band = 255, .duplex = 0 },
    .{ .band = 256, .duplex = 0 },
    .{ .band = 257, .duplex = 1 },
    .{ .band = 258, .duplex = 1 },
    .{ .band = 259, .duplex = 1 },
    .{ .band = 260, .duplex = 1 },
    .{ .band = 261, .duplex = 1 },
    .{ .band = 262, .duplex = 1 },
};
pub const BandSsb = struct { band: u16, scs: u8, pattern: u8 };
pub const band_ssb_table = [_]BandSsb{
    .{ .band = 1, .scs = 0, .pattern = 0 },
    .{ .band = 2, .scs = 0, .pattern = 0 },
    .{ .band = 3, .scs = 0, .pattern = 0 },
    .{ .band = 5, .scs = 0, .pattern = 0 },
    .{ .band = 5, .scs = 1, .pattern = 1 },
    .{ .band = 7, .scs = 0, .pattern = 0 },
    .{ .band = 8, .scs = 0, .pattern = 0 },
    .{ .band = 12, .scs = 0, .pattern = 0 },
    .{ .band = 13, .scs = 0, .pattern = 0 },
    .{ .band = 14, .scs = 0, .pattern = 0 },
    .{ .band = 18, .scs = 0, .pattern = 0 },
    .{ .band = 20, .scs = 0, .pattern = 0 },
    .{ .band = 24, .scs = 0, .pattern = 0 },
    .{ .band = 24, .scs = 1, .pattern = 1 },
    .{ .band = 25, .scs = 0, .pattern = 0 },
    .{ .band = 26, .scs = 0, .pattern = 0 },
    .{ .band = 28, .scs = 0, .pattern = 0 },
    .{ .band = 29, .scs = 0, .pattern = 0 },
    .{ .band = 30, .scs = 0, .pattern = 0 },
    .{ .band = 34, .scs = 0, .pattern = 0 },
    .{ .band = 34, .scs = 1, .pattern = 2 },
    .{ .band = 38, .scs = 0, .pattern = 0 },
    .{ .band = 38, .scs = 1, .pattern = 2 },
    .{ .band = 39, .scs = 0, .pattern = 0 },
    .{ .band = 39, .scs = 1, .pattern = 2 },
    .{ .band = 40, .scs = 1, .pattern = 2 },
    .{ .band = 41, .scs = 0, .pattern = 0 },
    .{ .band = 41, .scs = 1, .pattern = 2 },
    .{ .band = 46, .scs = 1, .pattern = 2 },
    .{ .band = 48, .scs = 1, .pattern = 2 },
    .{ .band = 50, .scs = 1, .pattern = 2 },
    .{ .band = 51, .scs = 0, .pattern = 0 },
    .{ .band = 53, .scs = 0, .pattern = 0 },
    .{ .band = 65, .scs = 0, .pattern = 0 },
    .{ .band = 66, .scs = 0, .pattern = 0 },
    .{ .band = 66, .scs = 1, .pattern = 1 },
    .{ .band = 67, .scs = 0, .pattern = 0 },
    .{ .band = 70, .scs = 0, .pattern = 0 },
    .{ .band = 71, .scs = 0, .pattern = 0 },
    .{ .band = 74, .scs = 0, .pattern = 0 },
    .{ .band = 75, .scs = 0, .pattern = 0 },
    .{ .band = 76, .scs = 0, .pattern = 0 },
    .{ .band = 77, .scs = 1, .pattern = 2 },
    .{ .band = 78, .scs = 1, .pattern = 2 },
    .{ .band = 79, .scs = 1, .pattern = 2 },
    .{ .band = 85, .scs = 0, .pattern = 0 },
    .{ .band = 90, .scs = 0, .pattern = 0 },
    .{ .band = 90, .scs = 1, .pattern = 2 },
    .{ .band = 91, .scs = 0, .pattern = 0 },
    .{ .band = 92, .scs = 0, .pattern = 0 },
    .{ .band = 93, .scs = 0, .pattern = 0 },
    .{ .band = 94, .scs = 0, .pattern = 0 },
    .{ .band = 96, .scs = 1, .pattern = 2 },
    .{ .band = 100, .scs = 0, .pattern = 0 },
    .{ .band = 101, .scs = 0, .pattern = 0 },
    .{ .band = 101, .scs = 1, .pattern = 2 },
    .{ .band = 102, .scs = 1, .pattern = 2 },
    .{ .band = 104, .scs = 1, .pattern = 2 },
    .{ .band = 255, .scs = 0, .pattern = 0 },
    .{ .band = 255, .scs = 1, .pattern = 1 },
    .{ .band = 256, .scs = 0, .pattern = 0 },
    .{ .band = 256, .scs = 1, .pattern = 1 },
    .{ .band = 257, .scs = 3, .pattern = 3 },
    .{ .band = 257, .scs = 4, .pattern = 4 },
    .{ .band = 258, .scs = 3, .pattern = 3 },
    .{ .band = 258, .scs = 4, .pattern = 4 },
    .{ .band = 259, .scs = 3, .pattern = 3 },
    .{ .band = 259, .scs = 4, .pattern = 4 },
    .{ .band = 260, .scs = 3, .pattern = 3 },
    .{ .band = 260, .scs = 4, .pattern = 4 },
    .{ .band = 261, .scs = 3, .pattern = 3 },
    .{ .band = 261, .scs = 4, .pattern = 4 },
    .{ .band = 262, .scs = 3, .pattern = 3 },
    .{ .band = 262, .scs = 4, .pattern = 4 },
};
pub const BwFr1 = struct { bw: u16, n15: u32, n30: u32, n60: u32 };
pub const bw_fr1 = [_]BwFr1{
    .{ .bw = 5, .n15 = 25, .n30 = 11, .n60 = 0 },
    .{ .bw = 10, .n15 = 52, .n30 = 24, .n60 = 11 },
    .{ .bw = 15, .n15 = 79, .n30 = 38, .n60 = 18 },
    .{ .bw = 20, .n15 = 106, .n30 = 51, .n60 = 24 },
    .{ .bw = 25, .n15 = 133, .n30 = 65, .n60 = 31 },
    .{ .bw = 30, .n15 = 160, .n30 = 78, .n60 = 38 },
    .{ .bw = 35, .n15 = 188, .n30 = 92, .n60 = 44 },
    .{ .bw = 40, .n15 = 216, .n30 = 106, .n60 = 51 },
    .{ .bw = 45, .n15 = 242, .n30 = 119, .n60 = 58 },
    .{ .bw = 50, .n15 = 270, .n30 = 133, .n60 = 65 },
    .{ .bw = 60, .n15 = 0, .n30 = 162, .n60 = 79 },
    .{ .bw = 70, .n15 = 0, .n30 = 189, .n60 = 93 },
    .{ .bw = 80, .n15 = 0, .n30 = 217, .n60 = 107 },
    .{ .bw = 90, .n15 = 0, .n30 = 245, .n60 = 121 },
    .{ .bw = 100, .n15 = 0, .n30 = 273, .n60 = 135 },
};
pub const BwFr2 = struct { bw: u16, n60: u32, n120: u32 };
pub const bw_fr2 = [_]BwFr2{
    .{ .bw = 50, .n60 = 66, .n120 = 32 },
    .{ .bw = 100, .n60 = 132, .n120 = 66 },
    .{ .bw = 200, .n60 = 264, .n120 = 132 },
    .{ .bw = 400, .n60 = 0, .n120 = 264 },
};

pub export fn srsran_ran_zig_band_duplex(band: c_uint) callconv(.c) c_int {
    for (band_duplex_table) |b| if (b.band == band) return b.duplex;
    return 4;
}

pub export fn srsran_ran_zig_band_freq_range(band: c_uint) callconv(.c) c_int {
    if (band == 0) return 0;
    return if (band <= 104 or band == 255 or band == 256) 0 else 1;
}

pub export fn srsran_ran_zig_band_is_paired(band: c_uint) callconv(.c) c_int {
    return if (srsran_ran_zig_band_duplex(band) == 0) 1 else 0;
}

pub export fn srsran_ran_zig_band_ssb_pattern(band: c_uint, scs: c_uint) callconv(.c) c_int {
    for (band_ssb_table) |b| {
        if (b.band > band) return 5;
        if (b.band == band and b.scs == scs) return b.pattern;
    }
    return 5;
}

pub export fn srsran_ran_zig_band_ssb_l_max(band: c_uint, scs: c_uint, arfcn: c_uint) callconv(.c) u32 {
    const pattern = srsran_ran_zig_band_ssb_pattern(band, scs);
    switch (pattern) {
        0, 2 => {
            const cutoff: u32 = if (srsran_ran_zig_band_is_paired(band) != 0) 600000 else 376000;
            return if (arfcn <= cutoff) 4 else 8;
        },
        1 => return 8,
        3, 4 => return 64,
        else => return 0,
    }
}

pub export fn srsran_ran_zig_band_arfcn_to_freq(arfcn: c_uint) callconv(.c) f64 {
    if (arfcn <= 599999) return 5.0 * @as(f64, @floatFromInt(arfcn)) * 1e3;
    if (arfcn <= 2016666) return 3000.0 * 1e6 + 15.0 * @as(f64, @floatFromInt(arfcn - 600000)) * 1e3;
    if (arfcn <= 3279165) return 24250.08 * 1e6 + 60.0 * @as(f64, @floatFromInt(arfcn - 2016667)) * 1e3;
    return 0;
}

pub export fn srsran_ran_zig_band_freq_to_arfcn(freq_hz: f64) callconv(.c) c_uint {
    if (freq_hz < 0) return 0;
    if (freq_hz <= 3000.0e6) {
        const v = (freq_hz / 1e3) / 5.0;
        if (v < 0) return 0;
        return @intFromFloat(v);
    }
    if (freq_hz <= 24250.0e6) {
        const v = ((freq_hz - 3000.0e6) / 1e3 / 15.0) + 600000.0;
        if (v < 0) return 0;
        return @intFromFloat(v);
    }
    if (freq_hz <= 100000.0e6) {
        const v = ((freq_hz - 24250.08e6) / 1e3 / 60.0) + 2016667.0;
        if (v < 0) return 0;
        return @intFromFloat(v);
    }
    return 0;
}

pub export fn srsran_ran_zig_band_abs_point_a(f_ref_hz: f64, nof_rbs: c_uint, scs: c_uint, offset_to_carrier: c_uint) callconv(.c) f64 {
    const delta = nof_rbs * 6 + offset_to_carrier * 12;
    return f_ref_hz - @as(f64, @floatFromInt(delta * scsKhz(scs) * 1000));
}

pub export fn srsran_ran_zig_band_f_ref_from_point_a(abs_point_a: f64, nof_rbs: c_uint, scs: c_uint, offset_to_carrier: c_uint) callconv(.c) f64 {
    const delta = nof_rbs * 6 + offset_to_carrier * 12;
    return abs_point_a + @as(f64, @floatFromInt(delta * scsKhz(scs) * 1000));
}

pub export fn srsran_ran_zig_band_n_rbs_from_bw(bw_mhz: c_uint, scs: c_uint, freq_range: c_uint) callconv(.c) c_uint {
    if (freq_range == 1) {
        if (scs < 2 or scs > 3) return 0;
        for (bw_fr2) |row| if (row.bw == bw_mhz) return if (scs == 2) row.n60 else row.n120;
        return 0;
    }
    if (scs > 2) return 0;
    for (bw_fr1) |row| {
        if (row.bw == bw_mhz) return switch (scs) {
            0 => row.n15,
            1 => row.n30,
            else => row.n60,
        };
    }
    return 0;
}

pub export fn srsran_ran_zig_band_from_dl_arfcn(arfcn: c_uint) callconv(.c) c_uint {
    if (arfcn == 155608) return 28;
    for (band_rasters) |b| {
        if (b.dl_step != 0 and arfcn >= b.dl_first and arfcn <= b.dl_last and ((arfcn - b.dl_first) % b.dl_step) == 0) return b.band;
    }
    return 0;
}

pub export fn srsran_ran_zig_band_ul_arfcn_from_dl(dl_arfcn: c_uint, band_in: c_uint) callconv(.c) c_uint {
    const band = if (band_in != 0) band_in else srsran_ran_zig_band_from_dl_arfcn(dl_arfcn);
    if (srsran_ran_zig_band_duplex(band) == 1) return dl_arfcn;
    if (band == 28 and dl_arfcn == 155608) return 144608;
    for (band_rasters) |b| {
        if (b.band == band) {
            if (b.dl_step == 0) return 0;
            const offset = (dl_arfcn - b.dl_first) / b.dl_step;
            const candidate = b.ul_first + offset * b.ul_step;
            return if (candidate >= b.ul_first and candidate <= b.ul_last) candidate else 0;
        }
    }
    return 0;
}

pub export fn srsran_ran_zig_band_for_shared_spectrum(band: c_uint) callconv(.c) c_int {
    return if (band == 46 or band == 96 or band == 102) 1 else 0;
}

pub export fn srsran_ran_zig_band_40mhz_min_bw(band: c_uint) callconv(.c) c_int {
    return if (band == 79 or band == 104) 1 else 0;
}

pub export fn srsran_ran_zig_band_is_ntn(band: c_uint) callconv(.c) c_int {
    return if (band == 254 or band == 255 or band == 256) 1 else 0;
}
