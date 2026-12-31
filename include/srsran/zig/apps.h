/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#pragma once

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* M11 application assembly helpers backed by Zig. */

typedef struct {
    uint32_t start;
    uint32_t end;
} srsran_apps_zig_cpu_range;

typedef struct {
    uint32_t    code;
    uint32_t    cpu;
    uint32_t    range_start;
    uint32_t    range_end;
    const char* token;
    uint32_t    token_len;
    const char* outer_token;
    uint32_t    outer_token_len;
} srsran_apps_zig_cpu_parse_result;

/* Parses a comma-separated CPU affinity list into [start, end) ranges. Returns 1 on success, 0 on error. */
int32_t srsran_apps_zig_parse_cpu_affinity(const char*                          value,
                                           uint32_t                             value_len,
                                           const uint8_t*                       available_bits,
                                           uint32_t                             available_bits_len,
                                           uint32_t                             nof_cpus,
                                           srsran_apps_zig_cpu_range*           out_ranges,
                                           uint32_t                             max_ranges,
                                           uint32_t*                            out_nof_ranges,
                                           srsran_apps_zig_cpu_parse_result*    result);

/* RU OFH application configuration validation. */
typedef struct {
    uint32_t        syms_per_slot;
    uint32_t        slots_per_subframe;
    int64_t         t1a_min_cp_dl_us;
    int64_t         t1a_max_cp_dl_us;
    int64_t         t1a_min_cp_ul_us;
    int64_t         t1a_max_cp_ul_us;
    int64_t         t1a_min_up_us;
    int64_t         t1a_max_up_us;
    uint32_t        nof_antennas_dl;
    uint32_t        nof_antennas_ul;
    uint32_t        nof_prach_ports;
    const uint32_t* dl_ports;
    uint32_t        nof_dl_ports;
    const uint32_t* ul_ports;
    uint32_t        nof_ul_ports;
    const uint32_t* prach_ports;
    uint32_t        nof_prach_port_ids;
    uint32_t        scaling_kind;
    uint32_t        has_backoff;
    float           ru_reference_level_dbfs;
    float           subcarrier_rms_backoff_db;
    float           iq_scaling;
} srsran_apps_zig_ru_ofh_cell_params;

int32_t srsran_apps_zig_validate_ru_ofh_top(uint32_t config_cells,
                                            uint32_t cell_configs,
                                            uint32_t cell_affinities,
                                            uint32_t txrx_affinities);

int32_t srsran_apps_zig_validate_ru_ofh_cell(const srsran_apps_zig_ru_ofh_cell_params* params,
                                             double*                                  out_symbol_duration_us);

int32_t srsran_apps_zig_validate_ru_ofh_hal(uint32_t has_hal,
                                            uint32_t eal_args_len,
                                            uint32_t dpdk_compiled);

int32_t srsran_apps_zig_ru_ofh_rx_symbols(int64_t  ta4_min_us,
                                          int64_t  ta4_max_us,
                                          double   symbol_duration_ns,
                                          uint32_t* out_sym_start,
                                          uint32_t* out_sym_end);

int32_t srsran_apps_zig_ru_ofh_tx_symbols(int64_t  t1a_max_cp_dl_us,
                                          int64_t  t1a_min_cp_dl_us,
                                          int64_t  t1a_max_cp_ul_us,
                                          int64_t  t1a_min_cp_ul_us,
                                          int64_t  t1a_max_up_us,
                                          int64_t  t1a_min_up_us,
                                          double   symbol_duration_ns,
                                          uint32_t* out_syms);

int32_t srsran_apps_zig_parse_mac_address(const char* mac_str,
                                          uint32_t    mac_len,
                                          uint8_t*    out_mac);

/* Derives the slices served by CU-CP from the DU cells slices. Returns 1 on success, 0 on error. */
int32_t srsran_apps_zig_autoderive_slices(const uint32_t* du_sst,
                                          const uint32_t* du_sd,
                                          uint32_t        nof_du,
                                          const uint32_t* cu_sst,
                                          const uint32_t* cu_sd,
                                          uint32_t        nof_cu,
                                          uint32_t*       out_sst,
                                          uint32_t*       out_sd,
                                          uint32_t        out_cap,
                                          uint32_t*       out_count);

/* Application metrics helpers. */
int32_t  srsran_apps_zig_measurements_to_metrics(uint64_t period_us,
                                                 uint64_t duration_ns,
                                                 uint64_t user_us,
                                                 uint64_t system_us,
                                                 int64_t  max_rss_kb,
                                                 float*   out_cpu_usage_percentage,
                                                 float*   out_cpu_utilization_nof_cpus,
                                                 uint32_t* out_memory_bytes);

uint64_t srsran_apps_zig_calculate_energy_diff(uint64_t current_uj, uint64_t previous_uj);

double srsran_apps_zig_power_usage_watts(uint64_t consumed_energy_uj, uint64_t time_diff_us);

/* Application process lifecycle helpers. */
int32_t srsran_apps_zig_app_lifecycle_reset(void);
int32_t srsran_apps_zig_request_app_stop(void);
int32_t srsran_apps_zig_is_app_running(void);
int32_t srsran_apps_zig_wait_for_app_stop(uint32_t poll_ms);

/* Splits a delimiter-separated command line into non-empty tokens. Returns 1 on success, 0 on error. */
int32_t srsran_apps_zig_split_command_list(const char* input,
                                           uint32_t    input_len,
                                           uint8_t     delimiter,
                                           uint32_t*   out_offsets,
                                           uint32_t*   out_lengths,
                                           uint32_t    max_tokens,
                                           uint32_t*   out_count);

/* SDR Radio Unit application configuration validation. */
typedef struct {
    uint32_t common_scs;
    uint32_t prach_format;
    uint32_t channel_bw_mhz;
    uint32_t is_fdd;
    int64_t  cp_length_tc;
} srsran_apps_zig_ru_sdr_cell_params;

typedef struct {
    uint32_t                              nof_cell_affinities;
    uint32_t                              nof_cells;
    const srsran_apps_zig_ru_sdr_cell_params* cells;
    double                                srate_mhz;
    const char*                           transmission_mode;
    uint32_t                              transmission_mode_len;
    const char*                           device_driver;
    uint32_t                              device_driver_len;
    float                                 lphy_dl_throttling;
    float                                 power_ramping_time_us;
    float                                 gain_backoff_db;
    float                                 power_ceiling_dbfs;
} srsran_apps_zig_ru_sdr_validate_params;

