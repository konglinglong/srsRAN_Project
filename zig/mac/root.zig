// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");

const invalid_u32: u32 = 0xffffffff;

const cqi_to_mcs_table = [_][16]i32{
    .{ -1, 0, 0, 2, 4, 6, 8, 11, 13, 15, 18, 20, 22, 24, 26, 28 },
    .{ -1, 0, 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27 },
    .{ -1, 0, 2, 4, 6, 8, 10, 12, 14, 16, 18, 20, 22, 24, 26, 28 },
};

const ul_snr_mcs_table = [_]f64{
    -5.7998, -3.5500, -2.925,  -2.5625, -1.0500, 0.98266, 1.6250,  2.5425,  3.4175,  4.3548,
    5.3695,  5.8250,  6.6375,  7.6375,  9.5875,  10.4000, 11.1540, 12.1070, 12.5250, 13.0625,
    13.5250, 13.9375, 14.1160, 14.5525, 14.9725, 15.3450, 15.9175, 16.0425, 16.591,
};

const ul_snr_256qam_mcs_table = [_]f64{
    1.7998,  3.5500,  4.925,   5.5625,  6.0500,  7.98266, 8.6250,  9.5425,  10.4175, 11.3548,
    12.3695, 12.8250, 13.1375, 13.8475, 14.6875, 15.554,  15.9540, 16.1070, 16.8250, 17.0625,
    17.4250, 17.9375, 18.1160, 18.5525, 18.8725, 19.0150, 20.591,  21.691,
};

const buffer_size_levels_5bit = [_]u32{
    0,     10,    14,    20,    28,    38,     53,     74,     102,  142,  198,   276,
    384,   535,   745,   1038,  1446,  2014,   2806,   3909,   5446, 7587, 10570, 14726,
    20516, 28581, 39818, 55474, 77284, 107669, 150000, 150000,
};

const buffer_size_levels_8bit = [_]u32{
    0,        10,       11,       12,       13,       14,       15,       16,       17,       18,       19,       20,
    22,       23,       25,       26,       28,       30,       32,       34,       36,       38,       40,       43,
    46,       49,       52,       55,       59,       62,       66,       71,       75,       80,       85,       91,
    97,       103,      110,      117,      124,      132,      141,      150,      160,      170,      181,      193,
    205,      218,      233,      248,      264,      281,      299,      318,      339,      361,      384,      409,
    436,      464,      494,      526,      560,      597,      635,      677,      720,      767,      817,      870,
    926,      987,      1051,     1119,     1191,     1269,     1351,     1439,     1532,     1631,     1737,     1850,
    1970,     2098,     2234,     2379,     2533,     2698,     2873,     3059,     3258,     3469,     3694,     3934,
    4189,     4461,     4751,     5059,     5387,     5737,     6109,     6506,     6928,     7378,     7857,     8367,
    8910,     9488,     10104,    10760,    11458,    12202,    12994,    13838,    14736,    15692,    16711,    17795,
    18951,    20181,    21491,    22885,    24371,    25953,    27638,    29431,    31342,    33376,    35543,    37850,
    40307,    42923,    45709,    48676,    51836,    55200,    58784,    62599,    66663,    70990,    75598,    80505,
    85730,    91295,    97221,    103532,   110252,   117409,   125030,   133146,   141789,   150992,   160793,   171231,
    182345,   194182,   206786,   220209,   234503,   249725,   265935,   283197,   301579,   321155,   342002,   364202,
    387842,   413018,   439827,   468377,   498780,   531156,   565634,   602350,   641449,   683087,   727427,   774645,
    824928,   878475,   935498,   996222,   1060888,  1129752,  1203085,  1281179,  1364342,  1452903,  1547213,  1647644,
    1754595,  1868488,  1989774,  2118933,  2256475,  2402946,  2558924,  2725027,  2901912,  3090279,  3290873,  3504487,
    3731968,  3974215,  4232186,  4506902,  4799451,  5110989,  5442750,  5796046,  6172275,  6572925,  6999582,  7453933,
    7937777,  8453028,  9001725,  9586039,  10208280, 10870913, 11576557, 12328006, 13128233, 13980403, 14887889, 15854280,
    16883401, 17979324, 19146385, 20389201, 21712690, 23122088, 24622972, 26221280, 27923336, 29735875, 31666069, 33721553,
    35910462, 38241455, 40723756, 43367187, 46182206, 49179951, 52372284, 55771835, 59392055, 63247269, 67352729, 71724679,
    76380419, 81338368, 81338368,
};

