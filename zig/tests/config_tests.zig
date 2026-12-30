const std = @import("std");
const config = @import("config");

test "security algorithm preference list parsing and classification" {
    var invalid: [32]u8 = undefined;
    var invalid_len: usize = 0;
    try std.testing.expectEqual(@as(c_int, 0), config.srsran_config_zig_validate_security_algos(" NEA0, nea2 ,NEA3 ", 18, 0, &invalid, invalid.len, &invalid_len));
    try std.testing.expectEqual(@as(c_int, 0), config.srsran_config_zig_validate_security_algos("", 0, 1, &invalid, invalid.len, &invalid_len));
    try std.testing.expectEqual(@as(c_int, 0), config.srsran_config_zig_validate_security_algos("nia1, NIA3,", 11, 1, &invalid, invalid.len, &invalid_len));

    try std.testing.expectEqual(@as(c_int, 1), config.srsran_config_zig_validate_security_algos("nea0, NEA9", 10, 0, &invalid, invalid.len, &invalid_len));
    try std.testing.expectEqualStrings("nea9", invalid[0..invalid_len]);

    try std.testing.expectEqual(@as(c_int, 2), config.srsran_config_zig_validate_security_algos("nia1,NIA0", 9, 1, &invalid, invalid.len, &invalid_len));
    try std.testing.expectEqualStrings("nia0", invalid[0..invalid_len]);

    try std.testing.expectEqual(@as(c_int, 1), config.srsran_config_zig_validate_security_algos("nia1,nia2", 9, 0, &invalid, invalid.len, &invalid_len));
}

test "f1u s-nssai and five-qi pairing" {
    try std.testing.expectEqual(@as(c_int, 1), config.srsran_config_zig_f1u_pair_valid(0, 0));
    try std.testing.expectEqual(@as(c_int, 1), config.srsran_config_zig_f1u_pair_valid(1, 1));
    try std.testing.expectEqual(@as(c_int, 0), config.srsran_config_zig_f1u_pair_valid(1, 0));
    try std.testing.expectEqual(@as(c_int, 0), config.srsran_config_zig_f1u_pair_valid(0, 1));
}

test "plmn and tac validation callbacks" {
    const Ta = struct {
        tac: u32,
        plmns: []const []const u8,
    };
    const Cell = struct { tac: u32, plmn: []const u8 };
    const Ctx = struct {
        no_core: bool = false,
        tas: []const Ta,
        cells: []const Cell,
        fn noCore(raw: ?*anyopaque) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            return if (self.no_core) 1 else 0;
        }
        fn taCount(raw: ?*anyopaque) callconv(.c) usize {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            return self.tas.len;
        }
        fn taTac(raw: ?*anyopaque, idx: usize, out: *u32) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            out.* = self.tas[idx].tac;
            return 1;
        }
        fn taPlmnCount(raw: ?*anyopaque, idx: usize) callconv(.c) usize {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            return self.tas[idx].plmns.len;
        }
        fn plmn(raw: ?*anyopaque, ta_idx: usize, plmn_idx: usize, data: *?[*]const u8, len: *usize) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            const p = self.tas[ta_idx].plmns[plmn_idx];
            data.* = p.ptr;
            len.* = p.len;
            return 1;
        }
        fn cellCount(raw: ?*anyopaque) callconv(.c) usize {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            return self.cells.len;
        }
        fn cellInfo(raw: ?*anyopaque, idx: usize, tac: *u32, data: *?[*]const u8, len: *usize) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            const c = self.cells[idx];
            tac.* = c.tac;
            data.* = c.plmn.ptr;
            len.* = c.plmn.len;
            return 1;
        }
    };
    const tas = [_]Ta{.{ .tac = 7, .plmns = &.{ "00101", "00102" } }};
    const ok_cells = [_]Cell{.{ .tac = 7, .plmn = "00101" }};
    const bad_cells = [_]Cell{.{ .tac = 8, .plmn = "00101" }};
    var ctx_ok = Ctx{ .tas = &tas, .cells = &ok_cells };
    const api = config.PlmnTacApi{
        .ctx = &ctx_ok,
        .no_core = Ctx.noCore,
        .supported_ta_count = Ctx.taCount,
        .supported_ta_tac = Ctx.taTac,
        .supported_ta_plmn_count = Ctx.taPlmnCount,
        .supported_plmn = Ctx.plmn,
        .cell_count = Ctx.cellCount,
        .cell_info = Ctx.cellInfo,
    };
    try std.testing.expectEqual(@as(c_int, 1), config.srsran_config_zig_validate_plmn_and_tacs(&api));
    var ctx_bad = Ctx{ .tas = &tas, .cells = &bad_cells };
    var api_bad = api;
    api_bad.ctx = &ctx_bad;
    try std.testing.expectEqual(@as(c_int, 0), config.srsran_config_zig_validate_plmn_and_tacs(&api_bad));
    ctx_bad.no_core = true;
    try std.testing.expectEqual(@as(c_int, 1), config.srsran_config_zig_validate_plmn_and_tacs(&api_bad));
}
