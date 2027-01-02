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

#include "du_proc_context_view.h"
#include "procedure_logger.h"
#include "srsran/srslog/logger.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/coroutine.h"
#include "../du_cell_manager.h"
#include "du_cell_stop_procedure.h"
#include "du_setup_procedure.h"
#include "srsran/support/async/async_timer.h"
#include <limits>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {
namespace srs_du {

struct du_manager_params;
class du_cell_manager;
class du_ue_manager;
class du_manager_metrics_aggregator_impl;

class f1c_disconnection_handling_procedure
{
public:
  f1c_disconnection_handling_procedure(du_proc_context_view ctxt_) :
    ctxt(ctxt_), proc_logger(ctxt.logger, "F1-C Disconnection Handling")
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
    proc_logger.log_proc_started();
    for (; i != ctxt.cell_mng.nof_cells(); ++i) {
#ifdef SRSRAN_USE_ZIG_RAN
      if (srsran_ran_zig_du_cell_stop_action(ctxt.cell_mng.is_cell_active(to_du_cell_index(i)) ? 1 : 0) != 0) {
#else
      if (ctxt.cell_mng.is_cell_active(to_du_cell_index(i))) {
#endif
        CORO_AWAIT(launch_async<du_cell_stop_procedure>(ctxt.ue_mng,
                                                        ctxt.cell_mng,
                                                        ctxt.params,
                                                        to_du_cell_index(i),
                                                        du_cell_stop_procedure::ue_removal_mode::no_f1_triggers));
      }
    }
    proc_logger.log_progress("DU activity was stopped. Attempting to re-establish F1-C connection..");
    CORO_AWAIT(launch_async<du_setup_procedure>(ctxt, du_start_request{false, std::numeric_limits<unsigned>::max()}));
    proc_logger.log_proc_completed();
    CORO_RETURN();
  }

private:
  const du_proc_context_view ctxt;
  du_procedure_logger        proc_logger;

  unsigned i = 0;
};

} // namespace srs_du
} // namespace srsran
