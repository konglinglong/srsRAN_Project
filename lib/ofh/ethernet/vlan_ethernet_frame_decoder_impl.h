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

#include "srsran/ofh/ethernet/vlan_ethernet_frame_decoder.h"
#include "srsran/srslog/logger.h"
#include "../support/network_order_binary_deserializer.h"
#include "ethernet_constants.h"
#include "srsran/support/compiler.h"
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif

namespace srsran {
namespace ether {

/// Implementation for the VLAN Ethernet frame decoder.
class vlan_frame_decoder_impl : public vlan_frame_decoder
{
public:
  vlan_frame_decoder_impl(srslog::basic_logger& logger_, unsigned sector_id_) : logger(logger_), sector_id(sector_id_)
  {
  }

  // See interface for documentation.
  span<const uint8_t> decode(span<const uint8_t> frame, vlan_frame_params& eth_params) override
  {
    static constexpr unsigned MIN_ETH_LEN = 64;
#ifdef SRSRAN_USE_ZIG_OFH
    srsran_ofh_zig_eth_header hdr = {};
    if (srsran_ofh_zig_decode_eth_header(frame.data(), frame.size(), &hdr) == 0) {
      logger.debug("Sector #{}: Dropped received Ethernet frame of size '{}' bytes as it is below the minimum allowed "
                   "size of '{}' bytes",
                   sector_id,
                   frame.size(),
                   MIN_ETH_LEN);
      return {};
    }
    for (unsigned i = 0; i != ETH_ADDR_LEN; ++i) {
      eth_params.mac_dst_address[i] = hdr.dst_mac[i];
      eth_params.mac_src_address[i] = hdr.src_mac[i];
    }
    eth_params.eth_type = static_cast<uint16_t>(hdr.eth_type);
    return frame.last(frame.size() - hdr.payload_offset);
#else
    if (SRSRAN_UNLIKELY(frame.size() < MIN_ETH_LEN)) {
      logger.debug("Sector #{}: Dropped received Ethernet frame of size '{}' bytes as it is below the minimum allowed "
                   "size of '{}' bytes",
                   sector_id,
                   frame.size(),
                   MIN_ETH_LEN);
      return {};
    }
    ofh::network_order_binary_deserializer deserializer(frame);
    deserializer.read(eth_params.mac_dst_address);
    deserializer.read(eth_params.mac_src_address);
    eth_params.eth_type = deserializer.read<uint16_t>();
    return frame.last(frame.size() - deserializer.get_offset());
#endif
  }

private:
  srslog::basic_logger& logger;
  const unsigned        sector_id;
};

} // namespace ether
} // namespace srsran
