/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#pragma once

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* M9 PHY helpers backed by Zig. */

int8_t   srsran_phy_zig_llr_saturated_sum(int8_t a, int8_t b);
int8_t   srsran_phy_zig_llr_promotion_sum(int8_t a, int8_t b);
int8_t   srsran_phy_zig_llr_quantize(float value, float range_limit);
uint32_t srsran_phy_zig_polar_interleave(uint8_t* out, const uint8_t* input, uint32_t len, int direction_tx);
uint32_t srsran_phy_zig_crc_byte(uint32_t poly, uint32_t order, const uint8_t* data, uint32_t len);
uint32_t srsran_phy_zig_crc_bit(uint32_t poly, uint32_t order, const uint8_t* data, uint32_t len);

uint32_t srsran_phy_zig_short_block_encode(uint8_t*       out,
                                          uint32_t       out_len,
                                          const uint8_t* input,
                                          uint32_t       in_len,
                                          uint32_t       bits_per_symbol);

uint32_t srsran_phy_zig_polar_encode(uint8_t* out, uint32_t out_len, const uint8_t* input, uint32_t code_size_log);

uint32_t srsran_phy_zig_polar_rate_match(uint8_t*         out,
                                         uint32_t         out_len,
                                         const uint8_t*   input,
                                         uint32_t         input_len,
                                         uint32_t         n,
                                         const uint16_t*  interleaver,
                                         uint32_t         e,
                                         uint32_t         k,
                                         int              ibil_present);

uint32_t srsran_phy_zig_polar_rate_dematch(int8_t*         out,
                                           uint32_t        out_len,
                                           const int8_t*   input,
                                           uint32_t        input_len,
                                           uint32_t        n,
                                           uint32_t        e,
                                           uint32_t        k,
                                           const uint16_t* interleaver,
                                           int             ibil_present);

uint32_t srsran_phy_zig_short_block_detect(uint8_t*       output,
                                           uint32_t       output_len,
                                           const int8_t*  input,
                                           uint32_t       input_len,
                                           uint32_t       bits_per_symbol,
                                           const int8_t*  detect_table);

uint32_t srsran_phy_zig_prg_init(uint32_t c_init, uint32_t* x1, uint32_t* x2);
uint32_t srsran_phy_zig_prg_advance(uint32_t* x1, uint32_t* x2, uint32_t count);
uint32_t srsran_phy_zig_prg_step(uint32_t* x1, uint32_t* x2, uint32_t step_size);
uint64_t srsran_phy_zig_prg_step64(uint32_t* x1, uint32_t* x2);

uint32_t srsran_phy_zig_interpolate_linear(float*         out,
                                           uint32_t       out_len,
                                           const float*   input,
                                           uint32_t       in_len,
                                           uint32_t       offset,
                                           uint32_t       stride);

#ifdef __cplusplus
}
#endif
