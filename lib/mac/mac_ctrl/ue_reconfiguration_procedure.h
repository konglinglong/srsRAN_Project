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

#include "../mac_config_interfaces.h"
#include "srsran/srslog/srslog.h"
#include "srsran/support/async/async_task.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif
#include "mac_config.h"
#include "mac_scheduler_configurator.h"
#include "proc_logger.h"

namespace srsran {

struct mac_control_config;
class mac_scheduler_configurator;

class mac_ue_reconfiguration_procedure
{
public:
  explicit mac_ue_reconfiguration_procedure(const mac_ue_reconfiguration_request& req_,
                                            mac_control_config&                   cfg_,
                                            mac_ul_configurator&                  mac_ul_,
                                            mac_dl_configurator&                  mac_dl_,
                                            mac_scheduler_configurator&           sched_cfg_) :
    req(req_), cfg(cfg_), logger(cfg.logger), ul_unit(mac_ul_), dl_unit(mac_dl_), sched_cfg(sched_cfg_)
  {
  }

  void operator()(coro_context<async_task<mac_ue_reconfiguration_response>>& ctx)
  {
    CORO_BEGIN(ctx);
    logger.debug("{}: started...", mac_log_prefix(req.ue_index, req.crnti, name()));

#ifdef SRSRAN_USE_ZIG_MAC
    if (srsran_mac_zig_ue_reconfig_bearers_present(static_cast<uint32_t>(req.bearers_to_addmod.size())) != 0) {
#else
    if (not req.bearers_to_addmod.empty()) {
#endif
      CORO_AWAIT_VALUE(add_ue_result, ul_unit.addmod_bearers(req.ue_index, req.bearers_to_addmod));
      if (not add_ue_result) {
        CORO_EARLY_RETURN(handle_result(false));
      }

      CORO_AWAIT_VALUE(add_ue_result, dl_unit.addmod_bearers(req.ue_index, req.pcell_index, req.bearers_to_addmod));
      if (not add_ue_result) {
        CORO_EARLY_RETURN(handle_result(false));
      }
    }

    logger.debug("{}: started...", mac_log_prefix(req.ue_index, req.crnti, "Sched UE Config"));
    CORO_AWAIT_VALUE(sched_conf_res, sched_cfg.handle_ue_reconfiguration_request(req));
    logger.info("{}: successfully finished", mac_log_prefix(req.ue_index, req.crnti, "Sched UE Config"));
    if (not sched_conf_res) {
      CORO_EARLY_RETURN(handle_result(false));
    }

#ifdef SRSRAN_USE_ZIG_MAC
    if (srsran_mac_zig_ue_reconfig_bearers_present(static_cast<uint32_t>(req.bearers_to_rem.size())) != 0) {
#else
    if (not req.bearers_to_rem.empty()) {
#endif
      CORO_AWAIT_VALUE(add_ue_result, ul_unit.remove_bearers(req.ue_index, req.bearers_to_rem));
      if (not add_ue_result) {
        CORO_EARLY_RETURN(handle_result(false));
      }

      CORO_AWAIT_VALUE(add_ue_result, dl_unit.remove_bearers(req.ue_index, req.pcell_index, req.bearers_to_rem));
      if (not add_ue_result) {
        CORO_EARLY_RETURN(handle_result(false));
      }
    }

    CORO_RETURN(handle_result(true));
  }

  static const char* name() { return "MAC UE Reconfiguration"; }

private:
  mac_ue_reconfiguration_response handle_result(bool result)
  {
    if (result) {
      logger.info("{}: finished successfully", mac_log_prefix(req.ue_index, req.crnti, name()));
    } else {
      logger.warning("{}: failed", mac_log_prefix(req.ue_index, req.crnti, name()));
    }

    mac_ue_reconfiguration_response resp{};
    resp.ue_index = req.ue_index;
    resp.result   = result;
    return resp;
  }

  mac_ue_reconfiguration_request req;
  mac_control_config&            cfg;
  srslog::basic_logger&          logger;
  mac_ul_configurator&           ul_unit;
  mac_dl_configurator&           dl_unit;
  mac_scheduler_configurator&    sched_cfg;

  bool add_ue_result  = false;
  bool sched_conf_res = true;
};

} // namespace srsran
