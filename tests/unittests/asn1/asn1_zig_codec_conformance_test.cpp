/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#include "srsran/asn1/asn1_utils.h"
#include "srsran/zig/proto.h"
#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/asn1/e2sm/e2sm_rc_ies.h"
#include "srsran/asn1/f1ap/f1ap.h"
#include "srsran/asn1/ngap/ngap.h"
#include "srsran/asn1/e1ap/e1ap.h"
#include "srsran/asn1/rrc_nr/rrc_nr.h"
#include <array>
#include <cmath>
#include <cstring>
#include <limits>
#include <optional>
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

TEST(asn1_zig_codec_conformance_test, zig_codec_scope_switches_existing_bit_ref_backend)
{
  auto encode = [](bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    srsran::byte_buffer buf;
    bit_ref             bref(buf);
    EXPECT_EQ(pack_length(bref, 7, false), SRSASN_SUCCESS);
    EXPECT_EQ(pack_integer(bref, uint32_t{333}, uint32_t{0}, uint32_t{1000}, false, true), SRSASN_SUCCESS);
    EXPECT_EQ(bref.pack(0x5, 3), SRSASN_SUCCESS);
    EXPECT_EQ(pack_length(bref, 200, true), SRSASN_SUCCESS);
    const uint8_t tail[] = {0x12, 0x34, 0x56};
    EXPECT_EQ(bref.pack_bytes(srsran::span<const uint8_t>{tail}), SRSASN_SUCCESS);
    EXPECT_EQ(bref.pack(0xA, 4), SRSASN_SUCCESS);
    return std::vector<uint8_t>(buf.begin(), buf.end());
  };
  const auto cpp_bytes = encode(false);
  const auto calls_before = zig_codec_backend_calls();
  const auto zig_bytes = encode(true);
  EXPECT_EQ(cpp_bytes, zig_bytes);
  EXPECT_GT(zig_codec_backend_calls(), calls_before);

  auto decode = [](const std::vector<uint8_t>& bytes, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    auto     buf  = srsran::byte_buffer::create(bytes).value();
    cbit_ref bref{buf};
    uint32_t len  = 0;
    uint32_t val  = 0;
    uint64_t bits = 0;
    uint8_t  tail[3] = {};
    EXPECT_EQ(unpack_length(len, bref, false), SRSASN_SUCCESS);
    EXPECT_EQ(len, 7u);
    EXPECT_EQ(unpack_integer(val, bref, uint32_t{0}, uint32_t{1000}, false, true), SRSASN_SUCCESS);
    EXPECT_EQ(val, 333u);
    EXPECT_EQ(bref.unpack(bits, 3), SRSASN_SUCCESS);
    EXPECT_EQ(bits, 0x5u);
    EXPECT_EQ(unpack_length(len, bref, true), SRSASN_SUCCESS);
    EXPECT_EQ(len, 200u);
    for (uint8_t& byte : tail) {
      EXPECT_EQ(bref.unpack(bits, 8), SRSASN_SUCCESS);
      byte = static_cast<uint8_t>(bits);
    }
    EXPECT_EQ(tail[0], 0x12u);
    EXPECT_EQ(tail[1], 0x34u);
    EXPECT_EQ(tail[2], 0x56u);
    EXPECT_EQ(bref.unpack(bits, 4), SRSASN_SUCCESS);
    EXPECT_EQ(bits, 0xAu);
  };
  decode(cpp_bytes, false);
  const auto decode_calls_before = zig_codec_backend_calls();
  decode(cpp_bytes, true);
  EXPECT_GT(zig_codec_backend_calls(), decode_calls_before);
  decode(zig_bytes, false);
  decode(zig_bytes, true);
}

