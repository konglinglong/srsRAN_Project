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

#include "srsran/ran/pdcch/pdcch_type0_css_occasions.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(pdcch_type0_css_occasions_test, pattern1_fr1)
{
  pdcch_type0_css_occasion_pattern1_description occ = pdcch_type0_css_occasions_get_pattern1(
      pdcch_type0_css_occasion_pattern1_configuration{.is_fr2 = false, .ss_zero_index = 1, .nof_symb_coreset = 2});
  EXPECT_DOUBLE_EQ(occ.offset, 0.0);
  EXPECT_DOUBLE_EQ(occ.M, 0.5);
  ASSERT_EQ(occ.start_symbol.size(), 2U);
  EXPECT_EQ(occ.start_symbol[0], 0U);
  EXPECT_EQ(occ.start_symbol[1], 2U);

  occ = pdcch_type0_css_occasions_get_pattern1(
      pdcch_type0_css_occasion_pattern1_configuration{.is_fr2 = false, .ss_zero_index = 11, .nof_symb_coreset = 3});
  EXPECT_DOUBLE_EQ(occ.offset, 0.0);
  EXPECT_DOUBLE_EQ(occ.M, 1.0);
  ASSERT_EQ(occ.start_symbol.size(), 1U);
  EXPECT_EQ(occ.start_symbol[0], 2U);
}

TEST(pdcch_type0_css_occasions_test, pattern1_fr2)
{
  pdcch_type0_css_occasion_pattern1_description occ = pdcch_type0_css_occasions_get_pattern1(
      pdcch_type0_css_occasion_pattern1_configuration{.is_fr2 = true, .ss_zero_index = 3, .nof_symb_coreset = 2});
  EXPECT_DOUBLE_EQ(occ.offset, 2.5);
  EXPECT_DOUBLE_EQ(occ.M, 0.5);
  ASSERT_EQ(occ.start_symbol.size(), 2U);
  EXPECT_EQ(occ.start_symbol[0], 0U);
  EXPECT_EQ(occ.start_symbol[1], 7U);

  occ = pdcch_type0_css_occasions_get_pattern1(
      pdcch_type0_css_occasion_pattern1_configuration{.is_fr2 = true, .ss_zero_index = 8, .nof_symb_coreset = 3});
  EXPECT_DOUBLE_EQ(occ.offset, 5.0);
  EXPECT_DOUBLE_EQ(occ.M, 0.5);
  ASSERT_EQ(occ.start_symbol.size(), 2U);
  EXPECT_EQ(occ.start_symbol[0], 0U);
  EXPECT_EQ(occ.start_symbol[1], 3U);
}

TEST(pdcch_type0_css_occasions_test, n0_calculation)
{
  EXPECT_EQ(get_type0_pdcch_css_n0(0.0, 1.0, subcarrier_spacing::kHz15, 0).to_uint(), 0U);
  EXPECT_EQ(get_type0_pdcch_css_n0(0.0, 0.5, subcarrier_spacing::kHz30, 3).to_uint(), 1U);
  EXPECT_EQ(get_type0_pdcch_css_n0(2.0, 0.5, subcarrier_spacing::kHz15, 15).to_uint(), 9U);
  EXPECT_EQ(type0_pdcch_css_n0_is_even_frame(2.0, 0.5, 0, 15), 0U);
  EXPECT_EQ(type0_pdcch_css_n0_is_even_frame(5.0, 1.0, 1, 15), 1U);
  const slot_point n0 = get_type0_pdcch_css_n0(5.0, 1.0, subcarrier_spacing::kHz30, 15);
  EXPECT_EQ(n0.to_uint(), 25U);
  EXPECT_EQ(n0.sfn(), 1U);
  EXPECT_EQ(n0.slot_index(), 5U);
}
