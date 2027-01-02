/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#include "lib/ngap/ngap_asn1_utils.h"
#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/asn1/ngap/ngap.h"
#include "srsran/asn1/ngap/ngap_cause_schema_bridge.h"
#include <gtest/gtest.h>
#include <vector>

using namespace asn1::ngap;
using namespace srsran::srs_cu_cp::asn1_utils;

namespace {

std::vector<uint8_t> to_bytes(const srsran::byte_buffer& buf)
{
  return std::vector<uint8_t>(buf.begin(), buf.end());
}

void set_cause(cause_c& cause, uint32_t choice, uint32_t value)
{
  switch (choice) {
    case 0:
      cause.set_radio_network() = static_cast<cause_radio_network_opts::options>(value);
      break;
    case 1:
      cause.set_transport() = static_cast<cause_transport_opts::options>(value);
      break;
    case 2:
      cause.set_nas() = static_cast<cause_nas_opts::options>(value);
      break;
    case 3:
      cause.set_protocol() = static_cast<cause_protocol_opts::options>(value);
      break;
    case 4:
      cause.set_misc() = static_cast<cause_misc_opts::options>(value);
      break;
    default:
      FAIL() << "unsupported choice " << choice;
  }
}

uint32_t cause_value(const cause_c& cause)
{
  switch (cause.type()) {
    case cause_c::types_opts::radio_network:
      return static_cast<uint32_t>(cause.radio_network().value);
    case cause_c::types_opts::transport:
      return static_cast<uint32_t>(cause.transport().value);
    case cause_c::types_opts::nas:
      return static_cast<uint32_t>(cause.nas().value);
    case cause_c::types_opts::protocol:
      return static_cast<uint32_t>(cause.protocol().value);
    case cause_c::types_opts::misc:
      return static_cast<uint32_t>(cause.misc().value);
    default:
      return 0xffffffffU;
  }
}

} // namespace

TEST(ngap_schema_codec_pilot_test, ngap_cause_pack_unpack_matches_generated_codec)
{
  const std::vector<std::pair<uint32_t, uint32_t>> cases = {
      {0, 0}, {0, 11}, {0, 44}, {0, 45}, {0, 56}, {1, 0}, {1, 1}, {2, 0}, {2, 3}, {2, 4},
      {3, 0}, {3, 6}, {4, 0}, {4, 5},
  };
  for (const auto& [choice, value] : cases) {
    cause_c cpp_cause;
    set_cause(cpp_cause, choice, value);

    srsran::byte_buffer cpp_bytes;
    asn1::bit_ref        cpp_wref(cpp_bytes);
    ASSERT_EQ(cpp_cause.pack(cpp_wref), asn1::SRSASN_SUCCESS);

    srsran::byte_buffer pilot_bytes;
    ASSERT_TRUE(pack_ngap_cause_schema_pilot(cpp_cause, pilot_bytes));
    ASSERT_EQ(to_bytes(pilot_bytes), to_bytes(cpp_bytes));

    cause_c pilot_out;
    ASSERT_TRUE(unpack_ngap_cause_schema_pilot(srsran::byte_buffer_view(pilot_bytes), pilot_out));
    EXPECT_EQ(static_cast<uint32_t>(pilot_out.type()), choice);
    EXPECT_EQ(cause_value(pilot_out), value);

    cause_c cpp_out;
    srsran::byte_buffer_view cpp_view = cpp_bytes;
    asn1::cbit_ref           cpp_rref(cpp_view);
    ASSERT_EQ(cpp_out.unpack(cpp_rref), asn1::SRSASN_SUCCESS);
    EXPECT_EQ(cause_value(cpp_out), value);
  }
}

TEST(ngap_schema_codec_pilot_test, ngap_cause_choice_extensions_remain_explicitly_unsupported)
{
  cause_c              cause;
  srsran::byte_buffer  out;
  cause.set_choice_exts();
  EXPECT_FALSE(pack_ngap_cause_schema_pilot(cause, out));

  const std::vector<uint8_t> truncated = {0xff};
  auto                       truncated_buf = srsran::byte_buffer::create(truncated).value();
  cause_c                    parsed;
  EXPECT_FALSE(unpack_ngap_cause_schema_pilot(srsran::byte_buffer_view(truncated_buf), parsed));
}

