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

#include "srsran/ran/pusch/pusch_uci_beta_offset.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(pusch_uci_beta_offset_test, harq_ack_table)
{
  const float expected[] = {1.0F,
                            2.0F,
                            2.5F,
                            3.125F,
                            4.0F,
                            5.0F,
                            6.25F,
                            8.0F,
                            10.0F,
                            12.625F,
                            15.875F,
                            20.0F,
                            31.0F,
                            50.0F,
                            80.0F,
                            126.0F};
  for (unsigned i = 0; i != 16; ++i) {
    EXPECT_EQ(beta_harq_ack_to_float(i), expected[i]);
  }
}

TEST(pusch_uci_beta_offset_test, csi_table)
{
  const float expected[] = {1.125F, 1.25F, 1.375F, 1.625F, 1.75F, 2.0F, 2.25F, 2.5F, 2.875F, 3.125F,
                            3.5F,   4.0F,  5.0F,   6.25F,  8.0F,  10.0F, 12.625F, 15.875F, 20.0F};
  for (unsigned i = 0; i != 19; ++i) {
    EXPECT_EQ(beta_csi_to_float(i), expected[i]);
  }
}
