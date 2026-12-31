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

#include "srsran/ran/pdsch/dlsch_info.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(dlsch_info_test, dl_sch_bits_and_dc_overlap)
{
  dlsch_configuration cfg{};
  cfg.tbs                         = units::bits(100);
  cfg.mcs_descr                   = sch_mcs_description{modulation_scheme::QPSK, 0.5F};
  cfg.nof_rb                      = 10;
  cfg.start_symbol_index          = 2;
  cfg.nof_symbols                 = 12;
  cfg.dmrs_type                   = dmrs_config_type::type1;
  cfg.dmrs_symbol_mask            = bounded_bitset<MAX_NSYMB_PER_SLOT>(MAX_NSYMB_PER_SLOT);
  cfg.dmrs_symbol_mask.set(2);
  cfg.dmrs_symbol_mask.set(11);
  cfg.nof_cdm_groups_without_data = 1;
  cfg.nof_layers                  = 1;
  cfg.contains_dc                 = false;

  const dlsch_information info = get_dlsch_information(cfg);
  EXPECT_EQ(info.nof_dl_sch_bits.value(), 2640U);
  EXPECT_EQ(info.nof_dc_overlap_bits.value(), 0U);
  EXPECT_GE(info.sch.nof_cb, 1U);

  cfg.contains_dc = true;
  const dlsch_information info_dc = get_dlsch_information(cfg);
  EXPECT_EQ(info_dc.nof_dl_sch_bits.value(), 2640U);
  EXPECT_EQ(info_dc.nof_dc_overlap_bits.value(), 24U);
}
