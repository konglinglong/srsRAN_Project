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

#include "srsran/srsvec/accumulate.h"
#include "srsran/support/srsran_test.h"
#include <numeric>

using namespace srsran;

static void test_accumulate(std::size_t N)
{
  std::vector<float> x(N);
  for (std::size_t i = 0; i != N; ++i) {
    x[i] = static_cast<float>(i % 13) * 0.25F - 1.5F;
  }

  double expected = 0.0;
  for (float v : x) {
    expected += static_cast<double>(v);
  }

  float result = srsvec::accumulate(x);
  TESTASSERT(std::abs(result - expected) < 1e-4, "accumulate mismatch: {} vs {}", result, expected);
}

static void test_accumulate_cf(std::size_t N)
{
  std::vector<cf_t> x(N);
  cf_t              expected(0.0F, 0.0F);
  for (std::size_t i = 0; i != N; ++i) {
    x[i] = cf_t(static_cast<float>(i % 7) * 0.5F - 1.0F, static_cast<float>(i % 5) * 0.25F - 0.5F);
    expected += x[i];
  }

  cf_t result = srsvec::accumulate(x);
  TESTASSERT(std::abs(result - expected) < 1e-4, "complex accumulate mismatch: {} vs {}", result, expected);
}

int main()
{
  std::vector<std::size_t> sizes = {0, 1, 5, 7, 19, 23, 257};

  for (std::size_t N : sizes) {
    test_accumulate(N);
    test_accumulate_cf(N);
  }
}
