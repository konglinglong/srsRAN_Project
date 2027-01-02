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
#include "srsran/phy/upper/channel_processors/ssb/ssb_processor.h"
#include "srsran/ran/ssb/pbch_mib_pack.h"
#include "srsran/srsvec/bit.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi_adaptor {

/// \brief Helper function that converts from a SSB FAPI PDU to a SSB processor PDU.
///
/// \param[out] proc_pdu SSB processor PDU.
/// \param[in] fapi_pdu FAPI PDU received that contains all the SSB parameters.
/// \param[in] sfn SFN when the FAPI PDU was received.
/// \param[in] slot Slot when the FAPI PDU was received.
/// \param[] scs_common Parameter subCarrierSpacingCommon as per TS38.331, Section 6.2.2 \c MIB message.
inline void unpack_ssb_bch_payload(span<uint8_t> dest, const fapi::dl_ssb_pdu& fapi_pdu)
{
  report_error_if_not(fapi_pdu.bch_payload_flag == fapi::bch_payload_type::phy_timing_info, "Invalid BCH payload flag");
  srsvec::bit_unpack(dest, fapi_pdu.bch_payload.bch_payload, dest.size());
}

#ifndef SRSRAN_USE_ZIG_FAPI
inline float convert_ssb_fapi_beta_pss(const fapi::dl_ssb_pdu& fapi_pdu)
{
  switch (fapi_pdu.beta_pss_profile_nr) {
    case fapi::beta_pss_profile_type::dB_0:
      return 0.F;
    case fapi::beta_pss_profile_type::dB_3:
      return 3.F;
    default:
      srsran_assert(0, "Invalid beta PSS profile");
      return 0;
  }
}
#endif

inline void convert_ssb_fapi_to_phy(ssb_processor::pdu_t&   proc_pdu,
                                    const fapi::dl_ssb_pdu& fapi_pdu,
                                    uint16_t                sfn,
                                    uint16_t                slot,
                                    subcarrier_spacing      scs_common)
{
  srsran_assert(scs_common != subcarrier_spacing::kHz240, "Invalid value for common subcarrier spacing");
  srsran_assert(fapi_pdu.ssb_maintenance_v3.scs != subcarrier_spacing::kHz60,
                "Invalid value for SSB subcarrier spacing");

#ifdef SRSRAN_USE_ZIG_FAPI
  srsran_fapi_zig_ssb_phy_config in{};
  in.sfn = sfn; in.slot = slot; in.scs = static_cast<uint32_t>(fapi_pdu.ssb_maintenance_v3.scs);
  in.phys_cell_id = fapi_pdu.phys_cell_id; in.ssb_idx = fapi_pdu.ssb_block_index;
  in.l_max = fapi_pdu.ssb_maintenance_v3.L_max;
  in.subcarrier_offset = fapi_pdu.ssb_subcarrier_offset;
  in.offset_pointA = fapi_pdu.ssb_offset_pointA.to_uint();
  in.pattern_case = static_cast<uint32_t>(fapi_pdu.ssb_maintenance_v3.case_type);
  in.common_scs = static_cast<uint32_t>(scs_common);
  in.beta_pss = static_cast<float>(static_cast<unsigned>(fapi_pdu.beta_pss_profile_nr));
  srsran_fapi_zig_ssb_phy_config out{};
  srsran_fapi_zig_convert_ssb_fapi_to_phy(&in, &out);
  proc_pdu.slot = slot_point(static_cast<subcarrier_spacing>(out.scs), out.sfn, out.slot);
  proc_pdu.phys_cell_id = out.phys_cell_id;
  proc_pdu.beta_pss = out.beta_pss;
  proc_pdu.ssb_idx = out.ssb_idx;
  proc_pdu.L_max = out.l_max;
  proc_pdu.subcarrier_offset = out.subcarrier_offset;
  proc_pdu.offset_to_pointA = out.offset_pointA;
  proc_pdu.pattern_case = static_cast<ssb_pattern_case>(out.pattern_case);
  proc_pdu.common_scs = static_cast<subcarrier_spacing>(out.common_scs);
#else
  proc_pdu.slot              = slot_point(fapi_pdu.ssb_maintenance_v3.scs, sfn, slot);
  proc_pdu.phys_cell_id      = fapi_pdu.phys_cell_id;
  proc_pdu.beta_pss          = convert_ssb_fapi_beta_pss(fapi_pdu);
  proc_pdu.ssb_idx           = fapi_pdu.ssb_block_index;
  proc_pdu.L_max             = fapi_pdu.ssb_maintenance_v3.L_max;
  proc_pdu.subcarrier_offset = fapi_pdu.ssb_subcarrier_offset;
  proc_pdu.offset_to_pointA  = fapi_pdu.ssb_offset_pointA;
  proc_pdu.pattern_case      = fapi_pdu.ssb_maintenance_v3.case_type;
  proc_pdu.common_scs        = scs_common;
#endif

  unpack_ssb_bch_payload(proc_pdu.mib_payload, fapi_pdu);

  // Use only a single port for SSB.
  proc_pdu.ports = {0};
}

} // namespace fapi_adaptor
} // namespace srsran
