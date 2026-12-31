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

#include "csi_rs_helpers.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#include "srsran/support/srsran_assert.h"
#include <array>
#endif

bool srsran::csi_helper::is_csi_rs_slot(const cell_configuration& cell_cfg, slot_point sl_tx)
{
#ifdef SRSRAN_USE_ZIG_MAC
  std::array<uint32_t, 192> zp_offsets{};
  std::array<uint32_t, 192> zp_periods{};
  std::array<uint32_t, 192> nzp_offsets{};
  std::array<uint32_t, 192> nzp_periods{};
  uint32_t                  nof_zp      = 0;
  uint32_t                  nof_nzp     = 0;
  const bool                has_zp      = not cell_cfg.zp_csi_rs_list.empty();
  const bool                has_nzp     = not cell_cfg.nzp_csi_rs_list.empty();
  for (const auto& zp_csi : cell_cfg.zp_csi_rs_list) {
    if (not zp_csi.offset.has_value() or not zp_csi.period.has_value()) {
      continue;
    }
    srsran_assert(nof_zp < zp_offsets.size(), "Too many ZP CSI-RS resources for helper.");
    zp_offsets[nof_zp] = *zp_csi.offset;
    zp_periods[nof_zp] = csi_resource_periodicity_to_uint(*zp_csi.period);
    ++nof_zp;
  }
  for (const auto& nzp_csi : cell_cfg.nzp_csi_rs_list) {
    if (not nzp_csi.csi_res_offset.has_value() or not nzp_csi.csi_res_period.has_value()) {
      continue;
    }
    srsran_assert(nof_nzp < nzp_offsets.size(), "Too many NZP CSI-RS resources for helper.");
    nzp_offsets[nof_nzp] = *nzp_csi.csi_res_offset;
    nzp_periods[nof_nzp] = csi_resource_periodicity_to_uint(*nzp_csi.csi_res_period);
    ++nof_nzp;
  }
  return srsran_mac_zig_is_csi_rs_slot(cell_cfg.is_dl_enabled(sl_tx) ? 1U : 0U,
                                        has_zp ? 1U : 0U,
                                        has_nzp ? 1U : 0U,
                                        sl_tx.to_uint(),
                                        sl_tx.nof_slots_per_hyper_system_frame(),
                                        zp_offsets.data(),
                                        zp_periods.data(),
                                        nof_zp,
                                        nzp_offsets.data(),
                                        nzp_periods.data(),
                                        nof_nzp) != 0;
#else
  if (not cell_cfg.is_dl_enabled(sl_tx)) {
    return false;
  }

  if (not cell_cfg.zp_csi_rs_list.empty() and cell_cfg.nzp_csi_rs_list.empty()) {
    return false;
  }

  for (const auto& zp_csi : cell_cfg.zp_csi_rs_list) {
    if (zp_csi.offset.has_value() and zp_csi.period.has_value() and
        (sl_tx - *zp_csi.offset).to_uint() % (unsigned)*zp_csi.period == 0) {
      return true;
    }
  }

  for (const auto& nzp_csi : cell_cfg.nzp_csi_rs_list) {
    if (nzp_csi.csi_res_offset.has_value() and nzp_csi.csi_res_period.has_value() and
        (sl_tx - *nzp_csi.csi_res_offset).to_uint() % (unsigned)*nzp_csi.csi_res_period == 0) {
      return true;
    }
  }

  return false;
#endif
}
