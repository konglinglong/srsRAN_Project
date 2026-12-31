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

#include "srsran/scheduler/scheduler_factory.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif
#include "scheduler_impl.h"

using namespace srsran;

std::unique_ptr<mac_scheduler> srsran::create_scheduler(const scheduler_config& sched_cfg)
{
#ifdef SRSRAN_USE_ZIG_MAC
  if (srsran_mac_zig_p4_scheduler_factory_enabled() == 0) {
    return nullptr;
  }
#endif
  return std::make_unique<scheduler_impl>(sched_cfg);
}
