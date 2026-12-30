// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

//! Zig implementation of support primitives migrated in M3.

const std = @import("std");

const prime_numbers = [_]u32{
    2,    3,    5,    7,    11,   13,   17,   19,   23,   29,   31,   37,   41,   43,   47,   53,
    59,   61,   67,   71,   73,   79,   83,   89,   97,   101,  103,  107,  109,  113,  127,  131,
    137,  139,  149,  151,  157,  163,  167,  173,  179,  181,  191,  193,  197,  199,  211,  223,
    227,  229,  233,  239,  241,  251,  257,  263,  269,  271,  277,  281,  283,  293,  307,  311,
    313,  317,  331,  337,  347,  349,  353,  359,  367,  373,  379,  383,  389,  397,  401,  409,
    419,  421,  431,  433,  439,  443,  449,  457,  461,  463,  467,  479,  487,  491,  499,  503,
    509,  521,  523,  541,  547,  557,  563,  569,  571,  577,  587,  593,  599,  601,  607,  613,
    617,  619,  631,  641,  643,  647,  653,  659,  661,  673,  677,  683,  691,  701,  709,  719,
    727,  733,  739,  743,  751,  757,  761,  769,  773,  787,  797,  809,  811,  821,  823,  827,
    829,  839,  853,  857,  859,  863,  877,  881,  883,  887,  907,  911,  919,  929,  937,  941,
    947,  953,  967,  971,  977,  983,  991,  997,  1009, 1013, 1019, 1021, 1031, 1033, 1039, 1049,
    1051, 1061, 1063, 1069, 1087, 1091, 1093, 1097, 1103, 1109, 1117, 1123, 1129, 1151, 1153, 1163,
    1171, 1181, 1187, 1193, 1201, 1213, 1217, 1223, 1229, 1231, 1237, 1249, 1259, 1277, 1279, 1283,
    1289, 1291, 1297, 1301, 1303, 1307, 1319, 1321, 1327, 1361, 1367, 1373, 1381, 1399, 1409, 1423,
    1427, 1429, 1433, 1439, 1447, 1451, 1453, 1459, 1471, 1481, 1483, 1487, 1489, 1493, 1499, 1511,
    1523, 1531, 1543, 1549, 1553, 1559, 1567, 1571, 1579, 1583, 1597, 1601, 1607, 1609, 1613, 1619,
    1621, 1627, 1637, 1657, 1663, 1667, 1669, 1693, 1697, 1699, 1709, 1721, 1723, 1733, 1741, 1747,
    1753, 1759, 1777, 1783, 1787, 1789, 1801, 1811, 1823, 1831, 1847, 1861, 1867, 1871, 1873, 1877,
    1879, 1889, 1901, 1907, 1913, 1931, 1933, 1949, 1951, 1973, 1979, 1987, 1993, 1997, 1999, 2003,
    2011, 2017, 2027, 2029, 2039, 2053, 2063, 2069, 2081, 2083, 2087, 2089, 2099, 2111, 2113, 2129,
    2131, 2137, 2141, 2143, 2153, 2161, 2179, 2203, 2207, 2213, 2221, 2237, 2239, 2243, 2251, 2267,
    2269, 2273, 2281, 2287, 2293, 2297, 2309, 2311, 2333, 2339, 2341, 2347, 2351, 2357, 2371, 2377,
    2381, 2383, 2389, 2393, 2399, 2411, 2417, 2423, 2437, 2441, 2447, 2459, 2467, 2473, 2477, 2503,
    2521, 2531, 2539, 2543, 2549, 2551, 2557, 2579, 2591, 2593, 2609, 2617, 2621, 2633, 2647, 2657,
    2659, 2663, 2671, 2677, 2683, 2687, 2689, 2693, 2699, 2707, 2711, 2713, 2719, 2729, 2731, 2741,
    2749, 2753, 2767, 2777, 2789, 2791, 2797, 2801, 2803, 2819, 2833, 2837, 2843, 2851, 2857, 2861,
    2879, 2887, 2897, 2903, 2909, 2917, 2927, 2939, 2953, 2957, 2963, 2969, 2971, 2999, 3001, 3011,
    3019, 3023, 3037, 3041, 3049, 3061, 3067, 3079, 3083, 3089, 3109, 3119, 3121, 3137, 3163, 3167,
    3169, 3181, 3187, 3191, 3203, 3209, 3217, 3221, 3229, 3251, 3253, 3257, 3259, 3271, 3299,
};

pub fn primeGreaterThan(n: u32) ?u32 {
    for (prime_numbers) |p| {
        if (p > n) return p;
    }
    return null;
}

pub fn primeLowerThan(n: u32) ?u32 {
    if (n >= prime_numbers[prime_numbers.len - 1]) return null;
    var i: usize = prime_numbers.len;
    while (i > 0) {
        i -= 1;
        if (prime_numbers[i] < n) return prime_numbers[i];
    }
    return 2;
}

pub export fn srsran_support_zig_prime_greater_than(n: c_uint, out: ?*c_uint) callconv(.c) c_int {
    const result = primeGreaterThan(@intCast(n)) orelse return -2;
    const dst = out orelse return -1;
    dst.* = @intCast(result);
    return 0;
}

pub export fn srsran_support_zig_prime_lower_than(n: c_uint, out: ?*c_uint) callconv(.c) c_int {
    const result = primeLowerThan(@intCast(n)) orelse return -1;
    const dst = out orelse return -1;
    dst.* = @intCast(result);
    return 0;
}

pub const BitWriter = extern struct {
    ctx: ?*anyopaque,
    append_zero_byte: ?*const fn (?*anyopaque) callconv(.c) c_int,
    add_last_byte: ?*const fn (?*anyopaque, u8) callconv(.c) c_int,
};

pub const BitReader = extern struct {
    ctx: ?*anyopaque,
    is_end: ?*const fn (?*anyopaque) callconv(.c) c_int,
    current_byte: ?*const fn (?*anyopaque) callconv(.c) u8,
    advance_byte: ?*const fn (?*anyopaque) callconv(.c) void,
};