#if defined(SRSRAN_USE_ZIG_PROTO)
TEST(ngap_schema_codec_pilot_test, ngap_cause_wrapper_uses_zig_schema_codec)
{
  const std::vector<std::pair<uint32_t, uint32_t>> cases = {
      {0, 0}, {0, 44}, {0, 45}, {0, 56}, {1, 0}, {1, 1}, {2, 0}, {2, 3}, {2, 4}, {3, 0}, {3, 6}, {4, 0}, {4, 5},
  };
  for (const auto& [choice, value] : cases) {
    cause_c cause;
    set_cause(cause, choice, value);

    srsran::byte_buffer fallback_bytes;
    {
      asn1::bit_ref wref(fallback_bytes);
      ASSERT_EQ(cause.pack(wref), asn1::SRSASN_SUCCESS);
    }
    srsran::byte_buffer schema_bytes;
    const auto before_pack = asn1::ngap::ngap_cause_schema_backend_calls();
    {
      asn1::zig_codec_scope scope;
      asn1::bit_ref          wref(schema_bytes);
      ASSERT_EQ(cause.pack(wref), asn1::SRSASN_SUCCESS);
    }
    EXPECT_GT(asn1::ngap::ngap_cause_schema_backend_calls(), before_pack);
    EXPECT_EQ(to_bytes(schema_bytes), to_bytes(fallback_bytes));

    cause_c decoded;
    const auto before_unpack = asn1::ngap::ngap_cause_schema_backend_calls();
    {
      asn1::zig_codec_scope scope;
      srsran::byte_buffer_view view = schema_bytes;
      asn1::cbit_ref           rref(view);
      ASSERT_EQ(decoded.unpack(rref), asn1::SRSASN_SUCCESS);
    }
    EXPECT_GT(asn1::ngap::ngap_cause_schema_backend_calls(), before_unpack);
    EXPECT_EQ(static_cast<uint32_t>(decoded.type()), choice);
    EXPECT_EQ(cause_value(decoded), value);
  }
}

TEST(ngap_schema_codec_pilot_test, ngap_cause_wrapper_preserves_choice_extensions_fallback)
{
  cause_c ext_cause;
  ext_cause.set_choice_exts();
  srsran::byte_buffer fallback_bytes;
  asn1::bit_ref        fallback_wref(fallback_bytes);
  const auto           fallback_rc = ext_cause.pack(fallback_wref);

  srsran::byte_buffer schema_bytes;
  const auto before = asn1::ngap::ngap_cause_schema_backend_calls();
  {
    asn1::zig_codec_scope scope;
    asn1::bit_ref          wref(schema_bytes);
    EXPECT_EQ(ext_cause.pack(wref), fallback_rc);
  }
  EXPECT_EQ(asn1::ngap::ngap_cause_schema_backend_calls(), before);

  const std::vector<uint8_t> crafted = {0xa0, 0x00, 0x00, 0x00, 0x00};
  auto                       crafted_buf = srsran::byte_buffer::create(crafted).value();
  cause_c                    fallback_out;
  asn1::cbit_ref             fallback_rref{srsran::byte_buffer_view(crafted_buf)};
  const auto                 decode_fallback_rc = fallback_out.unpack(fallback_rref);

  cause_c        schema_out;
  asn1::cbit_ref schema_rref{srsran::byte_buffer_view(crafted_buf)};
  asn1::SRSASN_CODE decode_schema_rc = asn1::SRSASN_SUCCESS;
  {
    asn1::zig_codec_scope scope;
    decode_schema_rc = schema_out.unpack(schema_rref);
  }
  EXPECT_EQ(decode_schema_rc, decode_fallback_rc);
  EXPECT_EQ(static_cast<uint32_t>(schema_out.type()), static_cast<uint32_t>(fallback_out.type()));
  EXPECT_EQ(schema_rref.distance(), fallback_rref.distance());
}
#endif
