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
#include "srsran/e2/e2ap_configuration.h"
#include "srsran/support/cli11_utils.h"
#include <string>

namespace srsran {

struct e2_config;

/// \brief Configures the given CLI11 application with the E2 application configuration schema.
///
/// \param[out] app CLI11 application to configure.
/// \param[out] config E2 configuration that stores the parameters.
/// \param[in] option_name Option name for the E2 unit property.
/// \param[out] option_description Option description for the E2 unit property.
inline void configure_cli11_with_e2_config_schema(CLI::App&          app,
                                                  e2_config&         config,
                                                  const std::string& option_name,
                                                  const std::string& option_description)
{
  CLI::App* e2_subcmd = add_subcommand(app, "e2", "E2 parameters")->configurable();
  add_option(*e2_subcmd, option_name, config.enable_unit_e2, option_description)->capture_default_str();
  add_option(*e2_subcmd, "--addr", config.ip_addr, "RIC IP address")->capture_default_str();
  add_option(*e2_subcmd, "--port", config.port, "RIC port")->check(CLI::Range(20000, 40000))->capture_default_str();
  add_option(*e2_subcmd, "--bind_addr", config.bind_addr, "Local IP address to bind for RIC connection")
      ->capture_default_str()
      ->check(CLI::ValidIPV4);
  add_option(*e2_subcmd, "--sctp_rto_initial", config.sctp_rto_initial, "SCTP initial RTO value")->capture_default_str();
  add_option(*e2_subcmd, "--sctp_rto_min", config.sctp_rto_min, "SCTP RTO min")->capture_default_str();
  add_option(*e2_subcmd, "--sctp_rto_max", config.sctp_rto_max, "SCTP RTO max")->capture_default_str();
  add_option(*e2_subcmd, "--sctp_init_max_attempts", config.sctp_init_max_attempts, "SCTP init max attempts")
      ->capture_default_str();
  add_option(*e2_subcmd, "--sctp_max_init_timeo", config.sctp_max_init_timeo, "SCTP max init timeout")
      ->capture_default_str();
  add_option(*e2_subcmd, "--e2sm_kpm_enabled", config.e2sm_kpm_enabled, "Enable KPM service module")->capture_default_str();
  add_option(*e2_subcmd, "--e2sm_rc_enabled", config.e2sm_rc_enabled, "Enable RC service module")->capture_default_str();
  add_option(*e2_subcmd, "--e2sm_ccc_enabled", config.e2sm_ccc_enabled, "Enable CCC service module")->capture_default_str();
}

} // namespace srsran
