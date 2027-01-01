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



#define SRSRAN_RAN_ZIG_MAX_CSI_RS_PORTS 32
#define SRSRAN_RAN_ZIG_MAX_CSI_RS_KREF  8
struct srsran_ran_zig_csi_rs_pattern_config {
  uint32_t start_rb;
  uint32_t nof_rb;
  uint32_t row;
  uint32_t symbol_l0;
  uint32_t k_ref_count;
  uint32_t k_ref[SRSRAN_RAN_ZIG_MAX_CSI_RS_KREF];
  uint32_t cdm;
  uint32_t density;
};
struct srsran_ran_zig_csi_rs_pattern_result {
  uint32_t rb_begin;
  uint32_t rb_end;
  uint32_t rb_stride;
  uint32_t nof_ports;
  uint16_t re_mask[SRSRAN_RAN_ZIG_MAX_CSI_RS_PORTS];
  uint16_t symbol_mask[SRSRAN_RAN_ZIG_MAX_CSI_RS_PORTS];
};
int srsran_ran_zig_csi_rs_pattern(const struct srsran_ran_zig_csi_rs_pattern_config* in,
                                  struct srsran_ran_zig_csi_rs_pattern_result* out);



/// \\brief GSCN band raster validation and conversions.
/// status: 0 valid, 1 regular raster mismatch (first/last/step set), 2 irregular/general invalid.
int srsran_ran_zig_gscn_band_check(unsigned gscn,
                                  unsigned band,
                                  unsigned ssb_scs,
                                  unsigned bw_mhz,
                                  unsigned* out_first,
                                  unsigned* out_last,
                                  unsigned* out_step);
double srsran_ran_zig_ss_ref_from_gscn(unsigned gscn);
int    srsran_ran_zig_gscn_from_ss_ref(double ss_ref_hz, unsigned* out_gscn);
const unsigned* srsran_ran_zig_gscn_special_raster(unsigned band, unsigned ssb_scs, size_t* out_len);
unsigned srsran_ran_zig_ssb_crbs_start(unsigned scs_common, unsigned offset_to_pA);
unsigned srsran_ran_zig_ssb_l_max(unsigned ssb_case, unsigned dl_arfcn, int paired_spectrum);


struct srsran_ran_zig_ssb_location_result {
  uint8_t  valid;
  uint8_t  pad[7];
  double   ss_ref_hz;
  uint32_t offset_to_point_a;
  uint32_t k_ssb;
};
int srsran_ran_zig_ssb_next_location(uint32_t dl_arfcn,
                                     uint32_t band,
                                     uint32_t n_rbs,
                                     uint32_t scs_common,
                                     uint32_t scs_ssb,
                                     uint32_t ssb_case,
                                     double   point_a_hz,
                                     double   bw_ub_hz,
                                     uint32_t* N_raster,
                                     uint32_t* M_raster,
                                     size_t*   gscn_raster_idx,
                                     struct srsran_ran_zig_ssb_location_result* out);



/// \\brief Band helper core queries and ARFCN/frequency raster conversions.
int      srsran_ran_zig_band_duplex(unsigned band);
int      srsran_ran_zig_band_freq_range(unsigned band);
int      srsran_ran_zig_band_is_paired(unsigned band);
int      srsran_ran_zig_band_ssb_pattern(unsigned band, unsigned scs);
unsigned srsran_ran_zig_band_ssb_l_max(unsigned band, unsigned scs, unsigned arfcn);
double   srsran_ran_zig_band_arfcn_to_freq(unsigned arfcn);
unsigned srsran_ran_zig_band_freq_to_arfcn(double freq_hz);
double   srsran_ran_zig_band_abs_point_a(double f_ref_hz, unsigned nof_rbs, unsigned scs, unsigned offset_to_carrier);
double   srsran_ran_zig_band_f_ref_from_point_a(double abs_point_a, unsigned nof_rbs, unsigned scs, unsigned offset_to_carrier);
unsigned srsran_ran_zig_band_n_rbs_from_bw(unsigned bw_mhz, unsigned scs, unsigned freq_range);
unsigned srsran_ran_zig_band_from_dl_arfcn(unsigned arfcn);
unsigned srsran_ran_zig_band_ul_arfcn_from_dl(unsigned dl_arfcn, unsigned band);
int      srsran_ran_zig_band_for_shared_spectrum(unsigned band);
int      srsran_ran_zig_band_40mhz_min_bw(unsigned band);
int      srsran_ran_zig_band_is_ntn(unsigned band);


/// \\brief DCI bit packing helpers. Output bytes use MSB-first bit order and up to 32 bytes.
#define SRSRAN_RAN_ZIG_DCI_MAX_BYTES 32
unsigned srsran_ran_zig_log2_ceil(unsigned value);
void     srsran_ran_zig_dci_rar_pack(uint8_t* out, size_t* out_bits,
                                     unsigned frequency_hopping_flag, unsigned frequency_resource,
                                     unsigned time_resource, unsigned modulation_coding_scheme,
                                     unsigned tpc, unsigned csi_request);
void     srsran_ran_zig_dci_1_0_si_rnti_pack(uint8_t* out, size_t* out_bits, unsigned N_rb_dl_bwp,
                                             unsigned frequency_resource, unsigned time_resource,
                                             unsigned interleaved_vrb_prb_mapping,
                                             unsigned modulation_coding_scheme, unsigned redundancy_version,
                                             unsigned system_information_indicator);
void     srsran_ran_zig_dci_1_0_ra_rnti_pack(uint8_t* out, size_t* out_bits, unsigned N_rb_dl_bwp,
                                             unsigned frequency_resource, unsigned time_resource,
                                             unsigned interleaved_vrb_prb_mapping,
                                             unsigned modulation_coding_scheme, unsigned tb_scaling);
void     srsran_ran_zig_dci_1_0_tc_rnti_pack(uint8_t* out, size_t* out_bits, unsigned N_rb_dl_bwp,
                                             unsigned frequency_resource, unsigned time_resource,
                                             unsigned interleaved_vrb_prb_mapping,
                                             unsigned modulation_coding_scheme, unsigned new_data_indicator,
                                             unsigned redundancy_version, unsigned harq_process_number,
                                             unsigned tpc_command, unsigned pucch_resource_indicator,
                                             unsigned pdsch_harq_fb_timing_indicator);
void     srsran_ran_zig_dci_1_0_c_rnti_pack(uint8_t* out, size_t* out_bits, unsigned frequency_resource_bits,
                                            unsigned frequency_resource, unsigned time_resource,
                                            unsigned interleaved_vrb_prb_mapping,
                                            unsigned modulation_coding_scheme, unsigned new_data_indicator,
                                            unsigned redundancy_version, unsigned harq_process_number,
                                            unsigned dl_assignment_index, unsigned tpc_command,
                                            unsigned pucch_resource_indicator,
                                            unsigned pdsch_harq_fb_timing_indicator, unsigned padding_bits);
void     srsran_ran_zig_dci_1_0_p_rnti_pack(uint8_t* out, size_t* out_bits, unsigned N_rb_dl_bwp,
                                            unsigned short_messages_indicator, unsigned short_messages,
                                            unsigned frequency_resource, unsigned time_resource,
                                            unsigned interleaved_vrb_prb_mapping,
                                            unsigned modulation_coding_scheme, unsigned tb_scaling);



