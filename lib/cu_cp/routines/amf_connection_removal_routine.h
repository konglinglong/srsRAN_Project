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

#include "../ngap_repository.h"
#include "srsran/ngap/ngap.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/coroutine.h"
#include "srsran/cu_cp/cu_cp_types.h"
#include "srsran/srslog/srslog.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {
namespace srs_cu_cp {

#ifndef SRSRAN_HAS_ENTERPRISE
inline async_task<void> start_amf_connection_removal(ngap_repository&                                    ngap_db,
                                                     std::unordered_map<amf_index_t, std::atomic<bool>>& amfs_connected)
{
  return launch_async<amf_connection_removal_routine>(ngap_db.get_ngaps().begin()->second,
                                                      amfs_connected.begin()->second);
}
#else
async_task<void> start_amf_connection_removal(ngap_repository&                                    ngap_db,
                                              std::unordered_map<amf_index_t, std::atomic<bool>>& amfs_connected);
#endif

/// \brief Handles the setup of the connection between the CU-CP and AMF, handling in particular the NG Setup procedure.
class amf_connection_removal_routine
{
public:
  amf_connection_removal_routine(ngap_interface* ngap_, std::atomic<bool>& amf_connected_) :
    ngap(ngap_), amf_connected(amf_connected_), logger(srslog::fetch_basic_logger("CU-CP"))
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_cu_cp_ptr_missing(ngap != nullptr ? 1 : 0) != 0) {
#else
    if (ngap == nullptr) {
#endif
      logger.error("AMF connection removal routine called with null NGAP interface");
      CORO_EARLY_RETURN();
    }
    CORO_AWAIT(ngap->handle_amf_disconnection_request());
    amf_connected = false;
    CORO_RETURN();
  }

private:
  ngap_interface*       ngap = nullptr;
  std::atomic<bool>&    amf_connected;
  srslog::basic_logger& logger;
};

} // namespace srs_cu_cp
} // namespace srsran
