// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

const std = @import("std");
const ofh = @import("ofh");

test "M10 OFH bit packing and unpacking helpers" {
    const samples = [_]i16{ 5, -1, 0x12 };
    var packed_buf: [8]u8 = @splat(0xAA);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_pack_bits(&packed_buf, packed_buf.len, &samples, 3, 8));
    // 5 -> 0x05, -1 -> 0xFF, 0x12 -> 0x12; untouched tail byte stays 0xAA.
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0x05, 0xFF, 0x12, 0xAA }, packed_buf[0..4]);

    // 5 bits from 0x0F -> high 5 bits 0b01111 = 0x78 in the first byte, tail cleared.
    var tail: [1]u8 = [_]u8{0xFF};
    const small = [_]i16{0x0F};
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_pack_bits(&tail, tail.len, &small, 1, 5));
    try std.testing.expectEqual(@as(u8, 0x78), tail[0]);

    // Width 9: -1 is all ones in 9 bits, followed by 0 gives 0xFF80.
    var packed9: [3]u8 = @splat(0);
    const samples9 = [_]i16{ -1, 0 };
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_pack_bits(&packed9, packed9.len, &samples9, 2, 9));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0xFF, 0x80, 0x00 }, &packed9);

    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_pack_bits(&packed_buf, packed_buf.len, &samples, 3, 0));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_pack_bits(null, packed_buf.len, &samples, 3, 8));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_pack_bits(&packed_buf, 1, &samples, 3, 8));

    try std.testing.expectEqual(@as(i32, 7), ofh.srsran_ofh_zig_unpack_bits(&tail, tail.len, 0, 4));
    try std.testing.expectEqual(@as(i32, 0x05), ofh.srsran_ofh_zig_unpack_bits(&packed_buf, packed_buf.len, 0, 8));
    try std.testing.expectEqual(@as(i32, 0xFF), ofh.srsran_ofh_zig_unpack_bits(&packed_buf, packed_buf.len, 8, 8));
    try std.testing.expectEqual(@as(i32, 0x12), ofh.srsran_ofh_zig_unpack_bits(&packed_buf, packed_buf.len, 16, 8));
    try std.testing.expectEqual(@as(i32, 0x1FF), ofh.srsran_ofh_zig_unpack_bits(&packed9, packed9.len, 0, 9));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_unpack_bits(&packed_buf, packed_buf.len, 61, 4));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_unpack_bits(null, 0, 0, 1));
}

test "M10 OFH BFP exponent and PRB size helpers" {
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_bfp_determine_exponent(0, 9));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_bfp_determine_exponent(255, 9));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_bfp_determine_exponent(256, 9));
    try std.testing.expectEqual(@as(i32, 7), ofh.srsran_ofh_zig_bfp_determine_exponent(32767, 9));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_bfp_determine_exponent(0x8000, 9));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_bfp_determine_exponent(32767, 16));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_bfp_determine_exponent(1, 0));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_bfp_determine_exponent(1, 17));

    try std.testing.expectEqual(@as(i32, 48), ofh.srsran_ofh_zig_prb_data_size(0, 16));
    try std.testing.expectEqual(@as(i32, 28), ofh.srsran_ofh_zig_prb_data_size(1, 9));
    try std.testing.expectEqual(@as(i32, 27), ofh.srsran_ofh_zig_prb_data_size(4, 9));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_prb_data_size(1, 17));
}

test "M10 OFH eCPRI header build and decode" {
    var hdr: [8]u8 = undefined;
    try std.testing.expectEqual(@as(i32, 8), ofh.srsran_ofh_zig_ecpri_build_header(&hdr, hdr.len, 2, 0x14, 0xbebe, 0xcafe));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0x10, 0x02, 0x00, 0x14, 0xbe, 0xbe, 0xca, 0xfe }, &hdr);
    var data_hdr: [8]u8 = undefined;
    try std.testing.expectEqual(@as(i32, 8), ofh.srsran_ofh_zig_ecpri_build_header(&data_hdr, data_hdr.len, 0, 0x14, 0xcafe, 0xdeba));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0x10, 0x00, 0x00, 0x14, 0xca, 0xfe, 0xde, 0xba }, &data_hdr);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_ecpri_build_header(&hdr, 7, 0, 0, 0, 0));

    var packet: [24]u8 = undefined;
    @memcpy(packet[0..8], &hdr);
    for (packet[8..], 0..) |*b, i| b.* = @intCast(i);
    var dec: ofh.EcpriDecoded = undefined;
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_ecpri_decode(&packet, packet.len, 1, &dec));
    try std.testing.expectEqual(@as(u32, 1), dec.revision);
    try std.testing.expectEqual(@as(u32, 1), dec.is_last_packet);
    try std.testing.expectEqual(@as(u32, 2), dec.msg_type);
    try std.testing.expectEqual(@as(u32, 0x14), dec.payload_size);
    try std.testing.expectEqual(@as(u32, 8), dec.payload_offset);
    try std.testing.expectEqual(@as(u32, 16), dec.payload_len);
    try std.testing.expectEqual(@as(u32, 0xbebe), dec.id);
    try std.testing.expectEqual(@as(u32, 0xcafe), dec.seq_id);

    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_ecpri_decode(&packet, packet.len, 0, &dec));
    try std.testing.expectEqual(@as(u32, 16), dec.payload_len);

    var short_pkt = [_]u8{ 0x10, 0x00 };
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_ecpri_decode(&short_pkt, short_pkt.len, 1, &dec));
    var bad_rev = packet;
    bad_rev[0] = 0x20;
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_ecpri_decode(&bad_rev, bad_rev.len, 1, &dec));
    var concat = packet;
    concat[0] = 0x11;
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_ecpri_decode(&concat, concat.len, 1, &dec));
    try std.testing.expectEqual(@as(i32, 4), ofh.srsran_ofh_zig_ecpri_decode(&packet, 12, 1, &dec));
    var bad_type = packet;
    bad_type[1] = 1;
    try std.testing.expectEqual(@as(i32, 5), ofh.srsran_ofh_zig_ecpri_decode(&bad_type, bad_type.len, 1, &dec));
    var zero_payload = packet;
    zero_payload[2] = 0;
    zero_payload[3] = 0;
    try std.testing.expectEqual(@as(i32, 6), ofh.srsran_ofh_zig_ecpri_decode(&zero_payload, zero_payload.len, 1, &dec));
}

