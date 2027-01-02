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

#include "metrics/flexible_o_du_metrics_notifier.h"
#include "srsran/du/o_du_metrics_notifier.h"
#include "metrics/flexible_o_du_metrics.h"
#include "srsran/ru/ru_metrics_collector.h"

namespace srsran {

class flexible_o_du_metrics_notifier_dummy_impl : public flexible_o_du_metrics_notifier
{
public:
  void on_new_metrics(const flexible_o_du_metrics& metric) override {}
};

class ru_metrics_collector_dummy_impl : public ru_metrics_collector
{
public:
  void collect_metrics(ru_metrics& metrics) override {}
};

inline flexible_o_du_metrics_notifier_dummy_impl& get_flexible_o_du_metrics_notifier_dummy()
{
  static flexible_o_du_metrics_notifier_dummy_impl dummy_notifier;
  return dummy_notifier;
}

inline ru_metrics_collector_dummy_impl& get_ru_metrics_collector_dummy()
{
  static ru_metrics_collector_dummy_impl dummy_collector;
  return dummy_collector;
}

class ru_metrics_collector;

/// Flexible O-DU metrics aggregator. It aggregates O-DU metrics and RU metrics.
class flexible_o_du_metrics_aggregator : public srs_du::o_du_metrics_notifier
{
  flexible_o_du_metrics_notifier& notifier;
  ru_metrics_collector*           ru_collector = nullptr;

public:
  explicit flexible_o_du_metrics_aggregator(flexible_o_du_metrics_notifier* notifier_) :
    notifier(notifier_ ? *notifier_ : get_flexible_o_du_metrics_notifier_dummy()),
    ru_collector(&get_ru_metrics_collector_dummy())
  {
  }

  // See interface for documentation.
  void on_new_metrics(const srs_du::o_du_metrics& odu_metrics) override
  {
    flexible_o_du_metrics metrics;
    metrics.du = odu_metrics;
    ru_collector->collect_metrics(metrics.ru);
    notifier.on_new_metrics(metrics);
  }

  /// Sets the RU metrics collector to the given one.
  void set_ru_metrics_collector(ru_metrics_collector& collector) { ru_collector = &collector; }
};

} // namespace srsran
