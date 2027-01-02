/*
 *
 * Copyright 2021-2026 Software Radio Systems Limited
 *
 * This file is part of srsRAN.
 *
 * srsRAN is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as
 * published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version.
 *
 * srsRAN is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * A copy of the GNU Affero General Public License can be found in
 * the LICENSE file in the top-level directory of this distribution
 * and at http://www.gnu.org/licenses/.
 *
 */

#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/asn1/generated_schema_adapters.h"
#include "srsran/asn1/schema_codec_bit_io.h"
#include "srsran/asn1/e1ap/common.h"
#include "srsran/asn1/e1ap/e1ap.h"
#include "srsran/asn1/e1ap/e1ap_cause_schema_bridge.h"
#include "srsran/asn1/e1ap/e1ap_drb_failed_item_schema_bridge.h"
#include "srsran/asn1/e1ap/e1ap_pdu_contents.h"
#include "srsran/pcap/dlt_pcap.h"
#include "srsran/support/executors/task_worker.h"
#include "srsran/support/test_utils.h"
#include <gtest/gtest.h>

using namespace asn1;
using namespace srsran;

#define JSON_OUTPUT 1

class asn1_e1ap_test : public ::testing::Test
{
protected:
  asn1_e1ap_test()
  {
    srslog::fetch_basic_logger("ASN1").set_level(srslog::basic_levels::debug);
    srslog::fetch_basic_logger("ASN1").set_hex_dump_max_size(-1);

    test_logger.set_level(srslog::basic_levels::debug);
    test_logger.set_hex_dump_max_size(-1);

    srslog::init();

    // Start the log backend.
    srslog::init();
  }

  ~asn1_e1ap_test()
  {
    // flush logger after each test
    srslog::flush();
  }

#if JSON_OUTPUT
  task_worker                    worker{"pcap_worker", 128};
  std::unique_ptr<task_executor> pcap_exec   = make_task_executor_ptr(worker);
  std::unique_ptr<dlt_pcap>      pcap_writer = create_e1ap_pcap("/tmp/e1ap.pcap", *pcap_exec);
#endif
  asn1::zig_codec_scope  zig_codec_guard;
  srslog::basic_logger&  test_logger = srslog::fetch_basic_logger("TEST");
};

TEST_F(asn1_e1ap_test, when_gnb_cu_up_e1_setup_correct_then_packing_successful)
{
  auto& logger = srslog::fetch_basic_logger("ASN1", false);
  logger.set_level(srslog::basic_levels::debug);
  logger.set_hex_dump_max_size(-1);

  asn1::e1ap::e1ap_pdu_c pdu;
  pdu.set_init_msg();
  pdu.init_msg().value.set(asn1::e1ap::e1ap_elem_procs_o::init_msg_c::types::gnb_cu_up_e1_setup_request);
  pdu.init_msg().proc_code = ASN1_E1AP_ID_GNB_CU_UP_E1_SETUP;
  pdu.init_msg().crit      = crit_opts::reject;

  auto& setup_request             = pdu.init_msg().value.gnb_cu_up_e1_setup_request();
  setup_request->cn_support.value = asn1::e1ap::cn_support_opts::options::both;

  asn1::e1ap::supported_plmns_item_s plmn;
  plmn.plmn_id.from_string("214002");
  setup_request->supported_plmns.push_back(plmn);

  setup_request->gnb_cu_up_id           = 1;
  setup_request->gnb_cu_up_name_present = true;
  setup_request->gnb_cu_up_name.from_string("srs-cu-cp");

  srsran::byte_buffer buffer;
  asn1::bit_ref       bref(buffer);
  ASSERT_EQ(pdu.pack(bref), SRSASN_SUCCESS);

  // TODO: Accept byte buffer in pcap and log.
  std::vector<uint8_t> bytes{buffer.begin(), buffer.end()};
#if JSON_OUTPUT
  pcap_writer->push_pdu(bytes);
#endif

  logger.info(bytes.data(), bytes.size(), "Packed PDU ({} bytes):", bref.distance_bytes());

#if JSON_OUTPUT
  int               unpacked_len = bref.distance_bytes();
  asn1::json_writer json_writer1;
  pdu.to_json(json_writer1);
  test_logger.info(
      bytes.data(), unpacked_len, "E1AP unpacked ({} B): \n {}", unpacked_len, json_writer1.to_string().c_str());
#endif
}

