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

#include "../du_cell_manager.h"
#include "../du_ue/du_ue_manager.h"
#include "procedure_logger.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/coroutine.h"
#include "srsran/support/async/async_timer.h"
#include "srsran/support/async/execute_on.h"
#include "await_all_ues.h"
#include "srsran/srslog/srslog.h"

namespace srsran {
namespace srs_du {

/// \brief Procedure used to interrupt all the DU activity.
class du_stop_procedure
{
public:
  explicit du_stop_procedure(du_ue_manager&           ue_mng_,
                             du_cell_manager&         cell_mng_,
                             f1ap_connection_manager& f1ap_conn_mng_) :
    ue_mng(ue_mng_),
    cell_mng(cell_mng_),
    f1ap_conn_mng(f1ap_conn_mng_),
    proc_logger(srslog::fetch_basic_logger("DU-MNG"), "DU Stop")
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
    proc_logger.log_proc_started();
    CORO_AWAIT(cell_mng.stop_all());
    proc_logger.log_progress("Stopped all cells");
    CORO_AWAIT(stop_ue_traffic());
    CORO_AWAIT(f1ap_conn_mng.handle_f1_removal_request());
    CORO_AWAIT(ue_mng.stop());
    proc_logger.log_proc_completed();
    CORO_RETURN();
  }

private:
  async_task<void> stop_ue_traffic()
  {
    return await_all_ues(ue_mng, [](du_ue& u) { return u.handle_activity_stop_request(true); });
  }

  du_ue_manager&           ue_mng;
  du_cell_manager&         cell_mng;
  f1ap_connection_manager& f1ap_conn_mng;

  du_procedure_logger proc_logger;

  std::vector<du_ue_index_t> ues_to_stop;
};

} // namespace srs_du
} // namespace srsran
