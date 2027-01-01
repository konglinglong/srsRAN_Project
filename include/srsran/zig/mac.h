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

/* M8 scheduler/MAC/DU helpers backed by Zig. */

uint32_t srsran_mac_zig_cqi_to_mcs(uint32_t cqi, uint32_t mcs_table);
uint32_t srsran_mac_zig_snr_to_mcs_ul(double snr, uint32_t mcs_table, int use_transform_precoder);
uint32_t srsran_mac_zig_sr_diff_mod_zero(uint32_t slot_diff, uint32_t period_slots);
uint32_t srsran_mac_zig_bsr_buffer_size(uint32_t index, uint32_t format);
uint32_t srsran_mac_zig_sbsr_lcg_id(uint8_t byte);
uint32_t srsran_mac_zig_sbsr_buffer_size(uint8_t byte);
uint32_t srsran_mac_zig_ph_to_db_range(uint32_t ph, int32_t* out_min, int32_t* out_max);
uint32_t srsran_mac_zig_p_cmax_to_dbm_range(uint32_t p_cmax, int32_t* out_min, int32_t* out_max);
uint32_t srsran_mac_zig_harq_max_pdu_len(uint32_t cell_nof_prbs, uint32_t nof_ports);


int64_t  srsran_mac_zig_ta_avg_n_ta_diff(const int64_t* samples, uint32_t count);
uint32_t srsran_mac_zig_ta_new_command(int64_t n_ta_diff, uint32_t scs_pow2, float target);
uint32_t srsran_mac_zig_ta_threshold_reached(uint32_t new_t_a, int32_t threshold);
uint32_t srsran_mac_zig_drx_in_on_duration(uint32_t slot_mod, uint32_t win_start, uint32_t win_stop, uint32_t period);
uint32_t srsran_mac_zig_rnti_candidate(uint32_t counter, uint32_t range, uint32_t min_rnti);
uint32_t srsran_mac_zig_nominal_rbg_size(uint32_t bwp_nof_prb, int is_config_1);
uint32_t srsran_mac_zig_nof_rbgs(uint32_t crb_start, uint32_t crb_stop, uint32_t nominal_p);
uint32_t srsran_mac_zig_rbg_size(uint32_t crb_start, uint32_t crb_stop, uint32_t nominal_p, uint32_t rbg_idx);
uint32_t srsran_mac_zig_prb_to_rbg_idx(uint32_t prb_idx, uint32_t nominal_p, uint32_t first_rbg_size);
uint32_t srsran_mac_zig_find_free_drb_lcid(const uint16_t* used, uint32_t count);
uint32_t srsran_mac_zig_drx_long_cycle_enable(int ue_supported, int cell_has_drx, uint32_t cell_long_cycle_ms);
uint32_t srsran_mac_zig_srs_start_symbol(uint32_t max_nof_symbols,
                                         int      has_tdd,
                                         uint32_t pattern1_ul_symbols,
                                         int      has_pattern2,
                                         uint32_t pattern2_ul_symbols);

uint64_t srsran_mac_zig_pack_sfn_time(uint32_t sfn, uint32_t subframe_idx, uint64_t timestamp_ns);
uint32_t srsran_mac_zig_unpack_sfn_sf(uint64_t packed);
uint64_t srsran_mac_zig_load_time_ns(uint64_t packed, uint64_t now_ns);
uint32_t srsran_mac_zig_rach_is_cfra(uint32_t preamble_id, uint32_t preamble_count, uint32_t nof_cb_preambles);
uint32_t srsran_mac_zig_harq_report_status(int is_valid, int bit);
uint32_t srsran_mac_zig_drb_setup_precheck(int qos_exists, int rlc_mode_match, int ul_tnl_empty, int drb_exists);
uint32_t srsran_mac_zig_drb_mod_precheck(int drb_exists, int ul_tnl_empty);
uint32_t srsran_mac_zig_coreset0_validation(uint32_t scs_common, uint32_t ssb_scs, uint32_t coreset0_idx, uint32_t searchspace0_idx);