void srsran_ran_zig_dci_0_0_c_rnti_pack(uint8_t* out, size_t* out_bits,
                                         unsigned frequency_resource_bits, unsigned N_ul_hop, unsigned hopping_offset,
                                         unsigned frequency_resource, unsigned time_resource,
                                         unsigned frequency_hopping_flag, unsigned modulation_coding_scheme,
                                         unsigned new_data_indicator, unsigned redundancy_version,
                                         unsigned harq_process_number, unsigned tpc_command,
                                         int has_ul_sul, unsigned ul_sul_indicator, unsigned padding_incl_ul_sul);
void srsran_ran_zig_dci_0_0_tc_rnti_pack(uint8_t* out, size_t* out_bits,
                                         unsigned frequency_resource_bits, unsigned N_ul_hop, unsigned hopping_offset,
                                         unsigned frequency_resource, unsigned time_resource,
                                         unsigned frequency_hopping_flag, unsigned modulation_coding_scheme,
                                         unsigned redundancy_version, unsigned tpc_command,
                                         unsigned padding_incl_ul_sul);


struct srsran_ran_zig_dci_field { uint32_t value; uint32_t width; uint32_t present; };
void srsran_ran_zig_dci_pack_fields(const struct srsran_ran_zig_dci_field* fields,
                                    size_t count, uint8_t* out, size_t* out_bits);


/// \\brief Remaining special band ARFCN validation helpers.
/// status 0 valid; for n28/n90: 1 invalid (first/last/step set); n46/96/102: 1 restricted mismatch, 2 unsupported bw, 3 range not found.
int srsran_ran_zig_band_validate_n28(unsigned arfcn, unsigned bw_mhz, int is_dl, unsigned* first, unsigned* last, unsigned* step);
int srsran_ran_zig_band_validate_n46(unsigned arfcn, unsigned bw_mhz);
int srsran_ran_zig_band_validate_n96(unsigned arfcn, unsigned bw_mhz);
int srsran_ran_zig_band_validate_n102(unsigned arfcn, unsigned bw_mhz);
int srsran_ran_zig_band_validate_n90(unsigned arfcn, unsigned scs);


/// \\brief Flat DCI size alignment configuration for Zig implementation.
struct srsran_ran_zig_dci_size_config {
  uint32_t dci_0_0_and_1_0_ue_ss;
  uint32_t dci_0_1_and_1_1_ue_ss;
  uint32_t dl_bwp_initial_bw;
  uint32_t dl_bwp_active_bw;
  uint32_t ul_bwp_initial_bw;
  uint32_t ul_bwp_active_bw;
  uint32_t coreset0_bw;
  uint32_t sul_configured;
  uint32_t cross_carrier_configured;
  uint32_t pdsch_harq_ack_dynamic;
  uint32_t dl_harq_process_number_field_size;
  uint32_t ul_harq_process_number_field_size;
  uint32_t nof_ul_bwp_rrc;
  uint32_t nof_ul_time_domain_res;
  uint32_t report_trigger_size;
  uint32_t frequency_hopping_configured;
  uint32_t pusch_tx_scheme_present;
  uint32_t pusch_tx_scheme_kind; /* 0 = codebook, 1 = non-codebook. */
  uint32_t pusch_codebook_max_rank;
  uint32_t pusch_codebook_subset;
  uint32_t transform_precoding_enabled;
  uint32_t dynamic_beta_offsets;
  uint32_t dynamic_dual_harq_ack_cb_present;
  uint32_t dynamic_dual_harq_ack_cb;
  uint32_t pusch_res_allocation_type;
  uint32_t nof_ul_rb_groups_present;
  uint32_t nof_ul_rb_groups;
  uint32_t nof_srs_ports_present;
  uint32_t nof_srs_ports;
  uint32_t nof_srs_resources;
  uint32_t pusch_dmrs_A_type_present;
  uint32_t pusch_dmrs_A_type;
  uint32_t pusch_dmrs_A_max_len_present;
  uint32_t pusch_dmrs_A_max_len;
  uint32_t pusch_dmrs_B_type_present;
  uint32_t pusch_dmrs_B_type;
  uint32_t pusch_dmrs_B_max_len_present;
  uint32_t pusch_dmrs_B_max_len;
  uint32_t max_cbg_tb_pusch_present;
  uint32_t max_cbg_tb_pusch;
  uint32_t nof_dl_bwp_rrc;
  uint32_t nof_dl_time_domain_res;
  uint32_t nof_aperiodic_zp_csi;
  uint32_t nof_pdsch_ack_timings;
  uint32_t dynamic_prb_bundling;
  uint32_t rm_pattern_group1;
  uint32_t rm_pattern_group2;
  uint32_t pdsch_two_codewords;
  uint32_t multiple_scells;
  uint32_t pdsch_tci;
  uint32_t cbg_flush_indicator;
  uint32_t pdsch_res_allocation_type;
  uint32_t nof_dl_rb_groups_present;
  uint32_t nof_dl_rb_groups;
  uint32_t interleaved_vrb_prb_mapping_present;
  uint32_t interleaved_vrb_prb_mapping;
  uint32_t pdsch_dmrs_A_type_present;
  uint32_t pdsch_dmrs_A_type;
  uint32_t pdsch_dmrs_A_max_len_present;
  uint32_t pdsch_dmrs_A_max_len;
  uint32_t pdsch_dmrs_B_type_present;
  uint32_t pdsch_dmrs_B_type;
  uint32_t pdsch_dmrs_B_max_len_present;
  uint32_t pdsch_dmrs_B_max_len;
  uint32_t max_cbg_tb_pdsch_present;
  uint32_t max_cbg_tb_pdsch;
};

struct srsran_ran_zig_dci_0_0_size {
  uint32_t total;
  uint32_t frequency_resource;
  uint32_t padding_incl_ul_sul;
};
struct srsran_ran_zig_dci_1_0_size {
  uint32_t total;
  uint32_t frequency_resource;
  uint32_t padding;
};
struct srsran_ran_zig_dci_0_1_size {
  uint32_t total, carrier_indicator, ul_sul_indicator, bwp_indicator, frequency_resource, time_resource;
  uint32_t harq_process_number, freq_hopping_flag, first_dl_assignment_idx, second_dl_assignment_idx;
  uint32_t srs_resource_indicator, precoding_info_nof_layers, antenna_ports, srs_request, csi_request;
  uint32_t cbg_transmission_info, ptrs_dmrs_association, beta_offset_indicator, dmrs_seq_initialization, padding;
};
struct srsran_ran_zig_dci_1_1_size {
  uint32_t total, carrier_indicator, bwp_indicator, harq_process_number, frequency_resource, time_resource;
  uint32_t vrb_prb_mapping, prb_bundling_size_indicator, rate_matching_indicator, zp_csi_rs_trigger;
  uint32_t tb2_modulation_coding_scheme, tb2_new_data_indicator, tb2_redundancy_version;
  uint32_t downlink_assignment_index, pdsch_harq_fb_timing_indicator, antenna_ports, tx_config_indication;
  uint32_t srs_request, cbg_transmission_info, cbg_flushing_info, padding;
};
struct srsran_ran_zig_dci_sizes {
  struct srsran_ran_zig_dci_0_0_size format0_0_common_size;
  struct srsran_ran_zig_dci_1_0_size format1_0_common_size;
  uint32_t has_format0_0_ue_size;
  uint32_t has_format1_0_ue_size;
  uint32_t has_format0_1_ue_size;
  uint32_t has_format1_1_ue_size;
  struct srsran_ran_zig_dci_0_0_size format0_0_ue_size;
  struct srsran_ran_zig_dci_1_0_size format1_0_ue_size;
  struct srsran_ran_zig_dci_0_1_size format0_1_ue_size;
  struct srsran_ran_zig_dci_1_1_size format1_1_ue_size;
};

