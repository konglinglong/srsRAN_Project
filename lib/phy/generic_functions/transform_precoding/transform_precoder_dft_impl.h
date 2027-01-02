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

#include "srsran/phy/constants.h"
#include "srsran/phy/generic_functions/dft_processor.h"
#include "srsran/phy/generic_functions/transform_precoding/transform_precoder.h"
#include "srsran/ran/transform_precoding/transform_precoding_helpers.h"
#include "srsran/srsvec/copy.h"
#include "srsran/srsvec/sc_prod.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif
#include <algorithm>
#include <cmath>
#include <numeric>
#include <unordered_map>

namespace srsran {

/// Implements a transform precoder based on the DFT algorithm.
class transform_precoder_dft_impl : public transform_precoder
{
public:
  /// Collection of DFT processors type.
  using collection_dft_processors = std::unordered_map<unsigned, std::unique_ptr<dft_processor>>;

  /// Implementation.
  transform_precoder_dft_impl(collection_dft_processors dft_processors_) : dft_processors(std::move(dft_processors_))
  {
#ifdef ASSERTS_ENABLED
    for (const auto& entry : dft_processors) {
      unsigned M_rb     = entry.first;
      unsigned M_sc     = M_rb * NRE;
      unsigned dft_size = entry.second->get_size();
      srsran_assert(
          transform_precoding::is_nof_prbs_valid(M_rb), "Invalid number of resource elements (i.e., {}).", M_rb);
      srsran_assert(M_sc == dft_size,
                    "The DFT size (i.e., {}) is not consistent with the number of subcarriers (i.e., {}).",
                    dft_size,
                    M_sc);
      srsran_assert(entry.second->get_direction() == dft_processor::direction::INVERSE,
                    "Invalid DFT direction (i.e., {}).",
                    dft_processor::direction_to_string(entry.second->get_direction()));
    }
#endif // ASSERTS_ENABLED
  }

  // See interface for documentation.
  void deprecode_ofdm_symbol(span<cf_t> x, span<const cf_t> y) override
  {
    // Extract number of subcarriers.
    unsigned M_sc = x.size();
    srsran_assert(x.size() == y.size(), "Input and output sizes must be equal.");
    srsran_assert(M_sc % NRE == 0, "The number of subcarriers (i.e., {}) must be muliple of {}.", M_sc, NRE);

    // Calculate number of resource blocks.
    unsigned M_rb = M_sc / NRE;
    srsran_assert(transform_precoding::is_nof_prbs_valid(M_rb), "The number of PRB (i.e., {}) is not valid.", M_rb);
    srsran_assert(dft_processors.count(M_rb), "No DFT processor available for the number of PRB (i.e., {}).", M_rb);

    // Calculate scaling factor.
    float scaling_factor = 1.0F / std::sqrt(static_cast<float>(M_sc));

    // Select DFT processor.
    dft_processor& dft = *dft_processors.at(M_rb);

    // Convert input data in the DFT input.
    srsvec::copy(dft.get_input(), y);

    // Run DFT.
    span<const cf_t> out = dft.run();

    // Convert DFT output to DFT output data.
    srsvec::sc_prod(x, out, scaling_factor);
  }

  // See interface for documentation.
  void deprecode_ofdm_symbol_noise(span<float> out, span<const float> in) override
  {
    // Lambda to check if a noise variance value is valid.
    auto is_valid_noise_variance = [](float value) {
      return (value > 0.0F) && !std::isnan(value) && !std::isinf(value);
    };

    // Accumulate all the valid noise variances.
    unsigned count = 0;
    float    eq_noise_vars_mean =
        std::accumulate(in.begin(), in.end(), 0.0F, [&count, &is_valid_noise_variance](float acc, float value) {
          // Skip value if is negative, zero, nan or infinite.
          if (is_valid_noise_variance(value)) {
            ++count;
            return acc + value;
          }
          return acc;
        });
#ifdef SRSRAN_USE_ZIG_PHY
    if (srsran_phy_zig_p4_ne_f64(static_cast<double>(count), static_cast<double>(0)) != 0) {
#else
    if (count != 0) {
#endif
      eq_noise_vars_mean /= count;
    }

    // Write the mean channel estimates.
    std::transform(in.begin(), in.end(), out.begin(), [&eq_noise_vars_mean, &is_valid_noise_variance](float value) {
      return is_valid_noise_variance(value) ? eq_noise_vars_mean : value;
    });
  }

private:
  /// Collection of valid DFT processors.
  collection_dft_processors dft_processors;
};

} // namespace srsran
