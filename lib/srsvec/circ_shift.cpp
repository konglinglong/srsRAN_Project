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

#include "srsran/srsvec/circ_shift.h"
#include <cstring>
#ifdef SRSRAN_USE_ZIG_SRSVEC
#include "srsran/zig/srsvec.h"
#endif

using namespace srsran;

void srsran::srsvec::detail::circ_shift_forward_bytes(
    void* out, const void* in, std::size_t nof_bytes, std::size_t elem_size, unsigned shift)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  int status = srsvec_zig_circ_shift_forward_bytes(
      reinterpret_cast<uint8_t*>(out), reinterpret_cast<const uint8_t*>(in), nof_bytes, elem_size, shift);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec circ_shift_forward_bytes failed with status {}", status);
#else
  auto*       dst = static_cast<uint8_t*>(out);
  const auto* src = static_cast<const uint8_t*>(in);
  const std::size_t nof_elements = nof_bytes / elem_size;
  const std::size_t head        = static_cast<std::size_t>(shift) * elem_size;
  std::memcpy(dst, src + nof_bytes - head, head);
  std::memcpy(dst + head, src, nof_bytes - head);
  (void)nof_elements;
#endif
}

void srsran::srsvec::detail::circ_shift_backward_bytes(
    void* out, const void* in, std::size_t nof_bytes, std::size_t elem_size, unsigned shift)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  int status = srsvec_zig_circ_shift_backward_bytes(
      reinterpret_cast<uint8_t*>(out), reinterpret_cast<const uint8_t*>(in), nof_bytes, elem_size, shift);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec circ_shift_backward_bytes failed with status {}", status);
#else
  auto*       dst = static_cast<uint8_t*>(out);
  const auto* src = static_cast<const uint8_t*>(in);
  const std::size_t first = (nof_bytes / elem_size - shift) * elem_size;
  std::memcpy(dst, src + static_cast<std::size_t>(shift) * elem_size, first);
  std::memcpy(dst + first, src, static_cast<std::size_t>(shift) * elem_size);
#endif
}