/// Computes the full TS38.212 Section 7.3.1.0 DCI size alignment in Zig.
/// Returns 0 on success, 1 for an invalid BWP indicator size, 2 for an invalid 2-port codebook subset,
/// 3 for an invalid UL DM-RS/transform-precoding combination, 4 for null pointers.
int srsran_ran_zig_get_dci_sizes(const struct srsran_ran_zig_dci_size_config* config,
                                 struct srsran_ran_zig_dci_sizes* out);


/* TDD UL/DL active-symbol calculations. */
struct srsran_ran_zig_tdd_config {
    uint32_t p1_period_slots;
    uint32_t p1_dl_slots;
    uint32_t p1_dl_symbols;
    uint32_t p1_ul_slots;
    uint32_t p1_ul_symbols;
    uint32_t has_p2;
    uint32_t p2_period_slots;
    uint32_t p2_dl_slots;
    uint32_t p2_dl_symbols;
    uint32_t p2_ul_slots;
    uint32_t p2_ul_symbols;
};

/// Returns number of active DL/UL symbols in slot. cp_extended=0 means normal CP (14), 1 extended (12).
uint32_t srsran_ran_zig_tdd_nof_active_symbols(const struct srsran_ran_zig_tdd_config* cfg,
                                               uint32_t slot_index,
                                               uint32_t cp_extended,
                                               uint32_t is_dl);
/// Finds first slot >= start_slot with requested property within the TDD period (normal CP).
/// kind: 0 active DL, 1 full DL, 2 active UL, 3 full UL. Returns 1 if found and sets *out_slot, otherwise 0.
int32_t srsran_ran_zig_tdd_find_next(const struct srsran_ran_zig_tdd_config* cfg,
                                     uint32_t kind,
                                     uint32_t start_slot,
                                     uint32_t* out_slot);

/* SRS information calculation. */
struct srsran_ran_zig_srs_information_params {
    uint8_t  configuration_index;
    uint8_t  bandwidth_index;
    uint8_t  comb_size;
    uint32_t sequence_id;
    uint8_t  cyclic_shift;
    uint8_t  nof_antenna_ports;
    uint8_t  comb_offset;
    uint32_t freq_shift;
    uint8_t  freq_position;
    uint32_t i_antenna_port;
};
struct srsran_ran_zig_srs_information_result {
    uint32_t sequence_length;
    uint32_t sequence_group;
    uint32_t sequence_number;
    uint32_t n_cs;
    uint32_t n_cs_max;
    uint32_t mapping_initial_subcarrier;
    uint32_t comb_size;
};
int srsran_ran_zig_get_srs_information(const struct srsran_ran_zig_srs_information_params* params,
                                        struct srsran_ran_zig_srs_information_result* out);

/* CSI report configuration helpers. */
struct srsran_ran_zig_csi_report_meas_params {
    uint8_t has_codebook;
    uint8_t report_qty_type;
    uint8_t nof_ports_variant;
};
struct srsran_ran_zig_csi_report_config_mapping {
    uint8_t pmi_codebook;
    uint8_t quantities;
};
int srsran_ran_zig_csi_report_config_from_meas(const struct srsran_ran_zig_csi_report_meas_params* params,
                                                struct srsran_ran_zig_csi_report_config_mapping* out);

struct srsran_ran_zig_csi_report_validation_params {
    uint32_t nof_csi_rs_resources;
    uint8_t  pmi_codebook;
    uint32_t ri_restriction_size;
    int32_t  ri_restriction_highest;
    uint8_t  quantities;
};
int srsran_ran_zig_csi_report_config_is_valid(const struct srsran_ran_zig_csi_report_validation_params* params);
int srsran_ran_zig_csi_report_is_pusch_configured(uint8_t config_index);

/* Type0-PDCCH CSS SearchSpace#0 derived configuration. */
struct srsran_ran_zig_search_space0_params {
    uint8_t numerology_mu;
    uint8_t coreset0_nof_rb;
    uint8_t coreset0_nof_symb;
    uint32_t ss0_offset;
    double   ss0_m;
    uint32_t ss0_start_symbol[2];
    uint8_t  nof_ss0_start_symbols;
};
struct srsran_ran_zig_search_space0_result {
    uint8_t  nof_candidates[5];
    uint32_t monitoring_slot_periodicity;
    uint32_t duration;
    uint32_t monitoring_slot_offset[8];
    uint32_t monitoring_symbol[8];
};
int srsran_ran_zig_get_search_space0_config(const struct srsran_ran_zig_search_space0_params* params,
                                             struct srsran_ran_zig_search_space0_result* out);

/* Type0-PDCCH CSS CORESET configuration lookup. */
struct srsran_ran_zig_pdcch_coreset_params {
    uint8_t ssb_scs;
    uint8_t pdcch_scs;
    uint8_t min_bw;
    uint8_t is_for_shared_spectrum;
    uint8_t is_40mhz_min_ch_bw_equivalent;
    uint8_t coreset_zero_index;
    uint8_t subcarrier_offset;
};
struct srsran_ran_zig_pdcch_coreset_description {
    uint8_t pattern;
    uint8_t nof_rb_coreset;
    uint8_t nof_symb_coreset;
    int8_t  offset;
};
int srsran_ran_zig_pdcch_type0_css_coreset_get(const struct srsran_ran_zig_pdcch_coreset_params* params,
                                                struct srsran_ran_zig_pdcch_coreset_description* out);

/* Type0-PDCCH CSS occasion pattern 1 and n0 calculation. */
struct srsran_ran_zig_type0_css_occasion {
    double   offset;
    double   m;
    uint32_t start_symbol[2];
    uint32_t nof_start_symbols;
};
int srsran_ran_zig_type0_css_occasions_get_pattern1(int is_fr2,
                                                     uint8_t ss_zero_index,
                                                     uint32_t nof_symb_coreset,
                                                     struct srsran_ran_zig_type0_css_occasion* out);
uint32_t srsran_ran_zig_type0_pdcch_css_n0_is_even_frame(double o, double m, uint8_t numerology_mu, uint32_t ssb_index);
uint32_t srsran_ran_zig_get_type0_pdcch_css_n0(double o, double m, uint8_t numerology_mu, uint32_t ssb_index);

