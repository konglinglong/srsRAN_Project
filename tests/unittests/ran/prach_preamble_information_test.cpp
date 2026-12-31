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

#include "srsran/ran/prach/prach_preamble_information.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(prach_preamble_information_test, long_format)
{
  const prach_preamble_information f0 = get_prach_preamble_long_info(prach_format_type::zero);
  EXPECT_EQ(f0.sequence_length, 839U);
  EXPECT_EQ(f0.scs, prach_subcarrier_spacing::kHz1_25);
  EXPECT_EQ(f0.nof_symbols, 1U);
  EXPECT_EQ(f0.cp_length.to_Tc(), 3168LL * 64);
  EXPECT_TRUE(f0.support_restricted_sets);

  const prach_preamble_information f1 = get_prach_preamble_long_info(prach_format_type::one);
  EXPECT_EQ(f1.nof_symbols, 2U);
  EXPECT_EQ(f1.cp_length.to_Tc(), 21024LL * 64);

  const prach_preamble_information f2 = get_prach_preamble_long_info(prach_format_type::two);
  EXPECT_EQ(f2.nof_symbols, 4U);
  EXPECT_EQ(f2.cp_length.to_Tc(), 4688LL * 64);

  const prach_preamble_information f3 = get_prach_preamble_long_info(prach_format_type::three);
  EXPECT_EQ(f3.scs, prach_subcarrier_spacing::kHz5);
  EXPECT_EQ(f3.nof_symbols, 4U);
  EXPECT_EQ(f3.cp_length.to_Tc(), 3168LL * 64);
}

TEST(prach_preamble_information_test, short_format)
{
  const prach_preamble_information a1 = get_prach_preamble_short_info(
      prach_format_type::A1, prach_subcarrier_spacing::kHz30, false);
  EXPECT_EQ(a1.sequence_length, 139U);
  EXPECT_EQ(a1.scs, prach_subcarrier_spacing::kHz30);
  EXPECT_EQ(a1.nof_symbols, 2U);
  EXPECT_EQ(a1.cp_length.to_Tc(), 144LL * 64);
  EXPECT_FALSE(a1.support_restricted_sets);

  const prach_preamble_information a1b1_last = get_prach_preamble_short_info(
      prach_format_type::A1_B1, prach_subcarrier_spacing::kHz15, true);
  EXPECT_EQ(a1b1_last.nof_symbols, 2U);
  EXPECT_EQ(a1b1_last.cp_length.to_Tc(), 216LL * 64);

  const prach_preamble_information a1b1_first = get_prach_preamble_short_info(
      prach_format_type::A1_B1, prach_subcarrier_spacing::kHz15, false);
  EXPECT_EQ(a1b1_first.cp_length.to_Tc(), 288LL * 64);

  const prach_preamble_information b4 = get_prach_preamble_short_info(
      prach_format_type::B4, prach_subcarrier_spacing::kHz120, false);
  EXPECT_EQ(b4.nof_symbols, 12U);
  EXPECT_EQ(b4.cp_length.to_Tc(), 117LL * 64);

  const prach_preamble_information c0 = get_prach_preamble_short_info(
      prach_format_type::C0, prach_subcarrier_spacing::kHz60, false);
  EXPECT_EQ(c0.nof_symbols, 1U);
  EXPECT_EQ(c0.cp_length.to_Tc(), 310LL * 64);

  const prach_preamble_information c2 = get_prach_preamble_short_info(
      prach_format_type::C2, prach_subcarrier_spacing::kHz120, false);
  EXPECT_EQ(c2.nof_symbols, 4U);
  EXPECT_EQ(c2.cp_length.to_Tc(), 256LL * 64);

  const prach_preamble_information a3b3_last = get_prach_preamble_short_info(
      prach_format_type::A3_B3, prach_subcarrier_spacing::kHz30, true);
  EXPECT_EQ(a3b3_last.nof_symbols, 6U);
  EXPECT_EQ(a3b3_last.cp_length.to_Tc(), 252LL * 64);
}
