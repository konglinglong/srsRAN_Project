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

#include "mac_ul_sch_pdu.h"
#include "srsran/srslog/srslog.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif

using namespace srsran;

error_type<std::string> mac_ul_sch_subpdu::unpack(const byte_buffer& subpdu)
{
  byte_buffer_reader reader = subpdu;
  return unpack(reader);
}

error_type<std::string> mac_ul_sch_subpdu::unpack(byte_buffer_reader& subpdu_reader)
{
  unsigned subpdu_len = subpdu_reader.length();
#ifdef SRSRAN_USE_ZIG_MAC
  if (subpdu_len == 0) {
    return make_unexpected(std::string{"Empty subPDU."});
  }
  uint8_t            head[3] = {0, 0, 0};
  byte_buffer_reader head_reader = subpdu_reader;
  const unsigned     nof_head = std::min<unsigned>(3, subpdu_len);
  for (unsigned i = 0; i != nof_head; ++i) {
    head[i] = *head_reader;
    ++head_reader;
  }
  srsran_mac_zig_mac_ul_subpdu_parse zig_result{};
  const int rc = srsran_mac_zig_parse_ul_sch_subpdu(head[0], head[1], head[2], subpdu_len, &zig_result);
  if (rc == 2) {
    return make_unexpected(fmt::format("Unrecognized lcid={}.", zig_result.lcid));
  }
  if (rc == 3) {
    return make_unexpected(fmt::format("Not enough bytes remaining in PDU to decode length prefix."));
  }
  if (rc == 4) {
    return make_unexpected(fmt::format("Not enough bytes remaining in PDU to decode SDU payload ({} < {}).",
                                       subpdu_len - zig_result.header_length,
                                       zig_result.payload_length));
  }
  if (rc == 5) {
    return make_unexpected(fmt::format("Not enough bytes remaining in PDU to decode CE payload ({} < {}).",
                                       subpdu_len - zig_result.header_length,
                                       zig_result.payload_length));
  }
  if (rc != 0) {
    return make_unexpected(std::string{"Empty subPDU."});
  }
  lcid_val      = lcid_ul_sch_t(static_cast<unsigned>(zig_result.lcid));
  F_bit         = zig_result.f_bit != 0;
  header_length = static_cast<int>(zig_result.header_length);
  subpdu_reader += zig_result.header_length;
  payload_view = subpdu_reader.split_and_advance(zig_result.payload_length);
  return {};
#else
  if (subpdu_len == 0) {
    return make_unexpected(std::string{"Empty subPDU."});
  }
  payload_view = {};

  // Skip R, read F bit and LCID
  F_bit    = (*subpdu_reader & 0x40U) > 0;
  lcid_val = *subpdu_reader & 0x3fU;
  ++subpdu_reader;
  header_length = 1;

  if (not lcid_val.is_valid_lcid()) {
    return make_unexpected(fmt::format("Unrecognized lcid={}.", lcid_val));
  }

  uint32_t sdu_length = 0;
  if (lcid_val.has_length_field()) {
    // Variable-sized MAC CEs or SDUs

    if (subpdu_len < (F_bit ? 3 : 2)) {
      return make_unexpected(fmt::format("Not enough bytes remaining in PDU to decode length prefix."));
    }

    // Read first length byte
    sdu_length = (uint32_t)*subpdu_reader;
    ++subpdu_reader;
    header_length++;

    if (F_bit) {
      // add second length byte
      sdu_length = sdu_length << 8U | ((uint32_t)*subpdu_reader & 0xffU);
      ++subpdu_reader;
      header_length++;
    }

    if (subpdu_len < header_length + sdu_length) {
      return make_unexpected(fmt::format("Not enough bytes remaining in PDU to decode SDU payload ({} < {}).",
                                         subpdu_len - header_length,
                                         sdu_length));
    }
    payload_view = subpdu_reader.split_and_advance(sdu_length);
  } else {
    // Fixed-sized MAC CEs
    if (lcid_val == lcid_ul_sch_t::PADDING) {
      // set subPDU length to rest of PDU
      // 1 Byte R/LCID MAC subheader
      payload_view  = subpdu_reader.view();
      subpdu_reader = {};
    } else {
      sdu_length = lcid_val.sizeof_ce();

      if (subpdu_len < header_length + sdu_length) {
        return make_unexpected(fmt::format("Not enough bytes remaining in PDU to decode CE payload ({} < {}).",
                                           subpdu_len - header_length,
                                           sdu_length));
      }
      payload_view = subpdu_reader.split_and_advance(sdu_length);
    }
  }
  return {};
#endif
}

void mac_ul_sch_pdu::clear()
{
  subpdus.clear();
}

error_type<std::string> mac_ul_sch_pdu::unpack(const byte_buffer& payload)
{
  byte_buffer_reader reader = payload;
  while (not reader.empty()) {
    if (subpdus.full()) {
      srslog::fetch_basic_logger("MAC", true)
          .warning("Maximum number of subPDUs per UL MAC PDU limit of {} was reached.", (unsigned)MAX_SUBPDUS_PER_PDU);
      return {};
    }

    mac_ul_sch_subpdu&      subpdu = subpdus.emplace_back();
    error_type<std::string> ret    = subpdu.unpack(reader);
    if (not ret.has_value()) {
      // Discard all decoded subPDUs.
      clear();
      return ret;
    }
  }

  return {};
}
