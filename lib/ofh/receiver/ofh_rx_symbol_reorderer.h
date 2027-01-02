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

#include "../support/uplink_notified_grid_symbol_repository.h"
#include "srsran/ofh/ofh_uplane_rx_symbol_notifier.h"
#include "srsran/phy/support/shared_resource_grid.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include <memory>

namespace srsran {
namespace ofh {

/// \brief Received symbol reorderer.
///
/// This object is a decorator that receives symbols out of order and notifies them to the configured notifier in
/// ascending order.
class rx_symbol_reorderer : public uplane_rx_symbol_notifier
{
  uplane_rx_symbol_notifier&                              notifier;
  std::shared_ptr<uplink_notified_grid_symbol_repository> uplink_symbol_repo;

public:
  rx_symbol_reorderer(uplane_rx_symbol_notifier&                              notifier_,
                      std::shared_ptr<uplink_notified_grid_symbol_repository> uplink_symbol_repo_) :
    notifier(notifier_), uplink_symbol_repo(uplink_symbol_repo_)
  {
    srsran_assert(uplink_symbol_repo, "Invalid notified uplink grid symbol repository");
  }

  // See interface for documentation.
  void on_new_uplink_symbol(const uplane_rx_symbol_context& context, shared_resource_grid grid, bool is_valid) override
  {
    std::optional<uplink_notified_grid_symbol_repository::results> symbols =
        uplink_symbol_repo->update_rx_symbol_and_compute_symbols_to_notify(context.slot, context.symbol, is_valid);
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_p7_bool_identity(static_cast<double>((!symbols) ? 1 : 0)) != 0) {
#else
    if (!symbols) {
#endif
      return;
    }
    for (unsigned i = symbols->symbols.start(), e = symbols->symbols.stop(); i != e; ++i) {
      uplane_rx_symbol_context new_context = context;
      new_context.symbol                   = i;
      notifier.on_new_uplink_symbol(new_context, grid.copy(), symbols->valid_symbols.test(i));
    }
  }

  // See interface for documentation.
  void on_new_prach_window_data(const prach_buffer_context& context, shared_prach_buffer buffer) override
  {
    // PRACH notifies all symbols at once, no need to reorder.
    notifier.on_new_prach_window_data(context, std::move(buffer));
  }
};

} // namespace ofh
} // namespace srsran
