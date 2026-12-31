const tbs_valid_table = [_]u16{
    24,   24,   24,   24,   32,   40,   48,   56,   64,   72,   80,   88,   96,   104,  112,  120,
    128,  136,  144,  152,  160,  168,  176,  184,  192,  208,  208,  224,  224,  240,  240,  256,
    256,  272,  272,  288,  288,  304,  304,  320,  320,  336,  336,  352,  352,  368,  368,  384,
    384,  408,  408,  408,  432,  432,  432,  456,  456,  456,  480,  480,  480,  504,  504,  504,
    528,  528,  528,  552,  552,  552,  576,  576,  576,  608,  608,  608,  608,  640,  640,  640,
    640,  672,  672,  672,  672,  704,  704,  704,  704,  736,  736,  736,  736,  768,  768,  768,
    768,  808,  808,  808,  808,  808,  848,  848,  848,  848,  848,  888,  888,  888,  888,  888,
    928,  928,  928,  928,  928,  984,  984,  984,  984,  984,  984,  984,  1032, 1032, 1032, 1032,
    1032, 1032, 1064, 1064, 1064, 1064, 1128, 1128, 1128, 1128, 1128, 1128, 1128, 1128, 1160, 1160,
    1160, 1160, 1192, 1192, 1192, 1192, 1224, 1224, 1224, 1224, 1256, 1256, 1256, 1256, 1288, 1288,
    1288, 1288, 1320, 1320, 1320, 1320, 1352, 1352, 1352, 1352, 1416, 1416, 1416, 1416, 1416, 1416,
    1416, 1416, 1480, 1480, 1480, 1480, 1480, 1480, 1480, 1480, 1544, 1544, 1544, 1544, 1544, 1544,
    1544, 1544, 1608, 1608, 1608, 1608, 1608, 1608, 1608, 1608, 1672, 1672, 1672, 1672, 1672, 1672,
    1672, 1672, 1736, 1736, 1736, 1736, 1736, 1736, 1736, 1736, 1800, 1800, 1800, 1800, 1800, 1800,
    1800, 1800, 1864, 1864, 1864, 1864, 1864, 1864, 1864, 1864, 1928, 1928, 1928, 1928, 1928, 1928,
    1928, 1928, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2024, 2088, 2088,
    2088, 2088, 2088, 2088, 2088, 2088, 2152, 2152, 2152, 2152, 2152, 2152, 2152, 2152, 2216, 2216,
    2216, 2216, 2216, 2216, 2216, 2216, 2280, 2280, 2280, 2280, 2280, 2280, 2280, 2280, 2408, 2408,
    2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2408, 2472, 2472,
    2472, 2472, 2472, 2472, 2472, 2472, 2536, 2536, 2536, 2536, 2536, 2536, 2536, 2536, 2600, 2600,
    2600, 2600, 2600, 2600, 2600, 2600, 2664, 2664, 2664, 2664, 2664, 2664, 2664, 2664, 2728, 2728,
    2728, 2728, 2728, 2728, 2728, 2728, 2792, 2792, 2792, 2792, 2792, 2792, 2792, 2792, 2856, 2856,
    2856, 2856, 2856, 2856, 2856, 2856, 2976, 2976, 2976, 2976, 2976, 2976, 2976, 2976, 2976, 2976,
    2976, 2976, 2976, 2976, 2976, 3104, 3104, 3104, 3104, 3104, 3104, 3104, 3104, 3104, 3104, 3104,
    3104, 3104, 3104, 3104, 3104, 3240, 3240, 3240, 3240, 3240, 3240, 3240, 3240, 3240, 3240, 3240,
    3240, 3240, 3240, 3240, 3240, 3240, 3368, 3368, 3368, 3368, 3368, 3368, 3368, 3368, 3368, 3368,
    3368, 3368, 3368, 3368, 3368, 3368, 3496, 3496, 3496, 3496, 3496, 3496, 3496, 3496, 3496, 3496,
    3496, 3496, 3496, 3496, 3496, 3496, 3624, 3624, 3624, 3624, 3624, 3624, 3624, 3624, 3624, 3624,
    3624, 3624, 3624, 3624, 3624, 3624, 3752, 3752, 3752, 3752, 3752, 3752, 3752, 3752, 3752, 3752,
    3752, 3752, 3752, 3752, 3752, 3752, 3824, 3824, 3824, 3824, 3824, 3824, 3824, 3824, 3824,
};