test "M10 OFH Ethernet header build and decode" {
    const dst = [_]u8{ 0x00, 0x11, 0x22, 0x33, 0x44, 0x55 };
    const src = [_]u8{ 0x80, 0x61, 0x5f, 0x0d, 0xdf, 0xaa };
    var vlan_hdr: [18]u8 = undefined;
    try std.testing.expectEqual(@as(i32, 18), ofh.srsran_ofh_zig_build_eth_header(&vlan_hdr, vlan_hdr.len, &dst, &src, 1, 2, 0xaabb));
    try std.testing.expectEqualSlices(
        u8,
        &[_]u8{ 0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x80, 0x61, 0x5f, 0x0d, 0xdf, 0xaa, 0x81, 0x00, 0x00, 0x02, 0xaa, 0xbb },
        &vlan_hdr,
    );
    var plain_hdr: [14]u8 = undefined;
    try std.testing.expectEqual(@as(i32, 14), ofh.srsran_ofh_zig_build_eth_header(&plain_hdr, plain_hdr.len, &dst, &src, 0, 0, 0xaabb));
    try std.testing.expectEqualSlices(
        u8,
        &[_]u8{ 0x00, 0x11, 0x22, 0x33, 0x44, 0x55, 0x80, 0x61, 0x5f, 0x0d, 0xdf, 0xaa, 0xaa, 0xbb },
        &plain_hdr,
    );
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_build_eth_header(&plain_hdr, 13, &dst, &src, 0, 0, 0xaabb));

    var frame: [64]u8 = @splat(0);
    @memcpy(frame[0..14], &plain_hdr);
    frame[14] = 0x66;
    var decoded: ofh.EthHeader = undefined;
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_decode_eth_header(&frame, frame.len, &decoded));
    try std.testing.expectEqualSlices(u8, &dst, &decoded.dst_mac);
    try std.testing.expectEqualSlices(u8, &src, &decoded.src_mac);
    try std.testing.expectEqual(@as(u32, 0xaabb), decoded.eth_type);
    try std.testing.expectEqual(@as(u32, 14), decoded.payload_offset);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_decode_eth_header(&frame, 29, &decoded));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_decode_eth_header(null, 64, &decoded));
}

test "M10 OFH Control-Plane builders" {
    const type1 = ofh.CplaneType1Params{
        .direction = 1,
        .filter_index = 0,
        .sfn = 0,
        .subframe = 0,
        .slot_subframe = 0,
        .start_symbol = 0,
        .section_id = 0,
        .prb_start = 0,
        .nof_prb = 0,
        .re_mask = 0xfff,
        .nof_symbols = 14,
        .compr_hdr = 0,
    };
    var out: [32]u8 = @splat(0xAA);
    try std.testing.expectEqual(@as(i32, 16), ofh.srsran_ofh_zig_cplane_build_type1(&out, out.len, &type1));
    try std.testing.expectEqualSlices(
        u8,
        &[_]u8{ 0x90, 0x00, 0x00, 0x00, 0x01, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xff, 0xfe, 0x00, 0x00 },
        out[0..16],
    );

    const type1_inv = ofh.CplaneType1Params{
        .direction = 1,
        .filter_index = 0,
        .sfn = 2,
        .subframe = 3,
        .slot_subframe = 1,
        .start_symbol = 4,
        .section_id = 5,
        .prb_start = 6,
        .nof_prb = 7,
        .re_mask = 0xfff,
        .nof_symbols = 14,
        .compr_hdr = 0,
    };
    try std.testing.expectEqual(@as(i32, 16), ofh.srsran_ofh_zig_cplane_build_type1(&out, out.len, &type1_inv));
    try std.testing.expectEqualSlices(
        u8,
        &[_]u8{ 0x90, 0x02, 0x30, 0x44, 0x01, 0x01, 0x00, 0x00, 0x00, 0x50, 0x06, 0x07, 0xff, 0xfe, 0x00, 0x00 },
        out[0..16],
    );

    const type0 = ofh.CplaneType0Params{
        .direction = 1,
        .filter_index = 0,
        .sfn = 40,
        .subframe = 2,
        .slot_subframe = 1,
        .start_symbol = 10,
        .time_offset = 2208,
        .scs = 1,
        .section_id = 5,
        .prb_start = 6,
        .nof_prb = 7,
        .re_mask = 0xfff,
        .nof_symbols = 4,
    };
    try std.testing.expectEqual(@as(i32, 20), ofh.srsran_ofh_zig_cplane_build_type0(&out, out.len, &type0));
    try std.testing.expectEqualSlices(
        u8,
        &[_]u8{ 0x90, 0x28, 0x20, 0x4a, 0x01, 0x00, 0x08, 0xa0, 0x01, 0x00, 0x00, 0x00, 0x00, 0x50, 0x06, 0x07, 0xff, 0xf4, 0x00, 0x00 },
        out[0..20],
    );

    const type3 = ofh.CplaneType3Params{
        .direction = 0,
        .filter_index = 3,
        .sfn = 244,
        .subframe = 9,
        .slot_subframe = 1,
        .start_symbol = 0,
        .time_offset = 484,
        .scs = 1,
        .fft_size = 0x0c,
        .cp_length = 0,
        .compr_hdr = 0,
        .section_id = 1,
        .prb_start = 0,
        .nof_prb = 12,
        .re_mask = 0xfff,
        .nof_symbols = 12,
        .frequency_offset = -3276,
    };
    try std.testing.expectEqual(@as(i32, 24), ofh.srsran_ofh_zig_cplane_build_type3(&out, out.len, &type3));
    try std.testing.expectEqualSlices(
        u8,
        &[_]u8{ 0x13, 0xf4, 0x90, 0x40, 0x01, 0x03, 0x01, 0xe4, 0xc1, 0x00, 0x00, 0x00, 0x00, 0x10, 0x00, 0x0c, 0xff, 0xfc, 0x00, 0x00, 0xff, 0xf3, 0x34, 0x00 },
        out[0..24],
    );
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_cplane_build_type1(&out, 15, &type1));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_cplane_build_type0(&out, 19, &type0));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_cplane_build_type3(&out, 23, &type3));
}

