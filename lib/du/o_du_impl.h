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

#include "srsran/du/du_high/o_du_high.h"
#include "srsran/du/du_high/o_du_high_metrics_notifier.h"
#include "srsran/du/du_low/o_du_low.h"
#include "srsran/du/du_operation_controller.h"
#include "srsran/du/o_du.h"
#include "srsran/du/o_du_config.h"
#include "srsran/du/du_low/o_du_low_metrics_collector.h"
#include "srsran/du/o_du_metrics.h"
#include "srsran/du/o_du_metrics_notifier.h"
#include "srsran/fapi_adaptor/mac/mac_fapi_fastpath_adaptor.h"
#include "srsran/srslog/srslog.h"
#include "srsran/support/srsran_assert.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include <memory>

namespace srsran {
namespace srs_du {

class o_du_impl_metrics_notifier_dummy : public o_du_metrics_notifier
{
public:
  void on_new_metrics(const o_du_metrics& metrics) override {}
};

inline o_du_metrics_notifier& get_o_du_impl_metrics_notifier_dummy()
{
  static o_du_impl_metrics_notifier_dummy dummy_notifier;
  return dummy_notifier;
}

/// O-RAN DU implementation.
class o_du_impl final : public o_du, public du_operation_controller, public o_du_high_metrics_notifier
{
public:
  explicit o_du_impl(o_du_dependencies&& dependencies) :
    metrics_notifier(dependencies.metrics_notifier ? *dependencies.metrics_notifier
                                                    : get_o_du_impl_metrics_notifier_dummy()),
    odu_hi(std::move(dependencies.odu_hi)),
    odu_lo(std::move(dependencies.odu_lo))
  {
    srsran_assert(odu_lo, "Invalid DU low");
    srsran_assert(odu_hi, "Invalid DU high");

    // Register the O-DU in the O-DU high to listen to O-DU high metrics.
    odu_hi->set_o_du_high_metrics_notifier(*this);
  }

  // See interface for documentation.
  du_operation_controller& get_operation_controller() override { return *this; }

  // See interface for documentation.
  void on_new_metrics(const o_du_high_metrics& metrics) override
  {
    o_du_metrics du_metrics;

    // Get O-DU low metrics.
    auto* odu_low_collector = odu_lo->get_metrics_collector();
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_metrics_collector_present(odu_low_collector != nullptr ? 1 : 0) != 0) {
#else
    if (odu_low_collector != nullptr) {
#endif
      auto& odu_low_metrics = du_metrics.low.emplace();
      odu_low_collector->collect_metrics(odu_low_metrics);
    }

    // Notify the metrics.
    metrics_notifier.on_new_metrics(du_metrics);
  }

  // See interface for documentation.
  void start() override
  {
    odu_hi->get_operation_controller().start();
    odu_lo->get_operation_controller().start();
  }

  // See interface for documentation.
  void stop() override
  {
    // Stop the MAC-FAPI adaptor first.
    odu_hi->get_mac_fapi_fastpath_adaptor().stop();

    odu_lo->get_operation_controller().stop();
    odu_hi->get_operation_controller().stop();
  }

  // See interface for documentation.
  o_du_high& get_o_du_high() override { return *odu_hi; }

  // See interface for documentation.
  o_du_low& get_o_du_low() override { return *odu_lo; }

private:
  o_du_metrics_notifier&     metrics_notifier;
  std::unique_ptr<o_du_high> odu_hi;
  std::unique_ptr<o_du_low>  odu_lo;
};

} // namespace srs_du
} // namespace srsran
