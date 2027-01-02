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
#include "srsran/support/timers.h"
#include "../../helpers.h"
#include "srsran/pdcp/pdcp_entity.h"
#include "srsran/pdcp/pdcp_rx_metrics.h"
#include "srsran/pdcp/pdcp_tx_metrics.h"
#include <string>
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srsran {

struct pdcp_tx_metrics_container;
struct pdcp_rx_metrics_container;

namespace app_helpers {
namespace json_generators {

inline nlohmann::json generate_pdcp_tx_json(const pdcp_tx_metrics_container& metrics,
                                            unsigned                         period,
                                            double                           cpu_usage)
{
  nlohmann::json json;

  json["average_latency_us"] = validate_fp_value(metrics.num_pdus ? static_cast<double>(metrics.sum_pdu_latency_ns) *
                                                                        1e-3 / static_cast<double>(metrics.num_pdus)
                                                                  : 0.0);

#ifdef SRSRAN_USE_ZIG_APPS
  if (srsran_apps_zig_p5_bool_identity(static_cast<double>((metrics.min_pdu_latency_ns) ? 1 : 0)) != 0) {
#else
  if (metrics.min_pdu_latency_ns) {
#endif
    json["min_latency_us"] = validate_fp_value(static_cast<double>(metrics.min_pdu_latency_ns.value()) * 1e-3);
  }

  if (metrics.max_pdu_latency_ns) {
    json["max_latency_us"] = validate_fp_value(static_cast<double>(metrics.max_pdu_latency_ns.value()) * 1e-3);
  }

  json["average_throughput_mbps"] =
      validate_fp_value(static_cast<double>(metrics.num_pdu_bytes) * 8.0 * 1000.0 * 1e-6 / static_cast<double>(period));
  json["cpu_usage_percent"] = validate_fp_value(cpu_usage);

  return json;
}

inline nlohmann::json generate_pdcp_rx_json(const pdcp_rx_metrics_container& metrics,
                                            unsigned                         period,
                                            double                           cpu_usage)
{
  nlohmann::json json;

  json["average_latency_us"] = validate_fp_value(metrics.num_pdus ? static_cast<double>(metrics.sum_sdu_latency_ns) *
                                                                        1e-3 / static_cast<double>(metrics.num_pdus)
                                                                  : 0.0);

  if (metrics.min_sdu_latency_ns) {
    json["min_latency_us"] = validate_fp_value(static_cast<double>(metrics.min_sdu_latency_ns.value()) * 1e-3);
  }

  if (metrics.max_sdu_latency_ns) {
    json["max_latency_us"] = validate_fp_value(static_cast<double>(metrics.max_sdu_latency_ns.value()) * 1e-3);
  }

  json["average_throughput_mbps"] =
      validate_fp_value(static_cast<double>(metrics.num_pdu_bytes) * 8.0 * 1000.0 * 1e-6 / static_cast<double>(period));
  json["cpu_usage_percent"] = validate_fp_value(cpu_usage);

  return json;
}

/// Generates a nlohmann JSON object that codifies the given PDCP metrics.
inline nlohmann::json generate(const pdcp_tx_metrics_container& tx,
                               const pdcp_rx_metrics_container& rx,
                               double                           tx_cpu_usage,
                               double                           rx_cpu_usage,
                               timer_duration                   metrics_period)
{
  nlohmann::json json;

  json["timestamp"]          = get_time_stamp();
  nlohmann::json& cu_up_json = json["cu-up"];
  nlohmann::json& pdcp_json  = cu_up_json["pdcp"];

  pdcp_json["dl"] = generate_pdcp_tx_json(tx, metrics_period.count(), tx_cpu_usage);
  pdcp_json["ul"] = generate_pdcp_rx_json(rx, metrics_period.count(), rx_cpu_usage);

  return json;
}

/// Generates a string in JSON format that codifies the given PDCP metrics.
inline std::string generate_string(const pdcp_tx_metrics_container& tx,
                                   const pdcp_rx_metrics_container& rx,
                                   double                           tx_cpu_usage,
                                   double                           rx_cpu_usage,
                                   timer_duration                   metrics_period,
                                   int                              indent = -1)
{
  return generate(tx, rx, tx_cpu_usage, rx_cpu_usage, metrics_period).dump(indent);
}

} // namespace json_generators
} // namespace app_helpers
} // namespace srsran
