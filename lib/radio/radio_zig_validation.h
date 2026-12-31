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

#ifdef SRSRAN_USE_ZIG_RADIO

#include "srsran/radio/radio_configuration.h"
#include "srsran/radio/radio_constants.h"
#include "srsran/zig/radio.h"
#include <array>

namespace srsran {
namespace radio_zig_detail {

/// Flattened configuration storage used to call the Zig radio validators without C++ types in the C ABI.
struct flattened_config {
  std::array<srsran_radio_zig_channel, RADIO_MAX_NOF_STREAMS * RADIO_MAX_NOF_CHANNELS> tx_channels{};
  std::array<srsran_radio_zig_channel, RADIO_MAX_NOF_STREAMS * RADIO_MAX_NOF_CHANNELS> rx_channels{};
  std::array<srsran_radio_zig_stream, RADIO_MAX_NOF_STREAMS>                          tx_streams{};
  std::array<srsran_radio_zig_stream, RADIO_MAX_NOF_STREAMS>                          rx_streams{};
  srsran_radio_zig_config                                                             config{};
};

inline void flatten_stream(const radio_configuration::stream& src,
                           bool                                is_tx,
                           srsran_radio_zig_stream&            dst,
                           srsran_radio_zig_channel*           channels)
{
  unsigned index = 0;
  for (const radio_configuration::channel& ch : src.channels) {
    channels[index].center_frequency_hz = ch.freq.center_frequency_Hz;
    channels[index].lo_frequency_hz     = ch.freq.lo_frequency_Hz;
    channels[index].gain_db             = ch.gain_dB;
    channels[index].args                = ch.args.c_str();
    channels[index].args_len            = static_cast<uint32_t>(ch.args.size());
    ++index;
  }
  dst.channels         = channels;
  dst.nof_channels     = static_cast<uint32_t>(src.channels.size());
  dst.args             = src.args.c_str();
  dst.args_len         = static_cast<uint32_t>(src.args.size());
  dst.is_tx            = is_tx ? 1U : 0U;
}

inline void flatten_config(const radio_configuration::radio& src, flattened_config& dst)
{
  unsigned tx_offset = 0;
  unsigned tx_count  = 0;
  for (const radio_configuration::stream& stream : src.tx_streams) {
    flatten_stream(stream, true, dst.tx_streams[tx_count], &dst.tx_channels[tx_offset]);
    tx_offset += stream.channels.size();
    ++tx_count;
  }
  unsigned rx_offset = 0;
  unsigned rx_count  = 0;
  for (const radio_configuration::stream& stream : src.rx_streams) {
    flatten_stream(stream, false, dst.rx_streams[rx_count], &dst.rx_channels[rx_offset]);
    rx_offset += stream.channels.size();
    ++rx_count;
  }
  dst.config.clock_src        = static_cast<uint32_t>(src.clock.clock);
  dst.config.sync_src         = static_cast<uint32_t>(src.clock.sync);
  dst.config.tx_streams       = dst.tx_streams.data();
  dst.config.nof_tx_streams   = tx_count;
  dst.config.rx_streams       = dst.rx_streams.data();
  dst.config.nof_rx_streams   = rx_count;
  dst.config.sampling_rate_hz = src.sampling_rate_Hz;
  dst.config.otw_format       = static_cast<uint32_t>(src.otw_format);
  dst.config.tx_mode          = static_cast<uint32_t>(src.tx_mode);
  dst.config.power_ramping_us = src.power_ramping_us;
  dst.config.has_b2_args      = src.args.find("type=b2") != std::string::npos ? 1U : 0U;
}

} // namespace radio_zig_detail
} // namespace srsran

#endif