test "M10 OFH User-Plane header builder and decoders" {
    var hdr_params = ofh.UplaneHeaderParams{
        .direction = 1,
        .sfn = 0,
        .subframe = 1,
        .slot_subframe = 0,
        .symbol_id = 9,
        .start_prb = 0,
        .nof_prb = 3,
        .compr_hdr_len = 0,
        .compr_hdr = .{ 0, 0 },
        .has_ud_comp_len = 0,
        .ud_comp_len = 0,
    };
    var out: [16]u8 = @splat(0);
    try std.testing.expectEqual(@as(i32, 8), ofh.srsran_ofh_zig_uplane_build_header(&out, out.len, &hdr_params));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0x90, 0x00, 0x10, 0x09, 0x00, 0x00, 0x00, 0x03 }, out[0..8]);

    hdr_params.compr_hdr_len = 2;
    hdr_params.compr_hdr = .{ 0x91, 0x00 };
    try std.testing.expectEqual(@as(i32, 10), ofh.srsran_ofh_zig_uplane_build_header(&out, out.len, &hdr_params));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0x90, 0x00, 0x10, 0x09, 0x00, 0x00, 0x00, 0x03, 0x91, 0x00 }, out[0..10]);

    hdr_params.has_ud_comp_len = 1;
    hdr_params.ud_comp_len = 28;
    try std.testing.expectEqual(@as(i32, 12), ofh.srsran_ofh_zig_uplane_build_header(&out, out.len, &hdr_params));
    try std.testing.expectEqualSlices(u8, &[_]u8{ 0x90, 0x00, 0x10, 0x09, 0x00, 0x00, 0x00, 0x03, 0x91, 0x00, 0x00, 0x1c }, out[0..12]);
    hdr_params.compr_hdr_len = 3;
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_build_header(&out, out.len, &hdr_params));

    const msg = [_]u8{ 0x10, 0x02, 0x40, 0x42, 0x00, 0x70, 0x24, 0x03 };
    var dec: ofh.UplaneDecodedHeader = undefined;
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_decode_header(&msg, msg.len, 2, 14, &dec));
    try std.testing.expectEqual(@as(u32, 0), dec.direction);
    try std.testing.expectEqual(@as(u32, 1), dec.version);
    try std.testing.expectEqual(@as(u32, 0), dec.filter_index);
    try std.testing.expectEqual(@as(u32, 2), dec.symbol_id);
    try std.testing.expectEqual(@as(u32, 2), dec.sfn);
    try std.testing.expectEqual(@as(u32, 4), dec.subframe);
    try std.testing.expectEqual(@as(u32, 1), dec.slot_id);

    var bad = msg;
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_decode_header(&msg, 3, 2, 14, &dec));
    bad[0] = 0x90;
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_uplane_decode_header(&bad, bad.len, 2, 14, &dec));
    bad = msg;
    bad[0] = 0x00;
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_uplane_decode_header(&bad, bad.len, 2, 14, &dec));
    bad = msg;
    bad[0] = 0x1c;
    try std.testing.expectEqual(@as(i32, 4), ofh.srsran_ofh_zig_uplane_decode_header(&bad, bad.len, 2, 14, &dec));
    bad = msg;
    bad[2] = 0xa0;
    try std.testing.expectEqual(@as(i32, 5), ofh.srsran_ofh_zig_uplane_decode_header(&bad, bad.len, 2, 14, &dec));
    bad = msg;
    bad[2] = 0x43;
    try std.testing.expectEqual(@as(i32, 6), ofh.srsran_ofh_zig_uplane_decode_header(&bad, bad.len, 2, 14, &dec));
    bad = msg;
    bad[3] = 0x4e;
    try std.testing.expectEqual(@as(i32, 7), ofh.srsran_ofh_zig_uplane_decode_header(&bad, bad.len, 2, 14, &dec));

    var sec: ofh.UplaneSectionHeader = undefined;
    const sec_msg = [_]u8{ 0x00, 0x70, 0x24, 0x03 };
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_decode_section_header(&sec_msg, sec_msg.len, 273, &sec));
    try std.testing.expectEqual(@as(u32, 7), sec.section_id);
    try std.testing.expectEqual(@as(u32, 36), sec.start_prb);
    try std.testing.expectEqual(@as(u32, 3), sec.nof_prbs);
    try std.testing.expectEqual(@as(u32, 1), sec.is_every_rb_used);
    try std.testing.expectEqual(@as(u32, 1), sec.use_current_symbol_number);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_decode_section_header(&sec_msg, 3, 273, &sec));
    const zero_prb_msg = [_]u8{ 0x00, 0x70, 0x24, 0x00 };
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_decode_section_header(&zero_prb_msg, 4, 273, &sec));
    try std.testing.expectEqual(@as(u32, 0), sec.start_prb);
    try std.testing.expectEqual(@as(u32, 273), sec.nof_prbs);

    var filter: u32 = 0;
    const peek_msg = [_]u8{ 0x90, 0x02, 0x40, 0x42 };
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_peek_filter_index(&peek_msg, peek_msg.len, &filter));
    try std.testing.expectEqual(@as(u32, 0), filter);
    const peek_msg_res = [_]u8{0x9c};
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_peek_filter_index(&peek_msg_res, 1, &filter));
    try std.testing.expectEqual(@as(u32, 8), filter);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_peek_filter_index(&peek_msg, 0, &filter));

    var sfn: u32 = 0;
    var subframe: u32 = 0;
    var slot_id: u32 = 0;
    var symbol_id: u32 = 0;
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_peek_slot_symbol(&peek_msg, 4, 14, 2, &sfn, &subframe, &slot_id, &symbol_id));
    try std.testing.expectEqual(@as(u32, 2), sfn);
    try std.testing.expectEqual(@as(u32, 4), subframe);
    try std.testing.expectEqual(@as(u32, 1), slot_id);
    try std.testing.expectEqual(@as(u32, 2), symbol_id);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_peek_slot_symbol(&peek_msg, 3, 14, 2, &sfn, &subframe, &slot_id, &symbol_id));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_peek_slot_symbol(&peek_msg, 4, 1, 2, &sfn, &subframe, &slot_id, &symbol_id));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_peek_slot_symbol(&peek_msg, 4, 14, 1, &sfn, &subframe, &slot_id, &symbol_id));
}

