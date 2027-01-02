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

#include "srsran/adt/span.h"
#include "srsran/e2/e2_du.h"
#include "srsran/scheduler/scheduler_metrics.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include <deque>

namespace srsran {

constexpr int MAX_UE_METRICS = 10;

/// \brief Class used to receive metrics reports from scheduler and sends them to the e2 interface.
class e2_du_metrics_connector : public e2_du_metrics_notifier, public e2_du_metrics_interface
{
public:
  e2_du_metrics_connector() {}
  ~e2_du_metrics_connector() = default;

  void report_metrics(const scheduler_cell_metrics& metrics) override
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_p7_bool_identity(static_cast<double>((e2_meas_provider) ? 1 : 0)) != 0) {
#else
    if (e2_meas_provider) {
#endif
      e2_meas_provider->report_metrics(metrics);
    }
  }

  void report_metrics(const rlc_metrics& metrics) override
  {
    if (e2_meas_provider) {
      e2_meas_provider->report_metrics(metrics);
    }
  }

  void connect_e2_du_meas_provider(std::unique_ptr<e2_du_metrics_notifier> meas_provider) override
  {
    e2_meas_provider = std::move(meas_provider);
  }

private:
  std::unique_ptr<e2_du_metrics_notifier> e2_meas_provider;
};
} // namespace srsran
