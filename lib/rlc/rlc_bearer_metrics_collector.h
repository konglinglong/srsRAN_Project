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

#include "rlc_bearer_logger.h"
#include "srsran/adt/lockfree_triple_buffer.h"
#include "srsran/ran/gnb_du_id.h"
#include "srsran/rlc/rlc_metrics.h"
#include "srsran/support/executors/task_executor.h"
#ifdef SRSRAN_USE_ZIG_UP
#include "srsran/zig/up.h"
#endif
#include <cstdint>

namespace srsran {
class rlc_bearer_metrics_collector
{
public:
  rlc_bearer_metrics_collector(gnb_du_id_t           du_,
                               du_ue_index_t         ue_,
                               rb_id_t               rb_,
                               timer_duration        metrics_period_,
                               rlc_metrics_notifier* rlc_metrics_notif_,
                               task_executor&        ue_executor_) :
    du(du_),
    ue(ue_),
    rb(rb_),
    metrics_period(metrics_period_),
    rlc_metrics_notif(rlc_metrics_notif_),
    ue_executor(ue_executor_),
    logger("RLC", {du_, ue_, rb_, "DL/UL"})
  {
    m_lower.counter   = UINT32_MAX;
    m_higher.counter  = UINT32_MAX;
    m_rx_high.counter = UINT32_MAX;
  }

  /// \brief push metrics from the lower RLC executor to the collector.
  ///
  /// This will transfer the execution to UE executor; a copy of the metrics is passed through a triple buffer.
  void push_tx_low_metrics(const rlc_tx_metrics_lower& m_lower_)
  {
    // Because of its size, passing this metrics object directly through a capture in a unique_task would involve malloc
    // and free. Therefore we pass the object through a triple buffer instead.
    metrics_lower_triple_buf.write_and_commit(m_lower_);
    if (not ue_executor.execute([this]() { push_tx_low_metrics_impl(metrics_lower_triple_buf.read()); })) {
      logger.log_error("Could not push TX low metrics");
    }
  }

  /// \brief push metrics from the high RLC executors to the collector.
  ///
  /// As these are called from the UE executor no execution transfer is required.
  void push_tx_high_metrics(const rlc_tx_metrics_higher& m_higher_)
  {
    if (not ue_executor.execute([this, m_higher_]() { push_tx_high_metrics_impl(m_higher_); })) {
      logger.log_error("Could not push TX high metrics");
    }
  }

  /// \brief push metrics from the high RLC executors to the collector.
  ///
  /// As these are called from the UE executor no execution transfer is required.
  void push_rx_high_metrics(const rlc_rx_metrics& m_rx_high_)
  {
    if (not ue_executor.execute([this, m_rx_high_]() { push_rx_high_metrics_impl(m_rx_high_); })) {
      logger.log_error("Could not push RX high metrics");
    }
  }

  /// \brief get metrics report period from the collector.
  const timer_duration& get_metrics_period() const { return metrics_period; }

private:
  /// \brief build and push metrics report to the metrics notifier.
  ///
  /// Must be run from the UE executor.
  void push_report()
  {
#ifdef SRSRAN_USE_ZIG_UP
    if (srsran_up_zig_rlc_metrics_should_report(m_lower.counter, m_higher.counter, m_rx_high.counter) == 0) {
      return;
    }
#else
    if (m_lower.counter != m_higher.counter || m_lower.counter != m_rx_high.counter) {
      return;
    }
#endif
    rlc_metrics report = {du, ue, rb, {m_higher, m_lower}, m_rx_high, 0, metrics_period};
    rlc_metrics_notif->report_metrics(report);
  }

  void push_tx_high_metrics_impl(const rlc_tx_metrics_higher& m_higher_)
  {
    m_higher = m_higher_;
    push_report();
  }

  void push_tx_low_metrics_impl(const rlc_tx_metrics_lower& m_lower_)
  {
    m_lower = m_lower_;
    push_report();
  }

  void push_rx_high_metrics_impl(const rlc_rx_metrics& m_rx_high_)
  {
    m_rx_high = m_rx_high_;
    push_report();
  }

  gnb_du_id_t           du;
  du_ue_index_t         ue;
  rb_id_t               rb;
  rlc_tx_metrics_lower  m_lower;
  rlc_tx_metrics_higher m_higher;
  rlc_rx_metrics        m_rx_high;
  timer_duration        metrics_period;

  rlc_metrics_notifier* rlc_metrics_notif;

  task_executor& ue_executor;

  rlc_bearer_logger logger;

  /// Triple buffer for alloc-free forwarding of \c rlc_tx_metrics_lower from cell executor to ue executor
  lockfree_triple_buffer<rlc_tx_metrics_lower> metrics_lower_triple_buf;
};
} // namespace srsran