test "M10 OFH fragment size and sequence id helpers" {
    var next: u32 = 0;
    var start: u32 = 0;
    var nof: u32 = 0;
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_fragment_next(0, 273, 48, 9600, &next, &start, &nof));
    try std.testing.expectEqual(@as(u32, 0), start);
    try std.testing.expectEqual(@as(u32, 200), nof);
    try std.testing.expectEqual(@as(u32, 200), next);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_fragment_next(0, 273, 48, 9600, &next, &start, &nof));
    try std.testing.expectEqual(@as(u32, 200), start);
    try std.testing.expectEqual(@as(u32, 73), nof);
    try std.testing.expectEqual(@as(u32, 273), next);

    next = 33;
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_fragment_next(33, 3, 48, 24, &next, &start, &nof));
    try std.testing.expectEqual(@as(u32, 33), start);
    try std.testing.expectEqual(@as(u32, 0), nof);
    try std.testing.expectEqual(@as(u32, 33), next);
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_uplane_fragment_next(0, 1, 0, 100, &next, &start, &nof));

    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_nof_segments(9600, 273, 1, 9, 0));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_uplane_nof_segments(9000, 273, 0, 16, 36));
    try std.testing.expectEqual(@as(i32, 10), ofh.srsran_ofh_zig_uplane_nof_segments(1500, 273, 0, 16, 36));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_uplane_nof_segments(1500, 273, 1, 17, 36));

    var counters: [32]u8 = @splat(0);
    var initialized: [32]u8 = @splat(0);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_sequence_id_update(&counters, 32, &initialized, 32, 0, 1));
    try std.testing.expectEqual(@as(i32, -2), ofh.srsran_ofh_zig_sequence_id_update(&counters, 32, &initialized, 32, 0, 0));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_sequence_id_update(&counters, 32, &initialized, 32, 1, 255));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_sequence_id_update(&counters, 32, &initialized, 32, 1, 255));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_sequence_id_update(&counters, 32, &initialized, 32, 2, 254));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_sequence_id_update(&counters, 32, &initialized, 32, 2, 0));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_sequence_id_update(&counters, 32, &initialized, 32, 3, 1));
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_sequence_id_update(&counters, 32, &initialized, 32, 3, 5));
    try std.testing.expectEqual(@as(i32, -32768), ofh.srsran_ofh_zig_sequence_id_update(&counters, 32, &initialized, 32, 32, 1));
}

