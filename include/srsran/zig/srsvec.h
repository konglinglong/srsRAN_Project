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

#pragma once

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/// \brief Return codes used by the Zig srsvec C ABI.
enum srsvec_zig_status {
  SRSVEC_ZIG_OK           = 0,
  SRSVEC_ZIG_INVALID_ARGS = -1,
};

/// \brief Adds two float vectors: z[i] = x[i] + y[i].
///
/// All pointers may be null only when len is zero. The caller owns all buffers and must ensure that they do not alias
/// in a way that changes the operation semantics.
int srsvec_zig_add_f32(float* z, const float* x, const float* y, size_t len);

/// \brief Adds two signed 16-bit integer vectors using two's-complement wrapping arithmetic.
int srsvec_zig_add_i16(int16_t* z, const int16_t* x, const int16_t* y, size_t len);

/// \brief Adds two signed 8-bit integer vectors using two's-complement wrapping arithmetic.
int srsvec_zig_add_i8(int8_t* z, const int8_t* x, const int8_t* y, size_t len);

/// \brief Adds two complex float vectors stored as interleaved (real, imag) float pairs.
///
/// len is the number of complex samples (2 * len floats per buffer).
int srsvec_zig_add_cf32(float* z, const float* x, const float* y, size_t len);

/// \brief Subtracts two float vectors: z[i] = x[i] - y[i].
int srsvec_zig_sub_f32(float* z, const float* x, const float* y, size_t len);

/// \brief Subtracts two signed 16-bit integer vectors using two's-complement wrapping arithmetic.
int srsvec_zig_sub_i16(int16_t* z, const int16_t* x, const int16_t* y, size_t len);

/// \brief Subtracts two signed 8-bit integer vectors using two's-complement wrapping arithmetic.
int srsvec_zig_sub_i8(int8_t* z, const int8_t* x, const int8_t* y, size_t len);

/// \brief Subtracts two complex float vectors stored as interleaved (real, imag) float pairs.
///
/// len is the number of complex samples (2 * len floats per buffer).
int srsvec_zig_sub_cf32(float* z, const float* x, const float* y, size_t len);

/// \brief Clips float samples to [-threshold, threshold].
///
/// On success, nof_clipped receives the number of clipped samples. Empty input succeeds with nof_clipped == 0.
int srsvec_zig_clip_f32(float* y, const float* x, size_t len, float threshold, unsigned* nof_clipped);

/// \brief Clips complex sample magnitudes to threshold, with interleaved (real, imag) float pairs.
///
/// len is the number of complex samples (2 * len floats per buffer). nof_clipped counts clipped complex samples.
int srsvec_zig_clip_magnitude_f32(float* y,
                                  const float* x,
                                  size_t len,
                                  float threshold,
                                  unsigned* nof_clipped);

#ifdef __cplusplus
}
#endif
