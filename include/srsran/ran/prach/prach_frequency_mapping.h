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

#include "srsran/ran/prach/prach_subcarrier_spacing.h"
#include "srsran/ran/subcarrier_spacing.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

/// Collects PRACH frequency mapping information as per TS38.211 Section 5.3.2 and Section 6.3.3.2.
struct prach_frequency_mapping_information {
  /// Number of resource blocks per PRACH occasion in the frequency domain, relative to the PUSCH subcarrier spacing
  /// (\f$\Delta f\f$).
  unsigned nof_rb_ra;
  /// Parameter \f$\bar{k}\f$.
  unsigned k_bar;
};

/// Reserved PRACH frequency-domain mapping information.
constexpr prach_frequency_mapping_information PRACH_FREQUENCY_MAPPING_INFORMATION_RESERVED = {0, 0};

/// \brief Gets the PRACH frequency mapping information contained in TS38.211 Table 6.3.3.2-1.
/// \param[in] prach_scs_Hz PRACH subcarrier spacing (parameter \f$\Delta f_{RA}\f$).
/// \param[in] pusch_scs_Hz PUSCH subcarrier spacing (parameter \f$\Delta f\f$).
/// \return The requested PRACH frequency mapping information if the combination of input parameters is valid, \c
/// PRACH_FREQUENCY_MAPPING_INFORMATION_RESERVED otherwise.
inline prach_frequency_mapping_information prach_frequency_mapping_get(prach_subcarrier_spacing prach_scs,
                                                                        subcarrier_spacing       pusch_scs)
{
  prach_frequency_mapping_information result = PRACH_FREQUENCY_MAPPING_INFORMATION_RESERVED;
#ifdef SRSRAN_USE_ZIG_RAN
  unsigned nof_rb_ra = 0;
  unsigned k_bar     = 0;
  srsran_ran_zig_prach_frequency_mapping(
      static_cast<unsigned>(prach_scs), static_cast<unsigned>(pusch_scs), &nof_rb_ra, &k_bar);
  result.nof_rb_ra = nof_rb_ra;
  result.k_bar     = k_bar;
  return result;
#else
  switch (prach_scs) {
    case prach_subcarrier_spacing::kHz1_25:
      if (pusch_scs == subcarrier_spacing::kHz15) {
        result.nof_rb_ra = 6;
        result.k_bar     = 7;
      } else if (pusch_scs == subcarrier_spacing::kHz30) {
        result.nof_rb_ra = 3;
        result.k_bar     = 1;
      } else if (pusch_scs == subcarrier_spacing::kHz60) {
        result.nof_rb_ra = 2;
        result.k_bar     = 133;
      }
      break;
    case prach_subcarrier_spacing::kHz5:
      if (pusch_scs == subcarrier_spacing::kHz15) {
        result.nof_rb_ra = 24;
        result.k_bar     = 12;
      } else if (pusch_scs == subcarrier_spacing::kHz30) {
        result.nof_rb_ra = 12;
        result.k_bar     = 10;
      } else if (pusch_scs == subcarrier_spacing::kHz60) {
        result.nof_rb_ra = 6;
        result.k_bar     = 7;
      }
      break;
    case prach_subcarrier_spacing::kHz15:
      if (pusch_scs == subcarrier_spacing::kHz15) {
        result.nof_rb_ra = 12;
        result.k_bar     = 2;
      } else if (pusch_scs == subcarrier_spacing::kHz30) {
        result.nof_rb_ra = 6;
        result.k_bar     = 2;
      } else if (pusch_scs == subcarrier_spacing::kHz60) {
        result.nof_rb_ra = 3;
        result.k_bar     = 2;
      }
      break;
    case prach_subcarrier_spacing::kHz30:
      if (pusch_scs == subcarrier_spacing::kHz15) {
        result.nof_rb_ra = 24;
        result.k_bar     = 2;
      } else if (pusch_scs == subcarrier_spacing::kHz30) {
        result.nof_rb_ra = 12;
        result.k_bar     = 2;
      } else if (pusch_scs == subcarrier_spacing::kHz60) {
        result.nof_rb_ra = 6;
        result.k_bar     = 2;
      }
      break;
    case prach_subcarrier_spacing::kHz60:
      if (pusch_scs == subcarrier_spacing::kHz60) {
        result.nof_rb_ra = 12;
        result.k_bar     = 2;
      } else if (pusch_scs == subcarrier_spacing::kHz120) {
        result.nof_rb_ra = 6;
        result.k_bar     = 2;
      }
      break;
    case prach_subcarrier_spacing::kHz120:
      if (pusch_scs == subcarrier_spacing::kHz60) {
        result.nof_rb_ra = 24;
        result.k_bar     = 2;
      } else if (pusch_scs == subcarrier_spacing::kHz120) {
        result.nof_rb_ra = 12;
        result.k_bar     = 2;
      }
      break;
    case prach_subcarrier_spacing::invalid:
      // Ignore.
      break;
  }

  return result;
#endif
}

} // namespace srsran
