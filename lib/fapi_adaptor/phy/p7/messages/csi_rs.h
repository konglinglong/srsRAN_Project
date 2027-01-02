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
#include "srsran/phy/upper/signal_processors/nzp_csi_rs/nzp_csi_rs_generator.h"
#include "srsran/ran/csi_rs/csi_rs_pattern.h"
#include "srsran/ran/csi_rs/csi_rs_config_helpers.h"
#include "srsran/ran/csi_rs/frequency_allocation_type.h"
#include "srsran/ran/precoding/precoding_codebooks.h"
#include "srsran/srsvec/bit.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi_adaptor {

#ifndef SRSRAN_USE_ZIG_FAPI
inline float translate_csi_rs_amplitude(fapi::power_control_offset_ss power)
{
  float power_dB = to_int(power);
  return convert_dB_to_amplitude(power_dB);
}
#endif

/// \brief Helper function that converts from a CSI-RS FAPI PDU to a NZP-CSI-RS processor PDU.
///
/// \param[out] proc_pdu NZP-CSI-RS processor PDU.
/// \param[in] fapi_pdu FAPI PDU received that contains all the CSI-RS parameters.
/// \param[in] sfn SFN when the FAPI PDU was received.
/// \param[in] slot Slot when the FAPI PDU was received.
/// \param[in] cell_bandwidth_prb Cell bandwidth in PRB.
inline void convert_csi_rs_fapi_to_phy(nzp_csi_rs_generator::config_t& proc_pdu,
                                       const fapi::dl_csi_rs_pdu&      fapi_pdu,
                                       uint16_t                        sfn,
                                       uint16_t                        slot,
                                       uint16_t                        cell_bandwidth_prb)
{
#ifdef SRSRAN_USE_ZIG_FAPI
  uint32_t freq_mask = 0;
  for (unsigned i = 0, e = fapi_pdu.freq_domain.size(); i != e; ++i) {
    if (fapi_pdu.freq_domain.test(i)) {
      freq_mask |= (1U << i);
    }
  }
  srsran_fapi_zig_csi_rs_phy_config in{};
  in.sfn = sfn; in.slot = slot; in.scs = static_cast<uint32_t>(fapi_pdu.scs); in.cp = static_cast<uint32_t>(fapi_pdu.cp);
  in.start_rb = fapi_pdu.start_rb; in.nof_rb = static_cast<uint32_t>(fapi_pdu.num_rbs);
  in.cell_bandwidth_prb = cell_bandwidth_prb; in.row = fapi_pdu.row; in.freq_mask = freq_mask;
  in.symbol_l0 = fapi_pdu.symb_L0; in.symbol_l1 = fapi_pdu.symb_L1;
  in.cdm = static_cast<uint32_t>(fapi_pdu.cdm_type); in.freq_density = static_cast<uint32_t>(fapi_pdu.freq_density);
  in.scrambling_id = fapi_pdu.scramb_id;
  in.power_control_offset_ss = static_cast<uint32_t>(fapi_pdu.power_control_offset_ss_profile_nr);
  srsran_fapi_zig_csi_rs_phy_config out{};
  srsran_fapi_zig_convert_csi_rs_fapi_to_phy(&in, &out);
  proc_pdu.slot = slot_point(static_cast<subcarrier_spacing>(out.scs), out.sfn, out.slot);
  proc_pdu.cp = cyclic_prefix(static_cast<cyclic_prefix::options>(out.cp));
  proc_pdu.start_rb = out.start_rb; proc_pdu.nof_rb = static_cast<uint16_t>(out.nof_rb);
  proc_pdu.csi_rs_mapping_table_row = out.row;
  proc_pdu.freq_allocation_ref_idx.clear();
  for (unsigned i = 0; i != out.k_ref_count; ++i) {
    proc_pdu.freq_allocation_ref_idx.push_back(out.k_ref[i]);
  }
  proc_pdu.symbol_l0 = out.symbol_l0; proc_pdu.symbol_l1 = out.symbol_l1;
  proc_pdu.cdm = static_cast<csi_rs_cdm_type>(out.cdm);
  proc_pdu.freq_density = static_cast<csi_rs_freq_density_type>(out.freq_density);
  proc_pdu.scrambling_id = out.scrambling_id;
  proc_pdu.amplitude = convert_dB_to_amplitude(static_cast<float>(out.amplitude_db));
  proc_pdu.precoding = precoding_configuration::make_wideband(make_identity(out.nof_ports));
#else
  proc_pdu.slot = slot_point(fapi_pdu.scs, sfn, slot);
  proc_pdu.cp   = fapi_pdu.cp;
  proc_pdu.start_rb = fapi_pdu.start_rb;
  proc_pdu.nof_rb   = std::min(fapi_pdu.num_rbs, static_cast<uint16_t>(cell_bandwidth_prb - fapi_pdu.start_rb));
  proc_pdu.csi_rs_mapping_table_row = fapi_pdu.row;
  csi_rs::convert_freq_domain(proc_pdu.freq_allocation_ref_idx, fapi_pdu.freq_domain, fapi_pdu.row);
  proc_pdu.symbol_l0 = fapi_pdu.symb_L0; proc_pdu.symbol_l1 = fapi_pdu.symb_L1;
  proc_pdu.cdm = fapi_pdu.cdm_type; proc_pdu.freq_density = fapi_pdu.freq_density;
  proc_pdu.scrambling_id = fapi_pdu.scramb_id;
  proc_pdu.amplitude = translate_csi_rs_amplitude(fapi_pdu.power_control_offset_ss_profile_nr);
  unsigned nof_ports = csi_rs::get_nof_csi_rs_ports(fapi_pdu.row);
  proc_pdu.precoding = precoding_configuration::make_wideband(make_identity(nof_ports));
#endif
}

/// \brief Gets the CSI-RS pattern from the given FAPI PDU.
///
/// \param[out] pattern CSI-RS pattern.
/// \param[in] fapi_pdu FAPI PDU received that contains all the CSI-RS parameters.
/// \param[in] cell_bandwidth_prb Cell bandwidth in PRB.
inline void get_csi_rs_pattern_from_fapi_pdu(csi_rs_pattern&            pattern,
                                             const fapi::dl_csi_rs_pdu& fapi_pdu,
                                             uint16_t                   cell_bandwidth_prb)
{
  csi_rs_pattern_configuration config;
  config.start_rb = fapi_pdu.start_rb;
  config.nof_rb   = std::min(fapi_pdu.num_rbs, static_cast<uint16_t>(cell_bandwidth_prb - fapi_pdu.start_rb));
  config.csi_rs_mapping_table_row = fapi_pdu.row;
  csi_rs::convert_freq_domain(config.freq_allocation_ref_idx, fapi_pdu.freq_domain, fapi_pdu.row);
  config.symbol_l0    = fapi_pdu.symb_L0;
  config.symbol_l1    = fapi_pdu.symb_L1;
  config.cdm          = fapi_pdu.cdm_type;
  config.freq_density = fapi_pdu.freq_density;
  pattern = get_csi_rs_pattern(config);
}

} // namespace fapi_adaptor
} // namespace srsran
