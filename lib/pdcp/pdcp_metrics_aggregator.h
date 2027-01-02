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

#include "pdcp_bearer_logger.h"
#include "srsran/pdcp/pdcp_metrics.h"
#include "srsran/pdcp/pdcp_rx_metrics.h"
#include "srsran/pdcp/pdcp_tx_metrics.h"
#include "srsran/support/executors/task_executor.h"
#include "srsran/support/timers.h"
#ifdef SRSRAN_USE_ZIG_UP
#include "srsran/zig/up.h"
#endif

namespace srsran {
class pdcp_metrics_aggregator
{
public:
  pdcp_metrics_aggregator(uint32_t               ue_index_,
                          rb_id_t                rb_id_,
                          timer_duration         metrics_period_,
                          pdcp_metrics_notifier* pdcp_metrics_notif_,
                          task_executor&         ue_executor_,
                          bool                   report_tx_rx_in_same_report_ = true) :
    report_tx_rx_in_same_report(report_tx_rx_in_same_report_),
    ue_index(ue_index_),
    rb_id(rb_id_),
    metrics_period(metrics_period_),
    pdcp_metrics_notif(pdcp_metrics_notif_),
    ue_executor(ue_executor_),
    logger("PDCP", {ue_index_, rb_id_, "UL"})
  {
    // Initialize to different values so the first call to push metrics does not force a metrics report until tx and rx
    // are present.
    m_tx.counter = 10;
    m_rx.counter = 50;
  }

  void push_tx_metrics(const pdcp_tx_metrics_container& m_tx_)
  {
    if (not ue_executor.execute([this, m_tx_]() { push_tx_metrics_impl(m_tx_); })) {
      logger.log_error("Could not push TX metrics");
    }
  }

  void push_rx_metrics(const pdcp_rx_metrics_container& m_rx_)
  {
    if (not ue_executor.execute([this, m_rx_]() { push_rx_metrics_impl(m_rx_); })) {
      logger.log_error("Could not push RX metrics");
    }
  }

  const timer_duration& get_metrics_period() const { return metrics_period; }

private:
  void push_report()
  {
    // Notify tx and rx in the same PDCP metrics container.
#ifdef SRSRAN_USE_ZIG_UP
    if (srsran_up_zig_pdcp_metrics_should_report(report_tx_rx_in_same_report ? 1 : 0, m_tx.counter, m_rx.counter) == 0) {
      return;
    }
#else
    if (report_tx_rx_in_same_report && m_rx.counter != m_tx.counter) {
      return;
    }
#endif

    pdcp_metrics_container metrics = {ue_index, rb_id, m_tx, m_rx, metrics_period};
    pdcp_metrics_notif->report_metrics(metrics);
  }

  void push_tx_metrics_impl(const pdcp_tx_metrics_container& m_tx_)
  {
    m_tx = m_tx_;
    push_report();
  }

  void push_rx_metrics_impl(const pdcp_rx_metrics_container& m_rx_)
  {
    m_rx = m_rx_;
    push_report();
  }

  const bool                report_tx_rx_in_same_report;
  uint32_t                  ue_index;
  rb_id_t                   rb_id;
  pdcp_rx_metrics_container m_rx;
  pdcp_tx_metrics_container m_tx;
  timer_duration            metrics_period;
  pdcp_metrics_notifier*    pdcp_metrics_notif;
  task_executor&            ue_executor;
  pdcp_bearer_logger        logger;
};
} // namespace srsran
