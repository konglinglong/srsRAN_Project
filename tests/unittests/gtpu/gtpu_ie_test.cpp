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

#include "lib/gtpu/gtpu_pdu.h"
#include "gtpu_test_shared.h"
#include <gtest/gtest.h>
#include <variant>

using namespace srsran;

class gtpu_ie_test : public ::testing::Test
{
protected:
  void SetUp() override
  {
    srslog::init();
    gtpu_logger.set_level(srslog::basic_levels::debug);
  }

  void TearDown() override { srslog::flush(); }

  srslog::basic_logger& gtpu_logger = srslog::fetch_basic_logger("GTPU", false);
  gtpu_tunnel_logger    logger{"GTPU", {srs_cu_up::ue_index_t{}, gtpu_teid_t{1}, "DL"}};
};

TEST_F(gtpu_ie_test, recovery_and_private_extension)
{
  byte_buffer buf;
  gtpu_ie_recovery recovery{};
  recovery.restart_counter = 0;
  EXPECT_TRUE(gtpu_write_ie_recovery(buf, recovery, logger));
  const uint8_t expected_recovery[] = {0x0e, 0x00};
  EXPECT_EQ(buf, byte_buffer::create(expected_recovery).value());

  buf.clear();
  gtpu_ie_private_extension ext{};
  ext.extension_identifier = 0x1234;
  ext.extension_value.push_back(0xab);
  EXPECT_TRUE(gtpu_write_ie_private_extension(buf, ext, logger));
  const uint8_t expected_ext[] = {0xff, 0x00, 0x03, 0x12, 0x34, 0xab};
  EXPECT_EQ(buf, byte_buffer::create(expected_ext).value());
}

TEST_F(gtpu_ie_test, read_teid)
{
  const uint8_t bytes[] = {0x30, 0xff, 0x00, 0x00, 0x01, 0x02, 0x03, 0x04};
  byte_buffer   buf     = byte_buffer::create(bytes).value();
  uint32_t      teid    = 0;
  EXPECT_TRUE(gtpu_read_teid(teid, buf, gtpu_logger));
  EXPECT_EQ(teid, 0x01020304U);

  byte_buffer short_buf = byte_buffer::create(span<const uint8_t>(bytes, 7)).value();
  EXPECT_FALSE(gtpu_read_teid(teid, short_buf, gtpu_logger));
}

TEST_F(gtpu_ie_test, error_indication_v4)
{
  const uint8_t payload[] = {0x10, 0x01, 0x02, 0x03, 0x04, 0x85, 0x00, 0x04, 0x0a, 0x35, 0x01, 0x02};
  byte_buffer   buf       = byte_buffer::create(payload).value();
  gtpu_msg_error_indication err{};
  EXPECT_TRUE(gtpu_read_msg_error_indication(err, buf, gtpu_logger));
  EXPECT_EQ(err.teid_i.teid_i, 0x01020304U);
  ASSERT_TRUE(std::holds_alternative<gtpu_ie_gtpu_peer_address::ipv4_addr_t>(err.gtpu_peer_address.gtpu_peer_address));
  const auto& addr = std::get<gtpu_ie_gtpu_peer_address::ipv4_addr_t>(err.gtpu_peer_address.gtpu_peer_address);
  EXPECT_EQ(addr[0], 0x0a);
  EXPECT_EQ(addr[1], 0x35);
  EXPECT_EQ(addr[2], 0x01);
  EXPECT_EQ(addr[3], 0x02);
}

TEST_F(gtpu_ie_test, error_indication_invalid_type)
{
  const uint8_t payload[] = {0x11, 0x01, 0x02, 0x03, 0x04};
  byte_buffer   buf       = byte_buffer::create(payload).value();
  gtpu_msg_error_indication err{};
  EXPECT_FALSE(gtpu_read_msg_error_indication(err, buf, gtpu_logger));
}
