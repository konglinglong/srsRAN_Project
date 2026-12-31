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

#include "pucch_guardbands.h"
#include "pucch_default_resource.h"
#include "srsran/ran/pucch/pucch_constants.h"
#include "srsran/ran/resource_allocation/rb_interval.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#include "srsran/support/srsran_assert.h"
#include <array>
#endif

using namespace srsran;

crb_bitmap srsran::compute_pucch_crbs(const cell_configuration& cell_cfg)
{
  // Get the parameter N_bwp_size, which is the Initial UL BWP size in PRBs, as per TS 38.213, Section 9.2.1.
  const unsigned size_ul_bwp = cell_cfg.ul_cfg_common.init_ul_bwp.generic_params.crbs.length();

#ifdef SRSRAN_USE_ZIG_MAC
  crb_bitmap pucch_crbs(size_ul_bwp);
  const pucch_default_resource common_default_res = get_pucch_default_resource(
      cell_cfg.ul_cfg_common.init_ul_bwp.pucch_cfg_common->pucch_resource_common, size_ul_bwp);
  std::array<srsran_mac_zig_pucch_guardband_ded_res, pucch_constants::MAX_NOF_CELL_PUCCH_RESOURCES> ded_res{};
  uint32_t                                                                        ded_len = 0;
  for (const auto& res : cell_cfg.ded_pucch_resources) {
    srsran_assert(ded_len < ded_res.size(), "Too many dedicated PUCCH resources.");
    unsigned nof_rbs = 1;
    if (const auto* params = std::get_if<pucch_format_2_3_cfg>(&res.format_params)) {
      nof_rbs = params->nof_prbs;
    }
    ded_res[ded_len].starting_prb     = res.starting_prb;
    ded_res[ded_len].nof_rbs          = nof_rbs;
    ded_res[ded_len].has_second_hop   = res.second_hop_prb.has_value() ? 1U : 0U;
    ded_res[ded_len].second_hop_prb   = res.second_hop_prb.has_value() ? res.second_hop_prb.value() : 0U;
    ++ded_len;
  }
  std::array<uint8_t, MAX_NOF_PRBS> bits{};
  const int rc = srsran_mac_zig_compute_pucch_crbs(size_ul_bwp,
                                                    common_default_res.rb_bwp_offset,
                                                    common_default_res.cs_indexes.size(),
                                                    cell_cfg.ul_cfg_common.init_ul_bwp.generic_params.crbs.start(),
                                                    ded_res.data(),
                                                    ded_len,
                                                    bits.data(),
                                                    bits.size());
  srsran_assert(rc == 0, "Invalid PUCCH guardband configuration (error code {}).", rc);
  for (unsigned i = 0; i != size_ul_bwp; ++i) {
    if (bits[i] != 0) {
      pucch_crbs.set(i);
    }
  }
  return pucch_crbs;
#else
  crb_bitmap pucch_crbs(size_ul_bwp);

  // Get PUCCH common resource config from Table 9.2.1-1, TS 38.213.
  pucch_default_resource common_default_res = get_pucch_default_resource(
      cell_cfg.ul_cfg_common.init_ul_bwp.pucch_cfg_common->pucch_resource_common, size_ul_bwp);

  // Fill the CRB bitmap with the PRBs used by the common PUCCH resources.
  for (unsigned r_pucch = 0; r_pucch != pucch_constants::MAX_NOF_CELL_COMMON_PUCCH_RESOURCES; ++r_pucch) {
    auto prbs = get_pucch_default_prb_index(
        r_pucch, common_default_res.rb_bwp_offset, common_default_res.cs_indexes.size(), size_ul_bwp);

    pucch_crbs.fill(prbs.first, prbs.first + pucch_constants::FORMAT0_1_4_MAX_NPRB);
    pucch_crbs.fill(prbs.second, prbs.second + pucch_constants::FORMAT0_1_4_MAX_NPRB);
  }

  // Fill the CRB bitmap with the PRBs used by the dedicated PUCCH resources.
  for (const auto& res : cell_cfg.ded_pucch_resources) {
    unsigned nof_rbs = 1;
    if (const auto* params = std::get_if<pucch_format_2_3_cfg>(&res.format_params)) {
      nof_rbs = params->nof_prbs;
    }

    const prb_interval prbs1 = prb_interval::start_and_len(res.starting_prb, nof_rbs);
    const crb_interval crbs1 = prb_to_crb(cell_cfg.ul_cfg_common.init_ul_bwp.generic_params.crbs, prbs1);
    pucch_crbs.fill(crbs1.start(), crbs1.stop());

    if (res.second_hop_prb.has_value()) {
      const prb_interval prbs2 = prb_interval::start_and_len(res.second_hop_prb.value(), nof_rbs);
      const crb_interval crbs2 = prb_to_crb(cell_cfg.ul_cfg_common.init_ul_bwp.generic_params.crbs, prbs2);
      pucch_crbs.fill(crbs2.start(), crbs2.stop());
    }
  }

  return pucch_crbs;
#endif
}
