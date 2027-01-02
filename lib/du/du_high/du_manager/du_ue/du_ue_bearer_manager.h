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

#include "du_bearer.h"
#include "srsran/support/srsran_assert.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif
#include <algorithm>

namespace srsran {
namespace srs_du {

/// \brief Bearer container for a UE object in the DU manager.
class du_ue_bearer_manager
{
public:
  /// Add new SRB with specified SRB-Id and configuration.
  du_ue_srb& add_srb(srb_id_t srb_id)
  {
    srsran_assert(not srbs().contains(srb_id), "SRB-Id={} already exists", srb_id);
    srbs_.emplace(srb_id);
    srbs_[srb_id].srb_id = srb_id;
    return srbs_[srb_id];
  }

  /// Add new bearer to list of bearers.
  void add_drb(std::unique_ptr<du_ue_drb> drb)
  {
    srsran_assert(drbs().count(drb->drb_id) == 0, "DRB-Id={} already exists", drb->drb_id);
    drbs_.emplace(drb->drb_id, std::move(drb));
  }

  std::unique_ptr<du_ue_drb> remove_drb(drb_id_t drb_id)
  {
    srsran_assert(drbs().count(drb_id) > 0, "DRB-Id={} does not exist", drb_id);
    std::unique_ptr<du_ue_drb> drb = std::move(drbs_.at(drb_id));
    drbs_.erase(drb_id);
    return drb;
  }

  const slotted_id_table<srb_id_t, du_ue_srb, MAX_NOF_SRBS>& srbs() const { return srbs_; }
  slotted_id_table<srb_id_t, du_ue_srb, MAX_NOF_SRBS>&       srbs() { return srbs_; }
  const std::map<drb_id_t, std::unique_ptr<du_ue_drb>>&      drbs() const { return drbs_; }

  std::optional<lcid_t> allocate_lcid() const
  {
#ifdef SRSRAN_USE_ZIG_MAC
    uint16_t used_lcids[MAX_NOF_DRBS];
    unsigned count = 0;
    for (const auto& drb : drbs()) {
      used_lcids[count++] = static_cast<uint16_t>(drb.second->lcid);
    }
    const uint32_t lcid = srsran_mac_zig_find_free_drb_lcid(used_lcids, count);
    if (lcid == 0xffffffffU) {
      return {};
    }
    return uint_to_lcid(static_cast<unsigned>(lcid));
#else
    static_vector<lcid_t, MAX_NOF_DRBS> used_lcids;
    for (const auto& drb : drbs()) {
      used_lcids.push_back(drb.second->lcid);
    }
    std::sort(used_lcids.begin(), used_lcids.end());
    if (used_lcids.empty() or used_lcids[0] > LCID_MIN_DRB) {
      return LCID_MIN_DRB;
    }
    auto it = std::adjacent_find(used_lcids.begin(), used_lcids.end(), [](lcid_t l, lcid_t r) { return l + 1 < r; });
    if (it == used_lcids.end()) {
      // no gaps found. Use the last value + 1.
      --it;
    }
    // beginning of the gap + 1.
    lcid_t lcid = uint_to_lcid(static_cast<unsigned>(*it) + 1U);
    if (lcid > LCID_MAX_DRB) {
      return {};
    }
    return lcid;
#endif
  }

private:
  slotted_id_table<srb_id_t, du_ue_srb, MAX_NOF_SRBS> srbs_;
  std::map<drb_id_t, std::unique_ptr<du_ue_drb>>      drbs_;
};

} // namespace srs_du
} // namespace srsran
