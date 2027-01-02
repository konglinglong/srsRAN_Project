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

#include "srsran/ofh/ethernet/ethernet_receiver_metrics_collector.h"
#include "srsran/ofh/ethernet/ethernet_transmitter_metrics_collector.h"
#include "srsran/ofh/ofh_sector_metrics_collector.h"
#include "srsran/ofh/receiver/ofh_receiver_metrics_collector.h"
#include "srsran/ofh/ofh_metrics.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "srsran/ofh/transmitter/ofh_transmitter_metrics_collector.h"
#include <chrono>

namespace srsran {
namespace ofh {

/// Open Fronthaul sector metrics collector implementation.
class metrics_collector_impl : public metrics_collector
{
  bool                           is_enabled = false;
  const unsigned                 sector_id;
  receiver_metrics_collector*    rx_metrics_collector;
  transmitter_metrics_collector* tx_metrics_collector;

  /// The time point when the metrics where collected last time.
  std::chrono::high_resolution_clock::time_point last_timestamp = {};

public:
  metrics_collector_impl(receiver_metrics_collector*    rx_metrics_collector_,
                         transmitter_metrics_collector* tx_metrics_collector_,
                         unsigned                       sector_id_) :
    sector_id(sector_id_),
    rx_metrics_collector(rx_metrics_collector_),
    tx_metrics_collector(tx_metrics_collector_),
    last_timestamp(std::chrono::high_resolution_clock::now())
  {
    is_enabled = (rx_metrics_collector && tx_metrics_collector);
  }

  // See interface for documentation.
  void collect_metrics(sector_metrics& metric) override
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_p7_bool_identity(static_cast<double>((disabled()) ? 1 : 0)) != 0) {
#else
    if (disabled()) {
#endif
      return;
    }
    auto tp_now      = std::chrono::high_resolution_clock::now();
    metric.sector_id = sector_id;
    rx_metrics_collector->collect_metrics(metric.rx_metrics);
    tx_metrics_collector->collect_metrics(metric.tx_metrics);
    metric.metrics_period_ms = std::chrono::duration_cast<std::chrono::milliseconds>(tp_now - last_timestamp);
    last_timestamp           = tp_now;
  }

  /// Returns true if the metrics are disabled, otherwise true.
  bool disabled() const { return !is_enabled; }
};

} // namespace ofh
} // namespace srsran