TEST(asn1_zig_codec_conformance_test, e2sm_rc_control_vectors_match_with_zig_backend)
{
  auto roundtrip = [](const std::vector<uint8_t>& input, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    auto                    buf = srsran::byte_buffer::create(input).value();
    cbit_ref                bref{buf};
    asn1::e2sm::e2sm_rc_ctrl_hdr_s pdu;
    EXPECT_EQ(pdu.unpack(bref), SRSASN_SUCCESS);
    srsran::byte_buffer out;
    bit_ref             wref(out);
    EXPECT_EQ(pdu.pack(wref), SRSASN_SUCCESS);
    return std::vector<uint8_t>(out.begin(), out.end());
  };
  const std::vector<uint8_t> ctrl_hdr = {
      0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0xf1, 0x10, 0x00, 0x00, 0x00, 0x01, 0x02, 0x00, 0x00, 0x05};
  const auto fallback_hdr = roundtrip(ctrl_hdr, false);
  const auto calls_before = zig_codec_backend_calls();
  const auto zig_hdr      = roundtrip(ctrl_hdr, true);
  EXPECT_GT(zig_codec_backend_calls(), calls_before);
  EXPECT_EQ(fallback_hdr, ctrl_hdr);
  EXPECT_EQ(zig_hdr, ctrl_hdr);

  const std::vector<uint8_t> ctrl_msg = {
      0x00, 0x00, 0x01, 0x00, 0x00, 0x60, 0x00, 0x00, 0x40, 0x00, 0x03, 0x00, 0x02, 0x44, 0x00, 0x00, 0x00,
      0x04, 0x60, 0x00, 0x00, 0x40, 0x00, 0x01, 0x00, 0x06, 0x2a, 0x00, 0x05, 0x30, 0x30, 0x31, 0x30, 0x31,
      0x00, 0x07, 0x44, 0x00, 0x01, 0x00, 0x08, 0x2a, 0x00, 0x01, 0x31, 0x00, 0x09, 0x2a, 0x00, 0x01, 0x30,
      0x00, 0x0a, 0x28, 0x80, 0x01, 0x05, 0x00, 0x0b, 0x28, 0x80, 0x01, 0x19, 0x00, 0x0c, 0x28, 0x80, 0x01,
      0x64};
  auto msg_roundtrip = [](const std::vector<uint8_t>& input, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    auto                    buf = srsran::byte_buffer::create(input).value();
    cbit_ref                bref{buf};
    asn1::e2sm::e2sm_rc_ctrl_msg_s pdu;
    EXPECT_EQ(pdu.unpack(bref), SRSASN_SUCCESS);
    srsran::byte_buffer out;
    bit_ref             wref(out);
    EXPECT_EQ(pdu.pack(wref), SRSASN_SUCCESS);
    return std::vector<uint8_t>(out.begin(), out.end());
  };
  const auto fallback_msg = msg_roundtrip(ctrl_msg, false);
  const auto calls2       = zig_codec_backend_calls();
  const auto zig_msg      = msg_roundtrip(ctrl_msg, true);
  EXPECT_GT(zig_codec_backend_calls(), calls2);
  EXPECT_EQ(fallback_msg, ctrl_msg);
  EXPECT_EQ(zig_msg, ctrl_msg);
}

TEST(asn1_zig_codec_conformance_test, f1ap_initial_ul_rrc_vectors_match_with_zig_backend)
{
  const std::vector<uint8_t> original = {
      0x00, 0x0b, 0x40, 0x80, 0xa4, 0x00, 0x00, 0x06, 0x00, 0x29, 0x00, 0x03, 0x40, 0xa1, 0x27, 0x00, 0x6f, 0x00, 0x09,
      0x00, 0x02, 0xf8, 0x99, 0x00, 0x0b, 0xc6, 0x14, 0xe0, 0x00, 0x5f, 0x00, 0x03, 0x00, 0xa1, 0x27, 0x00, 0x32, 0x00,
      0x07, 0x06, 0x1d, 0xec, 0x89, 0xd0, 0x57, 0x66, 0x00, 0x80, 0x00, 0x71, 0x70, 0x5c, 0x00, 0xb0, 0x01, 0x11, 0x7a,
      0xec, 0x70, 0x10, 0x61, 0xe0, 0x00, 0x7c, 0x20, 0x40, 0x8d, 0x07, 0x81, 0x00, 0x20, 0xa2, 0x09, 0x04, 0x80, 0xca,
      0x80, 0x00, 0xf8, 0x00, 0x00, 0x00, 0x00, 0x00, 0x83, 0x70, 0x84, 0x20, 0x00, 0x08, 0x81, 0x65, 0x00, 0x00, 0x48,
      0x20, 0x00, 0x02, 0x06, 0x9a, 0x06, 0xaa, 0x49, 0x88, 0x00, 0x02, 0x00, 0x20, 0x40, 0x00, 0x40, 0x0d, 0x00, 0x80,
      0x13, 0xb6, 0x4b, 0x18, 0x14, 0x40, 0x0e, 0x46, 0x8a, 0xcf, 0x12, 0x00, 0x00, 0x09, 0x60, 0x70, 0x82, 0x0f, 0x17,
      0x7e, 0x06, 0x08, 0x70, 0x00, 0x00, 0x00, 0xe2, 0x50, 0x38, 0x00, 0x00, 0x40, 0xbd, 0xe8, 0x02, 0x00, 0x04, 0x00,
      0x00, 0x00, 0x00, 0x02, 0x82, 0x01, 0x95, 0x03, 0x00, 0xc4, 0x00, 0x00, 0x4e, 0x40, 0x02, 0x00, 0x00};
  auto roundtrip = [](const std::vector<uint8_t>& input, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    auto                  buf = srsran::byte_buffer::create(input).value();
    cbit_ref              bref{buf};
    asn1::f1ap::f1ap_pdu_c pdu;
    EXPECT_EQ(pdu.unpack(bref), SRSASN_SUCCESS);
    srsran::byte_buffer out;
    bit_ref             wref(out);
    EXPECT_EQ(pdu.pack(wref), SRSASN_SUCCESS);
    return std::vector<uint8_t>(out.begin(), out.end());
  };
  const auto fallback_msg = roundtrip(original, false);
  const auto calls_before = zig_codec_backend_calls();
  const auto zig_msg      = roundtrip(original, true);
  EXPECT_GT(zig_codec_backend_calls(), calls_before);
  EXPECT_EQ(fallback_msg, original);
  EXPECT_EQ(zig_msg, original);
}

