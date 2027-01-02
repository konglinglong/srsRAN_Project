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

#include "srsran/ngap/ngap_metrics.h"
#include "srsran/ran/s_nssai.h"
#include <cmath>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran::srs_cu_cp {

class ngap_metrics_aggregator
{
public:
  void aggregate_requested_pdu_session(s_nssai_t s_nssai)
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_metric_entry_missing(
            aggregated_ngap_metrics.pdu_session_metrics.find(s_nssai) !=
                    aggregated_ngap_metrics.pdu_session_metrics.end()
                ? 1
                : 0) != 0) {
#else
    if (aggregated_ngap_metrics.pdu_session_metrics.find(s_nssai) ==
        aggregated_ngap_metrics.pdu_session_metrics.end()) {
#endif
      aggregated_ngap_metrics.pdu_session_metrics.emplace(s_nssai, pdu_session_metrics_t{1, 0, {}});
    } else {
      ++aggregated_ngap_metrics.pdu_session_metrics[s_nssai].nof_pdu_sessions_requested_to_setup;
    }
  }

  void aggregate_successful_pdu_session_setup(s_nssai_t s_nssai)
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_metric_entry_missing(
            aggregated_ngap_metrics.pdu_session_metrics.find(s_nssai) !=
                    aggregated_ngap_metrics.pdu_session_metrics.end()
                ? 1
                : 0) != 0) {
#else
    if (aggregated_ngap_metrics.pdu_session_metrics.find(s_nssai) ==
        aggregated_ngap_metrics.pdu_session_metrics.end()) {
#endif
      aggregated_ngap_metrics.pdu_session_metrics.emplace(s_nssai, pdu_session_metrics_t{0, 1, {}});
    } else {
      ++aggregated_ngap_metrics.pdu_session_metrics[s_nssai].nof_pdu_sessions_successfully_setup;
    }
  }

  void aggregate_failed_pdu_session_setup(s_nssai_t s_nssai, ngap_cause_t cause)
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_metric_entry_missing(
            aggregated_ngap_metrics.pdu_session_metrics.find(s_nssai) !=
                    aggregated_ngap_metrics.pdu_session_metrics.end()
                ? 1
                : 0) != 0) {
#else
    if (aggregated_ngap_metrics.pdu_session_metrics.find(s_nssai) ==
        aggregated_ngap_metrics.pdu_session_metrics.end()) {
#endif
      aggregated_ngap_metrics.pdu_session_metrics.emplace(s_nssai, pdu_session_metrics_t{0, 0, {}});
    }

    aggregated_ngap_metrics.pdu_session_metrics[s_nssai].nof_pdu_sessions_failed_to_setup.increase(cause);
  }

  void aggregate_cn_initiated_paging_request() { ++aggregated_ngap_metrics.nof_cn_initiated_paging_requests; }

  ngap_metrics request_metrics_report() const { return aggregated_ngap_metrics; }

private:
  ngap_metrics aggregated_ngap_metrics;
};

} // namespace srsran::srs_cu_cp
