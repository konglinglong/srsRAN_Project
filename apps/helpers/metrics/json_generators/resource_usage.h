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

#include "external/nlohmann/json.hpp"
#include "apps/helpers/metrics/helpers.h"
#include "srsran/support/resource_usage/resource_usage_metrics.h"
#include <string>

namespace srsran {

struct resource_usage_metrics;

inline void to_json(nlohmann::json& json, const resource_usage_metrics& metrics)
{
  static constexpr double BYTES_IN_MB = (1 << 20);
  double mem_usage = app_helpers::validate_fp_value(static_cast<double>(metrics.memory_stats.memory_usage.value()) / BYTES_IN_MB);
  json["cpu_usage_percent"] = app_helpers::validate_fp_value(app_helpers::validate_fp_value(metrics.cpu_stats.cpu_usage_percentage * 100.0));
  json["memory_usage_mb"]   = app_helpers::validate_fp_value(mem_usage);
  json["power_consumption_watts"] = app_helpers::validate_fp_value(metrics.power_usage_watts);
}


namespace app_helpers {
namespace json_generators {

/// Generates a nlohmann JSON object that codifies the given resource usage metrics.
inline nlohmann::json generate(const resource_usage_metrics& metrics)
{
  nlohmann::json json;
  json["timestamp"]          = get_time_stamp();
  json["app_resource_usage"] = metrics;
  return json;
}

/// Generates a string in JSON format that codifies the given resource usage metrics.
inline std::string generate_string(const resource_usage_metrics& metrics, int indent = -1)
{
  return generate(metrics).dump(indent);
}

} // namespace json_generators
} // namespace app_helpers
} // namespace srsran
