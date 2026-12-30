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

#include "srsran/srsvec/circ_shift.h"
#include "srsran/srsvec/compare.h"
#include "srsran/support/srsran_test.h"
#include <vector>

using namespace srsran;

int main()
{
  {
    std::vector<uint16_t> input = {0, 1, 2, 3, 4, 5};
    std::vector<uint16_t> output(input.size());

    srsvec::circ_shift_forward(output, input, 2);
    const std::vector<uint16_t> expected_forward = {4, 5, 0, 1, 2, 3};
    TESTASSERT(output == expected_forward);

    srsvec::circ_shift_backward(output, input, 2);
    const std::vector<uint16_t> expected_backward = {2, 3, 4, 5, 0, 1};
    TESTASSERT(output == expected_backward);
  }

  {
    const std::vector<int> a = {1, 2, 3, 4};
    const std::vector<int> b = {1, 2, 3, 4};
    const std::vector<int> c = {1, 2, 9, 4};
    TESTASSERT(srsvec::equal(a, b));
    TESTASSERT(!srsvec::equal(a, c));

    const std::vector<float> fa = {1.0F, -0.0F, 3.0F};
    const std::vector<float> fb = {1.0F, 0.0F, 3.0F};
    const std::vector<float> fc = {1.0F, 0.0F, 4.0F};
    TESTASSERT(srsvec::equal(fa, fb));
    TESTASSERT(!srsvec::equal(fa, fc));
  }
}