pub export fn srsran_support_zig_bit_encode_pack(
    writer: ?*const BitWriter,
    offset: ?*u8,
    val_in: u64,
    n_bits_in: u32,
) callconv(.c) c_int {
    const w = writer orelse return 0;
    const off_ptr = offset orelse return 0;
    const append_zero = w.append_zero_byte orelse return 0;
    const add_last = w.add_last_byte orelse return 0;
    if (n_bits_in > 64) return 0;

    var val = val_in;
    var n_bits = @as(u32, @intCast(n_bits_in));
    var off = off_ptr.*;
    while (n_bits > 0) {
        if (off == 0) {
            if (append_zero(w.ctx) == 0) return 0;
        }
        if (n_bits < 64) {
            const shift: u6 = @intCast(n_bits);
            const mask = (@as(u64, 1) << shift) - 1;
            val &= mask;
        }
        if (8 - @as(u32, off) > n_bits) {
            const shift: u6 = @intCast(8 - @as(u32, off) - n_bits);
            const shifted: u8 = @truncate(val << shift);
            if (add_last(w.ctx, shifted) == 0) return 0;
            off += @intCast(n_bits);
            n_bits = 0;
            continue;
        }
        const shift: u6 = @intCast(n_bits - 8 + @as(u32, off));
        const shifted: u8 = @truncate(val >> shift);
        if (add_last(w.ctx, shifted) == 0) return 0;
        n_bits -= 8 - @as(u32, off);
        off = 0;
    }
    off_ptr.* = off;
    return 1;
}

pub export fn srsran_support_zig_bit_decode_advance(
    offset: ?*u8,
    remaining_bytes: usize,
    n_bits: u32,
    bytes_to_advance: ?*usize,
) callconv(.c) c_int {
    const off_ptr = offset orelse return 0;
    const out = bytes_to_advance orelse return 0;
    const total: u64 = @as(u64, off_ptr.*) + @as(u64, n_bits);
    const bytes_required: u64 = (total + 7) / 8;
    if (bytes_required > @as(u64, remaining_bytes)) return 0;
    out.* = @intCast(total / 8);
    off_ptr.* = @intCast(total % 8);
    return 1;
}

pub export fn srsran_support_zig_bit_decode_bits(
    reader: ?*const BitReader,
    offset: ?*u8,
    n_bits_in: u32,
    out: ?*u64,
) callconv(.c) c_int {
    const r = reader orelse return 0;
    const off_ptr = offset orelse return 0;
    const dst = out orelse return 0;
    const is_end = r.is_end orelse return 0;
    const current_byte = r.current_byte orelse return 0;
    const advance_byte = r.advance_byte orelse return 0;

    var val: u64 = 0;
    var n_bits: u32 = @intCast(n_bits_in);
    var off = off_ptr.*;
    while (n_bits > 0) {
        if (is_end(r.ctx) != 0) {
            off_ptr.* = off;
            dst.* = val;
            return 0;
        }
        const space: u32 = 8 - @as(u32, off);
        if (space > n_bits) {
            const shift_l: u5 = @intCast(space);
            const shift_r: u5 = @intCast(space - n_bits);
            const mask: u8 = @truncate((@as(u32, 1) << shift_l) - (@as(u32, 1) << shift_r));
            const b: u8 = current_byte(r.ctx) & mask;
            const b_shift: u3 = @intCast(space - n_bits);
            val += @as(u64, b >> b_shift);
            off += @intCast(n_bits);
            n_bits = 0;
            continue;
        }
        const shift: u5 = @intCast(space);
        const mask: u8 = @truncate((@as(u32, 1) << shift) - 1);
        const b: u8 = current_byte(r.ctx) & mask;
        const out_shift: u6 = @intCast(n_bits - 8 + @as(u32, off));
        val += @as(u64, b) << out_shift;
        n_bits -= space;
        off = 0;
        advance_byte(r.ctx);
    }
    off_ptr.* = off;
    dst.* = val;
    return 1;
}

pub export fn srsran_support_zig_bit_decode_bytes(
    reader: ?*const BitReader,
    offset: ?*u8,
    out: ?[*]u8,
    len: usize,
    remaining_bytes: usize,
) callconv(.c) c_int {
    if (len == 0) return 1;
    if (len > remaining_bytes) return 0;
    const dst = out orelse return 0;
    for (0..len) |i| {
        var value: u64 = 0;
        if (srsran_support_zig_bit_decode_bits(reader, offset, 8, &value) == 0) return 0;
        dst[i] = @truncate(value);
    }
    return 1;
}

const net = std.Io.net;

const SockStorage = extern struct {
    family: u16 align(8),
    padding: [126]u8,
};

const SockIn = extern struct {
    family: u16,
    port: u16,
    addr: [4]u8,
    zero: [8]u8,
};

const SockIn6 = extern struct {
    family: u16,
    port: u16,
    flowinfo: u32,
    addr: [16]u8,
    scope_id: u32,
};

fn clearStorage(out: *anyopaque) void {
    const dst: [*]u8 = @ptrCast(out);
    @memset(dst[0..128], 0);
}

pub fn parseTransportLayerAddress(ip: []const u8, storage: *anyopaque, addrlen: *u32) bool {
    const parsed = net.IpAddress.parse(ip, 0) catch return false;
    clearStorage(storage);
    const out: [*]u8 = @ptrCast(storage);
    switch (parsed) {
        .ip4 => |ip4| {
            var addr = std.mem.zeroes(SockIn);
            addr.family = 2;
            addr.addr = ip4.bytes;
            const src: [*]const u8 = @ptrCast(&addr);
            @memcpy(out[0..@sizeOf(SockIn)], src[0..@sizeOf(SockIn)]);
            addrlen.* = @sizeOf(SockIn);
        },
        .ip6 => |ip6| {
            var addr = std.mem.zeroes(SockIn6);
            addr.family = 10;
            addr.addr = ip6.bytes;
            const src: [*]const u8 = @ptrCast(&addr);
            @memcpy(out[0..@sizeOf(SockIn6)], src[0..@sizeOf(SockIn6)]);
            addrlen.* = @sizeOf(SockIn6);
        },
    }
    return true;
}

fn parseBitGroup(bits: []const u8) ?u64 {
    var value: u64 = 0;
    for (bits) |ch| {
        if (ch != '0' and ch != '1') return null;
        value = (value << 1) | @as(u64, ch - '0');
    }
    return value;
}

