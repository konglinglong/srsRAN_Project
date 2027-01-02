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
/// \brief Amplitude controller implementation using clipping.

#pragma once

#include "srsran/phy/lower/amplitude_controller/amplitude_controller.h"
#include "srsran/support/math/math_utils.h"
#include "srsran/srsvec/clip.h"
#include "srsran/srsvec/compare.h"
#include "srsran/srsvec/dot_prod.h"
#include "srsran/srsvec/sc_prod.h"
#include <cmath>
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

/// Clipping amplitude controller implementation.
class amplitude_controller_clipping_impl : public amplitude_controller
{
  /// Enables or disables the clipping process.
  bool clipping_enabled;
  /// Gain factor applied to the input signal, before the clipping process.
  float amplitude_gain;
  /// Squared value of the amplitude corresponding to the radio device's full scale power.
  float full_scale_pwr;
  /// Maximum amplitude allowed by the clipping.
  float ceiling_lin;
  /// Runtime metrics reported by the amplitude controller.
  amplitude_controller_metrics metrics = {0.0F, 0.0F, 0.0F, 0.0F, 0UL, 0UL, 0.0, false};

public:
  /// \brief Constructs an amplitude controller.
  /// \param[in] enable_clipping Enables or disables the clipping process.
  /// \param[in] input_gain_dB  Sets the gain factor in dB applied to the input signal.
  /// \param[in] full_scale_lin Sets the full scale amplitude reference used to determine the amplitude ceiling.
  /// \param[in] ceiling_dBFS Sets the clipping amplitude ceiling in dB, relative to the full scale amplitude.
  amplitude_controller_clipping_impl(bool  enable_clipping,
                                     float input_gain_dB,
                                     float full_scale_lin,
                                     float ceiling_dBFS) :
    clipping_enabled(enable_clipping),
    amplitude_gain(convert_dB_to_amplitude(input_gain_dB)),
    full_scale_pwr(full_scale_lin * full_scale_lin),
    ceiling_lin(full_scale_lin * convert_dB_to_amplitude(ceiling_dBFS))
  {
    // Do nothing.
  }

  // See interface for documentation.
  amplitude_controller_metrics process(span<cf_t> output, span<const cf_t> input) override
  {
    srsran_srsvec_assert_size(output, input);
    metrics.clipping_enabled = clipping_enabled;
    metrics.gain_dB          = convert_amplitude_to_dB(amplitude_gain);
    srsvec::sc_prod(output, input, amplitude_gain);
    float avg_power  = srsvec::average_power(output);
    float peak_power = srsvec::max_abs_element(output).second;
    metrics.avg_power_fs  = avg_power / full_scale_pwr;
    metrics.peak_power_fs = peak_power / full_scale_pwr;
#ifdef SRSRAN_USE_ZIG_PHY
    if (srsran_phy_zig_p4_bool_identity(static_cast<double>(((!std::isnormal(avg_power)) || (!std::isnormal(peak_power))) ? 1 : 0)) != 0) {
#else
    if ((!std::isnormal(avg_power)) || (!std::isnormal(peak_power))) {
#endif
      metrics.papr_lin = 1.0F;
      return metrics;
    }
    metrics.papr_lin = peak_power / avg_power;
    if (clipping_enabled) {
      metrics.nof_processed_samples += input.size();
      metrics.nof_clipped_samples += srsvec::clip_iq(output, output, ceiling_lin);
      metrics.clipping_probability =
          static_cast<double>(metrics.nof_clipped_samples) / static_cast<double>(metrics.nof_processed_samples);
    }
    return metrics;
  }
};

} // namespace srsran.
