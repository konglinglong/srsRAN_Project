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

#include "../ue_manager/ue_manager_impl.h"
#include "srsran/f1ap/cu_cp/f1ap_cu_configuration_update.h"
#include <unordered_set>
#include "../du_processor/du_processor_repository.h"
#include "srsran/ran/cause/ngap_cause.h"
#include "srsran/ran/plmn_identity.h"
#include "srsran/support/async/async_timer.h"
#include "srsran/support/async/coroutine.h"
#include "fmt/ranges.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {
namespace srs_cu_cp {

/// \brief Handles the activation of the cell.
class cell_activation_routine
{
public:
  cell_activation_routine(const cu_cp_configuration&        cu_cp_cfg_,
                          const std::vector<plmn_identity>& plmns_,
                          du_processor_repository&          du_db_,
                          srslog::basic_logger&             logger_) :
    cu_cp_cfg(cu_cp_cfg_), plmns(plmns_), du_db(du_db_), logger(logger_)
  {
  }
  ~cell_activation_routine() = default;

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
    logger.info("\"{}\" started...", name());

    du_indexes = du_db.get_du_processor_indexes();
    for (du_idx_it = du_indexes.begin(); du_idx_it != du_indexes.end(); ++du_idx_it) {
      du_proc = du_db.find_du_processor(*du_idx_it);
      if (du_proc == nullptr) {
        logger.warning("DU processor not found for index {}", *du_idx_it);
        continue;
      }

      if (!generate_gnb_cu_configuration_update()) {
        logger.warning("Failed to generate gNB-CU configuration update for du={}", *du_idx_it);
        continue;
      }

      CORO_AWAIT_VALUE(f1ap_cu_cfg_update_response, du_proc->handle_configuration_update(f1ap_cu_cfg_update));
      if (!f1ap_cu_cfg_update_response.success) {
        logger.info("Configuration update for du={} failed. Cause: {}",
                    *du_idx_it,
                    f1ap_cu_cfg_update_response.cause.value());
        routine_success = false;
      }
    }

    if (routine_success) {
      logger.info("\"{}\" finished successfully", name());
    } else {
      logger.info("\"{}\" failed", name());
    }

    CORO_RETURN();
  }

  static const char* name() { return "Cell Activation Routine"; }

  void get_plmns_to_activate(const du_cell_configuration& cell_cfg)
  {
    std::set<plmn_identity> new_plmns(plmns.begin(), plmns.end());
    for (const auto& deactivated_plmn : cell_cfg.deactivated_plmns) {
      if (new_plmns.count(deactivated_plmn)) {
        plmns_to_activate.insert(deactivated_plmn);
      }
    }
  }

  bool generate_gnb_cu_configuration_update()
  {
    const du_configuration_context* du_ctxt = du_proc->get_context();
    if (du_ctxt == nullptr) {
      logger.warning("DU context not found for index {}", *du_idx_it);
      return false;
    }

    f1ap_cu_cfg_update = {};

    for (const auto& deactivated_cell : du_ctxt->deactivated_cells) {
      get_plmns_to_activate(deactivated_cell);

      if (
#ifdef SRSRAN_USE_ZIG_PROTO
          srsran_proto_zig_cu_cp_cell_activation_action(static_cast<uint32_t>(plmns_to_activate.size())) == 0
#else
          plmns_to_activate.empty()
#endif
      ) {
        continue;
      }

      f1ap_cu_cfg_update.cells_to_be_activated_list.push_back(
          {deactivated_cell.cgi,
           deactivated_cell.pci,
           std::vector<plmn_identity>(plmns_to_activate.begin(), plmns_to_activate.end())});
    }

    f1ap_cu_cfg_update.gnb_cu_name = cu_cp_cfg.node.ran_node_name;

    return true;
  }

private:
  const cu_cp_configuration&       cu_cp_cfg;
  const std::vector<plmn_identity> plmns;
  du_processor_repository&         du_db;
  srslog::basic_logger&            logger;

  // (Sub-)Routine requests.
  f1ap_gnb_cu_configuration_update f1ap_cu_cfg_update;

  // (Sub-)Routine results.
  f1ap_gnb_cu_configuration_update_response f1ap_cu_cfg_update_response;
  bool                                      routine_success = true;

  std::unordered_set<plmn_identity> plmns_to_activate;
  std::vector<du_index_t>           du_indexes;
  std::vector<du_index_t>::iterator du_idx_it;
  du_processor*                     du_proc = nullptr;
};

} // namespace srs_cu_cp
} // namespace srsran
