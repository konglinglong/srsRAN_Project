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

/* M7 user-plane helpers backed by Zig. */

uint32_t srsran_up_zig_pdcp_sn_size_valid(uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_sn_cardinality(uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_window_size(uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_data_header_size(uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_data_trailer_size(int is_srb, int integrity_enabled);
uint32_t srsran_up_zig_pdcp_compute_sn(uint32_t count, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_compute_hfn(uint32_t count, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_compute_count(uint32_t hfn, uint32_t sn, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_rx_count(uint32_t rx_deliv, uint32_t sn, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_notification_count(uint32_t notification_sn, uint32_t tx_lower, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_tx_window_pdu_bytes(
    uint32_t sdu_bytes, uint32_t nof_sdus, uint32_t sn_bits, int is_srb, int integrity_enabled);
uint32_t srsran_up_zig_pdcp_unpack_sn(uint32_t sn_bits, uint8_t b0, uint8_t b1, uint8_t b2, uint32_t* out_sn);
uint32_t srsran_up_zig_pdcp_pack_header(uint32_t sn_bits, int is_srb, uint32_t sn, uint8_t* out_bytes);
uint32_t srsran_up_zig_pdcp_dc_field(uint8_t first_byte);
uint32_t srsran_up_zig_pdcp_control_cpt(uint8_t first_byte);
uint32_t srsran_up_zig_pdcp_discard_timer_valid(int32_t value);

#ifdef __cplusplus
}
#endif
