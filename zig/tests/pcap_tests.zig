const std = @import("std");
const pcap = @import("pcap");

test "dissector name option size rounds up to 4 bytes" {
    try std.testing.expectEqual(@as(u16, 0), pcap.srsran_pcap_zig_dissector_name_size(0));
    try std.testing.expectEqual(@as(u16, 4), pcap.srsran_pcap_zig_dissector_name_size(1));
    try std.testing.expectEqual(@as(u16, 4), pcap.srsran_pcap_zig_dissector_name_size(4));
    try std.testing.expectEqual(@as(u16, 8), pcap.srsran_pcap_zig_dissector_name_size(5));
    try std.testing.expectEqual(@as(u16, 12), pcap.srsran_pcap_zig_dissector_name_size(9));
}

test "exported pdu metadata length includes tags and padding" {
    try std.testing.expectEqual(@as(u16, 0), pcap.srsran_pcap_zig_export_pdu_metadata_length(0));
    try std.testing.expectEqual(@as(u16, 12), pcap.srsran_pcap_zig_export_pdu_metadata_length(1));
    try std.testing.expectEqual(@as(u16, 12), pcap.srsran_pcap_zig_export_pdu_metadata_length(4));
    try std.testing.expectEqual(@as(u16, 16), pcap.srsran_pcap_zig_export_pdu_metadata_length(5));
}

test "global and packet headers match classic pcap little-endian layout" {
    var file_hdr: [24]u8 = undefined;
    pcap.srsran_pcap_zig_fill_file_header(&file_hdr, file_hdr.len, 147);
    try std.testing.expectEqualSlices(u8, &.{ 0xd4, 0xc3, 0xb2, 0xa1, 2, 0, 4, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0xff, 0xff, 0xff, 0xff, 0x93, 0, 0, 0 }, &file_hdr);

    var pkt_hdr: [16]u8 = undefined;
    pcap.srsran_pcap_zig_fill_packet_header(&pkt_hdr, pkt_hdr.len, 100, 200, 55, 12);
    try std.testing.expectEqualSlices(u8, &.{ 100, 0, 0, 0, 200, 0, 0, 0, 67, 0, 0, 0, 67, 0, 0, 0 }, &pkt_hdr);
}

test "exported pdu header and udp header bytes" {
    const Out = struct {
        buf: [64]u8 = undefined,
        len: usize = 0,
        fn write(raw: ?*anyopaque, data: [*]const u8, n: usize) callconv(.c) c_int {
            const self: *@This() = @ptrCast(@alignCast(raw.?));
            @memcpy(self.buf[self.len..][0..n], data[0..n]);
            self.len += n;
            return 1;
        }
    };
    var out = Out{};
    const name = "ngap";
    try std.testing.expectEqual(@as(c_int, 1), pcap.srsran_pcap_zig_write_exported_pdu_header(Out.write, &out, name.ptr, name.len));
    try std.testing.expectEqualSlices(u8, &.{ 0x00, 0x0c, 0x00, 0x04, 'n', 'g', 'a', 'p', 0, 0, 0, 0 }, out.buf[0..out.len]);

    var udp: [8]u8 = undefined;
    try std.testing.expectEqual(@as(c_int, 1), pcap.srsran_pcap_zig_build_udp_header(&udp, udp.len, 2152, 2152, 4, 8, 55));
    try std.testing.expectEqualSlices(u8, &.{ 0x08, 0x68, 0x08, 0x68, 0x00, 0x4b, 0, 0 }, &udp);
    var total: u32 = 0;
    try std.testing.expectEqual(@as(c_int, 1), pcap.srsran_pcap_zig_udp_length(4, 8, 55, &total));
    try std.testing.expectEqual(@as(u32, 75), total);
}
