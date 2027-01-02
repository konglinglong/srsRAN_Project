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

#include "../f1ap_cu_impl.h"
#include "../ue_context/f1ap_cu_ue_context.h"
#include "cu_cp/ue_context/f1ap_cu_ue_transaction_manager.h"
#include "f1ap_asn1_utils.h"
#include "srsran/asn1/f1ap/f1ap.h"
#include "srsran/f1ap/cu_cp/f1ap_cu.h"
#include "srsran/support/async/async_task.h"
#include "../f1ap_asn1_converters.h"
#include "srsran/f1ap/f1ap_message.h"
#include "srsran/ran/rb_id.h"
#include "srsran/support/srsran_assert.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {
namespace srs_cu_cp {

class ue_context_release_procedure
{
public:
  ue_context_release_procedure(const f1ap_configuration&              f1ap_cfg_,
                               const f1ap_ue_context_release_command& cmd_,
                               f1ap_ue_context&                       ue_ctxt_,
                               f1ap_message_notifier&                 f1ap_notif_) :
    f1ap_cfg(f1ap_cfg_), ue_ctxt(ue_ctxt_), f1ap_notifier(f1ap_notif_), logger(srslog::fetch_basic_logger("CU-CP-F1"))
  {
    command->gnb_cu_ue_f1ap_id = gnb_cu_ue_f1ap_id_to_uint(ue_ctxt.ue_ids.cu_ue_f1ap_id);
    command->gnb_du_ue_f1ap_id = gnb_du_ue_f1ap_id_to_uint(*ue_ctxt.ue_ids.du_ue_f1ap_id);
    command->cause             = cause_to_asn1(cmd_.cause);
    if (!cmd_.rrc_release_pdu.empty()) {
      command->rrc_container_present = true;
      command->rrc_container         = cmd_.rrc_release_pdu.copy();

      srsran_assert(cmd_.srb_id.has_value(), "SRB-ID for UE Context Release Command with RRC Container must be set");

      command->srb_id_present = true;
      command->srb_id         = srb_id_to_uint(cmd_.srb_id.value());
    }
  }

  void operator()(coro_context<async_task<ue_index_t>>& ctx)
  {
    CORO_BEGIN(ctx);

    logger.debug("{}: Procedure started...", f1ap_ue_log_prefix{ue_ctxt.ue_ids, name()});

    transaction_sink.subscribe_to(ue_ctxt.ev_mng.context_release_complete, f1ap_cfg.proc_timeout);

    ue_ctxt.marked_for_release = true;

    send_ue_context_release_command();

    CORO_AWAIT(transaction_sink);

    CORO_RETURN(create_ue_context_release_complete());
  }

  static const char* name() { return "UE Context Release Procedure"; }

private:
  /// Send F1 UE Context Release Command to DU.
  void send_ue_context_release_command()
  {
    f1ap_message f1ap_ue_ctxt_rel_msg;
    f1ap_ue_ctxt_rel_msg.pdu.set_init_msg();
    f1ap_ue_ctxt_rel_msg.pdu.init_msg().load_info_obj(ASN1_F1AP_ID_UE_CONTEXT_RELEASE);
    f1ap_ue_ctxt_rel_msg.pdu.init_msg().value.ue_context_release_cmd() = command;

    f1ap_notifier.on_new_message(f1ap_ue_ctxt_rel_msg);
  }

  /// Creates procedure result to send back to procedure caller.
  ue_index_t create_ue_context_release_complete()
  {
#ifdef SRSRAN_USE_ZIG_PROTO
    const uint32_t expected_du_id =
        ue_ctxt.ue_ids.du_ue_f1ap_id ? gnb_du_ue_f1ap_id_to_uint(*ue_ctxt.ue_ids.du_ue_f1ap_id) : 0U;
    const uint32_t received_du_id =
        transaction_sink.successful() ? transaction_sink.response()->gnb_du_ue_f1ap_id : 0U;
    const uint32_t validation = srsran_proto_zig_f1ap_validate_ue_context_release_complete(
        transaction_sink.successful() ? 1 : 0,
        ue_ctxt.ue_ids.du_ue_f1ap_id ? 1 : 0,
        expected_du_id,
        received_du_id);
    if (validation == 0) {
      return ue_ctxt.ue_ids.ue_index;
    }
    if (validation == 1) {
      logger.error("{}: Procedure failed. Cause: gNB-DU-UE-F1AP-ID mismatch.",
                   f1ap_ue_log_prefix{ue_ctxt.ue_ids, name()});
      return ue_index_t::invalid;
    }
#else
    if (transaction_sink.successful()) {
      gnb_du_ue_f1ap_id_t du_ue_id = int_to_gnb_du_ue_f1ap_id(transaction_sink.response()->gnb_du_ue_f1ap_id);
      if (!ue_ctxt.ue_ids.du_ue_f1ap_id || du_ue_id != *ue_ctxt.ue_ids.du_ue_f1ap_id) {
        logger.error("{}: Procedure failed. Cause: gNB-DU-UE-F1AP-ID mismatch.",
                     f1ap_ue_log_prefix{ue_ctxt.ue_ids, name()});
        return ue_index_t::invalid;
      }
      return ue_ctxt.ue_ids.ue_index;
    }
#endif

    logger.warning("{}: Procedure failed. Cause: {}",
                   f1ap_ue_log_prefix{ue_ctxt.ue_ids, name()},
                   transaction_sink.timeout_expired() ? "Timeout" : "Transaction failed");

    return ue_index_t::invalid;
  }

  const f1ap_configuration&            f1ap_cfg;
  f1ap_ue_context&                     ue_ctxt;
  asn1::f1ap::ue_context_release_cmd_s command;
  f1ap_message_notifier&               f1ap_notifier;
  srslog::basic_logger&                logger;

  protocol_transaction_outcome_observer<asn1::f1ap::ue_context_release_complete_s> transaction_sink;
};

} // namespace srs_cu_cp
} // namespace srsran
