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

#include "srsran/ofh/ecpri/ecpri_packet_builder.h"
#include "../support/network_order_binary_serializer.h"
#include "srsran/ofh/ecpri/ecpri_constants.h"
#include "srsran/ofh/ecpri/ecpri_packet_properties.h"
#include "srsran/support/srsran_assert.h"
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif

namespace srsran {
namespace ecpri {

#ifndef SRSRAN_USE_ZIG_OFH
inline uint8_t get_first_byte_in_common_header(bool concatenate = false)
{
  srsran_assert(!concatenate, "eCPRI concatenation is currently not supported");

  uint8_t header = 0;
  header |= uint8_t(ECPRI_PROTOCOL_REVISION) << 4;
  header |= uint8_t(concatenate ? 1U : 0U);

  return header;
}
#endif

/// eCPRI packet builder implementation.
class packet_builder_impl : public packet_builder
{
public:
  // See interface for documentation.
  units::bytes get_header_size(message_type msg_type) const override
  {
    switch (msg_type) {
      case message_type::rt_control_data:
        return ECPRI_COMMON_HEADER_SIZE + ECPRI_REALTIME_CONTROL_PACKET_FIELDS_SIZE;
      case message_type::iq_data:
        return ECPRI_COMMON_HEADER_SIZE + ECPRI_IQ_DATA_PACKET_FIELDS_SIZE;
    }

    return ECPRI_COMMON_HEADER_SIZE;
  }

  // See interface for documentation.
  void build_control_packet(span<uint8_t> buffer, const realtime_control_parameters& msg_params) override
  {
    units::bytes payload_size(buffer.size());
    payload_size -= ECPRI_COMMON_HEADER_SIZE;
#ifdef SRSRAN_USE_ZIG_OFH
    int32_t written = srsran_ofh_zig_ecpri_build_header(buffer.data(),
                                                         buffer.size(),
                                                         static_cast<uint8_t>(message_type::rt_control_data),
                                                         payload_size.value(),
                                                         msg_params.rtc_id,
                                                         msg_params.seq_id);
    srsran_assert(written == static_cast<int32_t>((ECPRI_COMMON_HEADER_SIZE + ECPRI_REALTIME_CONTROL_PACKET_FIELDS_SIZE).value()),
                  "Zig eCPRI header build failed");
#else
    ofh::network_order_binary_serializer serializer(buffer.data());
    serializer.write(get_first_byte_in_common_header());
    serializer.write(static_cast<uint8_t>(message_type::rt_control_data));
    serializer.write(static_cast<uint16_t>(payload_size.value()));
    serializer.write(msg_params.rtc_id);
    serializer.write(msg_params.seq_id);
#endif
  }

  // See interface for documentation.
  void build_data_packet(span<uint8_t> buffer, const iq_data_parameters& msg_params) override
  {
    units::bytes payload_size(buffer.size());
    payload_size -= ECPRI_COMMON_HEADER_SIZE;
#ifdef SRSRAN_USE_ZIG_OFH
    int32_t written = srsran_ofh_zig_ecpri_build_header(buffer.data(),
                                                         buffer.size(),
                                                         static_cast<uint8_t>(message_type::iq_data),
                                                         payload_size.value(),
                                                         msg_params.pc_id,
                                                         msg_params.seq_id);
    srsran_assert(
        written == static_cast<int32_t>((ECPRI_COMMON_HEADER_SIZE + ECPRI_IQ_DATA_PACKET_FIELDS_SIZE).value()),
        "Zig eCPRI header build failed");
#else
    ofh::network_order_binary_serializer serializer(buffer.data());
    serializer.write(get_first_byte_in_common_header());
    serializer.write(static_cast<uint8_t>(message_type::iq_data));
    serializer.write(static_cast<uint16_t>(payload_size.value()));
    serializer.write(msg_params.pc_id);
    serializer.write(msg_params.seq_id);
#endif
  }
};

} // namespace ecpri
} // namespace srsran
