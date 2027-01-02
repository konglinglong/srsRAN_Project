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

#include "srsran/fapi/message_builders.h"
#include "srsran/scheduler/result/pdcch_info.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif
#include "srsran/fapi_adaptor/precoding_matrix_mapper.h"
#include "srsran/ran/pdcch/pdcch_constants.h"
#include "srsran/support/srsran_assert.h"

namespace srsran {
namespace fapi_adaptor {

inline void fill_mac_pdcch_bwp_parameters(fapi::dl_pdcch_pdu_builder&  builder,
                                          const bwp_configuration&     bwp_cfg,
                                          const coreset_configuration& coreset_cfg)
{
  const crb_interval& crbs = (coreset_cfg.id == to_coreset_id(0)) ? coreset_cfg.coreset0_crbs() : bwp_cfg.crbs;
  builder.set_bwp_parameters(crbs.length(), crbs.start(), bwp_cfg.scs, bwp_cfg.cp);
}

inline freq_resource_bitmap calculate_mac_pdcch_coreset0_freq_res_bitmap(const coreset_configuration& coreset_cfg)
{
  freq_resource_bitmap freq_bitmap_coreset0(pdcch_constants::MAX_NOF_FREQ_RESOURCES);
#ifdef SRSRAN_USE_ZIG_FAPI
  unsigned num_bits = srsran_fapi_zig_p4_div_u32(coreset_cfg.coreset0_crbs().length(),
                                                  pdcch_constants::NOF_RB_PER_FREQ_RESOURCE);
#else
  unsigned num_bits = coreset_cfg.coreset0_crbs().length() / pdcch_constants::NOF_RB_PER_FREQ_RESOURCE;
#endif
  freq_bitmap_coreset0.fill(0, num_bits);
  return freq_bitmap_coreset0;
}

inline void fill_mac_pdcch_coreset_parameters(fapi::dl_pdcch_pdu_builder&  builder,
                                              const coreset_configuration& coreset_cfg,
                                              unsigned                     start_symbol_index)
{
  builder.set_coreset_parameters(
      start_symbol_index,
      coreset_cfg.duration,
      (coreset_cfg.id == to_coreset_id(0)) ? calculate_mac_pdcch_coreset0_freq_res_bitmap(coreset_cfg)
                                           : coreset_cfg.freq_domain_resources(),
      coreset_cfg.interleaved.has_value() ? fapi::cce_to_reg_mapping_type::interleaved
                                          : fapi::cce_to_reg_mapping_type::non_interleaved,
      coreset_cfg.interleaved.has_value() ? coreset_cfg.interleaved.value().reg_bundle_sz : 6U,
      coreset_cfg.interleaved.has_value() ? coreset_cfg.interleaved.value().interleaver_sz : 0U,
      (coreset_cfg.id == to_coreset_id(0)) ? fapi::pdcch_coreset_type::pbch_or_coreset0
                                           : fapi::pdcch_coreset_type::other,
      coreset_cfg.interleaved.has_value() ? coreset_cfg.interleaved.value().shift_index : 0U,
      coreset_cfg.precoder_granurality);
}

inline void fill_mac_pdcch_precoding_and_beamforming(fapi::dl_dci_pdu_builder&      builder,
                                                     const precoding_matrix_mapper& pm_mapper,
                                                     unsigned                       cell_nof_prbs)
{
  fapi::tx_precoding_and_beamforming_pdu_builder pm_bf_builder = builder.get_tx_precoding_and_beamforming_pdu_builder();
  pm_bf_builder.set_basic_parameters(cell_nof_prbs, 0);
  mac_pdcch_precoding_info info;
  pm_bf_builder.add_prg(pm_mapper.map(info), {});
}

class precoding_matrix_mapper;

/// Collection of downlink DCIs that share the same BWP, CORESET and starting symbol.
struct mac_pdcch_pdu {
  /// Groups the DCI information.
  struct dci_info {
    dci_info(const dci_context_information* info_, const dci_payload* payload_) : info(info_), payload(payload_) {}
    const dci_context_information* info;
    const dci_payload*             payload;
  };

  const bwp_configuration*                                  bwp_cfg;
  const coreset_configuration*                              coreset_cfg;
  unsigned                                                  start_symbol;
  static_vector<dci_info, fapi::MAX_NUM_DCIS_PER_PDCCH_PDU> dcis;
};

/// \brief Helper function that converts from a PDCCH MAC PDU to a PDCCH FAPI PDU.
///
/// \param[out] builder PDCCH FAPI builder that helps to fill the PDU.
/// \param[in] mac_pdu  MAC PDCCH PDU to convert to FAPI.
/// \param[in] pm_mapper Precoding matrix mapper.
/// \param[in] cell_nof_prbs Cell number of PRBs.
inline void convert_pdcch_mac_to_fapi(fapi::dl_pdcch_pdu_builder&    builder,
                                      const mac_pdcch_pdu&           mac_pdu,
                                      const precoding_matrix_mapper& pm_mapper,
                                      unsigned                       cell_nof_prbs)
{
  const static_vector<mac_pdcch_pdu::dci_info, fapi::MAX_NUM_DCIS_PER_PDCCH_PDU>& dcis = mac_pdu.dcis;
  srsran_assert(!dcis.empty(), "No DCIs to add into the PDCCH PDU");

  const coreset_configuration& coreset_cfg = *mac_pdu.coreset_cfg;

  fill_mac_pdcch_bwp_parameters(builder, *mac_pdu.bwp_cfg, coreset_cfg);
  fill_mac_pdcch_coreset_parameters(builder, *mac_pdu.coreset_cfg, mac_pdu.start_symbol);

  for (const auto& dci : dcis) {
    fapi::dl_dci_pdu_builder dci_builder = builder.add_dl_dci();

    dci_builder.set_basic_parameters(dci.info->rnti,
                                     dci.info->n_id_pdcch_data,
                                     dci.info->n_rnti_pdcch_data,
                                     dci.info->cces.ncce,
                                     to_nof_cces(dci.info->cces.aggr_lvl));

    dci_builder.set_profile_nr_tx_power_info_parameters(dci.info->tx_pwr.pwr_ctrl_offset_ss);
    fill_mac_pdcch_precoding_and_beamforming(dci_builder, pm_mapper, cell_nof_prbs);
    dci_builder.set_parameters_v4_dci(dci.info->n_id_pdcch_dmrs);
    dci_builder.set_payload(*dci.payload);
    dci_builder.set_context_vendor_specific(
        dci.info->context.ss_id, dci.info->context.dci_format, dci.info->context.harq_feedback_timing);
  }
}

/// \brief Helper function that converts from a PDCCH MAC PDU to a PDCCH FAPI PDU.
///
/// \param[out] fapi_pdu PDCCH FAPI PDU that will store the converted data.
/// \param[in] mac_pdu  MAC PDCCH PDU to convert to FAPI.
/// \param[in] pm_mapper Precoding matrix mapper.
/// \param[in] cell_nof_prbs Cell number of PRBs.
inline void convert_pdcch_mac_to_fapi(fapi::dl_pdcch_pdu&            fapi_pdu,
                                      const mac_pdcch_pdu&           mac_pdu,
                                      const precoding_matrix_mapper& pm_mapper,
                                      unsigned                       cell_nof_prbs)
{
  fapi::dl_pdcch_pdu_builder builder(fapi_pdu);
  convert_pdcch_mac_to_fapi(builder, mac_pdu, pm_mapper, cell_nof_prbs);
}

} // namespace fapi_adaptor
} // namespace srsran
