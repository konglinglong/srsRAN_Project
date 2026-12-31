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

#include "srsran/ran/sch/sch_segmentation.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(sch_segmentation_test, segmentation_vectors)
{
  const sch_information info_100 = get_sch_segmentation_info(units::bits{100}, 0.5F);
  EXPECT_EQ(info_100.tb_crc_size.value(), 16U);
  EXPECT_EQ(info_100.base_graph, ldpc_base_graph_type::BG2);
  EXPECT_EQ(info_100.nof_cb, 1U);
  EXPECT_EQ(info_100.lifting_size, 20U);
  EXPECT_EQ(info_100.nof_bits_per_cb.value(), 200U);
  EXPECT_EQ(info_100.nof_filler_bits_per_cb.value(), 84U);

  const sch_information info_1000 = get_sch_segmentation_info(units::bits{1000}, 0.8F);
  EXPECT_EQ(info_1000.tb_crc_size.value(), 16U);
  EXPECT_EQ(info_1000.base_graph, ldpc_base_graph_type::BG1);
  EXPECT_EQ(info_1000.nof_cb, 1U);
  EXPECT_EQ(info_1000.lifting_size, 48U);
  EXPECT_EQ(info_1000.nof_bits_per_cb.value(), 1056U);
  EXPECT_EQ(info_1000.nof_filler_bits_per_cb.value(), 40U);

  const sch_information info_10000 = get_sch_segmentation_info(units::bits{10000}, 0.8F);
  EXPECT_EQ(info_10000.tb_crc_size.value(), 24U);
  EXPECT_EQ(info_10000.base_graph, ldpc_base_graph_type::BG1);
  EXPECT_EQ(info_10000.nof_cb, 2U);
  EXPECT_EQ(info_10000.lifting_size, 240U);
  EXPECT_EQ(info_10000.nof_bits_per_cb.value(), 5280U);
  EXPECT_EQ(info_10000.nof_filler_bits_per_cb.value(), 244U);

  const sch_information info_2000 = get_sch_segmentation_info(units::bits{2000}, 0.5F);
  EXPECT_EQ(info_2000.base_graph, ldpc_base_graph_type::BG2);
  EXPECT_EQ(info_2000.lifting_size, 208U);
  EXPECT_EQ(info_2000.nof_bits_per_cb.value(), 2080U);
  EXPECT_EQ(info_2000.nof_filler_bits_per_cb.value(), 64U);
}
