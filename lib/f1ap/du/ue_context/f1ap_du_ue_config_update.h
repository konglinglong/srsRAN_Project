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

#include "../f1ap_du_context.h"
#include "f1ap_du_ue_manager.h"
#include "srsran/f1ap/du/f1ap_du_ue_config.h"
#include "f1ap_du_ue.h"
#include "../f1ap_du_metrics_collector_impl.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {
namespace srs_du {

class f1ap_metrics_collector_impl;

/// \brief Creates a new UE in the F1AP, on request by DU management plane.
/// \return Result of the F1 UE creation that contains the outcome (success/failure) and list of created F1c bearers.
inline f1ap_ue_creation_response create_f1ap_ue(const f1ap_ue_creation_request& req,
                                                f1ap_du_ue_manager&             ues,
                                                const f1ap_du_context&          du_ctx,
                                                f1ap_event_manager&             ev_mng,
                                                f1ap_metrics_collector_impl&    metrics)
{
  f1ap_du_ue& u                        = ues.add_ue(req.ue_index);
  u.context.rnti                       = req.c_rnti;
  u.context.sp_cell_index              = req.pcell_index;
  const f1ap_du_cell_context& ue_pcell = du_ctx.served_cells[req.pcell_index];
  for (const f1c_bearer_to_addmod& srb : req.f1c_bearers_to_add) {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_proto_srb0_check(srb.srb_id == srb_id_t::srb0 ? 1 : 0) != 0) {
#else
    if (srb.srb_id == srb_id_t::srb0) {
#endif
      u.bearers.add_srb0_f1c_bearer(*srb.rx_sdu_notifier, ue_pcell.nr_cgi, req.du_cu_rrc_container, ev_mng);
    } else {
      u.bearers.add_f1c_bearer(srb.srb_id, *srb.rx_sdu_notifier);
    }
  }
  metrics.on_ue_creation(req.ue_index, u.context.gnb_du_ue_f1ap_id);
  f1ap_ue_creation_response resp{};
  resp.result = true;
  for (const f1c_bearer_to_addmod& srb : req.f1c_bearers_to_add) {
    resp.f1c_bearers_added.push_back(u.bearers.find_srb(srb.srb_id));
  }
  return resp;
}

/// \brief Update existing UE configuration on request by DU management plane.
inline f1ap_ue_configuration_response update_f1ap_ue_config(const f1ap_ue_configuration_request& req,
                                                            f1ap_du_ue_manager&                  ues)
{
  f1ap_du_ue& u = ues[req.ue_index];
  for (const f1c_bearer_to_addmod& srb : req.f1c_bearers_to_add) {
    u.bearers.add_f1c_bearer(srb.srb_id, *srb.rx_sdu_notifier);
  }
  f1ap_ue_configuration_response resp;
  for (const f1c_bearer_to_addmod& srb : req.f1c_bearers_to_add) {
    resp.f1c_bearers_added.emplace_back();
    resp.f1c_bearers_added.back().srb_id = srb.srb_id;
    resp.f1c_bearers_added.back().bearer = u.bearers.find_srb(srb.srb_id);
  }
  return resp;
}

} // namespace srs_du
} // namespace srsran
