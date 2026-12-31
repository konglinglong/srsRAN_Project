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

#include "srsran/ran/csi_rs/frequency_allocation_type.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(frequency_allocation_type_test, bit_position_scaling)
{
  csi_rs::freq_allocation_mask_type mask(12);
  mask.set(0);
  mask.set(3);
  mask.set(5);

  {
    csi_rs::freq_allocation_index_type dst;
    csi_rs::convert_freq_domain(dst, mask, 1);
    ASSERT_EQ(dst.size(), 3U);
    EXPECT_EQ(dst[0], 0U);
    EXPECT_EQ(dst[1], 3U);
    EXPECT_EQ(dst[2], 5U);
  }
  {
    csi_rs::freq_allocation_index_type dst;
    csi_rs::convert_freq_domain(dst, mask, 2);
    ASSERT_EQ(dst.size(), 3U);
    EXPECT_EQ(dst[0], 0U);
    EXPECT_EQ(dst[1], 3U);
    EXPECT_EQ(dst[2], 5U);
  }
  {
    csi_rs::freq_allocation_index_type dst;
    csi_rs::convert_freq_domain(dst, mask, 4);
    ASSERT_EQ(dst.size(), 3U);
    EXPECT_EQ(dst[0], 0U);
    EXPECT_EQ(dst[1], 12U);
    EXPECT_EQ(dst[2], 20U);
  }
  {
    csi_rs::freq_allocation_index_type dst;
    csi_rs::convert_freq_domain(dst, mask, 3);
    ASSERT_EQ(dst.size(), 3U);
    EXPECT_EQ(dst[0], 0U);
    EXPECT_EQ(dst[1], 6U);
    EXPECT_EQ(dst[2], 10U);
  }
}
