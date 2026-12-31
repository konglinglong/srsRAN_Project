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

#include "srsran/ran/csi_report/csi_report_on_pucch_helpers.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(csi_report_on_pucch_helpers_zig_test, part1_size_by_codebook)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::one;
  config.ri_restriction       = ri_restriction_type(1);
  config.ri_restriction.set(0, true);
  config.quantities = csi_report_quantities::cri_ri_pmi_cqi;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 7U);

  config.pmi_codebook   = pmi_codebook_type::two;
  config.ri_restriction = ri_restriction_type(2);
  config.ri_restriction.set(0, true);
  config.ri_restriction.set(1, true);
  config.quantities = csi_report_quantities::cri_ri_li_pmi_cqi;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 10U);

  config.pmi_codebook   = pmi_codebook_type::typeI_single_panel_4ports_mode1;
  config.ri_restriction = ri_restriction_type(4);
  config.ri_restriction.fill();
  config.nof_csi_rs_resources = 64;
  config.quantities           = csi_report_quantities::cri_ri_cqi;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 12U);

  config.quantities = csi_report_quantities::cri_ri_li_pmi_cqi;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 18U);
}

TEST(csi_report_on_pucch_helpers_zig_test, other_quantities)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 64;
  config.pmi_codebook         = pmi_codebook_type::typeI_single_panel_4ports_mode1;
  config.ri_restriction       = ri_restriction_type(4);
  config.ri_restriction.fill();
  config.quantities = csi_report_quantities::other;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 0U);
}

TEST(csi_report_on_pucch_helpers_zig_test, validate_payload_size_mismatch)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::one;
  config.ri_restriction       = ri_restriction_type(1);
  config.ri_restriction.set(0, true);
  config.quantities = csi_report_quantities::cri_ri_pmi_cqi;

  EXPECT_TRUE(validate_pucch_csi_payload(csi_report_packed(7), config));
  EXPECT_FALSE(validate_pucch_csi_payload(csi_report_packed(6), config));
}

TEST(csi_report_on_pucch_helpers_zig_test, validate_payload_ri_bounds)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::typeI_single_panel_4ports_mode1;
  config.ri_restriction       = ri_restriction_type(4);
  config.ri_restriction.set(0, true);
  config.ri_restriction.set(1, true);
  config.ri_restriction.set(2, true);
  config.quantities = csi_report_quantities::cri_ri_cqi;

  EXPECT_TRUE(validate_pucch_csi_payload(csi_report_packed(9), config));
  csi_report_packed out_of_bounds(9);
  out_of_bounds.set(3, true);
  out_of_bounds.set(4, true);
  EXPECT_FALSE(validate_pucch_csi_payload(out_of_bounds, config));
}
