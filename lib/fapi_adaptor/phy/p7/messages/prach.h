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

#include "srsran/fapi/messages/config_request_tlvs.h"
#include "srsran/fapi/messages/ul_tti_request.h"
#include "srsran/phy/support/prach_buffer_context.h"
#include <numeric>
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {

struct prach_buffer_context;

namespace fapi_adaptor {

/// \brief Helper function that converts from a UL PRACH FAPI PDU to a PRACH buffer context.
///
/// \param[out] context Context for the PRACH buffer.
/// \param[in] fapi_pdu FAPI PRACH PDU.
/// \param[in] prach_cfg PRACH configuration as per SCF-222 v4.0 Section 3.3.2.4 TLV 0x1031.
/// \param[in] carrier_cfg Carrier configuration as per SCF-222 v4.0 Section 3.3.2.4 TLV 0x102d.
/// \param[in] ports Port selection.
/// \param[in] sfn System frame number.
/// \param[in] slot Slot number.
/// \param[in] sector_id Base station sector identifier.
inline void convert_prach_fapi_to_phy(prach_buffer_context&       context,
                                      const fapi::ul_prach_pdu&   fapi_pdu,
                                      const fapi::prach_config&   prach_cfg,
                                      const fapi::carrier_config& carrier_cfg,
                                      span<const uint8_t>         ports,
                                      unsigned                    sfn,
                                      unsigned                    slot,
                                      unsigned                    sector_id)
{
  srsran_assert(fapi_pdu.maintenance_v3.prach_config_scope == fapi::prach_config_scope_type::phy_context,
                "Common context not supported.");
  srsran_assert(fapi_pdu.maintenance_v3.prach_res_config_index == 0,
                "Only PRACH resource configuration index 0 supported.");
  srsran_assert(fapi_pdu.index_fd_ra == 0, "Only one FD occasion supported.");

#ifdef SRSRAN_USE_ZIG_FAPI
  srsran_assert(fapi_pdu.index_fd_ra < prach_cfg.fd_occasions.size(), "Index FD RA out of bounds");
  const fapi::prach_fd_occasion_config& fd_occas = prach_cfg.fd_occasions[fapi_pdu.index_fd_ra];
  srsran_fapi_zig_prach_phy_context zig_ctx{
      sfn,
      slot,
      sector_id,
      static_cast<uint32_t>(fapi_pdu.prach_format),
      static_cast<uint32_t>(fapi_pdu.num_prach_ocas),
      static_cast<uint32_t>(fapi_pdu.maintenance_v3.num_fd_ra),
      fapi_pdu.prach_start_symbol,
      fapi_pdu.maintenance_v3.start_preamble_index,
      fapi_pdu.maintenance_v3.num_preamble_indices,
      static_cast<uint32_t>(prach_cfg.prach_ul_bwp_pusch_scs),
      static_cast<uint32_t>(prach_cfg.restricted_set),
      carrier_cfg.ul_grid_size[to_numerology_value(prach_cfg.prach_ul_bwp_pusch_scs)],
      static_cast<uint32_t>(fd_occas.prach_freq_offset),
      fd_occas.prach_root_sequence_index,
      fd_occas.prach_zero_corr_conf};
  srsran_fapi_zig_prach_phy_context out{};
  srsran_fapi_zig_convert_prach_fapi_to_phy(&zig_ctx, &out);
  context.slot                 = slot_point(static_cast<subcarrier_spacing>(out.pusch_scs), out.sfn, out.slot);
  context.sector               = out.sector;
  context.format               = static_cast<prach_format_type>(out.format);
  context.nof_td_occasions     = out.nof_td_occasions;
  context.nof_fd_occasions     = out.nof_fd_occasions;
  context.start_symbol         = out.start_symbol;
  context.start_preamble_index = out.start_preamble_index;
  context.nof_preamble_indices = out.nof_preamble_indices;
  context.pusch_scs            = static_cast<subcarrier_spacing>(out.pusch_scs);
  context.restricted_set       = static_cast<restricted_set_config>(out.restricted_set);
  context.nof_prb_ul_grid      = out.nof_prb_ul_grid;
  context.rb_offset            = out.rb_offset;
  context.root_sequence_index  = out.root_sequence_index;
  context.zero_correlation_zone = out.zero_correlation_zone;
  context.ports.assign(ports.begin(), ports.end());
#else
  context.slot                 = slot_point(prach_cfg.prach_ul_bwp_pusch_scs, sfn, slot);
  context.sector               = sector_id;
  context.format               = fapi_pdu.prach_format;
  context.nof_td_occasions     = fapi_pdu.num_prach_ocas;
  context.nof_fd_occasions     = fapi_pdu.maintenance_v3.num_fd_ra;
  context.start_symbol         = fapi_pdu.prach_start_symbol;
  context.start_preamble_index = fapi_pdu.maintenance_v3.start_preamble_index;
  context.nof_preamble_indices = fapi_pdu.maintenance_v3.num_preamble_indices;

  context.pusch_scs       = prach_cfg.prach_ul_bwp_pusch_scs;
  context.restricted_set  = prach_cfg.restricted_set;
  context.nof_prb_ul_grid = carrier_cfg.ul_grid_size[to_numerology_value(context.pusch_scs)];

  srsran_assert(fapi_pdu.index_fd_ra < prach_cfg.fd_occasions.size(), "Index FD RA out of bounds");
  const fapi::prach_fd_occasion_config& fd_occas = prach_cfg.fd_occasions[fapi_pdu.index_fd_ra];
  context.rb_offset                              = fd_occas.prach_freq_offset;
  context.root_sequence_index                    = fd_occas.prach_root_sequence_index;
  context.zero_correlation_zone                  = fd_occas.prach_zero_corr_conf;

  context.ports.assign(ports.begin(), ports.end());
#endif
}

} // namespace fapi_adaptor
} // namespace srsran
