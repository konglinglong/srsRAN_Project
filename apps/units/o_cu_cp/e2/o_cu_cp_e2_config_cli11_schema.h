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

#include "srsran/adt/span.h"
#include "CLI/CLI11.hpp"
#include "apps/helpers/e2/e2_cli11_schema.h"
#include "o_cu_cp_e2_config.h"
#include "srsran/support/cli11_utils.h"

namespace srsran {

struct o_cu_cp_e2_config;

/// Configures the given CLI11 application with the O-RAN CU-CP E2 configuration schema.
inline void configure_cli11_with_o_cu_cp_e2_config_schema(CLI::App& app, o_cu_cp_e2_config& unit_cfg)
{
  CLI::App* pcap_subcmd = add_subcommand(app, "pcap", "PCAP configuration")->configurable();
  add_option(*pcap_subcmd, "--e2ap_cu_cp_filename", unit_cfg.pcaps.filename, "E2AP PCAP file output path")->capture_default_str();
  add_option(*pcap_subcmd, "--e2ap_enable", unit_cfg.pcaps.enabled, "Enable E2AP packet capture")->always_capture_default();
  configure_cli11_with_e2_config_schema(app, unit_cfg.base_config, "--enable_cu_cp_e2", "Enable CU E2 agent");
}

/// Auto derive O-RAN CU-CP E2 parameters after the parsing.
inline void autoderive_o_cu_cp_e2_parameters_after_parsing(o_cu_cp_e2_config& unit_cfg)
{
  unit_cfg.pcaps.enabled = unit_cfg.base_config.enable_unit_e2 && unit_cfg.pcaps.enabled;
}

} // namespace srsran
