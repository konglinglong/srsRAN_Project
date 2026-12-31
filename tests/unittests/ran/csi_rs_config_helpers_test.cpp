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

#include "srsran/ran/csi_rs/csi_rs_config_helpers.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(csi_rs_config_helpers_test, mapping_row_number)
{
  csi_rs::freq_allocation_mask_type mask(12);
  mask.set(0);
  mask.set(2);
  EXPECT_EQ(csi_rs::get_csi_rs_resource_mapping_row_number(
                1, csi_rs_freq_density_type::three, csi_rs_cdm_type::no_CDM, mask),
            1U);

  csi_rs::freq_allocation_mask_type mask3(3);
  mask3.set(0);
  EXPECT_EQ(csi_rs::get_csi_rs_resource_mapping_row_number(
                4, csi_rs_freq_density_type::one, csi_rs_cdm_type::fd_CDM2, mask3),
            4U);
  csi_rs::freq_allocation_mask_type mask6(6);
  mask6.set(0);
  EXPECT_EQ(csi_rs::get_csi_rs_resource_mapping_row_number(
                4, csi_rs_freq_density_type::one, csi_rs_cdm_type::fd_CDM2, mask6),
            5U);

  csi_rs::freq_allocation_mask_type mask2(12);
  mask2.set(0);
  mask2.set(1);
  EXPECT_EQ(csi_rs::get_csi_rs_resource_mapping_row_number(
                8, csi_rs_freq_density_type::one, csi_rs_cdm_type::fd_CDM2, mask2),
            7U);
  csi_rs::freq_allocation_mask_type mask4(12);
  mask4.set(0);
  mask4.set(1);
  mask4.set(2);
  mask4.set(3);
  EXPECT_EQ(csi_rs::get_csi_rs_resource_mapping_row_number(
                8, csi_rs_freq_density_type::one, csi_rs_cdm_type::fd_CDM2, mask4),
            6U);
}

TEST(csi_rs_config_helpers_test, nof_ports)
{
  EXPECT_EQ(csi_rs::get_nof_csi_rs_ports(1), 1U);
  EXPECT_EQ(csi_rs::get_nof_csi_rs_ports(3), 2U);
  EXPECT_EQ(csi_rs::get_nof_csi_rs_ports(5), 4U);
  EXPECT_EQ(csi_rs::get_nof_csi_rs_ports(7), 8U);
  EXPECT_EQ(csi_rs::get_nof_csi_rs_ports(10), 12U);
  EXPECT_EQ(csi_rs::get_nof_csi_rs_ports(12), 16U);
  EXPECT_EQ(csi_rs::get_nof_csi_rs_ports(15), 24U);
  EXPECT_EQ(csi_rs::get_nof_csi_rs_ports(18), 32U);
}
