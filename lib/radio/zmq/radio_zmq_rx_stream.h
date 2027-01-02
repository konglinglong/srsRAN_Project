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

#include "radio_zmq_rx_channel.h"
#include "radio_zmq_tx_align_interface.h"
#include "srsran/gateways/baseband/baseband_gateway_receiver.h"
#include "srsran/srsvec/conversion.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_RADIO
#include "srsran/zig/radio.h"
#endif
#include <memory>
#include <string>

namespace srsran {

/// Implements a gateway receiver based on ZMQ receive socket.
class radio_zmq_rx_stream : public baseband_gateway_receiver
{
  /// Scaling factor for converting from complex float to 16-bit complex integer.
  static constexpr float scaling_factor_cf_to_ci16 = std::numeric_limits<int16_t>::max();
  /// Alignment timeout. Waits this time before padding zeros.
  static constexpr std::chrono::milliseconds RECEIVE_TS_ALIGN_TIMEOUT = std::chrono::milliseconds(100);

  /// Transmitter alignment interface.
  radio_zmq_tx_align_interface& tx_align;
  /// Indicates whether the class was initialized successfully.
  bool successful = false;
  /// Stores independent channels.
  std::vector<std::unique_ptr<radio_zmq_rx_channel>> channels;
  /// Counts the number of received samples.
  uint64_t sample_count = 0;
  /// Buffer to hold complex floating-point based samples.
  std::vector<cf_t> cf_buffer;

public:
  /// Describes the necessary parameters to create a ZMQ Tx stream.
  struct stream_description {
    /// Indicates the socket type.
    int socket_type;
    /// Indicates the addresses to bind. The number of elements indicate the number of channels.
    std::vector<std::string> address;
    /// Stream identifier.
    unsigned stream_id;
    /// Stream identifier string.
    std::string stream_id_str;
    /// Logging level.
    srslog::basic_levels log_level;
    /// Indicates the socket send and receive timeout in milliseconds. It is ignored if it is zero.
    unsigned trx_timeout_ms;
    /// Indicates the socket linger timeout in milliseconds. If is ignored if trx_timeout_ms is zero.
    unsigned linger_timeout_ms;
    /// Indicates the channel buffer size.
    unsigned buffer_size;
  };

  radio_zmq_rx_stream(void*                         zmq_context,
                      const stream_description&     config,
                      task_executor&                async_executor_,
                      radio_zmq_tx_align_interface& tx_align_,
                      radio_event_notifier&         notification_handler) :
    tx_align(tx_align_), cf_buffer(config.buffer_size)
  {
    for (unsigned channel_id = 0, channel_id_end = config.address.size(); channel_id != channel_id_end; ++channel_id) {
      radio_zmq_rx_channel::channel_description channel_description = {.socket_type    = config.socket_type,
                                                                       .address        = config.address[channel_id],
                                                                       .stream_id      = config.stream_id,
                                                                       .channel_id     = channel_id,
                                                                       .channel_id_str = config.stream_id_str + ":" +
                                                                                         std::to_string(channel_id),
                                                                       .log_level         = config.log_level,
                                                                       .trx_timeout_ms    = config.trx_timeout_ms,
                                                                       .linger_timeout_ms = config.linger_timeout_ms,
                                                                       .buffer_size       = config.buffer_size};

      auto& channel = channels.emplace_back(std::make_unique<radio_zmq_rx_channel>(
          zmq_context, channel_description, notification_handler, async_executor_));

      if (!channel->is_successful()) {
        return;
      }
    }

    successful = true;
  }

  // See interface for documentation.
  metadata receive(baseband_gateway_buffer_writer& data) override
  {
    report_fatal_error_if_not(data.get_nof_channels() == channels.size(),
                              "Invalid number of channels ({}) expected {}.",
                              data.get_nof_channels(),
                              channels.size());

    baseband_gateway_receiver::metadata ret = {.ts = get_sample_count()};

#ifdef SRSRAN_USE_ZIG_RADIO
    uint64_t passed_timestamp = srsran_radio_zig_zmq_timestamp_add(ret.ts, data.get_nof_samples());
#else
    uint64_t passed_timestamp = ret.ts + data.get_nof_samples();
#endif

    tx_align.align(passed_timestamp, RECEIVE_TS_ALIGN_TIMEOUT);

    for (unsigned channel_id = 0, channel_id_end = channels.size(); channel_id != channel_id_end; ++channel_id) {
      span<cf_t> view = span<cf_t>(cf_buffer).first(data.get_channel_buffer(channel_id).size());
      channels[channel_id]->receive(view);
      srsvec::convert(data.get_channel_buffer(channel_id), view, scaling_factor_cf_to_ci16);
    }

#ifdef SRSRAN_USE_ZIG_RADIO
    sample_count = srsran_radio_zig_zmq_timestamp_add(sample_count, data.get_nof_samples());
#else
    sample_count += data.get_nof_samples();
#endif

    return ret;
  }

  bool is_successful() const { return successful; }

  uint64_t get_sample_count() const { return sample_count; }

  void start(baseband_gateway_timestamp init_time)
  {
    sample_count = init_time;
    for (auto& channel : channels) {
      channel->start();
    }
  }

  void stop()
  {
    for (auto& channel : channels) {
      channel->stop();
    }
  }
};

} // namespace srsran
