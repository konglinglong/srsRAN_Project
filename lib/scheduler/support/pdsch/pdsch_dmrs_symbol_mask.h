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

#include "srsran/scheduler/config/dmrs.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif

namespace srsran {

/// \brief Collects the necessary parameters to calculate the DMRS symbol mask for a TypeA PDSCH mapping and single
/// duration DMRS.
struct pdsch_dmrs_symbol_mask_mapping_type_A_single_configuration {
  /// \brief Indicates the first OFDM symbol within the slot carrying DMRS.
  ///
  /// This value is given by higher layer parameter \c dmrs-TypeA-Position. Possible values are {2, 3}.
  dmrs_typeA_position typeA_pos;
  /// \brief Indicates the number of additional DMRS positions in time domain.
  ///
  /// This value is given by higher layer parameter \c dmrs-AdditionalPosition. Possible values are {0...3}.
  dmrs_additional_positions additional_position;
  /// \brief Last OFDM symbol scheduled for PDSCH
  ///
  /// It indicates the number of symbols between the first OFDM symbol of the slot and the last OFDM symbol of the
  /// scheduled PDSCH resources in the slot for PDSCH in OFDM symbols. It corresponds to parameter \f$l_d\f$ as
  /// per TS38.211, Section 7.4.1.1.2.
  ///
  /// Possible values are {3, ..., 14}.
  bounded_integer<uint8_t, 3, 14> last_symbol;
  /// Indicates the higher layer parameter \c lte-CRS-ToMatchAround is configured.
  bool lte_crs_match_around;
  /// Indicates the UE has indicated it is capable of \c additionalDMRS-DL-Alt.
  bool ue_capable_additional_dmrs_dl_alt;
};

/// \brief Calculates the DMRS for PDSCH symbol mask for single duration.
///
/// It is implemented as per TS38.211 Table 5.1.2.1.1-2.
///
/// Any configuration that is not covered in the table triggers an assertion.
inline dmrs_symbol_mask pdsch_dmrs_symbol_mask_mapping_type_A_single_get(
    const pdsch_dmrs_symbol_mask_mapping_type_A_single_configuration& config)
{
#ifdef SRSRAN_USE_ZIG_MAC
  const uint32_t bits =
      srsran_mac_zig_pdsch_dmrs_type_a_single_mask(static_cast<uint32_t>(config.typeA_pos),
                                                  static_cast<uint32_t>(config.additional_position),
                                                  config.last_symbol.to_uint(),
                                                  config.lte_crs_match_around ? 1U : 0U,
                                                  config.ue_capable_additional_dmrs_dl_alt ? 1U : 0U);
  dmrs_symbol_mask mask(14);
  for (unsigned i_symbol = 0; i_symbol != 14; ++i_symbol) {
    if ((bits & (1U << i_symbol)) != 0) {
      mask.set(i_symbol);
    }
  }
  return mask;
#else
  unsigned l0 = static_cast<unsigned>(config.typeA_pos);
  unsigned l1 =
      (config.lte_crs_match_around && (config.additional_position == dmrs_additional_positions::pos1 && l0 == 3) &&
       config.ue_capable_additional_dmrs_dl_alt)
          ? 12
          : 11;

  dmrs_symbol_mask mask(14);
  mask.set(l0);

  if (config.last_symbol < 8 || config.additional_position == dmrs_additional_positions::pos0) {
    return mask;
  }

  if (config.last_symbol < 10) {
    mask.set(7);
    return mask;
  }

  if (config.additional_position == dmrs_additional_positions::pos1) {
    if (config.last_symbol < 13) {
      mask.set(9);
      return mask;
    }
    mask.set(l1);
    return mask;
  }

  if (config.additional_position == dmrs_additional_positions::pos2) {
    if (config.last_symbol < 13) {
      mask.set(6);
      mask.set(9);
      return mask;
    }

    mask.set(7);
    mask.set(11);
    return mask;
  }

  if (config.last_symbol < 12) {
    mask.set(6);
    mask.set(9);
    return mask;
  }

  mask.set(5);
  mask.set(8);
  mask.set(11);

  return mask;
#endif
}

} // namespace srsran
