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

#include "gtpu_pdu.h"
#ifdef SRSRAN_USE_ZIG_UP
#include "srsran/zig/up.h"
#endif
#include "gtpu_tunnel_logger.h"
#include "srsran/support/bit_encoding.h"

using namespace srsran;

static bool gtpu_read_ext_header(bit_decoder&                decoder,
                                 gtpu_extension_header&      ext,
                                 gtpu_extension_header_type& next_extension_header_type,
                                 gtpu_tunnel_logger&         logger);

static bool gtpu_write_ext_header(bit_encoder&                 encoder,
                                  const gtpu_extension_header& ext,
                                  gtpu_extension_header_type   next_extension_header_type,
                                  gtpu_tunnel_logger&          logger);

static void gtpu_unpack_ext_header_type(bit_decoder& decoder, gtpu_extension_header_type& type);

static uint16_t gtpu_get_length(const gtpu_header& header, const byte_buffer& sdu);

/****************************************************************************
 * Header pack/unpack helper functions
 * Ref: 3GPP TS 29.281 v10.1.0 Section 5
 ***************************************************************************/
bool srsran::gtpu_write_header(byte_buffer& pdu, const gtpu_header& header, gtpu_tunnel_logger& logger)
{
  // flags
  if (!gtpu_supported_flags_check(header, logger)) {
    logger.log_error("Unhandled GTP-U flags. {}", header.flags);
    return false;
  }

  // msg type
  if (!gtpu_supported_msg_type_check(header, logger)) {
    logger.log_error("Unhandled GTP-U message type. msg_type={:#x}", header.message_type);
    return false;
  }

  byte_buffer hdr_buf;
  bool        pack_ok = true;
#ifdef SRSRAN_USE_ZIG_UP
  srsran_up_zig_gtpu_header_encode_info info{};
  info.version              = header.flags.version;
  info.protocol_type        = header.flags.protocol_type;
  info.ext_hdr              = header.ext_list.empty() ? 0U : 1U;
  info.seq_number_present   = header.flags.seq_number ? 1U : 0U;
  info.n_pdu_present        = header.flags.n_pdu ? 1U : 0U;
  info.message_type         = header.message_type;
  info.length               = gtpu_get_length(header, pdu);
  info.teid                 = header.teid.value();
  info.seq_number           = header.seq_number;
  info.n_pdu                = header.n_pdu;
  info.next_ext_hdr_type    = header.ext_list.empty()
                                  ? static_cast<uint32_t>(gtpu_extension_header_type::no_more_extension_headers)
                                  : static_cast<uint32_t>(header.ext_list[0].extension_header_type);
  uint8_t        hdr_bytes[12] = {};
  const uint32_t base_len      = srsran_up_zig_gtpu_encode_header(&info, hdr_bytes, sizeof(hdr_bytes));
  if (base_len == 0) {
    pack_ok = false;
  } else {
    pack_ok &= hdr_buf.append(span<const uint8_t>(hdr_bytes, base_len));
  }
  bit_encoder encoder{hdr_buf};
#else
  bit_encoder encoder{hdr_buf};

  // Flags
  pack_ok &= encoder.pack(header.flags.version, 3);
  pack_ok &= encoder.pack(header.flags.protocol_type, 1);
  pack_ok &= encoder.pack(0, 1);                               // Reserved
  pack_ok &= encoder.pack(header.ext_list.empty() ? 0 : 1, 1); // E
  pack_ok &= encoder.pack(header.flags.seq_number ? 1 : 0, 1); // S
  pack_ok &= encoder.pack(header.flags.n_pdu ? 1 : 0, 1);      // PN

  // Message type
  pack_ok &= encoder.pack(header.message_type, 8);

  // Length
  uint16_t length = gtpu_get_length(header, pdu);
  pack_ok &= encoder.pack(length, 16);

  // TEID
  pack_ok &= encoder.pack(header.teid.value(), 32);

  // Optional header fields
  if ((not header.ext_list.empty()) || header.flags.seq_number || header.flags.n_pdu) {
    // Sequence Number
    pack_ok &= encoder.pack(header.seq_number, 16);

    // N-PDU
    pack_ok &= encoder.pack(header.n_pdu, 8);

    // Next Extension Header Type
    if (header.ext_list.empty()) {
      pack_ok &= encoder.pack(static_cast<uint8_t>(gtpu_extension_header_type::no_more_extension_headers), 8);
    } else {
      pack_ok &= encoder.pack(static_cast<uint8_t>(header.ext_list[0].extension_header_type), 8);
    }
  }
#endif

  if (!pack_ok) {
    logger.log_error("Failed to pack GTP-U header. teid={} hdr_len={}", header.teid, hdr_buf.length());
    return false;
  }

  // Write header extensions
  for (unsigned i = 0; i < header.ext_list.size() && pack_ok; ++i) {
    if (i == (header.ext_list.size() - 1)) {
      pack_ok &= gtpu_write_ext_header(
          encoder, header.ext_list[i], gtpu_extension_header_type::no_more_extension_headers, logger);
    } else {
      pack_ok &=
          gtpu_write_ext_header(encoder, header.ext_list[i], header.ext_list[i + 1].extension_header_type, logger);
    }
  }

  if (!pack_ok) {
    logger.log_error("Failed to pack GTP-U extension header. teid={} hdr_len={}", header.teid, hdr_buf.length());
    return false;
  }

  uint32_t hdr_len = hdr_buf.length();
  pack_ok          = pdu.prepend(std::move(hdr_buf));
  if (!pack_ok) {
    logger.log_error("Failed to pack GTP-U payload. teid={} hdr_len={} pdu_len={}", header.teid, hdr_len, pdu.length());
    return false;
  }

  return true;
}

