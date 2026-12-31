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

test "simple config predicates and supported TA autoderivation callbacks" {
    try std.testing.expectEqual(@as(c_int, 0), config.srsran_config_zig_non_empty("", 0));
    try std.testing.expectEqual(@as(c_int, 1), config.srsran_config_zig_non_empty("x", 1));
    try std.testing.expectEqual(@as(c_int, 1), config.srsran_config_zig_nof_threads_valid(0, 999, 8));
    try std.testing.expectEqual(@as(c_int, 1), config.srsran_config_zig_nof_threads_valid(1, 8, 8));
    try std.testing.expectEqual(@as(c_int, 0), config.srsran_config_zig_nof_threads_valid(1, 9, 8));

    const Cell = struct { tac: u32, plmn: []const u8 };
    const Out = struct {
        cleared: bool = false,
        count: usize = 0,
        last_tac: u32 = 0,
        last_plmn: [8]u8 = undefined,
        last_plmn_len: usize = 0,
        cells: []const Cell,
        fn cellCount(raw: ?*anyopaque) callconv(.c) usize {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            return self.cells.len;
        }
        fn cellInfo(raw: ?*anyopaque, idx: usize, tac: *u32, data: *?[*]const u8, len: *usize) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            tac.* = self.cells[idx].tac;
            data.* = self.cells[idx].plmn.ptr;
            len.* = self.cells[idx].plmn.len;
            return 1;
        }
        fn clear(raw: ?*anyopaque) callconv(.c) void {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.cleared = true;
            self.count = 0;
        }
        fn add(raw: ?*anyopaque, tac: u32, data: ?[*]const u8, len: usize) callconv(.c) void {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            self.count += 1;
            self.last_tac = tac;
            self.last_plmn_len = len;
            if (data) |p| @memcpy(self.last_plmn[0..len], p[0..len]);
        }
    };
    const cells = [_]Cell{ .{ .tac = 7, .plmn = "00101" }, .{ .tac = 8, .plmn = "00102" } };
    var out = Out{ .cells = &cells };
    const api = config.AutoderiveTasApi{
        .ctx = &out,
        .cell_count = Out.cellCount,
        .cell_info = Out.cellInfo,
        .clear_supported_tas = Out.clear,
        .add_supported_ta = Out.add,
    };
    config.srsran_config_zig_autoderive_supported_tas_from_cells(&api);
    try std.testing.expect(out.cleared);
    try std.testing.expectEqual(@as(usize, 2), out.count);
    try std.testing.expectEqual(@as(u32, 8), out.last_tac);
    try std.testing.expectEqualStrings("00102", out.last_plmn[0..out.last_plmn_len]);
}

test "security algorithm preference list translation" {
    var codes = [_]u32{ 9, 9, 9, 9 };
    const nea = " NEA2, nea0 ,NEA3,nea1 ";
    try std.testing.expectEqual(
        @as(usize, 4),
        config.srsran_config_zig_security_algo_list(nea.ptr, nea.len, 0, &codes, codes.len),
    );
    try std.testing.expectEqualSlices(u32, &.{ 2, 0, 3, 1 }, &codes);

    const nia = "NIA3, nia1, , nia2,";
    try std.testing.expectEqual(
        @as(usize, 4),
        config.srsran_config_zig_security_algo_list(nia.ptr, nia.len, 1, &codes, codes.len),
    );
    try std.testing.expectEqualSlices(u32, &.{ 3, 1, 0, 2 }, &codes);

    const unknown = "nia1,bogus,nia2";
    try std.testing.expectEqual(
        @as(usize, 3),
        config.srsran_config_zig_security_algo_list(unknown.ptr, unknown.len, 1, &codes, codes.len),
    );
    try std.testing.expectEqualSlices(u32, &.{ 1, 0, 2, 0 }, &codes);

    try std.testing.expectEqual(
        @as(usize, 0),
        config.srsran_config_zig_security_algo_list("", 0, 0, &codes, codes.len),
    );
    try std.testing.expectEqualSlices(u32, &.{ 0, 0, 0, 0 }, &codes);
}
