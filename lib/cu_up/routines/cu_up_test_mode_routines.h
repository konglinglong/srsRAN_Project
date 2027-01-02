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

#include "../cu_up_manager_impl.h"
#include "../ue_manager.h"
#include "srsran/cu_up/cu_up_config.h"
#include "srsran/gtpu/gtpu_demux.h"
#include "srsran/support/async/async_task.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "../cu_up_manager_helpers.h"
#include "srsran/srslog/srslog.h"

namespace srsran {
namespace srs_cu_up {

class cu_up_enable_test_mode_routine
{
public:
  cu_up_enable_test_mode_routine(cu_up_test_mode_config test_mode_cfg_,
                                 cu_up_manager_impl&    cu_up_mngr_,
                                 ue_manager&            ue_mngr_,
                                 gtpu_demux_ctrl&       ngu_demux_) :
    test_mode_cfg(test_mode_cfg_),
    cu_up_mngr(cu_up_mngr_),
    ue_mngr(ue_mngr_),
    ngu_demux(ngu_demux_),
    logger(srslog::fetch_basic_logger("CU-UP"))
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);

    bearer_context_setup = fill_test_mode_bearer_context_setup_request(test_mode_cfg);

    setup_resp = cu_up_mngr.handle_bearer_context_setup_request(bearer_context_setup);

    teid = setup_resp.pdu_session_resource_setup_list.begin()->ng_dl_up_tnl_info.gtp_teid;
    ngu_demux.apply_test_teid(teid);

    st            = ue_mngr.get_up_state();
    bearer_modify = fill_test_mode_bearer_context_modification_request(st);

    CORO_AWAIT(cu_up_mngr.handle_bearer_context_modification_request(bearer_modify));

    cu_up_mngr.trigger_disable_test_mode();
    cu_up_mngr.trigger_reestablish_test_mode();

    CORO_RETURN();
  }

  static const char* name() { return "CU-UP enable test mode routine"; }

private:
  const cu_up_test_mode_config test_mode_cfg;
  cu_up_manager_impl&          cu_up_mngr;
  ue_manager&                  ue_mngr;
  gtpu_demux_ctrl&             ngu_demux;

  unique_timer test_mode_ue_timer;

  srslog::basic_logger& logger;

  e1ap_bearer_context_setup_request        bearer_context_setup;
  e1ap_bearer_context_setup_response       setup_resp;
  gtpu_teid_t                              teid;
  up_state_t                               st;
  e1ap_bearer_context_modification_request bearer_modify;
};

class cu_up_disable_test_mode_routine
{
public:
  cu_up_disable_test_mode_routine(cu_up_manager_impl& cu_up_mngr_, ue_manager& ue_mngr_) :
    cu_up_mngr(cu_up_mngr_), ue_mngr(ue_mngr_), logger(srslog::fetch_basic_logger("CU-UP"))
  {
    for (const auto& ue : ue_mngr.get_ues()) {
      release_command.ue_index = ue.first;
    }
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
    CORO_AWAIT(cu_up_mngr.handle_bearer_context_release_command(release_command));
    cu_up_mngr.trigger_enable_test_mode();
    CORO_RETURN();
  }

  static const char* name() { return "CU-UP disable test mode routine"; }

private:
  cu_up_manager_impl&   cu_up_mngr;
  ue_manager&           ue_mngr;
  srslog::basic_logger& logger;

  e1ap_bearer_context_release_command release_command;
};

class cu_up_reestablish_test_mode_routine
{
public:
  cu_up_reestablish_test_mode_routine(cu_up_test_mode_config test_mode_cfg_,
                                      cu_up_manager_impl&    cu_up_mngr_,
                                      ue_manager&            ue_mngr_) :
    test_mode_cfg(test_mode_cfg_), cu_up_mngr(cu_up_mngr_), ue_mngr(ue_mngr_)
  {
    st = ue_mngr.get_up_state();
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);

    bearer_modify               = fill_test_mode_bearer_context_modification_request(st);
    bearer_modify.security_info = fill_test_mode_security_info(test_mode_cfg);
    CORO_AWAIT(cu_up_mngr.handle_bearer_context_modification_request(bearer_modify));
    cu_up_mngr.trigger_reestablish_test_mode();
    CORO_RETURN();
  }

  static const char* name() { return "CU-UP re-establish test mode routine"; }

private:
  cu_up_test_mode_config test_mode_cfg;
  cu_up_manager_impl&    cu_up_mngr;
  ue_manager&            ue_mngr;

  up_state_t                               st;
  e1ap_bearer_context_modification_request bearer_modify;
};

} // namespace srs_cu_up
} // namespace srsran
