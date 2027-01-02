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

#include "../ngap_error_indication_helper.h"
#include "../ue_context/ngap_ue_context.h"
#include "srsran/ngap/ngap.h"
#include "srsran/support/async/async_task.h"
#include "../ngap_asn1_helpers.h"
#include "srsran/asn1/ngap/common.h"
#include "srsran/ngap/ngap_message.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {
namespace srs_cu_cp {

class ngap_ue_context_release_procedure
{
public:
  ngap_ue_context_release_procedure(
      const cu_cp_ue_context_release_command&                     command_,
      const ngap_ue_ids&                                          ue_ids_,
      std::unordered_map<ue_index_t, error_indication_request_t>& stored_error_indications_,
      ngap_cu_cp_notifier&                                        cu_cp_notifier_,
      ngap_message_notifier&                                      amf_notifier_,
      ngap_ue_logger&                                             logger_) :
    command(command_),
    ue_ids(ue_ids_),
    stored_error_indications(stored_error_indications_),
    cu_cp_notifier(cu_cp_notifier_),
    amf_notifier(amf_notifier_),
    logger(logger_)
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
    logger.log_debug("\"{}\" started...", name());

    CORO_AWAIT_VALUE(ue_context_release_complete, cu_cp_notifier.on_new_ue_context_release_command(command));

#ifdef SRSRAN_USE_ZIG_PROTO
    {
      const bool ue_match = ue_context_release_complete.ue_index == command.ue_index;
      const bool complete_sent = ue_match ? send_ue_context_release_complete() : false;
      const bool has_stored_error =
          ue_match and stored_error_indications.find(ue_ids.ue_index) != stored_error_indications.end();
      const uint32_t action = srsran_proto_zig_ngap_ue_context_release_decision(
          ue_match ? 1 : 0, complete_sent ? 1 : 0, has_stored_error ? 1 : 0);
      if (action == 0) {
        logger.log_debug("\"{}\" aborted. UE does not exist anymore", name());
        CORO_EARLY_RETURN();
      }
      if (action == 2) {
        const auto& req = stored_error_indications.at(ue_ids.ue_index);
        send_error_indication(amf_notifier, logger.get_basic_logger(), req.ran_ue_id, req.amf_ue_id, req.cause);
        stored_error_indications.erase(ue_ids.ue_index);
      }
      if (action == 1 || action == 2) {
        logger.log_debug("\"{}\" finished successfully", name());
      } else {
        logger.log_debug("\"{}\" failed", name());
      }
      CORO_RETURN();
    }
#else
    if (ue_context_release_complete.ue_index != command.ue_index) {
      logger.log_debug("\"{}\" aborted. UE does not exist anymore", name());
      CORO_EARLY_RETURN();
    }

    if (send_ue_context_release_complete()) {
      if (stored_error_indications.find(ue_ids.ue_index) != stored_error_indications.end()) {
        const auto& req = stored_error_indications.at(ue_ids.ue_index);
        send_error_indication(amf_notifier, logger.get_basic_logger(), req.ran_ue_id, req.amf_ue_id, req.cause);
        stored_error_indications.erase(ue_ids.ue_index);
      }
      logger.log_debug("\"{}\" finished successfully", name());
    } else {
      logger.log_debug("\"{}\" failed", name());
    }
    CORO_RETURN();
#endif
  }

  static const char* name() { return "UE Context Release Procedure"; }

private:
  bool send_ue_context_release_complete()
  {
    using namespace asn1::ngap;
    ngap_message ngap_msg = {};
    ngap_msg.pdu.set_successful_outcome();
    ngap_msg.pdu.successful_outcome().load_info_obj(ASN1_NGAP_ID_UE_CONTEXT_RELEASE);

    auto& asn1_ue_context_release_complete = ngap_msg.pdu.successful_outcome().value.ue_context_release_complete();
    asn1_ue_context_release_complete->amf_ue_ngap_id = amf_ue_id_to_uint(ue_ids.amf_ue_id);
    asn1_ue_context_release_complete->ran_ue_ngap_id = ran_ue_id_to_uint(ue_ids.ran_ue_id);

    fill_asn1_ue_context_release_complete(asn1_ue_context_release_complete, ue_context_release_complete);

    if (!amf_notifier.on_new_message(ngap_msg)) {
      logger.log_warning("AMF notifier is not set. Cannot send UEContextReleaseComplete");
      return false;
    }
    return true;
  }

  cu_cp_ue_context_release_command                            command;
  const ngap_ue_ids                                           ue_ids;
  std::unordered_map<ue_index_t, error_indication_request_t>& stored_error_indications;
  cu_cp_ue_context_release_complete                           ue_context_release_complete;
  ngap_cu_cp_notifier&                                        cu_cp_notifier;
  ngap_message_notifier&                                      amf_notifier;
  ngap_ue_logger                                              logger;
};

} // namespace srs_cu_cp
} // namespace srsran
