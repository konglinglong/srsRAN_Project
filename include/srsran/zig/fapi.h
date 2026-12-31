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

/// \brief Cross-language ABI struct carrying scalar fields of a DL SSB PDU for validation.
struct srsran_fapi_zig_dl_ssb_fields {
  uint32_t phys_cell_id;
  uint32_t beta_pss_profile_nr;
  uint32_t ssb_block_index;
  uint32_t ssb_subcarrier_offset;
  uint32_t ssb_offset_point_a;
  uint32_t bch_payload_is_phy_full;
  uint32_t dmrs_type_a_position;
  uint32_t case_type;
  uint32_t scs;
  uint32_t l_max;
};

/// \brief Cross-language ABI struct for FAPI SFN/slot metadata.
struct srsran_fapi_zig_slot_info {
  uint16_t sfn;
  uint16_t slot;
};

/// \brief Failure bit masks returned by srsran_fapi_zig_validate_dl_ssb.
enum {
  SRSRAN_FAPI_ZIG_SSB_ERR_PCI       = 1u << 0,
  SRSRAN_FAPI_ZIG_SSB_ERR_BETA_PSS  = 1u << 1,
  SRSRAN_FAPI_ZIG_SSB_ERR_BLOCK_IDX = 1u << 2,
  SRSRAN_FAPI_ZIG_SSB_ERR_K_SSB     = 1u << 3,
  SRSRAN_FAPI_ZIG_SSB_ERR_OFFSET_A  = 1u << 4,
  SRSRAN_FAPI_ZIG_SSB_ERR_DMRS_POS  = 1u << 5,
  SRSRAN_FAPI_ZIG_SSB_ERR_CASE      = 1u << 6,
  SRSRAN_FAPI_ZIG_SSB_ERR_SCS       = 1u << 7,
  SRSRAN_FAPI_ZIG_SSB_ERR_L_MAX     = 1u << 8
};

/// \brief Returns a mask of failed validation fields (0 if valid).
uint32_t srsran_fapi_zig_validate_dl_ssb(const struct srsran_fapi_zig_dl_ssb_fields* fields);

int srsran_fapi_zig_sfn_valid(uint32_t sfn);
int srsran_fapi_zig_slot_valid(uint32_t slot);


/// \\brief Cross-language ABI struct carrying scalar fields of a DL PRS PDU for validation.
struct srsran_fapi_zig_dl_prs_fields {
  uint32_t scs;
  uint32_t cp;
  uint32_t nid_prs;
  uint32_t comb_size;
  uint32_t comb_offset;
  uint32_t num_symbols;
  uint32_t first_symbol;
  uint32_t num_rbs;
  uint32_t start_rb;
  int32_t  power_offset_div1000;
  uint32_t has_power_offset;
};

enum {
  SRSRAN_FAPI_ZIG_PRS_ERR_SCS        = 1u << 0,
  SRSRAN_FAPI_ZIG_PRS_ERR_CP         = 1u << 1,
  SRSRAN_FAPI_ZIG_PRS_ERR_NID        = 1u << 2,
  SRSRAN_FAPI_ZIG_PRS_ERR_COMB_SIZE  = 1u << 3,
  SRSRAN_FAPI_ZIG_PRS_ERR_COMB_OFF   = 1u << 4,
  SRSRAN_FAPI_ZIG_PRS_ERR_NUM_SYMBOLS = 1u << 5,
  SRSRAN_FAPI_ZIG_PRS_ERR_SYMBOL_OFF = 1u << 6,
  SRSRAN_FAPI_ZIG_PRS_ERR_NUM_RBS    = 1u << 7,
  SRSRAN_FAPI_ZIG_PRS_ERR_START_RB   = 1u << 8,
  SRSRAN_FAPI_ZIG_PRS_ERR_POWER_OFF  = 1u << 9
};

uint32_t srsran_fapi_zig_validate_dl_prs(const struct srsran_fapi_zig_dl_prs_fields* fields);

/// \\brief FAPI adaptor pure conversions for SSB beta PSS profile.
float   srsran_fapi_zig_beta_pss_to_float(uint8_t beta_pss_profile_nr);
uint8_t srsran_fapi_zig_epre_to_beta_pss_profile(uint8_t epre);



/// \\brief FAPI adaptor index mapping helpers.
unsigned srsran_fapi_zig_pdsch_four_port_precoding_matrix_index(unsigned i_1_1, unsigned i_1_3, unsigned i_2);
unsigned srsran_fapi_zig_uci_part2_correspondence_index(unsigned nof_csi_resources,
                                                        unsigned pmi_codebook,
                                                        unsigned ri_restriction,
                                                        unsigned quantities);



