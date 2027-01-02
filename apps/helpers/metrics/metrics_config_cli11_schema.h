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
#include "metrics_config.h"
#include "srsran/support/cli11_utils.h"

namespace srsran {
namespace app_helpers {

struct metrics_config;

/// Configures the given CLI11 application with the metrics logger application configuration schema.
inline void configure_cli11_with_metrics_appconfig_schema(CLI::App& app, metrics_config& config)
{
  CLI::App* log_subcmd = add_subcommand(app, "metrics", "Metrics configuration")->configurable();
  add_option(*log_subcmd, "--enable_json", config.enable_json_metrics, "Enable JSON metrics reporting")
      ->always_capture_default();
  add_option(*log_subcmd, "--enable_log", config.enable_log_metrics, "Enable log metrics reporting")
      ->always_capture_default();
  add_option(*log_subcmd, "--enable_verbose", config.enable_verbose, "Enable extended detail metrics reporting")
      ->always_capture_default();
}

} // namespace app_helpers
} // namespace srsran