bool srsran::gtpu_write_ie_recovery(byte_buffer& pdu, gtpu_ie_recovery& ie_recovery, gtpu_tunnel_logger& logger)
{
#ifdef SRSRAN_USE_ZIG_UP
  uint8_t        bytes[2] = {};
  const uint32_t len      = srsran_up_zig_gtpu_encode_ie_recovery(ie_recovery.restart_counter, bytes, sizeof(bytes));
  if (len != 2) {
    return false;
  }
  return pdu.append(span<const uint8_t>(bytes, len));
#else

  logger.log_debug("Writing IE recovery. restart_counter={}", ie_recovery.restart_counter);
  bit_encoder enc{pdu};
  bool        pack_ok = true;
  pack_ok &= enc.pack(static_cast<uint8_t>(gtpu_information_element_type::recovery), 8); // type
  pack_ok &= enc.pack(ie_recovery.restart_counter, 8);                                   // restart counter
  return pack_ok;
#endif
}

bool srsran::gtpu_write_ie_private_extension(byte_buffer&               pdu,
                                             gtpu_ie_private_extension& ie_priv_ext,
                                             gtpu_tunnel_logger&        logger)
{
#ifdef SRSRAN_USE_ZIG_UP
  const uint8_t* value     = ie_priv_ext.extension_value.empty() ? nullptr : ie_priv_ext.extension_value.data();
  uint8_t        bytes[5 + GTPU_PRIVATE_EXTENSION_VALUE_LENGTH] = {};
  const uint32_t len = srsran_up_zig_gtpu_encode_ie_private_extension(ie_priv_ext.extension_identifier,
                                                                      value,
                                                                      ie_priv_ext.extension_value.size(),
                                                                      bytes,
                                                                      sizeof(bytes));
  if (len == 0) {
    return false;
  }
  return pdu.append(span<const uint8_t>(bytes, len));
#else

  logger.log_debug("Writing IE private extension.");
  bit_encoder enc{pdu};
  bool        pack_ok = true;
  pack_ok &= enc.pack(static_cast<uint8_t>(gtpu_information_element_type::private_extension), 8); // type
  pack_ok &= enc.pack(static_cast<uint16_t>(ie_priv_ext.extension_value.size() + 2), 16);         // length
  pack_ok &= enc.pack(ie_priv_ext.extension_identifier, 16);                                      // ext. identifier
  for (const uint8_t& v : ie_priv_ext.extension_value) {                                          // ext. value
    pack_ok &= enc.pack(v, 8);
  }
  return pack_ok;
#endif
}

