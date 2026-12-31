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

#include "ofh_message_receiver_impl.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif
#include "../support/logger_utils.h"
#include "ofh_rx_window_checker.h"
#include "srsran/instrumentation/traces/ofh_traces.h"

using namespace srsran;
using namespace ofh;

message_receiver_impl::message_receiver_impl(const message_receiver_config&  config,
                                             message_receiver_dependencies&& dependencies) :
  logger(*dependencies.logger),
  sector_id(config.sector),
  nof_symbols(config.nof_symbols),
  scs(config.scs),
  vlan_params(config.vlan_params),
  ul_prach_eaxc(config.prach_eaxc),
  ul_eaxc(config.ul_eaxc),
  warn_unreceived_frames_on_first_rx_message(config.warn_unreceived_frames ==
                                             warn_unreceived_ru_frames::after_traffic_detection),
  window_checker(*dependencies.window_checker),
  window_handler(*dependencies.window_handler),
  seq_id_checker(std::move(dependencies.seq_id_checker)),
  vlan_decoder(std::move(dependencies.eth_frame_decoder)),
  ecpri_decoder(std::move(dependencies.ecpri_decoder)),
  data_flow_uplink(std::move(dependencies.data_flow_uplink)),
  data_flow_prach(std::move(dependencies.data_flow_prach)),
  metrics_collector(config.are_metrics_enabled,
                    data_flow_uplink->get_metrics_collector(),
                    data_flow_prach->get_metrics_collector()),
  enable_log_warnings_for_lates(config.enable_log_warnings_for_lates)
{
  srsran_assert(vlan_decoder, "Invalid VLAN decoder");
  srsran_assert(ecpri_decoder, "Invalid eCPRI decoder");
  srsran_assert(data_flow_uplink, "Invalid uplink IQ data flow");
  srsran_assert(data_flow_prach, "Invalid uplink PRACH IQ data flow");
  srsran_assert(seq_id_checker, "Invalid sequence id checker");
}

void message_receiver_impl::on_new_frame(ether::unique_rx_buffer buffer)
{
  process_new_frame(std::move(buffer));
}

