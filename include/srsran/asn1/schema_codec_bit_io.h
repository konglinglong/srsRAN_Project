/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 *
 * Chunked MSB-first bit IO helpers for generated schema codec linker bridges.
 */

#pragma once

#include "srsran/asn1/asn1_utils.h"
#include <cstdint>

namespace asn1::schema_codec_io {

inline uint64_t low_mask(uint32_t nbits)
{
  return nbits >= 64U ? ~uint64_t{0} : ((uint64_t{1} << nbits) - 1U);
}

/// Read up to 32 bits from buf starting at an arbitrary bit offset (MSB-first).
inline uint64_t read_bits_msb(const uint8_t* buf, uint32_t bit_offset, uint32_t nbits)
{
  const uint32_t byte_idx = bit_offset >> 3U;
  const uint32_t bit_off  = bit_offset & 7U;
  const uint32_t nbytes   = (bit_off + nbits + 7U) >> 3U;
  uint64_t       word     = 0;
  for (uint32_t i = 0; i != nbytes; ++i) {
    word = (word << 8U) | buf[byte_idx + i];
  }
  const uint32_t trailing = nbytes * 8U - bit_off - nbits;
  return (word >> trailing) & low_mask(nbits);
}

/// Write up to 32 bits into buf at an arbitrary bit offset (MSB-first), preserving other bits.
inline void write_bits_msb(uint8_t* buf, uint32_t bit_offset, uint32_t nbits, uint64_t value)
{
  const uint32_t byte_idx = bit_offset >> 3U;
  const uint32_t bit_off  = bit_offset & 7U;
  const uint32_t nbytes   = (bit_off + nbits + 7U) >> 3U;
  const uint32_t trailing = nbytes * 8U - bit_off - nbits;
  const uint64_t aligned  = (value & low_mask(nbits)) << trailing;
  const uint64_t mask     = low_mask(nbits) << trailing;
  for (uint32_t i = 0; i != nbytes; ++i) {
    const uint32_t shift     = (nbytes - 1U - i) * 8U;
    const uint8_t  byte_mask = static_cast<uint8_t>((mask >> shift) & 0xffU);
    const uint8_t  byte_val  = static_cast<uint8_t>((aligned >> shift) & 0xffU);
    buf[byte_idx + i]        = static_cast<uint8_t>((buf[byte_idx + i] & ~byte_mask) | byte_val);
  }
}

/// Pack nbits from buf (bit_offset in source) into bref using up to 32-bit chunks.
inline SRSASN_CODE pack_bits(bit_ref& bref, const uint8_t* buf, uint32_t nbits, uint32_t bit_offset = 0)
{
  uint32_t pos = 0;
  while (pos < nbits) {
    const uint32_t chunk = (nbits - pos) > 32U ? 32U : (nbits - pos);
    const uint64_t value = read_bits_msb(buf, bit_offset + pos, chunk);
    const auto     rc    = bref.pack(value, chunk);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    pos += chunk;
  }
  return SRSASN_SUCCESS;
}

/// Unpack nbits from bref into buf (bit_offset in destination) using up to 32-bit chunks.
inline SRSASN_CODE unpack_bits(cbit_ref& bref, uint8_t* buf, uint32_t nbits, uint32_t bit_offset = 0)
{
  uint32_t pos = 0;
  while (pos < nbits) {
    const uint32_t chunk = (nbits - pos) > 32U ? 32U : (nbits - pos);
    uint64_t       value = 0;
    const auto     rc    = bref.unpack(value, chunk);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    write_bits_msb(buf, bit_offset + pos, chunk, value);
    pos += chunk;
  }
  return SRSASN_SUCCESS;
}

} // namespace asn1::schema_codec_io
