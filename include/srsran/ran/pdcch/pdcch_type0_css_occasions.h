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

#include "srsran/adt/static_vector.h"
#include "srsran/adt/interval.h"
#include "srsran/ran/slot_point.h"
#include "srsran/support/srsran_assert.h"
#include <array>
#include <cmath>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

/// Describes a Type0-PDCCH CSS monitoring occasion configuration parameters for pattern 1.
struct pdcch_type0_css_occasion_pattern1_configuration {
  /// Set to true for FR2, otherwise it uses FR1.
  bool is_fr2;
  /// Higher layer parameter \c searchSpaceZero as per TS38.331 PDCCH-ConfigSIB1.
  uint8_t ss_zero_index;
  /// Number of symbols of the CORESET, \f$N_{symb}^{CORESET}\f$.
  unsigned nof_symb_coreset;
};

/// \brief Describes a Type0-PDCCH CSS monitoring occasions for pattern 1.
///
/// The Type0-PDCCH CSS monitoring occasions are described in TS38.213 Section 13.
///
/// A UE monitors PDCCH in the Type0-PDCCH CSS set over two consecutive slots starting from slot \f$n_0\f$.
///
/// For SS/PBCH block with index \f$i\f$, the UE determines an index of slot \f$n_0=\left (O\cdot 2^\mu + \left \lfloor
/// i\cdot M \right \rfloor \right )mod N_{slot}^{frame,\mu}\f$ located in a system frame number \f$SFN_C\f$ satisfying:
///   - \f$SFN_C mod 2 = 0\f$ if \f$\left \lfloor \left ( O \cdot 2^\mu + \left \lfloor i\cdot M \right \rfloor \right )
///   / N_{slot}^{frame,\mu}\right \rfloor mod 2 = 0\f$, or
///   - \f$SFN_C mod 2 = 1\f$ if \f$\left \lfloor \left ( O \cdot 2^\mu + \left \lfloor i\cdot M \right \rfloor \right )
///   / N_{slot}^{frame,\mu}\right \rfloor mod 2 = 1\f$.
///
struct pdcch_type0_css_occasion_pattern1_description {
  /// Maximum number of Type0-PDCCH CSS monitoring occasions in a single slot.
  static constexpr unsigned MAX_NOF_OCCASIONS_PER_SLOT = 2;
  /// Parameter \f$O\f$.
  double offset;
  /// Parameter \f$M\f$.
  double M;
  /// \brief Indicates the starting symbol of the CORESET.
  ///
  /// If more than one occasion is available in a single slot, the first element corresponds to even \f$i\f$ and the
  /// second to odd \f$i\f$.
  static_vector<unsigned, MAX_NOF_OCCASIONS_PER_SLOT> start_symbol;
};

/// \brief Get Type0-PDCCH CSS occasions for multiplexing pattern 1 as per TS38.213 Section 13.
///
/// The Type0-PDCCH CSS occasions are retrieved from TS38.213 Table 13-11 for FR1 and Table 13-12 for FR2.
///
/// An assertion is triggered if \c config is not valid.
///
/// \param[in] config Provides the necessary parameters to calculate the occasions.
/// \return A valid Type0-PDCCH CSS occasion for multiplexing pattern 1.


/// \brief Helper function that returns whether slot n0 of Type0-PDCCH CSS is in an even/odd frame.
/// \param[in] table_13_11_and_13_12_O Parameter \c O provided in Table 13-11 and 13-12 of TS 38 213.
/// \param[in] table_13_11_and_13_12_M Parameter \c M provided in Table 13-11 and 13-12 of TS 38 213.
/// \param[in] numerology_mu Numerlogy based on SCS for PDCCH receptions in the CORESET.
/// \param[in] ssb_index SS/PBCH block with index.
/// \return 0 if slot n0 is located in an even frame or 1 if slot n0 is located in an odd frame.