test "M10 OFH reception window, timing and RU validation helpers" {
    const wrap: u32 = 256 * 10 * 2 * 14;
    try std.testing.expectEqual(@as(i32, 4), ofh.srsran_ofh_zig_rx_window_distance(100, 96, wrap));
    try std.testing.expectEqual(@as(i32, -4), ofh.srsran_ofh_zig_rx_window_distance(96, 100, wrap));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_rx_window_distance(0, wrap - 1, wrap));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_rx_window_classify(100, 96, wrap, 2, 9));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_rx_window_classify(100, 99, wrap, 3, 9));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_rx_window_classify(100, 72, wrap, 2, 9));

    try std.testing.expectEqual(@as(i32, 7), ofh.srsran_ofh_zig_symbols_before_ota(14, 2, 100, 3, 5, 2));
    try std.testing.expectEqual(@as(i32, 6), ofh.srsran_ofh_zig_symbols_before_ota(14, 2, 10, 3, 5, 2));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_symbols_before_ota(0, 2, 10, 3, 5, 2));

    const types = [_]u32{ 0, 1, 1 };
    const widths = [_]u32{ 16, 9, 12 };
    const eaxcs = [_]u32{ 0, 4, 31 };
    var bad: u32 = 0;
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_ru_ofh_validate_sector(&types, &widths, 3, &eaxcs, 3, &bad));
    const bad_types = [_]u32{ 0, 2 };
    const bad_widths = [_]u32{ 16, 16 };
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_ru_ofh_validate_sector(&bad_types, &bad_widths, 2, &eaxcs, 1, &bad));
    try std.testing.expectEqual(@as(u32, 2), bad);
    const bad_bfp_types = [_]u32{1};
    const bad_bfp_widths = [_]u32{10};
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_ru_ofh_validate_sector(&bad_bfp_types, &bad_bfp_widths, 1, &eaxcs, 1, &bad));
    try std.testing.expectEqual(@as(u32, 10), bad);
    const bad_eaxcs = [_]u32{ 1, 32 };
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_ru_ofh_validate_sector(&types, &widths, 1, &bad_eaxcs, 2, &bad));
    try std.testing.expectEqual(@as(u32, 32), bad);
}

test "M12 P9a OFH BFP per-PRB compress and decompress" {
    var input_zero: [24]i16 = @splat(0);
    var out_buf: [28]u8 = @splat(0xAA);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_bfp_compress_prb(null, out_buf.len, &input_zero, input_zero.len, 8));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_bfp_compress_prb(&out_buf, 10, &input_zero, input_zero.len, 8));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_bfp_compress_prb(&out_buf, 25, &input_zero, input_zero.len, 0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_bfp_compress_prb(&out_buf, 25, &input_zero, input_zero.len, 8));
    try std.testing.expectEqual(@as(u8, 0), out_buf[0]);
    for (out_buf[1..25]) |b| try std.testing.expectEqual(@as(u8, 0), b);
    try std.testing.expectEqual(@as(u8, 0xAA), out_buf[25]);

    var input_one = input_zero;
    input_one[0] = 32767;
    var out_one: [25]u8 = @splat(0);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_bfp_compress_prb(&out_one, out_one.len, &input_one, input_one.len, 8));
    try std.testing.expectEqual(@as(u8, 8), out_one[0]);
    try std.testing.expectEqual(@as(u8, 127), out_one[1]);
    for (out_one[2..25]) |b| try std.testing.expectEqual(@as(u8, 0), b);

    var dec_zero: [24]u16 = @splat(0xAAAA);
    const comp_zero: [25]u8 = @splat(0);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_bfp_decompress_prb(null, dec_zero.len, &comp_zero, comp_zero.len, 8));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_bfp_decompress_prb(&dec_zero, dec_zero.len, &comp_zero, comp_zero.len, 8));
    for (dec_zero) |v| try std.testing.expectEqual(@as(u16, 0), v);

    var dec_one: [24]u16 = @splat(0);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_bfp_decompress_prb(&dec_one, dec_one.len, &out_one, out_one.len, 8));
    try std.testing.expect(dec_one[0] != 0);
    for (dec_one[2..24]) |v| try std.testing.expectEqual(@as(u16, 0), v);
}

test "M12 P9b OFH no-compression per-PRB compress and decompress" {
    var input: [24]u16 = @splat(0);
    input[0] = 0x3f80; // +1.0 bf16 real for sample 0
    input[1] = 0x0000;
    var out_buf: [64]u8 = @splat(0xAA);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_none_compress(null, out_buf.len, &input, input.len, 1, 8, 1.0));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_none_compress(&out_buf, 23, &input, input.len, 1, 8, 1.0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_none_compress(&out_buf, 24, &input, input.len, 1, 8, 1.0));
    try std.testing.expectEqual(@as(u8, 0x7f), out_buf[0]);
    for (out_buf[1..24]) |b| try std.testing.expectEqual(@as(u8, 0), b);

    var dec: [24]u16 = @splat(0xAAAA);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_none_decompress(null, dec.len, &out_buf, 24, 1, 8));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_none_decompress(&dec, dec.len, &out_buf, 24, 1, 8));
    try std.testing.expectEqual(@as(u16, 0x3f80), dec[0]);
    try std.testing.expectEqual(@as(u16, 0), dec[1]);
    for (dec[2..24]) |v| try std.testing.expectEqual(@as(u16, 0), v);
}

test "M12 P9c OFH compression factory and selector decision helpers" {
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_impl_type_class("auto", 4));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_impl_type_class("avx512", 6));
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_impl_type_class("avx2", 4));
    try std.testing.expectEqual(@as(i32, 4), ofh.srsran_ofh_zig_impl_type_class("neon", 4));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_impl_type_class("generic", 7));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_impl_type_class(null, 0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_compression_impl_select(1, 1, 1, 1, 0));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_compression_impl_select(0, 1, 1, 0, 0));
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_compression_impl_select(1, 4, 0, 0, 1));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_compression_impl_select(0, 0, 1, 1, 1));
    try std.testing.expectEqual(@as(i32, 4), ofh.srsran_ofh_zig_compression_impl_select(2, 1, 1, 1, 1));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_compression_impl_select(7, 0, 0, 0, 0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_type_index_valid(6, 7));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_type_index_valid(7, 7));
}

