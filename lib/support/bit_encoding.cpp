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

#include "srsran/support/bit_encoding.h"
#include "srsran/support/math/math_utils.h"
#ifdef SRSRAN_USE_ZIG_SUPPORT
#include "srsran/zig/support.h"
#endif

using namespace srsran;

#ifdef SRSRAN_USE_ZIG_SUPPORT
namespace {
struct zig_writer_ctx {
  byte_buffer_writer* writer;
};

int zig_writer_append_zero(void* raw_ctx)
{
  auto* ctx = static_cast<zig_writer_ctx*>(raw_ctx);
  return ctx->writer->append(static_cast<uint8_t>(0)) ? 1 : 0;
}

int zig_writer_add_last(void* raw_ctx, uint8_t value)
{
  auto* ctx        = static_cast<zig_writer_ctx*>(raw_ctx);
  uint8_t& last    = ctx->writer->back();
  last             = static_cast<uint8_t>(last + value);
  return 1;
}

struct zig_reader_ctx {
  const byte_buffer_view*                  buffer;
  byte_buffer_view::const_iterator*        it;
};

int zig_reader_is_end(void* raw_ctx)
{
  auto* ctx = static_cast<zig_reader_ctx*>(raw_ctx);
  return (*ctx->it == ctx->buffer->end()) ? 1 : 0;
}

uint8_t zig_reader_current_byte(void* raw_ctx)
{
  auto* ctx = static_cast<zig_reader_ctx*>(raw_ctx);
  return **ctx->it;
}

void zig_reader_advance_byte(void* raw_ctx)
{
  auto* ctx = static_cast<zig_reader_ctx*>(raw_ctx);
  ++(*ctx->it);
}

} // namespace
#endif

bool bit_encoder::pack(uint64_t val, uint32_t n_bits)
{
#ifdef SRSRAN_USE_ZIG_SUPPORT
  srsran_assert(n_bits <= 64U, "Invalid number of bits={} passed to pack()", n_bits);
  zig_writer_ctx                     ctx{&writer};
  srsran_support_zig_bit_writer      vtable{&ctx, zig_writer_append_zero, zig_writer_add_last};
  return srsran_support_zig_bit_encode_pack(&vtable, &offset, val, n_bits) != 0;
#else
  srsran_assert(n_bits <= 64U, "Invalid number of bits={} passed to pack()", n_bits);

  while (n_bits > 0U) {
    if (offset == 0U) {
      if (not writer.append(0U)) {
        return false;
      }
    }

    // Apply mask if required.
    if (n_bits < 64U) {
      // Bitmap of n_bits ones. (UB if n_bits == 64).
      uint64_t mask = (1UL << n_bits) - 1UL;
      val           = val & mask;
    }

    // In case n_bits < number of bits left in current byte (ie, last iteration).
    if (static_cast<uint32_t>(8U - offset) > n_bits) {
      auto shifted_val = static_cast<uint8_t>(val << (8U - offset - n_bits));
      writer.back() += shifted_val;
      offset += n_bits;
      n_bits = 0U;
      continue;
    }

    // In case, space in current byte is lower or equal to n_bits (ie, not the last iteration).
    auto shifted_val = static_cast<uint8_t>(val >> (n_bits - 8U + offset));
    writer.back() += shifted_val;
    n_bits -= 8U - offset;
    offset = 0U;
  }

  return true;
#endif
}

bool bit_encoder::pack_bytes(span<const uint8_t> bytes)
{
  if (bytes.empty()) {
    return true;
  }

  // Aligned case.
  if (offset == 0) {
    return writer.append(bytes);
  }

  return std::all_of(bytes.begin(), bytes.end(), [this](auto byte) { return pack(byte, 8U); });
}

bool bit_encoder::pack_bytes(byte_buffer_view bytes)
{
  if (bytes.empty()) {
    return true;
  }

  // Aligned case.
  if (offset == 0) {
    return writer.append(bytes);
  }

  return std::all_of(bytes.begin(), bytes.end(), [this](auto byte) { return pack(byte, 8U); });
}

bool bit_decoder::advance_bits(uint32_t n_bits)
{
#ifdef SRSRAN_USE_ZIG_SUPPORT
  size_t bytes_to_advance = 0;
  if (srsran_support_zig_bit_decode_advance(
          &offset, static_cast<size_t>(buffer.end() - it), n_bits, &bytes_to_advance) == 0) {
    return false;
  }
  it += static_cast<unsigned>(bytes_to_advance);
  return true;
#else
  uint32_t extra_bits     = (offset + n_bits) % 8U;
  uint32_t bytes_required = divide_ceil(offset + n_bits, 8U);
  uint32_t bytes_offset   = (offset + n_bits) / 8U;

  if (bytes_required > buffer.end() - it) {
    return false;
  }

  it += bytes_offset;
  offset = extra_bits;

  return true;
#endif
}

