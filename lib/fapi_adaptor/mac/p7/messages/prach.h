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
#include "srsran/ran/prach/prach_format_type.h"
#include "srsran/scheduler/result/prach_info.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {

struct prach_occasion_info;

namespace fapi_adaptor {

/// \brief Helper function that converts from a PRACH MAC PDU to a PRACH FAPI PDU.
///
/// \param[out] fapi_pdu PRACH FAPI PDU that will store the converted data.
/// \param[in] mac_pdu MAC PDU that contains the PRACH parameters.
inline void convert_prach_mac_to_fapi(fapi::ul_prach_pdu_builder& builder, const prach_occasion_info& mac_pdu)
{
  // NOTE: For long preambles the number of time-domain PRACH occasions parameter does not apply, so set it to 1 to be
  // compliant with the FAPI specification.
#ifdef SRSRAN_USE_ZIG_FAPI
  unsigned nof_prach_occasions = 0;
  unsigned format = 0, index_fd_ra = 0, start_symbol = 0, nof_cs = 0, nof_fd_ra = 0, start_preamble_index = 0,
           nof_preamble_indices = 0;
  srsran_fapi_zig_convert_prach_mac_to_fapi(mac_pdu.pci,
                                            static_cast<uint32_t>(mac_pdu.format),
                                            is_long_preamble(mac_pdu.format) ? 1 : 0,
                                            mac_pdu.nof_prach_occasions,
                                            mac_pdu.index_fd_ra,
                                            mac_pdu.start_symbol,
                                            mac_pdu.nof_cs,
                                            mac_pdu.nof_fd_ra,
                                            mac_pdu.start_preamble_index,
                                            mac_pdu.nof_preamble_indexes,
                                            &nof_prach_occasions,
                                            &format,
                                            &index_fd_ra,
                                            &start_symbol,
                                            &nof_cs,
                                            &nof_fd_ra,
                                            &start_preamble_index,
                                            &nof_preamble_indices);
  builder.set_basic_parameters(mac_pdu.pci,
                               nof_prach_occasions,
                               static_cast<decltype(mac_pdu.format)>(format),
                               index_fd_ra,
                               start_symbol,
                               nof_cs);
#else
  unsigned nof_prach_occasions = is_long_preamble(mac_pdu.format) ? 1U : mac_pdu.nof_prach_occasions;

  builder.set_basic_parameters(
      mac_pdu.pci, nof_prach_occasions, mac_pdu.format, mac_pdu.index_fd_ra, mac_pdu.start_symbol, mac_pdu.nof_cs);
#endif

  // NOTE: Parameter not used for now, setting value to 0.
  static constexpr unsigned handle = 0;
  // NOTE: As only one configuration is supported, the prach res config index is set to 0.
  static constexpr unsigned prach_res_config_index = 0;
  // NOTE: Only supporting PHY context.
  static constexpr fapi::prach_config_scope_type context = fapi::prach_config_scope_type::phy_context;
#ifdef SRSRAN_USE_ZIG_FAPI
  builder.set_maintenance_v3_basic_parameters(handle,
                                              context,
                                              prach_res_config_index,
                                              nof_fd_ra,
                                              start_preamble_index,
                                              nof_preamble_indices);
#else
  builder.set_maintenance_v3_basic_parameters(handle,
                                              context,
                                              prach_res_config_index,
                                              mac_pdu.nof_fd_ra,
                                              mac_pdu.start_preamble_index,
                                              mac_pdu.nof_preamble_indexes);
#endif
}

inline void convert_prach_mac_to_fapi(fapi::ul_prach_pdu& fapi_pdu, const prach_occasion_info& mac_pdu)
{
  fapi::ul_prach_pdu_builder builder(fapi_pdu);

  convert_prach_mac_to_fapi(builder, mac_pdu);
}

/// \brief Helper function that converts from a PRACH MAC PDU to a PRACH FAPI PDU.
///
/// \param[out] builder PRACH FAPI builder that helps to fill the PDU.
/// \param[in] mac_pdu MAC PDU that contains the PRACH parameters.
void convert_prach_mac_to_fapi(fapi::ul_prach_pdu_builder& builder, const prach_occasion_info& mac_pdu);

} // namespace fapi_adaptor
} // namespace srsran
