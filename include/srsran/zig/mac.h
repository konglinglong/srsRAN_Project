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

#ifdef __cplusplus
}
#endif