template <typename T>
bool bit_decoder::unpack(T& val, uint32_t n_bits)
{
  srsran_assert(n_bits <= sizeof(T) * 8U, "unpack_bits() only supports up to {} bits", sizeof(T) * 8U);
#ifdef SRSRAN_USE_ZIG_SUPPORT
  zig_reader_ctx                 ctx{&buffer, &it};
  srsran_support_zig_bit_reader  vtable{&ctx, zig_reader_is_end, zig_reader_current_byte, zig_reader_advance_byte};
  uint64_t                       decoded = 0;
  const bool                     ok      = srsran_support_zig_bit_decode_bits(&vtable, &offset, n_bits, &decoded) != 0;
  if constexpr (std::is_same_v<T, bool>) {
    val = decoded != 0;
  } else {
    val = static_cast<T>(decoded);
  }
  return ok;
#else
  val = 0;
  while (n_bits > 0U) {
    if (it == buffer.end()) {
      return false;
    }

    if (static_cast<uint32_t>(8U - offset) > n_bits) {
      uint8_t mask = static_cast<uint8_t>(1u << (8u - offset)) - static_cast<uint8_t>(1u << (8u - offset - n_bits));
      val += (static_cast<uint8_t>((*it) & mask)) >> (8u - offset - n_bits);
      offset += n_bits;
      n_bits = 0;
      continue;
    }

    auto mask = static_cast<uint8_t>((1u << (8u - offset)) - 1u);
    val += (static_cast<T>((*it) & mask)) << (n_bits - 8 + offset);
    n_bits -= 8 - offset;
    offset = 0;
    ++it;
  }

  return true;
#endif
}

template bool bit_decoder::unpack<bool>(bool&, uint32_t n_bits);
template bool bit_decoder::unpack<int8_t>(int8_t&, uint32_t n_bits);
template bool bit_decoder::unpack<uint8_t>(uint8_t&, uint32_t n_bits);
template bool bit_decoder::unpack<int16_t>(int16_t&, uint32_t n_bits);
template bool bit_decoder::unpack<uint16_t>(uint16_t&, uint32_t n_bits);
template bool bit_decoder::unpack<int32_t>(int32_t&, uint32_t n_bits);
template bool bit_decoder::unpack<uint32_t>(uint32_t&, uint32_t n_bits);
template bool bit_decoder::unpack<int64_t>(int64_t&, uint32_t n_bits);
template bool bit_decoder::unpack<uint64_t>(uint64_t&, uint32_t n_bits);

bool bit_decoder::unpack_bytes(span<uint8_t> bytes)
{
  if (bytes.empty()) {
    return true;
  }
#ifdef SRSRAN_USE_ZIG_SUPPORT
  zig_reader_ctx                 ctx{&buffer, &it};
  srsran_support_zig_bit_reader  vtable{&ctx, zig_reader_is_end, zig_reader_current_byte, zig_reader_advance_byte};
  return srsran_support_zig_bit_decode_bytes(
             &vtable,
             &offset,
             bytes.data(),
             bytes.size(),
             static_cast<size_t>(buffer.end() - it)) != 0;
#else
  if (static_cast<std::ptrdiff_t>(bytes.size()) > buffer.end() - it) {
    return false;
  }

  // Aligned case
  if (offset == 0) {
    std::copy(it, it + bytes.size(), bytes.begin());
    it += bytes.size();
    return true;
  }

  // Unaligned case.
  for (auto& byte : bytes) {
    if (not unpack(byte, 8)) {
      return false;
    }
  }

  return true;
#endif
}

byte_buffer_view bit_decoder::unpack_aligned_bytes(size_t n_bytes)
{
  byte_buffer_view result;
  align_bytes();
  if (n_bytes == 0) {
    return result;
  }

  if (static_cast<std::ptrdiff_t>(n_bytes) > buffer.end() - it) {
    return result;
  }
  result = byte_buffer_view{it, it + n_bytes};
  it += n_bytes;

  return result;
}

void bit_decoder::align_bytes()
{
  if (offset != 0) {
    srsran_sanity_check(it != buffer.end(), "Invalid bit_decoder state");
    ++it;
    offset = 0;
  }
}
