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

#include "apps/helpers/metrics/metrics_config.h"
#include "srsran/srslog/log_channel.h"
#include "srsran/srslog/srslog.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srslog {
class log_channel;
}

namespace srsran {
namespace app_helpers {

struct metrics_config;

inline const std::string& logger_channel_name()
{
  static const std::string name = "METRICS";
  return name;
}
inline const std::string& json_channel_name()
{
  static const std::string name = "JSON_channel";
  return name;
}

/// Returns the metrics log channel for the logger type.
inline srslog::log_channel& fetch_logger_metrics_log_channel()
{
  return srslog::fetch_log_channel(logger_channel_name());
}

/// Returns the metrics log channel for the JSON type.
inline srslog::log_channel& fetch_json_metrics_log_channel()
{
  return srslog::fetch_log_channel(json_channel_name());
}

/// Initializes the metrics log channels using the given configuration.
inline void initialize_metrics_log_channels(const metrics_config& config, unsigned hex_dump_size)
{
#ifdef SRSRAN_USE_ZIG_APPS
  if (srsran_apps_zig_p5_bool_identity(static_cast<double>((config.enable_log_metrics) ? 1 : 0)) != 0) {
#else
  if (config.enable_log_metrics) {
#endif
    srslog::log_channel& channel = srslog::fetch_log_channel(logger_channel_name(), {logger_channel_name(), {}, {}});
    channel.set_hex_dump_max_size(hex_dump_size);
    channel.set_enabled(true);
  }
}

} // namespace app_helpers
} // namespace srsran
