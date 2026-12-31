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

#include "srsran/ran/ssb/pbch_mib_pack.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(pbch_mib_pack_test, timing_pack)
{
  EXPECT_EQ(pbch_timing_pack(0x2a, true, 0x20, ssb_subcarrier_offset(5), 64), 0xacU);
  EXPECT_EQ(pbch_timing_pack(0x2a, true, 0x00, ssb_subcarrier_offset(5), 8), 0xa8U);
  EXPECT_EQ(pbch_timing_pack(0x2a, true, 0x00, ssb_subcarrier_offset(0x15), 8), 0xacU);
}

TEST(pbch_mib_pack_test, mib_and_combined_pack)
{
  pbch_mib_message msg{};
  msg.sfn                  = 0x2a;
  msg.hrf                  = true;
  msg.scs_common           = subcarrier_spacing::kHz30;
  msg.subcarrier_offset    = ssb_subcarrier_offset(5);
  msg.dmrs_typeA_pos       = dmrs_typeA_position::pos2;
  msg.pdcch_config_sib1    = 0xab;
  msg.cell_barred          = false;
  msg.intrafreq_reselection = false;
  msg.ssb_block_index      = 0x20;

  EXPECT_EQ(pbch_mib_pack(msg), 0x05555E00U);
  EXPECT_EQ(pbch_mib_and_timing_pack(msg, 64), 0x05555EACU);
}