/* VRB-to-PRB interleaved mapping table generation. */
int srsran_ran_zig_vrb_to_prb_interleaved_indices(unsigned coreset_start,
                                                  unsigned nof_rbs,
                                                  unsigned nof_bundles,
                                                  unsigned first_bundle_size,
                                                  unsigned other_bundle_size,
                                                  unsigned last_bundle_size,
                                                  uint16_t* out_v2p,
                                                  uint32_t  v2p_cap,
                                                  uint16_t* out_p2v,
                                                  uint32_t  p2v_cap);

/* PTRS pattern calculation. */
struct srsran_ran_zig_ptrs_pattern_params {
    uint32_t rnti;
    uint32_t dmrs_type;
    uint32_t dmrs_symbol_mask;
    uint32_t rb_begin;
    uint32_t rb_count;
    uint32_t time_start;
    uint32_t time_stop;
    uint32_t freq_density;
    uint32_t time_density;
    uint32_t re_offset;
    uint32_t nof_ports;
};
struct srsran_ran_zig_ptrs_pattern_result {
    uint32_t rb_begin;
    uint32_t rb_end;
    uint32_t rb_stride;
    uint32_t nof_re_offsets;
    uint8_t  re_offset[6];
    uint32_t symbol_mask;
};
int srsran_ran_zig_get_ptrs_pattern(const struct srsran_ran_zig_ptrs_pattern_params* params,
                                    struct srsran_ran_zig_ptrs_pattern_result*       out);

/* SRS bandwidth configuration table lookup. */
struct srsran_ran_zig_srs_bandwidth_config {
    uint32_t m_srs;
    uint32_t n;
};
int srsran_ran_zig_srs_configuration_get(uint8_t c_srs,
                                         uint8_t b_srs,
                                         struct srsran_ran_zig_srs_bandwidth_config* out);

/* SCH segmentation info. */
struct srsran_ran_zig_sch_segmentation_info {
    uint32_t tb_crc_size;
    uint32_t base_graph;
    uint32_t nof_cb;
    uint32_t nof_filler_bits_per_cb;
    uint32_t lifting_size;
    uint32_t nof_bits_per_cb;
};
int srsran_ran_zig_get_sch_segmentation_info(uint32_t tbs,
                                             float    target_code_rate,
                                             struct srsran_ran_zig_sch_segmentation_info* out);

/* PDCCH CCE to PRB mapping. */
int srsran_ran_zig_cce_to_prb_mapping_coreset0(unsigned N_coreset0_start,
                                               unsigned N_coreset0_size,
                                               unsigned N_symb_coreset,
                                               unsigned N_id_cell,
                                               unsigned aggregation_level,
                                               unsigned cce_index,
                                               uint16_t* out_prbs,
                                               uint32_t  out_cap,
                                               uint32_t* out_len);
int srsran_ran_zig_cce_to_prb_mapping_non_interleaved(unsigned        N_bwp_start,
                                                      const uint32_t* freq_indices,
                                                      uint32_t        nof_freq_resources,
                                                      unsigned        N_symb_coreset,
                                                      unsigned        aggregation_level,
                                                      unsigned        cce_index,
                                                      uint16_t*       out_prbs,
                                                      uint32_t        out_cap,
                                                      uint32_t*       out_len);
int srsran_ran_zig_cce_to_prb_mapping_interleaved(unsigned        N_bwp_start,
                                                  const uint32_t* freq_indices,
                                                  uint32_t        nof_freq_resources,
                                                  unsigned        N_symb_coreset,
                                                  unsigned        reg_bundle_size,
                                                  unsigned        interleaver_size,
                                                  unsigned        shift_index,
                                                  unsigned        aggregation_level,
                                                  unsigned        cce_index,
                                                  uint16_t*       out_prbs,
                                                  uint32_t        out_cap,
                                                  uint32_t*       out_len);

/// General (non-special table) DL/UL ARFCN validation.
/// DL status: 0 valid, 1 interval mismatch (first/last/step set), 2 band not valid.
/// UL status: 0 valid, 1 asymmetric UL/DL violation (last set), 2 interval mismatch, 3 band not valid.
int srsran_ran_zig_band_validate_dl_arfcn(unsigned band, unsigned arfcn, unsigned scs,
                                            unsigned* first, unsigned* last, unsigned* step);
int srsran_ran_zig_band_validate_ul_arfcn(unsigned band, unsigned arfcn,
                                            unsigned* first, unsigned* last, unsigned* step);

uint32_t srsran_ran_zig_get_pusch_antenna_port_mapping_row_index(uint8_t transform_precoder);
uint32_t srsran_ran_zig_get_pusch_precoding_info_row_index(uint32_t tpmi);

/* PRACH preamble information tables (TS38.211 6.3.3.1). */
struct srsran_ran_zig_prach_preamble_info {
    uint32_t sequence_length;
    uint32_t scs;
    uint32_t nof_symbols;
    uint32_t cp_kappa;
    uint8_t  support_restricted_sets;
};
int srsran_ran_zig_get_prach_preamble_long_info(uint8_t format, struct srsran_ran_zig_prach_preamble_info* out);
int srsran_ran_zig_get_prach_preamble_short_info(uint8_t format,
                                                   uint8_t ra_scs,
                                                   uint8_t last_occasion,
                                                   struct srsran_ran_zig_prach_preamble_info* out);

/* PDSCH antenna port mapping tables/row selection (TS38.212 7.3.1.2.2). */
struct srsran_ran_zig_pdsch_antenna_port_mapping_row {
    uint32_t nof_dmrs_cdm_groups_without_data;
    uint32_t nof_front_load_symbols;
    uint32_t nof_ports;
    uint8_t  ports[8];
    uint32_t row_index;
    uint32_t table_id;
};
int srsran_ran_zig_get_pdsch_antenna_port_mapping_table_id(uint8_t dmrs_cfg_type,
                                                            uint8_t dmrs_max_len,
                                                            uint8_t are_both_cws_enabled);
/* Returns 0 on success, 1 invalid config, 2 nof_layers > nof_dl_antenna_ports, 3 no matching row. */
int srsran_ran_zig_select_pdsch_antenna_port_mapping(uint8_t dmrs_cfg_type,
                                                      uint8_t dmrs_max_len,
                                                      uint8_t are_both_cws_enabled,
                                                      uint32_t nof_layers,
                                                      uint32_t nof_dl_antenna_ports,
                                                      struct srsran_ran_zig_pdsch_antenna_port_mapping_row* out);

/* UCI Part 2 size calculator (TS38.212 CSI Part 1/Part 2 size mapping). */
struct srsran_ran_zig_uci_part2_parameter {
    uint32_t offset;
    uint32_t width;
};
struct srsran_ran_zig_uci_part2_entry {
    uint32_t nof_parameters;
    struct srsran_ran_zig_uci_part2_parameter parameters[2];
    uint32_t nof_map;
    uint16_t map[16];
};
/* Returns 0 on success; 1 invalid input/pointer, 2 payload range, 3 map size, 4 index, 5 width/count. */
int srsran_ran_zig_uci_part2_get_size(const uint64_t* payload_words,
                                       uint32_t        nof_payload_words,
                                       uint32_t        payload_nof_bits,
                                       const struct srsran_ran_zig_uci_part2_entry* entries,
                                       uint32_t        nof_entries,
                                       uint32_t*       out_size);

