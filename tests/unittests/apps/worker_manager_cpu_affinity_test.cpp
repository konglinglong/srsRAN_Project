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

#include "apps/services/worker_manager/cli11_cpu_affinities_parser_helper.h"
#include "srsran/support/executors/unique_thread.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(worker_manager_cpu_affinity_test, parses_single_and_list_from_available_cpus)
{
  auto available_ids = os_sched_affinity_bitmask::available_cpus().get_cpu_ids();
  ASSERT_FALSE(available_ids.empty());

  os_sched_affinity_bitmask mask;
  parse_affinity_mask(mask, std::to_string(available_ids.front()), "test_cpu");
  EXPECT_TRUE(mask.test(available_ids.front()));
  EXPECT_EQ(mask.count(), 1U);

  if (available_ids.size() >= 2) {
    os_sched_affinity_bitmask list_mask;
    parse_affinity_mask(list_mask,
                        std::to_string(available_ids[0]) + "," + std::to_string(available_ids[1]),
                        "test_cpu");
    EXPECT_TRUE(list_mask.test(available_ids[0]));
    EXPECT_TRUE(list_mask.test(available_ids[1]));
    EXPECT_EQ(list_mask.count(), 2U);
  }

  for (unsigned i = 0; i + 1 < available_ids.size(); ++i) {
    if (available_ids[i + 1] == available_ids[i] + 1) {
      os_sched_affinity_bitmask range_mask;
      parse_affinity_mask(range_mask,
                          std::to_string(available_ids[i]) + "-" + std::to_string(available_ids[i + 1]),
                          "test_cpu");
      EXPECT_TRUE(range_mask.test(available_ids[i]));
      EXPECT_TRUE(range_mask.test(available_ids[i + 1]));
      EXPECT_EQ(range_mask.count(), 2U);
      break;
    }
  }
}
