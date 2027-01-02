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

#include "srsran/radio/radio_event_notifier.h"
#include "srsran/ru/sdr/ru_sdr_metrics.h"
#include <atomic>

namespace srsran {

/// Radio Unit radio notification counter.
class ru_radio_metrics_collector : public radio_event_notifier
{
public:
  // See interface for documentation.
  void on_radio_rt_event(const event_description& description) override
  {
    switch (description.type) {
      case radio_event_type::LATE:
        late_count.fetch_add(1, std::memory_order_relaxed);
        break;
      case radio_event_type::UNDERFLOW:
        underflow_count.fetch_add(1, std::memory_order_relaxed);
        break;
      case radio_event_type::OVERFLOW:
        overflow_count.fetch_add(1, std::memory_order_relaxed);
        break;
      case radio_event_type::UNDEFINED:
      case radio_event_type::START_OF_BURST:
      case radio_event_type::END_OF_BURST:
      case radio_event_type::OTHER:
        break;
    }
  }

  /// Collect radio metrics.
  void collect_metrics(radio_metrics& metrics)
  {
    metrics.late_count      = late_count.exchange(0, std::memory_order_relaxed);
    metrics.underflow_count = underflow_count.exchange(0, std::memory_order_relaxed);
    metrics.overflow_count  = overflow_count.exchange(0, std::memory_order_relaxed);
  }

private:
  std::atomic<unsigned> late_count      = {};
  std::atomic<unsigned> underflow_count = {};
  std::atomic<unsigned> overflow_count  = {};
};

} // namespace srsran
