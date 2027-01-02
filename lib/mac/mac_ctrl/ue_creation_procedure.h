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
#include "mac_config.h"
#include "mac_scheduler_configurator.h"
#include "srsran/adt/span.h"
#include "srsran/mac/mac.h"
#include "srsran/support/async/async_task.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif
#include "proc_logger.h"

namespace srsran {

class mac_ue_create_request_procedure
{
public:
  explicit mac_ue_create_request_procedure(const mac_ue_create_request& req_,
                                           mac_control_config&          cfg_,
                                           mac_ctrl_configurator&       mac_ctrl_,
                                           mac_ul_configurator&         mac_ul_,
                                           mac_dl_configurator&         mac_dl_,
                                           mac_scheduler_configurator&  sched_configurator_) :
    req(req_),
    cfg(cfg_),
    logger(cfg.logger),
    ctrl_unit(mac_ctrl_),
    ul_unit(mac_ul_),
    dl_unit(mac_dl_),
    sched_configurator(sched_configurator_)
  {
  }

  void operator()(coro_context<async_task<mac_ue_create_response>>& ctx)
  {
    CORO_BEGIN(ctx);
    logger.debug("{}: started...", mac_log_prefix(req.ue_index, req.crnti, name()));

    crnti_assigned = ctrl_unit.add_ue(req.ue_index, req.cell_index, req.crnti);
#ifdef SRSRAN_USE_ZIG_MAC
    if (srsran_mac_zig_ue_create_crnti_valid(to_value(crnti_assigned), to_value(rnti_t::INVALID_RNTI)) == 0) {
#else
    if (crnti_assigned == rnti_t::INVALID_RNTI) {
#endif
      CORO_AWAIT(cancel_ue_creation());
      CORO_EARLY_RETURN(handle_mac_ue_create_result(false));
    }

    req.crnti = crnti_assigned;

    CORO_AWAIT_VALUE(add_ul_ue_result, ul_unit.add_ue(req));
    if (not add_ul_ue_result) {
      CORO_AWAIT(cancel_ue_creation());
      CORO_EARLY_RETURN(handle_mac_ue_create_result(false));
    }
    logger.debug("{}: UE UL context created successfully", mac_log_prefix(req.ue_index, req.crnti, name()));

    CORO_AWAIT_VALUE(add_dl_ue_result, dl_unit.add_ue(req));
    if (not add_dl_ue_result) {
      CORO_AWAIT(cancel_ue_creation());
      CORO_EARLY_RETURN(handle_mac_ue_create_result(false));
    }
    logger.debug("{}: UE DL context created successfully", mac_log_prefix(req.ue_index, req.crnti, name()));

    CORO_AWAIT_VALUE(add_sched_ue_result, sched_configurator.handle_ue_creation_request(req));
    if (not add_sched_ue_result) {
      CORO_AWAIT(cancel_ue_creation());
      CORO_EARLY_RETURN(handle_mac_ue_create_result(false));
    }

    CORO_RETURN(handle_mac_ue_create_result(true));
  }

  static const char* name() { return "MAC UE Creation"; }

private:
  async_task<void> cancel_ue_creation()
  {
    return launch_async([this](coro_context<async_task<void>>& ctx) {
      CORO_BEGIN(ctx);

      if (add_dl_ue_result) {
        CORO_AWAIT(dl_unit.remove_ue(mac_ue_delete_request{req.cell_index, req.ue_index, req.crnti}));
      }

      if (add_ul_ue_result) {
        CORO_AWAIT(ul_unit.remove_ue(mac_ue_delete_request{req.cell_index, req.ue_index, req.crnti}));
      }

      if (crnti_assigned != rnti_t::INVALID_RNTI) {
        ctrl_unit.remove_ue(req.ue_index);
      }

      CORO_RETURN();
    });
  }
  mac_ue_create_response handle_mac_ue_create_result(bool result)
  {
    if (result) {
      logger.info("{}: finished successfully", mac_log_prefix(req.ue_index, req.crnti, name()));
    } else {
      logger.warning("{}: failed", mac_log_prefix(req.ue_index, req.crnti, name()));
    }

    mac_ue_create_response resp{};
    resp.ue_index        = req.ue_index;
    resp.cell_index      = req.cell_index;
#ifdef SRSRAN_USE_ZIG_MAC
    resp.allocated_crnti = to_rnti(static_cast<uint16_t>(srsran_mac_zig_ue_create_response_crnti(
        result ? 1 : 0, to_value(crnti_assigned), to_value(rnti_t::INVALID_RNTI))));
#else
    resp.allocated_crnti = result ? crnti_assigned : rnti_t::INVALID_RNTI;
#endif
    return resp;
  }

  mac_ue_create_request       req;
  mac_control_config&         cfg;
  srslog::basic_logger&       logger;
  mac_ctrl_configurator&      ctrl_unit;
  mac_ul_configurator&        ul_unit;
  mac_dl_configurator&        dl_unit;
  mac_scheduler_configurator& sched_configurator;

  rnti_t crnti_assigned      = rnti_t::INVALID_RNTI;
  bool   add_ul_ue_result    = false;
  bool   add_dl_ue_result    = false;
  bool   add_sched_ue_result = false;
};

} // namespace srsran