TEST(asn1_zig_codec_conformance_test, ngap_dl_nas_transport_vectors_match_with_zig_backend)
{
  const std::vector<uint8_t> original = {
      0x00, 0x04, 0x40, 0x3e, 0x00, 0x00, 0x03, 0x00, 0x0a, 0x00, 0x02, 0x00, 0x01, 0x00,
      0x55, 0x00, 0x02, 0x00, 0x01, 0x00, 0x26, 0x00, 0x2b, 0x2a, 0x7e, 0x00, 0x56, 0x00,
      0x02, 0x00, 0x00, 0x21, 0x68, 0x1c, 0xd4, 0x89, 0x65, 0x0f, 0xdc, 0xc7, 0xc7, 0x0e,
      0xca, 0x8f, 0xa9, 0xbe, 0x44, 0x70, 0x20, 0x10, 0xc7, 0xf0, 0x79, 0x1f, 0xa8, 0x52,
      0xe2, 0x82, 0x84, 0x7c, 0x9f, 0x4c, 0xe5, 0xc1, 0x94, 0x51};
  auto roundtrip = [](const std::vector<uint8_t>& input, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    auto                   buf = srsran::byte_buffer::create(input).value();
    cbit_ref               bref{buf};
    asn1::ngap::ngap_pdu_c pdu;
    EXPECT_EQ(pdu.unpack(bref), SRSASN_SUCCESS);
    srsran::byte_buffer out;
    bit_ref             wref(out);
    EXPECT_EQ(pdu.pack(wref), SRSASN_SUCCESS);
    return std::vector<uint8_t>(out.begin(), out.end());
  };
  const auto fallback_msg = roundtrip(original, false);
  const auto calls_before = zig_codec_backend_calls();
  const auto zig_msg      = roundtrip(original, true);
  EXPECT_GT(zig_codec_backend_calls(), calls_before);
  EXPECT_EQ(fallback_msg, original);
  EXPECT_EQ(zig_msg, original);
}

TEST(asn1_zig_codec_conformance_test, e1ap_bearer_context_setup_vectors_match_with_zig_backend)
{
  const std::vector<uint8_t> original = {
      0x00, 0x08, 0x00, 0x69, 0x00, 0x00, 0x07, 0x00, 0x02, 0x00, 0x02, 0x00, 0x09, 0x00, 0x0d, 0x00,
      0x13, 0x00, 0x00, 0x10, 0xa6, 0xae, 0x39, 0xef, 0xbe, 0x0d, 0x42, 0x4c, 0xd8, 0x5f, 0x4a, 0x9c,
      0x3a, 0xee, 0x04, 0x14, 0x00, 0x0e, 0x00, 0x05, 0x30, 0x3b, 0x9a, 0xca, 0x00, 0x00, 0x3a, 0x40,
      0x03, 0x02, 0xf8, 0x99, 0x00, 0x17, 0x00, 0x01, 0x40, 0x00, 0x0f, 0x00, 0x2a, 0x40, 0x00, 0x01,
      0x00, 0x2a, 0x00, 0x23, 0x00, 0x40, 0x01, 0x00, 0x02, 0x12, 0x30, 0x05, 0xf5, 0xe1, 0x00, 0x01,
      0xf0, 0xac, 0x15, 0x04, 0x86, 0x00, 0x00, 0x00, 0x36, 0x00, 0x03, 0x01, 0x30, 0x0a, 0x20, 0xef,
      0x00, 0x00, 0x00, 0x80, 0x00, 0x09, 0x7a, 0x00, 0x4d, 0x40, 0x02, 0x00, 0x00};
  auto roundtrip = [](const std::vector<uint8_t>& input, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    auto                   buf = srsran::byte_buffer::create(input).value();
    cbit_ref               bref{buf};
    asn1::e1ap::e1ap_pdu_c pdu;
    EXPECT_EQ(pdu.unpack(bref), SRSASN_SUCCESS);
    srsran::byte_buffer out;
    bit_ref             wref(out);
    EXPECT_EQ(pdu.pack(wref), SRSASN_SUCCESS);
    return std::vector<uint8_t>(out.begin(), out.end());
  };
  const auto fallback_msg = roundtrip(original, false);
  const auto calls_before = zig_codec_backend_calls();
  const auto zig_msg      = roundtrip(original, true);
  EXPECT_GT(zig_codec_backend_calls(), calls_before);
  EXPECT_EQ(fallback_msg, original);
  EXPECT_EQ(zig_msg, original);
}

