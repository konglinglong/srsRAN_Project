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

#include "../support/rb_helper.h"
#include "srsran/adt/bounded_bitset.h"
#include "srsran/adt/interval.h"
#include "srsran/scheduler/result/vrb_alloc.h"
#include "srsran/scheduler/result/resource_block_group.h"
#include <algorithm>
#include <cmath>
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif

namespace srsran {

struct bwp_rb_bitmap {
public:
  bwp_rb_bitmap() = default;
  bwp_rb_bitmap(uint32_t bwp_nof_prbs, uint32_t bwp_prb_start_, bool config1_or_2) :
    prbs_(bwp_nof_prbs),
    rbgs_(get_nof_rbgs(crb_interval(bwp_prb_start_, bwp_prb_start_ + bwp_nof_prbs), config1_or_2)),
    P_(get_nominal_rbg_size(bwp_nof_prbs, config1_or_2)),
    Pnofbits(std::log2(to_nominal_rbg_size_value(P_))),
    first_rbg_size(get_rbg_size(crb_interval(bwp_prb_start_, bwp_prb_start_ + bwp_nof_prbs), P_, 0))
  {
  }

  void reset()
  {
    prbs_.reset();
    rbgs_.reset();
  }

  template <typename T>
  void operator|=(const T& grant)
  {
    add(grant);
  }

  void add(const prb_interval& prbs)
  {
    prbs_.fill(prbs.start(), prbs.stop());
    add_prbs_to_rbgs(prbs);
  }
  void add(const prb_bitmap& grant)
  {
    prbs_ |= grant;
    add_prbs_to_rbgs(grant);
  }
  void add(const rbg_bitmap& grant)
  {
    rbgs_ |= grant;
    add_rbgs_to_prbs(grant);
  }
  void add(const vrb_alloc& grant)
  {
    if (grant.is_type0()) {
      add(grant.type0());
    } else {
      add(grant.type1());
    }
  }
  bool collides(const vrb_alloc& grant) const
  {
    if (grant.is_type0()) {
      return (rbgs() & grant.type0()).any();
    }
    return prbs().any(grant.type1().start(), grant.type1().stop());
  }
  bool test(uint32_t prb_idx) { return prbs().test(prb_idx); }
  void set(uint32_t prb_idx)
  {
    prbs_.set(prb_idx);
    rbgs_.set(prb_to_rbg_idx(prb_idx));
  }

  const prb_bitmap& prbs() const { return prbs_; }
  const rbg_bitmap& rbgs() const { return rbgs_; }
  uint32_t          P() const { return to_nominal_rbg_size_value(P_); }
  uint32_t          nof_prbs() const { return prbs_.size(); }
  uint32_t          nof_rbgs() const { return rbgs_.size(); }

  uint32_t prb_to_rbg_idx(uint32_t prb_idx) const
  {
#ifdef SRSRAN_USE_ZIG_MAC
    return srsran_mac_zig_prb_to_rbg_idx(prb_idx, to_nominal_rbg_size_value(P_), first_rbg_size);
#else
    return ((prb_idx + to_nominal_rbg_size_value(P_) - first_rbg_size) >> Pnofbits);
#endif
  }

  bwp_rb_bitmap& operator|=(const bwp_rb_bitmap& other)
  {
    prbs_ |= other.prbs_;
    rbgs_ |= other.rbgs_;
    return *this;
  }
  bwp_rb_bitmap& operator|=(const rbg_bitmap& other)
  {
    add(other);
    return *this;
  }
  bwp_rb_bitmap& operator|=(const prb_bitmap& other)
  {
    add(other);
    return *this;
  }

private:
  prb_bitmap       prbs_;
  rbg_bitmap       rbgs_;
  nominal_rbg_size P_;
  uint32_t         Pnofbits       = 0;
  uint32_t         first_rbg_size = 0;

  void add_prbs_to_rbgs(const prb_bitmap& grant)
  {
    int idx = 0;
    do {
      idx = grant.find_lowest(idx, grant.size(), true);
      if (idx < 0) {
        return;
      }
      uint32_t rbg_idx = prb_to_rbg_idx(idx);
      rbgs_.set(rbg_idx, true);
      idx++;
    } while (idx != (int)prbs_.size());
  }
  void add_prbs_to_rbgs(const prb_interval& grant)
  {
    uint32_t rbg_start = prb_to_rbg_idx(grant.start());
    uint32_t rbg_stop  = std::min(prb_to_rbg_idx(grant.stop() - 1) + 1u, (uint32_t)rbgs_.size());
    rbgs_.fill(rbg_start, rbg_stop);
  }
  void add_rbgs_to_prbs(const rbg_bitmap& grant)
  {
    int idx = 0;
    do {
      idx = grant.find_lowest(idx, grant.size(), true);
      if (idx < 0) {
        return;
      }
      uint32_t prb_idx = (idx - 1) * to_nominal_rbg_size_value(P_) + first_rbg_size;
      uint32_t prb_end =
          std::min(prb_idx + ((idx == 0) ? first_rbg_size : to_nominal_rbg_size_value(P_)), (uint32_t)prbs_.size());
      prbs_.fill(prb_idx, prb_end);
      idx++;
    } while (idx != (int)prbs_.size());
  }
};

template <typename Other>
bwp_rb_bitmap operator|(const bwp_rb_bitmap& lhs, const Other& rhs)
{
  return bwp_rb_bitmap(lhs) |= rhs;
}

} // namespace srsran
