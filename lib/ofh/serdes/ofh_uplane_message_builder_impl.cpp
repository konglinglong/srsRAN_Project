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

#include "ofh_uplane_message_builder_impl.h"
#include "../serdes/ofh_cuplane_constants.h"
#include "../support/network_order_binary_serializer.h"
#include "srsran/ofh/compression/compression_properties.h"
#include "srsran/ofh/compression/iq_compressor.h"
#include "srsran/ran/resource_block.h"
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif

using namespace srsran;
using namespace ofh;

#ifdef SRSRAN_USE_ZIG_OFH

unsigned uplane_message_builder_impl::build_message(span<uint8_t>                buffer,
                                                    span<const cbf16_t>          iq_data,
                                                    const uplane_message_params& params)
{
  srsran_assert(params.sect_type == section_type::type_1, "Unsupported section type");
  srsran_assert(iq_data.size() == params.nof_prb * NOF_SUBCARRIERS_PER_RB,
                "The number of PRBs derived from the IQ samples is '{}' and requested number of PRBs to pack is '{}'",
                iq_data.size() / NOF_SUBCARRIERS_PER_RB,
                params.nof_prb);

  if (SRSRAN_UNLIKELY(logger.debug.enabled())) {
    logger.debug("Packing '{}' PRBs inside a User-Plane message using compression type '{}' and bitwidth '{}'",
                 params.nof_prb,
                 to_string(params.compression_params.type),
                 params.compression_params.data_width);
  }

  uint8_t                          compr_buf[4] = {};
  network_order_binary_serializer  compr_serializer(compr_buf);
  serialize_compression_header(compr_serializer, params.compression_params);
  unsigned compr_len = compr_serializer.get_offset();
  srsran_assert(compr_len <= 2, "Unsupported user compression header length");

  bool has_ud_comp_len =
      srsran_ofh_zig_uplane_ud_comp_len_present(ud_comp_length_support ? 1 : 0,
                                                static_cast<uint32_t>(to_value(params.compression_params.type))) != 0;
  uint32_t ud_comp_len = 0;
  if (has_ud_comp_len) {
    const int32_t len = srsran_ofh_zig_uplane_ud_comp_len(params.compression_params.data_width);
    srsran_assert(len >= 0, "Zig OFH udCompLen calculation failed");
    ud_comp_len = static_cast<uint32_t>(len);
  }

  srsran_ofh_zig_uplane_header_params hdr_params{};
  hdr_params.direction        = to_value(params.direction);
  hdr_params.sfn              = params.slot.sfn();
  hdr_params.subframe         = params.slot.subframe_index();
  hdr_params.slot_subframe    = params.slot.subframe_slot_index();
  hdr_params.symbol_id        = params.symbol_id;
  hdr_params.start_prb        = params.start_prb;
  hdr_params.nof_prb          = params.nof_prb;
  hdr_params.compr_hdr_len    = compr_len;
  hdr_params.compr_hdr[0]     = compr_buf[0];
  hdr_params.compr_hdr[1]     = compr_buf[1];
  hdr_params.has_ud_comp_len  = has_ud_comp_len ? 1U : 0U;
  hdr_params.ud_comp_len      = ud_comp_len;

  int32_t header_bytes = srsran_ofh_zig_uplane_build_header(buffer.data(), buffer.size(), &hdr_params);
  srsran_assert(header_bytes > 0, "Zig U-Plane header build failed");

  const int32_t prb_bytes = srsran_ofh_zig_uplane_prb_iq_data_size(
      params.compression_params.data_width, static_cast<uint32_t>(to_value(params.compression_params.type)));
  srsran_assert(prb_bytes >= 0, "Zig OFH PRB IQ data size calculation failed");
  units::bytes bytes_to_serialize = units::bytes(static_cast<unsigned>(prb_bytes)) * params.nof_prb;
  span<uint8_t> iq_view           = buffer.subspan(static_cast<size_t>(header_bytes), bytes_to_serialize.value());
  compressor.compress(iq_view, iq_data, params.compression_params);

  return static_cast<unsigned>(header_bytes) + bytes_to_serialize.value();
}

#else

/// Encodes data direction, payload version and filter index.
static uint8_t encode_data_direction()
{
  uint8_t octet = 0;
  // Data direction (DL); offset: 7, 1 bit long.
  octet |= uint8_t(to_value(data_direction::downlink)) << 7u;
  // Payload version; offset: 4, 3 bits long.
  octet |= uint8_t(OFH_PAYLOAD_VERSION) << 4u;
  // Filter index is fixed to 0, skip it.

  return octet;
}