#ifndef SRSRAN_USE_ZIG_UP
static bool gtpu_read_ie_type(gtpu_information_element_type& ie_type, bit_decoder& dec, srslog::basic_logger& logger)
{
  bool read_ok = true;
  read_ok &= dec.unpack(reinterpret_cast<std::underlying_type_t<gtpu_information_element_type>&>(ie_type), 8);
  return read_ok;
}

static bool gtpu_read_ie_teid_i(gtpu_ie_teid_i& ie, bit_decoder& dec, srslog::basic_logger& logger)
{
  bool read_ok = true;
  read_ok &= dec.unpack(ie.teid_i, 32);
  return read_ok;
}

static bool
gtpu_read_ie_gtpu_peer_address(gtpu_ie_gtpu_peer_address& ie, bit_decoder& dec, srslog::basic_logger& logger)
{
  bool     read_ok = true;
  uint16_t length  = 0;
  read_ok &= dec.unpack(length, 16);
  if (!read_ok) {
    logger.warning("Failed to read IE GTP-U peer address: Cannot read length.");
    return false;
  }
  switch (length) {
    case 4:
      ie.gtpu_peer_address = gtpu_ie_gtpu_peer_address::ipv4_addr_t{};
      read_ok &= dec.unpack_bytes(std::get<gtpu_ie_gtpu_peer_address::ipv4_addr_t>(ie.gtpu_peer_address));
      break;
    case 16:
      ie.gtpu_peer_address = gtpu_ie_gtpu_peer_address::ipv6_addr_t{};
      read_ok &= dec.unpack_bytes(std::get<gtpu_ie_gtpu_peer_address::ipv6_addr_t>(ie.gtpu_peer_address));
      break;
    default:
      logger.warning("Failed to read IE GTP-U peer address: Invalid length={}.", length);
      return false;
      break;
  }
  return read_ok;
}

#endif

bool srsran::gtpu_read_teid(uint32_t& teid, const byte_buffer& pdu, srslog::basic_logger& logger)
{
#ifdef SRSRAN_USE_ZIG_UP
  if (pdu.length() < GTPU_BASE_HEADER_LEN) {
    logger.error(pdu.begin(), pdu.end(), "GTP-U PDU is too small. pdu_len={}", pdu.length());
    return false;
  }
  uint8_t  bytes[8] = {};
  for (size_t i = 0; i != sizeof(bytes); ++i) {
    bytes[i] = pdu[i];
  }
  uint32_t read_teid = 0;
  if (srsran_up_zig_gtpu_read_teid(bytes, sizeof(bytes), &read_teid) == 0) {
    return false;
  }
  teid = read_teid;
  return true;
#else

  if (pdu.length() < GTPU_BASE_HEADER_LEN) {
    logger.error(pdu.begin(), pdu.end(), "GTP-U PDU is too small. pdu_len={}", pdu.length());
    return false;
  }
  teid                          = {};
  byte_buffer_reader pdu_reader = pdu;
  pdu_reader += 4;
  for (int i = 3; i >= 0; --i) {
    teid |= (*pdu_reader << (i * 8U));
    ++pdu_reader;
  }
  return true;
#endif
}