double   srsran_mac_zig_pf_metric(double estim_rate, double avg_rate, double fairness_coeff);
double   srsran_mac_zig_combine_qos_metrics(double pf_weight,
                                            double gbr_weight,
                                            double prio_weight,
                                            double delay_weight,
                                            int    gbr_prioritized);
uint32_t srsran_mac_zig_clamp_slot_elapsed(int valid_prev, uint32_t slot_diff);
uint32_t srsran_mac_zig_csi_offset_exceeds_grant_cnt(uint32_t        offset_candidate,
                                                     uint32_t        max_pucch_grants_per_slot,
                                                     uint32_t        lcm_csi_sr_period,
                                                     uint32_t        csi_period_slots,
                                                     const uint32_t* counts,
                                                     uint32_t        counts_len);

/* TS38.211 TypeA single-duration DMRS symbol masks (14-bit slot mask). */
uint32_t srsran_mac_zig_pusch_dmrs_type_a_single_mask(uint32_t type_a_pos,
                                                       uint32_t additional_position,
                                                       uint32_t last_symbol);
uint32_t srsran_mac_zig_pdsch_dmrs_type_a_single_mask(uint32_t type_a_pos,
                                                       uint32_t additional_position,
                                                       uint32_t last_symbol,
                                                       uint32_t lte_crs_match_around,
                                                       uint32_t ue_capable_additional_dmrs_dl_alt);

/* TS38.214 PDSCH PRB/TBS inverse calculation helpers. */
struct srsran_mac_zig_prbs_tbs {
    uint32_t nof_prbs;
    uint32_t tbs_bytes;
};
uint32_t srsran_mac_zig_estimate_required_nof_prbs(uint32_t payload_size_bytes,
                                                     uint32_t nof_symb_sh,
                                                     uint32_t nof_dmrs_prb,
                                                     uint32_t nof_oh_prb,
                                                     uint32_t modulation_order,
                                                     float    target_code_rate,
                                                     uint32_t nof_layers,
                                                     uint32_t tb_scaling_field,
                                                     uint32_t max_nof_available_rbs);
int srsran_mac_zig_get_nof_prbs(uint32_t payload_size_bytes,
                                 uint32_t nof_symb_sh,
                                 uint32_t nof_dmrs_prb,
                                 uint32_t nof_oh_prb,
                                 uint32_t modulation_order,
                                 float    target_code_rate,
                                 uint32_t nof_layers,
                                 uint32_t tb_scaling_field,
                                 uint32_t max_nof_available_rbs,
                                 struct srsran_mac_zig_prbs_tbs* out);

/* TS38.213 Table 9.2.1-1 default PUCCH resource helpers. */
struct srsran_mac_zig_pucch_default_resource_info {
    uint32_t format;
    uint32_t first_symbol_index;
    uint32_t nof_symbols;
    uint32_t rb_bwp_offset;
    uint8_t  cs_indexes[4];
    uint32_t nof_cs;
};
uint32_t srsran_mac_zig_pucch_default_resource_index(uint32_t n_cce, uint32_t nof_cce, uint32_t delta_pri);
int srsran_mac_zig_pucch_default_prb_index(uint32_t r_pucch,
                                            uint32_t rb_bwp_offset,
                                            uint32_t nof_cs,
                                            uint32_t n_bwp_size,
                                            uint32_t* out_first,
                                            uint32_t* out_second);
int srsran_mac_zig_pucch_default_cyclic_shift(uint32_t r_pucch, uint32_t nof_cs, uint32_t* out);
int srsran_mac_zig_pucch_default_resource_get(uint32_t row_index,
                                           uint32_t n_bwp_size,
                                           struct srsran_mac_zig_pucch_default_resource_info* out);

/* Scheduler CSI reporting / CSI-RS slot helper predicates. */
uint32_t srsran_mac_zig_is_csi_reporting_slot(uint32_t slot_count,
                                               uint32_t csi_offset,
                                               uint32_t csi_period,
                                               uint32_t hyperframe_slots);
