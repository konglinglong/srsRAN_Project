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

#include "srsran/phy/upper/channel_processors/ssb/pbch_encoder.h"
#include "srsran/phy/upper/channel_processors/ssb/pbch_modulator.h"
#include "srsran/phy/upper/channel_processors/ssb/ssb_processor.h"
#include "srsran/phy/upper/signal_processors/ssb/dmrs_pbch_processor.h"
#include "srsran/phy/upper/signal_processors/ssb/pss_processor.h"
#include "srsran/phy/upper/signal_processors/ssb/sss_processor.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif
#include "srsran/ran/cyclic_prefix.h"
#include "srsran/support/math/math_utils.h"
#include "srsran/ran/ssb/ssb_mapping.h"

namespace srsran {

struct ssb_processor_config {
  std::unique_ptr<pbch_encoder>        encoder;
  std::unique_ptr<pbch_modulator>      modulator;
  std::unique_ptr<dmrs_pbch_processor> dmrs;
  std::unique_ptr<pss_processor>       pss;
  std::unique_ptr<sss_processor>       sss;
};

/// Implements a parameter validator for \ref ssb_processor_impl.
class ssb_processor_validator_impl : public ssb_pdu_validator
{
public:
  // See interface for documentation.
  error_type<std::string> is_valid(const ssb_processor::pdu_t& pdu) const override { return default_success_t(); }
};

/// SSB processor implementation.
class ssb_processor_impl : public ssb_processor
{
  std::unique_ptr<pbch_encoder>        encoder;
  std::unique_ptr<pbch_modulator>      modulator;
  std::unique_ptr<dmrs_pbch_processor> dmrs;
  std::unique_ptr<pss_processor>       pss;
  std::unique_ptr<sss_processor>       sss;

public:
  ssb_processor_impl(ssb_processor_config config) :
    encoder(std::move(config.encoder)),
    modulator(std::move(config.modulator)),
    dmrs(std::move(config.dmrs)),
    pss(std::move(config.pss)),
    sss(std::move(config.sss))
  {
    // Do nothing
  }

  void process(resource_grid_writer& grid, const pdu_t& pdu) override
  {
    unsigned l_start_in_burst = ssb_get_l_first(pdu.pattern_case, pdu.ssb_idx);
    unsigned l_start          = (l_start_in_burst % get_nsymb_per_slot(cyclic_prefix::NORMAL));
    unsigned k_start          = ssb_get_k_first(to_frequency_range(pdu.pattern_case),
                                       to_subcarrier_spacing(pdu.pattern_case),
                                       pdu.common_scs,
                                       pdu.offset_to_pointA,
                                       pdu.subcarrier_offset);

    srsran_assert((l_start_in_burst / get_nsymb_per_slot(cyclic_prefix::NORMAL)) == pdu.slot.hrf_slot_index(),
                  "Invalid slot index ({}) for SSB index {}",
                  pdu.slot.hrf_slot_index(),
                  l_start_in_burst);

    pbch_encoder::pbch_msg_t pbch_msg;
    pbch_msg.N_id    = pdu.phys_cell_id;
    pbch_msg.ssb_idx = pdu.ssb_idx;
    pbch_msg.L_max   = pdu.L_max;
    pbch_msg.hrf     = pdu.slot.is_odd_hrf();
    pbch_msg.payload = pdu.mib_payload;
    pbch_msg.sfn     = pdu.slot.sfn();
    pbch_msg.k_ssb   = pdu.subcarrier_offset;

    std::array<uint8_t, pbch_encoder::E> encoded_bits;
    encoder->encode(encoded_bits, pbch_msg);

    pbch_modulator::config_t modulator_config;
    modulator_config.phys_cell_id         = pdu.phys_cell_id;
    modulator_config.ssb_idx              = pdu.ssb_idx;
    modulator_config.ssb_first_subcarrier = k_start;
    modulator_config.ssb_first_symbol     = l_start;
    modulator_config.amplitude            = 1.0F;
    modulator_config.ports                = pdu.ports;

    modulator->put(encoded_bits, grid, modulator_config);

    dmrs_pbch_processor::config_t dmrs_config;
    dmrs_config.phys_cell_id         = pdu.phys_cell_id;
    dmrs_config.ssb_idx              = pdu.ssb_idx;
    dmrs_config.L_max                = pdu.L_max;
    dmrs_config.ssb_first_subcarrier = k_start;
    dmrs_config.ssb_first_symbol     = l_start;
    dmrs_config.hrf                  = pdu.slot.is_odd_hrf();
    dmrs_config.amplitude            = 1.0F;
    dmrs_config.ports                = pdu.ports;

    dmrs->map(grid, dmrs_config);

    pss_processor::config_t pss_config;
    pss_config.phys_cell_id         = pdu.phys_cell_id;
    pss_config.ssb_first_symbol     = l_start;
    pss_config.ssb_first_subcarrier = k_start;
    pss_config.amplitude            = convert_dB_to_amplitude(pdu.beta_pss);
    pss_config.ports                = pdu.ports;

    pss->map(grid, pss_config);

    sss_processor::config_t sss_config;
    sss_config.phys_cell_id         = pdu.phys_cell_id;
    sss_config.ssb_first_symbol     = l_start;
    sss_config.ssb_first_subcarrier = k_start;
    sss_config.amplitude            = 1.0F;
    sss_config.ports                = pdu.ports;

    sss->map(grid, sss_config);
  }
};

} // namespace srsran
