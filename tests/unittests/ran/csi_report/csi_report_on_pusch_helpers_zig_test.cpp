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

#include "srsran/ran/csi_report/csi_report_on_pusch_helpers.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(csi_report_on_pusch_helpers_zig_test, part1_and_part2_two_ports)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::two;
  config.ri_restriction       = ri_restriction_type(2);
  config.ri_restriction.set(0, true);
  config.ri_restriction.set(1, true);
  config.quantities = csi_report_quantities::cri_ri_li_pmi_cqi;

  const csi_report_size size = get_csi_report_pusch_size(config);
  EXPECT_EQ(size.part1_size.value(), 8U);
  ASSERT_EQ(size.part2_correspondence.entries.size(), 1U);
  const auto& entry = size.part2_correspondence.entries[0];
  ASSERT_EQ(entry.parameters.size(), 1U);
  EXPECT_EQ(entry.parameters[0].offset, 3U);
  EXPECT_EQ(entry.parameters[0].width, 1U);
  ASSERT_EQ(entry.map.size(), 2U);
  EXPECT_EQ(entry.map[0], 2U);
  EXPECT_EQ(entry.map[1], 2U);
  EXPECT_EQ(size.part2_min_size.value(), 2U);
  EXPECT_EQ(size.part2_max_size.value(), 2U);
}

TEST(csi_report_on_pusch_helpers_zig_test, four_ports_and_no_part2_cases)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 64;
  config.pmi_codebook         = pmi_codebook_type::typeI_single_panel_4ports_mode1;
  config.ri_restriction       = ri_restriction_type(4);
  config.ri_restriction.fill();
  config.quantities = csi_report_quantities::cri_ri_pmi_cqi;

  const csi_report_size size = get_csi_report_pusch_size(config);
  EXPECT_EQ(size.part1_size.value(), 12U);
  ASSERT_EQ(size.part2_correspondence.entries.size(), 1U);
  const auto& entry = size.part2_correspondence.entries[0];
  ASSERT_EQ(entry.parameters.size(), 1U);
  EXPECT_EQ(entry.parameters[0].offset, 6U);
  EXPECT_EQ(entry.parameters[0].width, 2U);
  ASSERT_EQ(entry.map.size(), 4U);
  EXPECT_EQ(entry.map[0], 5U);
  EXPECT_EQ(entry.map[1], 5U);
  EXPECT_EQ(entry.map[2], 4U);
  EXPECT_EQ(entry.map[3], 4U);
  EXPECT_EQ(size.part2_min_size.value(), 4U);
  EXPECT_EQ(size.part2_max_size.value(), 5U);

  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::one;
  config.ri_restriction       = ri_restriction_type(1);
  config.ri_restriction.set(0, true);
  config.quantities = csi_report_quantities::cri_ri_pmi_cqi;
  const csi_report_size one = get_csi_report_pusch_size(config);
  EXPECT_EQ(one.part1_size.value(), 7U);
  EXPECT_TRUE(one.part2_correspondence.entries.empty());

  config.pmi_codebook   = pmi_codebook_type::two;
  config.ri_restriction = ri_restriction_type(2);
  config.ri_restriction.set(0, true);
  config.ri_restriction.set(1, true);
  config.quantities = csi_report_quantities::cri_ri_cqi;
  const csi_report_size two = get_csi_report_pusch_size(config);
  EXPECT_EQ(two.part1_size.value(), 8U);
  EXPECT_TRUE(two.part2_correspondence.entries.empty());
}
