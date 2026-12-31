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

#include "srsran/ran/pusch/pusch_antenna_ports_mapping.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(pusch_antenna_port_mapping_test, antenna_ports_row)
{
  EXPECT_EQ(get_pusch_antenna_port_mapping_row_index(1, true, dmrs_config_type::type1, dmrs_max_length::len1), 0U);
  EXPECT_EQ(get_pusch_antenna_port_mapping_row_index(1, false, dmrs_config_type::type1, dmrs_max_length::len1), 2U);
}

TEST(pusch_antenna_port_mapping_test, precoding_info_row)
{
  EXPECT_EQ(
      get_pusch_precoding_info_row_index(1, 1, srs_resource_configuration::one_two_four_enum::four, 7U), 7U);
  EXPECT_EQ(
      get_pusch_precoding_info_row_index(1, 1, srs_resource_configuration::one_two_four_enum::two, 27U), 27U);
}