typedef struct {
    uint32_t code;
    uint32_t cell_index;
    uint32_t channel_bw_mhz;
    uint32_t amplitude_flags;
    float    slot_duration_us;
    uint32_t nof_valid_rates;
    double   valid_rates[10];
} srsran_apps_zig_ru_sdr_validate_result;

int32_t srsran_apps_zig_validate_ru_sdr_config(const srsran_apps_zig_ru_sdr_validate_params* params,
                                               srsran_apps_zig_ru_sdr_validate_result*      result);

/* DU low application configuration validation. */
typedef struct {
    uint32_t    max_pucch_concurrency;
    uint32_t    max_pusch_and_srs_concurrency;
    uint32_t    max_pdsch_concurrency;
    uint32_t    max_concurrency;
    const char* pdsch_processor_type;
    uint32_t    pdsch_processor_type_len;
    const char* pusch_sinr_calc_method;
    uint32_t    pusch_sinr_calc_method_len;
    uint32_t    pusch_decoder_max_iterations;
    uint32_t    phy_rx_symbols_filename_len;
    uint32_t    has_phy_rx_symbols_port;
    uint32_t    phy_rx_symbols_port;
    uint32_t    nof_antennas_ul_first_cell;
} srsran_apps_zig_du_low_validate_params;

typedef struct {
    uint32_t code;
    uint32_t flags;
} srsran_apps_zig_du_low_validate_result;

int32_t srsran_apps_zig_validate_du_low_config(const srsran_apps_zig_du_low_validate_params* params,
                                               srsran_apps_zig_du_low_validate_result*      result);

/* CU-UP application configuration validation. */
typedef struct {
    uint32_t    five_qi;
    const char* mode;
    uint32_t    mode_len;
} srsran_apps_zig_cu_up_qos_params;

typedef struct {
    const srsran_apps_zig_cu_up_qos_params* qos;
    uint32_t                                nof_qos;
    uint32_t                                cu_up_trace_enabled;
    uint32_t                                tracing_enabled;
    int64_t                                 attach_detach_period_ms;
    int64_t                                 reestablish_period_ms;
} srsran_apps_zig_cu_up_validate_params;

typedef struct {
    uint32_t code;
    uint32_t qos_index;
} srsran_apps_zig_cu_up_validate_result;

int32_t srsran_apps_zig_validate_cu_up_config(const srsran_apps_zig_cu_up_validate_params* params,
                                              srsran_apps_zig_cu_up_validate_result*      result);

/* Split 6 O-DU low configuration validation. */
int32_t srsran_apps_zig_validate_split6_o_du_low_config(uint32_t is_ru_sdr, uint32_t is_zmq_driver);

/* CU-CP AMF configuration validation. */
typedef struct {
    const char* ip_addr;
    uint32_t    ip_addr_len;
    uint32_t    tas_offset;
    uint32_t    nof_tas;
} srsran_apps_zig_cu_cp_amf_item_params;

typedef struct {
    uint32_t tac;
    uint32_t plmns_offset;
    uint32_t nof_plmns;
} srsran_apps_zig_cu_cp_amf_ta_params;

typedef struct {
    const char* plmn_id;
    uint32_t    plmn_id_len;
    uint32_t    nof_slices;
} srsran_apps_zig_cu_cp_amf_plmn_params;

typedef struct {
    const srsran_apps_zig_cu_cp_amf_item_params* amfs;
    uint32_t                                    nof_amfs;
    const srsran_apps_zig_cu_cp_amf_ta_params*   tas;
    uint32_t                                    nof_tas;
    const srsran_apps_zig_cu_cp_amf_plmn_params* plmns;
    uint32_t                                    nof_plmns;
} srsran_apps_zig_cu_cp_amf_validate_params;

typedef struct {
    uint32_t code;
    uint32_t amf_index;
    uint32_t ta_index;
    uint32_t plmn_index;
} srsran_apps_zig_cu_cp_amf_validate_result;

int32_t srsran_apps_zig_validate_cu_cp_amf_config(const srsran_apps_zig_cu_cp_amf_validate_params* params,
                                                  srsran_apps_zig_cu_cp_amf_validate_result*      result);

/* CU-CP mobility configuration validation. */
typedef struct {
    uint32_t    report_cfg_id;
    const char* report_type;
    uint32_t    report_type_len;
    uint32_t    has_event_triggered;
    const char* event_triggered;
    uint32_t    event_triggered_len;
    uint32_t    has_meas_trigger_quantity;
    uint32_t    has_threshold_db;
    uint32_t    has_threshold_2_db;
    uint32_t    has_offset_db;
    uint32_t    has_hysteresis;
    uint32_t    has_time_to_trigger;
} srsran_apps_zig_cu_cp_report_params;

typedef struct {
    uint64_t nr_cell_id;
    uint32_t has_ssb_period;
    uint32_t ssb_period;
    uint32_t has_ssb_offset;
    uint32_t ssb_offset;
    uint32_t has_periodic_report_cfg_id;
    uint32_t periodic_report_cfg_id;
    uint32_t is_external;
    uint32_t optional_present_mask;
    uint32_t neighbors_offset;
    uint32_t nof_neighbors;
} srsran_apps_zig_cu_cp_cell_params;

typedef struct {
    uint64_t nr_cell_id;
    uint32_t report_ids_offset;
    uint32_t nof_report_ids;
} srsran_apps_zig_cu_cp_neighbor_params;

typedef struct {
    const srsran_apps_zig_cu_cp_report_params*   reports;
    uint32_t                                     nof_reports;
    const srsran_apps_zig_cu_cp_cell_params*     cells;
    uint32_t                                     nof_cells;
    const srsran_apps_zig_cu_cp_neighbor_params* neighbors;
    uint32_t                                     nof_neighbors;
    const uint32_t*                              neighbor_report_ids;
    uint32_t                                     nof_neighbor_report_ids;
} srsran_apps_zig_cu_cp_mobility_validate_params;

typedef struct {
    uint32_t code;
    uint32_t report_index;
    uint32_t cell_index;
    uint32_t neighbor_index;
    uint32_t report_cfg_id;
} srsran_apps_zig_cu_cp_mobility_validate_result;

int32_t srsran_apps_zig_validate_cu_cp_mobility_config(
    const srsran_apps_zig_cu_cp_mobility_validate_params* params,
    srsran_apps_zig_cu_cp_mobility_validate_result*      result);

/* CU-CP QoS (PDCP / RLC) configuration validation. */
typedef struct {
    uint32_t tx_sn_field_length;
    uint32_t tx_status_report_required;
    uint32_t rx_sn_field_length;
    int32_t  rx_t_reordering;
    uint32_t rx_out_of_order_delivery;
} srsran_apps_zig_cu_cp_pdcp_params;