test "M12 P10a OFH dynamic compression header helpers" {
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_cplane_dynamic_compr_header(1, 9, 1));
    try std.testing.expectEqual(@as(i32, 0x91), ofh.srsran_ofh_zig_cplane_dynamic_compr_header(0, 9, 1));
    try std.testing.expectEqual(@as(i32, 0x00), ofh.srsran_ofh_zig_cplane_dynamic_compr_header(0, 16, 0));
    try std.testing.expectEqual(@as(i32, 0x91), ofh.srsran_ofh_zig_uplane_dynamic_compr_header(9, 1));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_dynamic_compr_header(16, 0));
    try std.testing.expectEqual(@as(i32, 8), ofh.srsran_ofh_zig_uplane_compr_header_size(1, 1));
    try std.testing.expectEqual(@as(i32, 10), ofh.srsran_ofh_zig_uplane_compr_header_size(0, 1));
    try std.testing.expectEqual(@as(i32, 10), ofh.srsran_ofh_zig_uplane_compr_header_size(1, 5));
    try std.testing.expectEqual(@as(i32, 12), ofh.srsran_ofh_zig_uplane_compr_header_size(0, 6));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_uplane_compr_header_size(0, 7));
    var decoded: ofh.OfhCompressionHeaderDecoded = undefined;
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_decode_dynamic_compr_header(0x91, &decoded));
    try std.testing.expectEqual(@as(u32, 9), decoded.data_width);
    try std.testing.expectEqual(@as(u32, 1), decoded.compr_type);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_decode_dynamic_compr_header(0x00, &decoded));
    try std.testing.expectEqual(@as(u32, 16), decoded.data_width);
    try std.testing.expectEqual(@as(u32, 0), decoded.compr_type);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_decode_dynamic_compr_header(0x07, &decoded));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_decode_dynamic_compr_header(0x00, null));
}

test "M12 P10b OFH uplane compression length and PRB IQ size helpers" {
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_compr_length_present(0));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_compr_length_present(4));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_compr_length_present(5));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_compr_length_present(7));
    try std.testing.expectEqual(@as(i32, 48), ofh.srsran_ofh_zig_uplane_prb_iq_data_size(16, 0));
    try std.testing.expectEqual(@as(i32, 27), ofh.srsran_ofh_zig_uplane_prb_iq_data_size(9, 0));
    try std.testing.expectEqual(@as(i32, 28), ofh.srsran_ofh_zig_uplane_prb_iq_data_size(9, 1));
    try std.testing.expectEqual(@as(i32, 31), ofh.srsran_ofh_zig_uplane_prb_iq_data_size(10, 5));
    try std.testing.expectEqual(@as(i32, 31), ofh.srsran_ofh_zig_uplane_prb_iq_data_size(10, 6));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_uplane_prb_iq_data_size(17, 0));
}

test "M12 P10c OFH uplane builder udCompLen and PRB payload sizing helpers" {
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_ud_comp_len_present(0, 5));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_ud_comp_len_present(0, 6));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_ud_comp_len_present(1, 5));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_ud_comp_len_present(1, 6));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_ud_comp_len_present(1, 0));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_ud_comp_len_present(1, 1));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_ud_comp_len_present(1, 4));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_ud_comp_len_present(1, 7));
    try std.testing.expectEqual(@as(i32, 48), ofh.srsran_ofh_zig_uplane_ud_comp_len(16));
    try std.testing.expectEqual(@as(i32, 27), ofh.srsran_ofh_zig_uplane_ud_comp_len(9));
    try std.testing.expectEqual(@as(i32, 30), ofh.srsran_ofh_zig_uplane_ud_comp_len(10));
    try std.testing.expectEqual(@as(i32, 24), ofh.srsran_ofh_zig_uplane_ud_comp_len(8));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_uplane_ud_comp_len(17));
    try std.testing.expectEqual(@as(i32, 28), ofh.srsran_ofh_zig_uplane_prb_iq_data_size(9, 5));
    try std.testing.expectEqual(@as(i32, 27), ofh.srsran_ofh_zig_uplane_prb_iq_data_size(9, 0));
}

test "M12 P11 OFH receiver U-plane and PRACH writer clipping helpers" {
    var rg_nof: u32 = 0;
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_rg_section_clip(51, 50, 51, &rg_nof));
    try std.testing.expectEqual(@as(u32, 0), rg_nof);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_rg_section_clip(0, 51, 51, &rg_nof));
    try std.testing.expectEqual(@as(u32, 51), rg_nof);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_rg_section_clip(0, 273, 51, &rg_nof));
    try std.testing.expectEqual(@as(u32, 51), rg_nof);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_rg_section_clip(40, 60, 51, &rg_nof));
    try std.testing.expectEqual(@as(u32, 11), rg_nof);
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_uplane_rg_section_clip(0, 1, 51, null));

    var start_re: u32 = 0;
    var iq_start_re: u32 = 0;
    var iq_size_re: u32 = 0;
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_prach_section_window(24, 0, 0, 2, &start_re, &iq_start_re, &iq_size_re));
    try std.testing.expectEqual(@as(u32, 0), start_re);
    try std.testing.expectEqual(@as(u32, 0), iq_start_re);
    try std.testing.expectEqual(@as(u32, 24), iq_size_re);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_prach_section_window(24, 0, 2, 1, &start_re, &iq_start_re, &iq_size_re));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_prach_section_window(10, 14, 1, 1, &start_re, &iq_start_re, &iq_size_re));
    try std.testing.expectEqual(@as(u32, 0), start_re);
    try std.testing.expectEqual(@as(u32, 2), iq_start_re);
    try std.testing.expectEqual(@as(u32, 10), iq_size_re);
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_prach_section_window(10, 15, 2, 1, &start_re, &iq_start_re, &iq_size_re));
    try std.testing.expectEqual(@as(u32, 9), start_re);
    try std.testing.expectEqual(@as(u32, 0), iq_start_re);
    try std.testing.expectEqual(@as(u32, 1), iq_size_re);
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_prach_section_window(24, 0, 0, 2, &start_re, null, &iq_size_re));
}

