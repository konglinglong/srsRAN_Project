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

#include "../ngap_repository.h"
#include "amf_connection_manager.h"
#include "cu_cp_ue_admission_controller.h"
#include "cu_up_connection_manager.h"
#include "du_connection_manager.h"
#include "node_connection_notifier.h"
#include "srsran/cu_cp/common_task_scheduler.h"
#include "srsran/cu_cp/cu_cp_configuration.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "srsran/ran/plmn_identity.h"

namespace srsran {
namespace srs_cu_cp {

class cu_up_processor_repository;
class ue_manager;

/// \brief Entity responsible for managing the CU-CP connections to remote nodes and determining whether the CU-CP
/// is in a state to accept new connections.
///
/// In particular, this class is responsible for:
/// - triggering an AMF connection and tracking the status of the connection;
/// - determining whether a new DU setup request should be accepted based on the status of other remote node
/// connections;
/// - determining whether new UEs should be accepted depending on the status of the CU-CP remote connections.
class cu_cp_controller : public cu_cp_ue_admission_controller
{
public:
  cu_cp_controller(const cu_cp_configuration&      config_,
                   cu_cp_amf_reconnection_handler& cu_cp_notifier,
                   common_task_scheduler&          common_task_sched_,
                   ngap_repository&                ngaps_,
                   cu_up_processor_repository&     cu_ups_,
                   du_processor_repository&        dus_,
                   task_executor&                  ctrl_exec_) :
    cfg(config_),
    ctrl_exec(ctrl_exec_),
    logger(srslog::fetch_basic_logger("CU-CP")),
    amf_mng(ngaps_, cu_cp_notifier, *cfg.services.timers, ctrl_exec_, common_task_sched_),
    du_mng(cfg.admission.max_nof_dus, dus_, ctrl_exec, common_task_sched_),
    cu_up_mng(cfg.admission.max_nof_cu_ups, cu_ups_, ctrl_exec, common_task_sched_)
  {
  }

  void stop()
  {
    {
      std::lock_guard<std::mutex> lock(mutex);
#ifdef SRSRAN_USE_ZIG_RAN
      if (srsran_ran_zig_cu_cp_flag_false(running ? 1 : 0) != 0) {
#else
      if (not running) {
#endif
        return;
      }
    }

    du_mng.stop();
    cu_up_mng.stop();
    amf_mng.stop();
  }

  amf_connection_manager& amf_connection_handler() { return amf_mng; }

  bool handle_du_setup_request(du_index_t du_idx, const std::set<plmn_identity>& plmn_ids)
  {
    bool success = false;
    for (const auto& plmn : plmn_ids) {
      if (amf_mng.is_amf_connected(plmn)) {
        success = true;
      } else {
        logger.debug("No AMF for PLMN={} is connected", plmn);
      }
    }
    return success;
  }

  /// \brief Determines whether the CU-CP should accept new UE connections.
  bool request_ue_setup() const override
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_cu_cp_list_empty(static_cast<uint32_t>(amf_mng.nof_amfs())) != 0) {
#else
    if (amf_mng.nof_amfs() == 0) {
#endif
      return false;
    }

#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_cu_cp_list_empty(static_cast<uint32_t>(cu_up_mng.nof_cu_ups())) != 0) {
#else
    if (cu_up_mng.nof_cu_ups() == 0) {
#endif
      return false;
    }

    return true;
  }

  /// \brief Determines whether the CU-CP should accept a new UE connection based on its PLMN.
  bool is_supported_plmn(const plmn_identity& plmn) const { return amf_mng.is_amf_connected(plmn); }

  cu_cp_f1c_handler& get_f1c_handler() { return du_mng; }
  cu_cp_e1_handler&  get_e1_handler() { return cu_up_mng; }

private:
  const cu_cp_configuration& cfg;
  task_executor&             ctrl_exec;
  srslog::basic_logger&      logger;

  amf_connection_manager   amf_mng;
  du_connection_manager    du_mng;
  cu_up_connection_manager cu_up_mng;

  std::mutex mutex;
  bool       running = true;
};

} // namespace srs_cu_cp
} // namespace srsran
