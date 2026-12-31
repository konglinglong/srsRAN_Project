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

#include "srsran/ran/drx_config.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(drx_config_test, valid_long_cycle_values)
{
  const auto values = drx_helper::valid_long_cycle_values();
  ASSERT_EQ(values.size(), 20U);
  EXPECT_EQ(values[0], std::chrono::milliseconds{10});
  EXPECT_EQ(values[1], std::chrono::milliseconds{20});
  EXPECT_EQ(values[10], std::chrono::milliseconds{256});
  EXPECT_EQ(values[13], std::chrono::milliseconds{640});
  EXPECT_EQ(values[19], std::chrono::milliseconds{10240});
}

TEST(drx_config_test, valid_on_duration_timer_values)
{
  const auto values = drx_helper::valid_on_duration_timer_values();
  ASSERT_EQ(values.size(), 24U);
  EXPECT_EQ(values[0], std::chrono::milliseconds{1});
  EXPECT_EQ(values[7], std::chrono::milliseconds{10});
  EXPECT_EQ(values[16], std::chrono::milliseconds{300});
  EXPECT_EQ(values[23], std::chrono::milliseconds{1600});
}

TEST(drx_config_test, valid_inactivity_timer_values)
{
  const auto values = drx_helper::valid_inactivity_timer_values();
  ASSERT_EQ(values.size(), 23U);
  EXPECT_EQ(values[0], std::chrono::milliseconds{0});
  EXPECT_EQ(values[1], std::chrono::milliseconds{1});
  EXPECT_EQ(values[19], std::chrono::milliseconds{750});
  EXPECT_EQ(values[22], std::chrono::milliseconds{2560});
}

TEST(drx_config_test, valid_retx_timer_values)
{
  const auto values = drx_helper::valid_retx_timer_values();
  ASSERT_EQ(values.size(), 17U);
  EXPECT_EQ(values[0], 0U);
  EXPECT_EQ(values[8], 33U);
  EXPECT_EQ(values[16], 320U);
}