pub fn transportLayerAddressFromBitstring(bits: []const u8, storage: *anyopaque, addrlen: *u32) bool {
    if (bits.len == 32) {
        var bytes: [4]u8 = undefined;
        for (0..4) |i| {
            bytes[i] = @intCast(parseBitGroup(bits[i * 8 ..][0..8]) orelse return false);
        }
        clearStorage(storage);
        const out: [*]u8 = @ptrCast(storage);
        var addr = std.mem.zeroes(SockIn);
        addr.family = 2;
        addr.addr = bytes;
        const src: [*]const u8 = @ptrCast(&addr);
        @memcpy(out[0..@sizeOf(SockIn)], src[0..@sizeOf(SockIn)]);
        addrlen.* = @sizeOf(SockIn);
        return true;
    }
    if (bits.len == 128) {
        var bytes: [16]u8 = undefined;
        for (0..8) |i| {
            const value = parseBitGroup(bits[i * 16 ..][0..16]) orelse return false;
            bytes[2 * i] = @intCast((value >> 8) & 0xff);
            bytes[2 * i + 1] = @intCast(value & 0xff);
        }
        clearStorage(storage);
        const out: [*]u8 = @ptrCast(storage);
        var addr = std.mem.zeroes(SockIn6);
        addr.family = 10;
        addr.addr = bytes;
        const src: [*]const u8 = @ptrCast(&addr);
        @memcpy(out[0..@sizeOf(SockIn6)], src[0..@sizeOf(SockIn6)]);
        addrlen.* = @sizeOf(SockIn6);
        return true;
    }
    return false;
}

pub fn transportLayerAddressToBitstring(storage: []const u8, out: []u8) ?usize {
    if (storage.len < 2) return null;
    const family = @as(u16, storage[0]) | (@as(u16, storage[1]) << 8);
    if (family == 2) {
        if (storage.len < @sizeOf(SockIn) or out.len < 32) return null;
        for (0..4) |i| {
            const byte = storage[4 + i];
            for (0..8) |b| {
                out[i * 8 + b] = if ((byte >> @intCast(7 - b)) & 1 != 0) '1' else '0';
            }
        }
        return 32;
    }
    if (family == 10) {
        if (storage.len < @sizeOf(SockIn6) or out.len < 128) return null;
        for (0..16) |i| {
            const byte = storage[8 + i];
            for (0..8) |b| {
                out[i * 8 + b] = if ((byte >> @intCast(7 - b)) & 1 != 0) '1' else '0';
            }
        }
        return 128;
    }
    return null;
}

pub export fn srsran_support_zig_tla_from_string(
    ip_str: ?[*]const u8,
    ip_len: usize,
    storage: ?*anyopaque,
    addrlen: ?*u32,
) callconv(.c) c_int {
    if (ip_len == 0) return -1;
    const src = ip_str orelse return -1;
    const out = storage orelse return -1;
    const len = addrlen orelse return -1;
    return if (parseTransportLayerAddress(src[0..ip_len], out, len)) 0 else -1;
}

pub export fn srsran_support_zig_tla_from_bitstring(
    bit_str: ?[*]const u8,
    bit_len: usize,
    storage: ?*anyopaque,
    addrlen: ?*u32,
) callconv(.c) c_int {
    const src = bit_str orelse return -1;
    const out = storage orelse return -1;
    const len = addrlen orelse return -1;
    return if (transportLayerAddressFromBitstring(src[0..bit_len], out, len)) 0 else -1;
}

pub export fn srsran_support_zig_tla_to_bitstring(
    storage: ?*const anyopaque,
    addrlen: u32,
    out: ?[*]u8,
    out_len: usize,
) callconv(.c) c_int {
    const src = storage orelse return -1;
    const dst = out orelse return -1;
    const len: usize = @intCast(addrlen);
    const bytes: [*]const u8 = @ptrCast(src);
    const n = transportLayerAddressToBitstring(bytes[0..@min(len, 128)], dst[0..out_len]) orelse return -1;
    return @intCast(n);
}

pub export fn srsran_support_zig_tla_equal(
    a: ?*const anyopaque,
    a_len: u32,
    b: ?*const anyopaque,
    b_len: u32,
) callconv(.c) c_int {
    if (a_len != b_len) return 0;
    if (a_len == 0) return 1;
    const ap = a orelse return 0;
    const bp = b orelse return 0;
    const ab: [*]const u8 = @ptrCast(ap);
    const bb: [*]const u8 = @ptrCast(bp);
    const len: usize = @intCast(a_len);
    return if (std.mem.eql(u8, ab[0..len], bb[0..len])) 1 else 0;
}

pub export fn srsran_support_zig_tla_less(
    a: ?*const anyopaque,
    a_len: u32,
    b: ?*const anyopaque,
    b_len: u32,
) callconv(.c) c_int {
    if (a_len != b_len) return if (a_len < b_len) 1 else 0;
    if (a_len == 0) return 0;
    const ap = a orelse return 0;
    const bp = b orelse return 0;
    const ab: [*]const u8 = @ptrCast(ap);
    const bb: [*]const u8 = @ptrCast(bp);
    const len: usize = @intCast(a_len);
    return if (std.mem.order(u8, ab[0..len], bb[0..len]) == .lt) 1 else 0;
}

const c = std.c;
const NI_MAXHOST: usize = 1025;
const NI_MAXSERV: usize = 32;

fn sockaddrFamily(storage: []const u8) u16 {
    if (storage.len < 2) return 0;
    return std.mem.readInt(u16, storage[0..2], .little);
}

pub export fn srsran_support_zig_getnameinfo(
    addr: ?*const anyopaque,
    addrlen: u32,
    host: ?[*]u8,
    host_len: usize,
    port: ?*c_int,
) callconv(.c) c_int {
    const src = addr orelse return 0;
    const host_ptr = host orelse return 0;
    const port_ptr = port orelse return 0;
    var serv_buf: [NI_MAXSERV]u8 = undefined;
    const rc = c.getnameinfo(
        @ptrCast(@alignCast(src)),
        @intCast(addrlen),
        host_ptr,
        @intCast(@min(host_len, @as(usize, std.math.maxInt(c.socklen_t)))),
        &serv_buf,
        serv_buf.len,
        .{ .NUMERICHOST = true, .NUMERICSERV = true },
    );
    if (@backingInt(rc) != 0) return 0;
    const serv_slice = std.mem.sliceTo(&serv_buf, 0);
    port_ptr.* = std.fmt.parseInt(c_int, serv_slice, 10) catch return 0;
    return 1;
}