bool srsran::gtpu_dissect_pdu(gtpu_dissected_pdu& dissected_pdu, byte_buffer raw_pdu, gtpu_tunnel_logger& logger)
{
  if (raw_pdu.length() < GTPU_BASE_HEADER_LEN) {
    logger.log_error(raw_pdu.begin(), raw_pdu.end(), "GTP-U PDU is too small. pdu_len={}", raw_pdu.length());
    return false;
  }

  dissected_pdu.buf = std::move(raw_pdu);
  bit_decoder decoder{dissected_pdu.buf};
#ifdef SRSRAN_USE_ZIG_UP
  uint8_t        header_bytes[12] = {};
  const size_t   copy_len = dissected_pdu.buf.length() < sizeof(header_bytes) ? dissected_pdu.buf.length()
                                                                               : sizeof(header_bytes);
  for (size_t i = 0; i != copy_len; ++i) {
    header_bytes[i] = dissected_pdu.buf[i];
  }
  srsran_up_zig_gtpu_header_info hdr_info{};
  srsran_up_zig_gtpu_decode_header(header_bytes, copy_len, &hdr_info);
  dissected_pdu.hdr.flags.version       = static_cast<uint8_t>(hdr_info.version);
  dissected_pdu.hdr.flags.protocol_type = static_cast<uint8_t>(hdr_info.protocol_type);
  dissected_pdu.hdr.flags.ext_hdr       = hdr_info.ext_hdr != 0;
  dissected_pdu.hdr.flags.seq_number    = hdr_info.seq_number_present != 0;
  dissected_pdu.hdr.flags.n_pdu         = hdr_info.n_pdu_present != 0;

  if (!gtpu_supported_flags_check(dissected_pdu.hdr, logger)) {
    logger.log_error("Unhandled GTP-U Flags. {}", dissected_pdu.hdr.flags);
    return false;
  }

  dissected_pdu.hdr.message_type = static_cast<uint8_t>(hdr_info.message_type);
  dissected_pdu.hdr.length       = static_cast<uint16_t>(hdr_info.length);
  dissected_pdu.hdr.teid.value() = hdr_info.teid;

  // Validate length before dissecting any optional fields
  const uint16_t expected_length = dissected_pdu.buf.length() - GTPU_BASE_HEADER_LEN;
  if (dissected_pdu.hdr.length != expected_length) {
    logger.log_error("PDU length does not match the length in GTP-U header. hdr_len={}, expected_len={}",
                     dissected_pdu.hdr.length,
                     expected_length);
    return false;
  }

  // Optional header fields
  const bool has_optional =
      dissected_pdu.hdr.flags.ext_hdr || dissected_pdu.hdr.flags.seq_number || dissected_pdu.hdr.flags.n_pdu;
  if (has_optional) {
    if (dissected_pdu.buf.length() < GTPU_EXTENDED_HEADER_LEN) {
      logger.log_error(dissected_pdu.buf.begin(),
                       dissected_pdu.buf.end(),
                       "Extended GTP-U PDU is too small. pdu_len={}",
                       dissected_pdu.buf.length());
      return false;
    }
    dissected_pdu.hdr.seq_number = static_cast<uint16_t>(hdr_info.seq_number);
    dissected_pdu.hdr.n_pdu      = static_cast<uint8_t>(hdr_info.n_pdu);
    dissected_pdu.hdr.next_ext_hdr_type =
        static_cast<gtpu_extension_header_type>(hdr_info.next_ext_hdr_type);
    if (not gtpu_extension_header_comprehension_check(dissected_pdu.hdr.next_ext_hdr_type, logger)) {
      return false;
    }
  }
  decoder.advance_bits(has_optional ? (GTPU_EXTENDED_HEADER_LEN * 8U) : (GTPU_BASE_HEADER_LEN * 8U));
#else

  // Flags
  decoder.unpack(dissected_pdu.hdr.flags.version, 3);
  decoder.unpack(dissected_pdu.hdr.flags.protocol_type, 1);
  uint8_t spare = {};
  decoder.unpack(spare, 1);                              // Reserved
  decoder.unpack(dissected_pdu.hdr.flags.ext_hdr, 1);    // E
  decoder.unpack(dissected_pdu.hdr.flags.seq_number, 1); // S
  decoder.unpack(dissected_pdu.hdr.flags.n_pdu, 1);      // PN

  // Check supported flags
  if (!gtpu_supported_flags_check(dissected_pdu.hdr, logger)) {
    logger.log_error("Unhandled GTP-U Flags. {}", dissected_pdu.hdr.flags);
    return false;
  }

  // Message type
  decoder.unpack(dissected_pdu.hdr.message_type, 8);

  // Length
  decoder.unpack(dissected_pdu.hdr.length, 16);

  // TEID
  decoder.unpack(dissected_pdu.hdr.teid.value(), 32);

  // Validate length before dissecting any optional fields
  uint16_t expected_length = dissected_pdu.buf.length() - GTPU_BASE_HEADER_LEN;
  if (dissected_pdu.hdr.length != expected_length) {
    logger.log_error("PDU length does not match the length in GTP-U header. hdr_len={}, expected_len={}",
                     dissected_pdu.hdr.length,
                     expected_length);
    return false;
  }

  // Optional header fields
  if (dissected_pdu.hdr.flags.ext_hdr || dissected_pdu.hdr.flags.seq_number || dissected_pdu.hdr.flags.n_pdu) {
    // Sanity check PDU length
    if (dissected_pdu.buf.length() < GTPU_EXTENDED_HEADER_LEN) {
      logger.log_error(dissected_pdu.buf.begin(),
                       dissected_pdu.buf.end(),
                       "Extended GTP-U PDU is too small. pdu_len={}",
                       dissected_pdu.buf.length());
      return false;
    }

    // Sequence Number
    decoder.unpack(dissected_pdu.hdr.seq_number, 16);

    // N-PDU
    decoder.unpack(dissected_pdu.hdr.n_pdu, 8);

    // Next Extension Header Type
    gtpu_unpack_ext_header_type(decoder, dissected_pdu.hdr.next_ext_hdr_type);

    if (not gtpu_extension_header_comprehension_check(dissected_pdu.hdr.next_ext_hdr_type, logger)) {
      return false;
    }
  }

#endif

  // Read Header Extensions
  if (dissected_pdu.hdr.flags.ext_hdr) {
    if (dissected_pdu.hdr.next_ext_hdr_type == gtpu_extension_header_type::no_more_extension_headers) {
      logger.log_error(dissected_pdu.buf.begin(),
                       dissected_pdu.buf.end(),
                       "E flag is set, but there are no further extensions. pdu_len={}",
                       dissected_pdu.buf.length());
      return false;
    }
    gtpu_extension_header_type next_extension_header_type = dissected_pdu.hdr.next_ext_hdr_type;
    do {
      gtpu_extension_header ext = {};
      ext.extension_header_type = next_extension_header_type;
      if (not gtpu_extension_header_comprehension_check(ext.extension_header_type, logger)) {
        return false;
      }
      if (!gtpu_read_ext_header(decoder, ext, next_extension_header_type, logger)) {
        return false;
      }
      if (dissected_pdu.hdr.ext_list.size() < dissected_pdu.hdr.ext_list.capacity()) {
        dissected_pdu.hdr.ext_list.push_back(ext);
      } else {
        logger.log_error("PDU exceeds the supported number of header extensions. capacity={}",
                         dissected_pdu.hdr.ext_list.capacity());
        return false;
      }

    } while (next_extension_header_type != gtpu_extension_header_type::no_more_extension_headers);
  }

  // Save header length
  dissected_pdu.hdr_len = decoder.nof_bytes();

  return true;
}