pub export fn srsran_mac_zig_cqi_to_mcs(cqi: u32, mcs_table: u32) callconv(.c) u32 {
    if (cqi == 0 or cqi >= 16 or mcs_table >= 3) return invalid_u32;
    const val = cqi_to_mcs_table[mcs_table][@intCast(cqi)];
    return if (val < 0) invalid_u32 else @intCast(val);
}

pub export fn srsran_mac_zig_snr_to_mcs_ul(snr: f64, mcs_table: u32, use_transform_precoder: c_int) callconv(.c) u32 {
    var table: []const f64 = undefined;
    switch (mcs_table) {
        0 => table = &ul_snr_mcs_table,
        1 => table = &ul_snr_256qam_mcs_table,
        2 => table = &ul_snr_mcs_table,
        else => return 0,
    }
    if (use_transform_precoder != 0 and mcs_table != 1) {
        table = table[0..28];
    }
    if (snr <= table[0]) return 0;
    if (snr >= table[table.len - 1]) return @intCast(table.len - 1);
    var i: usize = 1;
    while (i < table.len and table[i] <= snr) : (i += 1) {}
    return @intCast(i - 1);
}

pub export fn srsran_mac_zig_sr_diff_mod_zero(slot_diff: u32, period_slots: u32) callconv(.c) u32 {
    if (period_slots == 0) return 0;
    return if (slot_diff % period_slots == 0) 1 else 0;
}

pub export fn srsran_mac_zig_bsr_buffer_size(index: u32, format: u32) callconv(.c) u32 {
    if (index == 0) return 0;
    const max_offset: u32 = 550000;
    switch (format) {
        0, 2 => {
            const clamped: usize = @min(@as(usize, @intCast(index)), buffer_size_levels_5bit.len - 1);
            const base = if (index >= buffer_size_levels_5bit.len - 1) max_offset else 0;
            return buffer_size_levels_5bit[clamped] + base;
        },
        1, 3 => {
            const clamped: usize = @min(@as(usize, @intCast(index)), buffer_size_levels_8bit.len - 1);
            const base = if (index >= buffer_size_levels_8bit.len - 1) max_offset else 0;
            return buffer_size_levels_8bit[clamped] + base;
        },
        else => return 0,
    }
}

pub export fn srsran_mac_zig_sbsr_lcg_id(byte: u8) callconv(.c) u32 {
    return (@as(u32, byte) & 0xe0) >> 5;
}

pub export fn srsran_mac_zig_sbsr_buffer_size(byte: u8) callconv(.c) u32 {
    return @as(u32, byte) & 0x1f;
}

pub export fn srsran_mac_zig_ph_to_db_range(ph: u32, out_min: ?*i32, out_max: ?*i32) callconv(.c) u32 {
    if (out_min == null or out_max == null) return 0;
    if (ph == 0) {
        out_min.?.* = -32;
        out_max.?.* = -32;
    } else if (ph == 63) {
        out_min.?.* = 38;
        out_max.?.* = 38;
    } else if (ph < 55) {
        out_min.?.* = -33 + @as(i32, @intCast(ph));
        out_max.?.* = -32 + @as(i32, @intCast(ph));
    } else {
        out_min.?.* = -33 + @as(i32, @intCast(ph));
        out_max.?.* = -31 + @as(i32, @intCast(ph));
    }
    return 1;
}

pub export fn srsran_mac_zig_p_cmax_to_dbm_range(p_cmax: u32, out_min: ?*i32, out_max: ?*i32) callconv(.c) u32 {
    if (out_min == null or out_max == null) return 0;
    if (p_cmax == 0) {
        out_min.?.* = -29;
        out_max.?.* = -29;
    } else if (p_cmax == 63) {
        out_min.?.* = 33;
        out_max.?.* = 33;
    } else {
        out_min.?.* = -30 + @as(i32, @intCast(p_cmax));
        out_max.?.* = -29 + @as(i32, @intCast(p_cmax));
    }
    return 1;
}

pub export fn srsran_mac_zig_harq_max_pdu_len(cell_nof_prbs: u32, nof_ports: u32) callconv(.c) u32 {
    if (nof_ports == 0 or nof_ports > 4) return 0;
    const bits: u32 = 156 * cell_nof_prbs * nof_ports * 8;
    return (bits + 7) / 8;
}