fn pow2(shift: u32) u32 {
    return @as(u32, 1) << @intCast(shift);
}

fn divideCeil(a: u32, b: u32) u32 {
    return (a + b - 1) / b;
}

pub fn scalingFactor(scaling: c_uint) f32 {
    return 1.0 / @as(f32, @floatFromInt(pow2(scaling)));
}

pub fn tableFind(nof_info_prime: c_uint) c_uint {
    const index = divideCeil(nof_info_prime, 8);
    if (index >= tbs_valid_table.len) return 0;
    return tbs_valid_table[index];
}

fn step3(nof_info: f32) u32 {
    var n: u32 = 3;
    if (nof_info > 512.0) {
        const l: i32 = @intFromFloat(@floor(@log2(nof_info)));
        n = @intCast(l - 6);
    }
    const p = pow2(n);
    const scaled: u32 = @intFromFloat(@floor(nof_info / @as(f32, @floatFromInt(p))));
    const nof_info_prime = @max(@as(u32, 24), p * scaled);
    return tableFind(nof_info_prime);
}

fn step4(nof_info: f32, tcr: f32) u32 {
    const l: i32 = @intFromFloat(@floor(@log2(nof_info - 24.0)) - 5.0);
    const n: u32 = @intCast(l);
    const p = pow2(n);
    const rounded: u32 = @intFromFloat(@round((nof_info - 24.0) / @as(f32, @floatFromInt(p))));
    const nof_info_prime = @max(@as(u32, 3840), p * rounded);

    var c: u32 = 1;
    if (tcr <= 0.25) {
        c = divideCeil(nof_info_prime + 24, 3816);
    } else if (nof_info_prime > 8424) {
        c = divideCeil(nof_info_prime + 24, 8424);
    }
    return 8 * c * divideCeil(nof_info_prime + 24, 8 * c) - 24;
}

fn step2(scaling: f32, nof_re: u32, tcr: f32, mod_order: u32, nof_layers: u32) u32 {
    const nof_info = scaling * @as(f32, @floatFromInt(nof_re)) * tcr *
        @as(f32, @floatFromInt(mod_order)) * @as(f32, @floatFromInt(nof_layers));
    if (nof_info <= 3824.0) return step3(nof_info);
    return step4(nof_info, tcr);
}

pub fn calculate(
    nof_symb_sh: c_uint,
    nof_dmrs_prb: c_uint,
    nof_oh_prb: c_uint,
    modulation_order: c_uint,
    target_code_rate: f32,
    nof_layers: c_uint,
    tb_scaling_field: c_uint,
    n_prb: c_uint,
) c_uint {
    const nof_re_prime = 12 * nof_symb_sh - nof_dmrs_prb - nof_oh_prb;
    const nof_re = @min(nof_re_prime, 156) * n_prb;
    const scaling = scalingFactor(tb_scaling_field);
    const tcr = target_code_rate * (1.0 / 1024.0);
    return step2(scaling, nof_re, tcr, modulation_order, nof_layers);
}

