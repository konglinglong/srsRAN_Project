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
#include "metrics_appconfig.h"
#include "srsran/support/cli11_utils.h"

namespace srsran {
namespace app_services {

struct metrics_appconfig;

/// Configures the given CLI11 application with the metrics logger application configuration schema.
inline void configure_cli11_with_metrics_appconfig_schema(CLI::App& app, metrics_appconfig& config)
{
  CLI::App* metircs_subcmd = add_subcommand(app, "metrics", "Metrics configuration")->configurable();
  auto* periodicity_subcmd = add_subcommand(*metircs_subcmd, "periodicity", "Metrics periodicity configuration")->configurable();
  add_option(*periodicity_subcmd,
             "--app_usage_report_period",
             config.app_usage_report_period,
             "Application resource usage metrics report period (in milliseconds)")
      ->capture_default_str();
}

} // namespace app_services
} // namespace srsran
