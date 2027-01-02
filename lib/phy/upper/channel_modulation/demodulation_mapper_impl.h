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
/// \brief Demodulator implementation.

#pragma once

#include "srsran/phy/upper/channel_modulation/demodulation_mapper.h"
#include "demodulation_mapper_qam16.h"
#include "demodulation_mapper_qam256.h"
#include "demodulation_mapper_qam64.h"
#include "demodulation_mapper_qpsk.h"
#include "srsran/support/math/math_utils.h"
#include "srsran/support/srsran_assert.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif
#include <algorithm>

namespace srsran {

inline log_likelihood_ratio demodulation_mapper_impl_BPSK_symbol(cf_t z, float noise_var, float range_limit)
{
  // Note: "noise_var > 0" is false also when "noise_var" is NaN.
#ifdef SRSRAN_USE_ZIG_PHY
  if (srsran_phy_zig_p4_bool_identity(static_cast<double>((!(noise_var > 0)) ? 1 : 0)) != 0) {
#else
  if (!(noise_var > 0)) {
#endif
    return 0;
  }
  float l_value = 2.0F * M_SQRT2f32 * (std::real(z) + std::imag(z)) / noise_var;
  return log_likelihood_ratio::quantize(l_value, range_limit);
}

inline void demodulation_mapper_impl_demodulate_soft_BPSK(span<log_likelihood_ratio> llrs,
                                                          span<const cf_t>           symbols,
                                                          span<const float>          noise_vars)
{
  constexpr float RANGE_LIMIT_FLOAT = 24;
  std::transform(symbols.begin(), symbols.end(), noise_vars.begin(), llrs.begin(), [](cf_t z, float n) {
    return demodulation_mapper_impl_BPSK_symbol(z, n, RANGE_LIMIT_FLOAT);
  });
}

inline void demodulation_mapper_impl_demodulate_soft_PI_2_BPSK(span<log_likelihood_ratio> llrs,
                                                               span<const cf_t>           symbols,
                                                               span<const float>          noise_vars)
{
  constexpr float RANGE_LIMIT_FLOAT = 24;

  auto*       out = llrs.begin();
  const auto* in  = symbols.begin();
  const auto* n   = noise_vars.begin();
  for (; out < llrs.end(); out += 2, in += 2, n += 2) {
    *out = demodulation_mapper_impl_BPSK_symbol(*in, *n, RANGE_LIMIT_FLOAT);
  }

  out = llrs.begin() + 1;
  in  = symbols.begin() + 1;
  n   = noise_vars.begin() + 1;
  for (; out < llrs.end(); out += 2, in += 2, n += 2) {
    *out = demodulation_mapper_impl_BPSK_symbol(cf_t(std::imag(*in), -std::real(*in)), *n, RANGE_LIMIT_FLOAT);
  }
}

/// \brief Approximate-LLR demodulator.
///
/// Implementation of the interface provided by demodulation_mapper. Instead of the defining expression, the
/// log-likelihood ratios are computed using the widely accepted approximation
/// \f[
/// \ell(b_{m+i}) = -\frac{1}{\sigma_m^2} \biggl( \min_{s\in \mathcal{S}_{i,0}} \abs{y_m - s}^2
///               - \min_{s\in \mathcal{S}_{i,1}} \abs{y_m - s}^2 \biggr)
/// \f]
/// where \f$y_m\f$ denotes the noisy modulation symbol, \f$\sigma_m^2\f$ is the equivalent (after equalization) noise
/// variance and \f$\mathcal{S}_{i,B}\f$ is the set of constellation points for which \f$b_{m+i}=B\in\{0,1\}\f$.
class demodulation_mapper_impl : public demodulation_mapper
{
public:
  // See interface for the documentation.
  void demodulate_soft(span<log_likelihood_ratio> llrs,
                       span<const cf_t>           symbols,
                       span<const float>          noise_vars,
                       modulation_scheme          mod) override
  {
    srsran_assert(symbols.size() == noise_vars.size(), "Inputs symbols and noise_vars must have the same length.");
    srsran_assert(symbols.size() * get_bits_per_symbol(mod) == llrs.size(),
                  "Input and output lengths are incompatible.");

    switch (mod) {
      case modulation_scheme::BPSK:
        demodulation_mapper_impl_demodulate_soft_BPSK(llrs, symbols, noise_vars);
        break;
      case modulation_scheme::PI_2_BPSK:
        demodulation_mapper_impl_demodulate_soft_PI_2_BPSK(llrs, symbols, noise_vars);
        break;
      case modulation_scheme::QPSK:
        demodulate_soft_QPSK(llrs, symbols, noise_vars);
        break;
      case modulation_scheme::QAM16:
        demodulate_soft_QAM16(llrs, symbols, noise_vars);
        break;
      case modulation_scheme::QAM64:
        demodulate_soft_QAM64(llrs, symbols, noise_vars);
        break;
      case modulation_scheme::QAM256:
        demodulate_soft_QAM256(llrs, symbols, noise_vars);
        break;
      default:
        srsran_assertion_failure("Invalid modulation scheme.");
    }
  }
};

} // namespace srsran