TEST_F(asn1_e1ap_test, when_bearer_context_setup_request_correct_then_unpacking_successful)
{
  uint8_t rx_msg[] = {0x00, 0x08, 0x00, 0x69, 0x00, 0x00, 0x07, 0x00, 0x02, 0x00, 0x02, 0x00, 0x09, 0x00, 0x0d, 0x00,
                      0x13, 0x00, 0x00, 0x10, 0xa6, 0xae, 0x39, 0xef, 0xbe, 0x0d, 0x42, 0x4c, 0xd8, 0x5f, 0x4a, 0x9c,
                      0x3a, 0xee, 0x04, 0x14, 0x00, 0x0e, 0x00, 0x05, 0x30, 0x3b, 0x9a, 0xca, 0x00, 0x00, 0x3a, 0x40,
                      0x03, 0x02, 0xf8, 0x99, 0x00, 0x17, 0x00, 0x01, 0x40, 0x00, 0x0f, 0x00, 0x2a, 0x40, 0x00, 0x01,
                      0x00, 0x2a, 0x00, 0x23, 0x00, 0x40, 0x01, 0x00, 0x02, 0x12, 0x30, 0x05, 0xf5, 0xe1, 0x00, 0x01,
                      0xf0, 0xac, 0x15, 0x04, 0x86, 0x00, 0x00, 0x00, 0x36, 0x00, 0x03, 0x01, 0x30, 0x0a, 0x20, 0xef,
                      0x00, 0x00, 0x00, 0x80, 0x00, 0x09, 0x7a, 0x00, 0x4d, 0x40, 0x02, 0x00, 0x00};
  srsran::byte_buffer rx_pdu = byte_buffer::create(rx_msg).value();

#if JSON_OUTPUT
  pcap_writer->push_pdu(rx_msg);
#endif

  asn1::cbit_ref         bref{rx_pdu};
  asn1::e1ap::e1ap_pdu_c pdu;

  ASSERT_EQ(pdu.unpack(bref), SRSASN_SUCCESS);
  ASSERT_EQ(pdu.init_msg().proc_code, ASN1_E1AP_ID_BEARER_CONTEXT_SETUP);
  ASSERT_EQ(pdu.init_msg().value.type(),
            asn1::e1ap::e1ap_elem_procs_o::init_msg_c::types_opts::bearer_context_setup_request);
  ASSERT_EQ(test_pack_unpack_consistency(pdu), SRSASN_SUCCESS);

  // Get the message.
  const auto& msg = pdu.init_msg().value.bearer_context_setup_request();

  ASSERT_TRUE(msg->gnb_du_id_present);
  ASSERT_EQ(0, msg->gnb_du_id);

  // Check the SystemBearerContextSetupRequest.
  ASSERT_EQ(msg->sys_bearer_context_setup_request.type().value,
            asn1::e1ap::sys_bearer_context_setup_request_c::types_opts::options::ng_ran_bearer_context_setup_request);

  const auto& bearer_cont = msg->sys_bearer_context_setup_request.ng_ran_bearer_context_setup_request();
  ASSERT_EQ(bearer_cont.size(), 1);
  for (const auto& item : bearer_cont) {
    const auto& bearer = item.value();
    ASSERT_EQ(bearer.type(),
              asn1::e1ap::ng_ran_bearer_context_setup_request_o::value_c::types_opts::pdu_session_res_to_setup_list);
  }

  // Get session list.
  const auto& session_list = bearer_cont[0].value().pdu_session_res_to_setup_list();
  ASSERT_EQ(1, session_list.size());

  // Get first session item and check basic fields.
  const auto& session_item1 = session_list[0];
  ASSERT_EQ(session_item1.pdu_session_id, 1);
  ASSERT_EQ(session_item1.pdu_session_type, asn1::e1ap::pdu_session_type_opts::ipv4);

#if JSON_OUTPUT
  int               unpacked_len = bref.distance_bytes();
  asn1::json_writer json_writer1;
  pdu.to_json(json_writer1);
  test_logger.info(
      rx_msg, unpacked_len, "E1AP PDU unpacked ({} B): \n {}", unpacked_len, json_writer1.to_string().c_str());

  asn1::json_writer json_writer2;
  session_item1.to_json(json_writer2);
  test_logger.info("PDU session item unpacked: \n {}", json_writer2.to_string().c_str());
#endif
}

