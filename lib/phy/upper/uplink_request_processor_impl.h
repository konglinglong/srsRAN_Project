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

#include "srsran/phy/support/prach_buffer.h"
#include "srsran/phy/support/shared_prach_buffer.h"
#include "srsran/phy/upper/uplink_request_processor.h"
#include "srsran/srslog/logger.h"
#include "srsran/support/memory_pool/bounded_object_pool.h"
#include "srsran/phy/support/shared_resource_grid.h"
#include "srsran/phy/upper/upper_phy_rx_symbol_request_notifier.h"
#include "srsran/srslog/srslog.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

class upper_phy_rx_symbol_request_notifier;
class shared_resource_grid;

/// \brief Implementation of the uplink request processor interface.
///
/// This implementation processes uplink data requests according to the following steps.
///     1. It resolves all the dependencies.
///     2. It calls a method from the internal upper_phy_rx_symbol_request_notifier object. This will produce and notify
///        an event that requests the capture of slot symbol data.
class uplink_request_processor_impl : public uplink_request_processor
{
public:
  uplink_request_processor_impl(upper_phy_rx_symbol_request_notifier&       rx_symbol_request_notifier_,
                                std::vector<std::unique_ptr<prach_buffer>>& prach_buffers,
                                srslog::basic_logger&                       logger_) :
    rx_symbol_request_notifier(rx_symbol_request_notifier_), prach_pool(prach_buffers), logger(logger_)
  {
  }

  // See interface for documentation.
  void process_prach_request(const prach_buffer_context& context) override
  {
    auto buffer = prach_pool.get();
#ifdef SRSRAN_USE_ZIG_PHY
    if (srsran_phy_zig_p4_bool_identity(static_cast<double>((!buffer) ? 1 : 0)) != 0) {
#else
    if (!buffer) {
#endif
      logger.warning("PRACH buffer pool depleted. Ignoring PRACH request");
      return;
    }
    rx_symbol_request_notifier.on_prach_capture_request(context, std::move(buffer));
  }

  // See interface for documentation.
  void process_uplink_slot_request(const resource_grid_context& context, const shared_resource_grid& grid) override
  {
    rx_symbol_request_notifier.on_uplink_slot_request(context, grid);
  }

private:
  /// Symbol request notifier.
  upper_phy_rx_symbol_request_notifier& rx_symbol_request_notifier;
  /// PRACH buffer pool.
  prach_buffer_pool     prach_pool;
  srslog::basic_logger& logger;
};

} // namespace srsran
