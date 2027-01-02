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

#include "srsran/scheduler/config/serving_cell_config.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif

namespace srsran {
namespace csi_helper {

/// \brief Helpers that checks if the slot is a candidate for CSI reporting for a given user.
inline bool is_csi_reporting_slot(const csi_meas_config& csi_meas, slot_point sl_tx)
{
#ifdef SRSRAN_USE_ZIG_MAC
  const unsigned csi_report_cfg_idx = 0;
  const auto&    csi_report_cfg     = csi_meas.csi_report_cfg_list[csi_report_cfg_idx];
  const auto&    csi_report_cfg_type =
      std::get<csi_report_config::periodic_or_semi_persistent_report_on_pucch>(csi_report_cfg.report_cfg_type);
  const unsigned csi_offset = csi_report_cfg_type.report_slot_offset;
  const unsigned csi_period = csi_report_periodicity_to_uint(csi_report_cfg_type.report_slot_period);
  return srsran_mac_zig_is_csi_reporting_slot(sl_tx.to_uint(),
                                              csi_offset,
                                              csi_period,
                                              sl_tx.nof_slots_per_hyper_system_frame()) != 0;
#else
  const unsigned csi_report_cfg_idx = 0;
  const auto&    csi_report_cfg     = csi_meas.csi_report_cfg_list[csi_report_cfg_idx];
  const auto&    csi_report_cfg_type =
      std::get<csi_report_config::periodic_or_semi_persistent_report_on_pucch>(csi_report_cfg.report_cfg_type);
  unsigned csi_offset = csi_report_cfg_type.report_slot_offset;
  unsigned csi_period = csi_report_periodicity_to_uint(csi_report_cfg_type.report_slot_period);
  return (sl_tx - csi_offset).to_uint() % csi_period == 0;
#endif
}

} // namespace csi_helper
} // namespace srsran