static bool gtpu_read_ext_header(bit_decoder&                decoder,
                                 gtpu_extension_header&      ext,
                                 gtpu_extension_header_type& next_extension_header_type,
                                 gtpu_tunnel_logger&         logger)
{
  // TODO check valid read extension types

  // Extract length indicator
  uint8_t length = 0;
  decoder.unpack(length, 8);

  // TODO check valid length for the extension type

  // The payload size is four bytes per the indicated length,
  // minus one byte for the length field and one for the next
  // extension header type. See section 5.2.1 of 29.281.
  uint16_t payload = length * 4 - 2;

  // TODO check max size

  // Extract view to container
  ext.container = decoder.unpack_aligned_bytes(payload);

  // Extract next extension header type
  gtpu_unpack_ext_header_type(decoder, next_extension_header_type);
  return true;
}

static bool gtpu_write_ext_header(bit_encoder&                 encoder,
                                  const gtpu_extension_header& ext,
                                  gtpu_extension_header_type   next_extension_header_type,
                                  gtpu_tunnel_logger&          logger)
{
  // TODO check valid write extension types

  uint8_t payload = 1 + ext.container.length() + 1;
  srsran_assert(payload % 4 == 0, "Invalid GTP-U extension size. payload={}", payload);

  uint8_t length  = payload / 4;
  bool    pack_ok = true;
  // Pack length
  pack_ok &= encoder.pack(length, 8);

  // Pack container
  pack_ok &= encoder.pack_bytes(ext.container);

  // Pack next header extension type
  pack_ok &= encoder.pack(static_cast<uint8_t>(next_extension_header_type), 8);
  return pack_ok;
}

static void gtpu_unpack_ext_header_type(bit_decoder& decoder, gtpu_extension_header_type& type)
{
  uint8_t tmp = 0;
  decoder.unpack(tmp, 8);
  type = static_cast<gtpu_extension_header_type>(tmp);
}