TEST(asn1_zig_codec_conformance_test, rrc_nr_radio_bearer_config_vectors_match_with_zig_backend)
{
  const std::vector<uint8_t> original = {0x14, 0x09, 0x28, 0x17, 0x87, 0xc0, 0x0c, 0x28};
  auto roundtrip = [](const std::vector<uint8_t>& input, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    auto                                  buf = srsran::byte_buffer::create(input).value();
    cbit_ref                              bref{buf};
    asn1::rrc_nr::radio_bearer_cfg_s      cfg;
    EXPECT_EQ(cfg.unpack(bref), SRSASN_SUCCESS);
    srsran::byte_buffer out;
    bit_ref             wref(out);
    EXPECT_EQ(cfg.pack(wref), SRSASN_SUCCESS);
    return std::vector<uint8_t>(out.begin(), out.end());
  };
  const auto fallback_msg = roundtrip(original, false);
  const auto calls_before = zig_codec_backend_calls();
  const auto zig_msg      = roundtrip(original, true);
  EXPECT_GT(zig_codec_backend_calls(), calls_before);
  EXPECT_EQ(fallback_msg, original);
  EXPECT_EQ(zig_msg, original);
}

TEST(asn1_zig_codec_conformance_test, constrained_whole_number_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  auto check = [&](auto n, auto lb, auto ub, bool aligned) {
    using T = decltype(n);
    srsran::byte_buffer cpp_buf;
    bit_ref             cpp_bref(cpp_buf);
    EXPECT_EQ(pack_constrained_whole_number<T>(cpp_bref, n, lb, ub, aligned), SRSASN_SUCCESS);
    const auto cpp_bytes = vec(cpp_buf);

    srsran::byte_buffer zig_buf;
    bit_ref             zig_bref(zig_buf);
    const auto calls_before = zig_codec_backend_calls();
    {
      zig_codec_scope scope;
      EXPECT_EQ(pack_constrained_whole_number<T>(zig_bref, n, lb, ub, aligned), SRSASN_SUCCESS);
    }
    EXPECT_GT(zig_codec_backend_calls(), calls_before);
    const auto zig_bytes = vec(zig_buf);
    EXPECT_EQ(cpp_bytes, zig_bytes);

    for (bool use_zig : {false, true}) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      auto              buf = srsran::byte_buffer::create(cpp_bytes).value();
      cbit_ref          bref{buf};
      T                 out = 0;
      EXPECT_EQ(unpack_constrained_whole_number<T>(out, bref, lb, ub, aligned), SRSASN_SUCCESS);
      EXPECT_EQ(out, n);
    }
  };
  check(uint8_t{5}, uint8_t{0}, uint8_t{7}, false);
  check(uint8_t{5}, uint8_t{0}, uint8_t{7}, true);
  check(uint8_t{0x5A}, uint8_t{0}, uint8_t{255}, true);
  check(uint16_t{333}, uint16_t{10}, uint16_t{1000}, true);
  check(uint16_t{40000}, uint16_t{0}, uint16_t{65535}, false);
  check(uint32_t{99999}, uint32_t{0}, uint32_t{100000}, true);
  check(uint32_t{12345}, uint32_t{0}, uint32_t{65535}, true);
  check(uint64_t{999999}, uint64_t{0}, uint64_t{1000000}, true);
  check(int8_t{-33}, int8_t{-100}, int8_t{100}, true);
  check(int8_t{0}, int8_t{-5}, int8_t{5}, false);
  check(int16_t{-333}, int16_t{-1000}, int16_t{1000}, true);
  check(int32_t{99999}, int32_t{0}, int32_t{100000}, true);
  check(int64_t{-999999}, int64_t{-1000000}, int64_t{1000000}, true);
}

