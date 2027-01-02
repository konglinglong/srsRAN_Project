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

#include "srsran/support/async/async_task.h"
#include "srsran/support/async/coroutine.h"
#include "../ue_context/f1ap_cu_ue_context.h"
#include <algorithm>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {
namespace srs_cu_cp {

class f1ap_du_processor_notifier;
class f1ap_ue_context_list;

/// Procedure called during the shutdown of the F1AP to clear up existing transactions.
class f1ap_stop_procedure
{
public:
  f1ap_stop_procedure(f1ap_du_processor_notifier& cu_cp_notifier_, f1ap_ue_context_list& ue_ctxt_list_) :
    cu_cp_notifier(cu_cp_notifier_), ue_ctxt_list(ue_ctxt_list_)
  {
  }

  void operator()(coro_context<async_task<void>>& ctx)
  {
    CORO_BEGIN(ctx);
#ifdef SRSRAN_USE_ZIG_PROTO
    if (srsran_proto_zig_f1ap_transaction_loss_needed(static_cast<uint32_t>(ue_ctxt_list.size())) != 0) {
#else
    if (ue_ctxt_list.size() > 0) {
#endif
      CORO_AWAIT(handle_transaction_info_loss());
    }
    CORO_RETURN();
  }

private:
  async_task<void> handle_transaction_info_loss()
  {
    ue_transaction_info_loss_event ev;
    ev.ues_lost.reserve(ue_ctxt_list.size());
    for (auto& ue : ue_ctxt_list) {
      ev.ues_lost.push_back(ue.second.ue_ids.ue_index);
    }
    for (ue_index_t ue_idx : ev.ues_lost) {
      auto* u = ue_ctxt_list.find(ue_idx);
      if (u != nullptr) {
        u->ev_mng.cancel_all();
      }
    }
    ev.ues_lost.erase(std::remove_if(ev.ues_lost.begin(),
                                     ev.ues_lost.end(),
                                     [this](ue_index_t ue_idx) { return ue_ctxt_list.find(ue_idx) == nullptr; }),
                      ev.ues_lost.end());
    return cu_cp_notifier.on_transaction_info_loss(std::move(ev));
  }

  f1ap_du_processor_notifier& cu_cp_notifier;
  f1ap_ue_context_list&       ue_ctxt_list;
};

} // namespace srs_cu_cp
} // namespace srsran
