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
#include "srsran/cu_cp/cu_cp_configuration.h"
#include "srsran/ngap/ngap.h"
#include "srsran/support/async/async_task.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif
#include "srsran/cu_cp/cu_cp_types.h"
#include "srsran/ngap/ngap_setup.h"
#include "srsran/support/async/coroutine.h"

namespace srsran {
namespace srs_cu_cp {

#ifndef SRSRAN_HAS_ENTERPRISE
async_task<bool> start_amf_connection_setup(ngap_repository&                                    ngap_db,
                                            std::unordered_map<amf_index_t, std::atomic<bool>>& amfs_connected);
#endif

/// \brief Handles the setup of the connection between the CU-CP and AMF, handling in particular the NG Setup procedure.
class amf_connection_setup_routine
{
public:
  amf_connection_setup_routine(ngap_repository&   ngap_db_,
                               std::atomic<bool>& amf_connected_) :
    ngap_db(ngap_db_),
    amf_connected(amf_connected_),
    amf_index(ngap_db_.get_ngaps().begin()->first),
    ngap(ngap_db_.get_ngaps().begin()->second),
    logger(srslog::fetch_basic_logger("CU-CP"))
  {
  }

  void operator()(coro_context<async_task<bool>>& ctx)
  {
    CORO_BEGIN(ctx);

    if (not ngap->handle_amf_tnl_connection_request()) {
      CORO_EARLY_RETURN(false);
    }

    // Initiate NG Setup.
    CORO_AWAIT_VALUE(result_msg, ngap->handle_ng_setup_request(/*max_setup_retries*/ 1));

    success =
#ifdef SRSRAN_USE_ZIG_PROTO
        srsran_proto_zig_cu_cp_ng_setup_result_success_action(
            std::holds_alternative<ngap_ng_setup_response>(result_msg) ? 1 : 0) != 0;
#else
        std::holds_alternative<ngap_ng_setup_response>(result_msg);
#endif

    // Handle result of NG setup.
    handle_connection_setup_result();

    if (success) {
      // Update PLMN lookups in NGAP repository after successful NGSetup.
      ngap_db.update_plmn_lookup(amf_index);

      logger.info("Connected to AMF. Supported PLMNs: {}",
                  fmt::format("{}", fmt::join(ngap->get_ngap_context().get_supported_plmns(), " ")));
    } else {
      logger.error("Failed to connect to AMF");
      CORO_EARLY_RETURN(false);
    }

    CORO_RETURN(success);
  }

private:
  void handle_connection_setup_result() { amf_connected = success; }

  ngap_repository&      ngap_db;
  std::atomic<bool>&    amf_connected;
  amf_index_t           amf_index = amf_index_t::invalid;
  ngap_interface*       ngap      = nullptr;
  srslog::basic_logger& logger;

  ngap_ng_setup_result result_msg = {};
  bool                 success    = false;
};

#ifndef SRSRAN_HAS_ENTERPRISE
inline async_task<bool>
start_amf_connection_setup(ngap_repository&                                    ngap_db,
                           std::unordered_map<amf_index_t, std::atomic<bool>>& amfs_connected)
{
  amfs_connected.emplace(ngap_db.get_ngaps().begin()->first, false);
  return launch_async<amf_connection_setup_routine>(ngap_db, amfs_connected.begin()->second);
}
#endif

} // namespace srs_cu_cp
} // namespace srsran