pub const McsEntry = struct { mod: u8, rate: f32 };
pub const McsConfig = extern struct { modulation: u8, _pad: [3]u8 = .{ 0, 0, 0 }, target_code_rate: f32 };
pub const pdsch_mcs_table1 = [_]McsEntry{
    .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 157.000000 }, .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 },
    .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 }, .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 },
    .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 2, .rate = 679.000000 }, .{ .mod = 4, .rate = 340.000000 }, .{ .mod = 4, .rate = 378.000000 },
    .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 }, .{ .mod = 4, .rate = 616.000000 },
    .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 6, .rate = 438.000000 }, .{ .mod = 6, .rate = 466.000000 }, .{ .mod = 6, .rate = 517.000000 },
    .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 719.000000 },
    .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 6, .rate = 822.000000 }, .{ .mod = 6, .rate = 873.000000 }, .{ .mod = 6, .rate = 910.000000 },
    .{ .mod = 6, .rate = 948.000000 }, .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
    .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 449.000000 },
    .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 },
    .{ .mod = 4, .rate = 553.000000 }, .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 6, .rate = 466.000000 },
    .{ .mod = 6, .rate = 517.000000 }, .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 },
    .{ .mod = 6, .rate = 719.000000 }, .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 6, .rate = 822.000000 }, .{ .mod = 6, .rate = 873.000000 },
    .{ .mod = 8, .rate = 682.500000 }, .{ .mod = 8, .rate = 711.000000 }, .{ .mod = 8, .rate = 754.000000 }, .{ .mod = 8, .rate = 797.000000 },
    .{ .mod = 8, .rate = 841.000000 }, .{ .mod = 8, .rate = 885.000000 }, .{ .mod = 8, .rate = 916.500000 }, .{ .mod = 8, .rate = 948.000000 },
    .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },   .{ .mod = 8, .rate = 0.000000 },
    .{ .mod = 2, .rate = 30.000000 },  .{ .mod = 2, .rate = 40.000000 },  .{ .mod = 2, .rate = 50.000000 },  .{ .mod = 2, .rate = 64.000000 },
    .{ .mod = 2, .rate = 78.000000 },  .{ .mod = 2, .rate = 99.000000 },  .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 157.000000 },
    .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 },
    .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 }, .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 4, .rate = 340.000000 },
    .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 },
    .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 6, .rate = 438.000000 }, .{ .mod = 6, .rate = 466.000000 }, .{ .mod = 6, .rate = 517.000000 },
    .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 719.000000 },
    .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
};
pub const pdsch_mcs_table2 = [_]McsEntry{
    .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 449.000000 },
    .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 },
    .{ .mod = 4, .rate = 553.000000 }, .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 4, .rate = 658.000000 }, .{ .mod = 6, .rate = 466.000000 },
    .{ .mod = 6, .rate = 517.000000 }, .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 },
    .{ .mod = 6, .rate = 719.000000 }, .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 6, .rate = 822.000000 }, .{ .mod = 6, .rate = 873.000000 },
    .{ .mod = 8, .rate = 682.500000 }, .{ .mod = 8, .rate = 711.000000 }, .{ .mod = 8, .rate = 754.000000 }, .{ .mod = 8, .rate = 797.000000 },
    .{ .mod = 8, .rate = 841.000000 }, .{ .mod = 8, .rate = 885.000000 }, .{ .mod = 8, .rate = 916.500000 }, .{ .mod = 8, .rate = 948.000000 },
    .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },   .{ .mod = 8, .rate = 0.000000 },
};
pub const pdsch_mcs_table3 = [_]McsEntry{
    .{ .mod = 2, .rate = 30.000000 },  .{ .mod = 2, .rate = 40.000000 },  .{ .mod = 2, .rate = 50.000000 },  .{ .mod = 2, .rate = 64.000000 },
    .{ .mod = 2, .rate = 78.000000 },  .{ .mod = 2, .rate = 99.000000 },  .{ .mod = 2, .rate = 120.000000 }, .{ .mod = 2, .rate = 157.000000 },
    .{ .mod = 2, .rate = 193.000000 }, .{ .mod = 2, .rate = 251.000000 }, .{ .mod = 2, .rate = 308.000000 }, .{ .mod = 2, .rate = 379.000000 },
    .{ .mod = 2, .rate = 449.000000 }, .{ .mod = 2, .rate = 526.000000 }, .{ .mod = 2, .rate = 602.000000 }, .{ .mod = 4, .rate = 340.000000 },
    .{ .mod = 4, .rate = 378.000000 }, .{ .mod = 4, .rate = 434.000000 }, .{ .mod = 4, .rate = 490.000000 }, .{ .mod = 4, .rate = 553.000000 },
    .{ .mod = 4, .rate = 616.000000 }, .{ .mod = 6, .rate = 438.000000 }, .{ .mod = 6, .rate = 466.000000 }, .{ .mod = 6, .rate = 517.000000 },
    .{ .mod = 6, .rate = 567.000000 }, .{ .mod = 6, .rate = 616.000000 }, .{ .mod = 6, .rate = 666.000000 }, .{ .mod = 6, .rate = 719.000000 },
    .{ .mod = 6, .rate = 772.000000 }, .{ .mod = 2, .rate = 0.000000 },   .{ .mod = 4, .rate = 0.000000 },   .{ .mod = 6, .rate = 0.000000 },
};
pub fn pdschMcs(table: u32, index: u32) ?McsEntry {
    const table_arr: []const McsEntry = switch (table) {
        0 => &pdsch_mcs_table1,
        1 => &pdsch_mcs_table2,
        2 => &pdsch_mcs_table3,
        else => return null,
    };
    if (index >= table_arr.len) return null;
    return table_arr[index];
}