/* DRX valid timer/cycle value tables (TS38.331). Returned pointers have static lifetime. */
const uint64_t* srsran_ran_zig_drx_valid_long_cycle_values(uint32_t* out_len);
const uint64_t* srsran_ran_zig_drx_valid_on_duration_timer_values(uint32_t* out_len);
const uint64_t* srsran_ran_zig_drx_valid_inactivity_timer_values(uint32_t* out_len);
const uint64_t* srsran_ran_zig_drx_valid_retx_timer_values(uint32_t* out_len);

/* E1AP cause to NGAP cause conversion (TS38.463/TS38.413). */
int srsran_ran_zig_e1ap_to_ngap_cause(uint8_t e1ap_kind,
                                       uint8_t value,
                                       uint8_t* out_ngap_kind,
                                       uint8_t* out_ngap_value);

/* F1AP cause to NGAP/NRPPa cause conversion tables (TS38.473/TS38.413/TS38.455). */
int srsran_ran_zig_f1ap_to_ngap_cause(uint8_t f1ap_kind,
                                       uint8_t value,
                                       uint8_t* out_ngap_kind,
                                       uint8_t* out_ngap_value);
int srsran_ran_zig_f1ap_to_nrppa_cause(uint8_t f1ap_kind,
                                        uint8_t value,
                                        uint8_t* out_nrppa_kind,
                                        uint8_t* out_nrppa_value);

/* PRACH helper validation rules (TS38.211/TS38.331). */
struct srsran_ran_zig_prach_interval {
    uint8_t start;
    uint8_t stop;
};
int srsran_ran_zig_prach_config_index_is_valid(uint8_t prach_cfg_idx,
                                                uint8_t frequency_range,
                                                uint8_t duplex_mode,
                                                struct srsran_ran_zig_prach_interval* out_intervals,
                                                uint32_t out_capacity,
                                                uint32_t* out_nof_intervals);
uint8_t srsran_ran_zig_prach_zero_correlation_zone_is_valid(uint8_t zero_correlation_zone,
                                                              uint8_t format,
                                                              uint8_t duplex_mode);
int srsran_ran_zig_prach_nof_ssb_per_ro_and_cb_preambles_is_valid(uint8_t nof_ssb_per_ro,
                                                                   uint8_t nof_cb_preambles_per_ssb);
int srsran_ran_zig_prach_root_sequence_index_is_valid(uint32_t prach_root_seq_idx,
                                                       uint8_t format,
                                                       uint32_t* out_max);

/* CSI report on PUCCH/PUSCH bit-width helpers (TS38.212 6.3.1.1.2). */
struct srsran_ran_zig_ri_li_cqi_cri_sizes {
    uint32_t ri;
    uint32_t li;
    uint32_t wideband_cqi_first_tb;
    uint32_t wideband_cqi_second_tb;
    uint32_t subband_diff_cqi_first_tb;
    uint32_t subband_diff_cqi_second_tb;
    uint32_t cri;
};
int srsran_ran_zig_get_ri_li_cqi_cri_sizes(uint8_t pmi_codebook,
                                            uint32_t ri_restriction_count,
                                            uint8_t ri,
                                            uint32_t nof_csi_rs_resources,
                                            struct srsran_ran_zig_ri_li_cqi_cri_sizes* out);
int srsran_ran_zig_csi_report_get_size_pmi(uint8_t codebook, uint8_t ri, uint32_t* out_size);

/* PRACH TDD pattern fitting helper. Returns 0 fits, 1 failed slot in interval [out_start,out_stop), 2 invalid input. */
int srsran_ran_zig_prach_fits_in_tdd_pattern(const struct srsran_ran_zig_tdd_config* tdd_cfg,
                                              const uint8_t* prach_slots,
                                              uint32_t nof_prach_slots,
                                              uint32_t nof_slots_per_ref_slot,
                                              uint32_t start_slot_pusch_scs,
                                              uint32_t prach_length_slots,
                                              uint32_t* out_start,
                                              uint32_t* out_stop);

/* CSI report PUCCH Part 1 report size (max over ranks, TS38.212 Table 6.3.1.1.2-7). */
int srsran_ran_zig_csi_report_pucch_part1_size(uint8_t pmi_codebook,
                                                uint8_t quantities,
                                                uint32_t ri_restriction_count,
                                                uint32_t nof_csi_rs_resources,
                                                uint32_t* out_size);

/* CSI report PUSCH size and UCI Part 2 correspondence (TS38.212 6.3.2.1.2). */
struct srsran_ran_zig_csi_report_pusch_size_result {
    uint32_t part1_size;
    uint32_t has_part2_entry;
    uint32_t parameter_offset;
    uint32_t parameter_width;
    uint32_t nof_map;
    uint16_t map[16];
    uint32_t part2_min_size;
    uint32_t part2_max_size;
};
int srsran_ran_zig_csi_report_pusch_size(uint8_t pmi_codebook,
                                          uint8_t quantities,
                                          uint8_t ri_restriction_mask,
                                          uint32_t ri_restriction_count,
                                          uint32_t nof_csi_rs_resources,
                                          struct srsran_ran_zig_csi_report_pusch_size_result* out);

/* CSI report on PUXCH unpack helpers (TS38.212 6.3.1.1.2). */
struct srsran_ran_zig_csi_pmi_typeI_unpack_result {
    uint32_t i_1_1;
    uint32_t i_1_3;
    uint32_t i_2;
    uint32_t has_i_1_3;
    uint32_t field_size;
};
int srsran_ran_zig_csi_report_extract_bits(uint64_t raw_bits,
                                            uint32_t packed_size,
                                            uint32_t start,
                                            uint32_t nof_bits,
                                            uint32_t* out_value);
int srsran_ran_zig_csi_report_unpack_pmi_typeI_4ports(uint64_t raw_bits,
                                                       uint32_t packed_size,
                                                       uint8_t ri,
                                                       struct srsran_ran_zig_csi_pmi_typeI_unpack_result* out);
int srsran_ran_zig_csi_report_unpack_ri(uint64_t raw_bits,
                                         uint32_t packed_size,
                                         uint8_t restriction_mask,
                                         uint32_t restriction_count,
                                         uint8_t* out_ri,
                                         uint32_t* out_packed_ri);

/* CSI report PUCCH rank-specific size and payload validation. */
int srsran_ran_zig_csi_report_pucch_size_for_ri(uint8_t pmi_codebook,
                                                 uint8_t quantities,
                                                 uint32_t ri_restriction_count,
                                                 uint32_t nof_csi_rs_resources,
                                                 uint8_t ri,
                                                 uint32_t* out_size);
int srsran_ran_zig_csi_report_validate_pucch_payload(uint64_t raw_bits,
                                                      uint32_t packed_size,
                                                      uint8_t pmi_codebook,
                                                      uint8_t quantities,
                                                      uint32_t ri_restriction_count,
                                                      uint32_t nof_csi_rs_resources,
                                                      uint32_t* out_valid);

