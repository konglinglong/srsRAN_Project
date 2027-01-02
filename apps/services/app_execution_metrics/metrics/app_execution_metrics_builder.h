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

#include "apps/services/metrics/metrics_config.h"
#include "app_execution_metrics_consumer.h"
#include "app_execution_metrics_producer.h"
#include "apps/helpers/metrics/metrics_config.h"
#include "apps/helpers/metrics/metrics_helpers.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srsran {

class executor_metrics_notifier;

namespace app_helpers {
struct metrics_config;
}

namespace app_services {
class metrics_notifier;
}

///\brief Builds the application execution metrics configuration.
///
/// \param metrics[out]    - Application metrics configuration of the executor metrics service.
/// \param notifier[in]    - Application metrics notifier interface.
/// \param metrics_cfg[in] - Common metrics configuration.
///
/// \return reference to the executor metrics notifier.
inline executor_metrics_notifier& build_app_execution_metrics_config(app_services::metrics_config&      exec_metric_cfg,
                                                                     app_services::metrics_notifier&    notifier,
                                                                     const app_helpers::metrics_config& metrics_cfg)
{
  auto                       producer  = std::make_unique<app_execution_metrics_producer_impl>(notifier);
  executor_metrics_notifier& out_value = *producer;
  exec_metric_cfg.callback    = producer->get_callback();
  exec_metric_cfg.metric_name = executor_metrics_properties_impl().name();
  exec_metric_cfg.producers.push_back(std::move(producer));
#ifdef SRSRAN_USE_ZIG_APPS
  if (srsran_apps_zig_p5_bool_identity(static_cast<double>((metrics_cfg.enable_log_metrics) ? 1 : 0)) != 0) {
#else
  if (metrics_cfg.enable_log_metrics) {
#endif
    exec_metric_cfg.consumers.push_back(
        std::make_unique<app_execution_metrics_consumer_log>(app_helpers::fetch_logger_metrics_log_channel()));
  }
  if (metrics_cfg.enable_json_metrics) {
    exec_metric_cfg.consumers.push_back(
        std::make_unique<app_execution_metrics_consumer_json>(app_helpers::fetch_json_metrics_log_channel()));
  }
  return out_value;
}

} // namespace srsran
