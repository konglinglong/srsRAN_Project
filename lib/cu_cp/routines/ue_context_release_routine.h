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

#include "../ue_manager/ue_manager_impl.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/eager_async_task.h"
#include "srsran/ran/cause/ngap_cause_converters.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {
namespace srs_cu_cp {

/// \brief Handles the setup of PDU session resources from the RRC viewpoint.
class ue_context_release_routine
{
public:
  ue_context_release_routine(const cu_cp_ue_context_release_command& command_,
                             e1ap_bearer_context_manager*            e1ap_bearer_ctxt_mng_,
                             f1ap_ue_context_manager&                f1ap_ue_ctxt_mng_,
                             cu_cp_ue_removal_handler&               ue_removal_handler_,
                             ue_manager&                             ue_mng_,
                             srslog::basic_logger&                   logger_) :
    command(command_),
    e1ap_bearer_ctxt_mng(e1ap_bearer_ctxt_mng_),
    f1ap_ue_ctxt_mng(f1ap_ue_ctxt_mng_),
    ue_removal_handler(ue_removal_handler_),
    ue_mng(ue_mng_),
    logger(logger_)
  {
    srsran_assert(!command.cause.valueless_by_exception(), "Release command needs to be set.");
  }

  void operator()(coro_context<async_task<cu_cp_ue_context_release_complete>>& ctx)
  {
    CORO_BEGIN(ctx);

    logger.debug("ue={}: \"{}\" initialized.", command.ue_index, name());

    {
      release_complete.ue_index = command.ue_index;
      release_complete.pdu_session_res_list_cxt_rel_cpl =
          ue_mng.find_du_ue(command.ue_index)->get_up_resource_manager().get_pdu_sessions();

      release_context = ue_mng.find_du_ue(command.ue_index)
                            ->get_rrc_ue()
                            ->get_rrc_ue_release_context(command.requires_rrc_release, command.release_wait_time);
      release_complete.user_location_info = release_context.user_location_info;
    }

#ifdef SRSRAN_USE_ZIG_PROTO
    if (srsran_proto_zig_cu_cp_should_release_bearer_context(
            e1ap_bearer_ctxt_mng != nullptr ? 1 : 0,
            static_cast<uint32_t>(
                ue_mng.find_du_ue(command.ue_index)->get_up_resource_manager().get_pdu_sessions().size())) != 0) {
#else
    if (e1ap_bearer_ctxt_mng != nullptr and
        not ue_mng.find_du_ue(command.ue_index)->get_up_resource_manager().get_pdu_sessions().empty()) {
#endif
      bearer_context_release_command.ue_index = command.ue_index;
      bearer_context_release_command.cause    = ngap_to_e1ap_cause(command.cause);

      CORO_AWAIT(e1ap_bearer_ctxt_mng->handle_bearer_context_release_command(bearer_context_release_command));
    }

    {
      f1ap_ue_context_release_cmd.ue_index = command.ue_index;
      f1ap_ue_context_release_cmd.cause    = ngap_to_f1ap_cause(command.cause);
      if (
#ifdef SRSRAN_USE_ZIG_PROTO
          srsran_proto_zig_cu_cp_rrc_release_required_action(command.requires_rrc_release ? 1 : 0) != 0
#else
          command.requires_rrc_release
#endif
      ) {
        f1ap_ue_context_release_cmd.rrc_release_pdu = release_context.rrc_release_pdu.copy();
        f1ap_ue_context_release_cmd.srb_id          = release_context.srb_id;
      }

      CORO_AWAIT_VALUE(f1ap_ue_context_release_result,
                       f1ap_ue_ctxt_mng.handle_ue_context_release_command(f1ap_ue_context_release_cmd));
    }

    {
      CORO_AWAIT(ue_removal_handler.handle_ue_removal_request(command.ue_index));
    }

    CORO_RETURN(release_complete);
  }

  static const char* name() { return "UE Context Release Routine"; }

private:
  const cu_cp_ue_context_release_command command;

  e1ap_bearer_context_manager* e1ap_bearer_ctxt_mng = nullptr; // to trigger bearer context setup at CU-UP
  f1ap_ue_context_manager&     f1ap_ue_ctxt_mng;               // to trigger UE context modification at DU
  cu_cp_ue_removal_handler&    ue_removal_handler;             // to remove UE
  ue_manager&                  ue_mng;
  srslog::basic_logger&        logger;

  // (sub-)routine requests
  rrc_ue_release_context              release_context;
  f1ap_ue_context_release_command     f1ap_ue_context_release_cmd;
  e1ap_bearer_context_release_command bearer_context_release_command;

  // (sub-)routine results
  ue_index_t                        f1ap_ue_context_release_result;
  cu_cp_ue_context_release_complete release_complete;
};

} // namespace srs_cu_cp
} // namespace srsran
