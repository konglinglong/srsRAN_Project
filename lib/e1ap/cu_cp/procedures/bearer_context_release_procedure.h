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

#include "../e1ap_cu_cp_impl.h"
#include "../ue_context/e1ap_cu_cp_ue_context.h"
#include "common/e1ap_asn1_utils.h"
#include "srsran/e1ap/common/e1ap_message.h"
#include "srsran/e1ap/cu_cp/e1ap_cu_cp.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/coroutine.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {
namespace srs_cu_cp {

class bearer_context_release_procedure
{
public:
  bearer_context_release_procedure(const e1ap_configuration& e1ap_cfg_,
                                   const e1ap_message&       command_,
                                   ue_index_t                ue_index_,
                                   e1ap_ue_context_list&     ue_ctxt_list_,
                                   e1ap_message_notifier&    e1ap_notif_) :
    e1ap_cfg(e1ap_cfg_), command(command_), ue_index(ue_index_), ue_ctxt_list(ue_ctxt_list_), e1ap_notifier(e1ap_notif_)
  {
    srsran_assert(ue_ctxt_list.contains(ue_index), "Bearer context does not exist in UE context list.");
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
    ue_ctxt_list[ue_index].logger.log_debug("\"{}\" initialized", name());
    transaction_sink.subscribe_to(ue_ctxt_list[ue_index].bearer_ev_mng.context_release_complete, e1ap_cfg.proc_timeout);
    send_bearer_context_release_command();
    CORO_AWAIT(transaction_sink);
    handle_bearer_context_release_complete();
    CORO_RETURN();
  }

  static const char* name() { return "Bearer Context Release Procedure"; }

private:
  /// Send Bearer Context Release Command to CU-UP.
  void send_bearer_context_release_command() { e1ap_notifier.on_new_message(command); }

  /// Handles procedure result and returns back to procedure caller.
  void handle_bearer_context_release_complete()
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_proto_flag_true(transaction_sink.successful() ? 1 : 0) != 0) {
#else
    if (transaction_sink.successful()) {
#endif
      ue_ctxt_list[ue_index].logger.log_debug("\"{}\" finalized", name());
    } else {
      ue_ctxt_list[ue_index].logger.log_warning("BearerContextReleaseComplete timeout");
      ue_ctxt_list[ue_index].logger.log_error("\"{}\" failed", name());
    }
    ue_ctxt_list.remove_ue(ue_index);
  }

  const e1ap_configuration e1ap_cfg;
  const e1ap_message       command;
  ue_index_t               ue_index;
  e1ap_ue_context_list&    ue_ctxt_list;
  e1ap_message_notifier&   e1ap_notifier;

  protocol_transaction_outcome_observer<asn1::e1ap::bearer_context_release_complete_s> transaction_sink;
};

} // namespace srs_cu_cp
} // namespace srsran
