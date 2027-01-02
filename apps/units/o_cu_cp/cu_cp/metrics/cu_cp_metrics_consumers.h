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

#include "apps/services/metrics/metrics_consumer.h"
#include "apps/units/o_cu_cp/cu_cp/metrics/consumers/ngap_metrics_consumers.h"
#include "apps/units/o_cu_cp/cu_cp/metrics/consumers/rrc_metrics_consumers.h"
#include "srsran/srslog/log_channel.h"
#include "srsran/support/srsran_assert.h"
#include "apps/helpers/metrics/json_generators/cu_cp/cu_cp_json_helper.h"
#include "cu_cp_metrics.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srsran {

/// Consumer for the json CU-CP metrics.
class cu_cp_metrics_consumer_json : public app_services::metrics_consumer
{
public:
  explicit cu_cp_metrics_consumer_json(srslog::log_channel& log_chan_) : log_chan(log_chan_) {}

  // See interface for documentation.
  void handle_metric(const app_services::metrics_set& metric) override
  {
    const cu_cp_metrics_report& cp_metrics = static_cast<const cu_cp_metrics_impl&>(metric).get_metrics();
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

private:
  srslog::log_channel& log_chan;
};

/// Consumer for the log CU-CP metrics.
class cu_cp_metrics_consumer_log : public app_services::metrics_consumer
{
public:
  explicit cu_cp_metrics_consumer_log(srslog::log_channel& log_chan_) :
    ngap_consumer(log_chan_), rrc_consumer(log_chan_)
  {
  }

  // See interface for documentation.
  void handle_metric(const app_services::metrics_set& metric) override
  {
    const cu_cp_metrics_report& cp_metrics = static_cast<const cu_cp_metrics_impl&>(metric).get_metrics();
    ngap_consumer.handle_metric(cp_metrics.ngaps, cp_metrics.mobility);
    rrc_consumer.handle_metric(cp_metrics.dus, cp_metrics.mobility);
  }

private:
  ngap_metrics_consumer_log ngap_consumer;
  rrc_metrics_consumer_log  rrc_consumer;
};

} // namespace srsran