TEST(asn1_zig_codec_conformance_test, norm_small_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  auto check = [&](auto n) {
    using T = decltype(n);
    srsran::byte_buffer cpp_buf;
    bit_ref             cpp_bref(cpp_buf);
    EXPECT_EQ(pack_norm_small_non_neg_whole_number<T>(cpp_bref, n), SRSASN_SUCCESS);
    const auto cpp_bytes = vec(cpp_buf);

    srsran::byte_buffer zig_buf;
    bit_ref             zig_bref(zig_buf);
    const auto calls_before = zig_codec_backend_calls();
    {
      zig_codec_scope scope;
      EXPECT_EQ(pack_norm_small_non_neg_whole_number<T>(zig_bref, n), SRSASN_SUCCESS);
    }
    EXPECT_GT(zig_codec_backend_calls(), calls_before);
    EXPECT_EQ(cpp_bytes, vec(zig_buf));

    for (bool use_zig : {false, true}) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      auto     buf = srsran::byte_buffer::create(cpp_bytes).value();
      cbit_ref bref{buf};
      T        out = 0;
      EXPECT_EQ(unpack_norm_small_non_neg_whole_number<T>(out, bref), SRSASN_SUCCESS);
      EXPECT_EQ(out, n);
    }
  };
  check(uint8_t{0});
  check(uint8_t{63});
  check(uint16_t{1});
  check(uint16_t{63});
  check(uint32_t{5});
  check(uint32_t{63});
  check(uint64_t{0});
  check(uint64_t{63});
}

TEST(asn1_zig_codec_conformance_test, enum_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  auto encode3 = [&](uint32_t e, uint32_t nbits, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    srsran::byte_buffer buf;
    bit_ref             bref(buf);
    EXPECT_EQ(pack_enum(bref, e, nbits), SRSASN_SUCCESS);
    return vec(buf);
  };
  EXPECT_EQ(encode3(5, 3, false), encode3(5, 3, true));

  auto encode4 = [&](uint32_t e, uint32_t nbits, uint32_t nof_noext, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    srsran::byte_buffer buf;
    bit_ref             bref(buf);
    EXPECT_EQ(pack_enum(bref, e, nbits, nof_noext), SRSASN_SUCCESS);
    return vec(buf);
  };
  EXPECT_EQ(encode4(2, 2, 3, false), encode4(2, 2, 3, true));
  EXPECT_EQ(encode4(5, 2, 3, false), encode4(5, 2, 3, true));

  auto encode5 = [&](uint32_t e, uint32_t nof_types, uint32_t nof_exts, bool has_ext, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    srsran::byte_buffer buf;
    bit_ref             bref(buf);
    EXPECT_EQ(pack_enum(bref, e, nof_types, nof_exts, has_ext), SRSASN_SUCCESS);
    return vec(buf);
  };
  EXPECT_EQ(encode5(2, 5, 0, false, false), encode5(2, 5, 0, false, true));
  EXPECT_EQ(encode5(2, 5, 2, true, false), encode5(2, 5, 2, true, true));
  EXPECT_EQ(encode5(4, 5, 2, true, false), encode5(4, 5, 2, true, true));

  auto bytes = encode5(4, 5, 2, true, false);
  for (bool use_zig : {false, true}) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    auto     buf = srsran::byte_buffer::create(bytes).value();
    cbit_ref bref{buf};
    auto     ret = unpack_enum(5, 2, true, bref);
    EXPECT_EQ(ret.code, SRSASN_SUCCESS);
    EXPECT_EQ(ret.val, 4U);
  }
  const auto calls_before = zig_codec_backend_calls();
  {
    zig_codec_scope scope;
    auto            buf = srsran::byte_buffer::create(bytes).value();
    cbit_ref        bref{buf};
    auto            ret = unpack_enum(5, 2, true, bref);
    EXPECT_EQ(ret.code, SRSASN_SUCCESS);
    EXPECT_EQ(ret.val, 4U);
  }
  EXPECT_GT(zig_codec_backend_calls(), calls_before);
}

