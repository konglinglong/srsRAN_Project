/*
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
 */

#include "lib/mac/mac_dl/dl_sch_pdu_assembler.h"
#include "srsran/mac/mac_pdu_format.h"
#include "srsran/scheduler/result/pdsch_info.h"
#include <array>
#include <gtest/gtest.h>

using namespace srsran;

TEST(MacDlSchPduHelpersTest, encodes_sdu_ce_and_padding)
{
  std::array<uint8_t, 64> bytes{};
  dl_sch_pdu              pdu(bytes);
  std::array<uint8_t, 5>  payload = {0xaa, 0xbb, 0xcc, 0xdd, 0xee};

  EXPECT_EQ(pdu.add_sdu(LCID_SRB1, span<uint8_t>(payload)), 7U);
  EXPECT_EQ(pdu.nof_bytes(), 7U);
  EXPECT_EQ(bytes[0], 0x01U);
  EXPECT_EQ(bytes[1], 0x05U);
  EXPECT_EQ(bytes[2], 0xaaU);

  std::array<uint8_t, 6> conres = {1, 2, 3, 4, 5, 6};
  pdu.add_ue_con_res_id(conres);
  EXPECT_EQ(pdu.nof_bytes(), 14U);
  EXPECT_EQ(bytes[7], 0x3eU);

  ta_cmd_ce_payload ta{time_alignment_group::id_t{0x80}, 0x2aU};
  pdu.add_tag_cmd(ta);
  EXPECT_EQ(pdu.nof_bytes(), 16U);
  EXPECT_EQ(bytes[14], 0x3dU);
  EXPECT_EQ(bytes[15], 0xaaU);

  pdu.add_padding(4);
  EXPECT_EQ(pdu.nof_bytes(), 20U);
  EXPECT_EQ(bytes[16], 0x3fU);
  EXPECT_EQ(bytes[17], 0x00U);
  EXPECT_EQ(bytes[18], 0x00U);
  EXPECT_EQ(bytes[19], 0x00U);
}

TEST(MacDlSchPduHelpersTest, shifts_sdu_when_actual_length_shortens_subheader)
{
  std::array<uint8_t, 128> bytes{};
  dl_sch_pdu              pdu(bytes);
  auto                    enc = pdu.get_sdu_encoder(LCID_SRB1, 300);
  ASSERT_TRUE(enc.valid());
  auto sdu_buf = enc.sdu_buffer();
  ASSERT_GE(sdu_buf.size(), 5U);
  const uint8_t payload[5] = {0x10, 0x20, 0x30, 0x40, 0x50};
  std::copy(payload, payload + 5, sdu_buf.begin());

  EXPECT_EQ(enc.encode_sdu(5), 7U);
  EXPECT_EQ(pdu.nof_bytes(), 7U);
  EXPECT_EQ(bytes[0], 0x01U);
  EXPECT_EQ(bytes[1], 0x05U);
  EXPECT_EQ(bytes[2], 0x10U);
  EXPECT_EQ(bytes[6], 0x50U);
}

TEST(MacDlSchPduHelpersTest, reports_invalid_opportunity)
{
  std::array<uint8_t, 4> bytes{};
  dl_sch_pdu             pdu(bytes);
  EXPECT_FALSE(pdu.get_sdu_encoder(LCID_SRB1, 10).valid());
  EXPECT_FALSE(pdu.get_sdu_encoder(LCID_SRB1, 0).valid());
}
