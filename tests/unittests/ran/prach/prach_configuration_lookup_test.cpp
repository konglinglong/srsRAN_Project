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

#include "srsran/ran/prach/prach_configuration.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(prach_configuration_lookup_test, known_entries)
{
  const prach_configuration fr1_fdd0 = prach_configuration_get(frequency_range::FR1, duplex_mode::FDD, 0);
  EXPECT_EQ(fr1_fdd0.format, prach_format_type::zero);
  EXPECT_EQ(fr1_fdd0.x, 16U);
  EXPECT_EQ(fr1_fdd0.y.size(), 1U);
  EXPECT_EQ(fr1_fdd0.y[0], 1U);
  EXPECT_EQ(fr1_fdd0.slots.size(), 1U);
  EXPECT_EQ(fr1_fdd0.slots[0], 1U);

  const prach_configuration sul0 = prach_configuration_get(frequency_range::FR1, duplex_mode::SUL, 0);
  EXPECT_EQ(sul0.format, fr1_fdd0.format);
  EXPECT_EQ(sul0.x, fr1_fdd0.x);
  EXPECT_EQ(sul0.slots, fr1_fdd0.slots);

  const prach_configuration fr1_tdd0 = prach_configuration_get(frequency_range::FR1, duplex_mode::TDD, 0);
  EXPECT_EQ(fr1_tdd0.format, prach_format_type::zero);
  EXPECT_EQ(fr1_tdd0.x, 16U);
  EXPECT_EQ(fr1_tdd0.y.size(), 1U);
  EXPECT_EQ(fr1_tdd0.y[0], 1U);
  EXPECT_EQ(fr1_tdd0.slots.size(), 1U);
  EXPECT_EQ(fr1_tdd0.slots[0], 9U);

  const prach_configuration fr2_tdd0 = prach_configuration_get(frequency_range::FR2, duplex_mode::TDD, 0);
  EXPECT_EQ(fr2_tdd0.format, prach_format_type::A1);
  EXPECT_EQ(fr2_tdd0.x, 16U);
  ASSERT_EQ(fr2_tdd0.slots.size(), 8U);
  EXPECT_EQ(fr2_tdd0.slots[0], 4U);
  EXPECT_EQ(fr2_tdd0.slots[7], 39U);
  EXPECT_EQ(fr2_tdd0.nof_prach_slots_within_subframe, 2U);
  EXPECT_EQ(fr2_tdd0.nof_occasions_within_slot, 6U);
  EXPECT_EQ(fr2_tdd0.duration, 2U);
}

TEST(prach_configuration_lookup_test, reserved_and_unsupported)
{
  const prach_configuration reserved = prach_configuration_get(frequency_range::FR1, duplex_mode::FDD, 250);
  EXPECT_EQ(reserved.format, prach_format_type::invalid);
  EXPECT_EQ(reserved.x, UINT32_MAX);
  EXPECT_TRUE(reserved.y.empty());
  EXPECT_TRUE(reserved.slots.empty());

  const prach_configuration unsupported = prach_configuration_get(frequency_range::FR2, duplex_mode::FDD, 0);
  EXPECT_EQ(unsupported.format, prach_format_type::invalid);
  EXPECT_EQ(unsupported.x, UINT32_MAX);
}
