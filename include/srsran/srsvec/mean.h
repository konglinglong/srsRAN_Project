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

#include "srsran/adt/complex.h"
#include "srsran/srsvec/type_traits.h"
#include "srsran/support/srsran_assert.h"
#include <numeric>
#include <type_traits>
#ifdef SRSRAN_USE_ZIG_SRSVEC
#include "srsran/zig/srsvec.h"
#endif

namespace srsran {
namespace srsvec {

namespace detail {

inline float mean_f32(span<const float> x)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  float result = 0.0F;
  int   status = srsvec_zig_mean_f32(x.data(), x.size(), &result);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec mean_f32 failed with status {}", status);
  return result;
#else
  return std::accumulate(x.begin(), x.end(), 0.0F) / static_cast<float>(x.size());
#endif
}

inline cf_t mean_cf32(span<const cf_t> x)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  float re     = 0.0F;
  float im     = 0.0F;
  int   status = srsvec_zig_mean_cf32(reinterpret_cast<const float*>(x.data()), x.size(), &re, &im);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec mean_cf32 failed with status {}", status);
  return cf_t(re, im);
#else
  return std::accumulate(x.begin(), x.end(), cf_t(0.0F, 0.0F)) / static_cast<float>(x.size());
#endif
}

} // namespace detail

/// \brief Computes the mean of the values in the given sequence.
///
/// \tparam T Type of the input sequence, compatible with a span of arithmetic or cf_t typed values.
/// \param  x Sequence of values to compute the mean of.
/// \return   The mean value of the given sequence.
/// \remark For sequences of floating-point (including complex) values, the output type is the same as the value type
/// of the input. For integer-valued sequences, the output type is \c float.
template <typename T>
auto mean(const T& x)
{
  static_assert(is_arithmetic_span_compatible<T>::value || is_complex_span_compatible<T>::value,
                "The input type is not compatible with a span of arithmetic/cf_t values.");

  using DataType = typename T::value_type;

  using MeanType1 = typename std::conditional<is_complex<typename T::value_type>::value, DataType, float>::type;
  using MeanType  = typename std::conditional<std::is_floating_point<DataType>::value, DataType, MeanType1>::type;

  srsran_assert(!x.empty(), "The input span cannot be empty.");

  if constexpr (std::is_same_v<DataType, float>) {
    return detail::mean_f32(span<const float>(x.data(), x.size()));
  } else if constexpr (std::is_same_v<DataType, cf_t>) {
    return detail::mean_cf32(span<const cf_t>(x.data(), x.size()));
  } else {
    return std::accumulate(x.begin(), x.end(), static_cast<MeanType>(0)) / static_cast<MeanType>(x.size());
  }
}

} // namespace srsvec
} // namespace srsran