pub export fn srsran_support_zig_sockaddr_to_ip_str(
    addr: ?*const anyopaque,
    addrlen: u32,
    out: ?[*]u8,
    out_len: usize,
) callconv(.c) c_int {
    _ = addrlen;
    const src = addr orelse return 0;
    const dst = out orelse return 0;
    const raw: [*]const u8 = @ptrCast(src);
    const family = @as(u16, raw[0]) | (@as(u16, raw[1]) << 8);
    const eff_len: u32 = if (family == 2) 16 else if (family == 10) 28 else return 0;
    var host_buf: [NI_MAXHOST]u8 = undefined;
    const rc = c.getnameinfo(
        @ptrCast(@alignCast(src)),
        @intCast(eff_len),
        &host_buf,
        host_buf.len,
        null,
        0,
        .{ .NUMERICHOST = true },
    );
    if (@backingInt(rc) != 0) return 0;
    const host_slice = std.mem.sliceTo(&host_buf, 0);
    if (host_slice.len >= out_len) return 0;
    @memcpy(dst[0..host_slice.len], host_slice);
    dst[host_slice.len] = 0;
    return 1;
}

pub export fn srsran_support_zig_sockaddr_to_port(addr: ?*const anyopaque, ok: ?*c_int) callconv(.c) c_int {
    const ok_ptr = ok orelse return 0;
    const src = addr orelse {
        ok_ptr.* = 0;
        return 0;
    };
    const bytes: [*]const u8 = @ptrCast(src);
    const family = @as(u16, bytes[0]) | (@as(u16, bytes[1]) << 8);
    if (family == 2 or family == 10) {
        ok_ptr.* = 1;
        return @intCast(std.mem.readInt(u16, bytes[2..4], .big));
    }
    ok_ptr.* = 0;
    return 0;
}

fn lastErrno() c_int {
    return @intCast(c._errno().*);
}

pub export fn srsran_support_zig_set_reuse_addr(fd: c_int, err_out: ?*c_int) callconv(.c) c_int {
    var one: c_int = 1;
    if (c.setsockopt(fd, c.SOL.SOCKET, c.SO.REUSEADDR, &one, @sizeOf(c_int)) != 0) {
        if (err_out) |e| e.* = lastErrno();
        return 0;
    }
    return 1;
}

pub export fn srsran_support_zig_bind_to_interface(
    fd: c_int,
    ifname: ?[*]const u8,
    len: usize,
    err_out: ?*c_int,
) callconv(.c) c_int {
    const name = ifname orelse {
        if (err_out) |e| e.* = 22;
        return 0;
    };
    var req: [40]u8 = @splat(0);
    const copy_len = @min(len, 15);
    @memcpy(req[0..copy_len], name[0..copy_len]);
    if (c.setsockopt(fd, c.SOL.SOCKET, c.SO.BINDTODEVICE, &req, req.len) != 0) {
        if (err_out) |e| e.* = lastErrno();
        return 0;
    }
    return 1;
}

pub export fn srsran_support_zig_set_receive_timeout(
    fd: c_int,
    seconds: i64,
    err_out: ?*c_int,
) callconv(.c) c_int {
    var tv = std.mem.zeroes(c.timeval);
    tv.sec = @intCast(seconds);
    tv.usec = 0;
    if (c.setsockopt(fd, c.SOL.SOCKET, c.SO.RCVTIMEO, &tv, @sizeOf(c.timeval)) != 0) {
        if (err_out) |e| e.* = lastErrno();
        return 0;
    }
    return 1;
}

pub export fn srsran_support_zig_set_non_blocking(fd: c_int, err_out: ?*c_int) callconv(.c) c_int {
    const flags = c.fcntl(fd, std.posix.F.GETFL);
    if (flags == -1) {
        if (err_out) |e| e.* = lastErrno();
        return 0;
    }
    const nonblock: c_int = @intCast(std.posix.SOCK.NONBLOCK);
    if (c.fcntl(fd, std.posix.F.SETFL, flags | nonblock) == -1) {
        if (err_out) |e| e.* = lastErrno();
        return 0;
    }
    return 1;
}

const SOCK_STREAM: c_int = 1;
const SOCK_DGRAM: c_int = 2;
const SOCK_RAW: c_int = 3;
const SOCK_RDM: c_int = 4;
const SOCK_SEQPACKET: c_int = 5;
const SOCK_DCCP: c_int = 6;
const SOCK_PACKET: c_int = 10;

pub export fn srsran_support_zig_sock_type_to_str(socket_type: c_int) callconv(.c) [*:0]const u8 {
    return switch (socket_type) {
        SOCK_STREAM => "SOCK_STREAM",
        SOCK_DGRAM => "SOCK_DGRAM",
        SOCK_RAW => "SOCK_RAW",
        SOCK_RDM => "SOCK_RDM",
        SOCK_SEQPACKET => "SOCK_SEQPACKET",
        SOCK_DCCP => "SOCK_DCCP",
        SOCK_PACKET => "SOCK_PACKET",
        else => "unknown type",
    };
}

pub export fn srsran_support_zig_token_bucket_consume(
    tokens_in_bucket: ?*u32,
    tokens: u32,
    stopped: u8,
) callconv(.c) c_int {
    if (stopped != 0) return 0;
    const in_bucket = tokens_in_bucket orelse return 0;
    if (tokens > in_bucket.*) return 0;
    in_bucket.* -= tokens;
    return 1;
}

pub export fn srsran_support_zig_token_bucket_refill(
    tokens_in_bucket: ?*u32,
    max_tokens: u32,
    tokens: u32,
    stopped: u8,
) callconv(.c) c_int {
    if (stopped != 0) return 2;
    const in_bucket = tokens_in_bucket orelse return 2;
    const sum: u64 = @as(u64, in_bucket.*) + @as(u64, tokens);
    in_bucket.* = @intCast(@min(@as(u64, max_tokens), sum));
    return if (in_bucket.* == max_tokens) 1 else 0;
}