/// Supported feature helpers
bool srsran::gtpu_supported_flags_check(const gtpu_header& header, gtpu_tunnel_logger& logger)
{
#ifdef SRSRAN_USE_ZIG_UP
  if (srsran_up_zig_gtpu_flags_valid(
          header.flags.version,
          header.flags.protocol_type,
          header.flags.n_pdu ? 1 : 0) == 0) {
    logger.log_error("Unhandled GTP-U flags. {}", header.flags);
    return false;
  }
  return true;
#else
  // flags
  if (header.flags.version != GTPU_FLAGS_VERSION_V1) {
    logger.log_error("Unhandled GTP-U version. {}", header.flags);
    return false;
  }
  if (header.flags.protocol_type != GTPU_FLAGS_GTP_PROTOCOL) {
    logger.log_error("Unhandled protocol type. {}", header.flags);
    return false;
  }
  if (header.flags.n_pdu) {
    logger.log_error("Unhandled packet number. {}", header.flags);
    return false;
  }
  return true;
#endif
}

bool srsran::gtpu_supported_msg_type_check(const gtpu_header& header, gtpu_tunnel_logger& logger)
{
#ifdef SRSRAN_USE_ZIG_UP
  if (srsran_up_zig_gtpu_msg_type_valid(header.message_type) == 0) {
    logger.log_error("Unhandled message type. msg_type={:#x}", header.message_type);
    return false;
  }
  return true;
#else
  // msg_tpye
  if (header.message_type != GTPU_MSG_DATA_PDU && header.message_type != GTPU_MSG_ECHO_REQUEST &&
      header.message_type != GTPU_MSG_ECHO_RESPONSE && header.message_type != GTPU_MSG_ERROR_INDICATION &&
      header.message_type != GTPU_MSG_END_MARKER) {
    logger.log_error("Unhandled message type. msg_type={:#x}", header.message_type);
    return false;
  }
  return true;
#endif
}

bool srsran::gtpu_extension_header_comprehension_check(const gtpu_extension_header_type& type,
                                                       gtpu_tunnel_logger&               logger)
{
#ifdef SRSRAN_USE_ZIG_UP
  if (type == gtpu_extension_header_type::reserved_0 || type == gtpu_extension_header_type::reserved_1 ||
      type == gtpu_extension_header_type::reserved_2 || type == gtpu_extension_header_type::reserved_3) {
    return false;
  }
  if (srsran_up_zig_gtpu_ext_comprehension_check(static_cast<uint8_t>(type)) != 0) {
    return true;
  }
  logger.log_debug("Extension header not comprehended. type={}", type);
  logger.log_error("Extension header not comprehended. type={}", type);
  return false;
#else
  switch (type) {
    case gtpu_extension_header_type::no_more_extension_headers:
      return true;
    case gtpu_extension_header_type::service_class_indicator:
    case gtpu_extension_header_type::udp_port:
    case gtpu_extension_header_type::ran_container:
    case gtpu_extension_header_type::long_pdcp_pdu_number_0:
    case gtpu_extension_header_type::long_pdcp_pdu_number_1:
    case gtpu_extension_header_type::xw_ran_container:
      break;
    case gtpu_extension_header_type::nr_ran_container:
    case gtpu_extension_header_type::pdu_session_container:
      return true;
    case gtpu_extension_header_type::pdcp_pdu_number:
      return true; // TODO add actual support for PDCP PDU number
    case gtpu_extension_header_type::reserved_0:
    case gtpu_extension_header_type::reserved_1:
    case gtpu_extension_header_type::reserved_2:
    case gtpu_extension_header_type::reserved_3:
      return false;
    default:
      break;
  }
  logger.log_debug("Extension header not comprehended. type={}", type);

  uint8_t comp = static_cast<uint8_t>(type) >> 6U;
  bool    comp_not_needed =
      !(comp == static_cast<uint8_t>(gtpu_comprehension::required_at_endpoint_not_intermediate_node) ||
        comp == static_cast<uint8_t>(gtpu_comprehension::required_at_endpoint_and_intermediate_node));
  if (comp_not_needed) {
    logger.log_debug("Extension header not comprehended. type={}", type);
  } else {
    logger.log_error("Extension header not comprehended. type={}", type);
  }
  return comp_not_needed;
#endif
}

