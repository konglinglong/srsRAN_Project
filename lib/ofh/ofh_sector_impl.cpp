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

#include "ofh_sector_impl.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_RAN
namespace {
[[maybe_unused]] const uint32_t srsran_ran_p7_anchor_value = srsran_ran_zig_p7_anchor();
} // namespace
#endif

using namespace srsran;
using namespace ofh;

receiver& sector_impl::get_receiver()
{
  return *ofh_receiver;
}

transmitter& sector_impl::get_transmitter()
{
  return *ofh_transmitter;
}

operation_controller& sector_impl::get_operation_controller()
{
  return ofh_sector_controller;
}

metrics_collector* sector_impl::get_metrics_collector()
{
  return ofh_metrics_collector.disabled() ? nullptr : &ofh_metrics_collector;
}