/// \\brief Generic FAPI field validation decisions used by all validator adapters.
int srsran_fapi_zig_in_range_i64(int64_t value, int64_t min, int64_t max);
int srsran_fapi_zig_equal_i64(int64_t expected, int64_t value);



/// \\brief Zig PRACH FAPI->PHY context conversion result.
struct srsran_fapi_zig_prach_phy_context {
  uint32_t sfn;
  uint32_t slot;
  uint32_t sector;
  uint32_t format;
  uint32_t nof_td_occasions;
  uint32_t nof_fd_occasions;
  uint32_t start_symbol;
  uint32_t start_preamble_index;
  uint32_t nof_preamble_indices;
  uint32_t pusch_scs;
  uint32_t restricted_set;
  uint32_t nof_prb_ul_grid;
  uint32_t rb_offset;
  uint32_t root_sequence_index;
  uint32_t zero_correlation_zone;
};
void srsran_fapi_zig_convert_prach_fapi_to_phy(const struct srsran_fapi_zig_prach_phy_context* in,
                                               struct srsran_fapi_zig_prach_phy_context* out);
void srsran_fapi_zig_convert_prach_mac_to_fapi(uint32_t pci, uint32_t format, int is_long_preamble,
                                               uint32_t nof_prach_occasions, uint32_t index_fd_ra,
                                               uint32_t start_symbol, uint32_t nof_cs, uint32_t nof_fd_ra,
                                               uint32_t start_preamble_index, uint32_t nof_preamble_indices,
                                               uint32_t* out_nof_occasions, uint32_t* out_format,
                                               uint32_t* out_index_fd_ra, uint32_t* out_start_symbol,
                                               uint32_t* out_nof_cs, uint32_t* out_nof_fd_ra,
                                               uint32_t* out_start_preamble_index, uint32_t* out_nof_preamble_indices);



struct srsran_fapi_zig_csi_rs_phy_config {
  uint32_t sfn;
  uint32_t slot;
  uint32_t scs;
  uint32_t cp;
  uint32_t start_rb;
  uint32_t nof_rb;
  uint32_t cell_bandwidth_prb;
  uint32_t row;
  uint32_t freq_mask;
  uint32_t k_ref_count;
  uint32_t k_ref[8];
  uint32_t symbol_l0;
  uint32_t symbol_l1;
  uint32_t cdm;
  uint32_t freq_density;
  uint32_t scrambling_id;
  uint32_t power_control_offset_ss;
  int32_t  amplitude_db;
  uint32_t nof_ports;
};
void srsran_fapi_zig_convert_csi_rs_fapi_to_phy(const struct srsran_fapi_zig_csi_rs_phy_config* in,
                                                struct srsran_fapi_zig_csi_rs_phy_config* out);

struct srsran_fapi_zig_ssb_phy_config {
  uint32_t sfn;
  uint32_t slot;
  uint32_t scs;
  uint32_t phys_cell_id;
  uint32_t ssb_idx;
  uint32_t l_max;
  uint32_t subcarrier_offset;
  uint32_t offset_pointA;
  uint32_t pattern_case;
  uint32_t common_scs;
  float    beta_pss;
};
void srsran_fapi_zig_convert_ssb_fapi_to_phy(const struct srsran_fapi_zig_ssb_phy_config* in,
                                             struct srsran_fapi_zig_ssb_phy_config* out);



/// \\brief PDSCH FAPI->PHY field conversion input/output.
struct srsran_fapi_zig_pdsch_phy_config {
  /* Inputs. */
  uint32_t sfn, slot, scs, rnti, bwp_size, bwp_start, cp, nid_pdsch;
  uint32_t nof_codewords;
  uint32_t cw_mod_order[2];
  uint32_t cw_rv[2];
  uint32_t dl_dmrs_symb_pos, ref_point, dmrs_type, scrambling_id, nscid;
  uint32_t nof_cdm_groups_without_data, start_symbol_index, nof_symbols;
  uint32_t resource_alloc, rb_start, rb_size, vrb_to_prb_mapping;
  uint8_t  rb_bitmap[36];
  uint32_t coreset_start_point, initial_dl_bwp_size, trans_type;
  uint32_t power_kind, power_control_offset_ss;
  int32_t  power_control_offset_profile_nr;
  float    dmrs_power_offset_sss_db, data_power_offset_sss_db;
  uint32_t ldpc_base_graph, tb_size_lbrm_bytes;
  /* Outputs. */
  uint32_t out_n_scid, out_ref_point, out_dmrs_type;
  uint32_t out_cw_modulation[2];
  uint32_t out_power_valid;
  float    out_ratio_pdsch_data_to_sss_db, out_ratio_pdsch_dmrs_to_sss_db;
  uint32_t out_rb_bitmap_words[9];
  uint32_t out_vrb_kind, out_n_start_coreset, out_n_bwp_i_start, out_n_bwp_i_size, out_n_bwp_init_size, out_l_i;
};
void srsran_fapi_zig_convert_pdsch_fapi_to_phy(const struct srsran_fapi_zig_pdsch_phy_config* in,
                                               struct srsran_fapi_zig_pdsch_phy_config* out);



