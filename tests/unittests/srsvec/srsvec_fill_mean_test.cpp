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

#include "srsran/srsvec/fill.h"
#include "srsran/srsvec/mean.h"
#include "srsran/support/srsran_test.h"
#include <vector>

using namespace srsran;

int main()
{
  {
    std::vector<int> v(5, 0);
    srsvec::fill(v, 7);
    for (int value : v) {
      TESTASSERT_EQ(7, value);
    }
  }

  {
    std::vector<float> v(3, 0.0F);
    srsvec::fill(v, -2.5F);
    for (float value : v) {
      TESTASSERT_EQ(-2.5F, value);
    }
  }

  {
    std::vector<float> v = {1.0F, 2.0F, 3.0F, 4.0F};
    TESTASSERT(std::abs(srsvec::mean(v) - 2.5F) < 1e-6F);
  }

  {
    std::vector<cf_t> v = {cf_t(1.0F, 2.0F), cf_t(3.0F, 4.0F)};
    cf_t              result = srsvec::mean(v);
    TESTASSERT(std::abs(result - cf_t(2.0F, 3.0F)) < 1e-6F);
  }

  {
    std::vector<int> v = {1, 2, 3, 4};
    TESTASSERT(std::abs(srsvec::mean(v) - 2.5F) < 1e-6F);
  }
}
