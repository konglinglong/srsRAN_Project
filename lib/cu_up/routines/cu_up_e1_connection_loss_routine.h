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

#include "../ue_manager.h"
#include "srsran/srslog/logger.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/coroutine.h"
#include "srsran/support/async/async_timer.h"
#include "cu_up_setup_routine.h"
#include <utility>
#ifdef SRSRAN_USE_ZIG_UP
#include "srsran/zig/up.h"
#endif

namespace srsran::srs_cu_up {

class cu_up_e1_connection_loss_routine
{
public:
  cu_up_e1_connection_loss_routine(gnb_cu_up_id_t           cu_up_id_,
                                   std::string              cu_up_name_,
                                   std::string              plmn_,
                                   std::atomic<bool>&       stop_command_,
                                   e1ap_connection_manager& e1ap_conn_mng_,
                                   ue_manager&              ue_mng_,
                                   timer_manager&           timers,
                                   task_executor&           ctrl_exec) :
    cu_up_id(cu_up_id_),
    cu_up_name(std::move(cu_up_name_)),
    plmn(std::move(plmn_)),
    stop_command(stop_command_),
    retry_timer(timers.create_unique_timer(ctrl_exec)),
    e1ap_conn_mng(e1ap_conn_mng_),
    ue_mng(ue_mng_),
    logger(srslog::fetch_basic_logger("CU-UP"))
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
    logger.debug("\"{}\" initialized.", name());
    CORO_AWAIT(ue_mng.remove_all_ues());
    for (;;) {
      CORO_AWAIT_VALUE(reconnected, launch_async<cu_up_setup_routine>(cu_up_id, cu_up_name, plmn, e1ap_conn_mng));
      if (
#ifdef SRSRAN_USE_ZIG_UP
          srsran_up_zig_cu_up_conn_loss_break_action(reconnected ? 1 : 0, stop_command ? 1 : 0) != 0
#else
          reconnected || stop_command
#endif
      ) {
        break;
      }
      CORO_AWAIT(async_wait_for(retry_timer, std::chrono::milliseconds{1000}));
    }
    CORO_RETURN();
  }

  static const char* name() { return "CU-UP E1 connection loss routine"; }

private:
  gnb_cu_up_id_t     cu_up_id;
  std::string        cu_up_name;
  std::string        plmn;
  std::atomic<bool>& stop_command;

  unique_timer             retry_timer;
  e1ap_connection_manager& e1ap_conn_mng;
  ue_manager&              ue_mng;
  srslog::basic_logger&    logger;

  bool reconnected;
};

} // namespace srsran::srs_cu_up
