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

#include "aggregators/ldpc_decoder_metrics_aggregator.h"
#include "aggregators/ldpc_encoder_metrics_aggregator.h"
#include "aggregators/ldpc_rate_dematcher_metrics_aggregator.h"
#include "aggregators/ldpc_rate_matcher_metrics_aggregator.h"
#include "srsran/phy/upper/upper_phy_metrics.h"

namespace srsran {

/// LDPC processing metrics collector.
class upper_phy_ldpc_metrics_collector
{
public:
  /// Collects the metrics from the LDPC aggregators and writes them into the given metrics argument.
  void collect_metrics(upper_phy_ldpc_metrics& metrics)
  {
    metrics.decoder_metrics.avg_cb_latency_us  = ldpc_decoder_aggregator.get_avg_cb_latency_us();
    metrics.decoder_metrics.min_cb_latency_us  = ldpc_decoder_aggregator.get_min_cb_latency_us();
    metrics.decoder_metrics.max_cb_latency_us  = ldpc_decoder_aggregator.get_max_cb_latency_us();
    metrics.decoder_metrics.avg_cb_size        = ldpc_decoder_aggregator.get_avg_cb_size();
    metrics.decoder_metrics.avg_nof_iterations = ldpc_decoder_aggregator.get_avg_nof_iterations();
    metrics.decoder_metrics.decoding_rate_Mbps = ldpc_decoder_aggregator.get_decode_rate_Mbps();
    metrics.decoder_metrics.total_proc_time    = ldpc_decoder_aggregator.get_total_time();
    metrics.decoder_metrics.cpu_usage_us       = ldpc_decoder_aggregator.get_cpu_usage_us();
    ldpc_decoder_aggregator.reset();
    metrics.encoder_metrics.avg_cb_latency_us  = ldpc_encoder_aggregator.get_avg_cb_latency_us();
    metrics.encoder_metrics.min_cb_latency_us  = ldpc_encoder_aggregator.get_min_cb_latency_us();
    metrics.encoder_metrics.max_cb_latency_us  = ldpc_encoder_aggregator.get_max_cb_latency_us();
    metrics.encoder_metrics.avg_cb_size        = ldpc_encoder_aggregator.get_avg_cb_size();
    metrics.encoder_metrics.encoding_rate_Mbps = ldpc_encoder_aggregator.get_encode_rate_Mbps();
    metrics.encoder_metrics.cpu_usage_us       = ldpc_encoder_aggregator.get_cpu_usage_us();
    ldpc_encoder_aggregator.reset();
    metrics.rate_match_metrics.avg_cb_latency       = ldpc_rate_matcher_aggregator.get_avg_cb_latency_us();
    metrics.rate_match_metrics.min_cb_latency_us    = ldpc_rate_matcher_aggregator.get_min_cb_latency_us();
    metrics.rate_match_metrics.max_cb_latency_us    = ldpc_rate_matcher_aggregator.get_max_cb_latency_us();
    metrics.rate_match_metrics.processing_rate_Mbps = ldpc_rate_matcher_aggregator.get_avg_rate_Mbps();
    metrics.rate_match_metrics.cpu_usage_us         = ldpc_rate_matcher_aggregator.get_cpu_usage_us();
    ldpc_rate_matcher_aggregator.reset();
    metrics.rate_dematch_metrics.avg_cb_latency       = ldpc_rate_dematcher_aggregator.get_avg_cb_latency_us();
    metrics.rate_dematch_metrics.min_cb_latency_us    = ldpc_rate_dematcher_aggregator.get_min_cb_latency_us();
    metrics.rate_dematch_metrics.max_cb_latency_us    = ldpc_rate_dematcher_aggregator.get_max_cb_latency_us();
    metrics.rate_dematch_metrics.processing_rate_Mbps = ldpc_rate_dematcher_aggregator.get_avg_rate_Mbps();
    metrics.rate_dematch_metrics.cpu_usage_us         = ldpc_rate_dematcher_aggregator.get_cpu_usage_us();
    ldpc_rate_dematcher_aggregator.reset();
  }

  /// Returns LDPC decoding metric aggregator's interface for metrics notification.
  ldpc_decoder_metric_notifier& get_ldpc_decoder_notifier() { return ldpc_decoder_aggregator; }

  /// Returns LDPC encoding metric aggregator's interface for metrics notification.
  ldpc_encoder_metric_notifier& get_ldpc_encoder_notifier() { return ldpc_encoder_aggregator; }

  /// Returns LDPC rate matching metric aggregator's interface for metrics notification.
  ldpc_rate_matcher_metric_notifier& get_ldpc_rate_matcher_notifier() { return ldpc_rate_matcher_aggregator; }

  /// Returns LDPC rate dematching metric aggregator's interface for metrics notification.
  ldpc_rate_dematcher_metric_notifier& get_ldpc_rate_dematcher_notifier() { return ldpc_rate_dematcher_aggregator; }

private:
  /// LDPC decoder metrics aggregator.
  ldpc_decoder_metrics_aggregator ldpc_decoder_aggregator;
  /// LDPC rate matcher metrics aggregator.
  ldpc_rate_matcher_metrics_aggregator ldpc_rate_matcher_aggregator;
  /// LDPC rate dematcher metrics aggregator.
  ldpc_rate_dematcher_metrics_aggregator ldpc_rate_dematcher_aggregator;
  /// LDPC encoder metrics aggregator.
  ldpc_encoder_metrics_aggregator ldpc_encoder_aggregator;
};

} // namespace srsran
