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

#include "ofh_uplane_message_builder_impl.h"
#include "../support/network_order_binary_serializer.h"
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif

namespace srsran {
namespace ofh {

class iq_compressor;
class network_order_binary_serializer;

/// Open Fronthaul User-Plane message builder implementation with dynamic IQ compression.
class ofh_uplane_message_builder_dynamic_compression_impl : public uplane_message_builder_impl
{
public:
  ofh_uplane_message_builder_dynamic_compression_impl(srslog::basic_logger& logger_, iq_compressor& compressor_) :
    uplane_message_builder_impl(logger_, compressor_)
  {
  }

  // See interface for documentation.
  units::bytes get_header_size(const ru_compression_params& params) const override
  {
#ifdef SRSRAN_USE_ZIG_OFH
    return units::bytes(srsran_ofh_zig_uplane_compr_header_size(0, static_cast<uint32_t>(to_value(params.type))));
#else
    units::bytes hdr_size(10);
    if (params.type == compression_type::bfp_selective || params.type == compression_type::mod_selective) {
      hdr_size += units::bytes(2);
    }
    return hdr_size;
#endif
  }

private:
  // See parent for documentation.
  void serialize_compression_header(network_order_binary_serializer& serializer,
                                    const ru_compression_params&     params) override
  {
#ifdef SRSRAN_USE_ZIG_OFH
    serializer.write(static_cast<uint8_t>(srsran_ofh_zig_uplane_dynamic_compr_header(
        params.data_width, static_cast<uint32_t>(to_value(params.type)))));
#else
    uint8_t value = 0U;
    value |= uint8_t(params.data_width == 16 ? 0 : params.data_width) << 4U;
    value |= uint8_t(to_value(params.type));
    serializer.write(value);
#endif
    serializer.write(uint8_t(0));
  }
};

} // namespace ofh
} // namespace srsran
