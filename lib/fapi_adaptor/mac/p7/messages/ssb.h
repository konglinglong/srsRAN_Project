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
#include "srsran/mac/mac_cell_result.h"
#include "srsran/ran/ssb/pbch_mib_pack.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi_adaptor {

/// \brief Helper function that converts from a SSB MAC PDU to a SSB FAPI PDU.
///
/// \param[out] fapi_pdu  SSB FAPI PDU that will store the converted data.
/// \param[in] mac_pdu    SSB MAC PDU to convert to SSB FAPI PDU.
/// \param[in] slot       Slot point associated to this PDU.
inline fapi::beta_pss_profile_type convert_ssb_mac_to_fapi_beta(ssb_pss_to_sss_epre value)
{
#ifdef SRSRAN_USE_ZIG_FAPI
  return static_cast<fapi::beta_pss_profile_type>(
      srsran_fapi_zig_epre_to_beta_pss_profile(static_cast<uint8_t>(value)));
#else
  switch (value) {
    case ssb_pss_to_sss_epre::dB_0:
      return fapi::beta_pss_profile_type::dB_0;
    case ssb_pss_to_sss_epre::dB_3:
      return fapi::beta_pss_profile_type::dB_3;
    default:
      break;
  }
  return fapi::beta_pss_profile_type::dB_0;
#endif
}

inline uint32_t generate_bch_payload(const dl_ssb_pdu& mac_pdu, uint32_t sfn, bool hrf, subcarrier_spacing scs_common)
{
  pbch_mib_message msg = {.sfn                   = sfn,
                          .hrf                   = hrf,
                          .scs_common            = scs_common,
                          .subcarrier_offset     = mac_pdu.subcarrier_offset,
                          .dmrs_typeA_pos        = mac_pdu.mib_data.dmrs_typeA_pos,
                          .pdcch_config_sib1     = mac_pdu.mib_data.pdcch_config_sib1,
                          .cell_barred           = mac_pdu.mib_data.cell_barred,
                          .intrafreq_reselection = mac_pdu.mib_data.intra_freq_reselection,
                          .ssb_block_index       = mac_pdu.ssb_index};

  return pbch_mib_pack(msg);
}

void convert_ssb_mac_to_fapi(fapi::dl_ssb_pdu_builder& builder,
                                    const srsran::dl_ssb_pdu& mac_pdu,
                                    slot_point                slot);

inline void convert_ssb_mac_to_fapi(fapi::dl_ssb_pdu& fapi_pdu, const srsran::dl_ssb_pdu& mac_pdu, slot_point slot)
{
  fapi::dl_ssb_pdu_builder builder(fapi_pdu);

  convert_ssb_mac_to_fapi(builder, mac_pdu, slot);
}

/// \brief Helper function that converts from a SSB MAC PDU to a SSB FAPI PDU.
///
/// \param[out] builder   SSB FAPI builder that helps to fill the PDU.
/// \param[in] mac_pdu    SSB MAC PDU to convert to SSB FAPI PDU.
/// \param[in] slot       Slot point associated to this PDU.
inline void convert_ssb_mac_to_fapi(fapi::dl_ssb_pdu_builder& builder,
                                    const srsran::dl_ssb_pdu& mac_pdu,
                                    slot_point                slot)
{
  builder.set_basic_parameters(mac_pdu.pci,
                               convert_ssb_mac_to_fapi_beta(mac_pdu.pss_to_sss_epre),
                               mac_pdu.ssb_index,
                               mac_pdu.subcarrier_offset.to_uint(),
                               mac_pdu.offset_to_pointA);

  builder.set_maintenance_v3_basic_parameters(mac_pdu.ssb_case, mac_pdu.scs, mac_pdu.L_max);

  builder.set_bch_payload_phy_timing_info(generate_bch_payload(mac_pdu, slot.sfn(), slot.is_odd_hrf(), slot.scs()) >>
                                          8);
}

} // namespace fapi_adaptor
} // namespace srsran