typedef struct {
    uint32_t tx_sn_field_length;
    uint32_t tx_queue_size;
    uint32_t rx_sn_field_length;
    int32_t  rx_t_reassembly;
} srsran_apps_zig_cu_cp_rlc_um_params;

typedef struct {
    uint32_t tx_sn_field_length;
    int32_t  tx_t_poll_retx;
    uint32_t tx_max_retx_thresh;
    int32_t  tx_poll_pdu;
    int32_t  tx_poll_byte;
    uint32_t tx_queue_size;
    uint32_t rx_sn_field_length;
    int32_t  rx_t_reassembly;
    int32_t  rx_t_status_prohibit;
    uint32_t rx_max_sn_per_status;
} srsran_apps_zig_cu_cp_rlc_am_params;

typedef struct {
    uint32_t                                   five_qi;
    srsran_apps_zig_cu_cp_pdcp_params           pdcp;
    const char*                                rlc_mode;
    uint32_t                                   rlc_mode_len;
    srsran_apps_zig_cu_cp_rlc_um_params         rlc_um;
    srsran_apps_zig_cu_cp_rlc_am_params         rlc_am;
} srsran_apps_zig_cu_cp_qos_params;

typedef struct {
    const srsran_apps_zig_cu_cp_qos_params* qos;
    uint32_t                               nof_qos;
} srsran_apps_zig_cu_cp_qos_validate_params;

typedef struct {
    uint32_t code;
    uint32_t qos_index;
    uint32_t infinity_warning;
} srsran_apps_zig_cu_cp_qos_validate_result;

int32_t srsran_apps_zig_validate_cu_cp_qos_config(const srsran_apps_zig_cu_cp_qos_validate_params* params,
                                                  srsran_apps_zig_cu_cp_qos_validate_result*      result);

/* DU-high cell configuration validation. */
typedef struct {
    uint32_t nof_antennas_dl;
    uint32_t nof_antennas_ul;
} srsran_apps_zig_du_high_pcap_cell_params;

int32_t srsran_apps_zig_validate_du_high_pcap_configs(uint32_t                       mac_enabled,
                                                      const char*                    mac_type,
                                                      uint32_t                       mac_type_len,
                                                      const srsran_apps_zig_du_high_pcap_cell_params* cells,
                                                      uint32_t                       nof_cells);

typedef struct {
    uint32_t        min_ue_mcs;
    uint32_t        max_ue_mcs;
    uint32_t        is_qam256;
    const uint32_t* rv_sequence;
    uint32_t        rv_sequence_len;
    uint32_t        start_rb;
    uint32_t        end_rb;
    uint32_t        min_rb_size;
    uint32_t        max_rb_size;
    uint32_t        cell_bw_crbs;
    uint32_t        nof_antennas_dl;
    uint32_t        has_max_rank;
    uint32_t        max_rank;
    uint32_t        nof_harqs;
    uint32_t        is_ntn_band;
    uint32_t        harq_mode_b;
} srsran_apps_zig_du_high_pdsch_validate_params;

typedef struct {
    uint32_t code;
} srsran_apps_zig_du_high_pdsch_validate_result;

int32_t srsran_apps_zig_validate_du_high_pdsch_config(const srsran_apps_zig_du_high_pdsch_validate_params* params,
                                                      srsran_apps_zig_du_high_pdsch_validate_result*      result);

typedef struct {
    uint32_t        min_ue_mcs;
    uint32_t        max_ue_mcs;
    uint32_t        is_qam256;
    uint32_t        enable_transform_precoding;
    const uint32_t* rv_sequence;
    uint32_t        rv_sequence_len;
    uint32_t        min_rb_size;
    uint32_t        max_rb_size;
    uint32_t        start_rb;
    uint32_t        end_rb;
    uint32_t        cell_crbs;
    uint32_t        min_k1;
    uint32_t        min_k2;
    uint32_t        nof_harqs;
    uint32_t        is_ntn_band;
    uint32_t        harq_mode_b;
} srsran_apps_zig_du_high_pusch_validate_params;

typedef struct {
    uint32_t code;
    uint32_t has_lower_bound;
    uint32_t lower_bound;
    uint32_t has_upper_bound;
    uint32_t upper_bound;
} srsran_apps_zig_du_high_pusch_validate_result;

int32_t srsran_apps_zig_validate_du_high_pusch_config(const srsran_apps_zig_du_high_pusch_validate_params* params,
                                                      srsran_apps_zig_du_high_pusch_validate_result*      result);

int32_t srsran_apps_zig_validate_du_high_csi_config(uint32_t csi_rs_period_msec, uint32_t cell_bw_crbs);

typedef struct {
    uint32_t has_srs_period;
    float    srs_period_ms;
    uint32_t slots_per_subframe;
    uint32_t is_scs30khz;
    uint32_t nof_symbols;
    uint32_t max_nof_symbols_per_slot;
    uint32_t tx_comb;
    uint32_t nof_ul_ports;
    uint32_t cyclic_shift_reuse_factor;
} srsran_apps_zig_du_high_srs_validate_params;

typedef struct {
    uint32_t code;
} srsran_apps_zig_du_high_srs_validate_result;

int32_t srsran_apps_zig_validate_du_high_srs_config(const srsran_apps_zig_du_high_srs_validate_params* params,
                                                    srsran_apps_zig_du_high_srs_validate_result*      result);

typedef struct {
    uint32_t max_ul_grants_per_slot;
    uint32_t max_pucchs_per_slot;
    uint32_t min_pucch_pusch_prb_distance;
    uint32_t nof_crbs;
} srsran_apps_zig_du_high_ul_common_validate_params;

typedef struct {
    uint32_t code;
} srsran_apps_zig_du_high_ul_common_validate_result;

int32_t srsran_apps_zig_validate_du_high_ul_common_config(
    const srsran_apps_zig_du_high_ul_common_validate_params* params,
    srsran_apps_zig_du_high_ul_common_validate_result*       result);

/* DU-high SRB and QoS RLC configuration validation. */
typedef struct {
    uint32_t tx_sn_field_length;
    int32_t  tx_t_poll_retx;
    uint32_t tx_max_retx_thresh;
    int32_t  tx_poll_pdu;
    int32_t  tx_poll_byte;
    uint32_t tx_queue_size;
    uint32_t tx_queue_size_bytes;
    uint32_t rx_sn_field_length;
    int32_t  rx_t_reassembly;
    int32_t  rx_t_status_prohibit;
    uint32_t rx_max_sn_per_status;
} srsran_apps_zig_du_high_rlc_am_params;

