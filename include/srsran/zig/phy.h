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

typedef struct {
    uint64_t dmrs_symbol_mask;
    uint64_t reserved_symbol_mask;
    uint32_t bwp_start_rb;
    uint32_t bwp_size_rb;
    uint32_t freq_alloc_bwp_valid;
    uint32_t vrb_mask_contiguous;
    uint32_t cp_extended;
    uint32_t dmrs_symbol_mask_size;
    uint32_t dmrs_is_type1;
    uint32_t nof_cdm_groups_without_data;
    uint32_t start_symbol_index;
    uint32_t nof_symbols;
    uint32_t nof_codewords;
    uint32_t tbs_lbrm_bytes;
} srsran_phy_zig_pdsch_validator_params;

int32_t srsran_phy_zig_pdsch_validate(const srsran_phy_zig_pdsch_validator_params* params);

int32_t srsran_phy_zig_low_papr_arg(uint32_t m_zc, uint32_t u, uint32_t v, int32_t* out, uint32_t out_len);

typedef struct {
    uint32_t duration;
    uint32_t cp_extended;
    uint32_t start_symbol_index;
    uint32_t cce_to_reg_interleaved;
    uint32_t reg_bundle_size;
    uint32_t interleaver_size;
    uint32_t aggregation_level;
    uint32_t nof_freq_resources;
    uint32_t cce_index;
    uint32_t payload_empty;
    uint32_t nof_layers;
} srsran_phy_zig_pdcch_validator_params;

int32_t srsran_phy_zig_pdcch_validate(const srsran_phy_zig_pdcch_validator_params* params);

typedef struct {
    uint64_t dmrs_symbol_mask;
    uint32_t bwp_start_rb;
    uint32_t bwp_size_rb;
    uint32_t ce_nof_prb;
    uint32_t nof_tx_layers;
    uint32_t ce_nof_tx_layers;
    uint32_t rx_ports_count;
    uint32_t ce_nof_rx_ports;
    uint32_t harq_ack_bits;
    uint32_t csi_part1_bits;
    uint32_t tbs_lbrm_bytes;
    uint32_t cp_extended;
    uint32_t dmrs_symbol_mask_size;
    uint32_t start_symbol_index;
    uint32_t nof_symbols;
    uint32_t has_dmrs_configuration;
    uint32_t dmrs_is_type1;
    uint32_t nof_cdm_groups_without_data;
    uint32_t freq_alloc_bwp_valid;
    uint32_t freq_alloc_contiguous;
    uint32_t transform_nof_prbs_valid;
    uint32_t csi_part2_size_valid;
    uint32_t dc_position_present;
    uint32_t dc_position;
} srsran_phy_zig_pusch_validator_params;

int32_t srsran_phy_zig_pusch_validate(const srsran_phy_zig_pusch_validator_params* params);

typedef struct {
    uint32_t bwp_start_rb;
    uint32_t bwp_size_rb;
    uint32_t starting_prb;
    uint32_t second_hop_present;
    uint32_t second_hop_prb;
    uint32_t nof_prb;
    uint32_t start_symbol_index;
    uint32_t nof_symbols;
    uint32_t cp_extended;
    uint32_t ce_nof_prb;
    uint32_t ce_nof_symbols;
    uint32_t ce_nof_rx_ports;
    uint32_t ports_count;
    uint32_t nof_harq_ack;
    uint32_t sr_opportunity;
    uint32_t initial_cyclic_shift;
    uint32_t n_id;
    uint32_t nof_sr;
    uint32_t nof_csi_part1;
    uint32_t nof_csi_part2;
    uint32_t occ_length;
    float    effective_code_rate;
} srsran_phy_zig_pucch_validator_params;

int32_t srsran_phy_zig_modulation_map_cf(float*         out,
                                         uint32_t       nof_symbols,
                                         const uint8_t* input,
                                         uint32_t       input_bits,
                                         uint32_t       scheme,
                                         const float*   table,
                                         uint32_t       table_entries);

int32_t srsran_phy_zig_modulation_map_ci8(int8_t*        out,
                                          uint32_t       nof_symbols,
                                          const uint8_t* input,
                                          uint32_t       input_bits,
                                          uint32_t       scheme,
                                          const int8_t*  table,
                                          uint32_t       table_entries);

int32_t srsran_phy_zig_prach_threshold_flag(uint32_t nof_rx_ports,
                                            uint32_t scs,
                                            uint32_t format,
                                            uint32_t zero_correlation_zone,
                                            int      combine_symbols);

int32_t srsran_phy_zig_pucch_validate_format0(const srsran_phy_zig_pucch_validator_params* params);
int32_t srsran_phy_zig_pucch_validate_format1(const srsran_phy_zig_pucch_validator_params* params);
int32_t srsran_phy_zig_pucch_validate_format2(const srsran_phy_zig_pucch_validator_params* params);
int32_t srsran_phy_zig_pucch_validate_format3(const srsran_phy_zig_pucch_validator_params* params);
int32_t srsran_phy_zig_pucch_validate_format4(const srsran_phy_zig_pucch_validator_params* params);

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

/* M11 P4 PHY helpers. */
uint32_t srsran_phy_zig_p4_eq_f64(double a, double b);
uint32_t srsran_phy_zig_p4_ne_f64(double a, double b);
uint32_t srsran_phy_zig_p4_lt_f64(double a, double b);
uint32_t srsran_phy_zig_p4_le_f64(double a, double b);
uint32_t srsran_phy_zig_p4_gt_f64(double a, double b);
uint32_t srsran_phy_zig_p4_ge_f64(double a, double b);
uint32_t srsran_phy_zig_p4_bool_identity(double value);
uint32_t srsran_phy_zig_p4_factory_enabled(void);
uint32_t srsran_phy_zig_p4_anchor(void);

#ifdef __cplusplus
}
#endif