uint32_t srsran_mac_zig_is_csi_rs_slot(uint32_t dl_enabled,
                                        uint32_t has_zp,
                                        uint32_t has_nzp,
                                        uint32_t slot_count,
                                        uint32_t hyperframe_slots,
                                        const uint32_t* zp_offsets,
                                        const uint32_t* zp_periods,
                                        uint32_t nof_zp,
                                        const uint32_t* nzp_offsets,
                                        const uint32_t* nzp_periods,
                                        uint32_t nof_nzp);

/* Scheduler PDCCH aggregation level mapping. */
uint32_t srsran_mac_zig_map_cqi_to_aggregation_level(float    cqi,
                                                       uint32_t cqi_table,
                                                       const uint8_t* pdcch_candidates,
                                                       uint32_t pdcch_candidates_len,
                                                       uint32_t nof_dci_bits);

/* TS38.214 PDSCH default time-domain allocation A tables. */
struct srsran_mac_zig_pdsch_td_alloc {
    uint32_t k0;
    uint32_t map_type;
    uint32_t start;
    uint32_t length;
};
int srsran_mac_zig_pdsch_default_time_allocation_A_get(uint32_t cp,
                                                         uint32_t row_index,
                                                         uint32_t dmrs_pos,
                                                         struct srsran_mac_zig_pdsch_td_alloc* out);
int srsran_mac_zig_pdsch_default_time_allocation_A_table_get(uint32_t cp,
                                                               uint32_t dmrs_pos,
                                                               struct srsran_mac_zig_pdsch_td_alloc* out,
                                                               uint32_t out_cap);

/* TS38.214 PUSCH default time-domain allocation A tables. */
struct srsran_mac_zig_pusch_td_alloc {
    uint32_t k2;
    uint32_t map_type;
    uint32_t start;
    uint32_t length;
};
int srsran_mac_zig_pusch_default_time_allocation_A_get(uint32_t cp,
                                                         uint32_t row_index,
                                                         uint32_t scs,
                                                         struct srsran_mac_zig_pusch_td_alloc* out);
int srsran_mac_zig_pusch_default_time_allocation_A_table_get(uint32_t cp,
                                                               uint32_t scs,
                                                               struct srsran_mac_zig_pusch_td_alloc* out,
                                                               uint32_t out_cap);

/* Scheduler PUCCH guardband CRB bitmap computation. */
struct srsran_mac_zig_pucch_guardband_ded_res {
    uint32_t starting_prb;
    uint32_t nof_rbs;
    uint32_t has_second_hop;
    uint32_t second_hop_prb;
};
int srsran_mac_zig_compute_pucch_crbs(uint32_t size_ul_bwp,
                                       uint32_t common_rb_bwp_offset,
                                       uint32_t common_nof_cs,
                                       uint32_t bwp_crb_start,
                                       const struct srsran_mac_zig_pucch_guardband_ded_res* ded_res,
                                       uint32_t ded_len,
                                       uint8_t* out_bits,
                                       uint32_t out_bits_len);

/* Scheduler RBG bitmap to PRB bitmap conversion. */
int srsran_mac_zig_convert_rbgs_to_prbs(uint32_t rbgs_mask,
                                         uint32_t rbgs_size,
                                         uint32_t bwp_start,
                                         uint32_t bwp_stop,
                                         uint32_t nominal_p,
                                         uint8_t* out_bits,
                                         uint32_t out_bits_len);

/* MAC logical channel default configuration / PBR ceiling helpers. */
struct srsran_mac_zig_mac_lc_defaults {
    uint32_t priority;
    uint32_t lcg_id;
    uint32_t pbr;
    uint32_t bsd;
    uint32_t lc_sr_mask;
    uint32_t lc_sr_delay_applied;
    uint32_t sr_id;
};
uint32_t srsran_mac_zig_get_pbr_ceil(uint64_t bitrate_bps);
int srsran_mac_zig_make_default_srb_mac_lc_config(uint32_t lcid, struct srsran_mac_zig_mac_lc_defaults* out);
int srsran_mac_zig_make_default_drb_mac_lc_config(struct srsran_mac_zig_mac_lc_defaults* out);
int srsran_mac_zig_make_gbr_drb_mac_lc_config(uint64_t gbr_ul_bps, struct srsran_mac_zig_mac_lc_defaults* out);
int srsran_mac_zig_make_non_gbr_drb_mac_lc_config(struct srsran_mac_zig_mac_lc_defaults* out);

