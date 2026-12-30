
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

#include "srsran/srsvec/convolution.h"
#include "srsran/srsvec/simd.h"
#ifdef SRSRAN_USE_ZIG_SRSVEC
#include "srsran/zig/srsvec.h"
#endif

using namespace srsran;
using namespace srsvec;

#ifdef SRSRAN_USE_ZIG_SRSVEC

void srsran::srsvec::detail::multiply_and_accumulate(span<float> out, span<const float> x, span<const float> y)
{
  int status = srsvec_zig_mac_f32(out.data(), x.data(), y.data(), x.size(), y.size());
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec mac_f32 failed with status {}", status);
}

void srsran::srsvec::detail::multiply_and_accumulate(span<cf_t> out, span<const cf_t> x, span<const float> y)
{
  int status = srsvec_zig_mac_cf32_f32(reinterpret_cast<float*>(out.data()),
                                       reinterpret_cast<const float*>(x.data()),
                                       y.data(),
                                       x.size(),
                                       y.size());
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec mac_cf32_f32 failed with status {}", status);
}

void srsran::srsvec::detail::multiply_and_accumulate(span<cf_t> out, span<const float> x, span<const cf_t> y)
{
  int status = srsvec_zig_mac_f32_cf32(reinterpret_cast<float*>(out.data()),
                                       x.data(),
                                       reinterpret_cast<const float*>(y.data()),
                                       x.size(),
                                       y.size());
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec mac_f32_cf32 failed with status {}", status);
}

#else

void srsran::srsvec::detail::multiply_and_accumulate(span<float> out, span<const float> x, span<const float> y)
{
  unsigned y_mid     = y.size() / 2;
  unsigned out_start = y_mid - (y.size() % 2 == 0 ? 1 : 0);

  for (unsigned m = 0, m_end = y.size(); m != m_end; ++m) {
    int y_index = y.size() - 1 - m;

    unsigned x_start = m;
    unsigned x_end   = std::min(x.size(), x.size() - y.size() + m + 1);

    span<const float> x_chunk = x.subspan(x_start, x_end - x_start);

    for (unsigned i = 0, i_end = x_chunk.size(); i != i_end; ++i) {
      out[i + out_start] += x_chunk[i] * y[y_index];
    }
  }
}

void srsran::srsvec::detail::multiply_and_accumulate(span<cf_t> out, span<const cf_t> x, span<const float> y)
{
  unsigned y_mid     = y.size() / 2;
  unsigned out_start = (y_mid - (y.size() % 2 == 0 ? 1 : 0)) * 2;

  span<float> out_float(reinterpret_cast<float*>(out.data()), 2 * out.size());

  span<const float> x_float(reinterpret_cast<const float*>(x.data()), 2 * x.size());
  unsigned          i_x = 0;
#if SRSRAN_SIMD_F_SIZE
  unsigned out_end = (x.size() - y.size()) * 2;
  for (unsigned i_x_end = (out_end / SRSRAN_SIMD_F_SIZE) * SRSRAN_SIMD_F_SIZE; i_x != i_x_end;
       i_x += SRSRAN_SIMD_F_SIZE) {
    simd_f_t result = srsran_simd_f_zero();
    auto     y_it   = y.rbegin();
    for (unsigned i_y = 0, i_y_end = y.size(); i_y != i_y_end; ++i_y) {
      simd_f_t y_vector = srsran_simd_f_set1(*y_it++);
      simd_f_t x_vals   = srsran_simd_f_loadu(x_float.data() + i_x + (i_y * 2));
      simd_f_t partial  = srsran_simd_f_mul(x_vals, y_vector);
      result            = srsran_simd_f_add(result, partial);
    }
    srsran_simd_f_storeu(out_float.data() + out_start + i_x, result);
  }
#endif
  unsigned extra = out_start + i_x;
  for (unsigned i_y = 0, i_y_end = y.size(); i_y != i_y_end; ++i_y) {
    unsigned y_index = y.size() - 1 - i_y;
    unsigned x_start = (extra - out_start) + (i_y * 2);
    unsigned x_end   = (std::min(x.size(), x.size() - y.size() + i_y + 1)) * 2;
    unsigned count   = 0;
    i_x              = x_start;
    for (unsigned i_end = x_end; i_x != i_end; ++i_x) {
      out_float[extra + count] += x_float[i_x] * y[y_index];
      ++count;
    }
  }
}

