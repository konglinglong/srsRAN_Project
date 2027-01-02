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

#include "../du_ue/du_ue.h"
#include "../du_ue/du_ue_manager_repository.h"
#include "procedure_logger.h"
#include "srsran/mac/mac_ue_configurator.h"
#include "srsran/support/async/async_task.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "srsran/support/async/async_timer.h"
#include "srsran/support/async/execute_on.h"

namespace srsran {
namespace srs_du {

class ue_deletion_procedure
{
public:
  ue_deletion_procedure(du_ue_index_t             ue_index_,
                        du_ue_manager_repository& ue_mng_,
                        const du_manager_params&  du_params_,
                        std::chrono::milliseconds ran_res_release_timeout_ = std::chrono::milliseconds{0}) :
    ue_index(ue_index_),
    ue_mng(ue_mng_),
    du_params(du_params_),
    ran_res_release_timeout(ran_res_release_timeout_),
    proc_logger(srslog::fetch_basic_logger("DU-MNG"), name(), ue_index)
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);

    proc_logger.log_proc_started();

    ue = ue_mng.find_ue(ue_index);
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_du_ue_lookup_missing(ue != nullptr ? 1 : 0) != 0) {
#else
    if (ue == nullptr) {
#endif
      proc_logger.log_proc_failure("ueId does not exist.");
      CORO_EARLY_RETURN();
    }

    CORO_AWAIT(stop_ue_bearer_traffic());

    du_params.f1ap.ue_mng.handle_ue_deletion_request(ue_index);

    {
      CORO_AWAIT_VALUE(const mac_ue_delete_response mac_resp, launch_mac_ue_delete());
      if (not mac_resp.result) {
        proc_logger.log_proc_failure("Failed to remove UE from MAC.");
      }
    }

#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_du_ue_release_timeout_wait(static_cast<uint32_t>(ran_res_release_timeout.count())) != 0) {
#else
    if (ran_res_release_timeout.count() > 0) {
#endif
      CORO_AWAIT(async_wait_for(du_params.services.timers.create_unique_timer(du_params.services.du_mng_exec),
                                ran_res_release_timeout));
    }

    ue_mng.remove_ue(ue_index);

    proc_logger.log_proc_completed();

    CORO_RETURN();
  }

  static const char* name() { return "UE Delete"; }

private:
  async_task<mac_ue_delete_response> launch_mac_ue_delete()
  {
    mac_ue_delete_request mac_msg{};
    mac_msg.ue_index   = ue->ue_index;
    mac_msg.rnti       = ue->rnti;
    mac_msg.cell_index = ue->pcell_index;
    return du_params.mac.mgr.get_ue_configurator().handle_ue_delete_request(mac_msg);
  }

  async_task<void> stop_ue_bearer_traffic() { return ue->handle_activity_stop_request(true); }

  const du_ue_index_t             ue_index;
  du_ue_manager_repository&       ue_mng;
  const du_manager_params&        du_params;
  const std::chrono::milliseconds ran_res_release_timeout;
  ue_procedure_logger             proc_logger;

  du_ue* ue = nullptr;
};

} // namespace srs_du
} // namespace srsran
