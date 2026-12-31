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

#include "lib/mac/mac_ul/mac_ul_sch_pdu.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(MacUlSubpduParseHelpersTest, parses_fixed_and_variable_subpdus)
{
  mac_ul_sch_subpdu subpdu;
  byte_buffer ccch = byte_buffer::create({0x34, 0x1e, 0x4f, 0xc0, 0x4f, 0xa6, 0x06}).value();
  ASSERT_TRUE(subpdu.unpack(ccch));
  EXPECT_EQ(subpdu.lcid(), lcid_ul_sch_t::CCCH_SIZE_48);
  EXPECT_EQ(subpdu.sdu_length(), 6U);
  EXPECT_EQ(subpdu.total_length(), 7U);

  byte_buffer crnti = byte_buffer::create({0x3a, 0x46, 0x01}).value();
  ASSERT_TRUE(subpdu.unpack(crnti));
  EXPECT_EQ(subpdu.lcid(), lcid_ul_sch_t::CRNTI);
  EXPECT_EQ(subpdu.sdu_length(), 2U);
  EXPECT_EQ(subpdu.total_length(), 3U);

  byte_buffer pad = byte_buffer::create({0x3f, 0x00, 0x00}).value();
  ASSERT_TRUE(subpdu.unpack(pad));
  EXPECT_EQ(subpdu.lcid(), lcid_ul_sch_t::PADDING);
  EXPECT_EQ(subpdu.sdu_length(), 2U);
  EXPECT_EQ(subpdu.total_length(), 3U);

  byte_buffer short_sdu = byte_buffer::create({0x05, 0x03, 0xaa, 0xbb, 0xcc}).value();
  ASSERT_TRUE(subpdu.unpack(short_sdu));
  EXPECT_EQ(subpdu.lcid().value(), 5U);
  EXPECT_EQ(subpdu.sdu_length(), 3U);
  EXPECT_EQ(subpdu.total_length(), 5U);
  EXPECT_EQ(subpdu.payload()[0], 0xaa);
}

TEST(MacUlSubpduParseHelpersTest, rejects_invalid_and_truncated_subpdus)
{
  mac_ul_sch_subpdu subpdu;
  byte_buffer invalid_lcid = byte_buffer::create({0x21}).value();
  EXPECT_FALSE(subpdu.unpack(invalid_lcid));

  byte_buffer bad_len = byte_buffer::create({0x05, 0x03, 0xaa}).value();
  EXPECT_FALSE(subpdu.unpack(bad_len));

  byte_buffer bad_fixed = byte_buffer::create({0x3a, 0x46}).value();
  EXPECT_FALSE(subpdu.unpack(bad_fixed));

  byte_buffer long_sdu;
  ASSERT_TRUE(long_sdu.append({0x45, 0x01, 0x02}));
  for (unsigned i = 0; i != 258; ++i) {
    ASSERT_TRUE(long_sdu.append(static_cast<uint8_t>(i)));
  }
  ASSERT_TRUE(subpdu.unpack(long_sdu));
  EXPECT_EQ(subpdu.lcid().value(), 5U);
  EXPECT_EQ(subpdu.sdu_length(), 258U);
  EXPECT_EQ(subpdu.total_length(), 261U);
}
