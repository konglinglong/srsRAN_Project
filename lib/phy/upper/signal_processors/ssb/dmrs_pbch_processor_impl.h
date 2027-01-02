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

#include "srsran/adt/complex.h"
#include "srsran/phy/constants.h"
#include "srsran/phy/upper/sequence_generators/pseudo_random_generator.h"
#include "srsran/phy/upper/signal_processors/ssb/dmrs_pbch_processor.h"
#include "srsran/phy/support/resource_grid_writer.h"
#include "srsran/srsvec/conversion.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

class dmrs_pbch_processor_impl : public dmrs_pbch_processor
{
private:
  /// PBCH DM-RS stride within a resource block.
  static constexpr unsigned stride = 4U;
  /// Number of PBCH DM-RS per resource block.
  static constexpr unsigned nof_dmrs_prb = NRE / stride;
  /// Number of PBCH DM-RS contained in a full SS/PBCH block OFDM symbol.
  static constexpr unsigned nof_dmrs_full_symbol = SSB_BW_RB * nof_dmrs_prb;
  /// Number of PBCH DM-RS contained in one edge SS/PBCH block OFDM symbol.
  static constexpr unsigned nof_dmrs_edge_symbol = 4 * nof_dmrs_prb;
  /// Total number of resource elements for PBCH DM-RS in a SS/PBCH block.
  static constexpr unsigned NOF_RE = 2 * nof_dmrs_full_symbol + 2 * nof_dmrs_edge_symbol;

  std::unique_ptr<pseudo_random_generator> prg;

  /// \brief Computes the initial pseudo-random state
  /// \param [in] config provides the required parameters to calculate the value
  /// \return the initial pseudo-random state
  static unsigned c_init(const config_t& config)
  {
    // Default values for L_max == 4
    uint64_t i_ssb = (config.ssb_idx & 0b11U) + 4UL * config.hrf; // Least 2 significant bits

#ifdef SRSRAN_USE_ZIG_PHY
    if (srsran_phy_zig_p4_bool_identity(static_cast<double>((config.L_max == 8 || config.L_max == 64) ? 1 : 0)) != 0) {
#else
    if (config.L_max == 8 || config.L_max == 64) {
#endif
      i_ssb = config.ssb_idx & 0b111U; // Least 3 significant bits
    }

    return ((i_ssb + 1UL) * ((config.phys_cell_id / 4UL) + 1UL) << 11UL) + ((i_ssb + 1UL) << 6UL) +
           (config.phys_cell_id % 4);
  }

  /// \brief Implements TS38.211 Section 7.4.1.4.1 Sequence generation
  /// \param [out] sequence provides the destination of the sequence generation
  /// \param [in] config provides the required fields to generate the signal
  void generation(std::array<cf_t, NOF_RE>& sequence, const config_t& config) const
  {
    // Calculate initial state
    prg->init(c_init(config));

    // Generate sequence
    prg->generate(sequence, M_SQRT1_2);
  }

  /// \brief Implements TS38.211 Section 7.4.1.4.2 Mapping to physical resources
  /// \param [in] sequence provides the source of the sequence
  /// \param [out] grid provides the grid destination to map the signal
  /// \param [in] config provides the required fields to map the signal
  void mapping(const std::array<cf_t, NOF_RE>& sequence, resource_grid_writer& grid, const config_t& config) const
  {
    // Calculate index shift.
    uint32_t v = config.phys_cell_id % 4;

    const uint8_t  l0 = config.ssb_first_symbol;
    const uint16_t k0 = config.ssb_first_subcarrier;

    // For each port...
    for (unsigned port : config.ports) {
      // Convert symbols to complex BF16.
      std::array<cbf16_t, NOF_RE> symbols_cbf16;
      srsvec::convert(symbols_cbf16, sequence);

      // Create view with the symbols.
      span<const cbf16_t> symbols = symbols_cbf16;

      // Put sequence in symbol 1 (0 + v , 4 + v , 8 + v ,..., 236 + v).
      grid.put(port, l0 + 1, k0 + v, stride, symbols.first(nof_dmrs_full_symbol));
      symbols = symbols.last(symbols.size() - nof_dmrs_full_symbol);

      // Put sequence in symbol 2, lower section (0 + v , 4 + v , 8 + v ,..., 44 + v).
      grid.put(port, l0 + 2, k0 + v, stride, symbols.first(nof_dmrs_edge_symbol));
      symbols = symbols.last(symbols.size() - nof_dmrs_edge_symbol);

      // Put sequence in symbol 2, upper section (192 + v , 196 + v , 200 + v ,..., 236 + v).
      grid.put(port, l0 + 2, k0 + v + 192, stride, symbols.first(nof_dmrs_edge_symbol));
      symbols = symbols.last(symbols.size() - nof_dmrs_edge_symbol);

      // Put sequence in symbol 3 (0 + v , 4 + v , 8 + v ,..., 236 + v).
      grid.put(port, l0 + 3, k0 + v, stride, symbols.first(nof_dmrs_full_symbol));
    }
  }

public:
  dmrs_pbch_processor_impl(std::unique_ptr<pseudo_random_generator> pseudo_random_generator) :
    prg(std::move(pseudo_random_generator))
  {
    srsran_assert(prg, "Invalid PRG.");
  }

  // See interface for documentation.
  void map(resource_grid_writer& grid, const config_t& config) override
  {
    // Generate sequence
    std::array<cf_t, NOF_RE> sequence;
    generation(sequence, config);

    // Mapping to physical resources
    mapping(sequence, grid, config);
  }
};

} // namespace srsran
