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

#include "ngap_dl_nas_message_transfer_procedure.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "srsran/ngap/ngap_message.h"

using namespace srsran;
using namespace srsran::srs_cu_cp;
using namespace asn1::ngap;

ngap_dl_nas_message_transfer_procedure::ngap_dl_nas_message_transfer_procedure(
    const ngap_dl_nas_transport_message&         msg_,
    ngap_rrc_ue_notifier&                        rrc_ue_notifier_,
    ngap_ue_radio_capability_management_handler& ngap_handler_,
    ngap_ue_logger&                              logger_) :
  msg(msg_), rrc_ue_notifier(rrc_ue_notifier_), ngap_handler(ngap_handler_), logger(logger_)
{
}

void ngap_dl_nas_message_transfer_procedure::operator()(coro_context<async_task<void>>& ctx)
{
  CORO_BEGIN(ctx);

  logger.log_debug("\"{}\" initialized", name());

  send_pdu_to_rrc_ue();

#ifdef SRSRAN_USE_ZIG_RAN
  if (srsran_ran_zig_proto_flag_true(msg.ue_cap_info_request ? 1 : 0) != 0) {
#else
  if (msg.ue_cap_info_request) {
#endif
    // Trigger UE Radio Capability Info Indication
    logger.log_info("UE Radio Capability Information requested");
    send_ue_radio_capability_info_indication();
  }

  logger.log_debug("\"{}\" finalized", name());

  CORO_RETURN();
}

void ngap_dl_nas_message_transfer_procedure::send_pdu_to_rrc_ue()
{
  rrc_ue_notifier.on_new_pdu(std::move(msg.nas_pdu));
}

void ngap_dl_nas_message_transfer_procedure::send_ue_radio_capability_info_indication()
{
  ngap_ue_radio_capability_info_indication ue_radio_cap_info_indication;
  ue_radio_cap_info_indication.ue_index                  = msg.ue_index;
  ue_radio_cap_info_indication.ue_cap_rat_container_list = rrc_ue_notifier.on_ue_radio_access_cap_info_required();
  // Only transmit UE Radio Capability Info Indication if UE Capabilities are available
#ifdef SRSRAN_USE_ZIG_RAN
  if (srsran_ran_zig_proto_container_nonempty(
          static_cast<uint32_t>(ue_radio_cap_info_indication.ue_cap_rat_container_list.length())) != 0) {
#else
  if (!ue_radio_cap_info_indication.ue_cap_rat_container_list.empty()) {
#endif
    ngap_handler.handle_tx_ue_radio_capability_info_indication_required(ue_radio_cap_info_indication);
  }
}
