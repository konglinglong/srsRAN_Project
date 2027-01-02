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

#include "../config/cell_configuration.h"
#include "../ue_context/ue_repository.h"
#include "ran_slice_id.h"
#include "slice_ue_repository.h"
#include "srsran/scheduler/config/slice_rrm_policy_config.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif
#include <algorithm>

namespace srsran {

inline unsigned get_ran_slice_min_k2(span<const pusch_time_domain_resource_allocation> pusch_td_res)
{
  return std::min_element(pusch_td_res.begin(),
                          pusch_td_res.end(),
                          [](const pusch_time_domain_resource_allocation& lhs,
                             const pusch_time_domain_resource_allocation& rhs) { return lhs.k2 < rhs.k2; })
      ->k2;
}

/// This class stores all the internal information relative to a RAN slice instantiation.
class ran_slice_instance
{
  // Const for the max difference in number of slots between the current slot and the last allocation slot.
  // This limit ensures lack of ambiguity in the slot point comparison
  static constexpr unsigned MAX_SLOTS_SINCE_LAST_PXSCH = 256;

public:
  ran_slice_instance(ran_slice_id_t                 id_,
                     const cell_configuration&      cell_cfg_,
                     const slice_rrm_policy_config& cfg_,
                     ue_repository&                 ues_) :
    id(id_),
    cell_cfg(&cell_cfg_),
    cfg(cfg_),
    min_k2(get_ran_slice_min_k2(cell_cfg->ul_cfg_common.init_ul_bwp.pusch_cfg_common->pusch_td_alloc_list)),
    pusch_rb_count_per_slot(get_allocator_ring_size_gt_min(SCHEDULER_MAX_K2 + cell_cfg->ntn_cs_koffset)),
    slice_ues(id, cell_cfg->cell_index, ues_)
  {
    std::fill(pusch_rb_count_per_slot.begin(), pusch_rb_count_per_slot.end(), 0);
  }

  void slot_indication(slot_point slot_tx)
  {
    static constexpr float exp_avg_coeff = 0.1;

    // Recompute rate of DL allocation for slice and clear PDSCH RB count in previous slot.
#ifdef SRSRAN_USE_ZIG_MAC
    avg_pdsch_rbs_per_slot =
        srsran_mac_zig_p4_ema_update(avg_pdsch_rbs_per_slot, static_cast<float>(pdsch_rb_count), exp_avg_coeff);
#else
    avg_pdsch_rbs_per_slot += exp_avg_coeff * (pdsch_rb_count - avg_pdsch_rbs_per_slot);
#endif
    pdsch_rb_count = 0;

    // Recompute rate of UL allocation for slice and clear PUSCH RB count in previous slot.
    auto& pusch_slot_to_clear =
        pusch_rb_count_per_slot[(slot_tx + min_k2 - 1).to_uint() % pusch_rb_count_per_slot.size()];
#ifdef SRSRAN_USE_ZIG_MAC
    avg_pusch_rbs_per_slot =
        srsran_mac_zig_p4_ema_update(avg_pusch_rbs_per_slot, static_cast<float>(pusch_slot_to_clear), exp_avg_coeff);
#else
    avg_pusch_rbs_per_slot += exp_avg_coeff * (pusch_slot_to_clear - avg_pusch_rbs_per_slot);
#endif
    pusch_slot_to_clear = 0;

    // Reset last alloc slot if the difference becomes too large, to avoid ambiguity.
    if (last_pdsch_alloc_slot.valid() and
        slot_tx > last_pdsch_alloc_slot + MAX_SLOTS_SINCE_LAST_PXSCH + cell_cfg->ntn_cs_koffset) {
      last_pdsch_alloc_slot.clear();
    }
    if (last_pusch_alloc_slot.valid() and
        slot_tx > last_pusch_alloc_slot + MAX_SLOTS_SINCE_LAST_PXSCH + cell_cfg->ntn_cs_koffset) {
      last_pusch_alloc_slot.clear();
    }
  }

  bool active() const { return not slice_ues.empty(); }

  /// Save PDSCH grant.
  /// \param[in] crbs Number of RBs allocated.
  /// \param[in] pdsch_slot Slot where the PDSCH is scheduled.
  void store_pdsch_grant(unsigned crbs, slot_point pdsch_slot)
  {
    pdsch_rb_count += crbs;
    last_pdsch_alloc_slot = pdsch_slot;
  }

  /// Save PUSCH grant.
  void store_pusch_grant(unsigned crbs, slot_point pusch_slot)
  {
    auto& pusch_count = pusch_rb_count_per_slot[pusch_slot.count() % pusch_rb_count_per_slot.size()];
    pusch_count += crbs;
    last_pusch_alloc_slot = pusch_slot;
  }

  /// Returns UEs belonging to this slice.
  const slice_ue_repository& get_ues() const { return slice_ues; }
  slice_ue_repository&       get_ues() { return slice_ues; }

  unsigned nof_pusch_rbs_allocated(slot_point pusch_slot) const
  {
    return pusch_rb_count_per_slot[pusch_slot.count() % pusch_rb_count_per_slot.size()];
  }

  /// Number of slots elapsed between the provided PDSCH slot and the last time this slice was scheduled.
  unsigned nof_slots_since_last_pdsch(slot_point pdsch_slot) const
  {
    return last_pdsch_alloc_slot.valid()
               ? (pdsch_slot >= last_pdsch_alloc_slot ? pdsch_slot - last_pdsch_alloc_slot : 0)
               : MAX_SLOTS_SINCE_LAST_PXSCH;
  }
  unsigned nof_slots_since_last_pusch(slot_point pusch_slot) const
  {
    return last_pusch_alloc_slot.valid()
               ? (pusch_slot >= last_pusch_alloc_slot ? pusch_slot - last_pusch_alloc_slot : 0)
               : MAX_SLOTS_SINCE_LAST_PXSCH;
  }

  float average_pdsch_rbs_per_slot() const { return avg_pdsch_rbs_per_slot; }
  float average_pusch_rbs_per_slot() const { return avg_pusch_rbs_per_slot; }

  ran_slice_id_t            id;
  const cell_configuration* cell_cfg;
  slice_rrm_policy_config   cfg;
  const unsigned            min_k2;

  /// Counter of how many RBs have been scheduled for PDSCH in the current slot for this slice.
  unsigned pdsch_rb_count = 0;
  /// Ring of counters of how many RBs have been scheduled for PUSCH in a particular slot for this slice.
  std::vector<unsigned> pusch_rb_count_per_slot;

  /// Nof. of previous slots in which RB count needs to be cleared in \c pusch_rb_count_per_slot upon receiving slot
  /// indication.
  /// \remark This is needed since slot_indication() is called only over DL slots.
  unsigned nof_slots_to_clear =
      cell_cfg->tdd_cfg_common.has_value() ? nof_slots_per_tdd_period(*cell_cfg->tdd_cfg_common) : 1;

private:
  // Last slot that the PDSCH was allocated.
  slot_point last_pdsch_alloc_slot;

  // Last slot that the PUSCH was allocated.
  slot_point last_pusch_alloc_slot;

  // Track average number of RBs scheduler per slice.
  float avg_pdsch_rbs_per_slot = 0;
  float avg_pusch_rbs_per_slot = 0;

  slice_ue_repository slice_ues;
};

} // namespace srsran
