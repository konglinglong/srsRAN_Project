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
#include "srsran/scheduler/config/scheduler_expert_config.h"
#include "../slicing/slice_ue_repository.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif

namespace srsran {

class scheduler_time_rr : public scheduler_policy
{
public:
  scheduler_time_rr(const scheduler_ue_expert_config& expert_cfg_) : expert_cfg(expert_cfg_) {}

  void add_ue(du_ue_index_t ue_index) override {}

  void rem_ue(du_ue_index_t ue_index) override {}

  void compute_ue_dl_priorities(slot_point               pdcch_slot,
                                slot_point               pdsch_slot,
                                span<ue_newtx_candidate> ue_candidates) override
  {
    // We perform round-robin by assigning priorities based on the difference between the current slot and the last slot
    // the UE has been allocated.
    for (ue_newtx_candidate& candidate : ue_candidates) {
#ifdef SRSRAN_USE_ZIG_MAC
      candidate.priority = srsran_mac_zig_p4_rr_priority(dl_alloc_count, ue_last_dl_alloc_count[candidate.ue->ue_index()]);
#else
      candidate.priority = dl_alloc_count - ue_last_dl_alloc_count[candidate.ue->ue_index()];
#endif
    }
  }

  void compute_ue_ul_priorities(slot_point               pdcch_slot,
                                slot_point               pusch_slot,
                                span<ue_newtx_candidate> ue_candidates) override
  {
    // \ref compute_ue_dl_priorities
    for (ue_newtx_candidate& candidate : ue_candidates) {
#ifdef SRSRAN_USE_ZIG_MAC
      candidate.priority = srsran_mac_zig_p4_rr_priority(ul_alloc_count, ue_last_ul_alloc_count[candidate.ue->ue_index()]);
#else
      candidate.priority = ul_alloc_count - ue_last_ul_alloc_count[candidate.ue->ue_index()];
#endif
    }
  }

  void save_dl_newtx_grants(span<const dl_msg_alloc> dl_grants) override
  {
    if (dl_grants.empty()) {
      return;
    }

    // Mark the count for the allocated UEs.
    for (const auto& grant : dl_grants) {
      ue_last_dl_alloc_count[grant.context.ue_index] = dl_alloc_count;
    }
    ++dl_alloc_count;
  }

  void save_ul_newtx_grants(span<const ul_sched_info> ul_grants) override
  {
    if (ul_grants.empty()) {
      return;
    }

    // Mark the count for the allocated UEs.
    for (const auto& grant : ul_grants) {
      ue_last_ul_alloc_count[grant.context.ue_index] = ul_alloc_count;
    }
    ++ul_alloc_count;
  }

private:
  const scheduler_ue_expert_config expert_cfg;

  // Tables to keep track of UE priorities.
  std::array<unsigned, MAX_NOF_DU_UES> ue_last_dl_alloc_count{};
  std::array<unsigned, MAX_NOF_DU_UES> ue_last_ul_alloc_count{};

  unsigned dl_alloc_count{0};
  unsigned ul_alloc_count{0};
};

} // namespace srsran
