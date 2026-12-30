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

#include "srsran/srsvec/binary.h"
#ifdef SRSRAN_USE_ZIG_SRSVEC
#include "srsran/zig/srsvec.h"
#endif

using namespace srsran;

#ifdef SRSRAN_USE_ZIG_SRSVEC

void srsran::srsvec::detail::binary_xor_bytes(void* z, const void* x, const void* y, std::size_t nof_bytes)
{
  int status = srsvec_zig_binary_xor_bytes(
      reinterpret_cast<uint8_t*>(z), reinterpret_cast<const uint8_t*>(x), reinterpret_cast<const uint8_t*>(y), nof_bytes);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec binary_xor_bytes failed with status {}", status);
}

void srsran::srsvec::detail::binary_and_bytes(void* z, const void* x, const void* y, std::size_t nof_bytes)
{
  int status = srsvec_zig_binary_and_bytes(
      reinterpret_cast<uint8_t*>(z), reinterpret_cast<const uint8_t*>(x), reinterpret_cast<const uint8_t*>(y), nof_bytes);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec binary_and_bytes failed with status {}", status);
}

void srsran::srsvec::detail::binary_or_bytes(void* z, const void* x, const void* y, std::size_t nof_bytes)
{
  int status = srsvec_zig_binary_or_bytes(
      reinterpret_cast<uint8_t*>(z), reinterpret_cast<const uint8_t*>(x), reinterpret_cast<const uint8_t*>(y), nof_bytes);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec binary_or_bytes failed with status {}", status);
}

#else

void srsran::srsvec::detail::binary_xor_bytes(void* z, const void* x, const void* y, std::size_t nof_bytes)
{
  auto*       out = static_cast<uint8_t*>(z);
  const auto* in1 = static_cast<const uint8_t*>(x);
  const auto* in2 = static_cast<const uint8_t*>(y);
  for (std::size_t i = 0; i != nof_bytes; ++i) {
    out[i] = in1[i] ^ in2[i];
  }
}

void srsran::srsvec::detail::binary_and_bytes(void* z, const void* x, const void* y, std::size_t nof_bytes)
{
  auto*       out = static_cast<uint8_t*>(z);
  const auto* in1 = static_cast<const uint8_t*>(x);
  const auto* in2 = static_cast<const uint8_t*>(y);
  for (std::size_t i = 0; i != nof_bytes; ++i) {
    out[i] = in1[i] & in2[i];
  }
}

void srsran::srsvec::detail::binary_or_bytes(void* z, const void* x, const void* y, std::size_t nof_bytes)
{
  auto*       out = static_cast<uint8_t*>(z);
  const auto* in1 = static_cast<const uint8_t*>(x);
  const auto* in2 = static_cast<const uint8_t*>(y);
  for (std::size_t i = 0; i != nof_bytes; ++i) {
    out[i] = in1[i] | in2[i];
  }
}

#endif
