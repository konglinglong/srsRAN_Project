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

#include "srsran/ran/ptrs/ptrs_pattern.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(ptrs_pattern_test, type1_pattern)
{
  ptrs_pattern_configuration cfg{};
  cfg.rnti                = to_rnti(1);
  cfg.dmrs_type           = dmrs_config_type::type1;
  cfg.dmrs_symbol_mask    = bounded_bitset<MAX_NSYMB_PER_SLOT>(MAX_NSYMB_PER_SLOT);
  cfg.dmrs_symbol_mask.set(2);
  cfg.dmrs_symbol_mask.set(11);
  cfg.rb_mask = crb_bitmap(MAX_NOF_PRBS);
  cfg.rb_mask.fill(10, 22, true);
  cfg.time_allocation     = {0, 14};
  cfg.freq_density        = ptrs_frequency_density::two;
  cfg.time_density        = ptrs_time_density::four;
  cfg.re_offset           = ptrs_re_offset::offset00;
  cfg.nof_ports           = 2;

  const ptrs_pattern pattern = get_ptrs_pattern(cfg);
  EXPECT_EQ(pattern.rb_begin, 11U);
  EXPECT_EQ(pattern.rb_end, 22U);
  EXPECT_EQ(pattern.rb_stride, 2U);
  ASSERT_EQ(pattern.re_offset.size(), 2U);
  EXPECT_EQ(pattern.re_offset[0], 0U);
  EXPECT_EQ(pattern.re_offset[1], 2U);
  for (unsigned i = 0; i != MAX_NSYMB_PER_SLOT; ++i) {
    const bool expected = (i == 0 || i == 6 || i == 10);
    EXPECT_EQ(pattern.symbol_mask.test(i), expected);
  }
}

TEST(ptrs_pattern_test, type2_pattern)
{
  ptrs_pattern_configuration cfg{};
  cfg.rnti                = to_rnti(3);
  cfg.dmrs_type           = dmrs_config_type::type2;
  cfg.dmrs_symbol_mask    = bounded_bitset<MAX_NSYMB_PER_SLOT>(MAX_NSYMB_PER_SLOT);
  cfg.rb_mask = crb_bitmap(MAX_NOF_PRBS);
  cfg.rb_mask.fill(0, 5, true);
  cfg.time_allocation     = {0, 8};
  cfg.freq_density        = ptrs_frequency_density::four;
  cfg.time_density        = ptrs_time_density::two;
  cfg.re_offset           = ptrs_re_offset::offset11;
  cfg.nof_ports           = 6;

  const ptrs_pattern pattern = get_ptrs_pattern(cfg);
  EXPECT_EQ(pattern.rb_begin, 0U);
  EXPECT_EQ(pattern.rb_end, 5U);
  EXPECT_EQ(pattern.rb_stride, 4U);
  ASSERT_EQ(pattern.re_offset.size(), 6U);
  const uint8_t expected_re[] = {7, 0, 9, 2, 11, 4};
  for (unsigned i = 0; i != 6; ++i) {
    EXPECT_EQ(pattern.re_offset[i], expected_re[i]);
  }
  for (unsigned i = 0; i != MAX_NSYMB_PER_SLOT; ++i) {
    const bool expected = (i == 0 || i == 2 || i == 4 || i == 6);
    EXPECT_EQ(pattern.symbol_mask.test(i), expected);
  }
}
