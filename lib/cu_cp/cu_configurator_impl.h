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

#include "ngap_repository.h"
#include "ue_manager/ue_manager_impl.h"
#include "srsran/cu_cp/cu_configurator.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "du_processor/du_processor_repository.h"

namespace srsran {

using namespace srs_cu_cp;

class cu_configurator_impl : public cu_configurator
{
public:
  cu_configurator_impl(srs_cu_cp::mobility_manager_cu_cp_notifier& mobility_notif_,
                       srs_cu_cp::du_processor_repository&         du_db_,
                       srs_cu_cp::ngap_repository&                 ngap_db_,
                       srs_cu_cp::ue_manager&                      ue_mng_) :
    mobility_notif(mobility_notif_), du_db(du_db_), ngap_db(ngap_db_), ue_mng(ue_mng_)
  {
  }

  /// Get UE index for a given tuple of (AMF-UE-NGAP-ID, GUAMI, GNB-CU-UE-F1AP-ID).
  srs_cu_cp::ue_index_t get_ue_index(const srs_cu_cp::amf_ue_id_t& amf_ue_id,
                                     const srs_cu_cp::guami_t&     guami,
                                     const gnb_cu_ue_f1ap_id_t&    gnb_cu_ue_f1ap_id) const override
  {
    auto* ngap = ngap_db.find_ngap(guami.plmn);
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_cu_cp_ptr_missing(ngap != nullptr ? 1 : 0) != 0) {
#else
    if (ngap == nullptr) {
#endif
      return ue_index_t::invalid;
    }
    return ngap->get_ngap_ue_id_translator().get_ue_index(amf_ue_id);
  }

  /// Get index of the DU that has UE with a given GNB-CU-UE-F1AP-ID.
  srs_cu_cp::du_index_t get_du_index(const srs_cu_cp::ue_index_t& ue_index) const override
  {
    auto* ue = ue_mng.find_du_ue(ue_index);
    return ue->get_du_index();
  }

  /// Get DU index for a given NR Cell Global ID.
  srs_cu_cp::du_index_t get_du_index(const nr_cell_global_id_t& nr_cgi) const override
  {
    return du_db.find_du(nr_cgi);
  }

  /// Get PCI for a given NR Cell Global ID.
  pci_t get_pci(const nr_cell_global_id_t& nr_cgi) const override
  {
    du_index_t du_index = du_db.find_du(nr_cgi);
    if (du_index == du_index_t::invalid) {
      return INVALID_PCI;
    }
    return du_db.get_du_processor(du_index).get_context()->find_cell(nr_cgi)->pci;
  }

  async_task<srs_cu_cp::cu_cp_intra_cu_handover_response>
  trigger_handover(const srs_cu_cp::du_index_t&                      source_du_index,
                   const srs_cu_cp::cu_cp_intra_cu_handover_request& handover_req) override
  {
    cu_cp_ue* u = ue_mng.find_du_ue(handover_req.source_ue_index);
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_cu_cp_ptr_missing(u != nullptr ? 1 : 0) != 0) {
#else
    if (not u) {
#endif
      return return_handover_response(false);
    }

    cu_cp_ue_context& ue_ctxt = u->get_ue_context();
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_cu_cp_flag_true(ue_ctxt.reconfiguration_disabled ? 1 : 0) != 0) {
#else
    if (ue_ctxt.reconfiguration_disabled) {
#endif
      return return_handover_response(false);
    }

    ue_ctxt.reconfiguration_disabled = true;

    auto ho_trigger = ([this, handover_req, source_du_index, response = cu_cp_intra_cu_handover_response{}](
                           coro_context<async_task<void>>& ctx) mutable {
      CORO_BEGIN(ctx);
      CORO_AWAIT_VALUE(
          response,
          mobility_notif.on_intra_cu_handover_required(handover_req, source_du_index, handover_req.target_du_index));
      CORO_RETURN();
    });

    if (not u->get_task_sched().schedule_async_task(launch_async(std::move(ho_trigger)))) {
      return return_handover_response(false);
    }

    return return_handover_response(true);
  }

private:
  async_task<srs_cu_cp::cu_cp_intra_cu_handover_response> return_handover_response(bool ack)
  {
    return launch_async([ack](coro_context<async_task<cu_cp_intra_cu_handover_response>>& ctx) {
      CORO_BEGIN(ctx);
      cu_cp_intra_cu_handover_response response;
      response.success = ack;
      CORO_RETURN(response);
    });
  }

  srs_cu_cp::mobility_manager_cu_cp_notifier& mobility_notif;
  srs_cu_cp::du_processor_repository&         du_db;
  srs_cu_cp::ngap_repository&                 ngap_db;
  srs_cu_cp::ue_manager&                      ue_mng;
};

} // namespace srsran
