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

#include "srsran/ran/uci/uci_part2_size_calculator.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(uci_part2_size_calculator_zig_oracle, two_parameters_bit_order)
{
  uci_payload_type payload(6);
  payload.set(0, true);
  payload.set(1, true);
  payload.set(2, false);
  payload.set(3, true);

  uci_part2_size_description description = {};
  auto&                         entry       = description.entries.emplace_back();
  auto&                         p0          = entry.parameters.emplace_back();
  p0.offset                                 = 0;
  p0.width                                  = 2;
  auto& p1 = entry.parameters.emplace_back();
  p1.offset = 2;
  p1.width  = 2;
  for (unsigned i = 0; i != 16; ++i) {
    entry.map.push_back(static_cast<uint16_t>(100 + i));
  }
  ASSERT_TRUE(description.is_valid(6));

  // payload bits at offset 0..1 are [1,1] -> 3; offset 2..3 are [0,1] -> 1; index = (3 << 2) | 1 = 13.
  EXPECT_EQ(uci_part2_get_size(payload, description), 113U);
}

TEST(uci_part2_size_calculator_zig_oracle, two_entries_with_fixed_and_parameter)
{
  uci_payload_type payload(6);
  payload.set(0, true);

  uci_part2_size_description description = {};
  auto&                         fixed       = description.entries.emplace_back();
  auto&                         fixed_param = fixed.parameters.emplace_back();
  fixed_param.offset                        = 0;
  fixed_param.width                         = 0;
  fixed.map.push_back(3);

  auto& entry = description.entries.emplace_back();
  auto& p     = entry.parameters.emplace_back();
  p.offset    = 0;
  p.width     = 1;
  entry.map.push_back(5);
  entry.map.push_back(9);
  ASSERT_TRUE(description.is_valid(6));

  EXPECT_EQ(uci_part2_get_size(payload, description), 12U);
}
