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

#ifdef __cplusplus
}
#endif
