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

#include "srsran/du/du_high/du_manager/du_configurator.h"
#include "srsran/du/du_high/du_manager/du_manager_params.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/coroutine.h"

namespace srsran {
namespace srs_du {

class du_cell_manager;

inline async_task<du_si_pdu_update_response> start_du_mac_si_pdu_update(const du_si_pdu_update_request& req,
                                                                        const du_manager_params&        params,
                                                                        du_cell_manager&                cell_mng)
{
#ifndef SRSRAN_HAS_ENTERPRISE_NTN
  auto err_function = [](coro_context<async_task<du_si_pdu_update_response>>& ctx) {
    CORO_BEGIN(ctx);
    CORO_RETURN(du_si_pdu_update_response{false});
  };
  return launch_async(std::move(err_function));
#else
  return async_task<du_si_pdu_update_response>();
#endif
}

} // namespace srs_du
} // namespace srsran
