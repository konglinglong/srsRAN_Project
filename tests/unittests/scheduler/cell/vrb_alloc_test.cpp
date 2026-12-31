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

#include "srsran/scheduler/result/vrb_alloc.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(VrbAllocTest, converts_selected_rbgs_to_prbs)
{
  rbg_bitmap rbgs(13);
  rbgs.set(1);
  rbgs.set(3);
  prb_bitmap prbs = convert_rbgs_to_prbs(rbgs, crb_interval{0, 52}, nominal_rbg_size::P4);
  EXPECT_EQ(prbs.size(), 52U);
  EXPECT_EQ(prbs.count(), 8U);
  for (unsigned i = 4; i < 8; ++i) {
    EXPECT_TRUE(prbs.test(i));
  }
  for (unsigned i = 12; i < 16; ++i) {
    EXPECT_TRUE(prbs.test(i));
  }
  EXPECT_FALSE(prbs.test(0));
  EXPECT_FALSE(prbs.test(8));
}

TEST(VrbAllocTest, handles_first_and_last_rbg_with_full_bwp)
{
  rbg_bitmap rbgs(18);
  rbgs.set(0);
  rbgs.set(17);
  prb_bitmap prbs = convert_rbgs_to_prbs(rbgs, crb_interval{0, 275}, nominal_rbg_size::P16);
  EXPECT_EQ(prbs.size(), 275U);
  EXPECT_EQ(prbs.count(), 19U);
  for (unsigned i = 0; i < 16; ++i) {
    EXPECT_TRUE(prbs.test(i));
  }
  for (unsigned i = 272; i < 275; ++i) {
    EXPECT_TRUE(prbs.test(i));
  }
  EXPECT_FALSE(prbs.test(16));
  EXPECT_FALSE(prbs.test(271));
}
