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

#include "cu_up/e1ap_cu_up_metrics_collector.h"
#include "cu_up/ue_context/e1ap_cu_up_ue_context.h"
#include "srsran/asn1/e1ap/e1ap.h"
#include "srsran/asn1/e1ap/e1ap_pdu_contents.h"
#include "srsran/e1ap/common/e1ap_common.h"
#include "srsran/e1ap/common/e1ap_message.h"
#include "srsran/e1ap/cu_up/e1ap_cu_up.h"
#include "srsran/srslog/logger.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/coroutine.h"
#include "../../common/e1ap_asn1_converters.h"
#include "srsran/e1ap/cu_up/e1ap_cu_up_bearer_context_update.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran::srs_cu_up {

/// E1 Setup Procedure for the CU-UP as per TS 38.463, section TODO.
class bearer_context_release_procedure
{
public:
  bearer_context_release_procedure(ue_index_t                                      ue_index_,
                                   const asn1::e1ap::bearer_context_release_cmd_s& cmd_,
                                   e1ap_message_notifier&                          pdu_notifier_,
                                   e1ap_cu_up_manager_notifier&                    cu_up_notifier_,
                                   e1ap_cu_up_metrics_collector&                   metrics_,
                                   srslog::basic_logger&                           logger_) :
    ue_index(ue_index_),
    cmd(cmd_),
    pdu_notifier(pdu_notifier_),
    cu_up_notifier(cu_up_notifier_),
    metrics(metrics_),
    logger(logger_)
  {
    proc_start_tp = std::chrono::steady_clock::now();
  }

  ~bearer_context_release_procedure()
  {
    auto proc_stop_tp = std::chrono::steady_clock::now();
    metrics.add_context_release(std::chrono::duration_cast<std::chrono::microseconds>(proc_stop_tp - proc_start_tp));
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
    bearer_context_release_cmd.ue_index = ue_index;
    bearer_context_release_cmd.cause    = asn1_to_cause(cmd->cause);
    CORO_AWAIT(cu_up_notifier.on_bearer_context_release_command_received(bearer_context_release_cmd));
    e1ap_msg.pdu.set_successful_outcome();
    e1ap_msg.pdu.successful_outcome().load_info_obj(ASN1_E1AP_ID_BEARER_CONTEXT_RELEASE);
    e1ap_msg.pdu.successful_outcome().value.bearer_context_release_complete()->gnb_cu_cp_ue_e1ap_id =
        cmd->gnb_cu_cp_ue_e1ap_id;
    e1ap_msg.pdu.successful_outcome().value.bearer_context_release_complete()->gnb_cu_up_ue_e1ap_id =
        cmd->gnb_cu_up_ue_e1ap_id;
    logger.debug("ue={} cu_up_ue_e1ap_id={} cu_cp_ue_e1ap_id={}: Sending BearerContextReleaseComplete",
                 fmt::underlying(bearer_context_release_cmd.ue_index),
                 cmd->gnb_cu_up_ue_e1ap_id,
                 cmd->gnb_cu_cp_ue_e1ap_id);
    pdu_notifier.on_new_message(e1ap_msg);
    CORO_RETURN();
  }

  static const char* name() { return "E1AP CU-UP Bearer Context Release Procedure"; }

private:
  ue_index_t                                     ue_index;
  const asn1::e1ap::bearer_context_release_cmd_s cmd;
  e1ap_message_notifier&                         pdu_notifier;
  e1ap_cu_up_manager_notifier&                   cu_up_notifier;
  e1ap_cu_up_metrics_collector&                  metrics;
  srslog::basic_logger&                          logger;

  // local variables
  e1ap_message                        e1ap_msg                   = {};
  e1ap_bearer_context_release_command bearer_context_release_cmd = {};

  std::chrono::steady_clock::time_point proc_start_tp;
};

} // namespace srsran::srs_cu_up
