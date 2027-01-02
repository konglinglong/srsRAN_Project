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
#include "srsran/gateways/sctp_network_gateway.h"
#include "srsran/ngap/ngap.h"
#include "srsran/pcap/dlt_pcap.h"
#include "srsran/srslog/srslog.h"
#include <cstdio>
#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/ngap/ngap_message.h"
#include "ngap_error_indication_helper.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {
namespace srs_cu_cp {

struct ngap_message;

class ngap_asn1_packer : public srs_cu_cp::ngap_message_handler
{
public:
  ngap_asn1_packer(sctp_network_gateway_data_handler& gw_,
                   ngap_message_notifier&             amf_notifier_,
                   ngap_message_handler&              ngap_handler,
                   dlt_pcap&                          pcap_) :
    logger(srslog::fetch_basic_logger("NGAP")), gw(gw_), amf_notifier(amf_notifier_), ngap(ngap_handler), pcap(pcap_)
  {
  }

  void handle_packed_pdu(const byte_buffer& bytes)
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_p7_bool_identity(static_cast<double>((pcap.is_write_enabled()) ? 1 : 0)) != 0) {
#else
    if (pcap.is_write_enabled()) {
#endif
      pcap.push_pdu(bytes.copy());
    }
    asn1::zig_codec_scope   zig_codec_guard;
    asn1::cbit_ref          bref(bytes);
    srs_cu_cp::ngap_message msg = {};
    if (msg.pdu.unpack(bref) != asn1::SRSASN_SUCCESS) {
      logger.error("Sending ErrorIndication. Cause: Could not unpack Rx PDU");
      send_error_indication(amf_notifier, logger);
      return;
    }
    ngap.handle_message(msg);
  }

  void handle_message(const srs_cu_cp::ngap_message& msg) override
  {
    byte_buffer           tx_pdu{byte_buffer::fallback_allocation_tag{}};
    asn1::zig_codec_scope zig_codec_guard;
    asn1::bit_ref         bref(tx_pdu);
    if (msg.pdu.pack(bref) != asn1::SRSASN_SUCCESS) {
      logger.error("Failed to pack PDU");
      return;
    }
    if (pcap.is_write_enabled()) {
      pcap.push_pdu(tx_pdu.copy());
    }
    gw.handle_pdu(tx_pdu);
  }

private:
  srslog::basic_logger&              logger;
  sctp_network_gateway_data_handler& gw;
  ngap_message_notifier&             amf_notifier;
  ngap_message_handler&              ngap;
  dlt_pcap&                          pcap;
};

} // namespace srs_cu_cp
} // namespace srsran