TEST_F(asn1_e1ap_test, when_bearer_context_setup_response_correct_then_unpacking_successful)
{
  uint8_t rx_msg[] = {0x20, 0x08, 0x00, 0x37, 0x00, 0x00, 0x03, 0x00, 0x02, 0x00, 0x02, 0x00, 0x09, 0x00, 0x03,
                      0x00, 0x03, 0x40, 0x02, 0x80, 0x00, 0x10, 0x40, 0x23, 0x40, 0x00, 0x01, 0x00, 0x2e, 0x40,
                      0x1c, 0x00, 0x00, 0x01, 0x01, 0xf0, 0xac, 0x15, 0x06, 0x09, 0x00, 0x00, 0x02, 0x83, 0x00,
                      0x06, 0x00, 0x1f, 0xac, 0x15, 0x06, 0x09, 0x80, 0x00, 0x02, 0x83, 0x00, 0x00, 0x80};
  srsran::byte_buffer rx_pdu = byte_buffer::create(rx_msg).value();

#if JSON_OUTPUT
  pcap_writer->push_pdu(rx_msg);
#endif

  asn1::cbit_ref         bref{rx_pdu};
  asn1::e1ap::e1ap_pdu_c pdu;

  ASSERT_EQ(pdu.unpack(bref), SRSASN_SUCCESS);
  ASSERT_EQ(pdu.init_msg().proc_code, ASN1_E1AP_ID_BEARER_CONTEXT_SETUP);
  ASSERT_EQ(pdu.init_msg().value.type(),
            asn1::e1ap::e1ap_elem_procs_o::successful_outcome_c::types_opts::bearer_context_setup_resp);
  ASSERT_EQ(test_pack_unpack_consistency(pdu), SRSASN_SUCCESS);

  // Get the message.
  const auto& msg = pdu.successful_outcome().value.bearer_context_setup_resp();

  // Check IDs.
  ASSERT_EQ(msg->gnb_cu_cp_ue_e1ap_id, 9);
  ASSERT_EQ(msg->gnb_cu_up_ue_e1ap_id, 640);

  // Check the SystemBearerContextSetupResponse.
  ASSERT_EQ(msg->sys_bearer_context_setup_resp.type().value,
            asn1::e1ap::sys_bearer_context_setup_resp_c::types_opts::options::ng_ran_bearer_context_setup_resp);

  const auto& bearer_cont = msg->sys_bearer_context_setup_resp.ng_ran_bearer_context_setup_resp();

  ASSERT_FALSE(bearer_cont.pdu_session_res_failed_list_present);
  ASSERT_EQ(bearer_cont.pdu_session_res_setup_list.size(), 1);

  // Get first resource setup list item.
  for (const auto& item : bearer_cont.pdu_session_res_setup_list) {
    ASSERT_EQ(item.pdu_session_id, 1);
  }

  // TODO: unpack and check GTPu tunnel and DRB setup list

#if JSON_OUTPUT
  int               unpacked_len = bref.distance_bytes();
  asn1::json_writer json_writer1;
  pdu.to_json(json_writer1);
  test_logger.info(
      rx_msg, unpacked_len, "E1AP PDU unpacked ({} B): \n {}", unpacked_len, json_writer1.to_string().c_str());
#endif
}

