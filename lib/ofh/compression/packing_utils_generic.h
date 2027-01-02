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

#include "srsran/adt/bit_buffer.h"
#include "srsran/adt/span.h"
#include "srsran/support/units.h"
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif
#include <algorithm>

namespace srsran {
namespace ofh {

/// Packs the given IQ samples into the given bit buffer object.
inline void pack_bytes(bit_buffer& buffer, span<const int16_t> compressed_iq, unsigned iq_width)
{
#ifdef SRSRAN_USE_ZIG_OFH
  span<uint8_t> dst = buffer.get_buffer();
  int32_t        status =
      srsran_ofh_zig_pack_bits(dst.data(), dst.size(), compressed_iq.data(), compressed_iq.size(), iq_width);
  srsran_assert(status == 1, "Zig OFH pack_bits failed with status {}", status);
  return;
#else
  static constexpr unsigned NUM_BITS_IN_BYTE = units::bytes(1).to_bits().value();

  unsigned start_pos = 0;
  for (int16_t sample : compressed_iq) {
    unsigned left_to_pack = iq_width;

    while (left_to_pack != 0) {
      unsigned nbits  = std::min(NUM_BITS_IN_BYTE, left_to_pack);
      uint8_t  masked = static_cast<uint8_t>(sample & 0x00ff);
      if (left_to_pack > NUM_BITS_IN_BYTE) {
        masked = sample >> (left_to_pack - NUM_BITS_IN_BYTE);
        sample &= mask_lsb_ones<uint16_t>(left_to_pack - NUM_BITS_IN_BYTE);
      }
      buffer.insert(masked, start_pos, nbits);
      start_pos += nbits;
      left_to_pack -= nbits;
    }
  }

  // Clear tail bits of the last used byte.
  if (start_pos % NUM_BITS_IN_BYTE) {
    unsigned nbits = NUM_BITS_IN_BYTE - start_pos % NUM_BITS_IN_BYTE;
    buffer.insert(uint8_t(0), start_pos, nbits);
  }
#endif
}

/// Extract \c length bits from the provided bit buffer starting from offset \c offset.
inline int16_t unpack_bits(const bit_buffer_reader& buffer, unsigned offset, unsigned length)
{
#ifdef SRSRAN_USE_ZIG_OFH
  span<const uint8_t> src = buffer.get_buffer();
  int32_t             value = srsran_ofh_zig_unpack_bits(src.data(), src.size(), offset, length);
  srsran_assert(value >= 0, "Zig OFH unpack_bits failed with status {}", value);
  return static_cast<int16_t>(value);
#else
  static constexpr unsigned NUM_BITS_IN_BYTE = units::bytes(1).to_bits().value();

  int16_t  value             = 0;
  unsigned bits_left_to_read = length;

  while (bits_left_to_read) {
    if (bits_left_to_read > NUM_BITS_IN_BYTE) {
      value = buffer.extract(offset, NUM_BITS_IN_BYTE);
      value <<= (bits_left_to_read - NUM_BITS_IN_BYTE);
      bits_left_to_read -= NUM_BITS_IN_BYTE;
      offset += NUM_BITS_IN_BYTE;
      continue;
    }

    value |= buffer.extract(offset, bits_left_to_read);
    bits_left_to_read = 0;
  }
  return value;
#endif
}

} // namespace ofh
} // namespace srsran