void srsran::srsvec::detail::multiply_and_accumulate(span<cf_t> out, span<const float> x, span<const cf_t> y)
{
  unsigned y_mid     = y.size() / 2;
  unsigned out_start = y_mid - (y.size() % 2 == 0 ? 1 : 0);

  for (unsigned m = 0, m_end = y.size(); m != m_end; ++m) {
    int y_index = y.size() - 1 - m;

    unsigned x_start = m;
    unsigned x_end   = std::min(x.size(), x.size() - y.size() + m + 1);

    span<const float> x_chunk = x.subspan(x_start, x_end - x_start);

    for (unsigned i = 0, i_end = x_chunk.size(); i != i_end; ++i) {
      out[i + out_start] += x_chunk[i] * y[y_index];
    }
  }
}

#endif

#ifdef SRSRAN_USE_ZIG_SRSVEC

void srsran::srsvec::detail::convolution_same_f32_f32(span<float> out, span<const float> x, span<const float> y)
{
  int status = srsvec_zig_convolution_same_f32(out.data(), x.data(), y.data(), x.size(), y.size());
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec convolution_same_f32 failed with status {}", status);
}

void srsran::srsvec::detail::convolution_same_f32_cf32(span<cf_t> out, span<const float> x, span<const cf_t> y)
{
  int status = srsvec_zig_convolution_same_f32_cf32(reinterpret_cast<float*>(out.data()),
                                                    x.data(),
                                                    reinterpret_cast<const float*>(y.data()),
                                                    x.size(),
                                                    y.size());
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec convolution_same_f32_cf32 failed with status {}", status);
}

void srsran::srsvec::detail::convolution_same_cf32_f32(span<cf_t> out, span<const cf_t> x, span<const float> y)
{
  int status = srsvec_zig_convolution_same_cf32_f32(reinterpret_cast<float*>(out.data()),
                                                    reinterpret_cast<const float*>(x.data()),
                                                    y.data(),
                                                    x.size(),
                                                    y.size());
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec convolution_same_cf32_f32 failed with status {}", status);
}

#else

namespace {

template <typename Out, typename X, typename Y>
void convolution_same_fallback(span<Out> out, span<const X> x, span<const Y> y)
{
  srsvec::zero(out);
  Out init = 0;

  unsigned y_size  = y.size();
  unsigned x_size  = x.size();
  unsigned y_mid   = y_size / 2;
  unsigned i_out   = 0;
  unsigned out_end = x_size - y_mid;

  for (unsigned n_els = y_mid + 1; n_els != y_size; ++n_els) {
    span<const Y> y_local = y.first(n_els);
    span<const X> x_local = x.first(n_els);
    out[i_out++]          = std::inner_product(x_local.begin(), x_local.end(), y_local.rbegin(), init);
  }

  srsvec::detail::multiply_and_accumulate(out, x, y);

  unsigned start = i_out;
  for (unsigned n_els = x_size - out_end + start; n_els != start; --n_els) {
    span<const Y> y_local = y.last(n_els);
    span<const X> x_local = x.last(n_els);
    out[out_end++]        = std::inner_product(x_local.begin(), x_local.end(), y_local.rbegin(), init);
  }
}

} // namespace

void srsran::srsvec::detail::convolution_same_f32_f32(span<float> out, span<const float> x, span<const float> y)
{
  convolution_same_fallback(out, x, y);
}

void srsran::srsvec::detail::convolution_same_f32_cf32(span<cf_t> out, span<const float> x, span<const cf_t> y)
{
  convolution_same_fallback(out, x, y);
}

void srsran::srsvec::detail::convolution_same_cf32_f32(span<cf_t> out, span<const cf_t> x, span<const float> y)
{
  convolution_same_fallback(out, x, y);
}

#endif