byte_buffer srsran::gtpu_extract_msg(gtpu_dissected_pdu&& dissected_pdu)
{
  dissected_pdu.buf.trim_head(dissected_pdu.hdr_len);
  return std::move(dissected_pdu.buf);
}

bool srsran::gtpu_read_msg_error_indication(gtpu_msg_error_indication& error_indication,
                                            const byte_buffer&         pdu,
                                            srslog::basic_logger&      logger)
{
#ifdef SRSRAN_USE_ZIG_UP
  uint8_t bytes[24] = {};
  const size_t copy_len = pdu.length() < sizeof(bytes) ? pdu.length() : sizeof(bytes);
  for (size_t i = 0; i != copy_len; ++i) {
    bytes[i] = pdu[i];
  }
  srsran_up_zig_gtpu_error_indication result{};
  srsran_up_zig_gtpu_decode_error_indication(bytes, copy_len, &result);
  switch (result.code) {
    case 0:
      break;
    case 1:
      logger.error("Unexpected or misplaced IE type in error indication. ie_type={}", result.bad_ie_type);
      return false;
    case 3:
      logger.warning("Failed to read IE GTP-U peer address: Cannot read length.");
      return false;
    case 4:
      logger.warning("Failed to read IE GTP-U peer address: Invalid length={}.", result.peer_addr_len);
      return false;
    default:
      return false;
  }
  error_indication.teid_i.teid_i = result.teid_i;
  if (result.peer_addr_len == 4) {
    gtpu_ie_gtpu_peer_address::ipv4_addr_t addr = {};
    for (size_t i = 0; i != 4; ++i) {
      addr[i] = result.peer_addr[i];
    }
    error_indication.gtpu_peer_address.gtpu_peer_address = addr;
  } else if (result.peer_addr_len == 16) {
    gtpu_ie_gtpu_peer_address::ipv6_addr_t addr = {};
    for (size_t i = 0; i != 16; ++i) {
      addr[i] = result.peer_addr[i];
    }
    error_indication.gtpu_peer_address.gtpu_peer_address = addr;
  } else {
    return false;
  }
  return true;
#else

  bool                          read_ok = true;
  bit_decoder                   decoder = bit_decoder{pdu};
  gtpu_information_element_type ie_type = {};

  // Read TEID I
  read_ok &= gtpu_read_ie_type(ie_type, decoder, logger);
  if (ie_type != gtpu_information_element_type::tunnel_endpoint_identifier_data_i) {
    logger.error("Unexpected or misplaced IE type in error indication. ie_type={}", fmt::underlying(ie_type));
    return false;
  }
  read_ok &= gtpu_read_ie_teid_i(error_indication.teid_i, decoder, logger);

  // Read GTP-U peer address
  read_ok &= gtpu_read_ie_type(ie_type, decoder, logger);
  if (ie_type != gtpu_information_element_type::gsn_address) {
    logger.error("Unexpected or misplaced IE type in error indication. ie_type={}", fmt::underlying(ie_type));
    return false;
  }
  read_ok &= gtpu_read_ie_gtpu_peer_address(error_indication.gtpu_peer_address, decoder, logger);

  // TODO: Read optional private extension

  return read_ok;
#endif
}

static uint16_t gtpu_get_length(const gtpu_header& header, const byte_buffer& sdu)
{
#ifdef SRSRAN_USE_ZIG_UP
  const bool has_optional = (not header.ext_list.empty()) || header.flags.seq_number || header.flags.n_pdu;
  uint32_t ext_bytes = 0;
  for (const gtpu_extension_header& ext : header.ext_list) {
    ext_bytes += ext.container.length();
  }
  return static_cast<uint16_t>(srsran_up_zig_gtpu_get_length(
      sdu.length(), has_optional ? 1 : 0, header.ext_list.size(), ext_bytes));
#else
  uint16_t len = sdu.length();

  if ((not header.ext_list.empty()) || header.flags.seq_number || header.flags.n_pdu) {
    len += 4; // 4 bytes for optional part of the header
  }

  // extension header(s)
  for (const gtpu_extension_header& ext : header.ext_list) {
    len += 2; // 2 bytes for extension header/trailer
    len += ext.container.length();
  }

  return len;
#endif
}
