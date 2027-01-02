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

#include "../e1ap_cu_up_connection_handler.h"
#include "e1ap_cu_up_event_manager.h"
#include "srsran/support/async/async_task.h"
#include "common/e1ap_common_messages.h"
#include "srsran/asn1/e1ap/e1ap.h"
#include "srsran/asn1/e1ap/e1ap_ies.h"
#include "srsran/asn1/e1ap/e1ap_pdu_contents.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {
namespace srs_cu_up {

/// This coroutines handles the E1AP CU UP release procedure as per TS 38.483, 8.2.7.2.2.
class e1ap_cu_up_release_procedure
{
public:
  e1ap_cu_up_release_procedure(e1ap_cu_up_connection_handler& cu_up_conn_handler_,
                               e1ap_message_notifier&         tx_pdu_notifier_,
                               e1ap_event_manager&            ev_mng_,
                               srslog::basic_logger&          logger_) :
    cu_up_conn_handler(cu_up_conn_handler_), cu_notifier(tx_pdu_notifier_), ev_mng(ev_mng_), logger(logger_)
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
    logger.debug("\"{}\" started...", name());

    if (not cu_up_conn_handler.is_connected()) {
      CORO_EARLY_RETURN();
    }

    transaction = ev_mng.transactions.create_transaction(std::chrono::milliseconds{1000});
    if (not transaction.valid()) {
      logger.error("{}: Unable to allocate transaction. Shutting down E1 TNL association...", name());
      CORO_AWAIT(cu_up_conn_handler.handle_tnl_association_removal());
      logger.info("{}: E1 TNL association shut down", name());
      CORO_EARLY_RETURN();
    }

    send_e1ap_release_request();
    CORO_AWAIT(transaction);
    handle_e1ap_release_response();

    logger.debug("{}: Shutting down E1 TNL association...", name());
    CORO_AWAIT(cu_up_conn_handler.handle_tnl_association_removal());
    logger.info("{}: E1 TNL association shut down", name());
    CORO_RETURN();
  }

private:
  const char* name() const { return "E1AP CU-UP Release Procedure"; }

  void send_e1ap_release_request()
  {
    using namespace asn1::e1ap;
    e1ap_message msg;
    msg.pdu.set_init_msg().load_info_obj(ASN1_E1AP_ID_E1_RELEASE);
    asn1::e1ap::e1_release_request_s& release_request = msg.pdu.init_msg().value.e1_release_request();
    release_request->transaction_id            = transaction.id();
    release_request->cause.set_radio_network() = asn1::e1ap::cause_radio_network_opts::normal_release;
    cu_notifier.on_new_message(msg);
  }

  void handle_e1ap_release_response()
  {
    using namespace asn1::e1ap;
    if (transaction.aborted()) {
      logger.warning(
          "{}: Forcing shutdown of E1 TNL association. Cause: Timeout reached for reception of the E1 Release Response",
          name());
    } else {
      const asn1::e1ap::successful_outcome_s& success = transaction.response().value();
#ifdef SRSRAN_USE_ZIG_PROTO
      const uint32_t expected_success = static_cast<uint32_t>(
          e1ap_elem_procs_o::successful_outcome_c::types_opts::e1_release_resp);
      const bool valid_outcome = srsran_proto_zig_protocol_outcome_valid(
          1, static_cast<uint32_t>(success.value.type().value), expected_success, expected_success) != 0;
      if (!valid_outcome) {
#else
      if (success.value.type().value != e1ap_elem_procs_o::successful_outcome_c::types_opts::e1_release_resp) {
#endif
        logger.warning("{}: Received unexpected E1AP PDU type \"{}\"", name(), success.value.type().to_string());
        cause_c cause;
        cause.set_protocol().value = cause_protocol_opts::msg_not_compatible_with_receiver_state;
        cu_notifier.on_new_message(generate_error_indication(transaction.id(), {}, {}, cause));
        return;
      }
      if (success.value.e1_release_resp()->transaction_id != transaction.id()) {
        logger.warning("{}: Received E1 Release Response with wrong transaction ID", name());
        return;
      }
      logger.debug("\"{}\" finished successfully", name());
    }
  }

  e1ap_cu_up_connection_handler& cu_up_conn_handler;
  e1ap_message_notifier&         cu_notifier;
  e1ap_event_manager&            ev_mng;
  srslog::basic_logger&          logger;

  e1ap_transaction transaction;
};

} // namespace srs_cu_up
} // namespace srsran