/* MAC RAR PDU encoder (TS38.321 6.2.2/6.2.3). */
struct srsran_mac_zig_rar_ul_grant {
    uint32_t rapid;
    uint32_t temp_crnti;
    uint32_t ta;
    uint32_t freq_resource_assignment;
    uint32_t time_resource_assignment;
    uint32_t mcs;
    int32_t  tpc;
    uint32_t csi_req;
    uint32_t freq_hop_flag;
};
int srsran_mac_zig_encode_rar_pdu(const struct srsran_mac_zig_rar_ul_grant* grants,
                                   uint32_t nof_grants,
                                   uint8_t* out,
                                   uint32_t out_len);

/* MAC UL-SCH subPDU header parser. */
struct srsran_mac_zig_mac_ul_subpdu_parse {
    uint32_t lcid;
    uint32_t header_length;
    uint32_t payload_offset;
    uint32_t payload_length;
    uint32_t total_length;
    uint32_t f_bit;
};
int srsran_mac_zig_parse_ul_sch_subpdu(uint8_t head0,
                                        uint8_t head1,
                                        uint8_t head2,
                                        uint32_t subpdu_len,
                                        struct srsran_mac_zig_mac_ul_subpdu_parse* out);

/* MAC DL-SCH PDU encoder helpers. */
struct srsran_mac_zig_mac_dl_sdu_encoder_plan {
    uint32_t valid;
    uint32_t subheader_len;
    uint32_t max_sdu_size;
    uint32_t payload_offset;
};
uint32_t srsran_mac_zig_dl_sch_sdu_subheader_size(uint32_t payload);
uint32_t srsran_mac_zig_dl_sch_get_sdu_encoder(uint32_t capacity,
                                               uint32_t byte_offset,
                                               uint32_t lcid,
                                               uint32_t estimate,
                                               uint32_t* out_max_sdu_size);
uint32_t srsran_mac_zig_dl_sch_encode_subheader(uint8_t* pdu,
                                                uint32_t capacity,
                                                uint32_t* offset,
                                                uint32_t f_bit,
                                                uint32_t lcid,
                                                uint32_t header_len,
                                                uint32_t payload_len);
uint32_t srsran_mac_zig_dl_sch_encode_sdu(uint8_t* pdu,
                                          uint32_t capacity,
                                          uint32_t* offset,
                                          uint32_t lcid,
                                          uint32_t* subheader_len,
                                          uint32_t max_sdu_size,
                                          uint32_t sdu_bytes_written);
uint32_t srsran_mac_zig_dl_sch_add_sdu(uint8_t* pdu,
                                       uint32_t capacity,
                                       uint32_t* offset,
                                       uint32_t lcid,
                                       const uint8_t* sdu,
                                       uint32_t sdu_len);
uint32_t srsran_mac_zig_dl_sch_add_ue_con_res_id(uint8_t* pdu,
                                                 uint32_t capacity,
                                                 uint32_t* offset,
                                                 const uint8_t* payload,
                                                 uint32_t payload_len);
uint32_t srsran_mac_zig_dl_sch_add_tag_cmd(uint8_t* pdu,
                                           uint32_t capacity,
                                           uint32_t* offset,
                                           uint32_t tag_id,
                                           uint32_t ta_cmd);
uint32_t srsran_mac_zig_dl_sch_add_padding(uint8_t* pdu,
                                           uint32_t capacity,
                                           uint32_t* offset,
                                           uint32_t len);

