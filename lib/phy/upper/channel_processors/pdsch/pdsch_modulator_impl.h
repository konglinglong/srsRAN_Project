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

#include "srsran/phy/support/re_buffer.h"
#include "srsran/phy/support/resource_grid_mapper.h"
#include "srsran/phy/upper/channel_processors/pdsch/pdsch_modulator.h"
#include "srsran/phy/upper/sequence_generators/pseudo_random_generator.h"
#include "srsran/ran/pdsch/pdsch_constants.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif
#include "srsran/srsvec/bit.h"
#include "srsran/support/math/math_utils.h"
#include <cmath>

namespace srsran {

/// Describes a generic implementation of a PDSCH modulator, defined by TS38.211 Section 7.3.1
class pdsch_modulator_impl : public pdsch_modulator
{
private:
  std::unique_ptr<modulation_mapper>       modulator;
  std::unique_ptr<pseudo_random_generator> scrambler;
  std::unique_ptr<resource_grid_mapper>    mapper;

  /// \brief Scrambles a codeword. Implements TS38.211 Section 7.3.1.1 Scrambling.
  ///
  /// \param[in] b Inputs bits to scramble.
  /// \param[in] q Codeword index {0,1}.
  /// \param[in] config Provides the scrambler configuration.
  /// \return Output bits after scrambling.
  const bit_buffer& scramble(const bit_buffer& b, unsigned q, const config_t& config)
  {
    temp_b_hat.resize(b.size());

    unsigned c_init = (static_cast<unsigned>(config.rnti) << 15U) + (q << 14U) + config.n_id;

    scrambler->init(c_init);
    scrambler->apply_xor(temp_b_hat, b);

    return temp_b_hat;
  }

  /// \brief Modulates a codeword. Implements TS38.211 Section 7.3.1.2 Modulation.
  ///
  /// \param[out] d_pdsch Output symbols.
  /// \param[in] b_hat Inputs bits to perform the modulation mapping.
  /// \param[in] modulation Indicates the modulation scheme (QPSK, 16QAM, ...).
  /// \return The modulation scaling factor.
  float modulate(span<ci8_t> d_pdsch, const bit_buffer& b_hat, modulation_scheme modulation)
  {
    return modulator->modulate(d_pdsch, b_hat, modulation);
  }

  /// \brief Maps resource elements into the resource grid.
  ///
  /// Implements TS38.211 sections 7.3.1.4 Antenna port mapping, 7.3.1.5 Layer mapping, 7.3.1.5 Mapping to virtual
  /// resource blocks and 7.3.1.6 Mapping from virtual to physical resource blocks.
  ///
  /// \param[out] grid   Resource grid writer interface.
  /// \param[in] data_re PDSCH resource elements.
  /// \param[in] config  PDSCH modulator configuration parameters.
  /// \note The number of layers and codewords is deduced from the parameters.
  void map(resource_grid_writer& grid, span<const ci8_t> data_re, float scaling, const config_t& config)
  {
    srsran_assert(config.time_alloc.stop() <= MAX_NSYMB_PER_SLOT,
                  "The time allocation of the transmission {} exceeds the slot boundary.",
                  config.time_alloc);

    symbol_slot_mask symbols;
    symbols.fill(config.time_alloc.start(), config.time_alloc.stop());

    re_pattern_list reserved(config.reserved);

    re_pattern dmrs_pattern = config.dmrs_config_type.get_dmrs_pattern(
        config.bwp.start(), config.bwp.length(), config.nof_cdm_groups_without_data, config.dmrs_symb_pos);

    reserved.merge(dmrs_pattern);

#ifdef SRSRAN_USE_ZIG_PHY
    if (srsran_phy_zig_p4_bool_identity(static_cast<double>((std::isnormal(config.scaling)) ? 1 : 0)) != 0) {
#else
    if (std::isnormal(config.scaling)) {
#endif
      scaling *= config.scaling;
    }
    precoding_configuration precoding2 = config.precoding;
    precoding2 *= scaling;

    resource_grid_mapper::symbol_buffer_adapter buffer_adapter(data_re);

    resource_grid_mapper::allocation_configuration allocation = {
        .bwp = config.bwp, .freq_alloc = config.freq_allocation, .time_alloc = config.time_alloc};

    mapper->map(grid, buffer_adapter, allocation, reserved, precoding2);
  }

  /// Temporary buffer for scrambled sequence.
  static_bit_buffer<pdsch_constants::CODEWORD_MAX_SIZE.value()> temp_b_hat;
  /// Temporary buffer for the PDSCH modulated symbols.
  std::array<ci8_t, pdsch_constants::CODEWORD_MAX_SYMBOLS> temp_pdsch_symbols;

public:
  /// \brief Generic PDSCH modulator instance constructor.
  pdsch_modulator_impl(std::unique_ptr<modulation_mapper>       modulator_,
                       std::unique_ptr<pseudo_random_generator> scrambler_,
                       std::unique_ptr<resource_grid_mapper>    mapper_) :
    modulator(std::move(modulator_)), scrambler(std::move(scrambler_)), mapper(std::move(mapper_))
  {
    srsran_assert(modulator, "Invalid modulator");
    srsran_assert(scrambler, "Invalid scrambler");
    srsran_assert(mapper, "Invalid mapper");
  }

  // See interface for the documentation.
  void modulate(resource_grid_writer& grid, srsran::span<const bit_buffer> codewords, const config_t& config) override
  {
    srsran_assert(codewords.size() == 1, "Only one PDSCH codeword is currently supported");

    modulation_scheme mod = config.modulation1;
    unsigned          Qm  = get_bits_per_symbol(mod);

    unsigned nof_bits = codewords[0].size();
    unsigned nof_re   = nof_bits / Qm;

    const bit_buffer& b_hat = scramble(codewords[0], 0, config);

    span<ci8_t> pdsch_symbols = span<ci8_t>(temp_pdsch_symbols).first(nof_re);

    float scaling = modulate(pdsch_symbols, b_hat, mod);

    map(grid, pdsch_symbols, scaling, config);
  }
};

} // namespace srsran