TEST(asn1_zig_codec_conformance_test, bitstring_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  auto check = [&](const std::vector<uint8_t>& data,
                   uint32_t nbits,
                   uint32_t lb,
                   uint32_t ub,
                   bool has_ext,
                   bool aligned) {
    auto encode = [&](bool use_zig) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      srsran::byte_buffer buf;
      bit_ref             bref(buf);
      EXPECT_EQ(asn1::bitstring_utils::pack(bref, data.data(), nbits, lb, ub, has_ext, aligned), SRSASN_SUCCESS);
      return vec(buf);
    };
    const auto cpp_bytes    = encode(false);
    const auto calls_before = zig_codec_backend_calls();
    const auto zig_bytes    = encode(true);
    EXPECT_GT(zig_codec_backend_calls(), calls_before);
    EXPECT_EQ(cpp_bytes, zig_bytes);

    auto decode = [&](const std::vector<uint8_t>& bytes, bool use_zig) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      auto              buf = srsran::byte_buffer::create(bytes).value();
      cbit_ref          bref{buf};
      uint32_t          out_len = 0;
      std::vector<uint8_t> out(8, 0);
      EXPECT_EQ(asn1::bitstring_utils::unpack_length_prefix(out_len, bref, lb, ub, has_ext, aligned), SRSASN_SUCCESS);
      EXPECT_EQ(asn1::bitstring_utils::unpack_bitfield(out.data(), bref, out_len, lb, ub, aligned), SRSASN_SUCCESS);
      return std::pair<uint32_t, std::vector<uint8_t>>{out_len, out};
    };
    const auto cpp_decoded = decode(cpp_bytes, false);
    const auto zig_decoded = decode(cpp_bytes, true);
    EXPECT_EQ(cpp_decoded.first, nbits);
    EXPECT_EQ(cpp_decoded.first, zig_decoded.first);
    EXPECT_EQ(cpp_decoded.second, zig_decoded.second);
  };
  check({0xA5}, 8, 1, 16, false, false);
  check({0x0F}, 5, 1, 16, false, false);
  check({0xA5, 0x3C}, 12, 1, 64, false, true);
  check({0x00, 0xAA}, 10, 1, 8, true, false);
  check({0x7F}, 7, 7, 7, false, false);
}

TEST(asn1_zig_codec_conformance_test, string_utils_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  auto check = [&](const std::string& input,
                   size_t lb,
                   size_t ub,
                   size_t alb,
                   size_t aub,
                   bool ext,
                   bool aligned,
                   size_t fixed_size = 0) {
    auto encode = [&](bool use_zig) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      srsran::byte_buffer buf;
      bit_ref             bref(buf);
      EXPECT_EQ(asn1::asn_string_utils::pack(bref, input, lb, ub, alb, aub, ext, aligned), SRSASN_SUCCESS);
      return vec(buf);
    };
    const auto cpp_bytes    = encode(false);
    const auto calls_before = zig_codec_backend_calls();
    const auto zig_bytes    = encode(true);
    EXPECT_GT(zig_codec_backend_calls(), calls_before);
    EXPECT_EQ(cpp_bytes, zig_bytes);

    auto decode = [&](const std::vector<uint8_t>& bytes, bool use_zig) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      auto       buf = srsran::byte_buffer::create(bytes).value();
      cbit_ref   bref{buf};
      std::string out;
      if (fixed_size > 0) {
        out.assign(fixed_size, '\0');
      }
      EXPECT_EQ(asn1::asn_string_utils::unpack(out, bref, lb, ub, alb, aub, ext, aligned), SRSASN_SUCCESS);
      return out;
    };
    const auto cpp_decoded = decode(cpp_bytes, false);
    const auto zig_decoded = decode(cpp_bytes, true);
    EXPECT_EQ(cpp_decoded, input);
    EXPECT_EQ(zig_decoded, input);
  };
  check("ABC", 32, 122, 1, 10, true, true);
  check("hello", 32, 126, 1, 16, false, false);
  check("XYZ", 32, 126, 3, 3, false, false, 3);
  check("abcdef", 0, 255, 1, 8, true, false);
}

