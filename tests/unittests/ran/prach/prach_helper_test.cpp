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

#include "srsran/ran/prach/prach_helper.h"
#include "srsran/ran/prach/prach_configuration.h"
#include "srsran/ran/tdd/tdd_ul_dl_config.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(prach_helper_test, config_index_intervals)
{
  EXPECT_TRUE(prach_helper::prach_config_index_is_valid(0, frequency_range::FR1, duplex_mode::FDD).has_value());
  EXPECT_TRUE(prach_helper::prach_config_index_is_valid(107, frequency_range::FR1, duplex_mode::FDD).has_value());
  EXPECT_FALSE(prach_helper::prach_config_index_is_valid(108, frequency_range::FR1, duplex_mode::FDD).has_value());
  EXPECT_TRUE(prach_helper::prach_config_index_is_valid(198, frequency_range::FR1, duplex_mode::FDD).has_value());
  EXPECT_TRUE(prach_helper::prach_config_index_is_valid(218, frequency_range::FR1, duplex_mode::FDD).has_value());
  EXPECT_FALSE(prach_helper::prach_config_index_is_valid(219, frequency_range::FR1, duplex_mode::FDD).has_value());

  EXPECT_TRUE(prach_helper::prach_config_index_is_valid(86, frequency_range::FR1, duplex_mode::TDD).has_value());
  EXPECT_FALSE(prach_helper::prach_config_index_is_valid(87, frequency_range::FR1, duplex_mode::TDD).has_value());
  EXPECT_TRUE(prach_helper::prach_config_index_is_valid(145, frequency_range::FR1, duplex_mode::TDD).has_value());
  EXPECT_TRUE(prach_helper::prach_config_index_is_valid(168, frequency_range::FR1, duplex_mode::TDD).has_value());
  EXPECT_FALSE(prach_helper::prach_config_index_is_valid(169, frequency_range::FR1, duplex_mode::TDD).has_value());

  EXPECT_TRUE(prach_helper::prach_config_index_is_valid(112, frequency_range::FR2, duplex_mode::TDD).has_value());
  EXPECT_TRUE(prach_helper::prach_config_index_is_valid(143, frequency_range::FR2, duplex_mode::TDD).has_value());
  EXPECT_FALSE(prach_helper::prach_config_index_is_valid(111, frequency_range::FR2, duplex_mode::TDD).has_value());
  EXPECT_FALSE(prach_helper::prach_config_index_is_valid(144, frequency_range::FR2, duplex_mode::TDD).has_value());

  const auto error = prach_helper::prach_config_index_is_valid(108, frequency_range::FR1, duplex_mode::FDD);
  ASSERT_FALSE(error.has_value());
  EXPECT_NE(error.error().find("PRACH configuration index 108 not supported"), std::string::npos);
}

TEST(prach_helper_test, zero_correlation_zone)
{
  EXPECT_FALSE(
      prach_helper::zero_correlation_zone_is_valid(0, 255, frequency_range::FR1, duplex_mode::FDD).has_value());

  bool found_fdd_b4 = false;
  for (unsigned idx = 0; idx != 256 && !found_fdd_b4; ++idx) {
    if (prach_configuration_get(frequency_range::FR1, duplex_mode::FDD, idx).format == prach_format_type::B4) {
      found_fdd_b4 = true;
      EXPECT_TRUE(prach_helper::zero_correlation_zone_is_valid(0, idx, frequency_range::FR1, duplex_mode::FDD).has_value());
      EXPECT_TRUE(
          prach_helper::zero_correlation_zone_is_valid(11, idx, frequency_range::FR1, duplex_mode::FDD).has_value());
      EXPECT_FALSE(
          prach_helper::zero_correlation_zone_is_valid(5, idx, frequency_range::FR1, duplex_mode::FDD).has_value());
    }
  }
  EXPECT_TRUE(found_fdd_b4);

  bool found_tdd_b4 = false;
  for (unsigned idx = 0; idx != 256 && !found_tdd_b4; ++idx) {
    if (prach_configuration_get(frequency_range::FR2, duplex_mode::TDD, idx).format == prach_format_type::B4) {
      found_tdd_b4 = true;
      EXPECT_TRUE(
          prach_helper::zero_correlation_zone_is_valid(14, idx, frequency_range::FR2, duplex_mode::TDD).has_value());
      EXPECT_FALSE(
          prach_helper::zero_correlation_zone_is_valid(11, idx, frequency_range::FR2, duplex_mode::TDD).has_value());
    }
  }
  EXPECT_TRUE(found_tdd_b4);
}

