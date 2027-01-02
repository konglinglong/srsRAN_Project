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
#include "field_checkers.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi {

struct validator_report;

inline constexpr message_type_id tx_precoding_msg_type = message_type_id::dl_tti_request;

inline bool validate_tx_precoding_num_prbs(unsigned value, validator_report& report, unsigned pdu_type)
{
  static constexpr unsigned MIN_VALUE = 1;
  static constexpr unsigned MAX_VALUE = 275;

  return validate_field(MIN_VALUE, MAX_VALUE, value, "Number of PRGs", tx_precoding_msg_type, pdu_type, report);
}

inline bool validate_tx_precoding_prg_size(unsigned value, validator_report& report, unsigned pdu_type)
{
  static constexpr unsigned MIN_VALUE = 1;
  static constexpr unsigned MAX_VALUE = 275;

  return validate_field(MIN_VALUE, MAX_VALUE, value, "PRG size", tx_precoding_msg_type, pdu_type, report);
}

inline bool validate_tx_precoding_nof_beam_indexes_per_prg(unsigned value,
                                                           unsigned expected,
                                                           validator_report& report,
                                                           unsigned pdu_type)
{
#ifdef SRSRAN_USE_ZIG_FAPI
  return srsran_fapi_zig_p4_eq_u32(value, expected) != 0;
#else
  return validate_field_eq(expected, value, "Number of beam indexes", tx_precoding_msg_type, pdu_type, report);
#endif
}

/// Validates the given transmission precoding and beamforming PDU and returns true on success, otherwise false.
inline bool validate_tx_precoding_and_beamforming_pdu(const tx_precoding_and_beamforming_pdu& pdu,
                                                      validator_report&                       report,
                                                      dl_pdu_type                             pdu_type)
{
  bool result = true;

  const unsigned pdu_type_value = static_cast<unsigned>(pdu_type);

  // NOTE: TRP scheme property will not be validated as its range is not defined.
  result &= validate_tx_precoding_num_prbs(pdu.prgs.size(), report, pdu_type_value);
  result &= validate_tx_precoding_prg_size(pdu.prg_size, report, pdu_type_value);
  // NOTE: digBFInterfaces property will not be validated as it uses the variable whole range.
  // NOTE: PMidx property will not be validated as it uses the variable whole range.
  // NOTE: beamIdx property will not be validated as it uses the variable whole range.
  for (const auto& prg : pdu.prgs) {
    result &= validate_tx_precoding_nof_beam_indexes_per_prg(
        prg.beam_index.size(), pdu.dig_bf_interfaces, report, pdu_type_value);
  }

  return result;
}

} // namespace fapi
} // namespace srsran
