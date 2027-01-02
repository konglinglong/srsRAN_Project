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

/// \file
/// \brief Circular shifts.

#pragma once

#include "srsran/adt/span.h"
#include "srsran/srsvec/copy.h"
#include "srsran/support/srsran_assert.h"
#include <cstring>
#ifdef SRSRAN_USE_ZIG_SRSVEC
#include "srsran/zig/srsvec.h"
#endif
#include <cstddef>
#include <iterator>
#include <type_traits>

namespace srsran {
namespace srsvec {

namespace detail {

inline void circ_shift_forward_bytes(void* out,
                                     const void* in,
                                     std::size_t nof_bytes,
                                     std::size_t elem_size,
                                     unsigned    shift)
{
#ifdef SRSRAN_USE_ZIG_SRSVEC
  int status = srsvec_zig_circ_shift_forward_bytes(
      reinterpret_cast<uint8_t*>(out), reinterpret_cast<const uint8_t*>(in), nof_bytes, elem_size, shift);
  srsran_assert(status == SRSVEC_ZIG_OK, "Zig srsvec circ_shift_forward_bytes failed with status {}", status);
#else
  auto*       dst = static_cast<uint8_t*>(out);
  const auto* src = static_cast<const uint8_t*>(in);
  const std::size_t head = static_cast<std::size_t>(shift) * elem_size;
  std::memcpy(dst, src + nof_bytes - head, head);
  std::memcpy(dst + head, src, nof_bytes - head);
#endif
}
inline void circ_shift_backward_bytes(void* out,
                                      const void* in,
                                      std::size_t nof_bytes,
                                      std::size_t elem_size,
                                      unsigned    shift)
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

} // namespace detail

/// \brief Circularly shifts a sequence in the forward direction.
///
/// The element at position \c i is moved to position <tt>i + shift</tt>. Elements that fall beyond the end of the
/// sequence are reintroduced at its start.
/// \tparam     T         Type of the output sequence (must be compatible with a span).
/// \tparam     U         Type of the input sequence (must be compatible with a span).
/// \param[out] out       Shifted output sequence.
/// \param[in]  in        Original input sequence.
/// \param[in]  shift     The number of positions the sequence is shifted by.
/// \remark Cannot be used to override memory.
/// \warning An assertion is triggered if input and output vectors have different sizes.
template <typename T, typename U>
void circ_shift_forward(T&& out, const U& in, unsigned shift)
{
  static_assert(is_span_compatible<T>::value, "Template type is not compatible with a span");
  static_assert(is_span_compatible<U>::value, "Template type is not compatible with a span");
  srsran_srsvec_assert_size(out, in);

  unsigned length = out.size();
  srsran_assert(std::abs(in.data() - out.data()) >= length, "Input and output memory overlap.");

  using out_value = std::remove_cv_t<detail::value_type_of_t<T>>;
  using in_value  = std::remove_cv_t<detail::value_type_of_t<U>>;
  if constexpr (sizeof(out_value) == sizeof(in_value) && std::is_trivially_copyable_v<out_value> &&
                std::is_trivially_copyable_v<in_value>) {
    detail::circ_shift_forward_bytes(std::data(out), std::data(in), out.size() * sizeof(out_value), sizeof(out_value), shift);
  } else {
    copy(out.first(shift), in.last(shift));
    copy(out.subspan(shift, length - shift), in.first(length - shift));
  }
}

/// \brief Circularly shifts a sequence in the backward direction.
///
/// The element at position \c i is moved to position <tt>i - shift</tt>. Elements that fall beyond the beginning of the
/// sequence are reintroduced at its end.
/// \tparam     T         Type of the output sequence (must be compatible with a span).
/// \tparam     U         Type of the input sequence (must be compatible with a span).
/// \param[out] out       Shifted output sequence.
/// \param[in]  in        Original input sequence.
/// \param[in]  shift     The number of positions the sequence is shifted by.
/// \remark Cannot be used to override memory.
/// \warning An assertion is triggered if input and output vectors have different sizes.
template <typename T, typename U>
void circ_shift_backward(T&& out, const U& in, unsigned shift)
{
  static_assert(is_span_compatible<T>::value, "Template type is not compatible with a span");
  static_assert(is_span_compatible<U>::value, "Template type is not compatible with a span");
  srsran_srsvec_assert_size(out, in);

  unsigned length = out.size();
  srsran_assert(std::abs(in.data() - out.data()) >= length, "Input and output memory overlap.");

  using out_value = std::remove_cv_t<detail::value_type_of_t<T>>;
  using in_value  = std::remove_cv_t<detail::value_type_of_t<U>>;
  if constexpr (sizeof(out_value) == sizeof(in_value) && std::is_trivially_copyable_v<out_value> &&
                std::is_trivially_copyable_v<in_value>) {
    detail::circ_shift_backward_bytes(std::data(out), std::data(in), out.size() * sizeof(out_value), sizeof(out_value), shift);
  } else {
    copy(out.first(length - shift), in.last(length - shift));
    copy(out.subspan(length - shift, shift), in.first(shift));
  }
}

} // namespace srsvec
} // namespace srsran
