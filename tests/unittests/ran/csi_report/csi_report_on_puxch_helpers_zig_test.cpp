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

#include "csi_report_on_puxch_helpers.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(csi_report_on_puxch_helpers_zig_test, ri_li_cqi_cri_sizes)
{
  ri_restriction_type restriction_one(1);
  restriction_one.set(0, true);
  const ri_li_cqi_cri_sizes one = get_ri_li_cqi_cri_sizes(pmi_codebook_type::one, restriction_one, 1U, 8U);
  EXPECT_EQ(one.ri, 0U);
  EXPECT_EQ(one.li, 0U);
  EXPECT_EQ(one.wideband_cqi_first_tb, 4U);
  EXPECT_EQ(one.wideband_cqi_second_tb, 0U);
  EXPECT_EQ(one.subband_diff_cqi_first_tb, 2U);
  EXPECT_EQ(one.subband_diff_cqi_second_tb, 0U);
  EXPECT_EQ(one.cri, 3U);

  ri_restriction_type restriction_two(2);
  restriction_two.set(0, true);
  const ri_li_cqi_cri_sizes two = get_ri_li_cqi_cri_sizes(pmi_codebook_type::two, restriction_two, 2U, 8U);
  EXPECT_EQ(two.ri, 0U);
  EXPECT_EQ(two.li, 1U);

  ri_restriction_type restriction_four(4);
  restriction_four.set(0, true);
  restriction_four.set(1, true);
  restriction_four.set(2, true);
  const ri_li_cqi_cri_sizes four = get_ri_li_cqi_cri_sizes(
      pmi_codebook_type::typeI_single_panel_4ports_mode1, restriction_four, 5U, 33U);
  EXPECT_EQ(four.ri, 2U);
  EXPECT_EQ(four.li, 2U);
  EXPECT_EQ(four.wideband_cqi_first_tb, 4U);
  EXPECT_EQ(four.wideband_cqi_second_tb, 4U);
  EXPECT_EQ(four.subband_diff_cqi_first_tb, 2U);
  EXPECT_EQ(four.subband_diff_cqi_second_tb, 2U);
  EXPECT_EQ(four.cri, 6U);

  const ri_li_cqi_cri_sizes other = get_ri_li_cqi_cri_sizes(pmi_codebook_type::other, restriction_four, 1U, 64U);
  EXPECT_EQ(other.ri, 0U);
  EXPECT_EQ(other.li, 0U);
  EXPECT_EQ(other.wideband_cqi_first_tb, 0U);
  EXPECT_EQ(other.cri, 0U);
}

TEST(csi_report_on_puxch_helpers_zig_test, pmi_sizes)
{
  EXPECT_EQ(csi_report_get_size_pmi(pmi_codebook_type::one, 1U), 0U);
  EXPECT_EQ(csi_report_get_size_pmi(pmi_codebook_type::other, 1U), 0U);
  EXPECT_EQ(csi_report_get_size_pmi(pmi_codebook_type::two, 1U), 2U);
  EXPECT_EQ(csi_report_get_size_pmi(pmi_codebook_type::two, 2U), 1U);
  EXPECT_EQ(csi_report_get_size_pmi(pmi_codebook_type::typeI_single_panel_4ports_mode1, 1U), 5U);
  EXPECT_EQ(csi_report_get_size_pmi(pmi_codebook_type::typeI_single_panel_4ports_mode1, 2U), 5U);
  EXPECT_EQ(csi_report_get_size_pmi(pmi_codebook_type::typeI_single_panel_4ports_mode1, 3U), 4U);
  EXPECT_EQ(csi_report_get_size_pmi(pmi_codebook_type::typeI_single_panel_4ports_mode1, 4U), 4U);
}
