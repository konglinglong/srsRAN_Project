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

#include "lib/scheduler/support/csi_report_helpers.h"
#include "lib/scheduler/support/csi_rs_helpers.h"
#include "tests/test_doubles/scheduler/scheduler_config_helper.h"
#include "srsran/scheduler/config/scheduler_expert_config_factory.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(CsiHelpersTest, is_csi_reporting_slot_handles_period_offset_and_wrap)
{
  csi_meas_config     meas;
  csi_report_config   report_cfg{};
  using periodic_t = csi_report_config::periodic_or_semi_persistent_report_on_pucch;
  report_cfg.report_cfg_type =
      periodic_t{periodic_t::report_type_t::periodic, csi_report_periodicity::slots10, 2, {}};
  meas.csi_report_cfg_list.push_back(report_cfg);

  EXPECT_TRUE(csi_helper::is_csi_reporting_slot(meas, slot_point{0, 12}));
  EXPECT_FALSE(csi_helper::is_csi_reporting_slot(meas, slot_point{0, 13}));
  EXPECT_FALSE(csi_helper::is_csi_reporting_slot(meas, slot_point{0, 1}));
  EXPECT_TRUE(csi_helper::is_csi_reporting_slot(meas, slot_point{0, 10232}));
}

TEST(CsiHelpersTest, is_csi_rs_slot_checks_dl_zp_nzp_and_periods)
{
  scheduler_expert_config             sched_cfg = config_helpers::make_default_scheduler_expert_config();
  sched_cell_configuration_request_message cell_cfg_msg =
      sched_config_helper::make_default_sched_cell_configuration_request();
  cell_configuration cell_cfg{sched_cfg, cell_cfg_msg};
  cell_cfg.zp_csi_rs_list.clear();
  cell_cfg.nzp_csi_rs_list.clear();

  EXPECT_FALSE(csi_helper::is_csi_rs_slot(cell_cfg, slot_point{0, 12}));

  zp_csi_rs_resource zp{};
  zp.offset = 2;
  zp.period = csi_resource_periodicity::slots10;
  cell_cfg.zp_csi_rs_list.push_back(zp);
  // ZP configured without any NZP resource is rejected.
  EXPECT_FALSE(csi_helper::is_csi_rs_slot(cell_cfg, slot_point{0, 12}));

  nzp_csi_rs_resource nzp{};
  nzp.csi_res_offset = 0;
  nzp.csi_res_period = csi_resource_periodicity::slots10;
  cell_cfg.nzp_csi_rs_list.push_back(nzp);

  EXPECT_TRUE(csi_helper::is_csi_rs_slot(cell_cfg, slot_point{0, 12}));
  EXPECT_FALSE(csi_helper::is_csi_rs_slot(cell_cfg, slot_point{0, 13}));

  cell_cfg.zp_csi_rs_list.clear();
  EXPECT_TRUE(csi_helper::is_csi_rs_slot(cell_cfg, slot_point{0, 20}));
  EXPECT_FALSE(csi_helper::is_csi_rs_slot(cell_cfg, slot_point{0, 21}));
}
