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
#include "srsran/phy/upper/channel_processors/pdcch/pdcch_processor.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif
#include "srsran/fapi_adaptor/precoding_matrix_repository.h"
#include "srsran/srsvec/bit.h"
#include "srsran/support/error_handling.h"

namespace srsran {
namespace fapi_adaptor {

inline void fill_phy_pdcch_dci(pdcch_processor::pdu_t&            proc_pdu,
                               const fapi::dl_pdcch_pdu&          fapi_pdu,
                               uint16_t                           i_dci,
                               const precoding_matrix_repository& pm_repo)
{
  const auto& fapi_dci    = fapi_pdu.dl_dci[i_dci];
  const auto& fapi_dci_v4 = fapi_pdu.parameters_v4.params[i_dci];
  pdcch_processor::dci_description& dci = proc_pdu.dci;

  dci.rnti              = to_value(fapi_dci.rnti);
  dci.n_id_pdcch_data   = fapi_dci.nid_pdcch_data;
  dci.n_id_pdcch_dmrs   = fapi_dci_v4.nid_pdcch_dmrs;
  dci.n_rnti            = fapi_dci.nrnti_pdcch_data;
  dci.cce_index         = fapi_dci.cce_index;
  dci.aggregation_level = fapi_dci.aggregation_level;

  if (const auto* profile_nr = std::get_if<fapi::dl_dci_pdu::power_profile_nr>(&fapi_dci.power_config)) {
    dci.dmrs_power_offset_dB = profile_nr->power_control_offset_ss;
    dci.data_power_offset_dB = dci.dmrs_power_offset_dB;
  } else if (const auto* profile_sss = std::get_if<fapi::dl_dci_pdu::power_profile_sss>(&fapi_dci.power_config)) {
    dci.dmrs_power_offset_dB = profile_sss->dmrs_power_offset_db;
    dci.data_power_offset_dB = profile_sss->data_power_offset_db;
  } else {
    report_error("PDCCH PDU power values are not configured");
  }

  dci.payload.resize(fapi_dci.payload.size());
  fapi_dci.payload.to_unpacked_bits(span<uint8_t>{dci.payload.data(), dci.payload.size()});

  srsran_assert(fapi_dci.precoding_and_beamforming.prgs.size() == 1U,
                "Unsupported number of PRGs={}",
                fapi_dci.precoding_and_beamforming.prgs.size());
  dci.precoding = precoding_configuration::make_wideband(
      pm_repo.get_precoding_matrix(fapi_dci.precoding_and_beamforming.prgs.front().pm_index));

  proc_pdu.context = fapi_pdu.dl_dci[i_dci].context;
}

inline void fill_phy_pdcch_coreset(pdcch_processor::coreset_description& coreset, const fapi::dl_pdcch_pdu& fapi_pdu)
{
  coreset.bwp_size_rb         = fapi_pdu.coreset_bwp_size;
  coreset.bwp_start_rb        = fapi_pdu.coreset_bwp_start;
  coreset.start_symbol_index  = fapi_pdu.start_symbol_index;
  coreset.duration            = fapi_pdu.duration_symbols;
  coreset.frequency_resources = fapi_pdu.freq_domain_resource;

#ifdef SRSRAN_USE_ZIG_FAPI
  if (srsran_fapi_zig_p4_eq_u32(static_cast<uint32_t>(fapi_pdu.coreset_type),
                                static_cast<uint32_t>(fapi::pdcch_coreset_type::pbch_or_coreset0)) != 0) {
#else
  if (fapi_pdu.coreset_type == fapi::pdcch_coreset_type::pbch_or_coreset0) {
#endif
    coreset.cce_to_reg_mapping = pdcch_processor::cce_to_reg_mapping_type::CORESET0;
    coreset.reg_bundle_size  = 0;
    coreset.interleaver_size = 0;
    coreset.shift_index      = fapi_pdu.shift_index;
    return;
  }

  if (fapi_pdu.cce_reg_mapping_type == fapi::cce_to_reg_mapping_type::non_interleaved) {
    coreset.cce_to_reg_mapping = pdcch_processor::cce_to_reg_mapping_type::NON_INTERLEAVED;
    coreset.reg_bundle_size  = 0;
    coreset.interleaver_size = 0;
    coreset.shift_index      = 0;
    return;
  }

  coreset.cce_to_reg_mapping = pdcch_processor::cce_to_reg_mapping_type::INTERLEAVED;
  coreset.reg_bundle_size  = fapi_pdu.reg_bundle_size;
  coreset.interleaver_size = fapi_pdu.interleaver_size;
  coreset.shift_index      = fapi_pdu.shift_index;
}

class precoding_matrix_repository;

/// Helper function that converts from a PDCCH FAPI PDU to a PDCCH processor PDU.
///
/// \param[out] proc_pdu PDCCH processor PDU.
/// \param[in] fapi_pdu FAPI PDU received that contains all the CSI-RS parameters.
/// \param[in] sfn SFN when the FAPI PDU was received.
/// \param[in] slot Slot when the FAPI PDU was received.
/// \param[in] i_dci DCI index.
/// \param[in] pm_repo Precoding matrix repository.
inline void convert_pdcch_fapi_to_phy(pdcch_processor::pdu_t&            proc_pdu,
                                      const fapi::dl_pdcch_pdu&          fapi_pdu,
                                      uint16_t                           sfn,
                                      uint16_t                           slot,
                                      uint16_t                           i_dci,
                                      const precoding_matrix_repository& pm_repo)
{
  proc_pdu.slot = slot_point(fapi_pdu.scs, sfn, slot);
  proc_pdu.cp   = fapi_pdu.cp;
  fill_phy_pdcch_coreset(proc_pdu.coreset, fapi_pdu);
  fill_phy_pdcch_dci(proc_pdu, fapi_pdu, i_dci, pm_repo);
}

} // namespace fapi_adaptor
} // namespace srsran
