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

#include "split6_flexible_o_du_low_metrics_producer.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif
#include "split6_flexible_o_du_low_app_service_metrics.h"
#include "split6_flexible_o_du_low_metrics.h"
#ifdef SRSRAN_USE_ZIG_APPS
namespace {
[[maybe_unused]] const uint32_t srsran_apps_p5_anchor_value = srsran_apps_zig_p5_anchor();
} // namespace
#endif

using namespace srsran;

void split6_o_du_low_metrics_producer_impl::on_new_metrics(const split6_flexible_o_du_low_metrics& metrics)
{
  notifier.on_new_metric(split6_flexible_o_du_low_app_service_metrics_impl(metrics));
}
