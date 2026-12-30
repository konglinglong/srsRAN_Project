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

/// \brief Sums float samples into result; empty input produces 0.
int srsvec_zig_accumulate_f32(const float* x, size_t len, float* result);

/// \brief Multiplies a float vector by a scalar.
int srsvec_zig_sc_prod_f32(float* z, const float* x, float h, size_t len);

/// \brief Multiplies an i16 vector by a scalar using two's-complement wrapping arithmetic.
int srsvec_zig_sc_prod_i16(int16_t* z, const int16_t* x, int16_t h, size_t len);

/// \brief Multiplies interleaved complex float samples by a complex scalar.
int srsvec_zig_sc_prod_cf32(float* z, const float* x, float h_re, float h_im, size_t len);

/// \brief Multiplies interleaved complex bf16 samples by a complex float scalar.
int srsvec_zig_sc_prod_bf16_cf32(uint16_t* z,
                                 const uint16_t* x,
                                 float h_re,
                                 float h_im,
                                 size_t len);

/// \brief Multiplies interleaved complex bf16 samples by a float scalar.
int srsvec_zig_sc_prod_bf16_f32(uint16_t* z, const uint16_t* x, float h, size_t len);

/// \brief Scales interleaved complex float samples and converts them to complex bf16.
int srsvec_zig_sc_prod_cf32_to_bf16_f32(uint16_t* z, const float* x, float h, size_t len);

/// \brief Multiplies two float vectors entry-wise.
int srsvec_zig_prod_f32(float* z, const float* x, const float* y, size_t len);

/// \brief Multiplies two i16 vectors using two's-complement wrapping arithmetic.
int srsvec_zig_prod_i16(int16_t* z, const int16_t* x, const int16_t* y, size_t len);

/// \brief Multiplies two interleaved complex float vectors.
int srsvec_zig_prod_cf32(float* z, const float* x, const float* y, size_t len);

/// \brief Multiplies two interleaved complex float vectors, conjugating the second operand.
int srsvec_zig_prod_conj_cf32(float* z, const float* x, const float* y, size_t len);

/// \brief Multiplies complex samples by a complex exponential defined by normalized frequency and initial phase.
int srsvec_zig_prod_cexp_cf32(float* out,
                              const float* input,
                              size_t len,
                              float norm_freq,
                              float initial_phase);

/// \brief Divides two float vectors entry-wise, writing zero for abnormal inputs.
int srsvec_zig_divide_f32(float* result, const float* numerator, const float* denominator, size_t len);

/// \brief Computes squared modulus of interleaved (real, imag) complex float samples.
int srsvec_zig_modulus_square_f32(float* result, const float* input, size_t len);

/// \brief Computes squared modulus of interleaved complex float samples plus offset.
int srsvec_zig_modulus_square_and_add_f32(float* result,
                                          const float* input,
                                          const float* offset,
                                          size_t len);

/// \brief Computes squared modulus of interleaved (real, imag) bf16 bit-pattern samples.
int srsvec_zig_modulus_square_bf16(float* result, const uint16_t* input, size_t len);

/// \brief Computes squared modulus of interleaved complex bf16 samples plus offset.
int srsvec_zig_modulus_square_and_add_bf16(float* result,
                                           const uint16_t* input,
                                           const float* offset,
                                           size_t len);

/// \brief Computes and unwraps arguments of interleaved complex float samples.
int srsvec_zig_unwrap_arguments_f32(float* arguments, const float* cplx_numbers, size_t len);

/// \brief Finds the first occurrence of value, writing its index or len when not found.
int srsvec_zig_find_u8(const uint8_t* input, size_t len, uint8_t value, size_t* index);

/// \brief Finds the first complex sample with maximum squared magnitude.
///
/// len is the number of complex samples (2 * len floats). index is the complex sample index.
int srsvec_zig_max_abs_element_cf32(const float* x, size_t len, unsigned* index, float* value);

/// \brief Finds the first float with maximum value, matching the C++ zero-initialized maximum semantics.
int srsvec_zig_max_element_f32(const float* x, size_t len, unsigned* index, float* value);

/// \brief Counts complex samples where |real| or |imag| is greater than threshold.
///
/// len is the number of complex samples (2 * len floats).
int srsvec_zig_count_if_part_abs_gt_cf32(const float* x,
                                         size_t len,
                                         float threshold,
                                         unsigned* count);

#ifdef __cplusplus
}
#endif
