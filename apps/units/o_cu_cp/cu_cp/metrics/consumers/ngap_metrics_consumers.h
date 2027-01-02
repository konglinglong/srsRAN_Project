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

#include "srsran/cu_cp/mobility_management_metrics.h"
#include "srsran/ngap/ngap_metrics.h"
#include "srsran/srslog/log_channel.h"
#include "srsran/support/format/fmt_to_c_str.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif
#include <optional>

namespace srsran {

/// Logger consumer for the NGAP metrics.
class ngap_metrics_consumer_log
{
public:
  explicit ngap_metrics_consumer_log(srslog::log_channel& log_chan_) : log_chan(log_chan_)
  {
    srsran_assert(log_chan.enabled(), "Logger log channel is not enabled");
  }

  /// Handle NGAP metrics.
  void handle_metric(const std::vector<ngap_info>& report, const mobility_management_metrics& mobility_metrics)
  {
#ifdef SRSRAN_USE_ZIG_APPS
    if (srsran_apps_zig_p5_bool_identity(static_cast<double>((report.empty()) ? 1 : 0)) != 0) {
#else
    if (report.empty()) {
#endif
      return;
    }
    fmt::memory_buffer buffer;
    fmt::format_to(std::back_inserter(buffer), "CU-CP NGAP metrics: {}", format_ngap_metrics(report, mobility_metrics));
    log_chan("{}", to_c_str(buffer));
    buffer.clear();
  }

private:
  srslog::log_channel& log_chan;
};

} // namespace srsran
