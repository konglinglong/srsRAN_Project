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
#include "srsran/srsvec/simd.h"
#include "srsran/support/srsran_assert.h"
#include <numeric>
#ifdef SRSRAN_USE_ZIG_SRSVEC
#include "srsran/zig/srsvec.h"
#endif

using namespace srsran;
using namespace srsvec;

#ifndef SRSRAN_USE_ZIG_SRSVEC
static float accumulate_f_simd(const float* x, unsigned len)
{
  float    result = 0;
  unsigned i      = 0;

#if SRSRAN_SIMD_F_SIZE
  if (len >= SRSRAN_SIMD_F_SIZE) {
    simd_f_t simd_result = srsran_simd_f_loadu(x + i);
    i += SRSRAN_SIMD_F_SIZE;

    for (unsigned simd_end = SRSRAN_SIMD_F_SIZE * (len / SRSRAN_SIMD_F_SIZE); i != simd_end; i += SRSRAN_SIMD_F_SIZE) {
      simd_f_t simd_x = srsran_simd_f_loadu(x + i);

      simd_result = srsran_simd_f_add(simd_x, simd_result);
    }

    alignas(SIMD_BYTE_ALIGN) std::array<float, SRSRAN_SIMD_F_SIZE> simd_vector_sum;
    srsran_simd_f_store(simd_vector_sum.data(), simd_result);
    result = std::accumulate(simd_vector_sum.begin(), simd_vector_sum.end(), result);
  }
#endif // SRSRAN_SIMD_F_SIZE

  for (; i != len; ++i) {
    result += x[i];
  }

  return result;
}
#endif

float srsran::srsvec::accumulate(span<const float> x)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  float result = 0.0F;
  int   status = srsvec_zig_accumulate_f32(x.data(), x.size(), &result);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec accumulate_f32 failed with status {}", status);
  return result;
#else
  return accumulate_f_simd(x.data(), x.size());
#endif
}

cf_t srsran::srsvec::accumulate(span<const cf_t> x)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  float re     = 0.0F;
  float im     = 0.0F;
  int   status = srsvec_zig_accumulate_cf32(reinterpret_cast<const float*>(x.data()), x.size(), &re, &im);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec accumulate_cf32 failed with status {}", status);
  return cf_t(re, im);
#else
  return std::accumulate(x.begin(), x.end(), cf_t());
#endif
}
