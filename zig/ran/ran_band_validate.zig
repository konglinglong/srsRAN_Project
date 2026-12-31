// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later
// M11 P0 domain module; declarations are re-exported by root.zig.

const std = @import("std");
const tbs_impl = @import("tbs");
const root = @import("root.zig");
const BandRaster = root.BandRaster;
const band_rasters = root.band_rasters;
const srsran_ran_zig_band_duplex = root.srsran_ran_zig_band_duplex;
const srsran_ran_zig_band_freq_range = root.srsran_ran_zig_band_freq_range;

pub fn containsArfcn(arr: []const u32, arfcn: u32) bool {
    for (arr) |x| if (x == arfcn) return true;
    return false;
}
pub const n46_bw10 = [_]u32{ 782000, 788668 };
pub const n46_bw20 = [_]u32{ 744000, 745332, 746668, 748000, 749332, 750668, 752000, 753332, 754668, 756000, 765332, 766668, 768000, 769332, 770668, 772000, 773332, 774668, 776000, 777332, 778668, 780000, 781332, 783000, 784332, 785668, 787000, 788332, 789668, 791000, 792332, 793668 };
pub const n46_bw40 = [_]u32{ 744668, 746000, 748668, 751332, 754000, 755332, 766000, 767332, 770000, 772668, 775332, 778000, 780668, 783668, 786332, 787668, 790332, 793000 };
pub const n46_bw60 = [_]u32{ 745332, 746668, 748000, 752000, 753332, 754668, 766668, 768000, 769332, 773332, 774668, 778668, 780000, 784332, 785668, 791000, 792332 };
pub const n46_bw80 = [_]u32{ 746000, 747332, 752668, 754000, 767332, 768668, 774000, 779332, 785000, 791668 };
pub const n46_bw100 = [_]u32{ 746668, 753332, 768000, 791000 };
pub const n96_bw20 = [_]u32{ 797000, 798332, 799668, 801000, 802332, 803668, 805000, 806332, 807668, 809000, 810332, 811668, 813000, 814332, 815668, 817000, 818332, 819668, 821000, 822332, 823668, 825000, 826332, 827668, 829000, 830332, 831668, 833000, 834332, 835668, 837000, 838332, 839668, 841000, 842332, 843668, 845000, 846332, 847668, 849000, 850332, 851668, 853000, 854332, 855668, 857000, 858332, 859668, 861000, 862332, 863668, 865000, 866332, 867668, 869000, 870332, 871668, 873000, 874332 };
pub const n96_bw40 = [_]u32{ 797668, 800332, 803000, 805668, 808332, 811000, 813668, 816332, 819000, 821668, 824332, 827000, 829668, 832332, 835000, 837668, 840332, 843000, 845668, 848332, 851000, 853668, 856332, 859000, 861668, 864332, 867000, 869668, 872332 };
pub const n96_bw60 = [_]u32{ 798332, 799668, 803668, 805000, 809000, 810332, 814332, 815668, 819668, 821000, 825000, 826332, 830332, 831668, 835668, 837000, 841000, 842332, 846332, 847668, 851668, 853000, 857000, 858332, 862332, 863668, 867668, 869000, 873000 };
pub const n96_bw80 = [_]u32{ 799000, 804332, 809668, 815000, 820332, 825668, 831000, 836332, 841668, 847000, 852332, 857668, 863000, 868332 };
pub const n96_bw100 = [_]u32{ 799668, 803668, 810332, 814332, 821000, 825000, 831668, 835668, 842332, 846332, 853000, 857000, 863668, 867668, 869000, 870332, 871668 };
pub const n102_bw20 = [_]u32{ 797000, 798332, 799668, 801000, 802332, 803668, 805000, 806332, 807668, 809000, 810332, 811668, 813000, 814332, 815668, 817000, 818332, 819668, 821000, 822332, 823668, 825000, 826332, 827668 };
pub const n102_bw40 = [_]u32{ 797668, 800332, 803000, 805668, 808332, 811000, 813668, 816332, 819000, 821668, 824332, 827000 };
pub const n102_bw60 = [_]u32{ 798332, 799668, 803668, 805000, 809000, 810332, 814332, 815668, 819668, 821000, 825000, 826332 };
pub const n102_bw80 = [_]u32{ 799000, 804332, 809668, 815000, 820332, 825668 };
pub const n102_bw100 = [_]u32{ 799668, 803668, 810332, 814332, 821000, 825000 };

pub export fn srsran_ran_zig_band_validate_n28(arfcn: c_uint, bw_mhz: c_uint, is_dl: c_int, first: ?*c_uint, last: ?*c_uint, step: ?*c_uint) callconv(.c) c_int {
    var b: ?BandRaster = null;
    for (band_rasters) |r| if (r.band == 28) {
        b = r;
        break;
    };
    const r = b orelse return 1;
    const f = if (is_dl != 0) r.dl_first else r.ul_first;
    const l = if (is_dl != 0) r.dl_last else r.ul_last;
    const st = if (is_dl != 0) r.dl_step else r.ul_step;
    if (first) |p| p.* = f;
    if (last) |p| p.* = l;
    if (step) |p| p.* = st;
    if (arfcn >= f and arfcn <= l and ((arfcn - f) % st) == 0) return 0;
    if (bw_mhz == 40) {
        const extra: u32 = if (is_dl != 0) 155608 else 144608;
        if (arfcn == extra) return 0;
    }
    return 1;
}

