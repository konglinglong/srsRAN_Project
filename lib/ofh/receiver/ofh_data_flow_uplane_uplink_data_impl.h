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

#include "../support/uplink_context_repository.h"
#include "../support/uplink_cplane_context_repository.h"
#include "ofh_data_flow_uplane_decoding_metrics_collector.h"
#include "ofh_data_flow_uplane_uplink_data.h"
#include "ofh_uplane_rx_symbol_data_flow_notifier.h"
#include "ofh_uplane_rx_symbol_data_flow_writer.h"
#include "srsran/adt/static_vector.h"
#include "srsran/ofh/ofh_constants.h"
#include "srsran/ofh/serdes/ofh_uplane_message_decoder.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif
#include "../support/uplane_bound_check_helpers.h"
#include "srsran/instrumentation/traces/ofh_traces.h"
#include "srsran/ofh/serdes/ofh_message_decoder_properties.h"

namespace srsran {
namespace ofh {

/// Open Fronthaul User-Plane uplink data flow implementation configuration.
struct data_flow_uplane_uplink_data_impl_config {
  /// Radio sector identifier.
  unsigned sector;
  /// Enabled metrics flag.
  bool are_metrics_enabled;
  /// Uplink eAxCs.
  static_vector<unsigned, MAX_NOF_SUPPORTED_EAXC> ul_eaxc;
};

/// Open Fronthaul User-Plane uplink data flow implementation dependencies.
struct data_flow_uplane_uplink_data_impl_dependencies {
  /// Logger.
  srslog::basic_logger* logger;
  /// User-Plane received symbol notifier.
  std::shared_ptr<uplane_rx_symbol_notifier> notifier;
  /// Control-Plane context repository.
  std::shared_ptr<uplink_cplane_context_repository> ul_cplane_context_repo;
  /// Uplink context repository.
  std::shared_ptr<uplink_context_repository> ul_context_repo;
  /// User-Plane message decoder.
  std::unique_ptr<uplane_message_decoder> uplane_decoder;
};

/// Open Fronthaul User-Plane uplink data flow implementation.
class data_flow_uplane_uplink_data_impl : public data_flow_uplane_uplink_data
{
public:
  data_flow_uplane_uplink_data_impl(const data_flow_uplane_uplink_data_impl_config&  config,
                                    data_flow_uplane_uplink_data_impl_dependencies&& dependencies) :
    logger(*dependencies.logger),
    ul_cplane_context_repo(std::move(dependencies.ul_cplane_context_repo)),
    uplane_decoder(std::move(dependencies.uplane_decoder)),
    rx_symbol_writer(config.ul_eaxc, config.sector, *dependencies.logger, dependencies.ul_context_repo),
    notification_sender(*dependencies.logger, dependencies.ul_context_repo, dependencies.notifier),
    sector_id(config.sector),
    metrics_collector(config.are_metrics_enabled)
  {
    srsran_assert(ul_cplane_context_repo, "Invalid control plane repository");
    srsran_assert(uplane_decoder, "Invalid User-Plane decoder");
  }

  // See interface for documentation.
  void decode_type1_message(unsigned eaxc, span<const uint8_t> message) override
  {
    trace_point decode_tp = ofh_tracer.now();

    uplane_message_decoder_results results;
    if (!uplane_decoder->decode(results, message)) {
      metrics_collector.increase_dropped_messages();
      return;
    }
    ofh_tracer << trace_event("ofh_receiver_uplane_decode", decode_tp);

    if (should_uplane_packet_be_filtered(eaxc, results)) {
      metrics_collector.increase_dropped_messages();
      return;
    }

    if (!rx_symbol_writer.write_to_resource_grid(eaxc, results)) {
      metrics_collector.increase_dropped_messages();
      return;
    }

    notification_sender.notify_received_symbol(results.params.slot, results.params.symbol_id);
  }

  // See interface for documentation.
  data_flow_message_decoding_metrics_collector& get_metrics_collector() override { return metrics_collector; }

private:
  /// Returns true if the User-Plane packet represented by the given User-Plane results and eAxC should be filtered,
  /// otherwise false.
  bool should_uplane_packet_be_filtered(unsigned                              eaxc,
                                        const uplane_message_decoder_results& results) const
  {
#ifdef SRSRAN_USE_ZIG_OFH
    if (SRSRAN_UNLIKELY(srsran_ofh_zig_uplane_filter_class(to_value(results.params.filter_index)) != 0)) {
#else
    if (SRSRAN_UNLIKELY(results.params.filter_index == filter_index_type::reserved ||
                        is_a_prach_message(results.params.filter_index))) {
#endif
      logger.info("Sector#{}: dropped received Open Fronthaul User-Plane packet for slot '{}' and symbol '{}' as decoded "
                  "filter index value '{}' is not valid",
                  sector_id,
                  results.params.slot,
                  results.params.symbol_id,
                  to_value(results.params.filter_index));

      return true;
    }

    const uplane_message_params& params  = results.params;
    ul_cplane_context            context = ul_cplane_context_repo->get(params.slot, eaxc);

    if (SRSRAN_UNLIKELY(params.filter_index != context.filter_index)) {
      logger.info("Sector#{}: dropped received Open Fronthaul User-Plane packet as the expected filter index '{}' does "
                  "not match with value '{}' for slot '{}', symbol '{}' and eAxC '{}'",
                  sector_id,
                  to_value(context.filter_index),
                  to_value(params.filter_index),
                  params.slot,
                  params.symbol_id,
                  eaxc);
      return true;
    }

    if (SRSRAN_UNLIKELY(!is_symbol_index_in_cplane_valid(context, params.symbol_id))) {
      logger.info("Sector#{}: dropped received Open Fronthaul User-Plane packet as the symbol index '{}' is invalid for "
                  "slot '{}', and eAxC '{}'",
                  sector_id,
                  params.symbol_id,
                  params.slot,
                  eaxc);
      return true;
    }

    return !are_uplane_prb_fields_valid(results, context, sector_id, logger);
  }

private:
  srslog::basic_logger&                             logger;
  std::shared_ptr<uplink_cplane_context_repository> ul_cplane_context_repo;
  std::unique_ptr<uplane_message_decoder>           uplane_decoder;
  uplane_rx_symbol_data_flow_writer                 rx_symbol_writer;
  uplane_rx_symbol_data_flow_notifier               notification_sender;
  const unsigned                                    sector_id;
  data_flow_message_decoding_metrics_collector      metrics_collector;
};

} // namespace ofh
} // namespace srsran