typedef struct {
    uint32_t tx_sn_field_length;
    uint32_t tx_queue_size;
    uint32_t rx_sn_field_length;
    int32_t  rx_t_reassembly;
} srsran_apps_zig_du_high_rlc_um_params;

typedef struct {
    uint32_t                                   srb_id;
    srsran_apps_zig_du_high_rlc_am_params      rlc;
} srsran_apps_zig_du_high_srb_params;

typedef struct {
    const srsran_apps_zig_du_high_srb_params* srbs;
    uint32_t                                 nof_srbs;
} srsran_apps_zig_du_high_srb_validate_params;

typedef struct {
    uint32_t code;
    uint32_t srb_index;
    uint32_t srb_id;
} srsran_apps_zig_du_high_srb_validate_result;

int32_t srsran_apps_zig_validate_du_high_srb_config(const srsran_apps_zig_du_high_srb_validate_params* params,
                                                    srsran_apps_zig_du_high_srb_validate_result*      result);

typedef struct {
    uint32_t                                   five_qi;
    const char*                                rlc_mode;
    uint32_t                                   rlc_mode_len;
    srsran_apps_zig_du_high_rlc_um_params       rlc_um;
    srsran_apps_zig_du_high_rlc_am_params       rlc_am;
} srsran_apps_zig_du_high_qos_params;

typedef struct {
    const srsran_apps_zig_du_high_qos_params* qos;
    uint32_t                                 nof_qos;
} srsran_apps_zig_du_high_qos_validate_params;

typedef struct {
    uint32_t code;
    uint32_t qos_index;
} srsran_apps_zig_du_high_qos_validate_result;

int32_t srsran_apps_zig_validate_du_high_qos_config(const srsran_apps_zig_du_high_qos_validate_params* params,
                                                    srsran_apps_zig_du_high_qos_validate_result*      result);

/* DU-high TDD, SIB, slicing and test-mode configuration validation. */
typedef struct {
    uint32_t dl_ul_period_slots;
    uint32_t nof_dl_slots;
    uint32_t nof_dl_symbols;
    uint32_t nof_ul_slots;
    uint32_t nof_ul_symbols;
} srsran_apps_zig_du_high_tdd_pattern_params;

typedef struct {
    uint32_t                                common_scs;
    srsran_apps_zig_du_high_tdd_pattern_params pattern1;
    uint32_t                                has_pattern2;
    srsran_apps_zig_du_high_tdd_pattern_params pattern2;
    uint32_t                                has_dmrs_add_pos;
    uint32_t                                dmrs_add_pos;
} srsran_apps_zig_du_high_tdd_validate_params;

typedef struct {
    uint32_t code;
    uint32_t pattern_index;
    uint32_t period_msec;
    uint32_t max_csi_rs_symbol;
    uint32_t dmrs_add_pos;
} srsran_apps_zig_du_high_tdd_validate_result;

int32_t srsran_apps_zig_validate_du_high_tdd_config(const srsran_apps_zig_du_high_tdd_validate_params* params,
                                                    srsran_apps_zig_du_high_tdd_validate_result*      result);

typedef struct {
    uint32_t si_period_rf;
    uint32_t has_window_position;
    uint32_t window_position;
    uint32_t sib_mapping_offset;
    uint32_t nof_sib_mappings;
} srsran_apps_zig_du_high_si_msg_params;

typedef struct {
    uint32_t                                     slots_per_subframe;
    uint32_t                                     si_window_len_slots;
    uint32_t                                     has_ntn_cfg;
    const srsran_apps_zig_du_high_si_msg_params* messages;
    uint32_t                                     nof_messages;
    const uint8_t*                               sib_mappings;
    uint32_t                                     nof_sib_mappings;
} srsran_apps_zig_du_high_sib_validate_params;

typedef struct {
    uint32_t code;
    uint32_t msg_index;
    uint32_t sib_value;
    uint32_t prev_window;
    uint32_t cur_window;
} srsran_apps_zig_du_high_sib_validate_result;

int32_t srsran_apps_zig_validate_du_high_sib_config(const srsran_apps_zig_du_high_sib_validate_params* params,
                                                    srsran_apps_zig_du_high_sib_validate_result*      result);

typedef struct {
    uint32_t sst;
    uint32_t sd;
    uint32_t min_prb_policy_ratio;
    uint32_t max_prb_policy_ratio;
    uint32_t ded_prb_policy_ratio;
} srsran_apps_zig_du_high_slice_validate_params;

typedef struct {
    uint32_t code;
} srsran_apps_zig_du_high_slice_validate_result;

int32_t srsran_apps_zig_validate_du_high_slice_config(
    const srsran_apps_zig_du_high_slice_validate_params* params,
    srsran_apps_zig_du_high_slice_validate_result*       result);

typedef struct {
    uint32_t ri;
    uint32_t i_1_3;
    uint32_t i_2;
    uint32_t dci_format_0_1_and_1_1;
    uint32_t nof_antennas_dl;
} srsran_apps_zig_du_high_test_mode_validate_params;

typedef struct {
    uint32_t code;
    uint32_t warning_flags;
} srsran_apps_zig_du_high_test_mode_validate_result;

int32_t srsran_apps_zig_validate_du_high_test_mode_config(
    const srsran_apps_zig_du_high_test_mode_validate_params* params,
    srsran_apps_zig_du_high_test_mode_validate_result*       result);

/* DU-high PRACH and NTN configuration validation. */
typedef struct {
    uint32_t       nof_ssb_per_ro;
    uint32_t       nof_cb_preambles_per_ssb;
    uint32_t       cfra_enabled;
    uint32_t       total_nof_ra_preambles;
    const uint8_t* ports;
    uint32_t       nof_ports;
    uint32_t       nof_rx_antennas;
} srsran_apps_zig_du_high_prach_validate_params;

typedef struct {
    uint32_t code;
    uint32_t port_id;
} srsran_apps_zig_du_high_prach_validate_result;

int32_t srsran_apps_zig_validate_du_high_prach_config(const srsran_apps_zig_du_high_prach_validate_params* params,
                                                      srsran_apps_zig_du_high_prach_validate_result*      result);

int32_t srsran_apps_zig_validate_du_high_ntn_config(uint32_t is_ecef,
                                                    double   position_x,
                                                    double   position_y,
                                                    double   position_z,
                                                    double   velocity_vx,
                                                    double   velocity_vy,
                                                    double   velocity_vz);