pub export fn srsran_support_zig_token_bucket_stop(stopped: ?*u8) callconv(.c) c_int {
    const st = stopped orelse return 0;
    if (st.* != 0) return 0;
    st.* = 1;
    return 1;
}

threadlocal var exec_ctx_workers: u32 = 1;
threadlocal var exec_ctx_worker_index: u32 = 0;

pub export fn srsran_support_zig_exec_ctx_get_workers() callconv(.c) c_uint {
    return @intCast(exec_ctx_workers);
}

pub export fn srsran_support_zig_exec_ctx_get_worker_index() callconv(.c) c_uint {
    return @intCast(exec_ctx_worker_index);
}

pub export fn srsran_support_zig_exec_ctx_set(nof_workers: c_uint, worker_index: c_uint) callconv(.c) void {
    if (nof_workers > 0) {
        exec_ctx_workers = @intCast(nof_workers);
        exec_ctx_worker_index = @intCast(worker_index);
    }
}

fn hexNibble(ch: u8) ?u8 {
    return switch (ch) {
        '0'...'9' => ch - '0',
        'a'...'f' => ch - 'a' + 10,
        'A'...'F' => ch - 'A' + 10,
        else => null,
    };
}

pub fn hexDecode(input: []const u8, out: []u8) bool {
    if (input.len % 2 != 0) return false;
    if (input.len / 2 > out.len) return false;
    var i: usize = 0;
    while (i < input.len) : (i += 2) {
        const hi = hexNibble(input[i]) orelse return false;
        const lo = hexNibble(input[i + 1]) orelse return false;
        out[i / 2] = (hi << 4) | lo;
    }
    return true;
}

pub export fn srsran_support_zig_hex_decode(
    hex: ?[*]const u8,
    hex_len: usize,
    out: ?[*]u8,
    out_len: usize,
) callconv(.c) c_int {
    if (hex_len == 0) return 1;
    const src = hex orelse return 0;
    const dst = out orelse return 0;
    return if (hexDecode(src[0..hex_len], dst[0..out_len])) 1 else 0;
}

pub export fn srsran_support_zig_align_next(ptr: usize, alignment: usize) callconv(.c) usize {
    if (alignment == 0) return ptr;
    const mask = alignment - 1;
    return (ptr + mask) & ~mask;
}

pub const PopTaskFn = ?*const fn (?*anyopaque) callconv(.c) c_int;

pub export fn srsran_support_zig_worker_loop(ctx: ?*anyopaque, pop_fn: PopTaskFn) callconv(.c) void {
    const f = pop_fn orelse return;
    while (f(ctx) != 0) {}
}

pub export fn srsran_support_zig_timer_next_timeout(now: u32, duration_count: i64) callconv(.c) u32 {
    const dur: u32 = if (duration_count <= 1) 1 else @intCast(duration_count);
    return now +% dur;
}

pub export fn srsran_support_zig_timer_wheel_index(timeout: u32, mask: u32) callconv(.c) u32 {
    return timeout & mask;
}

pub export fn srsran_support_zig_epoll_classify(events: u32) callconv(.c) c_int {
    const epollin: u32 = 0x001;
    const epollerr: u32 = 0x008;
    const epollhup: u32 = 0x010;
    const epollrdhup: u32 = 0x2000;
    if ((events & (epollerr | epollhup | epollrdhup)) != 0 or (events & epollin) == 0) {
        if ((events & (epollhup | epollrdhup)) != 0) return 1;
        if ((events & epollerr) != 0) return 2;
        return 3;
    }
    return 0;
}

pub export fn srsran_support_zig_sctp_set_nodelay(fd: c_int, value: c_int, err_out: ?*c_int) callconv(.c) c_int {
    const ipproto_sctp: c_int = 132;
    const sctp_nodelay: u32 = 3;
    var optval: c_int = if (value != 0) 1 else 0;
    if (c.setsockopt(fd, ipproto_sctp, sctp_nodelay, &optval, @sizeOf(c_int)) != 0) {
        if (err_out) |e| e.* = lastErrno();
        return 0;
    }
    return 1;
}

pub const YamlNodeApi = extern struct {
    ctx: ?*anyopaque,
    node_type: ?*const fn (?*anyopaque, ?*const anyopaque) callconv(.c) c_int,
    map_key: ?*const fn (?*anyopaque, ?*const anyopaque, usize, *?[*]const u8, *usize) callconv(.c) c_int,
    child_count: ?*const fn (?*anyopaque, ?*const anyopaque) callconv(.c) usize,
    map_value: ?*const fn (?*anyopaque, ?*const anyopaque, usize) callconv(.c) ?*const anyopaque,
    seq_item: ?*const fn (?*anyopaque, ?*const anyopaque, usize) callconv(.c) ?*const anyopaque,
    scalar_data: ?*const fn (?*anyopaque, ?*const anyopaque, *usize) callconv(.c) ?[*]const u8,
    dump_data: ?*const fn (?*anyopaque, ?*const anyopaque, *usize) callconv(.c) ?[*]const u8,
};

pub const YamlEmitApi = extern struct {
    ctx: ?*anyopaque,
    emit_item: ?*const fn (
        ?*anyopaque,
        ?[*]const u8,
        usize,
        ?[*]const ?[*]const u8,
        ?[*]const usize,
        usize,
        ?[*]const ?[*]const u8,
        ?[*]const usize,
        usize,
    ) callconv(.c) c_int,
};

