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

#include "../../ue_manager/ue_manager_impl.h"
#include "srsran/ngap/ngap_handover.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/coroutine.h"

namespace srsran::srs_cu_cp {

inline async_task<void> start_inter_cu_handover_execution_target_routine(cu_cp_ue*                    ue,
                                                                         e1ap_bearer_context_manager& e1ap,
                                                                         ngap_interface&              ngap,
                                                                         srslog::basic_logger&        logger)
{
#ifndef SRSRAN_HAS_ENTERPRISE
  logger.error("Inter-CU handover execution target routine failed. Cause: Inter-CU handover not supported");
  auto err_function = [](coro_context<async_task<void>>& ctx) {
    CORO_BEGIN(ctx);
    CORO_RETURN();
  };
  return launch_async(std::move(err_function));
#else
  return async_task<void>();
#endif
}

} // namespace srsran::srs_cu_cp