/* DU-high cell aggregation validation. */
typedef struct {
    uint32_t tac_ref;
    uint32_t tac;
    uint32_t has_sector_id;
    uint32_t sector_id;
    uint32_t gnb_id_id;
    uint32_t gnb_id_bit_length;
    uint32_t ra_resp_window;
    uint32_t common_scs;
    uint32_t is_unlicensed;
} srsran_apps_zig_du_high_cell_common_params;

typedef struct {
    uint32_t code;
    uint32_t ra_resp_window_ms;
    uint32_t max_ra_resp_window_ms;
} srsran_apps_zig_du_high_cell_common_result;

int32_t srsran_apps_zig_validate_du_high_cell_common(const srsran_apps_zig_du_high_cell_common_params* params,
                                                     srsran_apps_zig_du_high_cell_common_result*      result);

typedef struct {
    uint32_t    dl_f_ref_arfcn;
    uint32_t    pci;
    uint32_t    has_sector_id;
    uint32_t    sector_id;
    const char* plmn;
    uint32_t    plmn_len;
    uint32_t    has_prach_frequency_start;
    uint32_t    prach_frequency_start;
    uint32_t    prach_root_sequence_index;
} srsran_apps_zig_du_high_cell_pair_params;

typedef struct {
    uint32_t warning_flags;
    uint32_t error_flags;
} srsran_apps_zig_du_high_cell_pair_result;

int32_t srsran_apps_zig_validate_du_high_cell_pair(const srsran_apps_zig_du_high_cell_pair_params* first,
                                                   const srsran_apps_zig_du_high_cell_pair_params* second,
                                                   srsran_apps_zig_du_high_cell_pair_result*       result);

/* DU-high base-cell scalar, ARFCN/band and PDCCH dedicated validation. */
typedef struct {
    uint32_t pci;
    uint32_t nof_antennas_dl;
    uint32_t nof_antennas_ul;
    uint32_t common_scs;
    uint32_t channel_bw_mhz;
} srsran_apps_zig_du_high_base_cell_scalar_params;

typedef struct {
    uint32_t code;
} srsran_apps_zig_du_high_base_cell_scalar_result;

int32_t srsran_apps_zig_validate_du_high_base_cell_scalars(
    const srsran_apps_zig_du_high_base_cell_scalar_params* params,
    srsran_apps_zig_du_high_base_cell_scalar_result*       result);

typedef struct {
    uint32_t is_n46;
    uint32_t channel_bw_mhz;
    uint32_t common_scs;
    uint32_t freq_range;
    uint32_t min_bw_valid;
    uint32_t min_bw_mhz;
    uint32_t has_band;
    uint32_t band_invalid;
    uint32_t dl_valid;
    uint32_t ul_valid;
} srsran_apps_zig_du_high_arfcn_band_params;

typedef struct {
    uint32_t code;
} srsran_apps_zig_du_high_arfcn_band_result;

int32_t srsran_apps_zig_validate_du_high_arfcn_band(const srsran_apps_zig_du_high_arfcn_band_params* params,
                                                    srsran_apps_zig_du_high_arfcn_band_result*      result);

typedef struct {
    uint32_t nof_crbs;
    uint32_t has_coreset1_rb_start;
    uint32_t coreset1_rb_start;
    uint32_t has_coreset1_l_crb;
    uint32_t coreset1_l_crb;
    uint32_t is_ss2_common;
    uint32_t dci_format_0_1_and_1_1;
} srsran_apps_zig_du_high_pdcch_dedicated_params;

typedef struct {
    uint32_t code;
    uint32_t range_end;
} srsran_apps_zig_du_high_pdcch_dedicated_result;

int32_t srsran_apps_zig_validate_du_high_pdcch_dedicated(
    const srsran_apps_zig_du_high_pdcch_dedicated_params* params,
    srsran_apps_zig_du_high_pdcch_dedicated_result*       result);

/* DU-high PUCCH early and PDCCH CORESET#0 validation. */
typedef struct {
    uint32_t csi_rs_enabled;
    uint32_t nof_cell_csi_resources;
    uint32_t slots_per_subframe;
    float    sr_period_msec;
    uint32_t has_ntn_cfg;
    uint32_t ntn_is_ecef;
    double   ntn_position_x;
    double   ntn_position_y;
    double   ntn_position_z;
    double   ntn_velocity_vx;
    double   ntn_velocity_vy;
    double   ntn_velocity_vz;
    uint32_t scs;
    uint32_t res_set_size;
    uint32_t nof_cell_res_set_configs;
    uint32_t nof_cell_sr_resources;
    uint32_t has_pucch_resource_common;
    uint32_t pucch_resource_common;
    uint32_t f0f1_format;
} srsran_apps_zig_du_high_pucch_early_params;

typedef struct {
    uint32_t code;
    uint32_t sr_period_slots;
} srsran_apps_zig_du_high_pucch_early_result;

int32_t srsran_apps_zig_validate_du_high_pucch_early(const srsran_apps_zig_du_high_pucch_early_params* params,
                                                     srsran_apps_zig_du_high_pucch_early_result*      result);

typedef struct {
    uint32_t has_freq_loc;
    uint32_t has_max_coreset0_duration;
    uint32_t max_coreset0_duration;
    uint32_t desc_not_reserved;
    uint32_t desc_nof_symb_coreset;
} srsran_apps_zig_du_high_pdcch_coreset0_params;

typedef struct {
    uint32_t code;
} srsran_apps_zig_du_high_pdcch_coreset0_result;

int32_t srsran_apps_zig_validate_du_high_pdcch_coreset0(
    const srsran_apps_zig_du_high_pdcch_coreset0_params* params,
    srsran_apps_zig_du_high_pdcch_coreset0_result*       result);

/* DU-high PUCCH resource computation. */
typedef struct {
    uint32_t has_srs_period;
    uint32_t max_srs_symbols_per_slot;
    uint32_t f0f1_format;
    uint32_t f2f3f4_format;
    uint32_t res_set_size;
    uint32_t nof_cell_res_set_configs;
    uint32_t nof_cell_sr_resources;
    uint32_t nof_cell_csi_resources;
    uint32_t f0_intraslot_freq_hopping;
    uint32_t f1_enable_occ;
    uint32_t f1_nof_cyclic_shifts;
    uint32_t f1_intraslot_freq_hopping;
    uint32_t f2_max_rbs;
    uint32_t f2_max_payload;
    uint32_t f2_intraslot_freq_hopping;
    uint32_t f3_max_rbs;
    uint32_t f3_max_payload;
    uint32_t f3_intraslot_freq_hopping;
    uint32_t f4_max_payload;
    uint32_t f4_intraslot_freq_hopping;
    uint32_t nof_antennas_dl;
    uint32_t nof_crbs;
    uint32_t skip_prb_usage_check;
} srsran_apps_zig_du_high_pucch_resource_params;

