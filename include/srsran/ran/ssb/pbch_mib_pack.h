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

#include "srsran/ran/ssb/pbch_mib_message.h"
#include <cstdint>
#include <type_traits>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

/// \brief Packs the PBCH timing parameters in 8 bits.
///
/// The PBCH payload generation is described in TS38.212 Section 7.1.1.
///
/// \param[in] sfn               System Frame Number (0..1023).
/// \param[in] hrf               \c true if the SS/PBCH block transmission is in an odd half frame, \c false otherwise.
/// \param[in] ssb_block_index   SS/PBCH block opportunity index in a 5ms burst.
/// \param[in] subcarrier_offset Parameter \e ssb-SubcarrierOffset.
/// \param[in] Lmax              Maximum number of SS/PBCH block candidates in a 5ms burst, described in TS38.213
///                              Section 4.1.
/// \return The packed PBCH parameters.
inline uint8_t pbch_timing_pack(uint32_t              sfn,
                                bool                  hrf,
                                uint8_t               ssb_block_index,
                                ssb_subcarrier_offset subcarrier_offset,
                                unsigned              L_max)
{
#ifdef SRSRAN_USE_ZIG_RAN
  return srsran_ran_zig_pbch_timing_pack(sfn, hrf ? 1 : 0, ssb_block_index, subcarrier_offset.value(), L_max);
#else
  uint8_t payload = 0;

  // Add the SFN. - 4 bit LSB.
  payload |= ((sfn & 0xfU) << 4U);

  // Half-radio frame bit.
  payload |= (hrf << 3U);

  if (L_max == 64) {
    // Pack the 6th, 5th and 4th bits of SS/PBCH block index.
    payload |= ((ssb_block_index >> 3U) & 7U);
  } else {
    // 3rd LSB set to MSB of the SSB subcarrier offset. 2nd and 1st bits are reserved.
    payload |= (((subcarrier_offset.value() >> 4U) & 1U) << 2U);
  }

  return payload;
#endif
}

/// \brief Packs the Master Information Block (MIB).
///
/// The MIB contents are described by the Information Element \e MIB in TS38.331 Section 6.2.2.
///
/// \param[in] msg   PBCH Message containing an MIB for packing.
/// \return Packed MIB payload.
inline uint32_t pbch_mib_pack(const pbch_mib_message& msg)
{
#ifdef SRSRAN_USE_ZIG_RAN
  const bool scs_flag = (msg.scs_common == subcarrier_spacing::kHz30 || msg.scs_common == subcarrier_spacing::kHz120);
  return srsran_ran_zig_pbch_mib_pack(msg.sfn,
                                      scs_flag ? 1 : 0,
                                      msg.subcarrier_offset.value(),
                                      static_cast<uint8_t>(msg.dmrs_typeA_pos),
                                      msg.pdcch_config_sib1,
                                      msg.cell_barred ? 1 : 0,
                                      msg.intrafreq_reselection ? 1 : 0);
#else
  uint32_t payload = 0;

  // CHOICE in BCCH-BCH-MessageType - 1 bit.
  // Set to zero.

  // Pack msg.

  // systemFrameNumber - 6 bits MSB.
  payload |= (((msg.sfn >> 4U) & 0x3fU) << 25U);

  // subCarrierSpacingCommon - 1 bit.
  bool scs_flag = (msg.scs_common == subcarrier_spacing::kHz30 || msg.scs_common == subcarrier_spacing::kHz120);
  payload |= (scs_flag << 24U);

  // ssb-SubcarrierOffset - 4 bits.
  payload |= ((msg.subcarrier_offset.value() & 0xfU) << 20U);

  // dmrs-TypeA-Position - 1 bit.
  payload |= ((static_cast<std::underlying_type_t<dmrs_typeA_position>>(msg.dmrs_typeA_pos) & 0x1U) << 19U);

  // pdcch-ConfigSIB1 - 8 bits.
  payload |= ((msg.pdcch_config_sib1 & 0xffU) << 11U);

  // Barred - 1 bit.
  payload |= ((msg.cell_barred ? 0U : 1U) << 10U);

  // intraFreqReselection - 1 bit.
  payload |= ((msg.intrafreq_reselection ? 0U : 1U) << 9U);

  // Spare - 1 bit.
  // Leave to zero.

  return payload;
#endif
}

/// \brief Packs the PBCH payload including the Master Information Block (MIB) and the timing bits.
///
/// The PBCH payload generation is described in TS38.212 Section 7.1.1. The MIB contents are described by the
/// Information Element \e MIB in TS38.331 Section 6.2.2.
///
/// \param[in] msg   PBCH Message containing an MIB for packing.
/// \param[in] Lmax  Maximum number of SS/PBCH block candidates in a 5ms burst, described in TS38.213
///                  Section 4.1.
/// \return Packed PBCH payload.
inline uint32_t pbch_mib_and_timing_pack(const pbch_mib_message& msg, unsigned L_max)
{
#ifdef SRSRAN_USE_ZIG_RAN
  const bool scs_flag = (msg.scs_common == subcarrier_spacing::kHz30 || msg.scs_common == subcarrier_spacing::kHz120);
  return srsran_ran_zig_pbch_mib_and_timing_pack(msg.sfn,
                                                 msg.hrf ? 1 : 0,
                                                 msg.ssb_block_index,
                                                 msg.subcarrier_offset.value(),
                                                 L_max,
                                                 scs_flag ? 1 : 0,
                                                 static_cast<uint8_t>(msg.dmrs_typeA_pos),
                                                 msg.pdcch_config_sib1,
                                                 msg.cell_barred ? 1 : 0,
                                                 msg.intrafreq_reselection ? 1 : 0);
#else
  return (pbch_mib_pack(msg) | pbch_timing_pack(msg.sfn, msg.hrf, msg.ssb_block_index, msg.subcarrier_offset, L_max));
#endif
}

} // namespace srsran
