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

#include "srsran/ran/tdd/tdd_ul_dl_config.h"
#include <gtest/gtest.h>

using namespace srsran;

namespace {

tdd_ul_dl_config_common make_pattern1_only()
{
  tdd_ul_dl_config_common cfg{};
  cfg.ref_scs                        = subcarrier_spacing::kHz30;
  cfg.pattern1.dl_ul_tx_period_nof_slots = 10;
  cfg.pattern1.nof_dl_slots              = 2;
  cfg.pattern1.nof_dl_symbols            = 6;
  cfg.pattern1.nof_ul_slots              = 3;
  cfg.pattern1.nof_ul_symbols            = 4;
  return cfg;
}

tdd_ul_dl_config_common make_dual_pattern()
{
  tdd_ul_dl_config_common cfg = make_pattern1_only();
  cfg.pattern2.emplace();
  cfg.pattern2->dl_ul_tx_period_nof_slots = 10;
  cfg.pattern2->nof_dl_slots              = 1;
  cfg.pattern2->nof_dl_symbols            = 0;
  cfg.pattern2->nof_ul_slots              = 2;
  cfg.pattern2->nof_ul_symbols            = 3;
  return cfg;
}

} // namespace

TEST(tdd_ul_dl_config_test, pattern1_active_symbols_and_ranges)
{
  const tdd_ul_dl_config_common cfg = make_pattern1_only();
  EXPECT_TRUE(has_active_tdd_dl_symbols(cfg, 0));
  EXPECT_TRUE(is_tdd_full_dl_slot(cfg, 1));
  EXPECT_TRUE(has_active_tdd_dl_symbols(cfg, 2));
  EXPECT_FALSE(is_tdd_full_dl_slot(cfg, 2));
  EXPECT_FALSE(has_active_tdd_dl_symbols(cfg, 3));

  EXPECT_FALSE(has_active_tdd_ul_symbols(cfg, 4));
  EXPECT_TRUE(has_active_tdd_ul_symbols(cfg, 6));
  EXPECT_TRUE(is_tdd_partial_ul_slot(cfg, 6));
  EXPECT_TRUE(has_active_tdd_ul_symbols(cfg, 9));
  EXPECT_TRUE(is_tdd_full_ul_slot(cfg, 9));

  const ofdm_symbol_range dl_range = get_active_tdd_dl_symbols(cfg, 2, cyclic_prefix::NORMAL);
  EXPECT_EQ(dl_range.start(), 0U);
  EXPECT_EQ(dl_range.stop(), 6U);

  const ofdm_symbol_range ul_range = get_active_tdd_ul_symbols(cfg, 6, cyclic_prefix::NORMAL);
  EXPECT_EQ(ul_range.start(), 10U);
  EXPECT_EQ(ul_range.stop(), 14U);

  const ofdm_symbol_range dl_ext = get_active_tdd_dl_symbols(cfg, 0, cyclic_prefix::EXTENDED);
  EXPECT_EQ(dl_ext.start(), 0U);
  EXPECT_EQ(dl_ext.stop(), 12U);
  EXPECT_FALSE(has_active_tdd_ul_symbols(cfg, 12));
}

TEST(tdd_ul_dl_config_test, pattern2_active_symbols_and_ranges)
{
  const tdd_ul_dl_config_common cfg = make_dual_pattern();
  EXPECT_TRUE(is_tdd_full_dl_slot(cfg, 10));
  EXPECT_FALSE(has_active_tdd_dl_symbols(cfg, 11));
  EXPECT_TRUE(is_tdd_partial_ul_slot(cfg, 17));
  EXPECT_TRUE(is_tdd_full_ul_slot(cfg, 18));
  EXPECT_TRUE(is_tdd_full_ul_slot(cfg, 19));

  const ofdm_symbol_range ul_range = get_active_tdd_ul_symbols(cfg, 17, cyclic_prefix::NORMAL);
  EXPECT_EQ(ul_range.start(), 11U);
  EXPECT_EQ(ul_range.stop(), 14U);
}

TEST(tdd_ul_dl_config_test, find_next_slots)
{
  const tdd_ul_dl_config_common cfg = make_pattern1_only();
  EXPECT_EQ(find_next_tdd_dl_slot(cfg, 2), 2U);
  EXPECT_FALSE(find_next_tdd_dl_slot(cfg, 3).has_value());
  EXPECT_EQ(find_next_tdd_full_dl_slot(cfg, 0), 0U);
  EXPECT_EQ(find_next_tdd_full_dl_slot(cfg, 1), 1U);
  EXPECT_FALSE(find_next_tdd_full_dl_slot(cfg, 2).has_value());
  EXPECT_EQ(find_next_tdd_ul_slot(cfg, 6), 6U);
  EXPECT_EQ(find_next_tdd_full_ul_slot(cfg, 0), 7U);
  EXPECT_FALSE(find_next_tdd_full_ul_slot(cfg, 10).has_value());

  const tdd_ul_dl_config_common cfg2 = make_dual_pattern();
  EXPECT_EQ(find_next_tdd_full_dl_slot(cfg2, 3), 10U);
  EXPECT_EQ(find_next_tdd_ul_slot(cfg2, 16), 17U);
}
