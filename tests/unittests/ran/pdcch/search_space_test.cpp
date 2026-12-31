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

#include "srsran/ran/pdcch/search_space.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(search_space_test, ss0_fr1_15khz)
{
  const search_space_configuration cfg(
      nr_band::n7, subcarrier_spacing::kHz15, subcarrier_spacing::kHz15, /*coreset0_index*/ 0, /*search_space0_index*/ 0);
  const auto nof_candidates = cfg.get_nof_candidates();
  ASSERT_EQ(nof_candidates.size(), 5U);
  EXPECT_EQ(nof_candidates[0], 0U);
  EXPECT_EQ(nof_candidates[1], 0U);
  EXPECT_EQ(nof_candidates[2], 2U);
  EXPECT_EQ(nof_candidates[3], 1U);
  EXPECT_EQ(nof_candidates[4], 0U);
  EXPECT_EQ(cfg.get_monitoring_slot_periodicity(), 20U);
  EXPECT_EQ(cfg.get_duration(), 2U);
  for (unsigned i = 0; i != MAX_NUM_BEAMS; ++i) {
    EXPECT_EQ(cfg.get_monitoring_slot_offset(i), i);
    EXPECT_TRUE(cfg.get_monitoring_symbols_within_slot(i).test(0));
    EXPECT_EQ(cfg.get_monitoring_symbols_within_slot(i).count(), 1U);
  }
}

TEST(search_space_test, ss0_fr1_30khz)
{
  const search_space_configuration cfg(
      nr_band::n7, subcarrier_spacing::kHz30, subcarrier_spacing::kHz15, /*coreset0_index*/ 0, /*search_space0_index*/ 1);
  EXPECT_EQ(cfg.get_monitoring_slot_periodicity(), 40U);
  EXPECT_EQ(cfg.get_duration(), 2U);
  const unsigned expected_offsets[] = {0, 0, 1, 1, 2, 2, 3, 3};
  for (unsigned i = 0; i != MAX_NUM_BEAMS; ++i) {
    EXPECT_EQ(cfg.get_monitoring_slot_offset(i), expected_offsets[i]);
    const unsigned expected_symbol = (i % 2 == 0) ? 0 : 2;
    EXPECT_TRUE(cfg.get_monitoring_symbols_within_slot(i).test(expected_symbol));
    EXPECT_EQ(cfg.get_monitoring_symbols_within_slot(i).count(), 1U);
  }
}
