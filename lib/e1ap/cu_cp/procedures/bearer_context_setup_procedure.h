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
#include "srsran/asn1/e1ap/e1ap.h"
#include "srsran/e1ap/common/e1ap_message.h"
#include "srsran/support/async/async_task.h"
#include "../e1ap_cu_cp_asn1_helpers.h"
#include "common/e1ap_asn1_utils.h"
#include "cu_cp/ue_context/e1ap_bearer_transaction_manager.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {
namespace srs_cu_cp {

/// \brief This class handles the E1AP Bearer Context Setup Procedure, as per TS 38.461 8.3.1.
class bearer_context_setup_procedure
{
public:
  bearer_context_setup_procedure(const e1ap_configuration&        e1ap_cfg_,
                                 const e1ap_message&              request_,
                                 e1ap_bearer_transaction_manager& ev_mng_,
                                 e1ap_ue_context_list&            ue_ctxt_list_,
                                 e1ap_message_notifier&           e1ap_notif_,
                                 e1ap_ue_logger&                  logger_) :
    e1ap_cfg(e1ap_cfg_),
    request(request_),
    ev_mng(ev_mng_),
    ue_ctxt_list(ue_ctxt_list_),
    e1ap_notifier(e1ap_notif_),
    logger(logger_)
  {
  }

  void operator()(coro_context<async_task<e1ap_bearer_context_setup_response>>& ctx)
  {
    CORO_BEGIN(ctx);
    logger.log_debug("\"{}\" initialized", name());
    transaction_sink.subscribe_to(ev_mng.context_setup_outcome, e1ap_cfg.proc_timeout);
    send_bearer_context_setup_request();
    CORO_AWAIT(transaction_sink);
    CORO_RETURN(handle_bearer_context_setup_response());
  }

  static const char* name() { return "Bearer Context Setup Procedure"; }

private:
  void send_bearer_context_setup_request() { e1ap_notifier.on_new_message(request); }

  e1ap_bearer_context_setup_response handle_bearer_context_setup_response()
  {
    e1ap_bearer_context_setup_response res{};

#ifdef SRSRAN_USE_ZIG_PROTO
    const uint32_t result_action = srsran_proto_zig_transaction_result_action(
        transaction_sink.successful() ? 1 : 0, transaction_sink.failed() ? 1 : 0);
    if (result_action == 1) {
#else
    if (transaction_sink.successful()) {
#endif
      const asn1::e1ap::bearer_context_setup_resp_s& resp = transaction_sink.response();

      srsran_sanity_check(ue_ctxt_list.contains(int_to_gnb_cu_cp_ue_e1ap_id(resp->gnb_cu_cp_ue_e1ap_id)),
                          "Cannot find UE with cu-cp-ue-e1ap-id={} while running its own procedure",
                          resp->gnb_cu_cp_ue_e1ap_id);
      auto& u = ue_ctxt_list[int_to_gnb_cu_cp_ue_e1ap_id(resp->gnb_cu_cp_ue_e1ap_id)];
      u.update_cu_up_ue_e1ap_id(int_to_gnb_cu_up_ue_e1ap_id(resp->gnb_cu_up_ue_e1ap_id));

      fill_e1ap_bearer_context_setup_response(res, resp);

      logger.log_debug("\"{}\" finalized", name());

    } else if (
#ifdef SRSRAN_USE_ZIG_PROTO
        result_action == 2
#else
        transaction_sink.failed()
#endif
    ) {
      const asn1::e1ap::bearer_context_setup_fail_s& fail = transaction_sink.failure();
      logger.log_debug("Received BearerContextSetupFailure cause={}", get_cause_str(fail->cause));

      srsran_sanity_check(ue_ctxt_list.contains(int_to_gnb_cu_cp_ue_e1ap_id(fail->gnb_cu_cp_ue_e1ap_id)),
                          "Cannot find UE with cu-cp-ue-e1ap-id={} while running its own procedure",
                          fail->gnb_cu_cp_ue_e1ap_id);
      auto& u = ue_ctxt_list[int_to_gnb_cu_cp_ue_e1ap_id(fail->gnb_cu_cp_ue_e1ap_id)];
      u.update_cu_up_ue_e1ap_id(int_to_gnb_cu_up_ue_e1ap_id(fail->gnb_cu_up_ue_e1ap_id));

      fill_e1ap_bearer_context_setup_response(res, fail);

    } else {
      logger.log_warning("BearerContextSetupResponse timeout");
      res.success = false;
      logger.log_error("\"{}\" failed", name());
    }

    return res;
  }

  const e1ap_configuration         e1ap_cfg;
  const e1ap_message               request;
  e1ap_bearer_transaction_manager& ev_mng;
  e1ap_ue_context_list&            ue_ctxt_list;
  e1ap_message_notifier&           e1ap_notifier;
  e1ap_ue_logger&                  logger;

  protocol_transaction_outcome_observer<asn1::e1ap::bearer_context_setup_resp_s,
                                        asn1::e1ap::bearer_context_setup_fail_s>
      transaction_sink;
};

} // namespace srs_cu_cp
} // namespace srsran
