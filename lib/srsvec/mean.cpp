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

#include "srsran/srsvec/mean.h"
#include <numeric>
#ifdef SRSRAN_USE_ZIG_SRSVEC
#include "srsran/zig/srsvec.h"
#endif

using namespace srsran;
using namespace srsvec;

#ifdef SRSRAN_USE_ZIG_SRSVEC

float srsran::srsvec::detail::mean_f32(span<const float> x)
{
  float result = 0.0F;
  int   status = srsvec_zig_mean_f32(x.data(), x.size(), &result);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec mean_f32 failed with status {}", status);
  return result;
}

cf_t srsran::srsvec::detail::mean_cf32(span<const cf_t> x)
{
  float re     = 0.0F;
  float im     = 0.0F;
  int   status = srsvec_zig_mean_cf32(reinterpret_cast<const float*>(x.data()), x.size(), &re, &im);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec mean_cf32 failed with status {}", status);
  return cf_t(re, im);
}

#else

float srsran::srsvec::detail::mean_f32(span<const float> x)
{
  return std::accumulate(x.begin(), x.end(), 0.0F) / static_cast<float>(x.size());
}

cf_t srsran::srsvec::detail::mean_cf32(span<const cf_t> x)
{
  return std::accumulate(x.begin(), x.end(), cf_t(0.0F, 0.0F)) / static_cast<float>(x.size());
}

#endif