typedef struct {
    uint32_t code;
} srsran_apps_zig_du_high_pucch_resource_result;

int32_t srsran_apps_zig_validate_du_high_pucch_resources(
    const srsran_apps_zig_du_high_pucch_resource_params* params,
    srsran_apps_zig_du_high_pucch_resource_result*       result);

/* DU-low cell pipeline resource calculations. */
typedef struct {
    uint32_t bw_rb;
    uint32_t nof_slots_per_subframe;
    uint32_t max_processing_delay_slots;
    uint32_t is_tdd;
    uint32_t has_tdd_pattern;
    uint32_t p1_period_slots;
    uint32_t p1_nof_ul_slots;
    uint32_t p1_nof_ul_symbols;
    uint32_t p2_present;
    uint32_t p2_period_slots;
    uint32_t p2_nof_ul_slots;
    uint32_t p2_nof_ul_symbols;
    uint32_t max_puschs_per_slot;
    uint32_t max_nre_per_rb;
    uint32_t bits_per_symbol;
    uint32_t ldpc_max_message_size;
    uint32_t nof_subframes_per_frame;
    uint32_t nof_sfns;
} srsran_apps_zig_du_low_cell_pipeline_params;

typedef struct {
    uint32_t nof_slots_per_frame;
    uint32_t expire_pusch_harq_timeout_slots;
    uint32_t nof_ul_slots_in_harq_lifetime;
    uint32_t max_nof_pusch_cb_slot;
    uint32_t nof_buffers;
    uint32_t max_rx_nof_codeblocks;
    uint32_t dl_pipeline_depth;
    uint32_t ul_pipeline_depth;
    uint32_t nof_dl_rg;
    uint32_t nof_ul_rg;
    uint32_t nof_dl_processors;
    uint32_t nof_prach_buffer;
} srsran_apps_zig_du_low_cell_pipeline_result;

int32_t srsran_apps_zig_compute_du_low_cell_pipeline(
    const srsran_apps_zig_du_low_cell_pipeline_params* params,
    srsran_apps_zig_du_low_cell_pipeline_result*       result);

/* DU-low hardware acceleration concurrency override selection. */
typedef struct {
    uint32_t max_pdsch_concurrency;
    uint32_t max_pusch_and_srs_concurrency;
    uint32_t has_hal;
    uint32_t has_bbdev;
    uint32_t has_pdsch_enc;
    uint32_t pdsch_nof_hwacc;
    uint32_t has_pusch_dec;
    uint32_t pusch_nof_hwacc;
} srsran_apps_zig_du_low_concurrency_params;

typedef struct {
    uint32_t max_pdsch_concurrency;
    uint32_t max_pusch_and_srs_concurrency;
    uint32_t pdsch_overridden;
    uint32_t pusch_overridden;
} srsran_apps_zig_du_low_concurrency_result;

void srsran_apps_zig_select_du_low_concurrency(
    const srsran_apps_zig_du_low_concurrency_params* params,
    srsran_apps_zig_du_low_concurrency_result*       result);

/* CU-CP event-triggered report classification and threshold mapping. */
typedef struct {
    const char* event_type;
    uint32_t event_type_len;
    const char* meas_trigger_quantity;
    uint32_t meas_trigger_quantity_len;
    int32_t threshold_db;
    int32_t threshold_2_db;
    int32_t offset_db;
} srsran_apps_zig_cu_cp_event_trigger_params;

typedef struct {
    uint32_t event_id;
    uint32_t threshold_quant;
    int32_t threshold_value;
    uint32_t threshold_2_present;
    uint32_t threshold_2_quant;
    int32_t threshold_2_value;
    uint32_t use_allowed_cell_list_present;
} srsran_apps_zig_cu_cp_event_trigger_result;

void srsran_apps_zig_build_cu_cp_event_trigger_report(
    const srsran_apps_zig_cu_cp_event_trigger_params* params,
    srsran_apps_zig_cu_cp_event_trigger_result*       result);

/* CU-CP QoS -> PDCP/RLC item translation. */
typedef struct {
    const char* rlc_mode;
    uint32_t    rlc_mode_len;
    uint32_t    pdcp_tx_sn_field_length;
    int32_t     pdcp_tx_discard_timer;
    uint32_t    pdcp_tx_status_report_required;
    uint32_t    pdcp_rx_sn_field_length;
    int32_t     pdcp_rx_t_reordering;
    uint32_t    pdcp_rx_out_of_order_delivery;
} srsran_apps_zig_cu_cp_qos_item_params;

typedef struct {
    uint32_t code;
    uint32_t rlc_mode;
    uint32_t tx_sn_size;
    int32_t  tx_discard_timer;
    uint32_t tx_status_report_required;
    uint32_t rx_sn_size;
    int32_t  rx_t_reordering;
    uint32_t rx_out_of_order_delivery;
} srsran_apps_zig_cu_cp_qos_item_result;

void srsran_apps_zig_translate_cu_cp_qos_item(
    const srsran_apps_zig_cu_cp_qos_item_params* params,
    srsran_apps_zig_cu_cp_qos_item_result*       result);

/* DU-high RLC AM translation and NTN t-poll augmentation. */
typedef struct {
    uint32_t tx_sn_field_length;
    int32_t  t_poll_retx;
    uint32_t max_retx_thresh;
    int32_t  poll_pdu;
    int32_t  poll_byte;
    uint32_t max_window;
    uint32_t queue_size;
    uint32_t queue_size_bytes;
    uint32_t rx_sn_field_length;
    int32_t  t_reassembly;
    int32_t  t_status_prohibit;
    uint32_t max_sn_per_status;
} srsran_apps_zig_du_high_rlc_am_translate_params;

typedef struct {
    uint32_t code;
    uint32_t tx_sn_field_length;
    int32_t  t_poll_retx;
    uint32_t max_retx_thresh;
    int32_t  poll_pdu;
    int32_t  poll_byte;
    uint32_t max_window;
    uint32_t queue_size;
    uint32_t queue_size_bytes;
    uint32_t rx_sn_field_length;
    int32_t  t_reassembly;
    int32_t  t_status_prohibit;
    uint32_t has_max_sn_per_status;
    uint32_t max_sn_per_status;
} srsran_apps_zig_du_high_rlc_am_translate_result;

void srsran_apps_zig_translate_du_high_rlc_am_config(
    const srsran_apps_zig_du_high_rlc_am_translate_params* params,
    srsran_apps_zig_du_high_rlc_am_translate_result*       result);
