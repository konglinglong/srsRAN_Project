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

#include "../support/prach_context_repository.h"
#include "srsran/ofh/ofh_uplane_rx_symbol_notifier.h"
#include "srsran/srslog/logger.h"
#include "srsran/support/compiler.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {
namespace ofh {

/// Open Fronthaul User-Plane PRACH data flow notifier.
class uplane_prach_data_flow_notifier
{
public:
  uplane_prach_data_flow_notifier(srslog::basic_logger&                      logger_,
                                  std::shared_ptr<prach_context_repository>  prach_context_repo_,
                                  std::shared_ptr<uplane_rx_symbol_notifier> notifier_) :
    logger(logger_), prach_context_repo(std::move(prach_context_repo_)), notifier(std::move(notifier_))
  {
    srsran_assert(prach_context_repo, "Invalid PRACH context repository");
    srsran_assert(notifier, "Invalid notifier pointer");
  }

  /// Notifies the prach for the given slot.
  void notify_prach(slot_point slot)
  {
    expected<prach_context::prach_context_information> context =
        prach_context_repo->try_popping_complete_prach_buffer(slot);
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_p7_bool_identity(static_cast<double>((!context) ? 1 : 0)) != 0) {
#else
    if (!context) {
#endif
      return;
    }
    const auto& ctx_value = context->context;
    notifier->on_new_prach_window_data(ctx_value, std::move(context->buffer));
    if (SRSRAN_UNLIKELY(logger.debug.enabled())) {
      logger.debug("Notifying PRACH in slot '{}' for sector#{}", ctx_value.slot, ctx_value.sector);
    }
  }

private:
  srslog::basic_logger&                      logger;
  std::shared_ptr<prach_context_repository>  prach_context_repo;
  std::shared_ptr<uplane_rx_symbol_notifier> notifier;
};

} // namespace ofh
} // namespace srsran
