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

#include "srsran/mac/config/mac_config_helpers.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(MacPbrLcHelpersTest, pbr_ceil_edges)
{
  EXPECT_EQ(get_pbr_ceil(0), prioritized_bit_rate::kBps0);
  EXPECT_EQ(get_pbr_ceil(128000), prioritized_bit_rate::kBps16);
  EXPECT_EQ(get_pbr_ceil(484000), prioritized_bit_rate::kBps64);
  EXPECT_EQ(get_pbr_ceil(1000000000ULL), prioritized_bit_rate::infinity);
}

TEST(MacPbrLcHelpersTest, default_srb_drb_and_gbr_configs)
{
  mac_lc_config srb1 = make_default_srb_mac_lc_config(LCID_SRB1);
  EXPECT_EQ(srb1.priority, 1U);
  EXPECT_EQ(srb1.lcg_id, uint_to_lcg_id(0));
  EXPECT_EQ(srb1.pbr, prioritized_bit_rate::infinity);
  EXPECT_EQ(srb1.bsd, bucket_size_duration::ms5);
  EXPECT_FALSE(srb1.lc_sr_mask);
  EXPECT_FALSE(srb1.lc_sr_delay_applied);
  EXPECT_EQ(srb1.sr_id, uint_to_sched_req_id(0));

  mac_lc_config srb2 = make_default_srb_mac_lc_config(LCID_SRB2);
  EXPECT_EQ(srb2.priority, 3U);

  mac_lc_config drb = make_default_drb_mac_lc_config();
  EXPECT_EQ(drb.priority, 5U);
  EXPECT_EQ(drb.lcg_id, uint_to_lcg_id(2));
  EXPECT_EQ(drb.pbr, prioritized_bit_rate::kBps0);
  EXPECT_EQ(drb.bsd, bucket_size_duration::ms300);

  gbr_qos_flow_information gbr{};
  gbr.gbr_ul = 2048000;
  mac_lc_config gbr_cfg = make_gbr_drb_mac_lc_config(gbr);
  EXPECT_EQ(gbr_cfg.priority, 4U);
  EXPECT_EQ(gbr_cfg.lcg_id, uint_to_lcg_id(1));
  EXPECT_EQ(gbr_cfg.pbr, prioritized_bit_rate::kBps256);
  EXPECT_EQ(gbr_cfg.bsd, bucket_size_duration::ms300);

  mac_lc_config non_gbr = make_non_gbr_drb_mac_lc_config();
  EXPECT_EQ(non_gbr.priority, 5U);
  EXPECT_EQ(non_gbr.lcg_id, uint_to_lcg_id(2));
  EXPECT_EQ(non_gbr.pbr, prioritized_bit_rate::kBps8);
  EXPECT_EQ(non_gbr.bsd, bucket_size_duration::ms300);
}
