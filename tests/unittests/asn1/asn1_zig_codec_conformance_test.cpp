/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#include "srsran/asn1/asn1_utils.h"
#include "srsran/zig/proto.h"
#include <array>
#include <vector>
#include <gtest/gtest.h>

using namespace asn1;

#ifdef SRSRAN_USE_ZIG_PROTO
namespace {

struct zig_writer_guard {
  srsran_proto_zig_asn1_bit_writer state{};
  std::array<uint8_t, 128> buf{};

  explicit zig_writer_guard(uint32_t cap = 128)
  {
    srsran_proto_zig_asn1_bit_writer_init(&state, buf.data(), cap);
  }
  int pack(uint64_t v, uint32_t n) { return srsran_proto_zig_asn1_bit_writer_pack(&state, v, n); }
  int pack_bytes(std::initializer_list<uint8_t> b)
  {
    std::vector<uint8_t> tmp(b);
    return srsran_proto_zig_asn1_bit_writer_pack_bytes(&state, tmp.data(), static_cast<uint32_t>(tmp.size()));
  }
  int align() { return srsran_proto_zig_asn1_bit_writer_align(&state); }
};

struct zig_reader_guard {
  srsran_proto_zig_asn1_bit_reader state{};
  explicit zig_reader_guard(const std::vector<uint8_t>& buf)
  {
    srsran_proto_zig_asn1_bit_reader_init(&state, buf.data(), static_cast<uint32_t>(buf.size()));
  }
  int unpack(uint64_t& v, uint32_t n) { return srsran_proto_zig_asn1_bit_reader_unpack(&state, &v, n); }
  int align() { return srsran_proto_zig_asn1_bit_reader_align(&state); }
};

TEST(asn1_zig_codec_conformance_test, bit_writer_matches_existing_bit_ref)
{
  srsran::byte_buffer buf;
  bit_ref            cpp_bref(buf);
  ASSERT_EQ(cpp_bref.pack(0x5, 3), SRSASN_SUCCESS);
  ASSERT_EQ(cpp_bref.pack(0x1234, 13), SRSASN_SUCCESS);
  ASSERT_EQ(cpp_bref.pack(0x1, 1), SRSASN_SUCCESS);
  ASSERT_EQ(cpp_bref.align_bytes_zero(), SRSASN_SUCCESS);
  const uint8_t bytes[] = {0xAA, 0xBB, 0xCC};
  ASSERT_EQ(cpp_bref.pack_bytes(bytes), SRSASN_SUCCESS);
  ASSERT_EQ(cpp_bref.pack(0x7, 3), SRSASN_SUCCESS);

  zig_writer_guard zw;
  ASSERT_EQ(zw.pack(0x5, 3), 0);
  ASSERT_EQ(zw.pack(0x1234, 13), 0);
  ASSERT_EQ(zw.pack(0x1, 1), 0);
  ASSERT_EQ(zw.align(), 0);
  ASSERT_EQ(zw.pack_bytes({0xAA, 0xBB, 0xCC}), 0);
  ASSERT_EQ(zw.pack(0x7, 3), 0);

  ASSERT_EQ(static_cast<uint32_t>(buf.length()), srsran_proto_zig_asn1_bit_writer_distance_bytes(&zw.state));
  size_t i = 0;
  for (auto b : buf) {
    ASSERT_EQ(b, zw.buf[i]);
    ++i;
  }
}

TEST(asn1_zig_codec_conformance_test, bidirectional_bit_unpack_matches_existing_cbit_ref)
{
  srsran::byte_buffer buf;
  bit_ref            cpp_bref(buf);
  ASSERT_EQ(cpp_bref.pack(0x5, 3), SRSASN_SUCCESS);
  ASSERT_EQ(cpp_bref.pack(0x1234, 13), SRSASN_SUCCESS);
  ASSERT_EQ(cpp_bref.pack(0x1, 1), SRSASN_SUCCESS);
  ASSERT_EQ(cpp_bref.align_bytes_zero(), SRSASN_SUCCESS);
  const uint8_t bytes[] = {0xAA, 0xBB, 0xCC};
  ASSERT_EQ(cpp_bref.pack_bytes(bytes), SRSASN_SUCCESS);
  ASSERT_EQ(cpp_bref.pack(0x7, 3), SRSASN_SUCCESS);

  std::vector<uint8_t> cpp_bytes(buf.begin(), buf.end());
  zig_reader_guard     zr(cpp_bytes);
  uint64_t             v = 0;
  ASSERT_EQ(zr.unpack(v, 3), 0);
  EXPECT_EQ(v, 0x5);
  ASSERT_EQ(zr.unpack(v, 13), 0);
  EXPECT_EQ(v, 0x1234);
  ASSERT_EQ(zr.unpack(v, 1), 0);
  EXPECT_EQ(v, 0x1);
  ASSERT_EQ(zr.align(), 0);
  uint8_t out_bytes[3] = {};
  ASSERT_EQ(srsran_proto_zig_asn1_bit_reader_unpack_bytes(&zr.state, out_bytes, 3), 0);
  EXPECT_EQ(out_bytes[0], 0xAA);
  EXPECT_EQ(out_bytes[1], 0xBB);
  EXPECT_EQ(out_bytes[2], 0xCC);
  ASSERT_EQ(zr.unpack(v, 3), 0);
  EXPECT_EQ(v, 0x7);

  // Reverse: encode with Zig, decode with existing cbit_ref.
  zig_writer_guard zw;
  ASSERT_EQ(zw.pack(0x5, 3), 0);
  ASSERT_EQ(zw.pack(0x1234, 13), 0);
  ASSERT_EQ(zw.pack(0x1, 1), 0);
  ASSERT_EQ(zw.align(), 0);
  ASSERT_EQ(zw.pack_bytes({0xAA, 0xBB, 0xCC}), 0);
  ASSERT_EQ(zw.pack(0x7, 3), 0);
  std::vector<uint8_t> zig_bytes(zw.buf.begin(),
                                 zw.buf.begin() + srsran_proto_zig_asn1_bit_writer_distance_bytes(&zw.state));
  srsran::byte_buffer  z_buf = srsran::byte_buffer::create(zig_bytes).value();
  cbit_ref             cbref{z_buf};
  uint64_t             cv = 0;
  ASSERT_EQ(cbref.unpack(cv, 3), SRSASN_SUCCESS);
  EXPECT_EQ(cv, 0x5);
  ASSERT_EQ(cbref.unpack(cv, 13), SRSASN_SUCCESS);
  EXPECT_EQ(cv, 0x1234);
  ASSERT_EQ(cbref.unpack(cv, 1), SRSASN_SUCCESS);
  EXPECT_EQ(cv, 0x1);
  ASSERT_EQ(cbref.align_bytes(), SRSASN_SUCCESS);
  uint8_t c_bytes[3] = {};
  for (uint8_t& byte : c_bytes) {
    ASSERT_EQ(cbref.unpack(cv, 8), SRSASN_SUCCESS);
    byte = static_cast<uint8_t>(cv);
  }
  EXPECT_EQ(c_bytes[0], 0xAA);
  EXPECT_EQ(c_bytes[1], 0xBB);
  EXPECT_EQ(c_bytes[2], 0xCC);
  ASSERT_EQ(cbref.unpack(cv, 3), SRSASN_SUCCESS);
  EXPECT_EQ(cv, 0x7);
}

TEST(asn1_zig_codec_conformance_test, constrained_whole_number_matches_existing_packers)
{
  struct case_t {
    uint32_t lb;
    uint32_t ub;
    uint32_t val;
    bool     aligned;
  };
  const std::vector<case_t> cases = {
      {0, 7, 5, false},
      {0, 7, 5, true},
      {0, 255, 0x5A, true},
      {10, 1000, 333, true},
      {0, 65535, 0x1234, true},
      {0, 65535, 40000, false},
      {0, 100000, 99999, true},
      {5, 5, 5, true},
  };
  for (const auto& c : cases) {
    srsran::byte_buffer cpp_buf;
    bit_ref             cpp_bref(cpp_buf);
    ASSERT_EQ(pack_constrained_whole_number(cpp_bref, c.val, c.lb, c.ub, c.aligned), SRSASN_SUCCESS);
    zig_writer_guard zw;
    ASSERT_EQ(srsran_proto_zig_asn1_pack_constrained_whole_number(&zw.state, c.val, c.lb, c.ub, c.aligned ? 1 : 0),
              0);
    uint32_t zig_len = srsran_proto_zig_asn1_bit_writer_distance_bytes(&zw.state);
    ASSERT_EQ(static_cast<uint32_t>(cpp_buf.length()), zig_len);
    size_t i = 0;
    for (auto b : cpp_buf) {
      ASSERT_EQ(b, zw.buf[i]);
      ++i;
    }
    // Decode C++ bytes with Zig reader.
    std::vector<uint8_t> bytes(cpp_buf.begin(), cpp_buf.end());
    zig_reader_guard     zr(bytes);
    uint64_t             v = 0;
    ASSERT_EQ(srsran_proto_zig_asn1_unpack_constrained_whole_number(&zr.state, c.lb, c.ub, c.aligned ? 1 : 0, &v),
              0);
    EXPECT_EQ(v, c.val);
  }
}

TEST(asn1_zig_codec_conformance_test, length_determinant_matches_existing)
{
  const uint32_t values[] = {0, 1, 5, 127, 128, 1000, 16383};
  for (uint32_t v : values) {
    for (bool aligned : {false, true}) {
      srsran::byte_buffer cpp_buf;
      bit_ref             cpp_bref(cpp_buf);
      ASSERT_EQ(pack_length(cpp_bref, v, aligned), SRSASN_SUCCESS);
      zig_writer_guard zw;
      ASSERT_EQ(srsran_proto_zig_asn1_pack_length_determinant(&zw.state, v, aligned ? 1 : 0), 0);
      ASSERT_EQ(static_cast<uint32_t>(cpp_buf.length()),
                srsran_proto_zig_asn1_bit_writer_distance_bytes(&zw.state));
      size_t i = 0;
      for (auto b : cpp_buf) {
        ASSERT_EQ(b, zw.buf[i]);
        ++i;
      }
      std::vector<uint8_t> bytes(cpp_buf.begin(), cpp_buf.end());
      zig_reader_guard     zr(bytes);
      uint32_t             decoded = 0;
      ASSERT_EQ(srsran_proto_zig_asn1_unpack_length_determinant(&zr.state, aligned ? 1 : 0, &decoded), 0);
      EXPECT_EQ(decoded, v);
    }
  }
}

} // namespace
#else
TEST(asn1_zig_codec_conformance_test, skipped_in_fallback)
{
  GTEST_SKIP() << "ENABLE_ZIG_PROTO=OFF";
}
#endif
