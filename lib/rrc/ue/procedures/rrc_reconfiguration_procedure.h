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

#include "../rrc_ue_context.h"
#include "../rrc_ue_logger.h"
#include "rrc_ue_event_manager.h"
#include "srsran/rrc/rrc_ue.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/async/eager_async_task.h"
#include <chrono>
#include "../rrc_asn1_helpers.h"
#include "srsran/ran/cause/ngap_cause.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {
namespace srs_cu_cp {

/// \brief Modifies the RRC connection of a UE in RRC connected mode. It's used to establishe bearers, etc.
/// TODO Add seqdiag
class rrc_reconfiguration_procedure
{
public:
  rrc_reconfiguration_procedure(rrc_ue_context_t&                            context_,
                                const rrc_reconfiguration_procedure_request& args_,
                                rrc_ue_reconfiguration_proc_notifier&        rrc_ue_notifier_,
                                rrc_ue_event_manager&                        event_mng_,
                                rrc_ue_control_message_handler&              srb_notifier_,
                                rrc_ue_logger&                               logger_) :
    context(context_),
    args(args_),
    rrc_ue(rrc_ue_notifier_),
    event_mng(event_mng_),
    srb_notifier(srb_notifier_),
    logger(logger_)
  {
    procedure_timeout = context.cell.timers.t311 + context.cfg.rrc_procedure_guard_time_ms;
  }

  void operator()(coro_context<async_task<bool>>& ctx)
  {
    CORO_BEGIN(ctx);

#ifdef SRSRAN_USE_ZIG_PROTO
    if (srsran_proto_zig_rrc_can_reconfigure(static_cast<uint32_t>(context.state)) == 0) {
#else
    if (context.state != rrc_state::connected) {
#endif
      logger.log_error("\"{}\" failed. UE is not RRC connected", name());
      CORO_EARLY_RETURN(false);
    }

    logger.log_debug("\"{}\" initialized", name());
    transaction = event_mng.transactions.create_transaction(procedure_timeout);

    if (args.radio_bearer_cfg.has_value()) {
      for (const rrc_srb_to_add_mod& srb_to_add_mod : args.radio_bearer_cfg->srb_to_add_mod_list) {
        srb_creation_message srb = {};
        srb.ue_index             = context.ue_index;
        srb.srb_id               = srb_to_add_mod.srb_id;
        srb_notifier.create_srb(srb);
      }
    }

    send_rrc_reconfiguration();
    CORO_AWAIT(transaction);

#ifdef SRSRAN_USE_ZIG_PROTO
    const bool    reconfig_has_response = transaction.has_response();
    const uint32_t reconfig_outcome     = srsran_proto_zig_rrc_transaction_outcome(
        reconfig_has_response ? 1 : 0,
        (!reconfig_has_response and transaction.failure_cause() == protocol_transaction_failure::timeout) ? 1 : 0);
    if (reconfig_outcome == 0) {
      logger.log_debug("\"{}\" finished successfully", name());
      procedure_result = true;
    } else if (reconfig_outcome == 1) {
      logger.log_warning("\"{}\" timed out after {}ms", name(), procedure_timeout.count());
    } else {
      logger.log_info("\"{}\" cancelled", name());
    }
#else
    if (transaction.has_response()) {
      logger.log_debug("\"{}\" finished successfully", name());
      procedure_result = true;
    } else {
      if (transaction.failure_cause() == protocol_transaction_failure::timeout) {
        logger.log_warning("\"{}\" timed out after {}ms", name(), procedure_timeout.count());
      } else {
        logger.log_info("\"{}\" cancelled", name());
      }
    }
#endif

    CORO_RETURN(procedure_result);
  }

  static const char* name() { return "RRC Reconfiguration Procedure"; }

private:
  /// \remark Send RRC Reconfiguration, see section 5.3.5 in TS 38.331
  void send_rrc_reconfiguration()
  {
    using namespace asn1::rrc_nr;
    dl_dcch_msg_s dl_dcch_msg;
    dl_dcch_msg.msg.set_c1().set_rrc_recfg();
    rrc_recfg_s& rrc_reconfig = dl_dcch_msg.msg.c1().rrc_recfg();
    fill_asn1_rrc_reconfiguration_msg(rrc_reconfig, transaction.id(), args);
    rrc_ue.on_new_dl_dcch(srb_id_t::srb1, dl_dcch_msg);
  }

  rrc_ue_context_t&                           context;
  const rrc_reconfiguration_procedure_request args;

  rrc_ue_reconfiguration_proc_notifier& rrc_ue;       // handler to the parent RRC UE object
  rrc_ue_event_manager&                 event_mng;    // event manager for the RRC UE entity
  rrc_ue_control_message_handler&       srb_notifier; // For creating SRBs
  rrc_ue_logger&                        logger;

  std::chrono::milliseconds     procedure_timeout{0};
  rrc_transaction               transaction;
  eager_async_task<rrc_outcome> task;

  bool procedure_result = false;
};

} // namespace srs_cu_cp
} // namespace srsran
