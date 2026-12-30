/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#pragma once

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/// \brief Fills a 24-byte classic PCAP global header in little-endian wire layout.
void srsran_pcap_zig_fill_file_header(uint8_t* out, size_t out_len, uint32_t dlt);

/// \brief Fills a 16-byte PCAP packet record header in little-endian wire layout.
/// \param export_pdu_metadata_len Exported-PDU metadata bytes added to orig_len/incl_len.
void srsran_pcap_zig_fill_packet_header(uint8_t* out,
                                        size_t   out_len,
                                        uint32_t ts_sec,
                                        uint32_t ts_usec,
                                        uint32_t orig_len,
                                        uint16_t export_pdu_metadata_len);

/// \brief Padded dissector name option size (multiple of 4, zero for empty input).
uint16_t srsran_pcap_zig_dissector_name_size(uint16_t dissector_len);

/// \brief Total exported-PDU metadata length for a dissector name (zero for empty input).
uint16_t srsran_pcap_zig_export_pdu_metadata_length(uint16_t dissector_len);


/// \\brief Appends exported-PDU option bytes for a dissector name via callback.
typedef int (*srsran_pcap_zig_write_fn)(void* ctx, const uint8_t* data, size_t len);
int srsran_pcap_zig_write_exported_pdu_header(srsran_pcap_zig_write_fn write,
                                              void*                  ctx,
                                              const uint8_t*         dissector,
                                              size_t                 dissector_len);

/// \\brief Computes UDP header length for a pcap context PDU. Returns 1 on success, 0 if out of range.
int srsran_pcap_zig_udp_length(uint16_t layer_len,
                               size_t   context_len,
                               size_t   payload_len,
                               uint32_t* out_length);

/// \\brief Builds an 8-byte UDP header in network byte order (checksum zero).
/// \\return 1 on success, 0 on invalid arguments/out length.
int srsran_pcap_zig_build_udp_header(uint8_t* out,
                                     size_t   out_len,
                                     uint16_t src_port,
                                     uint16_t dst_port,
                                     uint16_t layer_len,
                                     size_t   context_len,
                                     size_t   payload_len);


#ifdef __cplusplus
}
#endif