/* P2 scheduler/MAC configuration pure-logic helpers. */
typedef struct {
    uint32_t periodic_timer;
    uint32_t retx_timer;
    uint32_t has_lc_sr_delay_timer;
    uint32_t lc_sr_delay_timer;
    uint32_t has_sr_prohibit_timer;
    uint32_t sr_prohibit_timer;
    uint32_t max_tx;
    uint32_t phr_prohibit_timer;
} srsran_mac_zig_mac_cell_group_params;

typedef struct {
    uint32_t has_sr_prohibit_timer;
    uint32_t sr_prohibit_timer;
    uint32_t max_tx;
    uint32_t periodic_timer;
    uint32_t retx_timer;
    uint32_t has_lc_sr_delay_timer;
    uint32_t lc_sr_delay_timer;
    uint32_t tag_id;
    uint32_t ta_timer;
    uint32_t phr_periodic_timer;
    uint32_t phr_prohibit_timer;
    uint32_t phr_power_factor_change;
    uint32_t phr_multiple;
    uint32_t phr_dummy;
    uint32_t phr_type_to_other_cell;
    uint32_t phr_mode;
    uint32_t skip_uplink_tx_dynamic;
    uint32_t nof_sr_config;
    uint32_t nof_tag_config;
} srsran_mac_zig_mac_cell_group_defaults;

uint32_t srsran_mac_zig_make_initial_mac_cell_group_config(
    const srsran_mac_zig_mac_cell_group_params* params,
    srsran_mac_zig_mac_cell_group_defaults* out);
uint32_t srsran_mac_zig_type0_css_n0_slot(double o, double m, uint8_t scs_common, uint32_t ssb_index);

typedef struct {
    uint32_t mcs_table;
    uint32_t nof_oh_prb;
    uint32_t tb_scaling_field;
    uint32_t nof_layers;
    uint32_t max_nof_cws_scheduled_by_dci;
} srsran_mac_zig_pdsch_config_defaults_result;

uint32_t srsran_mac_zig_pdsch_config_defaults(uint32_t is_f1_1,
                                              uint32_t has_serving,
                                              uint32_t x_overhead,
                                              uint32_t is_max_cw_two,
                                              uint32_t nof_layers,
                                              srsran_mac_zig_pdsch_config_defaults_result* out);
uint32_t srsran_mac_zig_tpc_adjust_prohibit_time_slots(uint32_t prohibit_time_ms, uint32_t scs);
int32_t  srsran_mac_zig_pusch_latest_f_cl(uint32_t has_value, int32_t value);
uint32_t srsran_mac_zig_pusch_handle_phr_needed(uint32_t has_pwr_ctrl);
uint8_t  srsran_mac_zig_default_tpc_command(void);
uint32_t srsran_mac_zig_pusch_td_resource_indices(uint32_t        is_tdd,
                                                   uint32_t        min_k1,
                                                   uint32_t        is_dl_heavy,
                                                   uint32_t        nof_td,
                                                   const uint32_t* td_k2,
                                                   const uint8_t*  partial_ul,
                                                   uint32_t*       out,
                                                   uint32_t        out_cap);

uint32_t srsran_mac_zig_paging_slot_in_ss0_match(uint32_t pdcch_slot_uint,
                                                   uint32_t nof_slots_per_subframe,
                                                   uint32_t is_odd_hrf,
                                                   uint32_t i_s,
                                                   uint32_t type0_slot_uint);
uint32_t srsran_mac_zig_paging_slot_in_ss_gt0_match(uint32_t pdcch_slot_uint,
                                                      uint32_t periodicity_in_slots,
                                                      uint32_t type2_slot_uint);
uint32_t srsran_mac_zig_dci_1_0_harq_timing_indicator(uint32_t k1);
uint32_t srsran_mac_zig_dci_1_1_harq_timing_indicator(uint32_t k1, const uint8_t* values, uint32_t count);
uint32_t srsran_mac_zig_pdsch_scrambling_id(uint32_t pci,
                                             uint32_t has_dedicated_id,
                                             uint32_t dedicated_id,
                                             uint32_t is_f1_0,
                                             uint32_t is_common_ss);