/// \\brief PDSCH MAC->FAPI helper conversions.
uint32_t srsran_fapi_zig_pdsch_mac_trans_type(uint32_t coreset_id_is_zero, uint32_t ss_type,
                                               uint32_t is_interleaved, uint32_t is_dci_1_0,
                                               uint32_t coreset0_configured);
void srsran_fapi_zig_pdsch_mac_coreset_params(uint32_t trans_type, uint32_t coreset_start_crb,
                                              uint32_t coreset0_len, uint32_t bwp_len,
                                              uint32_t is_coreset0_config, uint32_t* out_coreset_start,
                                              uint32_t* out_initial_dl_bwp_size);
uint32_t srsran_fapi_zig_vrb_mapping_mac_to_fapi(uint32_t vrb_mapping);
void srsran_fapi_zig_pack_rbg_bitmap(uint64_t rbg_bitmap, uint32_t count, uint8_t* out, uint32_t out_bytes);
uint32_t srsran_fapi_zig_bits_per_symbol(uint32_t modulation);
uint32_t srsran_fapi_zig_ldpc_base_graph(float code_rate, uint64_t tb_bits);
uint32_t srsran_fapi_zig_power_offset_ss_from_db(int32_t db);


/// \\brief PUSCH FAPI->PHY field conversion input/output.
struct srsran_fapi_zig_pusch_phy_config {
  uint32_t sfn, slot, scs, rnti, bwp_start, bwp_size, cp;
  uint32_t qam_mod_order, target_code_rate_tenths, nid_pusch, num_layers;
  uint32_t ul_dmrs_symb_pos, transform_precoding, pusch_dmrs_identity;
  uint32_t dmrs_type, pusch_dmrs_scrambling_id, nscid, num_dmrs_cdm_grps_no_data;
  uint32_t start_symbol_index, nr_of_symbols, tb_size_lbrm_bytes, tx_direct_current_location;
  uint32_t resource_alloc, rb_start, rb_size;
  uint8_t  rb_bitmap[36];
  uint32_t pusch_data_present, rv_index, ldpc_base_graph, new_data, harq_process_id, tb_size;
  uint32_t uci_present, harq_ack_bit_length, csi_part1_bit_length, alpha_scaling, flags_csi_part2;
  /* Outputs. */
  uint32_t out_modulation;
  float    out_target_code_rate;
  uint32_t out_dmrs_kind, out_dmrs_type, out_n_scid;
  uint32_t out_has_dc_position, out_dc_position;
  uint32_t out_rb_bitmap_words[9];
  uint32_t out_codeword_present, out_rv, out_ldpc_base_graph, out_new_data, out_harq_process_id, out_tb_size;
  uint32_t out_uci_present, out_nof_harq_ack, out_nof_csi_part1;
  float    out_alpha_scaling;
  uint32_t out_csi_part2_present;
};
void srsran_fapi_zig_convert_pusch_fapi_to_phy(const struct srsran_fapi_zig_pusch_phy_config* in,
                                               struct srsran_fapi_zig_pusch_phy_config* out);
float srsran_fapi_zig_alpha_scaling_to_float(uint32_t alpha_scaling);
uint32_t srsran_fapi_zig_uci_part2_map_scope(uint32_t scope);


