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
/// \brief Polar rate-matcher - Declaration of implementation class.

#pragma once

#include "srsran/phy/upper/channel_coding/polar/polar_code.h"
#include "srsran/phy/upper/channel_coding/polar/polar_rate_matcher.h"
#include "srsran/srsvec/copy.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#include "srsran/support/srsran_assert.h"
#endif

namespace srsran {

#ifndef SRSRAN_USE_ZIG_PHY
inline void interleaver_rm_tx(const uint8_t* input, uint8_t* output, const uint16_t* indices, const uint16_t len)
{
  for (uint32_t j = 0; j < len; j++) {
    output[j] = input[indices[j]];
  }
}

inline span<uint8_t> bit_selection_rm_tx(uint8_t* y, const uint32_t N, const uint32_t E, const uint32_t K)
{
  uint8_t* e = y;

  if (E >= N) {
    for (uint32_t k = N; k < E; k++) {
      uint32_t k_N = k % N;
      e[k]         = y[k_N];
    }
  } else {
    if (16 * K <= 7 * E) {
      e = y + (N - E);
    }
  }
  return {e, E};
}

inline void ch_interleaver_rm_tx(const uint8_t* e, uint8_t* f, const uint32_t E)
{
  uint32_t S = 1;
  uint32_t T = 1;
  while (S < E) {
    T++;
    S = S + T;
  }

  uint32_t i_out = 0;
  for (uint32_t r = 0; r < T; r++) {
    uint32_t i_in = r;
    for (uint32_t c = 0; c < T - r; c++) {
      if (i_in < E) {
        f[i_out] = e[i_in];
        i_out++;
        i_in = i_in + (T - c);
      } else {
        break;
      }
    }
  }
}
#endif

/// Polar rate-matcher implementation.
class polar_rate_matcher_impl : public polar_rate_matcher
{
private:
  std::array<uint8_t, polar_code::EMAX> y_e;

public:
  polar_rate_matcher_impl()           = default;
  ~polar_rate_matcher_impl() override = default;

  // See interface for the documentation.
  void rate_match(span<uint8_t> output, span<const uint8_t> input, const polar_code& code) override
  {
#ifdef SRSRAN_USE_ZIG_PHY
    int status = srsran_phy_zig_polar_rate_match(output.data(),
                                                 output.size(),
                                                 input.data(),
                                                 input.size(),
                                                 code.get_N(),
                                                 code.get_blk_interleaver().data(),
                                                 code.get_E(),
                                                 code.get_K(),
                                                 (code.get_ibil() == polar_code_ibil::present) ? 1 : 0);
    srsran_assert(status == 1, "Zig polar rate matcher failed.");
#else
    const span<const uint16_t> blk_interleaver = code.get_blk_interleaver();
    unsigned                   N               = code.get_N();
    unsigned                   E               = code.get_E();
    unsigned                   K               = code.get_K();

    uint8_t* y = y_e.data();

    interleaver_rm_tx(input.data(), y, blk_interleaver.data(), N);

    span<uint8_t> e = bit_selection_rm_tx(y, N, E, K);

    if (code.get_ibil() == polar_code_ibil::not_present) {
      srsvec::copy(output, e);
    } else {
      ch_interleaver_rm_tx(e.data(), output.data(), E);
    }
#endif
  }
};
} // namespace srsran
