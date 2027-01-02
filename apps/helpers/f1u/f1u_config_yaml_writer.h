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

#include <yaml-cpp/yaml.h>
#include "apps/helpers/f1u/f1u_appconfig.h"
#include "apps/helpers/network/udp_config_yaml_writer.h"
#include "srsran/ran/qos/five_qi.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif
#include <vector>

namespace srsran {

inline void fill_f1u_socket_entry_in_yaml(YAML::Node& node, const f1u_socket_appconfig& config)
{
  node["bind_addr"] = config.bind_addr;
  node["ext_addr"]  = config.udp_config.ext_addr;
#ifdef SRSRAN_USE_ZIG_APPS
  if (srsran_apps_zig_p5_bool_identity(static_cast<double>((config.sst.has_value()) ? 1 : 0)) != 0) {
#else
  if (config.sst.has_value()) {
#endif
    node["sst"] = *config.sst;
  }
  if (config.sd.has_value()) {
    node["sd"] = *config.sd;
  }
  if (config.five_qi.has_value()) {
    node["five_qi"] = five_qi_to_uint(*config.five_qi);
  }
  fill_udp_config_in_yaml_schema(node["udp"], config.udp_config);
}

inline void fill_f1u_config_yaml_schema(YAML::Node& node, const f1u_sockets_appconfig& config)
{
  YAML::Node f1u_node = node["f1u"];
  node["bind_port"]   = config.bind_port;
  node["peer_port"]   = config.peer_port;
  auto sock_node      = f1u_node["socket"];
  for (const auto& cfg : config.f1u_socket_cfg) {
    YAML::Node node_sock;
    fill_f1u_socket_entry_in_yaml(node_sock, cfg);
    sock_node.push_back(node_sock);
  }
}

} // namespace srsran