test "M12 P12 OFH receiver packet filtering and PRB/symbol validation helpers" {
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_filter_class(0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_filter_class(1));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_filter_class(7));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_uplane_filter_class(8));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_uplane_filter_class(9));

    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_cplane_symbol_valid(2, 1, 3));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_cplane_symbol_valid(3, 1, 3));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_cplane_symbol_valid(4, 1, 3));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_cplane_symbol_valid(0, 1, 3));

    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_prach_start_symbol_valid(0, 2, 2, 1, 1));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_prach_start_symbol_valid(3, 2, 2, 1, 1));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_prach_start_symbol_valid(4, 2, 2, 1, 1));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_prach_start_symbol_valid(2, 2, 2, 0, 1));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_prach_start_symbol_valid(0, 2, 2, 0, 1));

    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_section_prb_status(0, 275, 1, 1, 0, 275));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_section_prb_status(5, 5, 1, 1, 5, 10));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_section_prb_status(275, 0, 1, 1, 0, 275));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_uplane_section_prb_status(0, 276, 1, 1, 0, 275));
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_uplane_section_prb_status(0, 1, 0, 1, 0, 275));
    try std.testing.expectEqual(@as(i32, 4), ofh.srsran_ofh_zig_uplane_section_prb_status(0, 1, 1, 0, 0, 275));
    try std.testing.expectEqual(@as(i32, 5), ofh.srsran_ofh_zig_uplane_section_prb_status(10, 5, 1, 1, 0, 10));
    try std.testing.expectEqual(@as(i32, 5), ofh.srsran_ofh_zig_uplane_section_prb_status(0, 5, 1, 1, 5, 10));
}

test "M12 P13 OFH cplane scheduling PRACH and eCPRI control helpers" {
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_cplane_prach_scs_convert(0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_cplane_prach_scs_convert(1));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_cplane_prach_scs_convert(2));
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_cplane_prach_scs_convert(3));
    try std.testing.expectEqual(@as(i32, 12), ofh.srsran_ofh_zig_cplane_prach_scs_convert(4));
    try std.testing.expectEqual(@as(i32, 14), ofh.srsran_ofh_zig_cplane_prach_scs_convert(5));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_cplane_prach_scs_convert(6));

    try std.testing.expectEqual(@as(i32, -14688), ofh.srsran_ofh_zig_cplane_prach_frequency_offset(0, 1250, 30, 51));
    try std.testing.expectEqual(@as(i32, -14640), ofh.srsran_ofh_zig_cplane_prach_frequency_offset(24, 1250, 30, 51));
    try std.testing.expectEqual(@as(i32, -612), ofh.srsran_ofh_zig_cplane_prach_frequency_offset(0, 15000, 15, 51));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_cplane_prach_frequency_offset(0, 0, 30, 51));

    try std.testing.expectEqual(@as(i32, 128), ofh.srsran_ofh_zig_ecpri_control_seq_id(0));
    try std.testing.expectEqual(@as(i32, 384), ofh.srsran_ofh_zig_ecpri_control_seq_id(1));
    try std.testing.expectEqual(@as(i32, 13440), ofh.srsran_ofh_zig_ecpri_control_seq_id(0x1234));
    try std.testing.expectEqual(@as(i32, 65408), ofh.srsran_ofh_zig_ecpri_control_seq_id(0xffff));
}

test "M12 P14 OFH transmitter uplink-request and downlink data-flow helpers" {
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_prach_cplane_filter_index(3, 0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_prach_cplane_filter_index(0, 0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_prach_cplane_filter_index(2, 0));
    try std.testing.expectEqual(@as(i32, 6), ofh.srsran_ofh_zig_prach_cplane_filter_index(9, 0));
    try std.testing.expectEqual(@as(i32, 7), ofh.srsran_ofh_zig_prach_cplane_filter_index(9, 1));
    try std.testing.expectEqual(@as(i32, 6), ofh.srsran_ofh_zig_prach_cplane_filter_index(10, 0));
    try std.testing.expectEqual(@as(i32, 7), ofh.srsran_ofh_zig_prach_cplane_filter_index(10, 1));
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_prach_cplane_filter_index(4, 1));
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_prach_cplane_filter_index(8, 1));

    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_prach_start_symbol_offset(1.0, 2.0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_prach_start_symbol_offset(2.0, 2.0));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_prach_start_symbol_offset(5.0, 2.0));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_prach_start_symbol_offset(1.0, 0.0));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_prach_start_symbol_offset(-1.0, 2.0));

    try std.testing.expectEqual(@as(i32, 128), ofh.srsran_ofh_zig_ecpri_data_seq_id(0));
    try std.testing.expectEqual(@as(i32, 384), ofh.srsran_ofh_zig_ecpri_data_seq_id(1));
    try std.testing.expectEqual(@as(i32, 13440), ofh.srsran_ofh_zig_ecpri_data_seq_id(0x1234));
    try std.testing.expectEqual(@as(i32, 65408), ofh.srsran_ofh_zig_ecpri_data_seq_id(0xffff));

    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_dl_bandwidth_mismatch(273, 3276));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_dl_bandwidth_mismatch(273, 3275));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_uplane_dl_bandwidth_mismatch(51, 612));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_uplane_dl_bandwidth_mismatch(51, 600));
}

