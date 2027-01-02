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
#include "srsran/ran/pucch/pucch_mapping.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#include "srsran/support/srsran_assert.h"
#endif
#include <array>
#include <cstdint>

/// \file
/// \brief Procedures for selecting PUCCH default resource.
///
/// Helper files for selecting the PUCCH resource before dedicated resources are configured as described in TS38.213
/// Section 9.2.1.
///
namespace srsran {

/// Collects the default PUCCH resource parameters given by TS38.213 Table 9.2.1-1.
struct pucch_default_resource {
  /// PUCCH format.
  pucch_format format;
  /// First symbol index within the slot.
  unsigned first_symbol_index;
  /// Number of symbols.
  unsigned nof_symbols;
  /// PRB offset, parameter \f$RB_{BWP}^{offset}\f$ in TS38.213 Section 9.2.1.
  unsigned rb_bwp_offset;
  /// Set of initial cyclic shift indexes. The number of elements provides the parameter \f$N_{CS}\f$ in TS38.213
  /// Section 9.2.1.
  static_vector<uint8_t, 4> cs_indexes;
};

/// \brief Calculates the default PUCCH resource index \f$r_{PUCCH}\f$.
///
/// It implemented is according to TS38.213 Section 9.2.1.
///
/// \param[in] n_cce   Index of the first CCE for the PDCCH reception, parameter \f$n_{CCE,0}\f$.
/// \param[in] nof_cce Number of CCEs in a CORESET of the PDCCH reception with DCI associated to the PUCCH
/// transmission, Parameter \f$N_{CCE}\f$.
/// \param[in] delta_pri PUCCH resource indicator field in the associated DCI, parameter \f$\Delta _{PRI}\f$.
/// \return PUCCH resource index in with a range of {0, ..., 15}.
inline unsigned get_pucch_default_resource_index(unsigned n_cce, unsigned nof_cce, unsigned delta_pri)
{
#ifdef SRSRAN_USE_ZIG_MAC
  return srsran_mac_zig_pucch_default_resource_index(n_cce, nof_cce, delta_pri);
#else
  return (2 * n_cce) / nof_cce + 2 * delta_pri;
#endif
}

/// \brief Gets the PRB indexes for PUCCH resource before dedicated PUCCH as per TS38.213 Section 9.2.1.
/// \param[in] r_pucch       PUCCH resource index, parameter \f$r_{PUCCH}\f$.
/// \param[in] rb_bwp_offset PRB offset, parameter \f$RB_{BWP}^{offset}\f$.
/// \param[in] nof_cs        Number of cyclic shifts, parameter \f$N_{CS}\f$.
/// \param[in] N_bwp_size    BWP size, parameter \f$N_{BWP}^{size}\f$.
/// \return A pair of values containing the PRB index for the first and second hops.
inline std::pair<unsigned, unsigned>
get_pucch_default_prb_index(unsigned r_pucch, unsigned rb_bwp_offset, unsigned nof_cs, unsigned N_bwp_size)
{
#ifdef SRSRAN_USE_ZIG_MAC
  uint32_t first = 0;
  uint32_t second = 0;
  const int rc = srsran_mac_zig_pucch_default_prb_index(r_pucch, rb_bwp_offset, nof_cs, N_bwp_size, &first, &second);
  srsran_assert(rc == 0, "Invalid PUCCH default PRB calculation input (error code {}).", rc);
  return {first, second};
#else
  srsran_assert(r_pucch < 16, "The PUCCH resource index {} exceeds the maximum allowed {}.", r_pucch, 16);

  unsigned prb_index_first  = rb_bwp_offset + (r_pucch / nof_cs);
  unsigned prb_index_second = N_bwp_size - 1 - prb_index_first;
  if (r_pucch / 8 == 1) {
    prb_index_second = rb_bwp_offset + ((r_pucch - 8) / nof_cs);
    prb_index_first  = N_bwp_size - 1 - prb_index_second;
  }

  return {prb_index_first, prb_index_second};
#endif
}

/// \brief Gets the PUCCH cyclic shift for PUCCH resource before dedicated PUCCH as per TS38.213 Section 9.2.1.
/// \param[in] r_pucch PUCCH resource index, parameter \f$r_{PUCCH}\f$.
/// \param[in] nof_cs  Number of cyclic shifts, parameter \f$N_{CS}\f$.
/// \return The PUCCH resource cyclic shift.
inline unsigned get_pucch_default_cyclic_shift(unsigned r_pucch, unsigned nof_cs)
{
#ifdef SRSRAN_USE_ZIG_MAC
  uint32_t result = 0;
  const int rc = srsran_mac_zig_pucch_default_cyclic_shift(r_pucch, nof_cs, &result);
  srsran_assert(rc == 0, "Invalid PUCCH default cyclic shift input (error code {}).", rc);
  return result;
#else
  srsran_assert(r_pucch < 16, "The PUCCH resource index {} exceeds the maximum allowed {}.", r_pucch, 16);
  srsran_assert(nof_cs > 0, "The number of cyclic shift must be greater than zero.");
  unsigned result = r_pucch % nof_cs;
  if (r_pucch > 8) {
    result = (r_pucch - 8) % nof_cs;
  }
  return result;
#endif
}

/// \brief Gets the PUCCH resource parameters before dedicated PUCCH resources are configured.
///
/// The values are given by TS38.213 Table 9.2.1-1.
///
/// \param[in] row_index PUCCH default row index, higher layer parameter \e pucch-ResourceCommon (TS38.331
/// Section 6.3.2, Information Element \e PUCCH-ConfigCommon). Possible values are {0, ... , 15}.
/// \param[in] bwp_size Active BWP size, parameter \f$N_{BWP}^{size}\f$ in TS38.213 Section 9.2.1.
/// \return A valid default PUCCH resource.
/// \remark An assertion is triggered if the row index exceeds its boundaries.
inline pucch_default_resource get_pucch_default_resource(unsigned index, unsigned N_bwp_size)
{
#ifdef SRSRAN_USE_ZIG_MAC
  srsran_mac_zig_pucch_default_resource_info zig_result{};
  const int rc = srsran_mac_zig_pucch_default_resource_get(index, N_bwp_size, &zig_result);
  srsran_assert(rc == 0, "Invalid PUCCH default resource row index {} (error code {}).", index, rc);
  pucch_default_resource result{};
  result.format = static_cast<pucch_format>(zig_result.format);
  result.first_symbol_index = zig_result.first_symbol_index;
  result.nof_symbols = zig_result.nof_symbols;
  result.rb_bwp_offset = zig_result.rb_bwp_offset;
  for (uint32_t i = 0; i != zig_result.nof_cs; ++i) {
    result.cs_indexes.push_back(zig_result.cs_indexes[i]);
  }
  return result;
#else
  static const std::array<pucch_default_resource, 16> table = {{{pucch_format::FORMAT_0, 12, 2, 0, {0, 3}},
                                                                {pucch_format::FORMAT_0, 12, 2, 0, {0, 4, 8}},
                                                                {pucch_format::FORMAT_0, 12, 2, 3, {0, 4, 8}},
                                                                {pucch_format::FORMAT_1, 10, 4, 0, {0, 6}},
                                                                {pucch_format::FORMAT_1, 10, 4, 0, {0, 3, 6, 9}},
                                                                {pucch_format::FORMAT_1, 10, 4, 2, {0, 3, 6, 9}},
                                                                {pucch_format::FORMAT_1, 10, 4, 4, {0, 3, 6, 9}},
                                                                {pucch_format::FORMAT_1, 4, 10, 0, {0, 6}},
                                                                {pucch_format::FORMAT_1, 4, 10, 0, {0, 3, 6, 9}},
                                                                {pucch_format::FORMAT_1, 4, 10, 2, {0, 3, 6, 9}},
                                                                {pucch_format::FORMAT_1, 4, 10, 4, {0, 3, 6, 9}},
                                                                {pucch_format::FORMAT_1, 0, 14, 0, {0, 6}},
                                                                {pucch_format::FORMAT_1, 0, 14, 0, {0, 3, 6, 9}},
                                                                {pucch_format::FORMAT_1, 0, 14, 2, {0, 3, 6, 9}},
                                                                {pucch_format::FORMAT_1, 0, 14, 4, {0, 3, 6, 9}},
                                                                {pucch_format::FORMAT_1, 0, 14, 0, {0, 3, 6, 9}}}};

  srsran_assert(
      index < table.size(), "PUCCH resource index {} exceeds the number of elements {}.", index, table.size());
  pucch_default_resource result = table[index];

  if (index == 15) {
    result.rb_bwp_offset = N_bwp_size / 4;
  }

  return result;
#endif
}

} // namespace srsran
