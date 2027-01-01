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

#include "rrc_ue_capability_transfer_procedure.h"
#include "srsran/asn1/asn1_codec_bridge.h"
#include "../rrc_asn1_helpers.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

using namespace srsran;
using namespace srsran::srs_cu_cp;
using namespace asn1::rrc_nr;

rrc_ue_capability_transfer_procedure::rrc_ue_capability_transfer_procedure(
    rrc_ue_context_t&                           context_,
    rrc_ue_security_mode_command_proc_notifier& rrc_ue_notifier_,
    rrc_ue_event_manager&                       event_mng_,
    rrc_ue_logger&                              logger_) :
  context(context_), rrc_ue(rrc_ue_notifier_), event_mng(event_mng_), logger(logger_)
{
  procedure_timeout = context.cfg.rrc_procedure_guard_time_ms;
}

void rrc_ue_capability_transfer_procedure::operator()(coro_context<async_task<bool>>& ctx)
{
  CORO_BEGIN(ctx);

  if (
#ifdef SRSRAN_USE_ZIG_PROTO
      srsran_proto_zig_rrc_capability_present_action(context.capabilities_list.has_value() ? 1 : 0) != 0
#else
      context.capabilities_list.has_value()
#endif
  ) {
    logger.log_debug("\"{}\" skipped. Capabilities already present", name());
    CORO_EARLY_RETURN(true);
  }

  logger.log_debug("\"{}\" initialized", name());
  // create new transaction for RRCUeCapabilityEnquiry
  transaction = event_mng.transactions.create_transaction(procedure_timeout);

  // send RRC UE Capability Enquiry to UE
  send_rrc_ue_capability_enquiry();

  // Await UE response
  CORO_AWAIT(transaction);

#ifdef SRSRAN_USE_ZIG_PROTO
  const bool has_response = transaction.has_response();
  const bool has_container_list =
      has_response and
      transaction.response().msg.c1().ue_cap_info().crit_exts.ue_cap_info().ue_cap_rat_container_list_present;
  const uint32_t transfer_action =
      srsran_proto_zig_rrc_capability_transfer_response_action(has_response ? 1 : 0, has_container_list ? 1 : 0);
  if (transfer_action == 2) {
    context.capabilities_list.emplace(
        transaction.response().msg.c1().ue_cap_info().crit_exts.ue_cap_info().ue_cap_rat_container_list);
    for (const auto& ue_cap_rat_container :
         transaction.response().msg.c1().ue_cap_info().crit_exts.ue_cap_info().ue_cap_rat_container_list) {
      if (ue_cap_rat_container.rat_type.value == asn1::rrc_nr::rat_type_e::nr) {
        asn1::zig_codec_scope zig_codec_guard_1;
        asn1::cbit_ref            bref{ue_cap_rat_container.ue_cap_rat_container.copy()};
        asn1::rrc_nr::ue_nr_cap_s ue_nr_cap;
        if (ue_nr_cap.unpack(bref) != asn1::SRSASN_SUCCESS) {
          logger.log_error("Error unpacking UE Capabilities");
          continue;
        }

        if (logger.get_basic_logger().debug.enabled()) {
          asn1::json_writer json_writer;
          ue_nr_cap.to_json(json_writer);
          logger.log_debug("UE Capabilities:\n{}", json_writer.to_string().c_str());
        }

      } else {
        logger.log_warning("Unsupported RAT type {}", fmt::underlying(ue_cap_rat_container.rat_type.value));
      }
    }
  }
  if (transfer_action == 0) {
    logger.log_warning("\"{}\" timed out after {}ms", name(), procedure_timeout.count());
  } else {
    procedure_result = context.capabilities_list.has_value();
  }
#else
  if (transaction.has_response()) {
    if (transaction.response().msg.c1().ue_cap_info().crit_exts.ue_cap_info().ue_cap_rat_container_list_present) {
      context.capabilities_list.emplace(
          transaction.response().msg.c1().ue_cap_info().crit_exts.ue_cap_info().ue_cap_rat_container_list);
      for (const auto& ue_cap_rat_container :
           transaction.response().msg.c1().ue_cap_info().crit_exts.ue_cap_info().ue_cap_rat_container_list) {
        if (ue_cap_rat_container.rat_type.value == asn1::rrc_nr::rat_type_e::nr) {
          asn1::zig_codec_scope zig_codec_guard_2;
          asn1::cbit_ref            bref{ue_cap_rat_container.ue_cap_rat_container.copy()};
          asn1::rrc_nr::ue_nr_cap_s ue_nr_cap;
          if (ue_nr_cap.unpack(bref) != asn1::SRSASN_SUCCESS) {
            logger.log_error("Error unpacking UE Capabilities");
            continue;
          }

          if (logger.get_basic_logger().debug.enabled()) {
            asn1::json_writer json_writer;
            ue_nr_cap.to_json(json_writer);
            logger.log_debug("UE Capabilities:\n{}", json_writer.to_string().c_str());
          }

        } else {
          logger.log_warning("Unsupported RAT type {}", fmt::underlying(ue_cap_rat_container.rat_type.value));
        }
      }
    }
    procedure_result = context.capabilities_list.has_value();
  } else {
    logger.log_warning("\"{}\" timed out after {}ms", name(), procedure_timeout.count());
  }
#endif

  logger.log_debug("\"{}\" finalized", name());
  CORO_RETURN(procedure_result);
}

void rrc_ue_capability_transfer_procedure::send_rrc_ue_capability_enquiry()
{
  dl_dcch_msg_s dl_dcch_msg;
  dl_dcch_msg.msg.set_c1().set_ue_cap_enquiry();
  ue_cap_enquiry_s& rrc_ue_cap_enquiry = dl_dcch_msg.msg.c1().set_ue_cap_enquiry();
  fill_asn1_rrc_ue_capability_enquiry(rrc_ue_cap_enquiry, transaction.id(), context.cell.bands);
  rrc_ue.on_new_dl_dcch(srb_id_t::srb1, dl_dcch_msg);
}