#if defined(SRSRAN_USE_ZIG_PROTO)
namespace {

std::vector<uint8_t> e1ap_bytes(const srsran::byte_buffer& buf)
{
  return std::vector<uint8_t>(buf.begin(), buf.end());
}

void set_e1ap_cause(asn1::e1ap::cause_c& cause, uint32_t choice, uint32_t value)
{
  switch (choice) {
    case 0:
      cause.set_radio_network() = static_cast<asn1::e1ap::cause_radio_network_opts::options>(value);
      break;
    case 1:
      cause.set_transport() = static_cast<asn1::e1ap::cause_transport_opts::options>(value);
      break;
    case 2:
      cause.set_protocol() = static_cast<asn1::e1ap::cause_protocol_opts::options>(value);
      break;
    case 3:
      cause.set_misc() = static_cast<asn1::e1ap::cause_misc_opts::options>(value);
      break;
    default:
      FAIL() << "unsupported choice " << choice;
  }
}

uint32_t e1ap_cause_value(const asn1::e1ap::cause_c& cause)
{
  switch (cause.type()) {
    case asn1::e1ap::cause_c::types_opts::radio_network:
      return static_cast<uint32_t>(cause.radio_network().value);
    case asn1::e1ap::cause_c::types_opts::transport:
      return static_cast<uint32_t>(cause.transport().value);
    case asn1::e1ap::cause_c::types_opts::protocol:
      return static_cast<uint32_t>(cause.protocol().value);
    case asn1::e1ap::cause_c::types_opts::misc:
      return static_cast<uint32_t>(cause.misc().value);
    default:
      return 0xffffffffU;
  }
}

} // namespace

TEST(asn1_e1ap_schema_codec_pilot_test, e1ap_cause_wrapper_uses_generated_zig_schema_codec)
{
  const std::vector<std::pair<uint32_t, uint32_t>> cases = {
      {0, 0}, {0, 24}, {0, 25}, {0, 39}, {1, 0}, {1, 1}, {1, 2}, {2, 0}, {2, 6}, {3, 0}, {3, 4},
  };
  for (const auto& [choice, value] : cases) {
    asn1::e1ap::cause_c cause;
    set_e1ap_cause(cause, choice, value);
    srsran::byte_buffer fallback_bytes;
    {
      asn1::bit_ref wref(fallback_bytes);
      ASSERT_EQ(cause.pack(wref), asn1::SRSASN_SUCCESS);
    }
    srsran::byte_buffer schema_bytes;
    const auto before_pack = asn1::e1ap::e1ap_cause_schema_backend_calls();
    {
      asn1::zig_codec_scope scope;
      asn1::bit_ref          wref(schema_bytes);
      ASSERT_EQ(cause.pack(wref), asn1::SRSASN_SUCCESS);
    }
    EXPECT_GT(asn1::e1ap::e1ap_cause_schema_backend_calls(), before_pack);
    EXPECT_EQ(e1ap_bytes(schema_bytes), e1ap_bytes(fallback_bytes));

    asn1::e1ap::cause_c decoded;
    const auto before_unpack = asn1::e1ap::e1ap_cause_schema_backend_calls();
    {
      asn1::zig_codec_scope   scope;
      srsran::byte_buffer_view view = schema_bytes;
      asn1::cbit_ref           rref(view);
      ASSERT_EQ(decoded.unpack(rref), asn1::SRSASN_SUCCESS);
    }
    EXPECT_GT(asn1::e1ap::e1ap_cause_schema_backend_calls(), before_unpack);
    EXPECT_EQ(static_cast<uint32_t>(decoded.type()), choice);
    EXPECT_EQ(e1ap_cause_value(decoded), value);
  }
}

TEST(asn1_e1ap_schema_codec_pilot_test, e1ap_cause_wrapper_preserves_choice_extension_fallback)
{
  asn1::e1ap::cause_c cause;
  cause.set_choice_ext();
  srsran::byte_buffer fallback_bytes;
  asn1::bit_ref        wref(fallback_bytes);
  const auto           fallback_rc = cause.pack(wref);
  srsran::byte_buffer  schema_bytes;
  const auto before = asn1::e1ap::e1ap_cause_schema_backend_calls();
  {
    asn1::zig_codec_scope scope;
    asn1::bit_ref         swref(schema_bytes);
    EXPECT_EQ(cause.pack(swref), fallback_rc);
  }
  EXPECT_EQ(asn1::e1ap::e1ap_cause_schema_backend_calls(), before);
}
#endif

