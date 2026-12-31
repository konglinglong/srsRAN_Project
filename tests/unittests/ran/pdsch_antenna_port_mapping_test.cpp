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

#include "srsran/ran/pdsch/pdsch_antenna_ports_mapping.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(pdsch_antenna_port_mapping_test, table_selection)
{
  EXPECT_EQ(get_pdsch_antenna_port_mapping_table(dmrs_config_type::type1, dmrs_max_length::len1, false).size(), 12U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_table(dmrs_config_type::type1, dmrs_max_length::len1, true).size(), 12U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_table(dmrs_config_type::type1, dmrs_max_length::len2, false).size(), 31U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_table(dmrs_config_type::type1, dmrs_max_length::len2, true).size(), 4U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_table(dmrs_config_type::type2, dmrs_max_length::len1, false).size(), 24U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_table(dmrs_config_type::type2, dmrs_max_length::len1, true).size(), 2U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_table(dmrs_config_type::type2, dmrs_max_length::len2, false).size(), 58U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_table(dmrs_config_type::type2, dmrs_max_length::len2, true).size(), 6U);
}

TEST(pdsch_antenna_port_mapping_test, row_selection)
{
  EXPECT_EQ(get_pdsch_antenna_port_mapping_row_index(
                2U, 8U, dmrs_config_type::type1, dmrs_max_length::len1, false),
            2U);
  const pdsch_antenna_ports_mapping& two_layers =
      get_pdsch_antenna_port_mapping(2U, 8U, dmrs_config_type::type1, dmrs_max_length::len1, false);
  EXPECT_EQ(two_layers.nof_dmrs_cdm_groups_without_data, 1U);
  EXPECT_EQ(two_layers.nof_front_load_symbols, 1U);
  ASSERT_EQ(two_layers.dmrs_ports.size(), 2U);
  EXPECT_EQ(two_layers.dmrs_ports[0], 0U);
  EXPECT_EQ(two_layers.dmrs_ports[1], 1U);

  EXPECT_EQ(get_pdsch_antenna_port_mapping_row_index(
                4U, 8U, dmrs_config_type::type1, dmrs_max_length::len1, false),
            10U);
  const pdsch_antenna_ports_mapping& four_layers =
      get_pdsch_antenna_port_mapping(4U, 8U, dmrs_config_type::type1, dmrs_max_length::len1, false);
  EXPECT_EQ(four_layers.nof_dmrs_cdm_groups_without_data, 2U);
  EXPECT_EQ(four_layers.nof_front_load_symbols, 1U);
  ASSERT_EQ(four_layers.dmrs_ports.size(), 4U);
  EXPECT_EQ(four_layers.dmrs_ports[0], 0U);
  EXPECT_EQ(four_layers.dmrs_ports[3], 3U);

  EXPECT_EQ(get_pdsch_antenna_port_mapping_row_index(
                7U, 12U, dmrs_config_type::type2, dmrs_max_length::len2, true),
            4U);
  const pdsch_antenna_ports_mapping& seven_layers =
      get_pdsch_antenna_port_mapping(7U, 12U, dmrs_config_type::type2, dmrs_max_length::len2, true);
  EXPECT_EQ(seven_layers.nof_dmrs_cdm_groups_without_data, 2U);
  EXPECT_EQ(seven_layers.nof_front_load_symbols, 2U);
  ASSERT_EQ(seven_layers.dmrs_ports.size(), 7U);
  EXPECT_EQ(seven_layers.dmrs_ports[0], 0U);
  EXPECT_EQ(seven_layers.dmrs_ports[4], 6U);
  EXPECT_EQ(seven_layers.dmrs_ports[6], 8U);

  EXPECT_EQ(get_pdsch_antenna_port_mapping_row_index(
                2U, 8U, dmrs_config_type::type1, dmrs_max_length::len2, false),
            2U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_row_index(
                3U, 6U, dmrs_config_type::type2, dmrs_max_length::len1, false),
            9U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_row_index(
                5U, 8U, dmrs_config_type::type2, dmrs_max_length::len1, true),
            0U);
  EXPECT_EQ(get_pdsch_antenna_port_mapping_row_index(
                4U, 4U, dmrs_config_type::type2, dmrs_max_length::len2, false),
            10U);
}