pub fn checkBwTable(arfcn: u32, bw_mhz: u32, list20: []const u32, list40: []const u32, list60: []const u32, list80: []const u32, list100: []const u32) c_int {
    const arr: ?[]const u32 = switch (bw_mhz) {
        20 => list20,
        40 => list40,
        60 => list60,
        80 => list80,
        100 => list100,
        else => null,
    };
    const a = arr orelse return 2;
    return if (containsArfcn(a, arfcn)) 0 else 1;
}

pub export fn srsran_ran_zig_band_validate_n46(arfcn: c_uint, bw_mhz: c_uint) callconv(.c) c_int {
    if (bw_mhz == 10) return if (containsArfcn(&n46_bw10, arfcn)) 0 else 1;
    return checkBwTable(arfcn, bw_mhz, &n46_bw20, &n46_bw40, &n46_bw60, &n46_bw80, &n46_bw100);
}

pub export fn srsran_ran_zig_band_validate_n96(arfcn: c_uint, bw_mhz: c_uint) callconv(.c) c_int {
    return checkBwTable(arfcn, bw_mhz, &n96_bw20, &n96_bw40, &n96_bw60, &n96_bw80, &n96_bw100);
}
pub export fn srsran_ran_zig_band_validate_n102(arfcn: c_uint, bw_mhz: c_uint) callconv(.c) c_int {
    var r: ?BandRaster = null;
    for (band_rasters) |x| if (x.band == 102) {
        r = x;
        break;
    };
    const rr = r orelse return 3;
    if (arfcn < rr.dl_first or arfcn > rr.dl_last) return 3;
    return checkBwTable(arfcn, bw_mhz, &n102_bw20, &n102_bw40, &n102_bw60, &n102_bw80, &n102_bw100);
}
pub export fn srsran_ran_zig_band_validate_n90(arfcn: c_uint, scs: c_uint) callconv(.c) c_int {
    for (band_rasters) |r| {
        if (r.band == 90 and r.delta == 4) { // kHz100
            if (arfcn >= r.dl_first and arfcn <= r.dl_last and ((arfcn - r.dl_first) % r.dl_step) == 0) return 0;
        }
    }
    const target_delta: u8 = if (scs == 0) 1 else 2; // kHz15 or kHz30
    for (band_rasters) |r| {
        if (r.band == 90 and r.delta == target_delta) {
            if (arfcn >= r.dl_first and arfcn <= r.dl_last and ((arfcn - r.dl_first) % r.dl_step) == 0) return 0;
        }
    }
    return 1;
}

pub fn findBandRaster(band: u32, delta: u8) ?BandRaster {
    for (band_rasters) |r| {
        if (r.band == band and r.delta == delta) return r;
    }
    return null;
}

pub export fn srsran_ran_zig_band_validate_dl_arfcn(
    band: c_uint,
    arfcn: c_uint,
    scs: c_uint,
    first: ?*c_uint,
    last: ?*c_uint,
    step: ?*c_uint,
) callconv(.c) c_int {
    var delta: u8 = 4; // kHz100
    if (band == 41 or band == 48 or band == 77 or band == 78 or band == 79 or band == 104) {
        delta = if (scs == 0) 1 else 2; // kHz15 / kHz30
    }
    if (srsran_ran_zig_band_freq_range(band) == 1) {
        delta = if (scs == 2) 3 else 5; // kHz60 / kHz120
    }
    const r = findBandRaster(band, delta) orelse return 2;
    if (first) |p| p.* = r.dl_first;
    if (last) |p| p.* = r.dl_last;
    if (step) |p| p.* = r.dl_step;
    if (r.dl_step != 0 and arfcn >= r.dl_first and arfcn <= r.dl_last and
        ((arfcn - r.dl_first) % r.dl_step) == 0)
    {
        return 0;
    }
    return 1;
}

pub export fn srsran_ran_zig_band_validate_ul_arfcn(
    band: c_uint,
    arfcn: c_uint,
    first: ?*c_uint,
    last: ?*c_uint,
    step: ?*c_uint,
) callconv(.c) c_int {
    if (srsran_ran_zig_band_duplex(band) != 0) return 0; // Only FDD bands are validated.
    const r = findBandRaster(band, 4) orelse return 3; // FDD bands use 100 kHz raster.
    if (first) |p| p.* = r.ul_first;
    if (last) |p| p.* = r.ul_last;
    if (step) |p| p.* = r.ul_step;
    if ((band == 66 or band == 70 or band == 92 or band == 94) and
        (arfcn < r.ul_first or arfcn > r.ul_last))
    {
        return 1;
    }
    if (r.ul_step != 0 and arfcn >= r.ul_first and arfcn <= r.ul_last and
        ((arfcn - r.ul_first) % r.ul_step) == 0)
    {
        return 0;
    }
    return 2;
}
