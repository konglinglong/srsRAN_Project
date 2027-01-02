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

#pragma once

#include "srsran/srsvec/types.h"
#include "srsran/srsvec/simd.h"
#include "srsran/support/srsran_assert.h"
#include <cmath>
#ifdef SRSRAN_USE_ZIG_SRSVEC
#include "srsran/zig/srsvec.h"
#endif

namespace srsran {
namespace srsvec {

/// \brief Element-wise division between two sequences.
///
/// The result of the division is zero if the numerator or the denominator is abnormal.
///
/// \param[out] result      Division result.
/// \param[in]  numerator   Division numerator.
/// \param[in]  denominator Division denominator.
/// \remark An assertion is triggered if \c numerator, \c denominator, and \c result do not have the same number of
/// elements.
#ifndef SRSRAN_USE_ZIG_SRSVEC
inline void divide_fff_simd(float* result, const float* num, const float* den, std::size_t len)
{
  std::size_t i = 0;
#if SRSRAN_SIMD_F_SIZE
  for (; i + SRSRAN_SIMD_F_SIZE < len + 1; i += SRSRAN_SIMD_F_SIZE) {
    simd_f_t num_simd = srsran_simd_f_loadu(num + i);
    simd_f_t den_simd = srsran_simd_f_loadu(den + i);
    simd_f_t r        = srsran_simd_f_mul(num_simd, srsran_simd_f_rcp(den_simd));
    srsran_simd_f_storeu(result + i, r);
  }
#endif
  for (; i != len; ++i) {
    if (!std::isnormal(num[i]) || !std::isnormal(den[i])) {
      result[i] = 0.0F;
      continue;
    }
    result[i] = num[i] / den[i];
  }
}
#endif

inline void divide(span<float> result, span<const float> numerator, span<const float> denominator)
{
  srsran_srsvec_assert_size(result, numerator);
  srsran_srsvec_assert_size(result, denominator);
#ifdef SRSRAN_USE_ZIG_SRSVEC
  int status = srsvec_zig_divide_f32(result.data(), numerator.data(), denominator.data(), result.size());
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec divide_f32 failed with status {}", status);
#else
  divide_fff_simd(result.data(), numerator.data(), denominator.data(), result.size());
#endif
}

} // namespace srsvec
} // namespace srsran