int32_t srsran_apps_zig_ntn_rlc_t_poll_retx(uint32_t cell_specific_koffset, int32_t existing);

/* DU-high QoS item translation. */
typedef struct {
    const char* rlc_mode;
    uint32_t    rlc_mode_len;
    uint32_t    um_tx_sn_field_length;
    uint32_t    um_tx_queue_size;
    uint32_t    um_tx_queue_size_bytes;
    uint32_t    um_rx_sn_field_length;
    int32_t     um_rx_t_reassembly;
    uint32_t    am_tx_queue_size_bytes;
    uint32_t    enable_rlc_metrics;
    uint32_t    du_report_period_ms;
} srsran_apps_zig_du_high_qos_translate_params;

typedef struct {
    uint32_t code;
    uint32_t rlc_mode;
    uint32_t um_rx_sn_field_length;
    int32_t  um_rx_t_reassembly;
    uint32_t um_tx_sn_field_length;
    uint32_t um_tx_queue_size;
    uint32_t um_tx_queue_size_bytes;
    uint32_t metrics_period_ms;
    uint32_t f1u_rlc_queue_bytes_limit;
} srsran_apps_zig_du_high_qos_translate_result;

void srsran_apps_zig_translate_du_high_qos_config(
    const srsran_apps_zig_du_high_qos_translate_params* params,
    srsran_apps_zig_du_high_qos_translate_result*       result);

/* DU-high PCCH and slice RRM translation. */
typedef struct {
    uint32_t default_paging_cycle;
    uint32_t nof_pf;
    uint32_t pf_offset;
    uint32_t nof_po_per_pf;
} srsran_apps_zig_du_high_pcch_params;

typedef struct {
    uint32_t code;
    uint32_t default_paging_cycle;
    uint32_t paging_frame_offset;
    uint32_t ns;
} srsran_apps_zig_du_high_pcch_result;

void srsran_apps_zig_translate_du_high_pcch_config(
    const srsran_apps_zig_du_high_pcch_params* params,
    srsran_apps_zig_du_high_pcch_result*       result);

typedef struct {
    uint32_t nof_cell_crbs;
    uint32_t min_prb_policy_ratio;
    uint32_t max_prb_policy_ratio;
    uint32_t ded_prb_policy_ratio;
} srsran_apps_zig_slice_rrm_rbs_params;

typedef struct {
    uint32_t ded_rbs;
    uint32_t min_rbs;
    uint32_t max_rbs;
} srsran_apps_zig_slice_rrm_rbs_result;

void srsran_apps_zig_compute_slice_rrm_rbs(
    const srsran_apps_zig_slice_rrm_rbs_params* params,
    srsran_apps_zig_slice_rrm_rbs_result*       result);

/* DU-high SRB RLC configuration translation. */
typedef struct {
    uint32_t has_custom;
    uint32_t has_ntn_koffset;
    uint32_t max_ntn_koffset;
    uint32_t tx_sn_field_length;
    int32_t  tx_t_poll_retx;
    uint32_t tx_max_retx_thresh;
    int32_t  tx_poll_pdu;
    int32_t  tx_poll_byte;
    uint32_t tx_max_window;
    uint32_t tx_queue_size;
    uint32_t tx_queue_size_bytes;
    uint32_t rx_sn_field_length;
    int32_t  rx_t_reassembly;
    int32_t  rx_t_status_prohibit;
    uint32_t rx_max_sn_per_status;
} srsran_apps_zig_du_high_srb_translate_params;

typedef struct {
    uint32_t code;
    uint32_t rlc_mode;
    uint32_t pdcp_sn_len;
    uint32_t tx_sn_field_length;
    int32_t  tx_t_poll_retx;
    uint32_t tx_max_retx_thresh;
    int32_t  tx_poll_pdu;
    int32_t  tx_poll_byte;
    uint32_t tx_max_window;
    uint32_t tx_queue_size;
    uint32_t tx_queue_size_bytes;
    uint32_t rx_sn_field_length;
    int32_t  rx_t_reassembly;
    int32_t  rx_t_status_prohibit;
    uint32_t has_max_sn_per_status;
    uint32_t max_sn_per_status;
    uint32_t metrics_period_ms;
} srsran_apps_zig_du_high_srb_translate_result;

void srsran_apps_zig_translate_du_high_srb_config(
    const srsran_apps_zig_du_high_srb_translate_params* params,
    srsran_apps_zig_du_high_srb_translate_result*       result);

/* P1 application configuration validation/translation batch. */
typedef struct {
    uint32_t offset;
    uint32_t len;
} srsran_apps_zig_str_span;

uint32_t srsran_apps_zig_ru_sdr_split_driver_args(const char*                 args,
                                                  uint32_t                    args_len,
                                                  srsran_apps_zig_str_span*   out,
                                                  uint32_t                    out_cap);
uint32_t srsran_apps_zig_ru_sdr_extract_zmq_ports(const char*               args,
                                                  uint32_t                  args_len,
                                                  const char*               port_id,
                                                  uint32_t                  port_id_len,
                                                  srsran_apps_zig_str_span* out,
                                                  uint32_t                  out_cap);
double srsran_apps_zig_ru_sdr_calibrate_center_freq(double center_freq_hz,
                                                    double freq_offset_hz,
                                                    double calibration_ppm);
uint32_t srsran_apps_zig_ru_sdr_lo_offset_normal(double lo_offset_mhz);

typedef struct {
    uint32_t bandwidth_rb;
    uint32_t has_time_alignment_calibration;
    int32_t  time_alignment_calibration;
    uint32_t max_processing_delay_slot;
    uint32_t is_zmq;
    uint32_t execution_profile;
    float    gain_backoff_db;
    float    power_ceiling_dbfs;
    uint32_t enable_clipping;
} srsran_apps_zig_ru_sdr_lower_phy_params;

typedef struct {
    int32_t  time_alignment_calibration;
    uint32_t baseband_rx_buffer_size_policy;
    uint32_t max_nof_prach_concurrent_requests;
    float    input_gain_db;
    float    ceiling_dbfs;
    uint32_t enable_clipping;
    float    full_scale_lin;
} srsran_apps_zig_ru_sdr_lower_phy_result;

uint32_t srsran_apps_zig_ru_sdr_lower_phy_config(const srsran_apps_zig_ru_sdr_lower_phy_params* params,
                                                 srsran_apps_zig_ru_sdr_lower_phy_result*       result);

