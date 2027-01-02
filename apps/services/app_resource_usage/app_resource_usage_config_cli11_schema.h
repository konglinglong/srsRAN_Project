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

#include "CLI/CLI11.hpp"
#include "app_resource_usage_config.h"
#include "apps/helpers/metrics/metrics_config_cli11_schema.h"
#include "srsran/support/cli11_utils.h"

namespace srsran {
namespace app_services {

struct app_resource_usage_config;

/// Configures the given CLI11 application with the application resource usage configuration schema.
inline void configure_cli11_with_app_resource_usage_config_schema(CLI::App& app, app_resource_usage_config& config)
{
  CLI::App* metrics_subcmd = add_subcommand(app, "metrics", "Metrics configuration")->configurable();
  auto* layers_subcmd = add_subcommand(*metrics_subcmd, "layers", "Layer basis metrics configuration")->configurable();
  add_option(*layers_subcmd, "--enable_app_usage", config.enable_app_usage, "Enable application usage metrics")
      ->capture_default_str();
  app_helpers::configure_cli11_with_metrics_appconfig_schema(app, config.metrics_consumers_cfg);
}

} // namespace app_services
} // namespace srsran
