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
namespace sr_helper {

/// \brief Helpers that checks if the slot is a candidate for SR reporting for a given user.
inline bool is_sr_opportunity_slot(const pucch_config& pucch_cfg, slot_point sl_tx)
{
  const auto& sr_resource_cfg_list = pucch_cfg.sr_res_list;
  for (const auto& sr_res : sr_resource_cfg_list) {
#ifdef SRSRAN_USE_ZIG_MAC
    if (srsran_mac_zig_sr_diff_mod_zero((sl_tx - sr_res.offset).to_uint(),
                                        sr_periodicity_to_slot(sr_res.period)) != 0) {
      return true;
    }
#else
    if ((sl_tx - sr_res.offset).to_uint() % sr_periodicity_to_slot(sr_res.period) == 0) {
      return true;
    }
#endif
  }
  return false;
}

} // namespace sr_helper
} // namespace srsran
