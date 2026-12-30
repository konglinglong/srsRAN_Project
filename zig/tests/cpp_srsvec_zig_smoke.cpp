/*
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
 */

#include "srsran/zig/srsvec.h"

#include <cassert>
#include <cmath>
#include <cstddef>
#include <cstdint>
#include <limits>

int main()
{
  {
    const float x[] = {1.0f, -2.5f, 3.25f, 0.0f, 7.0f};
    const float y[] = {2.0f, 4.5f, -1.25f, -0.0f, -7.5f};
    float       z[5] = {};
    assert(srsvec_zig_add_f32(z, x, y, 5) == SRSVEC_ZIG_OK);
    for (std::size_t i = 0; i != 5; ++i) {
      assert(z[i] == x[i] + y[i]);
    }
  }

  {
    const int16_t x[] = {std::numeric_limits<int16_t>::max(), std::numeric_limits<int16_t>::min(), -3, 4};
    const int16_t y[] = {1, -1, 5, -8};
    int16_t       z[4] = {};
    assert(srsvec_zig_add_i16(z, x, y, 4) == SRSVEC_ZIG_OK);
    assert(z[0] == std::numeric_limits<int16_t>::min());
    assert(z[1] == std::numeric_limits<int16_t>::max());
    assert(z[2] == 2);
    assert(z[3] == -4);
  }

  {
    const int8_t x[] = {std::numeric_limits<int8_t>::max(), std::numeric_limits<int8_t>::min(), -1, 2};
    const int8_t y[] = {1, -1, 3, -5};
    int8_t       z[4] = {};
    assert(srsvec_zig_add_i8(z, x, y, 4) == SRSVEC_ZIG_OK);
    assert(z[0] == std::numeric_limits<int8_t>::min());
    assert(z[1] == std::numeric_limits<int8_t>::max());
    assert(z[2] == 2);
    assert(z[3] == -3);
  }

  {
    const float x[] = {1.0f, 2.0f, -3.0f, 4.0f};
    const float y[] = {5.0f, -6.0f, 7.0f, -8.0f};
    float       z[4] = {};
    assert(srsvec_zig_add_cf32(z, x, y, 2) == SRSVEC_ZIG_OK);
    for (std::size_t i = 0; i != 4; ++i) {
      assert(z[i] == x[i] + y[i]);
    }
  }

  {
    assert(srsvec_zig_add_f32(nullptr, nullptr, nullptr, 0) == SRSVEC_ZIG_OK);
    assert(srsvec_zig_add_f32(nullptr, nullptr, nullptr, 1) == SRSVEC_ZIG_INVALID_ARGS);
  }

  return 0;
}
