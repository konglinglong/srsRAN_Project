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

#include "srsran/fapi/messages/dl_tti_request.h"
#include "srsran/fapi_adaptor/precoding_matrix_repository.h"
#include "srsran/phy/upper/signal_processors/prs/prs_generator_configuration.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {

struct prs_generator_configuration;

namespace fapi_adaptor {

class precoding_matrix_repository;

/// \brief Helper function that converts from a PRS FAPI PDU to a PRS generator configuration.
///
/// \param[out] generator_config PRS generator configuration.
/// \param[in] fapi_pdu FAPI PDU received that contains all the PRS parameters.
/// \param[in] sfn SFN when the FAPI PDU was received.
/// \param[in] slot Slot when the FAPI PDU was received.
/// \param[in] pm_repo Precoding weight matrix repository.
inline void convert_prs_fapi_to_phy(prs_generator_configuration&       generator_config,
                                    const fapi::dl_prs_pdu&            fapi_pdu,
                                    uint16_t                           sfn,
                                    uint16_t                           slot,
                                    const precoding_matrix_repository& pm_repo)
{
  generator_config.slot            = slot_point(fapi_pdu.scs, sfn, slot);
  generator_config.cp              = fapi_pdu.cp;
  generator_config.n_id_prs        = fapi_pdu.nid_prs;
  generator_config.comb_size       = fapi_pdu.comb_size;
  generator_config.comb_offset     = fapi_pdu.comb_offset;
  generator_config.duration        = fapi_pdu.num_symbols;
  generator_config.start_symbol    = fapi_pdu.first_symbol;
  generator_config.prb_start       = fapi_pdu.start_rb;
  generator_config.freq_alloc      = interval<uint16_t>::start_and_len(fapi_pdu.start_rb, fapi_pdu.num_rbs);
#ifdef SRSRAN_USE_ZIG_FAPI
  generator_config.power_offset_dB =
      fapi_pdu.prs_power_offset.has_value()
          ? srsran_fapi_zig_p4_prs_power_offset_or_zero(1, fapi_pdu.prs_power_offset.value())
          : srsran_fapi_zig_p4_prs_power_offset_or_zero(0, 0.0F);
#else
  generator_config.power_offset_dB = fapi_pdu.prs_power_offset.has_value() ? fapi_pdu.prs_power_offset.value() : 0.f;
#endif
  generator_config.precoding       = precoding_configuration::make_wideband(
      pm_repo.get_precoding_matrix(fapi_pdu.precoding_and_beamforming.prgs.front().pm_index));
}

} // namespace fapi_adaptor
} // namespace srsran
