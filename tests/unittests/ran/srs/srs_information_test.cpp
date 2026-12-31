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

#include "srsran/ran/srs/srs_information.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(srs_information_test, two_port_comb2)
{
  const srs_resource_configuration resource = {
      .nof_antenna_ports   = srs_resource_configuration::one_two_four_enum::two,
      .nof_symbols         = srs_resource_configuration::one_two_four_enum::one,
      .start_symbol        = 0,
      .configuration_index = 0,
      .sequence_id         = 5,
      .bandwidth_index     = 0,
      .comb_size           = srs_resource_configuration::comb_size_enum::two,
      .comb_offset         = 1,
      .cyclic_shift        = 3,
      .freq_position       = 0,
      .freq_shift          = 2,
      .freq_hopping        = 0,
      .hopping             = srs_resource_configuration::group_or_sequence_hopping_enum::neither,
  };

  const srs_information info = get_srs_information(resource, 1);
  EXPECT_EQ(info.sequence_length, 24U);
  EXPECT_EQ(info.sequence_group, 5U);
  EXPECT_EQ(info.sequence_number, 0U);
  EXPECT_EQ(info.n_cs, 7U);
  EXPECT_EQ(info.n_cs_max, 8U);
  EXPECT_EQ(info.mapping_initial_subcarrier, 25U);
  EXPECT_EQ(info.comb_size, 2U);
}

TEST(srs_information_test, four_port_comb4_hopping_b)
{
  const srs_resource_configuration resource = {
      .nof_antenna_ports   = srs_resource_configuration::one_two_four_enum::four,
      .nof_symbols         = srs_resource_configuration::one_two_four_enum::one,
      .start_symbol        = 0,
      .configuration_index = 1,
      .sequence_id         = 31,
      .bandwidth_index     = 1,
      .comb_size           = srs_resource_configuration::comb_size_enum::four,
      .comb_offset         = 2,
      .cyclic_shift        = 6,
      .freq_position       = 1,
      .freq_shift          = 1,
      .freq_hopping        = 1,
      .hopping             = srs_resource_configuration::group_or_sequence_hopping_enum::neither,
  };

  const srs_information info = get_srs_information(resource, 1);
  EXPECT_EQ(info.sequence_length, 12U);
  EXPECT_EQ(info.sequence_group, 1U);
  EXPECT_EQ(info.sequence_number, 0U);
  EXPECT_EQ(info.n_cs, 9U);
  EXPECT_EQ(info.n_cs_max, 12U);
  EXPECT_EQ(info.mapping_initial_subcarrier, 60U);
  EXPECT_EQ(info.comb_size, 4U);
}
