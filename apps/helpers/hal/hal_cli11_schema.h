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
#include "hal_appconfig.h"
#include "srsran/support/cli11_utils.h"

namespace srsran {

struct hal_appconfig;

/// Configures the given CLI11 application with the HAL application configuration schema.
inline void configure_cli11_with_hal_appconfig_schema(CLI::App& app, hal_appconfig& config)
{
  CLI::App* hal_subcmd = add_subcommand(app, "hal", "HAL configuration")->configurable();
  add_option(*hal_subcmd, "--eal_args", config.eal_args, "EAL configuration parameters used to initialize DPDK");
}

/// Returns true if the HAL section is present in the given CLI11 application, otherwise false.
inline bool is_hal_section_present(CLI::App& app)
{
  auto subcmd = app.get_subcommand("hal");
  return subcmd->count_all() != 0;
}

} // namespace srsran
