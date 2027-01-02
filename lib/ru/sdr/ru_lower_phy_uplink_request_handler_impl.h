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

#include "srsran/ru/ru_uplink_plane.h"
#include "srsran/phy/lower/lower_phy_uplink_request_handler.h"
#include "srsran/phy/support/prach_buffer_context.h"
#include "srsran/phy/support/resource_grid_context.h"
#include "srsran/phy/support/shared_resource_grid.h"
#include "srsran/support/error_handling.h"
#include <vector>

namespace srsran {

class lower_phy_uplink_request_handler;
class shared_resource_grid;

/// Radio Unit to lower physical layer uplink request handler implementation.
class ru_lower_phy_uplink_request_handler_impl : public ru_uplink_plane_handler
{
public:
  explicit ru_lower_phy_uplink_request_handler_impl(std::vector<lower_phy_uplink_request_handler*> handlers_) :
    handlers(std::move(handlers_))
  {
  }

  // See interface for documentation.
  void handle_prach_occasion(const prach_buffer_context& context, shared_prach_buffer buffer) override
  {
    srsran_assert(context.sector < handlers.size(), "Invalid sector {}", context.sector);
    handlers[context.sector]->request_prach_window(context, std::move(buffer));
  }

  // See interface for documentation.
  void handle_new_uplink_slot(const resource_grid_context& context, const shared_resource_grid& grid) override
  {
    srsran_assert(context.sector < handlers.size(), "Invalid sector {}", context.sector);
    handlers[context.sector]->request_uplink_slot(context, grid);
  }

private:
  std::vector<lower_phy_uplink_request_handler*> handlers;
};

} // namespace srsran
