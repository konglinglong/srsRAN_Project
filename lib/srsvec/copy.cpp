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

#include "srsran/srsvec/copy.h"
#include "srsran/srsvec/fill.h"
#include "srsran/srsvec/zero.h"
#include <cstring>
#ifdef SRSRAN_USE_ZIG_SRSVEC
#include "srsran/zig/srsvec.h"
#endif

using namespace srsran;

void srsran::srsvec::detail::copy_bytes(void* dst, const void* src, std::size_t nof_bytes)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  int status = srsvec_zig_copy_bytes(
      reinterpret_cast<uint8_t*>(dst), reinterpret_cast<const uint8_t*>(src), nof_bytes);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec copy_bytes failed with status {}", status);
#else
  std::memcpy(dst, src, nof_bytes);
#endif
}

void srsran::srsvec::detail::zero_bytes(void* dst, std::size_t nof_bytes)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  int status = srsvec_zig_zero_bytes(reinterpret_cast<uint8_t*>(dst), nof_bytes);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec zero_bytes failed with status {}", status);
#else
  std::memset(dst, 0, nof_bytes);
#endif
}

void srsran::srsvec::detail::fill_bytes(void* dst, std::size_t nof_bytes, const void* value, std::size_t value_size)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  int status =
      srsvec_zig_fill_bytes(reinterpret_cast<uint8_t*>(dst), nof_bytes, value, value_size);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec fill_bytes failed with status {}", status);
#else
  auto*       out = static_cast<uint8_t*>(dst);
  const auto* val = static_cast<const uint8_t*>(value);
  for (std::size_t i = 0; i != nof_bytes; i += value_size) {
    std::memcpy(out + i, val, value_size);
  }
#endif
}