TEST(asn1_zig_codec_conformance_test, real_primitive_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  auto check = [&](float v, bool aligned) {
    auto encode = [&](bool use_zig) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      srsran::byte_buffer buf;
      bit_ref             bref(buf);
      EXPECT_EQ(pack_unconstrained_real(bref, v, aligned), SRSASN_SUCCESS);
      return vec(buf);
    };
    const auto cpp_bytes    = encode(false);
    const auto calls_before = zig_codec_backend_calls();
    const auto zig_bytes    = encode(true);
    EXPECT_GT(zig_codec_backend_calls(), calls_before);
    EXPECT_EQ(cpp_bytes, zig_bytes);

    auto decode = [&](const std::vector<uint8_t>& bytes, bool use_zig) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      auto     buf = srsran::byte_buffer::create(bytes).value();
      cbit_ref bref{buf};
      float    out = 0.0f;
      EXPECT_EQ(unpack_unconstrained_real(out, bref, aligned), SRSASN_SUCCESS);
      return out;
    };
    const float cpp_out = decode(cpp_bytes, false);
    const float zig_out = decode(cpp_bytes, true);
    if (std::isnan(v)) {
      EXPECT_TRUE(std::isnan(cpp_out));
      EXPECT_TRUE(std::isnan(zig_out));
    } else {
      uint32_t b1 = 0, b2 = 0, b3 = 0;
      std::memcpy(&b1, &v, 4);
      std::memcpy(&b2, &cpp_out, 4);
      std::memcpy(&b3, &zig_out, 4);
      EXPECT_EQ(b1, b2);
      EXPECT_EQ(b1, b3);
    }
  };
  check(0.0f, false);
  check(0.0f, true);
  check(1.0f, false);
  check(-1.0f, true);
  check(3.1415927f, false);
  check(123.456f, true);
  check(std::numeric_limits<float>::infinity(), false);
  check(-std::numeric_limits<float>::infinity(), true);
  check(std::numeric_limits<float>::quiet_NaN(), false);
}

TEST(asn1_zig_codec_conformance_test, unconstrained_whole_number_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  auto check = [&](auto n, bool aligned) {
    using T = decltype(n);
    auto encode = [&](bool use_zig) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      srsran::byte_buffer buf;
      bit_ref             bref(buf);
      EXPECT_EQ(pack_unconstrained_whole_number<T>(bref, n, aligned), SRSASN_SUCCESS);
      return vec(buf);
    };
    const auto cpp_bytes    = encode(false);
    const auto calls_before = zig_codec_backend_calls();
    const auto zig_bytes    = encode(true);
    EXPECT_GT(zig_codec_backend_calls(), calls_before);
    EXPECT_EQ(cpp_bytes, zig_bytes);
  };
  check(uint8_t{1}, false);
  check(uint8_t{128}, false);
  check(uint8_t{129}, true);
  check(uint16_t{255}, true);
  check(uint16_t{32768}, false);
  check(uint32_t{65536}, true);
  check(uint32_t{100000}, false);
  check(uint64_t{1000000000}, true);
  check(int8_t{100}, false);
  check(int16_t{1000}, true);
  check(int32_t{100000}, false);
  check(int64_t{1000000000}, true);
}

TEST(asn1_zig_codec_conformance_test, unconstrained_integer_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  auto check = [&](auto n, bool has_ext, bool aligned) {
    using T = decltype(n);
    auto encode = [&](bool use_zig) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      srsran::byte_buffer buf;
      bit_ref             bref(buf);
      EXPECT_EQ(pack_unconstrained_integer<T>(bref, n, has_ext, aligned), SRSASN_SUCCESS);
      return vec(buf);
    };
    const auto cpp_bytes    = encode(false);
    const auto calls_before = zig_codec_backend_calls();
    const auto zig_bytes    = encode(true);
    EXPECT_GT(zig_codec_backend_calls(), calls_before);
    EXPECT_EQ(cpp_bytes, zig_bytes);
    for (bool use_zig : {false, true}) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      auto     buf = srsran::byte_buffer::create(cpp_bytes).value();
      cbit_ref bref{buf};
      T        out = 0;
      EXPECT_EQ(unpack_unconstrained_integer<T>(out, bref, has_ext, aligned), SRSASN_SUCCESS);
      EXPECT_EQ(out, n);
    }
  };
  check(int8_t{100}, false, false);
  check(int16_t{1000}, false, true);
  check(int32_t{100000}, true, false);
  check(int64_t{1000000000}, true, true);
}

