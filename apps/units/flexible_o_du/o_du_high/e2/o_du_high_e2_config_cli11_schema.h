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
#include "apps/helpers/e2/e2_cli11_schema.h"
#include "o_du_high_e2_config.h"
#include "srsran/support/cli11_utils.h"

namespace srsran {

struct o_du_high_e2_config;

/// Configures the given CLI11 application with the O-RAN DU high E2 configuration schema.
inline void configure_cli11_with_o_du_high_e2_config_schema(CLI::App& app, o_du_high_e2_config& config)
{
  CLI::App* pcap_subcmd = add_subcommand(app, "pcap", "PCAP configuration")->configurable();
  add_option(*pcap_subcmd, "--e2ap_du_filename", config.pcaps.filename, "E2AP PCAP file output path")->capture_default_str();
  add_option(*pcap_subcmd, "--e2ap_enable", config.pcaps.enabled, "Enable E2AP packet capture")->always_capture_default();
  configure_cli11_with_e2_config_schema(app, config.base_cfg, "--enable_du_e2", "Enable DU E2 agent");
}

/// Auto derive O-RAN DU high E2 parameters after the parsing.
inline void autoderive_o_du_high_e2_parameters_after_parsing(o_du_high_e2_config& unit_cfg)
{
  unit_cfg.pcaps.enabled = unit_cfg.base_cfg.enable_unit_e2 && unit_cfg.pcaps.enabled;
}

} // namespace srsran
