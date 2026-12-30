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

float    srsran_ran_zig_tbs_scaling_factor(unsigned scaling);
unsigned srsran_ran_zig_tbs_table_find(unsigned nof_info_prime);
unsigned srsran_ran_zig_tbs_calculate(unsigned nof_symb_sh,
                                      unsigned nof_dmrs_prb,
                                      unsigned nof_oh_prb,
                                      unsigned modulation_order,
                                      float    target_code_rate,
                                      unsigned nof_layers,
                                      unsigned tb_scaling_field,
                                      unsigned n_prb);

unsigned srsran_ran_zig_sliv_from_s_and_l(unsigned N, unsigned S, unsigned L);
void     srsran_ran_zig_sliv_to_s_and_l(unsigned N, unsigned sliv, unsigned* S, unsigned* L);
unsigned srsran_ran_zig_ra_frequency_type1_get_riv(unsigned N, unsigned start, unsigned length);
void     srsran_ran_zig_ra_frequency_type1_from_riv(unsigned N, unsigned riv, unsigned* start, unsigned* length);
unsigned srsran_ran_zig_ra_frequency_type1_special_get_riv(unsigned N_initial,
                                                           unsigned N_active,
                                                           unsigned start,
                                                           unsigned length);

void     srsran_ran_zig_prach_frequency_mapping(unsigned prach_scs,
                                                unsigned pusch_scs,
                                                unsigned* nof_rb_ra,
                                                unsigned* k_bar);
uint16_t srsran_ran_zig_prach_cyclic_shifts(unsigned prach_scs,
                                            unsigned restricted_set,
                                            unsigned zero_correlation_zone);

float srsran_ran_zig_beta_harq_ack(unsigned idx);
float srsran_ran_zig_beta_csi(unsigned idx);

struct srsran_ran_zig_qos_mapping {
  int      res_type;
  uint8_t  priority;
  uint32_t packet_delay_budget_ms;
  uint8_t  per_scalar;
  uint8_t  per_exponent;
  uint8_t  has_average_window;
  uint32_t average_window_ms;
  uint8_t  has_max_data_burst_volume;
  uint16_t max_data_burst_volume;
};



size_t srsran_ran_zig_pdcch_candidates_lowest_cce(uint8_t* out,
                                                  size_t   out_cap,
                                                  unsigned Y_p,
                                                  unsigned n_ci,
                                                  unsigned L,
                                                  unsigned nof_candidates,
                                                  unsigned nof_cce_coreset);
size_t srsran_ran_zig_pdcch_candidates_common_ss(uint8_t* out,
                                                 size_t   out_cap,
                                                 unsigned L,
                                                 unsigned nof_candidates,
                                                 unsigned nof_cce_coreset);
size_t srsran_ran_zig_pdcch_candidates_ue_ss(uint8_t* out,
                                             size_t   out_cap,
                                             unsigned L,
                                             unsigned nof_candidates,
                                             unsigned nof_cce_coreset,
                                             unsigned cs_id,
                                             unsigned rnti,
                                             unsigned slot_index);

unsigned srsran_ran_zig_pucch_format2_max_nof_prbs(unsigned nof_payload_bits,
                                                   unsigned nof_symbols,
                                                   float    max_code_rate);
unsigned srsran_ran_zig_pucch_format2_nof_prbs(unsigned nof_payload_bits,
                                               unsigned max_nof_prbs,
                                               unsigned nof_symbols,
                                               float    max_code_rate);
unsigned srsran_ran_zig_pucch_format2_max_payload(unsigned max_nof_prbs,
                                                  unsigned nof_symbols,
                                                  float    max_code_rate);

uint32_t srsran_ran_zig_five_qi_count(void);
int      srsran_ran_zig_five_qi_get(uint32_t index, uint16_t* five_qi, struct srsran_ran_zig_qos_mapping* out);
int      srsran_ran_zig_five_qi_lookup(uint16_t five_qi, struct srsran_ran_zig_qos_mapping* out);


