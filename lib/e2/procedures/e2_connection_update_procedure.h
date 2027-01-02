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

#include "srsran/asn1/e2ap/e2ap.h"
#include "srsran/e2/e2.h"
#include "srsran/e2/e2_event_manager.h"
#include "srsran/support/async/async_task.h"
#include "srsran/support/timers.h"
#include "srsran/support/async/coroutine.h"
#include "srsran/asn1/e2ap/e2ap_pdu_contents.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

class e2_connection_update_procedure
{
public:
  e2_connection_update_procedure(const asn1::e2ap::e2conn_upd_s& request_,
                                 e2_message_notifier&            ric_notif_,
                                 timer_factory                   timers_,
                                 srslog::basic_logger&           logger_) :
    request(request_), logger(logger_), ric_notif(ric_notif_), timers(timers_)
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    logger.info("E2AP: Received E2 Connection Update");
    CORO_BEGIN(ctx);
    logger.debug("\"{}\" initialized", name());
    send_e2_connection_update_failure();
    logger.debug("\"{}\" finalized", name());
    CORO_RETURN();
  }

  static const char* name() { return "E2 Connection Update Procedure"; }

private:
  // results senders
  void send_e2_connection_update_ack()
  {
    logger.info("E2AP: Sending E2 Connection Update Ack");
    e2_message msg;
    msg.pdu.set_successful_outcome().load_info_obj(ASN1_E2AP_ID_E2CONN_UPD);
    msg.pdu.successful_outcome().value.e2conn_upd_ack()->transaction_id = request->transaction_id;
    ric_notif.on_new_message(msg);
  }
  void send_e2_connection_update_failure()
  {
    logger.info("E2AP: Sending E2 Connection Update Failure");
    e2_message msg;
    msg.pdu.set_unsuccessful_outcome().load_info_obj(ASN1_E2AP_ID_E2CONN_UPD);
    msg.pdu.unsuccessful_outcome().value.e2conn_upd_fail()->transaction_id = request->transaction_id;
    msg.pdu.unsuccessful_outcome().value.e2conn_upd_fail()->cause_present  = true;
    msg.pdu.unsuccessful_outcome().value.e2conn_upd_fail()->cause.set_transport() =
        cause_transport_e::transport_res_unavailable;
    ric_notif.on_new_message(msg);
  }

  const asn1::e2ap::e2conn_upd_s request;
  srslog::basic_logger&          logger;
  e2_message_notifier&           ric_notif;
  timer_factory                  timers;
};

} // namespace srsran