/// \brief Helper function that returns slot n0 (where UE should monitor Type0-PDCCH CSS) for a given SSB (beam) index.
/// \param[in] table_13_11_and_13_12_O Parameter \c O provided in Table 13-11 and 13-12 of TS 38 213.
/// \param[in] table_13_11_and_13_12_M Parameter \c M provided in Table 13-11 and 13-12 of TS 38 213.
/// \param[in] scs_common SCS for PDCCH receptions in the CORESET.
/// \param[in] ssb_index SS/PBCH block with index.
/// \return Returns slot n0 where UE should monitor Type0-PDCCH CSS.


#ifndef SRSRAN_USE_ZIG_RAN

inline pdcch_type0_css_occasion_pattern1_description
pdcch_type0_css_occasions_get_pattern1(const pdcch_type0_css_occasion_pattern1_configuration& config)
{
  interval<unsigned, true> ss_zero_index_range(0, config.is_fr2 ? 13 : 15);
  srsran_assert(ss_zero_index_range.contains(config.ss_zero_index),
                "SearchSpaceZero ({}) must be {} for {}.",
                config.ss_zero_index,
                ss_zero_index_range,
                config.is_fr2 ? "FR2" : "FR1");

  static const unsigned N_SYMB_CORESET = UINT32_MAX;

  // TS38.213 Table 13-11 for FR1.
  static const std::array<pdcch_type0_css_occasion_pattern1_description, 16> TABLE_FR1 = {{
      {0, 1.0, {0}},
      {0, 0.5, {0, N_SYMB_CORESET}},
      {2, 1.0, {0}},
      {2, 0.5, {0, N_SYMB_CORESET}},
      {5, 1.0, {0}},
      {5, 0.5, {0, N_SYMB_CORESET}},
      {7, 1.0, {0}},
      {7, 0.5, {0, N_SYMB_CORESET}},
      {0, 2.0, {0}},
      {5, 2.0, {0}},
      {0, 1.0, {1}},
      {0, 1.0, {2}},
      {2, 1.0, {1}},
      {2, 1.0, {2}},
      {5, 1.0, {1}},
      {5, 1.0, {2}},
  }};

  // TS38.213 Table 13-12 for FR2.
  static const std::array<pdcch_type0_css_occasion_pattern1_description, 14> TABLE_FR2 = {{
      {0, 1.0, {0}},
      {0, 0.5, {0, 7}},
      {2.5, 1.0, {0}},
      {2.5, 0.5, {0, 7}},
      {5.0, 1.0, {0}},
      {5.0, 0.5, {0, 7}},
      {0.0, 0.5, {0, N_SYMB_CORESET}},
      {2.5, 0.5, {0, N_SYMB_CORESET}},
      {5.0, 0.5, {0, N_SYMB_CORESET}},
      {7.5, 1.0, {0}},
      {7.5, 0.5, {0, 7}},
      {7.5, 0.5, {0, N_SYMB_CORESET}},
      {0.0, 2.0, {0}},
      {5.0, 2.0, {0}},
  }};

  // Select occasion from the tables.
  pdcch_type0_css_occasion_pattern1_description occasion = TABLE_FR1[config.ss_zero_index];
  if (config.is_fr2) {
    occasion = TABLE_FR2[config.ss_zero_index];
  }

  // Substitute the start symbol with the CORESET number of symbols.
  if (occasion.start_symbol.size() == occasion.MAX_NOF_OCCASIONS_PER_SLOT and
      occasion.start_symbol.back() == N_SYMB_CORESET) {
    occasion.start_symbol.back() = config.nof_symb_coreset;
  }

  return occasion;
}

inline unsigned type0_pdcch_css_n0_is_even_frame(double   table_13_11_and_13_12_O,
                                                  double   table_13_11_and_13_12_M,
                                                  uint8_t  numerology_mu,
                                                  unsigned ssb_index)
{
  // This is only used to retrieve the nof_slots_per_frame.
  slot_point sl_point{numerology_mu, 0};

  // Compute floor( ( O * 2^mu + floor(i*M) ) / nof_slots_per_frame  ) mod 2, as per TS 38.213, Section 13.
  unsigned is_even =
      static_cast<unsigned>(std::floor(static_cast<double>(table_13_11_and_13_12_O * (1U << numerology_mu)) +
                                       std::floor(static_cast<double>(ssb_index) * table_13_11_and_13_12_M)) /
                            sl_point.nof_slots_per_frame()) %
      2;
  return is_even;
}