struct srsran_ran_zig_mcs_config {
  uint8_t modulation;
  uint8_t pad[3];
  float   target_code_rate;
};

void srsran_ran_zig_pdsch_mcs_config(unsigned table, unsigned index, struct srsran_ran_zig_mcs_config* out);
void srsran_ran_zig_pusch_mcs_config(unsigned table,
                                     unsigned index,
                                     int      use_transform_precoder,
                                     int      tp_pi2bpsk_present,
                                     struct srsran_ran_zig_mcs_config* out);

uint8_t  srsran_ran_zig_pbch_timing_pack(uint32_t sfn,
                                         int      hrf,
                                         uint8_t  ssb_block_index,
                                         uint8_t  subcarrier_offset,
                                         unsigned L_max);
uint32_t srsran_ran_zig_pbch_mib_pack(uint32_t sfn,
                                      int      scs_common_flag,
                                      uint8_t  subcarrier_offset,
                                      uint8_t  dmrs_typeA_pos,
                                      uint8_t  pdcch_config_sib1,
                                      int      cell_barred,
                                      int      intrafreq_reselection);
uint32_t srsran_ran_zig_pbch_mib_and_timing_pack(uint32_t sfn,
                                                  int      hrf,
                                                  uint8_t  ssb_block_index,
                                                  uint8_t  subcarrier_offset,
                                                  unsigned L_max,
                                                  int      scs_common_flag,
                                                  uint8_t  dmrs_typeA_pos,
                                                  uint8_t  pdcch_config_sib1,
                                                  int      cell_barred,
                                                  int      intrafreq_reselection);

unsigned srsran_ran_zig_csi_rs_resource_mapping_row_number(uint8_t  nof_ports,
                                                           unsigned density,
                                                           unsigned cdm_type,
                                                           unsigned fd_alloc_size,
                                                           unsigned fd_alloc_count);
unsigned srsran_ran_zig_csi_rs_nof_ports(unsigned row_id);
unsigned srsran_ran_zig_csi_rs_bitpos_scale(unsigned row);

struct srsran_ran_zig_dlsch_result {
  uint32_t nof_dl_sch_bits;
  uint32_t nof_dc_overlap_bits;
};

void srsran_ran_zig_dlsch_calculate(unsigned nof_rb,
                                    unsigned nof_symbols,
                                    unsigned nof_symbols_dmrs,
                                    unsigned nof_cdm_groups_without_data,
                                    unsigned nof_re_per_prb_dmrs,
                                    unsigned nof_layers,
                                    unsigned modulation_order,
                                    int      contains_dc,
                                    struct srsran_ran_zig_dlsch_result* out);

struct srsran_ran_zig_ulsch_result {
  uint32_t nof_ul_sch_bits;
  uint32_t nof_harq_ack_bits;
  uint32_t nof_harq_ack_rvd;
  uint32_t nof_csi_part1_bits;
  uint32_t nof_csi_part2_bits;
  uint32_t nof_harq_ack_re;
  uint32_t nof_csi_part1_re;
  uint32_t nof_csi_part2_re;
  uint32_t nof_dc_overlap_bits;
};

void srsran_ran_zig_ulsch_calculate(int      has_sch,
                                    unsigned sum_nof_cb_size,
                                    unsigned nof_harq_ack_bits,
                                    unsigned nof_csi_part1_bits,
                                    unsigned nof_csi_part2_bits,
                                    float    alpha_scaling,
                                    float    beta_offset_harq_ack,
                                    float    beta_offset_csi_part1,
                                    float    beta_offset_csi_part2,
                                    unsigned nof_rb,
                                    unsigned start_symbol_index,
                                    unsigned nof_symbols,
                                    uint32_t dmrs_mask,
                                    unsigned nof_cdm_groups_without_data,
                                    unsigned nof_re_per_prb_dmrs,
                                    unsigned nof_layers,
                                    unsigned modulation_order,
                                    float    target_code_rate,
                                    int      contains_dc,
                                    struct srsran_ran_zig_ulsch_result* out);


#ifdef __cplusplus
}
#endif