/// \\brief PUCCH FAPI->PHY field conversion input/output.
struct srsran_fapi_zig_pucch_phy_config {
  uint32_t sfn, slot, scs, rnti, bwp_size, bwp_start, cp, format_type;
  uint32_t prb_start, prb_size, start_symbol_index, nr_of_symbols;
  uint32_t intra_slot_frequency_hopping, second_hop_prb;
  uint32_t nid_pucch_hopping, initial_cyclic_shift, nid_pucch_scrambling, time_domain_occ_index;
  uint32_t nid0_pucch_dmrs_scrambling, sr_bit_len, bit_len_harq, csi_part1_bit_length;
  uint32_t add_dmrs_flag, pi2_bpsk, pre_dft_occ_idx, pre_dft_occ_len;
  uint32_t out_format, out_second_hop_present, out_second_hop_prb, out_sr_opportunity, out_context_has_f0_f1;
  uint32_t out_n_id, out_n_id_0, out_n_id_hopping, out_n_id_scrambling;
  uint32_t out_nof_harq_ack, out_nof_sr, out_nof_csi_part1, out_nof_csi_part2;
  uint32_t out_initial_cyclic_shift, out_nof_symbols, out_start_symbol_index, out_time_domain_occ;
  uint32_t out_additional_dmrs, out_pi2_bpsk, out_occ_index, out_occ_length;
};
void srsran_fapi_zig_convert_pucch_fapi_to_phy(const struct srsran_fapi_zig_pucch_phy_config* in,
                                               struct srsran_fapi_zig_pucch_phy_config* out);

/// \\brief PUCCH MAC->FAPI field conversion input/output.
struct srsran_fapi_zig_pucch_mac_config {
  uint32_t format_type, sr_bits, harq_ack_nof_bits, csi_part1_nof_bits;
  uint32_t second_hop_start, second_hop_length, f4_orthog_seq_idx;
  uint32_t out_intra_slot_frequency_hopping, out_second_hop_prb, out_sr_bits, out_m0;
};
void srsran_fapi_zig_convert_pucch_mac_to_fapi(const struct srsran_fapi_zig_pucch_mac_config* in,
                                               struct srsran_fapi_zig_pucch_mac_config* out);

/* M11 P4 FAPI/FAPI-adaptor helpers. */
uint32_t srsran_fapi_zig_p4_decorator_mode(int has_bufferer, int has_logging);
uint32_t srsran_fapi_zig_p4_ptr_valid(const void* ptr);
uint32_t srsran_fapi_zig_p4_factory_enabled(void);
uint32_t srsran_fapi_zig_p4_nonzero_u32(uint32_t value);
float srsran_fapi_zig_p4_sinr_to_db(uint32_t sinr);
float srsran_fapi_zig_p4_rsrp_to_dbm(int32_t rsrp);
float srsran_fapi_zig_p4_rssi_to_dbm(int32_t rssi);
uint32_t srsran_fapi_zig_p4_slots_ahead_ns(uint32_t nof_slots, uint32_t slots_per_subframe);
uint32_t srsran_fapi_zig_p4_csi_start_rb_aligned(uint32_t value);
uint32_t srsran_fapi_zig_p4_reg_bundle_size_valid(int interleaved, uint32_t duration, uint32_t value);
uint32_t srsran_fapi_zig_p4_pdsch_dmrs_add_pos_valid(uint32_t value);
uint32_t srsran_fapi_zig_p4_or_flags(int a, int b);
uint32_t srsran_fapi_zig_p4_prach_start_preamble_linked(uint32_t value, uint32_t linked_value);
uint32_t srsran_fapi_zig_p4_pusch_dmrs_symbols_valid(uint32_t value, int transform_precoding);
uint32_t srsran_fapi_zig_p4_srs_comb_size_valid(uint32_t value);
uint32_t srsran_fapi_zig_p4_pdsch_cw_is_first(uint32_t cw_index);
uint32_t srsran_fapi_zig_p4_csi_type_supported(int is_nzp, int is_zp);
float srsran_fapi_zig_p4_prs_power_offset_or_zero(int has_value, float value);
uint32_t srsran_fapi_zig_p4_precoding_ports_case(uint32_t nof_ports);
uint32_t srsran_fapi_zig_p4_index_exceeds(uint32_t index, uint32_t size);
uint32_t srsran_fapi_zig_p4_next_offset(uint32_t offset);
uint32_t srsran_fapi_zig_p4_add_offset(uint32_t offset, uint32_t index);
uint32_t srsran_fapi_zig_p4_ta_is_negative(float ta_seconds);

/* M11 P4 FAPI additional helpers. */
uint32_t srsran_fapi_zig_p4_slot_diff_above_ahead(int32_t difference, uint32_t nof_slots_ahead);
uint32_t srsran_fapi_zig_p4_slot_diff_current_or_past(int32_t difference);
uint32_t srsran_fapi_zig_p4_eq_u32(uint32_t a, uint32_t b);
uint32_t srsran_fapi_zig_p4_zero_u32(void);
uint32_t srsran_fapi_zig_p4_div_u32(uint32_t a, uint32_t b);
float srsran_fapi_zig_p4_snr_to_db(int32_t snr);

#ifdef __cplusplus
}
#endif