/* CSI report PUCCH unpack layout (TS38.212 Table 6.3.1.1.2-7). */
struct srsran_ran_zig_csi_report_pucch_unpack_result {
    uint32_t cri;
    uint32_t ri;
    uint32_t has_li;
    uint32_t li;
    uint32_t has_first_tb_cqi;
    uint32_t first_tb_cqi;
    uint32_t has_second_tb_cqi;
    uint32_t second_tb_cqi;
    uint32_t has_pmi;
    uint32_t pmi_kind;
    uint32_t pmi_two;
    uint32_t pmi_i_1_1;
    uint32_t pmi_i_1_3;
    uint32_t pmi_has_i_1_3;
    uint32_t pmi_i_2;
    uint32_t packed_ri;
    uint32_t part1_size;
    uint32_t size_without_padding;
    uint32_t final_count;
};
int srsran_ran_zig_csi_report_unpack_pucch(uint64_t raw_bits,
                                            uint32_t packed_size,
                                            uint8_t pmi_codebook,
                                            uint8_t quantities,
                                            uint8_t restriction_mask,
                                            uint32_t restriction_count,
                                            uint32_t nof_csi_rs_resources,
                                            struct srsran_ran_zig_csi_report_pucch_unpack_result* out);

/* NGAP cause to F1AP/E1AP cause conversion tables (TS38.413/TS38.473/TS38.463). */
int srsran_ran_zig_ngap_to_f1ap_cause(uint8_t ngap_kind,
                                       uint8_t value,
                                       uint8_t* out_f1ap_kind,
                                       uint8_t* out_f1ap_value);
int srsran_ran_zig_ngap_to_e1ap_cause(uint8_t ngap_kind,
                                       uint8_t value,
                                       uint8_t* out_e1ap_kind,
                                       uint8_t* out_e1ap_value);

/* Precoding codebook weight matrix constructors (TS38.214 5.2.2.2.1). */
struct srsran_ran_zig_precoding_complex {
    float real;
    float imag;
};
struct srsran_ran_zig_precoding_matrix {
    uint32_t nof_layers;
    uint32_t nof_ports;
    struct srsran_ran_zig_precoding_complex coef[16];
};
int srsran_ran_zig_make_one_layer_one_port(uint32_t nof_ports,
                                            uint32_t selected_i_port,
                                            struct srsran_ran_zig_precoding_matrix* out);
int srsran_ran_zig_make_one_layer_all_ports(uint32_t nof_ports,
                                             struct srsran_ran_zig_precoding_matrix* out);
int srsran_ran_zig_make_identity(uint32_t nof_streams, struct srsran_ran_zig_precoding_matrix* out);
int srsran_ran_zig_make_one_layer_two_ports(uint32_t i_codebook,
                                             struct srsran_ran_zig_precoding_matrix* out);
int srsran_ran_zig_make_two_layer_two_ports(uint32_t i_codebook,
                                             struct srsran_ran_zig_precoding_matrix* out);

/* TypeI-SinglePanel 4-port precoding beam constructors (TS38.214 5.2.2.2.1). */
int srsran_ran_zig_make_one_layer_four_ports_type1_sp_mode1(uint32_t beam_azimuth_id,
                                                              uint32_t pol_shift_id,
                                                              struct srsran_ran_zig_precoding_matrix* out);
int srsran_ran_zig_make_two_layer_four_ports_type1_sp_mode1(uint32_t beam_azimuth_id,
                                                              uint32_t beam_offset_id,
                                                              uint32_t pol_shift_id,
                                                              struct srsran_ran_zig_precoding_matrix* out);
int srsran_ran_zig_make_three_layer_four_ports_type1_sp(uint32_t beam_azimuth_id,
                                                         uint32_t pol_shift_id,
                                                         struct srsran_ran_zig_precoding_matrix* out);
int srsran_ran_zig_make_four_layer_four_ports_type1_sp(uint32_t beam_azimuth_id,
                                                        uint32_t pol_shift_id,
                                                        struct srsran_ran_zig_precoding_matrix* out);

/* PRACH configuration lookup tables (TS38.211 Tables 6.3.3.2-2/3/4). */
struct srsran_ran_zig_prach_configuration {
    uint8_t  format;
    uint32_t x;
    uint8_t  y[2];
    uint32_t nof_y;
    uint8_t  slots[40];
    uint32_t nof_slots;
    uint8_t  starting_symbol;
    uint8_t  nof_prach_slots_within_subframe;
    uint8_t  nof_occasions_within_slot;
    uint8_t  duration;
};
int srsran_ran_zig_prach_configuration_get(uint8_t frequency_range,
                                            uint8_t duplex_mode,
                                            uint8_t prach_config_index,
                                            struct srsran_ran_zig_prach_configuration* out);

/* PUSCH TPMI selection (TS38.211 Tables 6.3.1.5-1..7 and TS38.212/38.214). */
struct srsran_ran_zig_pusch_tpmi_layer_info {
    uint32_t tpmi;
    float avg_sinr_db;
    float sinr_db_layer[4];
    uint32_t nof_layers;
};
struct srsran_ran_zig_pusch_tpmi_select_info {
    uint32_t nof_layers;
    struct srsran_ran_zig_pusch_tpmi_layer_info layers[4];
};
int srsran_ran_zig_pusch_tpmi_select(uint32_t nof_rx_ports,
                                       uint32_t nof_tx_ports,
                                       const struct srsran_ran_zig_precoding_complex* channel,
                                       float noise_variance,
                                       uint32_t max_rank,
                                       uint32_t codebook_subset,
                                       struct srsran_ran_zig_pusch_tpmi_select_info* out);

/* Combined PRACH configuration + preamble validation info helper. */
typedef struct {
    uint8_t  format;
    uint32_t preamble_scs;
    uint32_t sequence_length;
    uint32_t nof_symbols;
    uint32_t cp_kappa;
    uint8_t  support_restricted_sets;
} srsran_ran_zig_prach_validation_info_result;

int srsran_ran_zig_prach_validation_info(uint8_t                      frequency_range,
                                        uint8_t                      duplex_mode,
                                        uint8_t                      prach_config_index,
                                        uint8_t                      common_scs,
                                        srsran_ran_zig_prach_validation_info_result* out);

/* M13 P20 DU-high CBS encoder helpers. */
int32_t srsran_ran_zig_cbs_select_encoding(uint32_t data_coding_scheme);
int32_t srsran_ran_zig_cbs_nof_gsm7_chars(const uint8_t* data, uint32_t data_len);
int32_t srsran_ran_zig_cbs_gsm7_encode(uint8_t* out, uint32_t out_len, const uint8_t* data, uint32_t data_len);
int32_t srsran_ran_zig_cbs_ucs2_encode(uint8_t* out, uint32_t out_len, const uint8_t* data, uint32_t data_len);

