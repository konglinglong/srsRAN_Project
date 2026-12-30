/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#pragma once

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/// \brief Return codes used by the Zig support C ABI.
enum srsran_support_zig_status {
  SRSRAN_SUPPORT_ZIG_OK            = 0,
  SRSRAN_SUPPORT_ZIG_INVALID_ARGS  = -1,
  SRSRAN_SUPPORT_ZIG_NOT_FOUND     = -2,
};

/// \brief Finds the smallest prime number strictly greater than n.
/// \return SRSRAN_SUPPORT_ZIG_OK and writes the result to out, or SRSRAN_SUPPORT_ZIG_NOT_FOUND.
int srsran_support_zig_prime_greater_than(unsigned n, unsigned* out);

/// \brief Finds the largest prime number strictly smaller than n (precondition n < 3299).
/// \return SRSRAN_SUPPORT_ZIG_OK and writes the result to out, or SRSRAN_SUPPORT_ZIG_INVALID_ARGS.
int srsran_support_zig_prime_lower_than(unsigned n, unsigned* out);

/// \brief Callbacks used by the Zig bit_encoder implementation.
struct srsran_support_zig_bit_writer {
  void* ctx;
  /// Appends one zero byte to the underlying byte buffer. Returns non-zero on success.
  int (*append_zero_byte)(void* ctx);
  /// Adds val to the last byte of the underlying byte buffer. Returns non-zero on success.
  int (*add_last_byte)(void* ctx, uint8_t val);
};

/// \brief Appends n_bits of val (MSB first) into a bit stream.
/// \return non-zero on success, zero if the underlying byte buffer cannot grow.
int srsran_support_zig_bit_encode_pack(const struct srsran_support_zig_bit_writer* writer,
                                       uint8_t*                                     offset,
                                       uint64_t                                     val,
                                       uint32_t                                     n_bits);

/// \brief Advances a bit decoder cursor by n_bits bits.
/// \return non-zero on success and writes the number of bytes to advance to bytes_to_advance.
int srsran_support_zig_bit_decode_advance(uint8_t* offset,
                                          size_t   remaining_bytes,
                                          uint32_t n_bits,
                                          size_t*  bytes_to_advance);

/// \brief Callbacks used by the Zig bit_decoder implementation.
struct srsran_support_zig_bit_reader {
  void* ctx;
  int (*is_end)(void* ctx);
  uint8_t (*current_byte)(void* ctx);
  void (*advance_byte)(void* ctx);
};

/// \brief Reads n_bits (MSB first) from a bit decoder stream into *out.
/// \return non-zero on success, zero if the stream ended before all bits were read.
int srsran_support_zig_bit_decode_bits(const struct srsran_support_zig_bit_reader* reader,
                                       uint8_t*                                    offset,
                                       uint32_t                                    n_bits,
                                       uint64_t*                                   out);

/// \brief Reads len bytes from a bit decoder stream (aligned or unaligned).
/// \return non-zero on success, zero if the stream ended before all bytes were read.
int srsran_support_zig_bit_decode_bytes(const struct srsran_support_zig_bit_reader* reader,
                                        uint8_t*                                    offset,
                                        uint8_t*                                    out,
                                        size_t                                      len,
                                        size_t                                      remaining_bytes);

#ifdef __cplusplus
}
#endif
