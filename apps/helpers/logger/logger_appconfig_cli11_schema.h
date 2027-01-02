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
#include "logger_appconfig.h"
#include "logger_appconfig_cli11_utils.h"
#include "srsran/support/cli11_utils.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srsran {

struct logger_appconfig;

/// Configures the given CLI11 application with the logger application configuration schema.
inline void configure_cli11_with_logger_appconfig_schema(CLI::App& app, logger_appconfig& config)
{
  CLI::App* log_subcmd = add_subcommand(app, "log", "Logging configuration")->configurable();
  auto&     log_params = config;
  auto      config_level_check = [](const std::string& value) -> std::string {
    if (auto level = srslog::str_to_basic_level(value); !level.has_value() ||
                                                        level.value() == srslog::basic_levels::error ||
                                                        level.value() == srslog::basic_levels::warning) {
      return "Log level value not supported. Accepted values [none,info,debug]";
    }
    return {};
  };
  log_subcmd->add_option("--filename", log_params.filename, "Log file output path")->capture_default_str();
  app_helpers::add_log_option(
      *log_subcmd, log_params.all_level, "--all_level", "Default log level for PHY, MAC, RLC, PDCP, RRC, SDAP, NGAP and GTPU");
  app_helpers::add_log_option(*log_subcmd, log_params.lib_level, "--lib_level", "Generic log level ");
  app_helpers::add_log_option(*log_subcmd, log_params.e2ap_level, " --e2ap_level", "E2AP log level");
  add_option_function<std::string>(
      *log_subcmd, " --config_level", app_helpers::capture_log_level_function(log_params.config_level), "Config log level")
      ->default_str(srslog::basic_level_to_string(log_params.config_level))
      ->check(config_level_check);
  add_option(*log_subcmd,
             "--hex_max_size",
             log_params.hex_max_size,
             "Maximum number of bytes to print in hex (zero for no hex dumps, -1 for unlimited bytes)")
      ->capture_default_str()
      ->check(CLI::Range(-1, 1024));
  log_subcmd->callback([&, log_subcmd]() {
#ifdef SRSRAN_USE_ZIG_APPS
    if (srsran_apps_zig_p5_bool_identity(static_cast<double>((log_subcmd->count("--all_level") == 0 || log_params.all_level == srslog::basic_levels::warning) ? 1 : 0)) != 0) {
#else
    if (log_subcmd->count("--all_level") == 0 || log_params.all_level == srslog::basic_levels::warning) {
#endif
      return;
    }
    const auto options = log_subcmd->get_options();
    for (auto* option : options) {
      if (option->check_name("--all_level") || option->get_single_name().find("level") == std::string::npos) {
        continue;
      }
      if (option->count()) {
        continue;
      }
      if (option->check_name("--config_level")) {
        if (log_params.all_level == srslog::basic_levels::error) {
          option->default_val<std::string>("none");
          continue;
        }
      }
      if (option->check_name("--lib_level")) {
        continue;
      }
      option->default_val<std::string>(srslog::basic_level_to_string(log_params.all_level));
    }
  });
}

} // namespace srsran