inline slot_point get_type0_pdcch_css_n0(double             table_13_11_and_13_12_O,
                                          double             table_13_11_and_13_12_M,
                                          subcarrier_spacing scs_common,
                                          unsigned           ssb_index)
{
  // Initialize n0 to a slot_point = 0.
  const uint8_t numerology_mu = to_numerology_value(scs_common);
  slot_point    type0_pdcch_css_n0{numerology_mu, 0};

  // Compute n0 = ( O * 2^mu + floor(i*M)  )  % nof_slots_per_frame, as per TS 38.213, Section 13.
  type0_pdcch_css_n0 += static_cast<unsigned>(static_cast<double>(table_13_11_and_13_12_O * (1U << numerology_mu)) +
                                              std::floor(static_cast<double>(ssb_index) * table_13_11_and_13_12_M)) %
                        type0_pdcch_css_n0.nof_slots_per_frame();

  // We want to express n0 as a value from 0 to max_nof_slots. Since the mod operation above cap n0 to
  // (nof_slots_per_frame - 1), we need to add nof_slots_per_frame to n0 if this falls into an odd frame.
  type0_pdcch_css_n0 +=
      type0_pdcch_css_n0_is_even_frame(table_13_11_and_13_12_O, table_13_11_and_13_12_M, numerology_mu, ssb_index) *
      type0_pdcch_css_n0.nof_slots_per_frame();

  return type0_pdcch_css_n0;
}
#else
inline pdcch_type0_css_occasion_pattern1_description
pdcch_type0_css_occasions_get_pattern1(const pdcch_type0_css_occasion_pattern1_configuration& config)
{
  interval<unsigned, true> ss_zero_index_range(0, config.is_fr2 ? 13 : 15);
  srsran_assert(ss_zero_index_range.contains(config.ss_zero_index),
                "SearchSpaceZero ({}) must be {} for {}.",
                config.ss_zero_index,
                ss_zero_index_range,
                config.is_fr2 ? "FR2" : "FR1");

  srsran_ran_zig_type0_css_occasion result{};
  const int rc = srsran_ran_zig_type0_css_occasions_get_pattern1(
      config.is_fr2 ? 1 : 0, config.ss_zero_index, config.nof_symb_coreset, &result);
  srsran_assert(rc != 0, "Invalid Type0-PDCCH CSS occasion configuration.");

  pdcch_type0_css_occasion_pattern1_description occasion{};
  occasion.offset = result.offset;
  occasion.M      = result.m;
  for (uint32_t i = 0; i != result.nof_start_symbols; ++i) {
    occasion.start_symbol.push_back(result.start_symbol[i]);
  }
  return occasion;
}

inline unsigned type0_pdcch_css_n0_is_even_frame(double   table_13_11_and_13_12_O,
                                                  double   table_13_11_and_13_12_M,
                                                  uint8_t  numerology_mu,
                                                  unsigned ssb_index)
{
  slot_point sl_point{numerology_mu, 0};
  (void)sl_point;
  return srsran_ran_zig_type0_pdcch_css_n0_is_even_frame(
      table_13_11_and_13_12_O, table_13_11_and_13_12_M, numerology_mu, ssb_index);
}

inline slot_point get_type0_pdcch_css_n0(double             table_13_11_and_13_12_O,
                                          double             table_13_11_and_13_12_M,
                                          subcarrier_spacing scs_common,
                                          unsigned           ssb_index)
{
  const uint8_t numerology_mu = to_numerology_value(scs_common);
  slot_point    type0_pdcch_css_n0{numerology_mu, 0};
  type0_pdcch_css_n0 += srsran_ran_zig_get_type0_pdcch_css_n0(
      table_13_11_and_13_12_O, table_13_11_and_13_12_M, numerology_mu, ssb_index);
  return type0_pdcch_css_n0;
}
#endif

} // namespace srsran
