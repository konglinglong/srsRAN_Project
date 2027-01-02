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

#include "srsran/adt/byte_buffer.h"
#include "srsran/e1ap/common/e1ap_common.h"
#include "srsran/gateways/sctp_network_gateway.h"
#include "srsran/srslog/srslog.h"
#include <cstdio>
#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/e1ap/common/e1ap_message.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

class e1ap_asn1_packer : public e1ap_message_handler
{
public:
  explicit e1ap_asn1_packer(sctp_network_gateway_data_handler& gw_, e1ap_message_handler& e1ap_handler) :
    logger(srslog::fetch_basic_logger("E1AP-ASN1-PCK")), gw(gw_), e1ap(e1ap_handler)
  {
  }

  void handle_packed_pdu(const byte_buffer& bytes)
  {
    logger.debug("Received PDU of {} bytes", bytes.length());
    asn1::zig_codec_scope zig_codec_guard;
    asn1::cbit_ref         bref(bytes);
    e1ap_message           msg = {};
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_p7_bool_identity(static_cast<double>((msg.pdu.unpack(bref) != asn1::SRSASN_SUCCESS) ? 1 : 0)) != 0) {
#else
    if (msg.pdu.unpack(bref) != asn1::SRSASN_SUCCESS) {
#endif
      logger.error("Couldn't unpack PDU");
      return;
    }
    e1ap.handle_message(msg);
  }

  void handle_message(const e1ap_message& msg) override
  {
    byte_buffer           tx_pdu;
    asn1::zig_codec_scope zig_codec_guard;
    asn1::bit_ref         bref(tx_pdu);
    if (msg.pdu.pack(bref) != asn1::SRSASN_SUCCESS) {
      logger.error("Failed to pack PDU");
      return;
    }
    gw.handle_pdu(tx_pdu);
  }

private:
  srslog::basic_logger&              logger;
  sctp_network_gateway_data_handler& gw;
  e1ap_message_handler&              e1ap;
};

} // namespace srsran
