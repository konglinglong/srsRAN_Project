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

#include "lib/scheduler/support/pucch/pucch_guardbands.h"
#include "tests/test_doubles/scheduler/scheduler_config_helper.h"
#include "srsran/ran/pucch/pucch_configuration.h"
#include "srsran/scheduler/config/scheduler_expert_config_factory.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(PucchGuardbandsTest, common_and_dedicated_resource_bitmap)
{
  scheduler_expert_config expert_cfg = config_helpers::make_default_scheduler_expert_config();
  auto                    sched_req  = sched_config_helper::make_default_sched_cell_configuration_request();
  sched_req.ded_pucch_resources.clear();
  sched_req.ul_cfg_common.init_ul_bwp.pucch_cfg_common.value().pucch_resource_common = 11;

  pucch_resource ded{};
  ded.starting_prb     = 10;
  ded.second_hop_prb   = 20;
  ded.format           = pucch_format::FORMAT_2;
  ded.format_params.emplace<pucch_format_2_3_cfg>(pucch_format_2_3_cfg{.nof_prbs = 2});
  sched_req.ded_pucch_resources.push_back(ded);

  cell_configuration cell_cfg{expert_cfg, sched_req};
  crb_bitmap         bits = compute_pucch_crbs(cell_cfg);

  const unsigned size = 52;
  auto           expect_bit = [&](unsigned idx) { EXPECT_TRUE(bits.test(idx)) << "bit " << idx; };
  auto           expect_clear = [&](unsigned idx) { EXPECT_FALSE(bits.test(idx)) << "bit " << idx; };
  for (unsigned i = 0; i < 4; ++i) {
    expect_bit(i);
    expect_bit(48 + i);
  }
  for (unsigned i = 10; i < 12; ++i) {
    expect_bit(i);
    expect_bit(20 + i - 10);
  }
  expect_clear(5);
  expect_clear(30);
  EXPECT_EQ(bits.count(), 12U);
  EXPECT_EQ(bits.size(), size);
}