TEST(asn1_zig_codec_conformance_test, unbounded_octstring_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  const std::vector<uint8_t> payload = {0x00, 0x7f, 0x80, 0xff, 0x55, 0xaa};
  auto encode = [&](auto& os, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    srsran::byte_buffer buf;
    bit_ref             bref(buf);
    EXPECT_EQ(os.pack(bref), SRSASN_SUCCESS);
    return vec(buf);
  };
  auto decode = [&](auto& os, const std::vector<uint8_t>& bytes, bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    auto     buf = srsran::byte_buffer::create(bytes).value();
    cbit_ref bref{buf};
    EXPECT_EQ(os.unpack(bref), SRSASN_SUCCESS);
    EXPECT_EQ(std::vector<uint8_t>(os.begin(), os.end()), payload);
  };

  dyn_octstring os_u;
  os_u.from_bytes(srsran::span<const uint8_t>(payload.data(), payload.size()));
  unbounded_octstring<true> os_a;
  os_a.from_bytes(srsran::span<const uint8_t>(payload.data(), payload.size()));

  const auto cpp_u = encode(os_u, false);
  const auto cpp_a = encode(os_a, false);
  const auto calls_before = zig_codec_backend_calls();
  const auto zig_u = encode(os_u, true);
  const auto zig_a = encode(os_a, true);
  EXPECT_GT(zig_codec_backend_calls(), calls_before);
  EXPECT_EQ(cpp_u, zig_u);
  EXPECT_EQ(cpp_a, zig_a);

  dyn_octstring zig_u_out;
  unbounded_octstring<true> zig_a_out;
  decode(zig_u_out, cpp_u, false);
  decode(zig_a_out, cpp_a, false);
  const auto decode_calls_before = zig_codec_backend_calls();
  decode(zig_u_out, zig_u, true);
  decode(zig_a_out, zig_a, true);
  EXPECT_GT(zig_codec_backend_calls(), decode_calls_before);
}

TEST(asn1_zig_codec_conformance_test, bytes_io_wrapped_backend_matches_fallback)
{
  auto vec = [](const srsran::byte_buffer& b) { return std::vector<uint8_t>(b.begin(), b.end()); };
  const std::vector<uint8_t> payload = {0x12, 0x34, 0x56, 0x78, 0x9a};
  auto encode_span = [&](bool use_zig, bool aligned) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    srsran::byte_buffer buf;
    bit_ref             bref(buf);
    if (not aligned) {
      EXPECT_EQ(bref.pack(0x5, 3), SRSASN_SUCCESS);
    }
    EXPECT_EQ(bref.pack_bytes(srsran::span<const uint8_t>(payload.data(), payload.size())), SRSASN_SUCCESS);
    if (not aligned) {
      EXPECT_EQ(bref.pack(0x3, 4), SRSASN_SUCCESS);
    }
    return vec(buf);
  };
  auto encode_view = [&](bool use_zig) {
    std::optional<zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    srsran::byte_buffer buf;
    bit_ref             bref(buf);
    EXPECT_EQ(bref.pack(0x5, 3), SRSASN_SUCCESS);
    srsran::byte_buffer payload_buf = srsran::byte_buffer::create(payload).value();
    srsran::byte_buffer_view view(payload_buf);
    EXPECT_EQ(bref.pack_bytes(view), SRSASN_SUCCESS);
    return vec(buf);
  };
  for (bool aligned : {true, false}) {
    const auto cpp_bytes = encode_span(false, aligned);
    const auto calls_before = zig_codec_backend_calls();
    const auto zig_bytes = encode_span(true, aligned);
    if (not aligned) {
      EXPECT_GT(zig_codec_backend_calls(), calls_before);
    }
    EXPECT_EQ(cpp_bytes, zig_bytes);

    auto decode = [&](const std::vector<uint8_t>& bytes, bool use_zig) {
      std::optional<zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      auto     buf = srsran::byte_buffer::create(bytes).value();
      cbit_ref bref{buf};
      uint64_t bits = 0;
      if (not aligned) {
        EXPECT_EQ(bref.unpack(bits, 3), SRSASN_SUCCESS);
        EXPECT_EQ(bits, 0x5u);
      }
      std::array<uint8_t, 5> out = {};
      EXPECT_EQ(bref.unpack_bytes(srsran::span<uint8_t>(out.data(), out.size())), SRSASN_SUCCESS);
      EXPECT_EQ(std::vector<uint8_t>(out.begin(), out.end()), payload);
      if (not aligned) {
        EXPECT_EQ(bref.unpack(bits, 4), SRSASN_SUCCESS);
        EXPECT_EQ(bits, 0x3u);
      }
    };
    decode(cpp_bytes, false);
    const auto decode_calls_before = zig_codec_backend_calls();
    decode(cpp_bytes, true);
    if (not aligned) {
      EXPECT_GT(zig_codec_backend_calls(), decode_calls_before);
    }
  }
  const auto cpp_view = encode_view(false);
  const auto view_calls_before = zig_codec_backend_calls();
  const auto zig_view = encode_view(true);
  EXPECT_GT(zig_codec_backend_calls(), view_calls_before);
  EXPECT_EQ(cpp_view, zig_view);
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