const YamlFlatten = struct {
    node_api: *const YamlNodeApi,
    emit_api: *const YamlEmitApi,
    arena: std.heap.ArenaAllocator,
    prefix: std.ArrayList([]const u8),

    fn init(node_api: *const YamlNodeApi, emit_api: *const YamlEmitApi) YamlFlatten {
        return .{
            .node_api = node_api,
            .emit_api = emit_api,
            .arena = std.heap.ArenaAllocator.init(std.heap.c_allocator),
            .prefix = std.ArrayList([]const u8).empty,
        };
    }

    fn deinit(self: *YamlFlatten) void {
        self.prefix.deinit(std.heap.c_allocator);
        self.arena.deinit();
    }

    fn emit(self: *YamlFlatten, name: []const u8, inputs: []const []const u8) bool {
        const emit_cb = self.emit_api.emit_item orelse return false;
        var parent_ptrs: [64]?[*]const u8 = undefined;
        var parent_lens: [64]usize = undefined;
        const n_parents = @min(self.prefix.items.len, parent_ptrs.len);
        for (0..n_parents) |i| {
            parent_ptrs[i] = self.prefix.items[i].ptr;
            parent_lens[i] = self.prefix.items[i].len;
        }
        var input_ptrs: [64]?[*]const u8 = undefined;
        var input_lens: [64]usize = undefined;
        const n_inputs = @min(inputs.len, input_ptrs.len);
        for (0..n_inputs) |i| {
            input_ptrs[i] = inputs[i].ptr;
            input_lens[i] = inputs[i].len;
        }
        return emit_cb(
            self.emit_api.ctx,
            name.ptr,
            name.len,
            &parent_ptrs,
            &parent_lens,
            n_parents,
            &input_ptrs,
            &input_lens,
            n_inputs,
        ) != 0;
    }

    fn pushPrefix(self: *YamlFlatten, key: []const u8) ?[]const u8 {
        const copy = self.arena.allocator().dupe(u8, key) catch return null;
        self.prefix.append(std.heap.c_allocator, copy) catch return null;
        return copy;
    }

    fn flattenNode(self: *YamlFlatten, node: ?*const anyopaque) bool {
        const napi = self.node_api;
        const emit_cb = self.emit_api.emit_item orelse return false;
        _ = emit_cb;
        if (!self.emit("++", &.{})) return false;

        const node_type = napi.node_type orelse return false;
        const child_count = napi.child_count orelse return false;
        const map_key = napi.map_key orelse return false;
        const map_value = napi.map_value orelse return false;
        const seq_item = napi.seq_item orelse return false;
        const scalar_data = napi.scalar_data orelse return false;
        const dump_data = napi.dump_data orelse return false;

        const ty = node_type(napi.ctx, node);
        if (ty == 2) {
            const count = child_count(napi.ctx, node);
            for (0..count) |i| {
                var key_ptr: ?[*]const u8 = null;
                var key_len: usize = 0;
                if (map_key(napi.ctx, node, i, &key_ptr, &key_len) == 0) return false;
                const key_slice: []const u8 = if (key_ptr) |p| p[0..key_len] else "";
                const val_ptr = map_value(napi.ctx, node, i);
                const vty = node_type(napi.ctx, val_ptr);
                if (vty == 1) {
                    var scalar_len: usize = 0;
                    const scalar_ptr = scalar_data(napi.ctx, val_ptr, &scalar_len) orelse "";
                    const value_slice = scalar_ptr[0..scalar_len];
                    if (!self.emit(key_slice, &.{value_slice})) return false;
                } else if (vty == 2) {
                    _ = self.pushPrefix(key_slice) orelse return false;
                    const ok = self.flattenNode(val_ptr);
                    _ = self.prefix.pop();
                    if (!ok) return false;
                } else if (vty == 3) {
                    const item_count = child_count(napi.ctx, val_ptr);
                    var inputs = std.ArrayList([]const u8).empty;
                    defer inputs.deinit(std.heap.c_allocator);
                    for (0..item_count) |j| {
                        const item = seq_item(napi.ctx, val_ptr, j);
                        var dump_len: usize = 0;
                        const dump_ptr = dump_data(napi.ctx, item, &dump_len) orelse "";
                        const dump_copy = self.arena.allocator().dupe(u8, dump_ptr[0..dump_len]) catch return false;
                        inputs.append(std.heap.c_allocator, dump_copy) catch return false;
                    }
                    if (!self.emit(key_slice, inputs.items)) return false;
                } else if (vty == 4) {
                    _ = self.pushPrefix(key_slice) orelse return false;
                    const ok1 = self.emit("++", &.{});
                    const ok2 = ok1 and self.emit("--", &.{});
                    _ = self.prefix.pop();
                    if (!ok2) return false;
                }
            }
        }
        return self.emit("--", &.{});
    }
};

pub export fn srsran_support_zig_yaml_flatten(
    node_api: ?*const YamlNodeApi,
    emit_api: ?*const YamlEmitApi,
    root: ?*const anyopaque,
) callconv(.c) c_int {
    const napi = node_api orelse return -1;
    const eapi = emit_api orelse return -1;
    var flatten = YamlFlatten.init(napi, eapi);
    defer flatten.deinit();
    return if (flatten.flattenNode(root)) 0 else -1;
}

pub const PriorityTryPopFn = ?*const fn (?*anyopaque, usize) callconv(.c) c_int;
pub const PriorityTryPopBulkFn = ?*const fn (?*anyopaque, usize, usize, usize) callconv(.c) usize;

pub export fn srsran_support_zig_priority_try_pop(
    ctx: ?*anyopaque,
    nof_queues: usize,
    pop_fn: PriorityTryPopFn,
) callconv(.c) c_int {
    const f = pop_fn orelse return 0;
    var idx: usize = 0;
    while (idx < nof_queues) : (idx += 1) {
        if (f(ctx, idx) != 0) return 1;
    }
    return 0;
}

pub export fn srsran_support_zig_priority_try_pop_bulk(
    ctx: ?*anyopaque,
    nof_queues: usize,
    batch_size: usize,
    pop_fn: PriorityTryPopBulkFn,
) callconv(.c) usize {
    const f = pop_fn orelse return 0;
    var total: usize = 0;
    var idx: usize = 0;
    while (idx < nof_queues and total < batch_size) : (idx += 1) {
        total += f(ctx, idx, total, batch_size - total);
    }
    return total;
}

pub const ExecManagerApi = extern struct {
    ctx: ?*anyopaque,
    is_null_context: ?*const fn (?*anyopaque) callconv(.c) c_int,
    context_name: ?*const fn (?*anyopaque, *?[*]const u8, *usize) callconv(.c) c_int,
    insert_context: ?*const fn (?*anyopaque, ?[*]const u8, usize) callconv(.c) c_int,
    erase_context: ?*const fn (?*anyopaque, ?[*]const u8, usize) callconv(.c) void,
    executor_count: ?*const fn (?*anyopaque) callconv(.c) usize,
    executor_name: ?*const fn (?*anyopaque, usize, *?[*]const u8, *usize) callconv(.c) c_int,
    executor_ptr: ?*const fn (?*anyopaque, usize) callconv(.c) ?*anyopaque,
    insert_executor: ?*const fn (?*anyopaque, ?[*]const u8, usize, ?*anyopaque) callconv(.c) c_int,
    erase_executor: ?*const fn (?*anyopaque, ?[*]const u8, usize) callconv(.c) void,
};

