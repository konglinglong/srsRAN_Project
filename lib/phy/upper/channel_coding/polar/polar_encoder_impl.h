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
/// \brief Polar encoder - Declaration of implementation class.
#pragma once

#include "srsran/phy/upper/channel_coding/polar/polar_encoder.h"
#include "srsran/phy/upper/channel_coding/polar/polar_code.h"
#include "srsran/support/srsran_assert.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

namespace polar_encoder_detail {
#ifndef SRSRAN_USE_ZIG_PHY
template <unsigned CODE_SIZE_LOG>
inline void stage_function(uint8_t* output, const uint8_t* input)
{
  unsigned code_size      = (1U << (CODE_SIZE_LOG));
  unsigned code_half_size = code_size / 2;
  stage_function<CODE_SIZE_LOG - 1>(output, input);
  stage_function<CODE_SIZE_LOG - 1>(output + code_half_size, input + code_half_size);
  for (unsigned i_bit = 0; i_bit != code_half_size; ++i_bit) {
    output[i_bit] = output[i_bit] ^ output[i_bit + code_half_size];
  }
}
template <>
inline void stage_function<1>(uint8_t* output, const uint8_t* input)
{
  output[0] = input[0] ^ input[1];
  output[1] = input[1];
}
template <unsigned MAX_CODE_SIZE_LOG>
inline void polar_encode(uint8_t* output, const uint8_t* input, unsigned code_size_log)
{
  if (MAX_CODE_SIZE_LOG == code_size_log) {
    stage_function<MAX_CODE_SIZE_LOG>(output, input);
    return;
  }
  polar_encode<MAX_CODE_SIZE_LOG - 1>(output, input, code_size_log);
}
template <>
inline void polar_encode<1>(uint8_t* output, const uint8_t* input, unsigned /**/)
{
  stage_function<1>(output, input);
}
#endif
} // namespace polar_encoder_detail

/// Polar encoder implementation.
class polar_encoder_impl : public polar_encoder
{
public:
  // See interface for documentation.
  void encode(span<uint8_t> output, span<const uint8_t> input, unsigned code_size_log) override
  {
    srsran_assert(code_size_log > 0 && code_size_log <= polar_code::eMAX,
                  "The logarithmic code size {} is invalid. It must be greater than zero and less than or equal to {}.",
                  code_size_log,
                  static_cast<unsigned>(polar_code::eMAX));
#ifdef SRSRAN_USE_ZIG_PHY
    unsigned nof_bits = 1U << code_size_log;
    srsran_assert(output.size() >= nof_bits && input.size() >= nof_bits, "Invalid polar encoder buffer sizes.");
    int status = srsran_phy_zig_polar_encode(output.data(), output.size(), input.data(), code_size_log);
    srsran_assert(status == 1, "Zig polar encoder failed.");
#else
    polar_encoder_detail::polar_encode<polar_code::eMAX>(output.data(), input.data(), code_size_log);
#endif
  }
};

} // namespace srsran