/* M13 P25 MAC metrics report scheduling and RU OFH timing notifier helpers. */
uint32_t srsran_ran_zig_mac_metrics_report_offset(uint64_t last_sl_count, uint32_t period_slots);
uint32_t srsran_ran_zig_ru_ofh_half_slot_symbol(uint32_t nof_symbols_per_slot);
uint32_t srsran_ran_zig_ru_ofh_full_slot_symbol(uint32_t nof_symbols_per_slot);
uint64_t srsran_ran_zig_ru_ofh_slot_offset_ns(uint32_t nof_slot_offset_du_ru, uint32_t nof_slots_per_subframe);
uint32_t srsran_ran_zig_ru_ofh_symbol_boundary_kind(uint32_t symbol_index,
                                                     uint32_t half_slot_symbol,
                                                     uint32_t full_slot_symbol);

/* M13 P28 SRS/RA resource helpers. */
int32_t srsran_ran_zig_srs_bw_param(uint32_t nof_ul_rbs);
int32_t srsran_ran_zig_srs_freq_shift(uint32_t c_srs, uint32_t nof_ul_rbs);
uint32_t srsran_ran_zig_ra_cfra_nof_preambles(uint32_t total_nof_ra_preambles,
                                               uint32_t nof_cb_preambles_per_ssb);

/* M14 P29 DU-high clock rollover and test-mode RNTI/cell helpers. */
int32_t srsran_ran_zig_du_clock_rollover_delta(int32_t diff, int32_t max_slot_diff);
int32_t srsran_ran_zig_du_clock_skipped_subframes(int32_t diff_slots, uint32_t slots_per_subframe);
int32_t srsran_ran_zig_mac_test_mode_cell_index(uint32_t rnti, uint32_t rnti_start, uint32_t nof_ues);

/* M14 P33 DU config helper and remaining protocol boundary helpers. */
void srsran_ran_zig_du_pucch_inner_bounds(uint32_t bwp_size,
                                          uint32_t start_prb,
                                          uint32_t nof_prbs,
                                          int second_hop_present,
                                          uint32_t second_hop_prb,
                                          uint32_t* out_max_left,
                                          uint32_t* out_min_right);
uint32_t srsran_ran_zig_du_pucch_sr_csi_resources(uint32_t max_pucch_grants_per_slot,
                                                  uint32_t current_sr_resources,
                                                  uint32_t current_csi_resources,
                                                  double sr_period_msec,
                                                  int csi_period_present,
                                                  double csi_period_msec,
                                                  uint32_t* out_sr_resources,
                                                  uint32_t* out_csi_resources);
uint32_t srsran_ran_zig_du_max_pucch_symbols(int srs_period_present, uint32_t max_srs_symbols);
uint32_t srsran_ran_zig_du_pusch_td_dup_counts(uint32_t td_alloc_size,
                                               uint32_t max_srs_symb,
                                               uint32_t symb_per_srs,
                                               uint32_t max_allocs,
                                               uint32_t* out_res_sym_srs_max,
                                               uint32_t* out_res_sym_per_srs);
uint32_t srsran_ran_zig_metric_entry_missing(int entry_exists);
uint32_t srsran_ran_zig_test_mode_rnti_in_range(uint32_t rnti, uint32_t rnti_start, uint32_t nof_ues);

/* M15 P36 DU manager resource/UE cores and RLF/security capability helpers. */
uint32_t srsran_ran_zig_du_si_segments_uniform(uint32_t count, const uint32_t* lengths);
uint32_t srsran_ran_zig_du_metrics_init_flags(int metrics_present, int f1ap_enabled, int mac_or_sched_enabled);
uint32_t srsran_ran_zig_rlf_promote_cause(int existing_is_mac, int new_is_mac);
uint32_t srsran_ran_zig_rlf_timer_ms(int has_srb2_and_drb, uint32_t t310_ms, uint32_t t311_ms);
uint32_t srsran_ran_zig_rlf_cancel_by_crnti(int timer_running, int cause_is_mac);
uint32_t srsran_ran_zig_rlf_release_cause_is_mac(int cause_is_mac);
uint32_t srsran_ran_zig_du_ue_index_available(int ue_exists, int pending_empty);
uint32_t srsran_ran_zig_du_cell_max_ues(uint32_t sr_limit, int has_csi, uint32_t csi_limit, int has_srs, uint32_t srs_limit);
uint32_t srsran_ran_zig_du_drb_stop_once(int stopped);
uint32_t srsran_ran_zig_meas_gap_length(uint32_t scs_value, uint32_t dur_value);
uint32_t srsran_ran_zig_ue_caps_dl_mcs_table(uint32_t app_table, int caps_present, int qam256_ok, int qam64lowse_ok, int test_mode_ue);
uint32_t srsran_ran_zig_ue_caps_ul_mcs_table(uint32_t app_table,
                                             int test_mode_ue,
                                             int caps_present,
                                             int band_present,
                                             int band_qam256_ok,
                                             int any_band_qam256_ok,
                                             int qam64lowse_ok);
uint32_t srsran_ran_zig_ue_caps_interleaving(uint32_t app_value,
                                             int caps_present,
                                             int interleaving_supported,
                                             int test_mode_ue,
                                             uint32_t non_interleaved_value);
uint32_t srsran_ran_zig_ue_caps_bounded(uint32_t cfg_value, int caps_available, uint32_t caps_value, uint32_t default_value);
uint32_t srsran_ran_zig_ue_caps_harq_limit(uint32_t cell_max,
                                           int caps_present,
                                           int band_present,
                                           int ntn_supported,
                                           uint32_t caps_max,
                                           uint32_t default_max,
                                           int test_mode_ue,
                                           int ntn_band_no_caps);
uint32_t srsran_ran_zig_ue_caps_dci_field_size(uint32_t cell_dci, int caps_available, uint32_t band_dci, uint32_t default_dci);
uint32_t srsran_ran_zig_ue_caps_ul_harq_mode_b(int cell_mode_b,
                                               int test_mode_ue,
                                               int caps_ntn_supported,
                                               int caps_mode_b_supported);

uint32_t srsran_ran_zig_du_manager_running(int running);
uint32_t srsran_ran_zig_du_ue_index_invalid(uint32_t index, uint32_t invalid_index);

/* M15 P37 DU-high procedure and test-mode helpers. */
uint32_t srsran_ran_zig_du_cell_start_failed(int start_success);
uint32_t srsran_ran_zig_du_cell_stop_timeout(uint32_t count, uint32_t max_checks);
uint32_t srsran_ran_zig_du_param_config_precheck(uint32_t nof_cells,
                                                 uint32_t missing_pwr_and_rrm,
                                                 int single_no_cgi_with_ssb,
                                                 uint32_t multi_missing_cgi);