uint8_t  srsran_mac_zig_rlm_n_rlm(uint8_t l_max);
uint32_t srsran_mac_zig_rlm_select_csi_indices(uint32_t        nof_csi,
                                                const uint8_t*  is_candidate,
                                                uint32_t        start_rlm_idx,
                                                uint32_t        max_n_rlm,
                                                uint32_t*       out,
                                                uint32_t        out_cap);

uint32_t srsran_mac_zig_nof_slots_per_frame(uint32_t scs);
uint32_t srsran_mac_zig_csi_max_rs_period(uint32_t scs);
uint32_t srsran_mac_zig_csi_rs_period_valid(uint32_t period_slots, uint32_t tdd_period_slots, uint32_t ref_scs);
uint32_t srsran_mac_zig_csi_find_valid_period(uint32_t tdd_period_slots, uint32_t ref_scs);
uint32_t srsran_mac_zig_csi_freq_occupation_rbs(uint32_t nof_crbs, uint32_t bwp_nof_rbs);
uint32_t srsran_mac_zig_occ_cs_to_cs(uint32_t occ_cs_idx, uint32_t nof_css);
uint32_t srsran_mac_zig_occ_cs_to_occ(uint32_t occ_cs_idx, uint32_t nof_css);
uint32_t srsran_mac_zig_monitored_pdcch_candidates(uint32_t nof_candidates_sum,
                                                    uint32_t is_common_ss,
                                                    uint32_t is_non_fallback_f01_11);
uint32_t srsran_mac_zig_max_nof_pdcch_candidates(uint32_t coreset_freq_resources,
                                                  uint32_t coreset_duration,
                                                  uint32_t nof_cces_per_candidate);

uint32_t srsran_mac_zig_csi_sr_collision(uint32_t sr_offset, uint32_t csi_offset, uint32_t sr_period, uint32_t csi_period);
uint32_t srsran_mac_zig_pusch_td_list_sorted(const uint32_t* k2, const uint32_t* symbols_len, uint32_t count);
uint32_t srsran_mac_zig_le_u32(uint32_t value, uint32_t limit);
uint32_t srsran_mac_zig_cells_present(uint32_t has_value, uint32_t size);
uint32_t srsran_mac_zig_max_csi_dl_ports(const uint32_t* ports, uint32_t count);
uint32_t srsran_mac_zig_cell_index_valid(uint32_t cell_index, uint32_t max_cells);
uint32_t srsran_mac_zig_tbs_calculate_from_mcs(uint32_t mod_order,
                                                float    target_code_rate,
                                                uint32_t nof_symbols,
                                                uint32_t dmrs_prbs,
                                                uint32_t nof_oh_prb,
                                                uint32_t nof_layers,
                                                uint32_t tb_scaling,
                                                uint32_t nof_prbs);

uint32_t srsran_mac_zig_optional_all_present(uint32_t a, uint32_t b);
/* P3 MAC DL/UL assembly, parsing and state-machine helpers. */
uint32_t srsran_mac_zig_ssb_pdcch_config_sib1(uint32_t coreset0, uint32_t searchspace0);
uint32_t srsran_mac_zig_paging_tbs_fits(uint32_t tbs, uint32_t payload_len);
uint32_t srsran_mac_zig_paging_padding_bytes(uint32_t tbs, uint32_t payload_len);
uint32_t srsran_mac_zig_sib_tbs_fits(uint32_t len, uint32_t tbs);
uint32_t srsran_mac_zig_sib_segment_advance(uint32_t is_repetition, uint32_t nof_txs);
uint32_t srsran_mac_zig_sib_version_match(uint32_t expected, uint32_t current);
uint32_t srsran_mac_zig_dl_symbols_present(uint32_t nof_dl_symbols);
uint32_t srsran_mac_zig_is_msg3_lcid(uint32_t lcid);
uint32_t srsran_mac_zig_is_bsr_lcid(uint32_t lcid);
uint32_t srsran_mac_zig_bsr_is_positive(uint8_t buffer_size);
uint32_t srsran_mac_zig_pdu_empty(uint32_t len);
uint32_t srsran_mac_zig_list_empty(uint32_t count);
uint32_t srsran_mac_zig_conres_len_valid(uint32_t len, uint32_t min_len);
uint32_t srsran_mac_zig_slot_duration_ns(uint32_t scs_mu);