TEST(prach_helper_test, ssb_per_ro_and_cb_preambles)
{
  EXPECT_TRUE(prach_helper::nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid(
                  ssb_per_rach_occasions::one, 64)
                  .has_value());
  EXPECT_FALSE(prach_helper::nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid(
                   ssb_per_rach_occasions::one, 63)
                   .has_value());
  EXPECT_TRUE(prach_helper::nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid(
                  ssb_per_rach_occasions::two, 32)
                  .has_value());
  EXPECT_FALSE(prach_helper::nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid(
                   ssb_per_rach_occasions::two, 36)
                   .has_value());
  EXPECT_TRUE(prach_helper::nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid(
                  ssb_per_rach_occasions::four, 3)
                  .has_value());
  EXPECT_FALSE(prach_helper::nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid(
                   ssb_per_rach_occasions::eight, 9)
                   .has_value());
  EXPECT_TRUE(prach_helper::nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid(
                  ssb_per_rach_occasions::sixteen, 4)
                  .has_value());
}

TEST(prach_helper_test, root_sequence_index)
{
  EXPECT_TRUE(prach_helper::prach_root_sequence_index_is_valid(837, prach_format_type::zero).has_value());
  EXPECT_FALSE(prach_helper::prach_root_sequence_index_is_valid(838, prach_format_type::zero).has_value());
  EXPECT_TRUE(prach_helper::prach_root_sequence_index_is_valid(137, prach_format_type::A1).has_value());
  EXPECT_FALSE(prach_helper::prach_root_sequence_index_is_valid(138, prach_format_type::A1).has_value());
  EXPECT_FALSE(
      prach_helper::prach_root_sequence_index_is_valid(0, prach_format_type::invalid).has_value());

  const auto error = prach_helper::prach_root_sequence_index_is_valid(138, prach_format_type::A1);
  ASSERT_FALSE(error.has_value());
  EXPECT_NE(error.error().find("valid values for format A1 are [0, 137)"), std::string::npos);
}

TEST(prach_helper_test, tdd_pattern_fit_all_ul)
{
  tdd_ul_dl_config_common all_ul{};
  all_ul.ref_scs                         = subcarrier_spacing::kHz30;
  all_ul.pattern1.dl_ul_tx_period_nof_slots = 1;
  all_ul.pattern1.nof_dl_slots              = 0;
  all_ul.pattern1.nof_dl_symbols            = 0;
  all_ul.pattern1.nof_ul_slots              = 1;
  all_ul.pattern1.nof_ul_symbols            = 0;

  unsigned valid_idx = 0;
  for (unsigned idx = 0; idx != 256; ++idx) {
    if (prach_configuration_get(frequency_range::FR1, duplex_mode::TDD, idx).format != prach_format_type::invalid) {
      valid_idx = idx;
      break;
    }
  }
  EXPECT_TRUE(prach_helper::prach_fits_in_tdd_pattern(subcarrier_spacing::kHz30, valid_idx, all_ul).has_value());
  EXPECT_TRUE(prach_helper::find_valid_prach_config_index(subcarrier_spacing::kHz30, 0, all_ul).has_value());
}

TEST(prach_helper_test, tdd_pattern_fit_all_dl)
{
  tdd_ul_dl_config_common all_dl{};
  all_dl.ref_scs                         = subcarrier_spacing::kHz30;
  all_dl.pattern1.dl_ul_tx_period_nof_slots = 1;
  all_dl.pattern1.nof_dl_slots              = 1;
  all_dl.pattern1.nof_dl_symbols            = 0;
  all_dl.pattern1.nof_ul_slots              = 0;
  all_dl.pattern1.nof_ul_symbols            = 0;

  unsigned valid_idx = 0;
  for (unsigned idx = 0; idx != 256; ++idx) {
    if (prach_configuration_get(frequency_range::FR1, duplex_mode::TDD, idx).format != prach_format_type::invalid) {
      valid_idx = idx;
      break;
    }
  }
  EXPECT_FALSE(prach_helper::prach_fits_in_tdd_pattern(subcarrier_spacing::kHz30, valid_idx, all_dl).has_value());
  EXPECT_FALSE(prach_helper::find_valid_prach_config_index(subcarrier_spacing::kHz30, 0, all_dl).has_value());
}