typedef struct {
    double cell_tx_freq_hz;
    double cell_rx_freq_hz;
    double center_freq_offset_hz;
    double lo_offset_mhz;
    double calibrate_clock_ppm;
} srsran_apps_zig_ru_sdr_radio_freq_params;

typedef struct {
    double   center_tx_freq_cal_hz;
    double   center_rx_freq_cal_hz;
    double   lo_tx_freq_cal_hz;
    double   lo_rx_freq_cal_hz;
    uint32_t lo_offset_normal;
} srsran_apps_zig_ru_sdr_radio_freq_result;

void srsran_apps_zig_ru_sdr_radio_cell_freqs(const srsran_apps_zig_ru_sdr_radio_freq_params* params,
                                             srsran_apps_zig_ru_sdr_radio_freq_result*       result);
uint32_t srsran_apps_zig_ru_sdr_zmq_addr_index(uint32_t sector,
                                               uint32_t port,
                                               uint32_t nof_antennas,
                                               uint32_t nof_addrs,
                                               uint32_t* out_index);
uint32_t srsran_apps_zig_ru_sdr_worker_profile(uint32_t is_zmq, uint32_t execution_profile);

uint32_t srsran_apps_zig_cu_up_e1ap_metrics_period(uint32_t enable_e1ap,
                                                   uint32_t enable_log_metrics,
                                                   uint32_t report_period_ms);
uint32_t srsran_apps_zig_cu_up_pdcp_metrics_period(uint32_t enable_pdcp, uint32_t report_period_ms);
uint32_t srsran_apps_zig_cu_up_default_qos_list(uint16_t* out, uint32_t out_cap);

typedef struct {
    uint16_t five_qi;
    int32_t  t_notify_ms;
    uint32_t queue_size;
    uint32_t batch_size;
} srsran_apps_zig_cu_up_qos_input;

typedef struct {
    uint16_t five_qi;
    uint32_t pdcp_metrics_period_ms;
    uint32_t warn_on_drop;
    uint32_t test_mode;
    int32_t  dl_t_notif_timer_ms;
    uint32_t queue_size;
    uint32_t batch_size;
} srsran_apps_zig_cu_up_qos_output;

uint32_t srsran_apps_zig_cu_up_translate_qos(const srsran_apps_zig_cu_up_qos_input* in,
                                               uint32_t                               count,
                                               uint32_t                               enable_pdcp,
                                               uint32_t                               report_period_ms,
                                               uint32_t                               warn_on_drop,
                                               uint32_t                               test_mode,
                                               srsran_apps_zig_cu_up_qos_output*      out,
                                               uint32_t*                              out_duplicate_index);
uint32_t srsran_apps_zig_cu_up_pcap_flags(uint32_t e1ap_enabled,
                                           uint32_t n3_enabled,
                                           uint32_t f1u_enabled);

typedef struct {
    uint32_t kpm_enabled;
    uint32_t rc_enabled;
    uint32_t ccc_enabled;
    uint32_t pcap_e2ap_enabled;
} srsran_apps_zig_e2_config_flags_result;

uint32_t srsran_apps_zig_e2_config_flags(uint32_t                  kpm_enabled,
                                          uint32_t                  rc_enabled,
                                          uint32_t                  ccc_input_enabled,
                                          uint32_t                  force_ccc_disabled,
                                          uint32_t                  pcap_enabled,
                                          srsran_apps_zig_e2_config_flags_result* out);
uint32_t srsran_apps_zig_fapi_worker_config(uint32_t l2_nof_slots_ahead,
                                             uint32_t nof_cells,
                                             uint32_t* out_nof_cells);

typedef struct {
    uint32_t metrics_enabled;
    uint32_t scs;
    uint32_t nof_sectors;
    uint32_t max_processing_delay_slots;
    uint32_t dl_processing_delay;
    float    time_scaling;
} srsran_apps_zig_ru_dummy_config_result;

uint32_t srsran_apps_zig_ru_dummy_config(uint32_t metrics_enabled,
                                          uint32_t scs,
                                          uint32_t nof_sectors,
                                          uint32_t max_processing_delay_slots,
                                          uint32_t dl_processing_delay,
                                          float    time_scaling,
                                          srsran_apps_zig_ru_dummy_config_result* out);
uint32_t srsran_apps_zig_dynamic_worker_blocking_mode(uint32_t ru_is_sdr, uint32_t ru_is_zmq);

uint32_t srsran_apps_zig_validate_compose3(uint32_t a, uint32_t b, uint32_t c);
uint32_t srsran_apps_zig_validate_compose1(uint32_t a);

typedef struct {
    uint32_t has_nof_main_pool_threads;
    uint32_t nof_main_pool_threads;
    uint32_t main_pool_task_queue_size;
    uint32_t main_pool_backoff_period_us;
} srsran_apps_zig_worker_main_pool_config_result;

uint32_t srsran_apps_zig_translate_worker_main_pool_config(
    uint32_t has_nof_threads,
    uint32_t nof_threads,
    uint32_t task_queue_size,
    uint32_t backoff_period_us,
    srsran_apps_zig_worker_main_pool_config_result* out);

/* Signal handler registration. */
typedef void (*srsran_apps_zig_signal_handler)(int signal);

int32_t srsran_apps_zig_register_interrupt_signal_handler(srsran_apps_zig_signal_handler handler);
int32_t srsran_apps_zig_register_cleanup_signal_handler(srsran_apps_zig_signal_handler handler);

/* M11 P5a app/unit/helper/service orchestration helpers. */
uint32_t srsran_apps_zig_p5_factory_enabled(void);
uint32_t srsran_apps_zig_p5_anchor(void);
uint32_t srsran_apps_zig_p5_ptr_valid(const void* ptr);
uint32_t srsran_apps_zig_p5_bool_identity(double value);
uint32_t srsran_apps_zig_p5_nonzero_u32(uint32_t value);
uint32_t srsran_apps_zig_p5_index_exceeds(uint32_t index, uint32_t size);
uint32_t srsran_apps_zig_p5_eq_u32(uint32_t a, uint32_t b);
uint32_t srsran_apps_zig_p5_clamp_u32(uint32_t value, uint32_t max_value);

/* M11 P5b app main/startup-chain helpers. */
uint32_t srsran_apps_zig_p5b_factory_enabled(void);
uint32_t srsran_apps_zig_p5b_anchor(void);
uint32_t srsran_apps_zig_p5b_ptr_valid(const void* ptr);
uint32_t srsran_apps_zig_p5b_bool_identity(double value);
uint32_t srsran_apps_zig_p5b_nonzero_u32(uint32_t value);

#ifdef __cplusplus
}
#endif