#if defined(SRSRAN_USE_ZIG_PROTO)
TEST(asn1_e1ap_schema_codec_pilot_test, e1ap_drb_failed_item_wrapper_uses_generated_nested_schema_codec)
{
  struct case_t {
    bool     ext;
    uint32_t drb_id;
    uint32_t choice;
    uint32_t value;
    uint32_t prefix_bits;
  };
  const std::vector<case_t> cases = {
      {false, 1, 0, 0, 0}, {false, 32, 0, 24, 0}, {true, 15, 0, 39, 0},
      {false, 7, 1, 2, 0}, {false, 8, 2, 6, 3}, {true, 9, 3, 4, 5},
  };
  for (const auto& c : cases) {
    asn1::e1ap::drb_failed_item_ng_ran_s src;
    src.ext = c.ext;
    src.ie_exts_present = false;
    src.drb_id = static_cast<uint8_t>(c.drb_id);
    set_e1ap_cause(src.cause, c.choice, c.value);

    auto encode = [&](bool use_zig) {
      srsran::byte_buffer buf;
      asn1::bit_ref        wref(buf);
      if (c.prefix_bits != 0) {
        EXPECT_EQ(wref.pack(0x5, c.prefix_bits), asn1::SRSASN_SUCCESS);
      }
      std::optional<asn1::zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      EXPECT_EQ(src.pack(wref), asn1::SRSASN_SUCCESS);
      return e1ap_bytes(buf);
    };
    const auto fallback_bytes = encode(false);
    const auto before_pack = asn1::e1ap::e1ap_drb_failed_item_schema_backend_calls();
    const auto schema_bytes = encode(true);
    EXPECT_GT(asn1::e1ap::e1ap_drb_failed_item_schema_backend_calls(), before_pack);
    EXPECT_EQ(schema_bytes, fallback_bytes);

    auto decode = [&](bool use_zig) {
      auto buf = srsran::byte_buffer::create(fallback_bytes).value();
      asn1::cbit_ref rref(buf);
      if (c.prefix_bits != 0) {
        uint64_t prefix = 0;
        EXPECT_EQ(rref.unpack(prefix, c.prefix_bits), asn1::SRSASN_SUCCESS);
        EXPECT_EQ(prefix, 0x5U);
      }
      asn1::e1ap::drb_failed_item_ng_ran_s out;
      std::optional<asn1::zig_codec_scope> scope;
      if (use_zig) {
        scope.emplace();
      }
      EXPECT_EQ(out.unpack(rref), asn1::SRSASN_SUCCESS);
      EXPECT_EQ(out.ext, src.ext);
      EXPECT_EQ(out.ie_exts_present, false);
      EXPECT_EQ(out.drb_id, src.drb_id);
      EXPECT_EQ(static_cast<uint32_t>(out.cause.type()), c.choice);
      EXPECT_EQ(e1ap_cause_value(out.cause), c.value);
    };
    decode(false);
    const auto before_unpack = asn1::e1ap::e1ap_drb_failed_item_schema_backend_calls();
    decode(true);
    EXPECT_GT(asn1::e1ap::e1ap_drb_failed_item_schema_backend_calls(), before_unpack);
  }
}

TEST(asn1_e1ap_schema_codec_pilot_test, e1ap_drb_failed_item_wrapper_preserves_extension_container_fallback)
{
  asn1::e1ap::drb_failed_item_ng_ran_s src;
  src.ext = false;
  src.ie_exts_present = true;
  src.drb_id = 3;
  set_e1ap_cause(src.cause, 0, 0);
  auto encode = [&](bool use_zig) {
    srsran::byte_buffer buf;
    asn1::bit_ref        wref(buf);
    std::optional<asn1::zig_codec_scope> scope;
    if (use_zig) {
      scope.emplace();
    }
    EXPECT_EQ(src.pack(wref), asn1::SRSASN_SUCCESS);
    return e1ap_bytes(buf);
  };
  const auto before = asn1::e1ap::e1ap_drb_failed_item_schema_backend_calls();
  EXPECT_EQ(encode(true), encode(false));
  EXPECT_EQ(asn1::e1ap::e1ap_drb_failed_item_schema_backend_calls(), before);
}