/// Encodes subframe index and MSB bits of slot index.
static uint8_t encode_subframe_and_slot(slot_point slot)
{
  uint8_t octet = 0;
  // Subframe index; offset: 4, 4 bits long.
  octet |= uint8_t(slot.subframe_index()) << 4u;
  // Four MSBs of the slot index within 1ms subframe; offset: 4, 6 bits long.
  octet |= uint8_t(slot.subframe_slot_index() >> 2u);

  return octet;
}

/// Encodes remaining LSB bits of the slot index and then symbol index.
static uint8_t encode_slot_lsb_and_symbol(const uplane_message_params& params)
{
  uint8_t octet = 0;
  octet |= uint8_t(params.slot.subframe_slot_index() & 0x3) << 6u;
  octet |= uint8_t(params.symbol_id);

  return octet;
}

/// Encodes and returns the 4 LSB bits section id, the rb bit, number of symbols and the 2 MSB bits of start PRB.
static uint8_t encode_sect_id_rb_symbols(const uplane_message_params& params)
{
  uint8_t octet = 0;
  octet |= uint8_t(rb_id_type::every_rb_used) << 3u;
  octet |= uint8_t(symbol_incr_type::current_symbol_number) << 2u;
  octet |= uint8_t(params.start_prb >> 8u) & 0x3;

  return octet;
}

/// Writes radio application header to the output buffer.
static void build_radio_app_header(network_order_binary_serializer& serializer, const uplane_message_params& params)
{
  // Data direction + payload version + filter index (1 Byte).
  serializer.write(encode_data_direction());

  // Write FrameId (1 Byte) - a counter for 10 ms frames (wrapping period 2.56 seconds), range [0, 256].
  serializer.write(uint8_t(params.slot.sfn()));

  // Write subframe and slot index (1 Byte).
  serializer.write(encode_subframe_and_slot(params.slot));

  // Write 2 LSBs of slot index and symbol index.
  serializer.write(encode_slot_lsb_and_symbol(params));
}

/// Writes section1 header to the output buffer.
static void build_section1_header(network_order_binary_serializer& serializer, const uplane_message_params& params)
{
  // Section ID is fixed to 0.
  serializer.write(uint8_t(0));

  // Write rb, symInc and 2 MSB bits of start PRB.
  serializer.write(encode_sect_id_rb_symbols(params));

  // Write remaining LSBs of start PRB.
  serializer.write(uint8_t(params.start_prb));

  // Write number of PRBs.
  serializer.write(uint8_t((params.nof_prb > std::numeric_limits<uint8_t>::max()) ? 0 : params.nof_prb));
}

void uplane_message_builder_impl::serialize_iq_data(network_order_binary_serializer& serializer,
                                                    span<const cbf16_t>              iq_data,
                                                    unsigned                         nof_prbs,
                                                    const ru_compression_params&     compr_params)
{
  if (SRSRAN_UNLIKELY(logger.debug.enabled())) {
    logger.debug("Packing '{}' PRBs inside a User-Plane message using compression type '{}' and bitwidth '{}'",
                 nof_prbs,
                 to_string(compr_params.type),
                 compr_params.data_width);
  }

  // Serialize compression header.
  serialize_compression_header(serializer, compr_params);

  if (ud_comp_length_support) {
    // The udCompLen field shall only be present for the following compression methods:
    // "BFP + selective RE sending" or "Modulation compression + selective RE sending".
    if (compr_params.type == compression_type::bfp_selective || compr_params.type == compression_type::mod_selective) {
      units::bits prb_iq_data_size_bits(NOF_SUBCARRIERS_PER_RB * 2U * compr_params.data_width);
      uint16_t    udCompLen = prb_iq_data_size_bits.round_up_to_bytes().value();
      serializer.write(udCompLen);
    }
  }

  // Size in bytes of one compressed PRB using the given compression parameters.
  units::bytes prb_size           = get_compressed_prb_size(compr_params);
  units::bytes bytes_to_serialize = prb_size * nof_prbs;

  span<uint8_t> compr_prb_view = serializer.get_view_and_advance(bytes_to_serialize.value());
  compressor.compress(compr_prb_view, iq_data, compr_params);
}

unsigned uplane_message_builder_impl::build_message(span<uint8_t>                buffer,
                                                    span<const cbf16_t>          iq_data,
                                                    const uplane_message_params& params)
{
  srsran_assert(params.sect_type == section_type::type_1, "Unsupported section type");
  srsran_assert(iq_data.size() == params.nof_prb * NOF_SUBCARRIERS_PER_RB,
                "The number of PRBs derived from the IQ samples is '{}' and requested number of PRBs to pack is '{}'",
                iq_data.size() / NOF_SUBCARRIERS_PER_RB,
                params.nof_prb);

  network_order_binary_serializer serializer(buffer.data());

  build_radio_app_header(serializer, params);
  build_section1_header(serializer, params);
  serialize_iq_data(serializer, iq_data, params.nof_prb, params.compression_params);

  return serializer.get_offset();
}

#endif
