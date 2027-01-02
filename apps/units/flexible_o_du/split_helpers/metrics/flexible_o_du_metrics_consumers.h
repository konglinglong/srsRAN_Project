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

#include "apps/services/metrics/metrics_consumer.h"
#include "consumers/o_du_low_metrics_consumers.h"
#include "consumers/ru_metrics_consumers.h"
#include "flexible_o_du_app_service_metrics.h"
#include "srsran/support/format/fmt_to_c_str.h"
#include "srsran/ru/ru_metrics.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srsran {

struct ru_metrics;

/// Log consumer for the flexible O-DU metrics.
class flexible_o_du_metrics_consumer_log : public app_services::metrics_consumer
{
public:
  flexible_o_du_metrics_consumer_log(srslog::log_channel&     log_chan,
                                     std::vector<pci_t>       pci_sector_map_,
                                     bool                     verbose,
                                     std::chrono::nanoseconds symbol_duration) :
    pci_sector_map(std::move(pci_sector_map_)),
    odu_low_metrics_handler(log_chan, verbose),
    ru_metrics_handler(log_chan, pci_sector_map, symbol_duration)
  {
  }

  // See interface for documentation.
  void handle_metric(const app_services::metrics_set& metric) override
  {
    const flexible_o_du_metrics& odu_metrics =
        static_cast<const flexible_o_du_app_service_metrics_impl&>(metric).get_metrics();
    if (odu_metrics.du.low) {
      odu_low_metrics_handler.handle_metric(*odu_metrics.du.low);
    }
    ru_metrics_handler.handle_metric(odu_metrics.ru);
  }

private:
  const std::vector<pci_t>      pci_sector_map;
  o_du_low_metrics_consumer_log odu_low_metrics_handler;
  ru_metrics_consumer_log       ru_metrics_handler;
};

/// JSON consumer for the flexible O-DU metrics.
class flexible_o_du_metrics_consumer_json : public app_services::metrics_consumer
{
public:
  flexible_o_du_metrics_consumer_json(srslog::log_channel&     log_chan,
                                      std::vector<pci_t>       pci_sector_map_,
                                      std::chrono::nanoseconds symbol_duration) :
    pci_sector_map(std::move(pci_sector_map_)),
    odu_low_metrics_handler(log_chan),
    ru_metrics_handler(log_chan, pci_sector_map, symbol_duration)
  {
    srsran_assert(log_chan.enabled(), "JSON log channel is not enabled");
  }

  // See interface for documentation.
  void handle_metric(const app_services::metrics_set& metric) override
  {
    const flexible_o_du_metrics& odu_metrics =
        static_cast<const flexible_o_du_app_service_metrics_impl&>(metric).get_metrics();
#ifdef SRSRAN_USE_ZIG_APPS
    if (srsran_apps_zig_p5_bool_identity(static_cast<double>((odu_metrics.du.low) ? 1 : 0)) != 0) {
#else
    if (odu_metrics.du.low) {
#endif
      odu_low_metrics_handler.handle_metric(*odu_metrics.du.low);
    }
    ru_metrics_handler.handle_metric(odu_metrics.ru);
  }

private:
  const std::vector<pci_t>       pci_sector_map;
  o_du_low_metrics_consumer_json odu_low_metrics_handler;
  ru_metrics_consumer_json       ru_metrics_handler;
};

inline void print_radio_metrics(const ru_metrics& metrics)
{
  const auto* sdr_metrics = std::get_if<ru_sdr_metrics>(&metrics.metrics);
  if (!sdr_metrics) {
    return;
  }
  const radio_metrics& radio = sdr_metrics->radio;
  if ((radio.late_count != 0) || (radio.underflow_count != 0) || (radio.overflow_count != 0)) {
    fmt::println(
        "Late: {}; Underflow: {}; Overflow: {};", radio.late_count, radio.underflow_count, radio.overflow_count);
  }
}

/// Consumer for the STDOUT RU metrics.
class ru_metrics_consumer_stdout : public app_services::metrics_consumer
{
public:
  ru_metrics_consumer_stdout(std::vector<pci_t> pci_sector_map_, std::chrono::nanoseconds symbol_duration) :
    pci_sector_map(std::move(pci_sector_map_)), handler(pci_sector_map, symbol_duration)
  {
  }

  // See interface for documentation.
  void handle_metric(const app_services::metrics_set& metric) override
  {
    const ru_metrics& metrics = static_cast<const flexible_o_du_app_service_metrics_impl&>(metric).get_metrics().ru;
    print_radio_metrics(metrics);
    if (!print_metrics.load(std::memory_order_relaxed)) {
      return;
    }
    handler.handle_metric(metrics);
  }

  /// This can be called from another execution context to enable the metrics.
  void enable() { print_metrics.store(true, std::memory_order_relaxed); }

  /// This can be called from another execution context to disable the metrics.
  void disable() { print_metrics.store(false, std::memory_order_relaxed); }

  /// Prints the header in the next metric handle.
  void print_header() { handler.print_header(); }

private:
  const std::vector<pci_t>  pci_sector_map;
  ru_metrics_handler_stdout handler;
  std::atomic<bool>         print_metrics = {false};
};

} // namespace srsran
