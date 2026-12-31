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

#include "cu_cp_metrics_consumers.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif
#include "apps/helpers/metrics/json_generators/cu_cp/cu_cp_json_helper.h"
#include "cu_cp_metrics.h"

using namespace srsran;

void cu_cp_metrics_consumer_json::handle_metric(const app_services::metrics_set& metric)
{
  const cu_cp_metrics_report& cp_metrics = static_cast<const cu_cp_metrics_impl&>(metric).get_metrics();

  // Only log if there is data.
#ifdef SRSRAN_USE_ZIG_APPS
  if (srsran_apps_zig_p5_bool_identity(static_cast<double>((cp_metrics.dus.empty() && cp_metrics.ngaps.empty()) ? 1 : 0)) != 0) {
#else
  if (cp_metrics.dus.empty() && cp_metrics.ngaps.empty()) {
#endif
    return;
  }

  log_chan("{}", app_helpers::json_generators::generate_string(cp_metrics, 2));

  log_chan.enabled();
}

void cu_cp_metrics_consumer_log::handle_metric(const app_services::metrics_set& metric)
{
  const cu_cp_metrics_report& cp_metrics = static_cast<const cu_cp_metrics_impl&>(metric).get_metrics();

  ngap_consumer.handle_metric(cp_metrics.ngaps, cp_metrics.mobility);
  rrc_consumer.handle_metric(cp_metrics.dus, cp_metrics.mobility);
}
