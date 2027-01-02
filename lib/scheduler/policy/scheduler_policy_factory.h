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

#include "scheduler_policy.h"
#include "scheduler_time_qos.h"
#include "scheduler_time_rr.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif
#include <memory>

namespace srsran {

struct scheduler_ue_expert_config;

/// Creatre intra-cell, intra-slice scheduler policy.
inline std::unique_ptr<scheduler_policy> create_scheduler_strategy(const scheduler_ue_expert_config& expert_cfg_,
                                                                   du_cell_index_t                   cell_index)
{
#ifdef SRSRAN_USE_ZIG_MAC
  switch (srsran_mac_zig_p4_policy_select(
      std::holds_alternative<time_rr_scheduler_config>(expert_cfg_.policy_cfg) ? 1 : 0,
      std::holds_alternative<time_qos_scheduler_config>(expert_cfg_.policy_cfg) ? 1 : 0)) {
    case 0:
      return std::make_unique<scheduler_time_rr>(expert_cfg_);
    case 1:
      return std::make_unique<scheduler_time_qos>(expert_cfg_, cell_index);
    default:
      return nullptr;
  }
#else
  if (std::holds_alternative<time_rr_scheduler_config>(expert_cfg_.policy_cfg)) {
    return std::make_unique<scheduler_time_rr>(expert_cfg_);
  }
  if (std::holds_alternative<time_qos_scheduler_config>(expert_cfg_.policy_cfg)) {
    return std::make_unique<scheduler_time_qos>(expert_cfg_, cell_index);
  }
  return nullptr;
#endif
}

} // namespace srsran
