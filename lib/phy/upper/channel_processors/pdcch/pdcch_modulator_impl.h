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
#include "srsran/phy/support/resource_grid_writer.h"
#include "srsran/phy/upper/channel_modulation/modulation_mapper.h"
#include "srsran/phy/upper/channel_processors/pdcch/pdcch_modulator.h"
#include "srsran/phy/upper/sequence_generators/pseudo_random_generator.h"
#include "srsran/phy/support/re_pattern.h"
#include "srsran/phy/support/resource_grid_mapper.h"
#include "srsran/ran/precoding/precoding_codebooks.h"
#include "srsran/srsvec/bit.h"
#include "srsran/srsvec/sc_prod.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

class resource_grid_mapper;

/// PDCCH modulator implementation.
class pdcch_modulator_impl : public pdcch_modulator
{
private:
  /// Defines the maximum number of resource blocks used in a transmission. It considers the maximum aggregation level
  /// of 16 and a REG size of 6 RB.
  static constexpr unsigned MAX_RB_PER_PDCCH = 16 * 6;

  /// Defines the number of resource elements available for PDCCH in a resource block.
  static constexpr unsigned NOF_RE_PER_RB = NRE - 3;

  /// Defines the maximum number of resource elements that can be utilised for a PDCCH transmission.
  static constexpr unsigned MAX_RE = NOF_RE_PER_RB * MAX_RB_PER_PDCCH;

  /// Defines the maximum number of bits that can be utilised for a PDCCH transmission.
  static constexpr unsigned MAX_BITS = MAX_RE * get_bits_per_symbol(modulation_scheme::QPSK);

  /// Provides an implementation of the modulator.
  std::unique_ptr<modulation_mapper> modulator;

  /// Provides an implementation of the pseudo-random generator.
  std::unique_ptr<pseudo_random_generator> scrambler;

  /// Provides an implementation of the resource grid mapper.
  std::unique_ptr<resource_grid_mapper> mapper;

  /// \brief Scrambles a codeword. Implements TS38.211 Section 7.3.2.3 Scrambling.
  ///
  /// \param[out] b_hat Output bits after scrambling.
  /// \param[in] b Inputs bits to scramble.
  /// \param[in] config Provides the scrambler configuration.
  void scramble(span<uint8_t> b_hat, span<const uint8_t> b, const config_t& config)
  {
    // Calculate initial sequence state.
    unsigned c_init = ((config.n_rnti << 16U) + config.n_id) % (1U << 31U);

    // Initialize the scrambler with the initial state.
    scrambler->init(c_init);

    // Apply sequence as unpacked XOR.
    scrambler->apply_xor(b_hat, b);
  }

  /// \brief Modulates a codeword. Implements TS38.211 Section 7.3.2.4 PDCCH modulation.
  ///
  /// \param[out] d_pdcch Output symbols.
  /// \param[in] b_hat Inputs bits to perform the modulation mapping.
  /// \param[in] scaling Indicates the signal scaling if the value is valid (not 0, NAN nor INF).
  void modulate(span<cf_t> d_pdcch, span<const uint8_t> b_hat, float scaling)
  {
    // Adapt the bits for the modulator.
    static_bit_buffer<MAX_BITS> b_hat_packed(b_hat.size());
    srsvec::bit_pack(b_hat_packed, b_hat);

    // Modulate as QPSK.
    modulator->modulate(d_pdcch, b_hat_packed, modulation_scheme::QPSK);

    // Apply scaling to conform power.
#ifdef SRSRAN_USE_ZIG_PHY
    if (srsran_phy_zig_p4_bool_identity(static_cast<double>((std::isnormal(scaling)) ? 1 : 0)) != 0) {
#else
    if (std::isnormal(scaling)) {
#endif
      srsvec::sc_prod(d_pdcch, d_pdcch, scaling);
    }
  }

  /// \brief Maps the modulated symbols to resource elements in the grid. Implements TS38.211 Section 7.3.2.5 Mapping
  /// to physical resources.
  ///
  /// \param[out] grid   Provides the destination resource grid.
  /// \param[in] d_pdcch Provides the block of complex-valued symbols to map.
  /// \param[in] config  Provides the mapper configuration.
  void map(resource_grid_writer& grid, const re_buffer_reader<>& d_pdcch, const config_t& config)
  {
    // Resource element allocation within a resource block for PDCCH.
    static const re_prb_mask re_mask = {true, false, true, true, true, false, true, true, true, false, true, true};

    // Create PDCCH mapping pattern.
    re_pattern pattern;
    pattern.crb_mask = config.rb_mask;
    pattern.symbols.fill(config.start_symbol_index, config.start_symbol_index + config.duration);
    pattern.re_mask = re_mask;

    // Actual mapping.
    mapper->map(grid, d_pdcch, pattern, config.precoding);
  }

public:
  // See interface for the documentation.
  void modulate(resource_grid_writer& grid, span<const uint8_t> data, const config_t& config) override
  {
    std::array<uint8_t, MAX_BITS> temp_b_hat;

    // Apply scrambling.
    span<uint8_t> b_hat = span<uint8_t>(temp_b_hat).first(data.size());
    scramble(b_hat, data, config);

    // Apply modulation mapping.
    static_re_buffer<1, MAX_RE> d_pdcch(1, data.size() / 2);
    modulate(d_pdcch.get_slice(0), b_hat, config.scaling);

    // Map to resource elements.
    map(grid, d_pdcch, config);
  }

  /// Generic PDCCH modulator instance constructor.
  pdcch_modulator_impl(std::unique_ptr<modulation_mapper>       modulator_,
                       std::unique_ptr<pseudo_random_generator> scrambler_,
                       std::unique_ptr<resource_grid_mapper>    mapper_) :
    modulator(std::move(modulator_)), scrambler(std::move(scrambler_)), mapper(std::move(mapper_))
  {
    srsran_assert(modulator, "Invalid modulator");
    srsran_assert(scrambler, "Invalid scrambler");
    srsran_assert(mapper, "Invalid resource grid mapper");
  }
};

} // namespace srsran