pub export fn srsran_support_zig_exec_manager_add_context(api: ?*const ExecManagerApi) callconv(.c) c_int {
    const a = api orelse return 1;
    if ((a.is_null_context orelse return 1)(a.ctx) != 0) return 1;
    var name_ptr: ?[*]const u8 = null;
    var name_len: usize = 0;
    if ((a.context_name orelse return 1)(a.ctx, &name_ptr, &name_len) == 0) return 1;
    const name: []const u8 = if (name_ptr) |p| p[0..name_len] else "";
    if (name.len == 0) return 2;
    if ((a.insert_context orelse return 1)(a.ctx, name.ptr, name.len) == 0) return 3;

    const count = (a.executor_count orelse return 1)(a.ctx);
    var i: usize = 0;
    while (i < count) : (i += 1) {
        var exec_ptr: ?[*]const u8 = null;
        var exec_len: usize = 0;
        if ((a.executor_name orelse return 1)(a.ctx, i, &exec_ptr, &exec_len) == 0) {
            exec_len = 0;
        }
        const exec_name: []const u8 = if (exec_ptr) |p| p[0..exec_len] else "";
        const ptr = (a.executor_ptr orelse return 1)(a.ctx, i);
        const ok = exec_name.len != 0 and
            (a.insert_executor orelse return 1)(a.ctx, exec_name.ptr, exec_name.len, ptr) != 0;
        if (!ok) {
            var j: usize = 0;
            while (j < i) : (j += 1) {
                var prev_ptr: ?[*]const u8 = null;
                var prev_len: usize = 0;
                if ((a.executor_name orelse return 1)(a.ctx, j, &prev_ptr, &prev_len) != 0) {
                    const prev_name: []const u8 = if (prev_ptr) |p| p[0..prev_len] else "";
                    (a.erase_executor orelse return 1)(a.ctx, prev_name.ptr, prev_name.len);
                }
            }
            (a.erase_context orelse return 1)(a.ctx, name.ptr, name.len);
            return 4;
        }
    }
    return 0;
}

pub const BbNextFn = ?*const fn (?*anyopaque, ?*const anyopaque) callconv(.c) ?*const anyopaque;
pub const BbLenFn = ?*const fn (?*anyopaque, ?*const anyopaque) callconv(.c) usize;
pub const BbTrimFn = ?*const fn (?*anyopaque, ?*const anyopaque, usize) callconv(.c) void;
pub const BbPopHeadFn = ?*const fn (?*anyopaque, ?*const anyopaque) callconv(.c) ?*const anyopaque;
pub const BbAppendSegmentFn = ?*const fn (?*anyopaque, ?*const anyopaque, ?*const anyopaque) callconv(.c) c_int;
pub const BbDestroyNodeFn = ?*const fn (?*anyopaque, ?*const anyopaque) callconv(.c) void;

pub export fn srsran_support_zig_bb_trim_head(
    ctx: ?*anyopaque,
    head_in: ?*const anyopaque,
    nof_bytes: usize,
    len_fn: BbLenFn,
    trim_fn: BbTrimFn,
    pop_head_fn: BbPopHeadFn,
) callconv(.c) void {
    const get_len = len_fn orelse return;
    const trim = trim_fn orelse return;
    const pop_head = pop_head_fn orelse return;
    var head = head_in;
    var trimmed: usize = 0;
    while (trimmed != nof_bytes) {
        const h = head orelse return;
        const seg_len = get_len(ctx, h);
        if (seg_len == 0) {
            head = pop_head(ctx, h);
            continue;
        }
        const to_trim = @min(nof_bytes - trimmed, seg_len);
        trim(ctx, h, to_trim);
        trimmed += to_trim;
        if (to_trim == seg_len) {
            head = pop_head(ctx, h);
        }
    }
}

pub export fn srsran_support_zig_bb_linearize(
    ctx: ?*anyopaque,
    head_in: ?*const anyopaque,
    next_fn: BbNextFn,
    append_fn: BbAppendSegmentFn,
    destroy_fn: BbDestroyNodeFn,
) callconv(.c) c_int {
    const head = head_in orelse return 0;
    const next = next_fn orelse return -1;
    const append = append_fn orelse return -1;
    const destroy = destroy_fn orelse return -1;
    var seg = next(ctx, head);
    while (seg) |node| {
        const after = next(ctx, node);
        if (append(ctx, head, node) == 0) return -1;
        destroy(ctx, node);
        seg = after;
    }
    return 0;
}

pub export fn srsran_support_zig_chain_layout(
    mem: ?*anyopaque,
    alignment: usize,
    slice_size: usize,
    mem_block_size: usize,
    slices_ptr: ?*?*anyopaque,
    max_slices: ?*usize,
) callconv(.c) void {
    const out_ptr = slices_ptr orelse return;
    const out_max = max_slices orelse return;
    out_max.* = if (slice_size == 0) 0 else mem_block_size / slice_size;
    if (mem) |ptr| {
        var addr = @intFromPtr(ptr);
        if (alignment > 1) {
            const rem = addr % alignment;
            if (rem != 0) addr +%= alignment - rem;
        }
        out_ptr.* = @ptrFromInt(addr);
    } else {
        out_ptr.* = null;
    }
}

pub const CliApi = extern struct {
    ctx: ?*anyopaque,
    option_count: ?*const fn (?*anyopaque, ?*const anyopaque) callconv(.c) usize,
    option_info: ?*const fn (
        ?*anyopaque,
        ?*const anyopaque,
        usize,
        *?[*]const u8,
        *usize,
        *c_int,
        *c_uint,
        *c_uint,
        *usize,
        *?[*]const u8,
        *usize,
    ) callconv(.c) c_int,
    option_result: ?*const fn (?*anyopaque, ?*const anyopaque, usize, usize, *?[*]const u8, *usize) callconv(.c) c_int,
    subcommand_count: ?*const fn (?*anyopaque, ?*const anyopaque) callconv(.c) usize,
    subcommand_info: ?*const fn (
        ?*anyopaque,
        ?*const anyopaque,
        usize,
        *?*const anyopaque,
        *?[*]const u8,
        *usize,
        *c_int,
        *c_uint,
    ) callconv(.c) c_int,
};

