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

#include "srsran/e2/e2ap_configuration.h"
#include "srsran/e2/e2ap_configuration_helpers.h"
#include "apps/services/worker_manager/worker_manager_config.h"
#include "o_du_high_e2_config.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srsran {

struct o_du_high_e2_config;
struct worker_manager_config;

/// Converts and returns the given gnb application configuration to a E2 configuration.
inline e2ap_configuration generate_e2_config(const o_du_high_e2_config& config,
                                             gnb_id_t                   gnb_id,
                                             const std::string&         plmn,
                                             std::optional<gnb_du_id_t> gnb_du_id)
{
  e2ap_configuration out_cfg = config_helpers::make_default_e2ap_config();
  out_cfg.gnb_id             = gnb_id;
  out_cfg.plmn               = plmn;
  out_cfg.gnb_du_id          = gnb_du_id;
#ifdef SRSRAN_USE_ZIG_APPS
  srsran_apps_zig_e2_config_flags_result flags{};
  (void)srsran_apps_zig_e2_config_flags(config.base_cfg.e2sm_kpm_enabled ? 1U : 0U,
                                        config.base_cfg.e2sm_rc_enabled ? 1U : 0U,
                                        config.base_cfg.e2sm_ccc_enabled ? 1U : 0U,
                                        0U,
                                        config.pcaps.enabled ? 1U : 0U,
                                        &flags);
  out_cfg.e2sm_kpm_enabled = flags.kpm_enabled != 0;
  out_cfg.e2sm_rc_enabled  = flags.rc_enabled != 0;
  out_cfg.e2sm_ccc_enabled = flags.ccc_enabled != 0;
#else
  out_cfg.e2sm_kpm_enabled = config.base_cfg.e2sm_kpm_enabled;
  out_cfg.e2sm_rc_enabled  = config.base_cfg.e2sm_rc_enabled;
  out_cfg.e2sm_ccc_enabled = config.base_cfg.e2sm_ccc_enabled;
#endif
  return out_cfg;
}

/// Fills the O-RAN DU high E2 worker manager parameters of the given worker manager configuration.
inline void fill_o_du_high_e2_worker_manager_config(worker_manager_config& config, const o_du_high_e2_config& unit_cfg)
{
  auto& pcap_cfg = config.pcap_cfg;
#ifdef SRSRAN_USE_ZIG_APPS
  srsran_apps_zig_e2_config_flags_result flags{};
  (void)srsran_apps_zig_e2_config_flags(0U, 0U, 0U, 0U, unit_cfg.pcaps.enabled ? 1U : 0U, &flags);
  if (flags.pcap_e2ap_enabled != 0) {
    pcap_cfg.is_e2ap_enabled = true;
  }
#else
  if (unit_cfg.pcaps.enabled) {
    pcap_cfg.is_e2ap_enabled = true;
  }
#endif
}

} // namespace srsran
