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
#include "f1u_appconfig.h"
#include "apps/helpers/network/udp_cli11_schema.h"
#include "srsran/support/cli11_utils.h"
#include "srsran/support/config_parsers.h"
#include <sstream>

namespace srsran {

struct f1u_sockets_appconfig;

/// Configures the given CLI11 application with the F1U sockets application configuration schema.
inline void configure_cli11_f1u_socket_args(CLI::App& app, f1u_socket_appconfig& f1u_cfg)
{
  add_option(app,
             "--bind_addr",
             f1u_cfg.bind_addr,
             "Default local IP address interfaces bind to, unless a specific bind address is specified")
      ->check(CLI::ValidIPV4);
  add_option(app, "--sst", f1u_cfg.sst, "Slice Service Type")->capture_default_str()->check(CLI::Range(0, 255));
  add_option(app, "--sd", f1u_cfg.sd, "Service Differentiator")->capture_default_str()->check(CLI::Range(0, 0xfffffe));
  add_option(app, "--five_qi", f1u_cfg.five_qi, "Assign this socket to a specific 5QI")->check(CLI::Range(0, 255));
  configure_cli11_with_udp_config_schema(app, f1u_cfg.udp_config);
}

inline void configure_cli11_f1u_sockets_args(CLI::App& app, f1u_sockets_appconfig& f1u_params)
{
  add_option(app, "--bind_port", f1u_params.bind_port, "F1-U bind port")->capture_default_str();
  add_option(app, "--peer_port", f1u_params.peer_port, "F1-U peer port")->capture_default_str();
  auto sock_lambda = [&f1u_params](const std::vector<std::string>& values) {
    f1u_params.f1u_socket_cfg.resize(values.size());
    for (unsigned i = 0, e = values.size(); i != e; ++i) {
      CLI::App subapp("F1-U socket parameters", "F1-U socket config, item #" + std::to_string(i));
      subapp.config_formatter(create_yaml_config_parser());
      subapp.allow_config_extras(CLI::config_extras_mode::capture);
      configure_cli11_f1u_socket_args(subapp, f1u_params.f1u_socket_cfg[i]);
      std::istringstream ss(values[i]);
      subapp.parse_from_stream(ss);
    }
  };
  add_option_cell(app, "--socket", sock_lambda, "Configures UDP/IP socket parameters of the F1-U interface");
}

} // namespace srsran