TEST(asn1_e1ap_schema_codec_pilot_test, e1ap_generated_cpp_adapter_flat_abi_roundtrip)
{
  uint8_t  cause_buf[8] = {};
  uint32_t cause_len    = 0;
  ASSERT_EQ(srsran::asn1_schema_adapters::pack_e1ap_cause(cause_buf, sizeof(cause_buf), 0, 24, &cause_len), 0);
  uint32_t choice = 99;
  uint32_t value  = 99;
  ASSERT_EQ(srsran::asn1_schema_adapters::unpack_e1ap_cause(cause_buf, cause_len, &choice, &value), 0);
  EXPECT_EQ(choice, 0U);
  EXPECT_EQ(value, 24U);

  uint8_t  item_buf[8] = {};
  uint32_t item_len    = 0;
  ASSERT_EQ(srsran::asn1_schema_adapters::pack_e1ap_drb_failed_item_ng_ran(
                item_buf, sizeof(item_buf), 1, 0, 7, 1, 2, &item_len),
            0);
  uint32_t ext     = 0;
  uint32_t present = 1;
  int64_t  drb_id  = 0;
  choice           = 99;
  value            = 99;
  ASSERT_EQ(srsran::asn1_schema_adapters::unpack_e1ap_drb_failed_item_ng_ran(
                item_buf, item_len, &ext, &present, &drb_id, &choice, &value),
            0);
  EXPECT_EQ(ext, 1U);
  EXPECT_EQ(present, 0U);
  EXPECT_EQ(drb_id, 7);
  EXPECT_EQ(choice, 1U);
  EXPECT_EQ(value, 2U);
}

TEST(asn1_e1ap_schema_codec_pilot_test, chunked_schema_bit_io_matches_msb_boundaries)
{
  const std::vector<uint8_t> src = {0x12, 0x34, 0x56, 0x78, 0x9a, 0xbc, 0xde, 0xf0, 0x5a, 0xa5, 0x3c, 0xc3};
  for (uint32_t prefix : {0U, 1U, 3U, 7U}) {
    for (uint32_t src_off : {0U, 1U, 5U, 7U}) {
      for (uint32_t nbits : {1U, 7U, 13U, 32U, 33U, 60U, 70U}) {
        srsran::byte_buffer buf;
        asn1::bit_ref        wref(buf);
        if (prefix != 0) {
          ASSERT_EQ(wref.pack(0x5, prefix), asn1::SRSASN_SUCCESS);
        }
        ASSERT_EQ(asn1::schema_codec_io::pack_bits(wref, src.data(), nbits, src_off), asn1::SRSASN_SUCCESS);
        auto bytes = e1ap_bytes(buf);
        auto view_buf = srsran::byte_buffer::create(bytes).value();
        asn1::cbit_ref rref(view_buf);
        if (prefix != 0) {
          uint64_t got_prefix = 0;
          ASSERT_EQ(rref.unpack(got_prefix, prefix), asn1::SRSASN_SUCCESS);
          ASSERT_EQ(got_prefix, 0x5U & ((1U << prefix) - 1U));
        }
        std::vector<uint8_t> out(16, 0xa5);
        ASSERT_EQ(asn1::schema_codec_io::unpack_bits(rref, out.data(), nbits, 4U), asn1::SRSASN_SUCCESS);
        for (uint32_t i = 0; i != nbits;) {
          const uint32_t chunk = (nbits - i) > 32U ? 32U : (nbits - i);
          EXPECT_EQ(asn1::schema_codec_io::read_bits_msb(src.data(), src_off + i, chunk),
                    asn1::schema_codec_io::read_bits_msb(out.data(), 4U + i, chunk));
          i += chunk;
        }
        ASSERT_EQ(asn1::schema_codec_io::read_bits_msb(out.data(), 0U, 4U), 0xaU);
      }
    }
  }
}