test "M12 P15 OFH receiver Ethernet and eCPRI filtering helpers" {
    const src = [_]u8{ 0x00, 0x01, 0x02, 0x03, 0x04, 0x05 };
    const src_bad = [_]u8{ 0x00, 0x01, 0x02, 0x03, 0x04, 0x06 };
    const dst = [_]u8{ 0x10, 0x11, 0x12, 0x13, 0x14, 0x15 };
    const dst_bad = [_]u8{ 0x10, 0x11, 0x12, 0x13, 0x14, 0x16 };
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_eth_frame_filter_status(&src, &src, &dst, &dst, 0xaefe, 0xaefe));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_eth_frame_filter_status(&src_bad, &src, &dst, &dst, 0xaefe, 0xaefe));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_eth_frame_filter_status(&src, &src, &dst_bad, &dst, 0xaefe, 0xaefe));
    try std.testing.expectEqual(@as(i32, 3), ofh.srsran_ofh_zig_eth_frame_filter_status(&src, &src, &dst, &dst, 0x1000, 0xaefe));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_eth_frame_filter_status(null, &src, &dst, &dst, 0xaefe, 0xaefe));

    const ul = [_]u32{ 4, 5 };
    const prach = [_]u32{ 0, 1 };
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_ecpri_rx_filter_status(0, 4, &ul, 2, &prach, 2));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_ecpri_rx_filter_status(0, 1, &ul, 2, &prach, 2));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_ecpri_rx_filter_status(0, 6, &ul, 2, &prach, 2));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_ecpri_rx_filter_status(2, 4, &ul, 2, &prach, 2));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_ecpri_rx_filter_status(0, 4, null, 2, &prach, 2));
}

test "M12 P16 OFH realtime timing worker helpers" {
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_timing_symbol_index(0, 1000.0));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_timing_symbol_index(999, 1000.0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_timing_symbol_index(1000, 1000.0));
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_timing_symbol_index(1500, 1000.0));
    try std.testing.expectEqual(@as(i32, 5), ofh.srsran_ofh_zig_timing_symbol_index(5000, 1000.0));
    try std.testing.expectEqual(@as(i32, 2000), ofh.srsran_ofh_zig_timing_symbol_index(1000, 0.5));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_timing_symbol_index(1, 0.0));

    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_timing_circular_distance(5, 3, 10));
    try std.testing.expectEqual(@as(i32, 8), ofh.srsran_ofh_zig_timing_circular_distance(3, 5, 10));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_timing_circular_distance(5, 5, 10));
    try std.testing.expectEqual(@as(i32, 5), ofh.srsran_ofh_zig_timing_circular_distance(0, 5, 10));

    var sfn: u32 = 0;
    var subframe: u32 = 0;
    var slot: u32 = 0;
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_timing_slot_components(0, 0, 500, 20, &sfn, &subframe, &slot));
    try std.testing.expectEqual(@as(u32, 0), sfn);
    try std.testing.expectEqual(@as(u32, 0), subframe);
    try std.testing.expectEqual(@as(u32, 0), slot);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_timing_slot_components(0, 1500, 500, 20, &sfn, &subframe, &slot));
    try std.testing.expectEqual(@as(u32, 0), sfn);
    try std.testing.expectEqual(@as(u32, 1), subframe);
    try std.testing.expectEqual(@as(u32, 3), slot);
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_timing_slot_components(1, 10500, 500, 20, &sfn, &subframe, &slot));
    try std.testing.expectEqual(@as(u32, 101), sfn);
    try std.testing.expectEqual(@as(u32, 0), subframe);
    try std.testing.expectEqual(@as(u32, 1), slot);
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_timing_slot_components(0, 0, 0, 20, &sfn, &subframe, &slot));
    try std.testing.expectEqual(@as(i32, -1), ofh.srsran_ofh_zig_timing_slot_components(0, 0, 500, 20, null, &subframe, &slot));

    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_timing_poll_flags(-1, 5, 14));
    try std.testing.expectEqual(@as(i32, 2), ofh.srsran_ofh_zig_timing_poll_flags(0, 0, 14));
    try std.testing.expectEqual(@as(i32, 0), ofh.srsran_ofh_zig_timing_poll_flags(0, 1, 14));
    try std.testing.expectEqual(@as(i32, 4), ofh.srsran_ofh_zig_timing_poll_flags(0, 2, 14));
    try std.testing.expectEqual(@as(i32, 12), ofh.srsran_ofh_zig_timing_poll_flags(0, 3, 14));
    try std.testing.expectEqual(@as(i32, 28), ofh.srsran_ofh_zig_timing_poll_flags(0, 14, 14));
}

test "M12 P17 OFH SIMD boundary BFP decompress exponent parity" {
    var dec: [24]u16 = @splat(0);
    var comp: [28]u8 = @splat(0);
    comp[0] = 16;
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_bfp_decompress_prb(&dec, dec.len, &comp, comp.len, 9));
    for (dec) |v| try std.testing.expectEqual(@as(u16, 0), v);
    comp[0] = 32;
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_bfp_decompress_prb(&dec, dec.len, &comp, comp.len, 9));
    comp[0] = 255;
    try std.testing.expectEqual(@as(i32, 1), ofh.srsran_ofh_zig_bfp_decompress_prb(&dec, dec.len, &comp, comp.len, 9));
}