typedef struct {
    uint32_t count;
    int64_t  min_ns;
    int64_t  max_ns;
    int64_t  sum_ns;
    uint32_t update_max_slot;
} srsran_mac_zig_latency_update;

uint32_t srsran_mac_zig_latency_save_sample(uint32_t count,
                                             int64_t  min_ns,
                                             int64_t  max_ns,
                                             int64_t  sum_ns,
                                             int64_t  tdiff_ns,
                                             srsran_mac_zig_latency_update* out);

typedef struct {
    uint32_t has_data;
    int64_t  average_ns;
    int64_t  min_ns;
    int64_t  max_ns;
} srsran_mac_zig_latency_report_result;

uint32_t srsran_mac_zig_latency_report(uint32_t count,
                                       int64_t  min_ns,
                                       int64_t  max_ns,
                                       int64_t  sum_ns,
                                       srsran_mac_zig_latency_report_result* out);

/* M11 P4 scheduler helpers. */
uint32_t srsran_mac_zig_p4_harq_mod(uint32_t idx, uint32_t size);
uint32_t srsran_mac_zig_p4_grid_bit_index(uint32_t crb, uint32_t sym, uint32_t nof_rbs);
uint32_t srsran_mac_zig_p4_cell_crc_msg3(uint32_t ue_index, uint32_t invalid_index);
uint32_t srsran_mac_zig_p4_csi_period_matches(uint32_t diff, uint32_t period);
uint32_t srsran_mac_zig_p4_paging_sfn_check(uint32_t sfn, uint32_t frame_offset, uint32_t drx_cycle, uint32_t t_div_n, uint32_t ue_id_mod_n);
uint32_t srsran_mac_zig_p4_paging_retry_exhausted(uint32_t retry_count, uint32_t max_retries);
uint32_t srsran_mac_zig_p4_prach_guardband_start(uint32_t prb_start, uint32_t guardband);
uint32_t srsran_mac_zig_p4_prach_guardband_stop(uint32_t prb_start, uint32_t nof_prbs, uint32_t guardband, uint32_t crbs_len);
uint32_t srsran_mac_zig_p4_msg3_delay(uint32_t k2, uint32_t scs_mu);
uint32_t srsran_mac_zig_p4_si_window_expired(uint32_t now, uint32_t stop);
uint32_t srsran_mac_zig_p4_si_paging_offset_aligned(uint32_t offset_mod, uint32_t t_div_n);
uint32_t srsran_mac_zig_p4_sib1_rtx_period_ms(uint32_t ssb_period_ms, uint32_t retx_period_ms);
uint32_t srsran_mac_zig_p4_ssb_freq_cutoff_blocks(uint32_t arfcn_f_ref, uint32_t cutoff, uint32_t slot_idx);
uint32_t srsran_mac_zig_p4_event_log_mode(int debug_enabled, int info_enabled);
uint32_t srsran_mac_zig_p4_metrics_pre_reserved(uint32_t a, uint32_t b);
uint32_t srsran_mac_zig_p4_result_log_skip_broadcast(int log_broadcast, int is_si_rnti);
uint32_t srsran_mac_zig_p4_pdcch_nzp_csi_power_offset(int has_list, int has_value);
uint32_t srsran_mac_zig_p4_pdcch_dci_iter_exhausted(uint32_t idx, uint32_t size);
uint32_t srsran_mac_zig_p4_pucch_common_sr_present(int is_common, uint32_t srss_size);
uint32_t srsran_mac_zig_p4_pucch_alloc_type_class(uint32_t alloc_type);
uint32_t srsran_mac_zig_p4_pucch_resources_collide(int overlaps, int same_format, int same_grants, int same_multiplexing);
uint32_t srsran_mac_zig_p4_pucch_rnti_conflict(uint32_t res_rnti, uint32_t rnti, uint32_t invalid_rnti);
uint32_t srsran_mac_zig_p4_clamp_u32(uint32_t value, uint32_t max_value);
float srsran_mac_zig_p4_ema_update(float avg, float count, float coeff);
int32_t srsran_mac_zig_p4_positive_i32(int32_t value);
uint32_t srsran_mac_zig_p4_sr_grant_if_no_data(int32_t pending_bytes, uint32_t srb_grant_bytes);
uint32_t srsran_mac_zig_p4_srs_ue_has_srs_config(int has_ul_ded, int has_srs_cfg);
uint32_t srsran_mac_zig_p4_uci_harq_bits_class(uint32_t bits);
uint32_t srsran_mac_zig_p4_uci_wheel_size(uint32_t sr_max, uint32_t csi_max);
uint32_t srsran_mac_zig_p4_logical_channel_sdu_size(uint32_t sdu_size, uint32_t threshold);
uint32_t srsran_mac_zig_p4_elapsed_gt(int32_t current_sl, int32_t start_time, int32_t period);
uint32_t srsran_mac_zig_p4_ue_pending_bytes_or_sr(int32_t pending_bytes, int has_pending_sr, uint32_t srb_grant_bytes);
uint32_t srsran_mac_zig_p4_crc_tbs_valid(int32_t tbs);
uint32_t srsran_mac_zig_p4_csi_ri_exceeds(uint32_t ri, uint32_t nof_dl_ports);
uint32_t srsran_mac_zig_p4_drx_inactivity_enabled(uint32_t inactivity_dur);
float srsran_mac_zig_p4_clamp_f32(float value, float min_value, float max_value);
uint32_t srsran_mac_zig_p4_slot_after(uint32_t a, uint32_t b);
uint32_t srsran_mac_zig_p4_dl_adjust_nof_prbs(uint32_t nof_prbs, uint32_t nof_symbols);
uint32_t srsran_mac_zig_p4_min_u32(uint32_t a, uint32_t b);
uint32_t srsran_mac_zig_p4_max_u32(uint32_t a, uint32_t b);
uint32_t srsran_mac_zig_p4_sat_sub_u32(uint32_t a, uint32_t b);
uint32_t srsran_mac_zig_p4_bearer_key_make(uint32_t ue_index, uint32_t lcid, uint32_t max_ues);
uint32_t srsran_mac_zig_p4_bearer_key_ue_index(uint32_t key, uint32_t max_ues);
uint32_t srsran_mac_zig_p4_bearer_key_lcid(uint32_t key, uint32_t max_ues);
uint32_t srsran_mac_zig_p4_fallback_dl_alloc_type(int has_srb0, int has_srb1, int has_conres);
uint32_t srsran_mac_zig_p4_duplicate_slot(uint32_t last_slot, uint32_t slot);
uint32_t srsran_mac_zig_p4_scheduler_factory_enabled(void);
uint32_t srsran_mac_zig_p4_index_invalid(uint32_t index, uint32_t invalid_index);

double srsran_mac_zig_p4_rr_priority(uint32_t alloc_count, uint32_t last_alloc_count);
uint32_t srsran_mac_zig_p4_policy_select(int is_rr, int is_qos);

/* M14 P32 MAC ctrl and scheduler-adapter helpers. */
uint32_t srsran_mac_zig_hol_delay_slots(int64_t hol_delay_us, uint32_t slots_per_subframe);
uint32_t srsran_mac_zig_bsr_short_zero(uint32_t nof_bytes);
uint32_t srsran_mac_zig_ue_create_conflict(int ue_exists);
uint32_t srsran_mac_zig_ue_create_crnti_valid(uint32_t assigned, uint32_t invalid_rnti);
uint32_t srsran_mac_zig_ue_create_response_crnti(int result, uint32_t assigned, uint32_t invalid_rnti);
uint32_t srsran_mac_zig_ue_reconfig_bearers_present(uint32_t bearer_count);

#ifdef __cplusplus
}
#endif