TEST(asn1_e1ap_schema_codec_pilot_test, selftest_variable_and_seqof_adapters_match_cpp_bitstream)
{
  // Variable bounded/unbounded OCTET STRING.
  {
    uint8_t          packet[64] = {};
    uint32_t         packet_len = 0;
    const uint8_t    payload[3] = {0xaa, 0xbb, 0xcc};
    const uint8_t    raw[1]     = {0x5a};
    ASSERT_EQ(srsran::asn1_schema_adapters::pack_selftest_var_octs(
                  packet, sizeof(packet), 1, payload, 3, raw, 1, &packet_len),
              0);
    srsran::byte_buffer cpp_buf;
    asn1::bit_ref       wref(cpp_buf);
    wref.pack(1, 1);
    asn1::bounded_octstring<1, 16, true> cpp_payload;
    cpp_payload.from_string("aabbcc");
    cpp_payload.pack(wref);
    asn1::unbounded_octstring<true> cpp_raw;
    cpp_raw.from_string("5a");
    cpp_raw.pack(wref);
    EXPECT_EQ(std::vector<uint8_t>(packet, packet + packet_len), e1ap_bytes(cpp_buf));

    auto        zbuf = srsran::byte_buffer::create(std::vector<uint8_t>(packet, packet + packet_len)).value();
    asn1::cbit_ref rref(zbuf);
    uint64_t      ext = 0;
    ASSERT_EQ(rref.unpack(ext, 1), asn1::SRSASN_SUCCESS);
    EXPECT_EQ(ext, 1U);
    asn1::bounded_octstring<1, 16, true> cpp_payload_out;
    ASSERT_EQ(cpp_payload_out.unpack(rref), asn1::SRSASN_SUCCESS);
    EXPECT_EQ(cpp_payload_out.to_string(), "aabbcc");
    asn1::unbounded_octstring<true> cpp_raw_out;
    ASSERT_EQ(cpp_raw_out.unpack(rref), asn1::SRSASN_SUCCESS);
    EXPECT_EQ(cpp_raw_out.to_string(), "5a");
  }

  // Variable bounded unaligned/aligned BIT STRING with field extension bit.
  {
    uint8_t packet[64] = {};
    uint32_t         packet_len = 0;
    asn1::bounded_bitstring<1, 24, false, false> bits;
    bits.from_string("0101010011");
    asn1::bounded_bitstring<1, 160, true, true> bits_aligned;
    bits_aligned.from_string("101010110011");
    ASSERT_EQ(srsran::asn1_schema_adapters::pack_selftest_var_bits(
                  packet,
                  sizeof(packet),
                  0,
                  bits.data(),
                  bits.length(),
                  bits_aligned.data(),
                  bits_aligned.length(),
                  &packet_len),
              0);
    srsran::byte_buffer cpp_buf;
    asn1::bit_ref       wref(cpp_buf);
    wref.pack(0, 1);
    bits.pack(wref);
    bits_aligned.pack(wref);
    EXPECT_EQ(std::vector<uint8_t>(packet, packet + packet_len), e1ap_bytes(cpp_buf));

    auto        zbuf = srsran::byte_buffer::create(std::vector<uint8_t>(packet, packet + packet_len)).value();
    asn1::cbit_ref rref(zbuf);
    uint64_t      ext = 0;
    ASSERT_EQ(rref.unpack(ext, 1), asn1::SRSASN_SUCCESS);
    asn1::bounded_bitstring<1, 24, false, false> bits_out;
    ASSERT_EQ(bits_out.unpack(rref), asn1::SRSASN_SUCCESS);
    EXPECT_EQ(bits_out.to_string(), "0101010011");
    asn1::bounded_bitstring<1, 160, true, true> bits_aligned_out;
    ASSERT_EQ(bits_aligned_out.unpack(rref), asn1::SRSASN_SUCCESS);
    EXPECT_EQ(bits_aligned_out.to_string(), "101010110011");
  }

  // SEQUENCE OF constrained INTEGER and SEQUENCE OF nested Cause schema.
  {
    uint8_t packet[64] = {};
    uint32_t         packet_len = 0;
    const int64_t    ids[3]     = {0, 5, 63};
    const uint32_t   choices[2] = {0, 2};
    const uint32_t   values[2]  = {24, 6};
    ASSERT_EQ(srsran::asn1_schema_adapters::pack_selftest_seqof(
                  packet, sizeof(packet), 1, ids, 3, choices, values, 2, &packet_len),
              0);
    srsran::byte_buffer cpp_buf;
    asn1::bit_ref       wref(cpp_buf);
    wref.pack(1, 1);
    asn1::pack_length(wref, (uint32_t)3, (uint32_t)0, (uint32_t)4, false);
    for (int64_t id : ids) {
      ASSERT_EQ(asn1::pack_integer(wref, (uint8_t)id, (uint8_t)0, (uint8_t)63, false, false), asn1::SRSASN_SUCCESS);
    }
    asn1::dyn_array<asn1::e1ap::cause_c> causes;
    causes.resize(2);
    set_e1ap_cause(causes[0], choices[0], values[0]);
    set_e1ap_cause(causes[1], choices[1], values[1]);
    ASSERT_EQ(asn1::pack_dyn_seq_of(wref, causes, (uint32_t)0, (uint32_t)2, false), asn1::SRSASN_SUCCESS);
    EXPECT_EQ(std::vector<uint8_t>(packet, packet + packet_len), e1ap_bytes(cpp_buf));

    auto        zbuf = srsran::byte_buffer::create(std::vector<uint8_t>(packet, packet + packet_len)).value();
    asn1::cbit_ref rref(zbuf);
    uint64_t      ext = 0;
    ASSERT_EQ(rref.unpack(ext, 1), asn1::SRSASN_SUCCESS);
    uint32_t count = 0;
    ASSERT_EQ(asn1::unpack_length(count, rref, (uint32_t)0, (uint32_t)4, false), asn1::SRSASN_SUCCESS);
    EXPECT_EQ(count, 3U);
    for (int64_t expected : ids) {
      uint8_t got = 0;
      ASSERT_EQ(asn1::unpack_integer(got, rref, (uint8_t)0, (uint8_t)63, false, false), asn1::SRSASN_SUCCESS);
      EXPECT_EQ(got, expected);
    }
    asn1::dyn_array<asn1::e1ap::cause_c> causes_out;
    ASSERT_EQ(asn1::unpack_dyn_seq_of(causes_out, rref, (uint32_t)0, (uint32_t)2, false), asn1::SRSASN_SUCCESS);
    ASSERT_EQ(causes_out.size(), 2U);
    EXPECT_EQ(static_cast<uint32_t>(causes_out[0].type()), choices[0]);
    EXPECT_EQ(e1ap_cause_value(causes_out[0]), values[0]);
    EXPECT_EQ(static_cast<uint32_t>(causes_out[1].type()), choices[1]);
    EXPECT_EQ(e1ap_cause_value(causes_out[1]), values[1]);
  }
}