pub const YamlBuilderApi = extern struct {
    ctx: ?*anyopaque,
    create_map: ?*const fn (?*anyopaque) callconv(.c) ?*const anyopaque,
    set_scalar_string: ?*const fn (?*anyopaque, ?*const anyopaque, ?[*]const u8, usize, ?[*]const u8, usize) callconv(.c) c_int,
    append_loaded_result: ?*const fn (?*anyopaque, ?*const anyopaque, ?[*]const u8, usize, ?[*]const u8, usize) callconv(.c) c_int,
    set_default_loaded: ?*const fn (?*anyopaque, ?*const anyopaque, ?[*]const u8, usize, ?[*]const u8, usize) callconv(.c) c_int,
    set_bool: ?*const fn (?*anyopaque, ?*const anyopaque, ?[*]const u8, usize, c_int) callconv(.c) c_int,
    set_count: ?*const fn (?*anyopaque, ?*const anyopaque, ?[*]const u8, usize, usize) callconv(.c) c_int,
    attach_subcommand: ?*const fn (?*anyopaque, ?*const anyopaque, ?[*]const u8, usize, ?*const anyopaque) callconv(.c) c_int,
    emit_dump: ?*const fn (?*anyopaque, ?*const anyopaque) callconv(.c) void,
};

fn buildCliConfig(
    cli: *const CliApi,
    builder: *const YamlBuilderApi,
    app: ?*const anyopaque,
    default_also: bool,
) ?*const anyopaque {
    const create_map = builder.create_map orelse return null;
    const root = create_map(builder.ctx) orelse return null;

    if (cli.option_count) |option_count| {
        if (cli.option_info) |option_info| {
            if (cli.option_result) |option_result| {
                const count_opts = option_count(cli.ctx, app);
                for (0..count_opts) |opt_idx| {
                    var name_ptr: ?[*]const u8 = null;
                    var name_len: usize = 0;
                    var configurable: c_int = 0;
                    var type_size: c_uint = 0;
                    var opt_count: c_uint = 0;
                    var results_count: usize = 0;
                    var default_ptr: ?[*]const u8 = null;
                    var default_len: usize = 0;
                    if (option_info(
                        cli.ctx,
                        app,
                        opt_idx,
                        &name_ptr,
                        &name_len,
                        &configurable,
                        &type_size,
                        &opt_count,
                        &results_count,
                        &default_ptr,
                        &default_len,
                    ) == 0) continue;
                    if (name_len == 0 or configurable == 0) continue;
                    const name = if (name_ptr) |p| p[0..name_len] else "";

                    if (type_size != 0) {
                        if (opt_count == 1) {
                            var res_ptr: ?[*]const u8 = null;
                            var res_len: usize = 0;
                            if (option_result(cli.ctx, app, opt_idx, 0, &res_ptr, &res_len) == 0) return null;
                            const res = if (res_ptr) |p| p[0..res_len] else "";
                            if ((builder.set_scalar_string orelse return null)(builder.ctx, root, name.ptr, name.len, res.ptr, res.len) == 0) return null;
                        } else if (opt_count > 1) {
                            for (0..results_count) |res_idx| {
                                var res_ptr: ?[*]const u8 = null;
                                var res_len: usize = 0;
                                if (option_result(cli.ctx, app, opt_idx, res_idx, &res_ptr, &res_len) == 0) return null;
                                const res = if (res_ptr) |p| p[0..res_len] else "";
                                if ((builder.append_loaded_result orelse return null)(builder.ctx, root, name.ptr, name.len, res.ptr, res.len) == 0) return null;
                            }
                        } else if (default_also and default_len != 0) {
                            const def = if (default_ptr) |p| p[0..default_len] else "";
                            if ((builder.set_default_loaded orelse return null)(builder.ctx, root, name.ptr, name.len, def.ptr, def.len) == 0) return null;
                        }
                        continue;
                    }

                    if (opt_count == 1) {
                        if ((builder.set_bool orelse return null)(builder.ctx, root, name.ptr, name.len, 1) == 0) return null;
                    } else if (opt_count > 1) {
                        if ((builder.set_count orelse return null)(builder.ctx, root, name.ptr, name.len, opt_count) == 0) return null;
                    } else if (default_also) {
                        if ((builder.set_bool orelse return null)(builder.ctx, root, name.ptr, name.len, 0) == 0) return null;
                    }
                }
            }
        }
    }

    if (cli.subcommand_count) |subcommand_count| {
        if (cli.subcommand_info) |subcommand_info| {
            const count_subs = subcommand_count(cli.ctx, app);
            for (0..count_subs) |sub_idx| {
                var child_app: ?*const anyopaque = null;
                var sub_name_ptr: ?[*]const u8 = null;
                var sub_name_len: usize = 0;
                var disabled: c_int = 0;
                var sub_count: c_uint = 0;
                if (subcommand_info(
                    cli.ctx,
                    app,
                    sub_idx,
                    &child_app,
                    &sub_name_ptr,
                    &sub_name_len,
                    &disabled,
                    &sub_count,
                ) == 0) continue;
                if ((!default_also and sub_count == 0) or disabled != 0) continue;
                const child_root = buildCliConfig(cli, builder, child_app, default_also) orelse return null;
                const sub_name = if (sub_name_ptr) |p| p[0..sub_name_len] else "";
                if ((builder.attach_subcommand orelse return null)(builder.ctx, root, sub_name.ptr, sub_name.len, child_root) == 0) return null;
            }
        }
    }

    return root;
}

pub export fn srsran_support_zig_yaml_to_config(
    cli_api: ?*const CliApi,
    builder_api: ?*const YamlBuilderApi,
    app: ?*const anyopaque,
    default_also: c_int,
) callconv(.c) c_int {
    const cli = cli_api orelse return -1;
    const builder = builder_api orelse return -1;
    const root = buildCliConfig(cli, builder, app, default_also != 0) orelse return -1;
    (builder.emit_dump orelse return -1)(builder.ctx, root);
    return 0;
}
