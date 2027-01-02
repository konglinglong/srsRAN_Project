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

#include "ofh_uplane_message_decoder_impl.h"
#include "srsran/srslog/logger.h"
#include "../support/network_order_binary_deserializer.h"
#include "srsran/support/compiler.h"
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif

namespace srsran {
namespace ofh {

class iq_decompressor;
class network_order_binary_deserializer;

/// Open Fronthaul User-Plane message decoder implementation with dynamic IQ compression.
class uplane_message_decoder_dynamic_compression_impl : public uplane_message_decoder_impl
{
public:
  uplane_message_decoder_dynamic_compression_impl(srslog::basic_logger&            logger_,
                                                  subcarrier_spacing               scs_,
                                                  unsigned                         nof_symbols_,
                                                  unsigned                         ru_nof_prbs_,
                                                  unsigned                         sector_id_,
                                                  std::unique_ptr<iq_decompressor> decompressor_) :
    uplane_message_decoder_impl(logger_, scs_, nof_symbols_, ru_nof_prbs_, sector_id_, std::move(decompressor_))
  {
  }

private:
  // See parent for documentation.
  decoded_section_status decode_compression_header(decoder_uplane_section_params&     results,
                                                   network_order_binary_deserializer& deserializer) override
  {
    if (SRSRAN_UNLIKELY(deserializer.remaining_bytes() < 2 * sizeof(uint8_t))) {
      logger.info("Sector#{}: received an Open Fronthaul packet with size of '{}' bytes that is smaller than the user "
                  "data compression header length",
                  sector_id,
                  deserializer.remaining_bytes());
      return uplane_message_decoder_impl::decoded_section_status::incomplete;
    }
#ifdef SRSRAN_USE_ZIG_OFH
    uint8_t                             value = deserializer.read<uint8_t>();
    srsran_ofh_zig_compr_header_decoded decoded = {};
    const int32_t                       status  = srsran_ofh_zig_decode_dynamic_compr_header(value, &decoded);
    if (SRSRAN_UNLIKELY(status == 1)) {
      logger.info("Sector#{}: detected malformed Open Fronthaul message as the decoded compression type '{}' is invalid",
                  sector_id,
                  value & 0x0f);
      return uplane_message_decoder_impl::decoded_section_status::malformed;
    }
    srsran_assert(status == 0, "Zig OFH dynamic compression header decode failed with status {}", status);
    results.ud_comp_hdr.type       = to_compression_type(decoded.compr_type);
    results.ud_comp_hdr.data_width = decoded.data_width;
    deserializer.advance(1U);
    return uplane_message_decoder_impl::decoded_section_status::ok;
#else
    uint8_t value            = deserializer.read<uint8_t>();
    results.ud_comp_hdr.type = to_compression_type(value & 0x0f);
    if (SRSRAN_UNLIKELY(results.ud_comp_hdr.type == compression_type::reserved)) {
      logger.info("Sector#{}: detected malformed Open Fronthaul message as the decoded compression type '{}' is invalid",
                  sector_id,
                  value & 0x0f);
      return uplane_message_decoder_impl::decoded_section_status::malformed;
    }
    unsigned data_width            = value >> 4U;
    results.ud_comp_hdr.data_width = (data_width == 0) ? MAX_IQ_WIDTH : data_width;
    deserializer.advance(1U);
    return uplane_message_decoder_impl::decoded_section_status::ok;
#endif
  }
};

} // namespace ofh
} // namespace srsran