TEST(asn1_e1ap_schema_codec_pilot_test, selftest_multilevel_nested_sequence_matches_cpp_bitstream)
{
  uint8_t  packet[16] = {};
  uint32_t packet_len = 0;
  ASSERT_EQ(srsran::asn1_schema_adapters::pack_selftest_nested_root(
                packet, sizeof(packet), 1, 0, 9, 5, 2, &packet_len),
            0);
  srsran::byte_buffer cpp_buf;
  asn1::bit_ref       wref(cpp_buf);
  wref.pack(1, 1); // mid extension bit
  wref.pack(0, 1); // leaf extension bit
  asn1::pack_integer(wref, (uint8_t)9, (uint8_t)0, (uint8_t)15, false, false);
  asn1::pack_integer(wref, (uint8_t)5, (uint8_t)0, (uint8_t)7, false, false);
  asn1::pack_integer(wref, (uint8_t)2, (uint8_t)0, (uint8_t)3, false, false);
  EXPECT_EQ(std::vector<uint8_t>(packet, packet + packet_len), e1ap_bytes(cpp_buf));

  auto        zbuf = srsran::byte_buffer::create(std::vector<uint8_t>(packet, packet + packet_len)).value();
  asn1::cbit_ref rref(zbuf);
  uint64_t      bit = 0;
  ASSERT_EQ(rref.unpack(bit, 1), asn1::SRSASN_SUCCESS);
  EXPECT_EQ(bit, 1U);
  ASSERT_EQ(rref.unpack(bit, 1), asn1::SRSASN_SUCCESS);
  EXPECT_EQ(bit, 0U);
  uint8_t id = 0;
  uint8_t tag = 0;
  uint8_t trailer = 0;
  ASSERT_EQ(asn1::unpack_integer(id, rref, (uint8_t)0, (uint8_t)15, false, false), asn1::SRSASN_SUCCESS);
  ASSERT_EQ(asn1::unpack_integer(tag, rref, (uint8_t)0, (uint8_t)7, false, false), asn1::SRSASN_SUCCESS);
  ASSERT_EQ(asn1::unpack_integer(trailer, rref, (uint8_t)0, (uint8_t)3, false, false), asn1::SRSASN_SUCCESS);
  EXPECT_EQ(id, 9U);
  EXPECT_EQ(tag, 5U);
  EXPECT_EQ(trailer, 2U);
}
#endif
