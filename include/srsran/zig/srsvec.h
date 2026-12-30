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

/// \brief Sums interleaved complex float samples into out_re/out_im.
int srsvec_zig_accumulate_cf32(const float* x,
                               size_t len,
                               float* out_re,
                               float* out_im);

/// \brief Copies len bytes from src to dst.
int srsvec_zig_copy_bytes(uint8_t* dst, const uint8_t* src, size_t len);

/// \brief Fills len bytes by repeating value_size bytes from value.
int srsvec_zig_fill_bytes(uint8_t* dst, size_t len, const void* value, size_t value_size);

/// \brief Circularly shifts elements forward by shift positions.
int srsvec_zig_circ_shift_forward_bytes(uint8_t* out,
                                        const uint8_t* in,
                                        size_t nof_bytes,
                                        size_t elem_size,
                                        size_t shift);

/// \brief Circularly shifts elements backward by shift positions.
int srsvec_zig_circ_shift_backward_bytes(uint8_t* out,
                                         const uint8_t* in,
                                         size_t nof_bytes,
                                         size_t elem_size,
                                         size_t shift);

/// \brief Compares two byte buffers for equality.
int srsvec_zig_equal_bytes(const uint8_t* x, const uint8_t* y, size_t len, uint8_t* result);

/// \brief Computes the mean of non-empty float samples; empty input returns 0.
int srsvec_zig_mean_f32(const float* x, size_t len, float* out);

/// \brief Computes the mean of non-empty interleaved complex float samples.
int srsvec_zig_mean_cf32(const float* x, size_t len, float* out_re, float* out_im);

/// \brief Zeroes len bytes of buf.
int srsvec_zig_zero_bytes(uint8_t* buf, size_t len);

/// \brief Bitwise XOR of byte buffers.
int srsvec_zig_binary_xor_bytes(uint8_t* z, const uint8_t* x, const uint8_t* y, size_t len);

/// \brief Bitwise AND of byte buffers.
int srsvec_zig_binary_and_bytes(uint8_t* z, const uint8_t* x, const uint8_t* y, size_t len);

/// \brief Bitwise OR of byte buffers.
int srsvec_zig_binary_or_bytes(uint8_t* z, const uint8_t* x, const uint8_t* y, size_t len);

/// \brief Unpacks the lowest nof_bits of value, MSB first, into byte-per-bit output.
int srsvec_zig_bit_unpack_u32(uint8_t* bits, size_t bits_len, uint32_t value, unsigned nof_bits);

/// \brief Packs byte-per-bit input into the lowest nof_bits of value, MSB first.
int srsvec_zig_bit_pack_u32(const uint8_t* bits, size_t bits_len, unsigned nof_bits, uint32_t* value);

/// \brief Unpacks packed_bits from a packed byte buffer into byte-per-bit output.
int srsvec_zig_bit_unpack_bytes(uint8_t* unpacked,
                                size_t unpacked_len,
                                const uint8_t* packed,
                                size_t packed_bits,
                                size_t offset);

/// \brief Packs byte-per-bit input into a packed byte buffer at a bit offset.
int srsvec_zig_bit_pack_bytes(uint8_t* packed,
                              size_t packed_bits,
                              size_t offset,
                              const uint8_t* unpacked,
                              size_t unpacked_len);

/// \brief Copies bits from a packed byte buffer at startpos into output starting at bit zero.
int srsvec_zig_bit_copy_from_bytes(uint8_t* output,
                                   size_t output_bits,
                                   const uint8_t* input,
                                   size_t input_bits,
                                   size_t startpos);

/// \brief Copies nof_bits between bit buffers at arbitrary offsets.
int srsvec_zig_bit_copy_buffers(uint8_t* output,
                                size_t output_bits,
                                size_t out_offset,
                                const uint8_t* input,
                                size_t input_bits,
                                size_t in_offset,
                                size_t nof_bits);

/// \brief Converts scaled float samples to i16 with rounding.
int srsvec_zig_convert_f32_to_i16(int16_t* z, const float* x, size_t len, float scale);

/// \brief Converts i16 samples to scaled float.
int srsvec_zig_convert_i16_to_f32(float* z, const int16_t* x, size_t len, float scale);

/// \brief Converts float samples to bf16 bit patterns.
int srsvec_zig_convert_f32_to_bf16(uint16_t* z, const float* x, size_t len);

/// \brief Converts bf16 bit patterns to float samples.
int srsvec_zig_convert_bf16_to_f32(float* z, const uint16_t* x, size_t len);

/// \brief Converts scaled bf16 samples to i16 with rounding.
int srsvec_zig_convert_bf16_to_i16(int16_t* z, const uint16_t* x, size_t len, float scale);

/// \brief Converts i16 samples to bf16 using reciprocal scale.
int srsvec_zig_convert_i16_to_bf16(uint16_t* z, const int16_t* x, size_t len, float scale);

/// \brief Converts i16 samples to bf16 using a per-element scale.
int srsvec_zig_convert_i16_to_bf16_scaled(uint16_t* z,
                                          const int16_t* x,
                                          const float* scale,
                                          size_t len);

/// \brief Computes convolution same-section for real x and kernel.
int srsvec_zig_convolution_same_f32(float* out,
                                    const float* x,
                                    const float* y,
                                    size_t x_len,
                                    size_t y_len);

/// \brief Computes convolution same-section for real x and complex kernel.
int srsvec_zig_convolution_same_f32_cf32(float* out,
                                         const float* x,
                                         const float* y,
                                         size_t x_len,
                                         size_t y_len);

/// \brief Computes convolution same-section for complex x and real kernel.
int srsvec_zig_convolution_same_cf32_f32(float* out,
                                         const float* x,
                                         const float* y,
                                         size_t x_len,
                                         size_t y_len);

/// \brief Accumulates valid/central convolution product of real vectors into out.
int srsvec_zig_mac_f32(float* out, const float* x, const float* y, size_t x_len, size_t y_len);

/// \brief Accumulates valid/central convolution product of complex x and real y into complex out.
int srsvec_zig_mac_cf32_f32(float* out, const float* x, const float* y, size_t x_len, size_t y_len);

/// \brief Accumulates valid/central convolution product of real x and complex y into complex out.
int srsvec_zig_mac_f32_cf32(float* out, const float* x, const float* y, size_t x_len, size_t y_len);

/// \brief Computes complex dot product x * conj(y) for interleaved complex float samples.
int srsvec_zig_dot_prod_cf32(const float* x, const float* y, size_t len, float* out_re, float* out_im);

/// \brief Computes complex dot product x * conj(y) for complex float x and complex bf16 y.
int srsvec_zig_dot_prod_cf32_bf16(const float* x,
                                  const uint16_t* y,
                                  size_t len,
                                  float* out_re,
                                  float* out_im);

/// \brief Computes average power of interleaved complex float samples.
int srsvec_zig_average_power_cf32(const float* x, size_t len, float* out);

/// \brief Computes average power of interleaved complex bf16 samples.
int srsvec_zig_average_power_cbf16(const uint16_t* x, size_t len, float* out);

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