uint32_t srsran_ran_zig_du_setup_retries_exhausted(uint32_t count, uint32_t max_retries);
uint32_t srsran_ran_zig_du_setup_can_retry(uint32_t count, uint32_t max_retries);
uint32_t srsran_ran_zig_du_setup_abort(int stop_received);
uint32_t srsran_ran_zig_du_ue_reset_cause_present(int cause_present);
uint32_t srsran_ran_zig_du_ue_reset_needs_all(uint32_t ue_count);
uint32_t srsran_ran_zig_du_ric_config_precheck(int ue_found, uint32_t rrm_policy_count);
uint32_t srsran_ran_zig_du_prb_ratio_limit(uint32_t ratio_pct, uint32_t nof_prbs);
uint32_t srsran_ran_zig_du_cell_stop_action(int cell_active);
uint32_t srsran_ran_zig_du_ue_lookup_missing(int ue_found);
uint32_t srsran_ran_zig_du_ue_creation_outcome_missing(int has_outcome);
uint32_t srsran_ran_zig_du_ue_rnti_invalid(uint32_t assigned, uint32_t invalid_rnti);
uint32_t srsran_ran_zig_du_ue_release_timeout_wait(uint32_t timeout_ms);
uint32_t srsran_ran_zig_du_ue_config_change_detected(uint32_t drbs_to_setup,
                                                     uint32_t drbs_to_mod,
                                                     uint32_t srbs_to_setup,
                                                     uint32_t drbs_to_rem,
                                                     uint32_t scells_to_setup,
                                                     uint32_t scells_to_rem,
                                                     int ho_prep_present,
                                                     int full_config_required);
uint32_t srsran_ran_zig_du_test_mode_csi_layout(uint32_t nof_ports,
                                                uint32_t ri,
                                                uint32_t nof_allowed_ri,
                                                uint32_t* out_ri_bits,
                                                uint32_t* out_pad,
                                                uint32_t* out_i11_bits,
                                                uint32_t* out_i13_bits,
                                                uint32_t* out_i2_bits);
uint32_t srsran_ran_zig_du_test_mode_auto_ack_enabled(int has_delay);
uint32_t srsran_ran_zig_du_test_mode_history_present(int entry_present);

/* M15 P38 DU-high wiring/executor/converter helpers. */
uint32_t srsran_ran_zig_du_high_stop_skip(int was_running);
uint32_t srsran_ran_zig_executor_needs_decoration(int is_sync, int tracing_enabled, int has_metrics_registry, int has_throttle);
uint32_t srsran_ran_zig_executor_should_decorate_strands(int trace_enabled, int has_metrics_registry);
uint32_t srsran_ran_zig_e2_agent_present(int present);
uint32_t srsran_ran_zig_metrics_notifier_use_external(int external_present);
uint32_t srsran_ran_zig_metrics_collector_present(int present);
uint32_t srsran_ran_zig_du_duplex_is_fdd(int is_fdd);
uint32_t srsran_ran_zig_du_rlc_metrics_missing(int present);
uint32_t srsran_ran_zig_du_si_config_present(int has_si_config);
uint32_t srsran_ran_zig_du_pucch_cfg_present(int ul_present, int pucch_present);

/* M15 P39 CU-CP routine and mobility helpers. */
uint32_t srsran_ran_zig_cu_cp_ptr_missing(int present);
uint32_t srsran_ran_zig_cu_cp_ptr_present(int present);
uint32_t srsran_ran_zig_cu_cp_remaining_nonzero(uint32_t count);
uint32_t srsran_ran_zig_cu_cp_decrement_zero(uint32_t count);
uint32_t srsran_ran_zig_cu_cp_ho_timeout_ms(uint32_t t301_ms, uint32_t t304_ms, uint32_t t311_ms);
uint32_t srsran_ran_zig_cu_cp_ho_target_timeout_ms(uint32_t t304_ms);
uint32_t srsran_ran_zig_cu_cp_ho_release_timer_ms(uint32_t ho_timeout_ms);
uint32_t srsran_ran_zig_cu_cp_unpack_failed(int unpack_succeeded);
uint32_t srsran_ran_zig_cu_cp_security_context_ready(int initialized);
uint32_t srsran_ran_zig_cu_cp_cu_up_index_valid(uint32_t index, uint32_t invalid_index);
uint32_t srsran_ran_zig_cu_cp_map_entry_missing(int entry_exists);

/* M15 P40 CU-CP controller/processor/repository/security helpers. */
uint32_t srsran_ran_zig_cu_cp_flag_false(int flag);
uint32_t srsran_ran_zig_cu_cp_flag_true(int flag);
uint32_t srsran_ran_zig_cu_cp_invalid_index(uint32_t index, uint32_t invalid_index);
uint32_t srsran_ran_zig_cu_cp_optional_present(int present);
uint32_t srsran_ran_zig_cu_cp_optional_id_valid(int present, uint64_t id, uint64_t invalid_id);
uint32_t srsran_ran_zig_cu_cp_conn_accept(int stopped, uint32_t count, uint32_t max_count);
uint32_t srsran_ran_zig_cu_cp_conn_close_needed(int stopped, uint32_t empty_count);
uint32_t srsran_ran_zig_cu_cp_metrics_enabled(int notifier_present, int period_nonzero);
uint32_t srsran_ran_zig_cu_cp_metrics_registry_present(int present);
uint32_t srsran_ran_zig_cu_cp_list_empty(uint32_t count);
uint32_t srsran_ran_zig_cu_cp_cu_up_selection_better(uint32_t nof_ues, uint32_t current_min, int has_selected);
uint32_t srsran_ran_zig_cu_cp_mobility_ho_precheck(int ue_found,
                                                   int reconfig_disabled,
                                                   int neighbor_invalid,
                                                   int target_du_invalid);
uint32_t srsran_ran_zig_cu_cp_security_select_ok(int selected);

/* M15 P41 E2/NGAP/RRC remaining protocol helpers. */
uint32_t srsran_ran_zig_proto_flag_true(int flag);
uint32_t srsran_ran_zig_proto_flag_false(int flag);
uint32_t srsran_ran_zig_proto_ptr_missing(int present);
uint32_t srsran_ran_zig_proto_map_entry_missing(int entry_exists);
uint32_t srsran_ran_zig_proto_container_empty(uint32_t size);
uint32_t srsran_ran_zig_proto_container_nonempty(uint32_t size);
uint32_t srsran_ran_zig_proto_with_ue_context(int with_ue_context);
uint32_t srsran_ran_zig_proto_debug_enabled(int enabled);
uint32_t srsran_ran_zig_proto_srb_missing(int present);
uint32_t srsran_ran_zig_proto_cell_count_valid(uint32_t count, uint32_t max_count);
uint32_t srsran_ran_zig_proto_gnb_ue_id_is_gnb(int is_gnb_ue_id);
uint32_t srsran_ran_zig_proto_octet_length_valid(uint32_t length, uint32_t expected);
uint32_t srsran_ran_zig_proto_ran_function_usable(int present, uint32_t definition_size);

uint32_t srsran_ran_zig_proto_ptr_present(int present);
uint32_t srsran_ran_zig_proto_srb0_check(int is_srb0);

/* M11 P7 remaining self-developed module helpers. */
uint32_t srsran_ran_zig_p7_factory_enabled(void);
uint32_t srsran_ran_zig_p7_anchor(void);
uint32_t srsran_ran_zig_p7_ptr_valid(const void* ptr);
uint32_t srsran_ran_zig_p7_bool_identity(double value);
uint32_t srsran_ran_zig_p7_nonzero_u32(uint32_t value);
uint32_t srsran_ran_zig_p7_index_exceeds(uint32_t index, uint32_t size);
uint32_t srsran_ran_zig_p7_eq_u32(uint32_t a, uint32_t b);
uint32_t srsran_ran_zig_p7_clamp_u32(uint32_t value, uint32_t max_value);

#ifdef __cplusplus
}
#endif