void message_receiver_impl::process_new_frame(ether::unique_rx_buffer buffer)
{
  span<const uint8_t> payload = buffer.data();

  // Creates and starts the execution time measurer.
  time_execution_measurer meas(metrics_collector.enabled());

  ether::vlan_frame_params eth_params;
  span<const uint8_t>      ecpri_pdu = vlan_decoder->decode(payload, eth_params);
#ifdef SRSRAN_USE_ZIG_RAN
  if (srsran_ran_zig_p7_bool_identity(static_cast<double>((SRSRAN_UNLIKELY(ecpri_pdu.empty() || should_ethernet_frame_be_filtered(eth_params))) ? 1 : 0)) != 0) {
#else
  if (SRSRAN_UNLIKELY(ecpri_pdu.empty() || should_ethernet_frame_be_filtered(eth_params))) {
#endif
    return;
  }

  ecpri::packet_parameters ecpri_params;
  span<const uint8_t>      ofh_pdu = ecpri_decoder->decode(ecpri_pdu, ecpri_params);
  if (SRSRAN_UNLIKELY(ofh_pdu.empty() || should_ecpri_packet_be_filtered(ecpri_params))) {
    return;
  }

  // Command the rx windown handler to start logging unreceived RU frames.
  if (SRSRAN_UNLIKELY(warn_unreceived_frames_on_first_rx_message)) {
    window_handler.start_logging_unreceived_messages();
    warn_unreceived_frames_on_first_rx_message = false;
  }

  // Verify the sequence identifier.
  const ecpri::iq_data_parameters& ecpri_iq_params = std::get<ecpri::iq_data_parameters>(ecpri_params.type_params);
  unsigned                         eaxc            = ecpri_iq_params.pc_id;
  int nof_skipped_seq_id = seq_id_checker->update_and_compare_seq_id(eaxc, (ecpri_iq_params.seq_id >> 8));
  // Drop the message when it is from the past.
  if (SRSRAN_UNLIKELY(nof_skipped_seq_id < 0)) {
    metrics_collector.increase_dropped_messages();

    logger.info("Sector#{}: dropped received Open Fronthaul User-Plane packet for eAxC value '{}' as sequence "
                "identifier field is from the past",
                sector_id,
                eaxc);
    return;
  }
  if (SRSRAN_UNLIKELY(nof_skipped_seq_id > 0)) {
    metrics_collector.update_skipped_messages(nof_skipped_seq_id);

    log_conditional_warning(logger,
                            enable_log_warnings_for_lates,
                            "Sector#{}: potentially lost '{}' messages sent by the RU",
                            sector_id,
                            nof_skipped_seq_id);
  }

  std::optional<slot_symbol_point> slot_point = uplane_peeker::peek_slot_symbol_point(ofh_pdu, nof_symbols, scs);
  if (SRSRAN_UNLIKELY(!slot_point)) {
    logger.info("Sector#{}: dropped received Open Fronthaul User-Plane packet as the slot could not be peeked",
                sector_id);
    return;
  }

  // Fill the reception window statistics.
  window_checker.update_rx_window_statistics(*slot_point);

  // Peek the filter index and check that it is valid.
  std::optional<filter_index_type> filter_type = uplane_peeker::peek_filter_index(ofh_pdu);
  if (SRSRAN_UNLIKELY(!filter_type)) {
    logger.info("Sector#{}: dropped received Open Fronthaul User-Plane message as the filter index could not be peeked",
                sector_id);
    return;
  }

  trace_point decode_tp = ofh_tracer.now();
#ifdef SRSRAN_USE_ZIG_OFH
  if (srsran_ofh_zig_uplane_filter_class(to_value(*filter_type)) == 1) {
#else
  if (is_a_prach_message(*filter_type)) {
#endif
    data_flow_prach->decode_type1_message(eaxc, ofh_pdu);
    metrics_collector.update_prach_stats(meas.stop());
    ofh_tracer << trace_event("ofh_receiver_decode_prach", decode_tp);
    return;
  }

  data_flow_uplink->decode_type1_message(eaxc, ofh_pdu);
  metrics_collector.update_uplink_stats(meas.stop());
  ofh_tracer << trace_event("ofh_receiver_decode_data", decode_tp);
}

bool message_receiver_impl::should_ecpri_packet_be_filtered(const ecpri::packet_parameters& ecpri_params) const
{
#ifdef SRSRAN_USE_ZIG_OFH
  const bool has_iq_params = ecpri_params.header.msg_type == ecpri::message_type::iq_data;
  const uint32_t eaxc = has_iq_params
                            ? std::get<ecpri::iq_data_parameters>(ecpri_params.type_params).pc_id
                            : 0U;
  const int32_t status = srsran_ofh_zig_ecpri_rx_filter_status(static_cast<uint32_t>(ecpri_params.header.msg_type),
                                                               eaxc,
                                                               ul_eaxc.data(),
                                                               ul_eaxc.size(),
                                                               ul_prach_eaxc.data(),
                                                               ul_prach_eaxc.size());
  if (SRSRAN_UNLIKELY(status != 0)) {
    if (status == 1) {
      logger.info(
          "Sector#{}: dropped received Open Fronthaul User-Plane packet as decoded eCPRI message type is not for IQ data",
          sector_id);
    } else if (status == 2) {
      logger.info("Sector#{}: dropped received Open Fronthaul User-Plane packet as decoded eAxC value '{}' is not "
                  "configured in reception",
                  sector_id,
                  eaxc);
    }
    return true;
  }
  return false;
#else
  if (SRSRAN_UNLIKELY(ecpri_params.header.msg_type != ecpri::message_type::iq_data)) {
    logger.info(
        "Sector#{}: dropped received Open Fronthaul User-Plane packet as decoded eCPRI message type is not for IQ data",
        sector_id);

    return true;
  }

  const auto& ecpri_iq_params = std::get<ecpri::iq_data_parameters>(ecpri_params.type_params);
  if (SRSRAN_UNLIKELY(
          (std::find(ul_eaxc.begin(), ul_eaxc.end(), ecpri_iq_params.pc_id) == ul_eaxc.end()) &&
          (std::find(ul_prach_eaxc.begin(), ul_prach_eaxc.end(), ecpri_iq_params.pc_id) == ul_prach_eaxc.end()))) {
    logger.info("Sector#{}: dropped received Open Fronthaul User-Plane packet as decoded eAxC value '{}' is not "
                "configured in reception",
                sector_id,
                ecpri_iq_params.pc_id);

    return true;
  }

  return false;
#endif
}

bool message_receiver_impl::should_ethernet_frame_be_filtered(const ether::vlan_frame_params& eth_params) const
{
#ifdef SRSRAN_USE_ZIG_OFH
  const int32_t filter_status = srsran_ofh_zig_eth_frame_filter_status(eth_params.mac_src_address.data(),
                                                                      vlan_params.mac_src_address.data(),
                                                                      eth_params.mac_dst_address.data(),
                                                                      vlan_params.mac_dst_address.data(),
                                                                      eth_params.eth_type,
                                                                      vlan_params.eth_type);
  if (filter_status == 0) {
    return false;
  }
  if (filter_status == 1) {
    logger.debug("Sector#{}: dropped received Ethernet frame as source MAC addresses do not match (detected={:02X}, "
                 "expected={:02X})",
                 sector_id,
                 span<const uint8_t>(eth_params.mac_src_address),
                 span<const uint8_t>(vlan_params.mac_src_address));
  } else if (filter_status == 2) {
    logger.debug(
        "Sector#{}: dropped received Ethernet frame as destination MAC addresses do not match match (detected={:02X}, "
        "expected={:02X})",
        sector_id,
        span<const uint8_t>(eth_params.mac_dst_address),
        span<const uint8_t>(vlan_params.mac_dst_address));
  } else if (filter_status == 3) {
    logger.info("Sector#{}: dropped received Ethernet frame as decoded Ethernet type is '{}' but expected '{}'",
                sector_id,
                eth_params.eth_type,
                vlan_params.eth_type);
  }
  return true;
#else
  if (SRSRAN_UNLIKELY(eth_params.mac_src_address != vlan_params.mac_src_address)) {
    logger.debug("Sector#{}: dropped received Ethernet frame as source MAC addresses do not match (detected={:02X}, "
                 "expected={:02X})",
                 sector_id,
                 span<const uint8_t>(eth_params.mac_src_address),
                 span<const uint8_t>(vlan_params.mac_src_address));

    return true;
  }

  if (SRSRAN_UNLIKELY(eth_params.mac_dst_address != vlan_params.mac_dst_address)) {
    logger.debug(
        "Sector#{}: dropped received Ethernet frame as destination MAC addresses do not match match (detected={:02X}, "
        "expected={:02X})",
        sector_id,
        span<const uint8_t>(eth_params.mac_dst_address),
        span<const uint8_t>(vlan_params.mac_dst_address));

    return true;
  }

  if (SRSRAN_UNLIKELY(eth_params.eth_type != vlan_params.eth_type)) {
    logger.info("Sector#{}: dropped received Ethernet frame as decoded Ethernet type is '{}' but expected '{}'",
                sector_id,
                eth_params.eth_type,
                vlan_params.eth_type);

    return true;
  }

  return false;
#endif
}
