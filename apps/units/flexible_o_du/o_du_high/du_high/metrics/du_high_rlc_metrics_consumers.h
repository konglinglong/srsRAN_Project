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

#include "du_high_rlc_metrics.h"
#include "srsran/srslog/log_channel.h"
#include "srsran/srslog/logger.h"
#include "apps/helpers/metrics/json_generators/du_high/rlc.h"
#include "du_high_rlc_metrics.h"
#include "srsran/support/format/fmt_to_c_str.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srsran {

/// Consumer for the json RLC metrics.
class rlc_metrics_consumer_json : public app_services::metrics_consumer
{
public:
  explicit rlc_metrics_consumer_json(srslog::log_channel& log_chan_) : log_chan(log_chan_)
  {
    srsran_assert(log_chan.enabled(), "JSON log channel is not enabled");
  }

  // See interface for documentation.
  void handle_metric(const app_services::metrics_set& metric) override
  {
    const rlc_metrics& drb = static_cast<const rlc_metrics_impl&>(metric).get_metrics();
    log_chan("{}", app_helpers::json_generators::generate_string(drb, 2));
  }

private:
  srslog::log_channel& log_chan;
};

/// Consumer for the log RLC metrics.
class rlc_metrics_consumer_log : public app_services::metrics_consumer
{
public:
  explicit rlc_metrics_consumer_log(srslog::log_channel& log_chan_) : log_chan(log_chan_)
  {
    srsran_assert(log_chan.enabled(), "Logger log channel is not enabled");
  }

  // See interface for documentation.
  void handle_metric(const app_services::metrics_set& metric) override
  {
    const rlc_metrics& drb = static_cast<const rlc_metrics_impl&>(metric).get_metrics();
    fmt::memory_buffer buffer;
    fmt::format_to(std::back_inserter(buffer), "RLC Metrics:");
    fmt::format_to(std::back_inserter(buffer), " du={}", static_cast<uint32_t>(drb.du_index));
    fmt::format_to(std::back_inserter(buffer), " ue={}", static_cast<uint32_t>(drb.ue_index));
    fmt::format_to(std::back_inserter(buffer), " rb={}", drb.rb_id);
    fmt::format_to(std::back_inserter(buffer), " TX=[");
    format_rlc_tx_metrics(buffer, drb.metrics_period, drb.tx);
    fmt::format_to(std::back_inserter(buffer), "] RX=[");
    format_rlc_rx_metrics(buffer, drb.metrics_period, drb.rx);
    fmt::format_to(std::back_inserter(buffer), "]");
    log_chan("{}", to_c_str(buffer));
  }

private:
  srslog::log_channel& log_chan;
};

/// Consumer for the E2 RLC metrics.
class rlc_metrics_consumer_e2 : public app_services::metrics_consumer
{
public:
  explicit rlc_metrics_consumer_e2(rlc_metrics_notifier& notifier_) : notifier(notifier_) {}

  // See interface for documentation.
  void handle_metric(const app_services::metrics_set& metric) override
  {
    notifier.report_metrics(static_cast<const rlc_metrics_impl&>(metric).get_metrics());
  }

private:
  rlc_metrics_notifier& notifier;
};

} // namespace srsran
