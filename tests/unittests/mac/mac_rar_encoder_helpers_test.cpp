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

#include "lib/mac/mac_dl/rar_pdu_assembler.h"
#include "srsran/ran/slot_pdu_capacity_constants.h"
#include "srsran/scheduler/result/pdsch_info.h"
#include "srsran/support/memory_pool/ring_buffer_pool.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(MacRarEncoderHelpersTest, encodes_single_grant_bytes)
{
  static constexpr size_t MAX_RAR_GRANT_SIZE = 64;
  ticking_ring_buffer_pool pdu_pool(MAX_DL_PDUS_PER_SLOT * MAX_GRANTS_PER_RAR * MAX_RAR_GRANT_SIZE, 1, 10240);
  rar_pdu_assembler assembler(pdu_pool);

  rar_information rar{};
  rar.pdsch_cfg.codewords.resize(1);
  rar.pdsch_cfg.codewords[0].tb_size_bytes = 8;
  rar.grants.resize(1);
  rar_ul_grant& grant         = rar.grants[0];
  grant.rapid                 = 0x2A;
  grant.temp_crnti            = to_rnti(0x1234);
  grant.ta                    = 0x123;
  grant.freq_hop_flag         = true;
  grant.time_resource_assignment = 5;
  grant.freq_resource_assignment = 0x2ABC;
  grant.mcs                   = 7;
  grant.tpc                   = 3;
  grant.csi_req               = true;

  span<const uint8_t> encoded = assembler.encode_rar_pdu(rar);
  const uint8_t       expected[] = {0x6A, 0x09, 0x1E, 0xAB, 0xC5, 0x77, 0x12, 0x34};
  ASSERT_EQ(encoded.size(), 8U);
  for (unsigned i = 0; i != 8; ++i) {
    EXPECT_EQ(encoded[i], expected[i]) << "byte " << i;
  }
}

TEST(MacRarEncoderHelpersTest, sets_extension_bit_and_pads_zeroes)
{
  static constexpr size_t MAX_RAR_GRANT_SIZE = 64;
  ticking_ring_buffer_pool pdu_pool(MAX_DL_PDUS_PER_SLOT * MAX_GRANTS_PER_RAR * MAX_RAR_GRANT_SIZE, 1, 10240);
  rar_pdu_assembler assembler(pdu_pool);

  rar_information rar{};
  rar.pdsch_cfg.codewords.resize(1);
  rar.pdsch_cfg.codewords[0].tb_size_bytes = 20;
  rar.grants.resize(2);
  rar.grants[0].rapid = 1;
  rar.grants[0].temp_crnti = to_rnti(0x0102);
  rar.grants[0].ta = 0x41;
  rar.grants[0].time_resource_assignment = 2;
  rar.grants[0].freq_resource_assignment = 0x1001;
  rar.grants[0].mcs = 3;
  rar.grants[0].tpc = 1;
  rar.grants[1].rapid = 2;
  rar.grants[1].temp_crnti = to_rnti(0x0304);
  rar.grants[1].ta = 0x42;
  rar.grants[1].time_resource_assignment = 4;
  rar.grants[1].freq_resource_assignment = 0x2002;
  rar.grants[1].mcs = 5;
  rar.grants[1].tpc = 2;

  span<const uint8_t> encoded = assembler.encode_rar_pdu(rar);
  ASSERT_EQ(encoded.size(), 20U);
  EXPECT_NE(encoded[0] & 0x80U, 0U);
  EXPECT_EQ(encoded[0] & 0x3fU, 1U);
  EXPECT_EQ(encoded[8] & 0x80U, 0U);
  EXPECT_EQ(encoded[8] & 0x3fU, 2U);
  for (unsigned i = 16; i != 20; ++i) {
    EXPECT_EQ(encoded[i], 0U);
  }
}
