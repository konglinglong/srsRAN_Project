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

#include "srsran/ran/pdcch/cce_to_prb_mapping.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(cce_to_prb_mapping_test, coreset0_mapping)
{
  const prb_index_list prbs = cce_to_prb_mapping_coreset0(0, 12, 2, 0, 1, 0);
  ASSERT_EQ(prbs.size(), 3U);
  EXPECT_EQ(prbs[0], 0U);
  EXPECT_EQ(prbs[1], 1U);
  EXPECT_EQ(prbs[2], 2U);

  const prb_index_list shifted = cce_to_prb_mapping_coreset0(5, 24, 2, 1, 1, 0);
  ASSERT_EQ(shifted.size(), 3U);
  EXPECT_EQ(shifted[0], 8U);
  EXPECT_EQ(shifted[1], 9U);
  EXPECT_EQ(shifted[2], 10U);
}

TEST(cce_to_prb_mapping_test, non_interleaved_mapping)
{
  freq_resource_bitmap freq_resources(pdcch_constants::MAX_NOF_FREQ_RESOURCES);
  freq_resources.set(0);
  freq_resources.set(1);
  const prb_index_list prbs = cce_to_prb_mapping_non_interleaved(10, freq_resources, 2, 2, 1);
  ASSERT_EQ(prbs.size(), 6U);
  EXPECT_EQ(prbs[0], 13U);
  EXPECT_EQ(prbs[1], 14U);
  EXPECT_EQ(prbs[2], 15U);
  EXPECT_EQ(prbs[3], 16U);
  EXPECT_EQ(prbs[4], 17U);
  EXPECT_EQ(prbs[5], 18U);
}

TEST(cce_to_prb_mapping_test, interleaved_mapping)
{
  freq_resource_bitmap freq_resources(pdcch_constants::MAX_NOF_FREQ_RESOURCES);
  freq_resources.set(0);
  freq_resources.set(1);
  const prb_index_list prbs = cce_to_prb_mapping_interleaved(10, freq_resources, 2, 6, 2, 0, 1, 1);
  ASSERT_EQ(prbs.size(), 3U);
  EXPECT_EQ(prbs[0], 16U);
  EXPECT_EQ(prbs[1], 17U);
  EXPECT_EQ(prbs[2], 18U);
}
