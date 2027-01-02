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

#include "srsran/ofh/ethernet/ethernet_frame_builder.h"
#include "../support/network_order_binary_serializer.h"
#include "ethernet_constants.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif

namespace srsran {
namespace ether {

/// Implementation for the VLAN Ethernet frame builder.
class vlan_frame_builder_impl : public frame_builder
{
public:
  /// Constructor.
  ///
  /// \param[in] eth_params Ethernet message parameters.
  explicit vlan_frame_builder_impl(const vlan_frame_params& eth_params_) : eth_params(eth_params_)
  {
    srsran_assert(eth_params.tci.has_value(), "Expected TCI field");
  }

  // See interface for documentation.
  units::bytes get_header_size() const override { return ETH_HEADER_SIZE + ETH_VLAN_TAG_SIZE; }

  // See interface for documentation.
  void build_frame(span<uint8_t> buffer) override
  {
#ifdef SRSRAN_USE_ZIG_OFH
    int32_t written = srsran_ofh_zig_build_eth_header(buffer.data(),
                                                      buffer.size(),
                                                      eth_params.mac_dst_address.data(),
                                                      eth_params.mac_src_address.data(),
                                                      1,
                                                      *eth_params.tci,
                                                      eth_params.eth_type);
    srsran_assert(written == static_cast<int32_t>((ETH_HEADER_SIZE + ETH_VLAN_TAG_SIZE).value()),
                  "Zig Ethernet header build failed");
#else
    ofh::network_order_binary_serializer serializer(buffer.data());
    serializer.write(eth_params.mac_dst_address);
    serializer.write(eth_params.mac_src_address);
    serializer.write(VLAN_TPID);
    serializer.write(*eth_params.tci);
    serializer.write(eth_params.eth_type);
#endif
  }

private:
  /// Ethernet message parameters.
  const vlan_frame_params eth_params;
};

} // namespace ether
} // namespace srsran
