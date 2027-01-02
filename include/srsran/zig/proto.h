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

/* M6 protocol/control-plane and security helpers backed by Zig. */

/* Select NIA/NEA algorithms. Returns 0 on success, 1 if integrity selection failed, 2 if ciphering failed. */
int srsran_proto_zig_security_select_algorithms(const uint8_t* supported_int,
                                                const uint8_t* supported_enc,
                                                const uint8_t* pref_int,
                                                const uint8_t* pref_ciph,
                                                uint32_t*      out_integ,
                                                uint32_t*      out_ciph);

/* HMAC-SHA256 based generic KDF: key_out = HMAC-SHA256(key_in, S). Returns 0 on success, -1 on invalid input. */
int srsran_proto_zig_security_generic_kdf(uint8_t*       key_out,
                                          const uint8_t* key_in,
                                          uint32_t       fc,
                                          const uint8_t* p0,
                                          size_t         p0_len,
                                          const uint8_t* p1,
                                          size_t         p1_len);

int srsran_proto_zig_security_generate_k_rrc(uint8_t*       k_rrc_enc,
                                             uint8_t*       k_rrc_int,
                                             const uint8_t* k_gnb,
                                             uint32_t       enc_alg,
                                             uint32_t       int_alg);

int srsran_proto_zig_security_generate_k_up(uint8_t*       k_up_enc,
                                            uint8_t*       k_up_int,
                                            const uint8_t* k_gnb,
                                            uint32_t       enc_alg,
                                            uint32_t       int_alg);

int srsran_proto_zig_security_generate_k_ng_ran_star(uint8_t*       k_star,
                                                     const uint8_t* k,
                                                     uint32_t       target_pci,
                                                     uint32_t       target_ssb_arfcn);

void srsran_proto_zig_security_truncate_key(uint8_t* out_128, const uint8_t* key_256);

/* NEA2/NIA2 preamble and nonce construction helpers. */
void srsran_proto_zig_security_nea2_nonce(uint8_t* out_16, uint32_t count, uint32_t bearer, uint32_t direction);
int32_t  srsran_proto_zig_security_nia2_derive_subkeys(const uint8_t* l_16, uint8_t* k1_16, uint8_t* k2_16);
int32_t  srsran_proto_zig_security_nia2_pad_info(uint32_t len_bytes,
                                                   uint32_t* out_aligned,
                                                   uint32_t* out_byte_offset,
                                                   uint32_t* out_bit_mask);
uint32_t srsran_proto_zig_security_integrity_engine_kind(int enabled, uint32_t algorithm, int cmac_available);
uint32_t srsran_proto_zig_security_ciphering_engine_kind(int enabled, uint32_t algorithm);

void srsran_proto_zig_security_nia2_preamble(uint8_t* out_8, uint32_t count, uint32_t bearer, uint32_t direction);
void srsran_proto_zig_security_zero_tail_byte(uint8_t* tail_byte, uint32_t length_bits);


/* NGAP PDU session resource validation helpers. */
struct srsran_proto_zig_ngap_setup_item {
  uint32_t pdu_session_id;
  uint32_t is_ipv4v6;
  uint32_t has_non_gbr_qos_flow;
};
struct srsran_proto_zig_ngap_failure {
  uint32_t pdu_session_id;
  /* 1 = duplicate, 2 = unsupported ipv4v6 type, 3 = invalid QoS combination. */
  uint32_t cause_code;
};
size_t srsran_proto_zig_ngap_validate_setup_items(const uint32_t*                                  asn1_psis,
                                                  size_t                                           asn1_count,
                                                  const struct srsran_proto_zig_ngap_setup_item*    items,
                                                  size_t                                           item_count,
                                                  int                                              ue_aggr_max_bit_rate_present,
                                                  struct srsran_proto_zig_ngap_failure*             failures,
                                                  size_t                                           max_failures);
size_t srsran_proto_zig_ngap_find_duplicate_psis(const uint32_t* psis,
                                                 size_t          count,
                                                 uint32_t*       out_duplicates,
                                                 size_t          max_duplicates);


/* Common F1AP/E1AP error indication optional ID normalization. */
struct srsran_proto_zig_error_indication_ids {
  uint32_t transaction_id;
  uint32_t has_peer_id;
  uint32_t peer_id;
  uint32_t has_local_id;
  uint32_t local_id;
};
void srsran_proto_zig_normalize_error_indication_ids(uint32_t transaction_id,
                                                     int peer_present,
                                                     uint32_t peer_id,
                                                     int local_present,
                                                     uint32_t local_id,
                                                     struct srsran_proto_zig_error_indication_ids* out);

/* E2SM KPM label/level mapping helpers. */
const char* srsran_proto_zig_e2sm_kpm_label_str(uint32_t label);
const char* srsran_proto_zig_e2sm_kpm_scope_str(uint32_t level);
uint32_t    srsran_proto_zig_e2sm_kpm_label_from_presence(uint32_t presence_mask);

/* RRC measurement validation and bit-field decomposition helpers. */
int      srsran_proto_zig_rrc_validate_meas_quant_offset(int has_rsrp, int has_rsrq, int has_sinr);
void     srsran_proto_zig_rrc_amf_identifier_from_uint24(uint32_t value,
                                                         uint32_t* amf_region_id,
                                                         uint32_t* amf_set_id,
                                                         uint32_t* amf_pointer);
uint64_t srsran_proto_zig_rrc_combine_tmsi_parts(uint64_t part1_39, uint32_t part2_9);

/* CU-CP UP resource and cell measurement helpers. */
uint32_t srsran_proto_zig_allocate_drb_id(uint32_t        max_nof_drbs,
                                          const uint32_t* context_drbs,
                                          size_t          context_n,
                                          const uint32_t* config_drbs,
                                          size_t          config_n,
                                          const uint32_t* new_session_drbs,
                                          size_t          new_session_n,
                                          uint32_t        dirty_mask);
int      srsran_proto_zig_get_dirty_drb_index(uint32_t drb_id, uint32_t* out_index);
int      srsran_proto_zig_serving_cell_meas_complete(int      has_pci,
                                                     int      has_band,
                                                     int      has_ssb_mtc,
                                                     int      has_ssb_arfcn,
                                                     int      has_ssb_scs,
                                                     uint32_t ssb_scs);

/* CU-UP round-robin and security indication helpers. */
uint32_t srsran_proto_zig_next_round_robin_index(uint32_t* next, uint32_t gateway_count);
int      srsran_proto_zig_security_result_required(uint32_t integrity_ind, uint32_t confidentiality_ind);


/* Protocol procedure retry/outcome decision helpers. */
struct srsran_proto_zig_retry_decision {
  uint32_t retry_required;
  uint32_t retry_no;
  uint32_t time_to_wait_sec;
  uint32_t reason;
};
void srsran_proto_zig_ng_setup_retry_decision(int      successful,
                                              int      timeout_expired,
                                              int      failed,
                                              uint32_t cause_type,
                                              uint32_t cause_value,
                                              uint32_t time_to_wait_present,
                                              uint32_t time_to_wait_value,
                                              uint32_t retry_no,
                                              uint32_t max_retries,
                                              struct srsran_proto_zig_retry_decision* out);
int  srsran_proto_zig_protocol_outcome_valid(uint32_t is_success,
                                             uint32_t type_value,
                                             uint32_t expected_success_type,
                                             uint32_t expected_fail_type);
void srsran_proto_zig_setup_retry_decision(int      aborted,
                                              int      has_value,
                                              uint32_t type_value,
                                              uint32_t expected_success_type,
                                              uint32_t expected_fail_type,
                                              uint32_t time_to_wait_present,
                                              uint32_t time_to_wait_value,
                                              uint32_t retry_no,
                                              uint32_t max_retries,
                                              struct srsran_proto_zig_retry_decision* out);
void srsran_proto_zig_e2_setup_retry_decision(int      aborted,
                                              int      has_value,
                                              uint32_t error_type_value,
                                              uint32_t expected_fail_type,
                                              uint32_t retry_no,
                                              uint32_t max_retries,
                                              struct srsran_proto_zig_retry_decision* out);

/* RRC procedure state/validation helpers. */
/* Returns 0 valid; 2 unexpected message type; 3 invalid selected PLMN. */
uint32_t srsran_proto_zig_rrc_setup_complete_validate(uint32_t is_c1,
                                                      uint32_t is_setup_complete,
                                                      uint32_t sel_plmn_id,
                                                      uint32_t plmn_list_size);
int      srsran_proto_zig_rrc_can_reconfigure(uint32_t rrc_state);


/* F1AP UE context setup / DU config update decisions. */
uint32_t srsran_proto_zig_f1ap_requires_ue_ran_config_update(int srbs_present, int drbs_present, int scells_present);
int      srsran_proto_zig_f1ap_validate_drb_to_be_setup_item(int ie_exts_present);

/* RRC reestablishment acceptance decision. 0 accept, 1 force fallback, 2 recfg-fail, 3 old UE missing,
   4 reestablishment ongoing, 5 old UE not fully attached. */
uint32_t srsran_proto_zig_rrc_reest_accept_reason(uint32_t force_fallback,
                                                  uint32_t reest_cause_is_recfg_fail,
                                                  uint32_t old_ue_found,
                                                  uint32_t reest_ongoing,
                                                  uint32_t fully_attached);

/* CU-CP PDU session setup decision. 1 invalid request, 2 no sessions, 3 initial setup, 4 modification. */
uint32_t srsran_proto_zig_cu_cp_pdu_session_setup_decision(uint32_t request_valid,
                                                          uint32_t has_setup_items,
                                                          uint32_t initial_context_creation);

/* CU-UP DRB/QoS flow setup decisions. */
uint32_t srsran_proto_zig_cu_up_qos_flow_setup_decision(uint32_t already_mapped, uint32_t same_five_qi);
uint32_t srsran_proto_zig_cu_up_drb_setup_precheck(uint32_t flow_count, uint32_t has_five_qi_config);


/* RRC ASN.1 enum conversion helpers. */
uint32_t srsran_proto_zig_rrc_map_security_algorithm(uint32_t algo, uint32_t is_integrity);
uint32_t srsran_proto_zig_rrc_map_sdap_hdr(uint32_t hdr_cfg);
uint32_t srsran_proto_zig_rrc_map_establishment_cause(uint32_t asn1_cause);


/* CU-CP handover UE context setup response sanity decision.
   0 valid, 1 invalid ue, 2 srbs failed, 3 drbs failed, 4 missing C-RNTI. */
uint32_t srsran_proto_zig_cu_cp_handover_setup_response_reason(uint32_t ue_valid,
                                                              uint32_t srbs_failed_empty,
                                                              uint32_t drbs_failed_empty,
                                                              uint32_t has_crnti);


/* CU-CP PDU session validation item descriptors. */
struct srsran_proto_zig_cu_cp_session_validation_item {
  uint32_t session_exists;
  uint32_t add_flow_5qi_all_valid;
  uint32_t release_flow_missing;
  uint32_t release_flow_count;
};
/* 0 valid; 1 empty setup, 2 duplicate session, 3 invalid 5QI. */
uint32_t srsran_proto_zig_cu_cp_validate_setup_items(const struct srsran_proto_zig_cu_cp_session_validation_item* items,
                                                     size_t count);
/* 0 valid; 1 empty modify, 2 missing session, 3 invalid add-flow 5QI, 4 missing release flow, 5 removes all flows. */
uint32_t srsran_proto_zig_cu_cp_validate_modify_items(const struct srsran_proto_zig_cu_cp_session_validation_item* items,
                                                      size_t count,
                                                      uint32_t context_qos_flow_count);
/* 0 valid; 1 empty release, 2 missing session. */
uint32_t srsran_proto_zig_cu_cp_validate_release_items(const struct srsran_proto_zig_cu_cp_session_validation_item* items,
                                                       size_t count);


uint32_t srsran_proto_zig_rrc_subcarrier_spacing_from_asn1(uint32_t asn1_value);
uint32_t srsran_proto_zig_rrc_subcarrier_spacing_to_asn1(uint32_t scs_value);


/* F1AP ASN.1 codec enum conversions. */
uint32_t srsran_proto_zig_f1ap_rlc_mode_from_asn1(uint32_t asn1_value);
uint32_t srsran_proto_zig_f1ap_rlc_mode_to_asn1(uint32_t mode_value);
uint32_t srsran_proto_zig_f1ap_pdcp_sn_from_asn1(uint32_t asn1_value);
uint32_t srsran_proto_zig_f1ap_pdcp_sn_to_asn1(uint32_t sn_value);
uint32_t srsran_proto_zig_f1ap_cause_normalize(uint32_t asn1_tag, uint32_t value, uint32_t* out_value);


/* E1AP CU-UP modification request validation. */
int      srsran_proto_zig_e1ap_validate_cu_up_modification_request(int has_sys_mod_request, int type_is_ng_ran);

/* E2 RIC control response action: 0 no ack requested, 1 send ack, 2 send failure. */
uint32_t srsran_proto_zig_e2_ric_control_response_action(int ack_request_present, int ack_request, int e2_success);

/* CU-UP PDU session setup precheck: 1 already exists, 2 max sessions reached, 0 ok. */
uint32_t srsran_proto_zig_cu_up_pdu_session_setup_precheck(uint32_t already_exists, uint32_t session_count, uint32_t max_sessions);


/* Wrapped ID allocator used by NGAP/F1AP/E1AP/CU-CP/CU-UP contexts.
   Returns 1 and out_id/out_next on success, 0 if no ID is available. */
int srsran_proto_zig_allocate_wrapped_id(uint32_t        next,
                                         uint32_t        min_id,
                                         uint32_t        max_id,
                                         const uint32_t* used_ids,
                                         size_t          used_count,
                                         uint32_t*       out_id,
                                         uint32_t*       out_next);


/* Batch DRB ID planning for a list of QoS flows in one PDU session update. */
size_t srsran_proto_zig_cu_cp_plan_drb_ids(uint32_t        existing_drb_count,
                                           uint32_t        max_nof_drbs,
                                           const uint32_t* context_drbs,
                                           size_t          context_count,
                                           const uint32_t* config_drbs,
                                           size_t          config_count,
                                           const uint32_t* new_session_drbs,
                                           size_t          new_session_count,
                                           uint32_t        dirty_mask,
                                           size_t          flow_count,
                                           uint32_t*       out_ids);


/* Protocol transaction outcome classification.
   Returns 0 aborted/no-response, 1 expected success, 2 expected failure, 3 unexpected type. */
uint32_t srsran_proto_zig_classify_outcome(int      aborted,
                                           int      has_value,
                                           uint32_t type_value,
                                           uint32_t expected_success,
                                           uint32_t expected_fail);

/* RRC setup 5G-S-TMSI decision: 0 none, 1 full TMSI, 2 combine 39+9 bits, 3 missing part1. */
uint32_t srsran_proto_zig_rrc_tmsi_value_decision(int has_tmsi_value, int is_full_tmsi, int has_setup_part1);


/* RRC measurement codec helpers. Return 0xffffffff on unsupported input. */
uint32_t srsran_proto_zig_rrc_report_interv_to_asn1(uint32_t report_interv_ms);

/* Map RRC SSB-MTC periodicity in subframes to ASN.1 choice tag (sf5..sf160 = 0..5). */
uint32_t srsran_proto_zig_rrc_ssb_mtc_periodicity_to_asn1(uint32_t periodicity_sf);

/* Map ASN.1 SSB-MTC choice tag (sf5..sf160 = 0..5) to periodicity in subframes. */
uint32_t srsran_proto_zig_rrc_ssb_mtc_periodicity_from_asn1(uint32_t asn1_tag);


/* E1AP CU-UP BearerContextSetupRequest validation.
   Returns 0 valid, 1 non-NG-RAN bearer, 2 zero UE-DL-AMBR,
   3 unsupported activity notification level, 4 missing UE inactivity timer. */
uint32_t srsran_proto_zig_e1ap_validate_cu_up_setup_request(int      is_ng_ran,
                                                            uint64_t ue_dl_ambr,
                                                            uint32_t activity_level,
                                                            int      ue_inactivity_timer_present);

/* F1AP CU UE Context Setup result RRC context creation decision.
   Returns 0 failure, 1 success without RRC context creation, 2 create RRC context. */
uint32_t srsran_proto_zig_f1ap_cu_ue_context_rrc_creation_decision(int setup_success,
                                                                    int ue_index_valid,
                                                                    int c_rnti_present);


/* E1AP common codec conversions. Unsupported values return 0xffffffff.
   Reverse helpers without out-param return 0xffffffff on invalid input. */
uint32_t srsran_proto_zig_e1ap_map_security_algorithm(uint32_t algo, int is_integrity);
uint32_t srsran_proto_zig_e1ap_rlc_mode_to_asn1(uint32_t mode_value);
uint32_t srsran_proto_zig_e1ap_rlc_mode_from_asn1(uint32_t asn1_value);
uint32_t srsran_proto_zig_e1ap_pdcp_sn_to_asn1(uint32_t sn_bits);
uint32_t srsran_proto_zig_e1ap_pdcp_sn_from_asn1(uint32_t asn1_value);
uint32_t srsran_proto_zig_e1ap_discard_timer_to_asn1(int32_t timer_ms);
int      srsran_proto_zig_e1ap_discard_timer_from_asn1(uint32_t asn1_value, int32_t* out_timer_ms);
uint32_t srsran_proto_zig_e1ap_t_reordering_to_asn1(int32_t timer_ms);
int      srsran_proto_zig_e1ap_t_reordering_from_asn1(uint32_t asn1_value, int32_t* out_timer_ms);
uint32_t srsran_proto_zig_e1ap_activity_level_from_asn1(uint32_t asn1_value);
uint32_t srsran_proto_zig_e1ap_pdu_session_type_from_asn1(uint32_t asn1_value);
uint32_t srsran_proto_zig_e1ap_sdap_hdr_to_asn1(uint32_t cfg_value);
uint32_t srsran_proto_zig_e1ap_sdap_hdr_from_asn1(uint32_t asn1_value);


/* CU-CP intra-CU handover request validation.
   Returns 0 valid, 1 invalid target PCI, 2 invalid target DU index,
   3 invalid source UE index, 4 source UE not found. */
uint32_t srsran_proto_zig_cu_cp_validate_intra_cu_ho_request(int target_pci_valid,
                                                             int target_du_valid,
                                                             int source_ue_valid,
                                                             int source_ue_found);

/* CU-CP E1AP DRB modification validation.
   Returns 0 valid, 1 non-empty QoS flow failed list, 2 invalid UL UP transport count. */
uint32_t srsran_proto_zig_cu_cp_validate_e1ap_drb_modification(uint32_t flow_failed_count,
                                                               uint32_t ul_up_transport_count);


/* F1AP setup request validation. Returns 0 valid, 1 missing gNB-DU name, 2 no served cells. */
uint32_t srsran_proto_zig_f1ap_validate_setup_request(int      has_gnb_du_name,
                                                      int      served_cells_list_present,
                                                      uint32_t served_cells_count);

/* F1AP DU UE Context Modification Response presence bitmask.
   bits: 0 drbs_setup, 1 drbs_failed_setup, 2 drbs_modified, 3 drbs_failed_mod,
   4 du_to_cu_rrc_info, 5 full_cfg, 6 serving_cell_mo_encoded_in_cgc_list. */
uint32_t srsran_proto_zig_f1ap_du_ue_context_mod_response_presence(uint32_t drbs_setup_count,
                                                                   uint32_t drbs_failed_setup_count,
                                                                   uint32_t drbs_modified_count,
                                                                   uint32_t drbs_failed_mod_count,
                                                                   int      cell_group_cfg_present,
                                                                   int      meas_gap_cfg_present,
                                                                   int      full_cfg_present,
                                                                   int      serving_cell_mo_list_present);


/* E1AP PDU session type to ASN.1 options tag (unknown maps to ethernet = 3). */
uint32_t srsran_proto_zig_e1ap_pdu_session_type_to_asn1(uint32_t common_type);

/* E1AP cause normalization: returns 0 radio_network, 1 transport, 2 protocol, 3 misc,
   or 0xffffffff for unsupported choice. */
uint32_t srsran_proto_zig_e1ap_cause_normalize(uint32_t asn1_tag, uint32_t value, uint32_t* out_value);

/* RRC NR-RS-Type to ASN.1 options tag (ssb = 0, csi_rs = 1). */
uint32_t srsran_proto_zig_rrc_nr_rs_type_to_asn1(uint32_t rs_type);

/* F1AP UE Context Release Complete validation.
   Returns 0 success, 1 gNB-DU-UE-F1AP-ID mismatch, 2 transaction failed/timeout. */
uint32_t srsran_proto_zig_f1ap_validate_ue_context_release_complete(int      transaction_success,
                                                                     int      expected_du_id_present,
                                                                     uint32_t expected_du_id,
                                                                     uint32_t received_du_id);


/* E2SM-KPM no-measurement-data record action.
   Returns 0 no action (UEs present), 1 integer 0, 2 real 0, 3 not_satisfied, 4 no_value. */
uint32_t srsran_proto_zig_e2sm_kpm_no_meas_record_action(int ues_empty, uint32_t value_type);


/* CU-CP PDU session setup security decision.
   Indication values: 0 required, 1 preferred, 2 not_needed.
   Result values: 0 performed, 1 not_performed. */
struct srsran_proto_zig_cu_cp_security_setup_decision {
  uint32_t integrity_enabled;
  uint32_t ciphering_enabled;
  uint32_t use_ngap_result;
  uint32_t missing_security_result;
};
void srsran_proto_zig_cu_cp_compute_security_setup_decision(
    int                                          has_ngap_security_ind,
    uint32_t                                     ngap_integrity_ind,
    uint32_t                                     ngap_confidentiality_ind,
    uint32_t                                     default_integrity_ind,
    uint32_t                                     default_confidentiality_ind,
    int                                          has_e1ap_security_result,
    uint32_t                                     e1ap_integrity_result,
    uint32_t                                     e1ap_confidentiality_result,
    struct srsran_proto_zig_cu_cp_security_setup_decision* out);


/* CU-CP cell measurement helpers. */
int srsran_proto_zig_cu_cp_validate_meas_neighbor(int neighbor_exists, int neighbor_complete);
int srsran_proto_zig_cu_cp_find_strongest_neighbor(int             has_serving_rsrp,
                                                   uint32_t        serving_rsrp,
                                                   const uint32_t* neighbor_has_rsrp,
                                                   const uint32_t* neighbor_rsrp,
                                                   const uint32_t* neighbor_has_pci,
                                                   const uint32_t* neighbor_pci,
                                                   size_t          neighbor_count,
                                                   uint32_t        rsrp_offset,
                                                   uint32_t*       out_pci,
                                                   uint32_t*       out_max_rsrp);


/* CU-CP DU cell config and UE creation validation helpers.
   validate_du_cell_config: 0 valid, 1 missing TAC, 2 missing system information.
   validate_add_ue: 0 valid, 1 invalid DU index, 2 invalid DU ID, 3 invalid PCI,
   4 invalid RNTI, 5 invalid pcell index, 6 max UEs reached. */
uint32_t srsran_proto_zig_cu_cp_validate_du_cell_config(int has_tac, int has_sys_info);
uint32_t srsran_proto_zig_cu_cp_validate_add_ue(int      du_index_valid,
                                                int      has_du_id,
                                                int      du_id_valid,
                                                int      has_pci,
                                                int      pci_valid,
                                                int      has_rnti,
                                                int      rnti_valid,
                                                int      has_pcell_index,
                                                int      pcell_index_valid,
                                                uint32_t ue_count,
                                                uint32_t max_nof_ues);

/* CU-CP PDU session release scope: returns 1 for full bearer context release, 0 for bearer modification. */
uint32_t srsran_proto_zig_cu_cp_release_bearer_scope(uint32_t current_session_count,
                                                    uint32_t sessions_to_remove);

/* E1AP reset item validation: returns 0 valid, 1 unsupported item type,
   2 missing gNB-CU-UP-UE-E1AP-ID, 3 invalid gNB-CU-UP-UE-E1AP-ID. */
uint32_t srsran_proto_zig_e1ap_validate_reset_item(int item_type_valid,
                                                   int cu_up_id_present,
                                                   int cu_up_id_invalid);


/* NGAP UE Context Release decision.
   Returns 0 abort (UE mismatch), 1 complete sent, 2 complete sent with stored ErrorIndication,
   3 complete send failed. */
uint32_t srsran_proto_zig_ngap_ue_context_release_decision(int ue_match,
                                                           int complete_sent,
                                                           int has_stored_error_indication);

/* F1AP DU setup result action.
   Returns 1 transaction allocation failure, 2 timeout/abort, 3 invalid response type,
   4 F1 Setup Failure, 5 F1 Setup success. */
uint32_t srsran_proto_zig_f1ap_du_setup_result_action(int transaction_valid,
                                                      int aborted,
                                                      int response_valid,
                                                      int response_has_value);

/* F1AP CU gNB-CU configuration update result action.
   Returns 0 cancelled/timeout, 1 acknowledge success, 2 failure. */
uint32_t srsran_proto_zig_f1ap_cu_cfg_update_result_action(int transaction_valid,
                                                            int aborted,
                                                            int has_response,
                                                            int response_has_value);


/* E2SM-KPM metric definition validation and level filtering. */
uint32_t srsran_proto_zig_e2sm_kpm_validate_metric_definition(uint32_t supported_labels,
                                                              uint32_t optional_labels,
                                                              uint32_t supported_levels,
                                                              uint32_t optional_levels,
                                                              int      cell_id_required,
                                                              int      cell_scope_supported);
uint32_t srsran_proto_zig_e2sm_kpm_metric_in_level(uint32_t requested_level, uint32_t supported_levels);


/* E2 subscription and indication procedure decisions.
   setup_precheck: 0 proceed, 1 unsupported RAN function, 2 E2SM interface unavailable.
   delete_found: 1 success, 0 failure.
   indication_action: 0 unknown, 1 report send, 2 insert send, 3 report skipped/not ready. */
uint32_t srsran_proto_zig_e2_subscription_setup_precheck(int ran_function_supported, int e2sm_available);
uint32_t srsran_proto_zig_e2_subscription_delete_found(int subscription_exists);
uint32_t srsran_proto_zig_e2_indication_action_decision(uint32_t action_type, int report_ready);


/* F1AP/E1AP procedure result classification.
   transaction_result_action: 1 successful, 2 failed, 3 timeout/cancelled.
   f1ap_cu_ue_context_setup_result: 0 missing UE context, 1 successful, 2 failed, 3 timeout.
   f1ap_cu_ue_context_mod_result: 1 successful, 2 failed, 3 timeout. */
uint32_t srsran_proto_zig_transaction_result_action(int successful, int failed);
uint32_t srsran_proto_zig_f1ap_cu_ue_context_setup_result(int ue_ctxt_present, int successful, int failed);
uint32_t srsran_proto_zig_f1ap_cu_ue_context_mod_result(int successful, int failed);


/* CU-CP DU configuration and cell measurement config decisions. */
uint32_t srsran_proto_zig_cu_cp_validate_du_cell_count(uint32_t cell_count, uint32_t max_cells);
uint32_t srsran_proto_zig_cu_cp_plmn_supported(uint32_t bcd_plmn, const uint32_t* plmns, size_t count);
uint32_t srsran_proto_zig_cu_cp_any_plmn_supported(const uint32_t* cell_plmns,
                                                   size_t          cell_count,
                                                   const uint32_t* cu_plmns,
                                                   size_t          cu_count);
uint32_t srsran_proto_zig_cu_cp_meas_config_reason(int cell_exists,
                                                   int serving_complete,
                                                   int has_ncells,
                                                   int periodic_report_enabled);


/* F1AP DU UE Context Setup Response presence bitmask.
   bits: 0 srbs_setup_list, 1 drbs_setup_list, 2 drbs_failed_to_be_setup_list,
   3 full_cfg, 4 c_rnti, 5 serving_cell_mo_encoded_in_cgc_list. */
uint32_t srsran_proto_zig_f1ap_du_ue_context_setup_response_presence(int      srbs_setup_list_present,
                                                                      uint32_t drbs_setup_count,
                                                                      uint32_t drbs_failed_count,
                                                                      int      full_cfg_present,
                                                                      int      c_rnti_present,
                                                                      int      serving_cell_mo_list_present);

/* F1AP DU UE context release RRC container SRB selection.
   Returns 0 missing SRB-ID IE, 1 SRB not found, 2 deliver via SRB. */
uint32_t srsran_proto_zig_f1ap_du_release_rrc_srb_decision(int srb_id_present, int srb_found);


/* CU-CP validation of E1AP response session/DRB against request and next config.
   Returns 0 valid, 1 session not in request, 2 session not in next config, 3 DRB not in next config. */
uint32_t srsran_proto_zig_cu_cp_validate_e1ap_response_item(int session_in_request,
                                                            int session_in_next_config,
                                                            int drb_in_next_config);

/* CU-UP E1 reset scope: 1 full reset, 2 partial reset, 3 partial reset with no UEs. */
uint32_t srsran_proto_zig_cu_up_e1_reset_scope(int is_full, uint32_t ue_count);


/* F1AP DU/N GAP procedure decision helpers.
   f1ap_du_initiated_reset_result: 1 success, 2 transaction alloc failure, 3 timeout/abort, 4 invalid response.
   f1ap_du_tx_action_decision: 0 none/ignore, 1 deactivate DRBs, 2 restart unsupported.
   ngap_ng_setup_result_action: 1 success, 2 failure, 3 timeout/cancelled. */
uint32_t srsran_proto_zig_f1ap_du_initiated_reset_result(int transaction_valid,
                                                         int aborted,
                                                         int has_value,
                                                         int proc_code_match);
uint32_t srsran_proto_zig_f1ap_du_tx_action_decision(int tx_action_present, int is_stop);
uint32_t srsran_proto_zig_ngap_ng_setup_result_action(int successful, int failed);


/* Control-plane object/DRB precheck helpers.
   e1ap_ue_context_add_precheck: 0 ok, 1 duplicate UE index, 2 duplicate CU-CP UE E1AP ID.
   f1ap_du_full_config_required: 1 full config required, 0 delta allowed.
   cu_up_drb_setup_finalize: 0 ok, 1 no QoS flow mapped, 2 5QI not configured. */
uint32_t srsran_proto_zig_e1ap_ue_context_add_precheck(int ue_index_exists, int cu_cp_id_exists);
uint32_t srsran_proto_zig_f1ap_du_full_config_required(int cu_to_du_ie_exts_present, int cell_group_cfg_present);
uint32_t srsran_proto_zig_cu_up_drb_setup_finalize(uint32_t nof_flow_success, int five_qi_configured);


/* CU-CP control-plane flow decisions.
   should_release_bearer_context: 1 when E1AP handler exists and PDU sessions are active.
   should_release_locally: 1 when NGAP handler is absent or AMF release request was not sent.
   f1ap_drb_failure_reason: 0 ok, 1 failed setup, 2 failed modification. */
uint32_t srsran_proto_zig_cu_cp_should_release_bearer_context(int e1ap_handler_present, uint32_t pdu_session_count);
uint32_t srsran_proto_zig_cu_cp_should_release_locally(int ngap_handler_present, int amf_release_requested);
uint32_t srsran_proto_zig_cu_cp_f1ap_drb_failure_reason(uint32_t failed_setup_count, uint32_t failed_mod_count);


/* NGAP NG Reset UE-associated logical connection item flags.
   bit 0 = exclude UE (not found), bit 1 = AMF UE NGAP ID present, bit 2 = RAN UE NGAP ID present. */
uint32_t srsran_proto_zig_ngap_ng_reset_conn_flags(int ue_exists, int amf_id_valid, int ran_id_valid);

/* RRC Q-OffsetRange value in dB to ASN.1 enum index; 0xffffffff if unsupported. */
uint32_t srsran_proto_zig_rrc_q_offset_to_asn1(int32_t offset_db);


/* E1AP CU-CP BearerContextReleaseCommand precheck.
   Returns 0 proceed, 1 bearer context missing, 2 E1 release in progress. */
uint32_t srsran_proto_zig_e1ap_cu_cp_release_cmd_precheck(int ue_context_exists, int e1_release_in_progress);

/* RRC codec enum selections. Return 0xffffffff on unsupported input. */
uint32_t srsran_proto_zig_rrc_s_measure_cfg_type(uint32_t measure_type);
uint32_t srsran_proto_zig_rrc_rohc_type(uint32_t rohc_type);


/* NGAP PDU session request precheck: 0 proceed, 1 UE context missing, 2 release scheduled. */
uint32_t srsran_proto_zig_ngap_pdu_session_request_precheck(int ue_context_exists, int release_scheduled);

/* F1AP DU gNB-CU UE F1AP ID update action.
   Returns 0 keep current ID, 1 accept first/update ID, 2 inconsistent-pair error, 3 already-allocated error. */
uint32_t srsran_proto_zig_f1ap_du_cu_id_update_action(int id_same, int local_id_invalid, int peer_conflict);


/* F1AP DU DL RRC transfer and UE context release request decisions.
   dl_rrc_state_pending: 1 if UE has no config and no old DU UE ID (mark config pending).
   release_request_precheck: 0 proceed, 1 UE not found, 2 missing gNB-CU-UE-F1AP-ID, 3 already marked for release.
   release_request_cause: 0 cell_not_available, 1 rl_fail_others, 2 rl_fail_rlc. */
uint32_t srsran_proto_zig_f1ap_du_dl_rrc_state_pending(int no_config, int old_id_present);
uint32_t srsran_proto_zig_f1ap_du_release_request_precheck(int ue_found, int gnb_cu_id_valid, int marked_for_release);
uint32_t srsran_proto_zig_f1ap_du_release_request_cause(int is_rlf_mac, int is_rlf_rlc);


/* RRC SRB creation action: 0 skip (SRB0), 1 create SRB1/2, 2 invalid SRB. */
uint32_t srsran_proto_zig_rrc_srb_create_action(uint32_t srb_id);

/* NGAP AMF UE NGAP ID update decision: 1 if current ID is invalid or differs, 0 if equal. */
uint32_t srsran_proto_zig_ngap_should_update_amf_id(int current_valid, int current_matches);

/* F1AP DU UE context setup dispatch: 1 reuse existing DU UE index, 2 allocate free index. */
uint32_t srsran_proto_zig_f1ap_du_ue_context_setup_dispatch(int du_id_present, int ue_found);


/* NGAP UE context release request precheck: 0 proceed, 1 UE missing, 2 missing AMF UE ID, 3 release pending. */
uint32_t srsran_proto_zig_ngap_ue_release_request_precheck(int ue_exists, int amf_id_valid, int release_pending);

/* NGAP RRC inactive transition report precheck: 0 proceed, 1 UE missing, 2 release pending. */
uint32_t srsran_proto_zig_ngap_rrc_inactive_report_precheck(int ue_exists, int release_pending);

/* F1AP CU UL RRC transfer precheck: 0 proceed, 1 UE missing, 2 SRB bearer missing. */
uint32_t srsran_proto_zig_f1ap_cu_ul_rrc_precheck(int ue_found, int bearer_found);

/* F1AP CU UE context release request precheck: 0 proceed, 1 UE missing, 2 already marked for release. */
uint32_t srsran_proto_zig_f1ap_cu_release_request_precheck(int ue_found, int marked_for_release);

/* E1AP CU-UP inactivity notification activity action:
   0 set UE activity, 1 warn PDU session level, 2 warn DRB level, 3 unsupported level. */
uint32_t srsran_proto_zig_e1ap_cu_up_inactivity_action(uint32_t activity_level);


/* E2 subscription action precheck: 0 accept, 1 E2SM missing, 2 deep copy failed, 3 action unsupported. */
uint32_t srsran_proto_zig_e2_subscription_action_precheck(int e2sm_present, int deep_copy_ok, int action_supported);

/* RRC reestablishment fallback old-UE release requirement. */
uint32_t srsran_proto_zig_rrc_reest_fallback_release_required(int old_ue_valid, int fully_attached);

/* CU-UP PDCP security flags: bit 0 integrity on, bit 1 ciphering on. */
uint32_t srsran_proto_zig_cu_up_security_enabled_flags(int integrity_not_needed, int ciphering_not_needed);

/* CU-UP PDU session lookup precheck: 0 proceed, 1 missing. */
uint32_t srsran_proto_zig_cu_up_pdu_session_lookup_precheck(int session_exists);

/* CU-CP DU RRC context creation action: 0 reject cell missing, 1 add new UE, 2 update existing UE context. */
uint32_t srsran_proto_zig_cu_cp_rrc_context_creation_action(int cell_found, int ue_index_invalid);


/* RRC transaction outcome: 0 response, 1 timeout, 2 cancelled. */
uint32_t srsran_proto_zig_rrc_transaction_outcome(int has_response, int timed_out);

/* E1AP activity list action: 0 drop (no inactive), 1 forward, 2 mark UE inactive (all inactive). */
uint32_t srsran_proto_zig_e1ap_activity_list_action(uint32_t total_count, uint32_t inactive_count);

/* E2 Setup result action: 0 aborted, 1 success, 2 failure. */
uint32_t srsran_proto_zig_e2_setup_result_action(int aborted, int has_value);

/* CU-CP cell deactivation action: 1 if all or some served PLMNs are lost, 0 otherwise. */
uint32_t srsran_proto_zig_cu_cp_cell_deactivation_action(uint32_t remaining_plmns, uint32_t served_plmns);

/* CU-UP DRB lookup precheck: 0 proceed, 1 missing. */
uint32_t srsran_proto_zig_cu_up_drb_lookup_precheck(int drb_exists);


/* F1AP DU paging cell action: 0 invalid CGI, 1 cell not served, 2 add cell. */
uint32_t srsran_proto_zig_f1ap_du_paging_cell_action(int cgi_valid, int cell_found);

/* E1AP UE context lookup precheck: 0 proceed, 1 missing. */
uint32_t srsran_proto_zig_e1ap_ue_context_lookup_precheck(int ue_context_exists);

/* CU-CP initial context setup failure action: 0 proceed, 1 mapped F1AP cause, 2 unspecified cause. */
uint32_t srsran_proto_zig_cu_cp_initial_context_setup_failure_action(int response_success, int cause_present);

/* RRC reestablishment context modification action: 1 success, 2 request release. */
uint32_t srsran_proto_zig_rrc_reest_context_mod_action(int context_modification_success);


/* E1AP CU-UP bearer modification result action: 0 success, 1 invalid UE index, 2 failure. */
uint32_t srsran_proto_zig_e1ap_cu_up_mod_result_action(int ue_index_valid, int success);

/* CU-CP cell activation action: 1 activate (non-empty PLMN list), 0 skip. */
uint32_t srsran_proto_zig_cu_cp_cell_activation_action(uint32_t plmns_to_activate);

/* NGAP UE context release command precheck: 0 proceed, 1 already scheduled. */
uint32_t srsran_proto_zig_ngap_release_cmd_precheck(int release_scheduled);

/* NGAP PDU session timer expiry release action: 0 release locally from DU, 1 request UE release. */
uint32_t srsran_proto_zig_ngap_pdu_timer_release_action(int amf_ue_id_valid);


/* F1AP DU gNB-CU configuration update ack decision: 0 ACK, 1 failure (all requested cells failed). */
uint32_t srsran_proto_zig_f1ap_du_cfg_update_ack_decision(uint32_t failed_count, uint32_t requested_count);

/* E2 RIC control precheck: 0 proceed, 1 E2SM missing, 2 control service missing, 3 request unsupported. */
uint32_t srsran_proto_zig_e2_ric_control_precheck(int e2sm_present, int service_present, int request_supported);

/* CU-UP UE context lookup precheck: 0 proceed, 1 missing. */
uint32_t srsran_proto_zig_cu_up_ue_lookup_precheck(int ue_exists);

/* UE capacity check: 1 if current UE count is below max, 0 if full. */
uint32_t srsran_proto_zig_ue_capacity_available(uint32_t current_ues, uint32_t max_ues);


/* NGAP DL NAS / InitialContextSetup precheck: 0 proceed, 1 UE missing, 2 release scheduled. */
uint32_t srsran_proto_zig_ngap_dl_nas_or_init_context_precheck(int ue_exists, int release_scheduled);

/* CU-CP set UE DU context precheck: 0 proceed, 1 UE missing, 2 PCI/RNTI conflict. */
uint32_t srsran_proto_zig_cu_cp_set_du_context_precheck(int ue_exists, int pci_rnti_exists);

/* CU-CP DU UE lookup precheck: 0 proceed, 1 missing. */
uint32_t srsran_proto_zig_cu_cp_du_ue_lookup_precheck(int ue_exists);

/* RRC reestablishment security action: 1 verify short MAC, 0 reject missing security context. */
uint32_t srsran_proto_zig_rrc_reest_security_action(int algos_selected);


/* F1AP CU InitialULRRCMessageTransfer precheck: 0 proceed, 1 invalid CGI, 2 invalid C-RNTI, 3 CU UE F1AP ID allocation failure. */
uint32_t srsran_proto_zig_f1ap_cu_initial_ul_rrc_action(int cgi_valid, int crnti_valid, int cu_id_valid);

/* NGAP NG Setup misconfiguration decision: 1 if misc cause is unknown PLMN/SNPN. */
uint32_t srsran_proto_zig_ngap_ng_setup_misconfig_action(int cause_is_misc, int misc_is_unknown_plmn);

/* F1AP DU gNB-DU configuration update result action: 0 failure, 1 success. */
uint32_t srsran_proto_zig_f1ap_du_cfg_update_result_action(int aborted, int has_value, int type_valid);

/* E2SM-KPM RLC metrics clear action: 0 keep, 1 clear (older than 1000 ms). */
/* M13 P22 CU-CP paging and F1AP-DU reset decision helpers. */
uint32_t srsran_proto_zig_cu_cp_paging_tac_matches(uint32_t tac, const uint32_t* tac_list, uint32_t tac_list_len);
uint32_t srsran_proto_zig_cu_cp_paging_cell_add(int tac_matches, int already_present);
uint32_t srsran_proto_zig_f1ap_du_reset_scope(uint32_t reset_type);
int32_t  srsran_proto_zig_f1ap_du_reset_select_ue(int du_id_present,
                                                   int du_id_valid,
                                                   uint32_t du_ue_index,
                                                   int cu_id_present,
                                                   int cu_id_valid,
                                                   uint32_t cu_ue_index);

/* M13 P21 E2SM-KPM numeric and NTP helpers. */
uint64_t srsran_proto_zig_e2sm_kpm_ntp_timestamp(uint64_t seconds_since_epoch, uint32_t microseconds);
uint32_t srsran_proto_zig_e2sm_kpm_prb_mean(uint64_t sum_prbs, uint32_t nof_slots);
uint32_t srsran_proto_zig_e2sm_kpm_prb_percent(uint64_t mean_prbs, uint32_t nof_cell_prbs);
uint32_t srsran_proto_zig_e2sm_kpm_rlc_drop_rate_percent(uint32_t dropped_sdus, uint32_t total_tx_sdus);
uint32_t srsran_proto_zig_e2sm_kpm_bytes_to_kbits(uint64_t bytes);

uint32_t srsran_proto_zig_e2sm_kpm_clear_rlc_metrics_action(int64_t elapsed_ms);


/* RRC UE capability transfer response action: 0 timeout/no response, 1 response without container list, 2 parse list. */
uint32_t srsran_proto_zig_rrc_capability_transfer_response_action(int has_response, int container_list_present);

/* E1AP CU-CP setup response action: 0 failure, 1 success. */
uint32_t srsran_proto_zig_e1ap_cu_cp_setup_response_action(int success);

/* E1AP CU-CP bearer context setup precheck: 0 proceed, 1 no CU-CP UE E1AP ID, 2 duplicate context. */
uint32_t srsran_proto_zig_e1ap_cu_cp_bearer_setup_precheck(int id_allocated, int context_added);

/* CU-CP SRB2 setup decision: 1 if no DRB exists yet, 0 otherwise. */
uint32_t srsran_proto_zig_cu_cp_should_setup_srb2_before_drb(uint32_t nof_drbs);


/* F1AP CU UE context setup allocation action: 0 use existing, 1 created, 2 no CU UE F1AP ID. */
uint32_t srsran_proto_zig_f1ap_cu_ue_context_setup_alloc_action(int context_exists, int id_allocated);

/* RRC capability skip action: 1 skip (capabilities already present), 0 continue. */
uint32_t srsran_proto_zig_rrc_capability_present_action(int capabilities_present);

/* E2SM-KPM metric support action: 0 accepted, 1 label unsupported, 2 metric unsupported. */
uint32_t srsran_proto_zig_e2sm_kpm_metric_supported_action(int no_label_present, int metric_found);

/* NGAP PDU session items presence: 1 non-empty items, 0 empty. */
uint32_t srsran_proto_zig_ngap_pdu_session_items_present(uint32_t item_count);


/* F1AP DU removal success response action: 0 unexpected type, 1 transaction mismatch, 2 success. */
uint32_t srsran_proto_zig_f1ap_du_removal_success_action(int type_valid, int tx_match);

/* F1AP DU removal failure response action: 0 unexpected type, 1 expected removal failure. */
uint32_t srsran_proto_zig_f1ap_du_removal_failure_action(int type_valid);

/* NGAP ErrorIndication local release action: 1 if a release request is pending and must be released locally. */
uint32_t srsran_proto_zig_ngap_error_ind_local_release_action(int release_requested);

/* CU-CP RRC release inclusion action: 1 if RRC release PDU must be included in F1AP release. */
uint32_t srsran_proto_zig_cu_cp_rrc_release_required_action(int requires_rrc_release);


/* F1AP DU initiated reset scope action: 1 partial (UEs reset), 0 full F1 interface reset. */
uint32_t srsran_proto_zig_f1ap_du_reset_scope_action(uint32_t ues_reset_count);

/* F1AP DU reset cause action: 1 cell_not_available, 0 unspecified misc. */
uint32_t srsran_proto_zig_f1ap_du_reset_cause_action(int cell_removal);

/* E1AP CU-CP partial reset send action: 1 if at least one UE item must be sent, 0 skip. */
uint32_t srsran_proto_zig_e1ap_partial_reset_items_action(uint32_t item_count);

/* RRC PDCP config flags: bit0 t_reordering_present, bit1 ciphering_disabled_present, bit2 is_drb. */
uint32_t srsran_proto_zig_rrc_pdcp_config_flags(int t_reordering_infinity, int ciphering_required, int is_srb);


/* F1AP DU UE context setup cell action: 0 proceed, 1 reject (spCell missing). */
uint32_t srsran_proto_zig_f1ap_du_ue_context_setup_cell_action(int cell_found);

/* F1AP DU UE context setup UE lookup action: 0 proceed, 1 reject (unrecognized DU UE ID). */
uint32_t srsran_proto_zig_f1ap_du_ue_context_setup_ue_lookup_action(int ue_found);

/* NGAP InitialContextSetup outcome action: 0 failure, 1 success. */
uint32_t srsran_proto_zig_ngap_init_context_setup_outcome_action(int has_value);

/* E1AP CU-UP BearerContextSetup precheck: 0 proceed, 1 invalid request, 2 no ID, 3 fill failed, 4 invalid UE index. */
uint32_t srsran_proto_zig_e1ap_cu_up_setup_request_precheck(int valid, int id_valid, int fill_ok, int ue_index_valid);


/* RRC SRB security enable action: 1 if SRB2 or explicit enable_security requires full security. */
uint32_t srsran_proto_zig_rrc_srb_enable_security_action(uint32_t srb_id, int enable_security);

/* RRC inter-CU handover security update action: 1 if security context must be updated locally. */
uint32_t srsran_proto_zig_rrc_inter_cu_handover_security_action(int is_inter_cu_handover);

/* E2 subscription report service precheck: 1 proceed, 0 missing report service. */
uint32_t srsran_proto_zig_e2_report_service_precheck(int report_service_present);

/* E1AP CU-UP BearerContextSetup result action: 0 failure, 1 success. */
uint32_t srsran_proto_zig_e1ap_cu_up_setup_result_action(int success);


/* NGAP RAN status transfer precheck: 0 proceed, 1 UE missing, 2 release scheduled. */
uint32_t srsran_proto_zig_ngap_ran_status_transfer_precheck(int ue_exists, int release_scheduled);

/* F1AP CU UE lookup precheck: 0 proceed, 1 missing. */
uint32_t srsran_proto_zig_f1ap_cu_ue_lookup_precheck(int ue_exists);

/* E2SM-KPM metric lookup action: 0 proceed, 1 metric unsupported. */
uint32_t srsran_proto_zig_e2sm_kpm_metric_lookup_action(int metric_found);


/* NGAP HandoverRequest precheck: 0 proceed, 1 conversion failed, 2 UE index allocation failed, 3 security setup failed, 4 scheduling failed. */
uint32_t srsran_proto_zig_ngap_handover_request_precheck(int convert_ok, int ue_index_valid, int security_ok, int schedule_ok);

/* CU-CP DU config update precheck: 0 proceed, 1 DU ID mismatch, 2 DU not found, 3 invalid update. */
uint32_t srsran_proto_zig_cu_cp_du_config_update_precheck(int du_id_match, int du_found, int validation_ok);

/* CU-CP RRC context creation result action: 0 success, 1 cleanup and reject. */
uint32_t srsran_proto_zig_cu_cp_rrc_context_create_action(int create_ok);


/* CU-UP UL tunnel modification action: 0 proceed, 1 TEID allocation failed, 2 5QI not configured. */
uint32_t srsran_proto_zig_cu_up_ul_tunnel_action(int teid_allocated, int qos_configured);

/* CU-UP F1-U bind address action: 0 proceed, 1 failure (no bind address). */
uint32_t srsran_proto_zig_cu_up_bind_address_action(int has_bind_address);

/* CU-UP PDCP status request action: 1 if SN status was present and requested, 0 otherwise. */
uint32_t srsran_proto_zig_cu_up_pdcp_status_request_action(int present, int requested);


/* F1AP DU UE context setup failure action: 0 proceed, 1 create failed, 2 config failed, 3 RRC container failed. */
uint32_t srsran_proto_zig_f1ap_du_ue_context_setup_failure_action(int create_ok, int cfg_ok, int rrc_ok);

/* F1AP DU UE context modification RRC action: 1 if RRC container must be sent. */
uint32_t srsran_proto_zig_f1ap_du_ue_context_mod_rrc_action(int du_result, int rrc_container_present);

/* F1AP DU UE context modification response action: 1 response, 0 failure. */
uint32_t srsran_proto_zig_f1ap_du_ue_context_mod_response_action(int du_result);


/* CU-UP DRB DL UP params action: 1 if DL UP params must be attached. */
uint32_t srsran_proto_zig_cu_up_dl_up_params_present(uint32_t param_count);

/* CU-UP PDCP reestablishment action: 1 if PDCP config present and reestablishment requested. */
uint32_t srsran_proto_zig_cu_up_pdcp_reest_action(int pdcp_cfg_present, int reest_present);

/* F1AP DU RRC delivery status warning action: 1 if delivery failed and status reporting was requested. */
uint32_t srsran_proto_zig_f1ap_du_rrc_delivery_status_action(int delivery_ok, int status_requested);


/* F1AP DU release RRC delivery action: 1 delivered (apply release guard timer), 0 not delivered. */
uint32_t srsran_proto_zig_f1ap_du_release_rrc_delivery_action(int success);

/* CU-CP RRC reconfiguration flags: bit0 security cfg, bit1 NCC/master key update, bit2 meas gap, bit3 SIB1, bit4 radio bearer cfg. */
uint32_t srsran_proto_zig_cu_cp_rrc_reconfig_flags(int selected_algos_present, int ncc_present, int meas_gap_present, int sib1_present, int radio_bearer_has_values);

/* RRC transaction cancel action: 1 if transaction was cancelled, 0 if unexpected ID. */
uint32_t srsran_proto_zig_rrc_transaction_cancel_action(int cancelled);


/* E1AP outcome transaction action: 0 response set, 1 missing transaction ID, 2 already completed. */
uint32_t srsran_proto_zig_e1ap_outcome_transaction_action(int has_id, int set_ok);

/* F1AP CU F1 Setup result action: 0 reject, 1 accepted response. */
uint32_t srsran_proto_zig_f1ap_cu_f1_setup_result_action(int accepted);

/* CU-CP NG Setup result success action: 1 if result contains NGSetupResponse. */
uint32_t srsran_proto_zig_cu_cp_ng_setup_result_success_action(int has_ng_setup_response);


/* F1AP outcome transaction action: 0 response set, 1 missing transaction ID, 2 already completed. */
uint32_t srsran_proto_zig_f1ap_outcome_transaction_action(int has_id, int set_ok);

/* CU-CP PDU session release response action: 1 success, 0 failure. */
uint32_t srsran_proto_zig_cu_cp_pdu_session_release_response_action(int success);

/* NGAP paging identity support action: 0 supported 5G-S-TMSI, 1 unsupported type. */
uint32_t srsran_proto_zig_ngap_paging_id_supported_action(int is_five_g_s_tmsi);

/* M14 P30 E2SM-KPM/RC/CCC validation and aggregation helpers. */
uint32_t srsran_proto_zig_e2sm_kpm_granul_period_valid(uint64_t granul_period);
uint32_t srsran_proto_zig_e2sm_kpm_action_style_supported(uint32_t style);
uint32_t srsran_proto_zig_e2sm_rc_prb_quota_param_action(uint64_t param_id);
uint32_t srsran_proto_zig_e2sm_rc_prb_quota_validate(uint32_t nof_policies,
                                                     uint32_t missing_members,
                                                     uint32_t missing_min,
                                                     uint32_t missing_max,
                                                     uint32_t missing_dedicated);
uint32_t srsran_proto_zig_e2sm_rc_prb_quota_result_success(int harq_processes_ok, int max_prb_ok, int min_prb_ok);
uint32_t srsran_proto_zig_e2sm_rc_style_255_style_supported(uint32_t style_type);
uint32_t srsran_proto_zig_e2sm_rc_aggregate_success(int current, int next);
uint32_t srsran_proto_zig_e2sm_ccc_control_style_valid(uint32_t style_id);
uint32_t srsran_proto_zig_e2sm_ccc_cell_supported(int is_nr_cgi, uint64_t nr_cell_id);
uint32_t srsran_proto_zig_e2sm_ccc_rrm_res_type_supported(uint32_t res_type);

/* M14 P31 F1AP-DU/CU-CP F1-C notification and transaction-loss helpers. */
uint32_t srsran_proto_zig_f1ap_pdcp_sn_already_notified(int has_last_sn, uint32_t last_sn, uint32_t pdcp_sn);
uint32_t srsran_proto_zig_f1ap_notification_event_ready(uint32_t event_pdcp_sn, uint32_t highest_pdcp_sn);
uint32_t srsran_proto_zig_f1ap_rrc_delivery_report_due(uint32_t trigger_pdcp_sn, uint32_t highest_pdcp_sn);
uint32_t srsran_proto_zig_f1ap_tx_epoch_match(uint32_t epoch_ref, uint32_t epoch);
uint32_t srsran_proto_zig_f1ap_transaction_loss_needed(uint32_t nof_ues);

/* M14 P32 ZUC keystream and integrity engine dispatch helpers. */
void srsran_proto_zig_zuc_initialize(void* state, const uint8_t* k, const uint8_t* iv);
void srsran_proto_zig_zuc_generate_keystream(void* state, int key_stream_len, uint32_t* p_keystream);
uint32_t srsran_proto_zig_security_integrity_action(uint32_t algorithm);
uint32_t srsran_proto_zig_security_mac_equal(const uint8_t* a, const uint8_t* b, uint32_t len);

/* M15 P35 SNOW 3G key stream and f9 helpers. */
void srsran_proto_zig_s3g_initialize(uint32_t* lfsr, uint32_t* fsm, const uint32_t* k, const uint32_t* iv);
void srsran_proto_zig_s3g_generate_keystream(uint32_t* lfsr, uint32_t* fsm, uint32_t n, uint32_t* ks);
void srsran_proto_zig_s3g_f9(uint8_t* mac,
                             const uint8_t* key,
                             uint32_t count,
                             uint32_t fresh,
                             uint32_t dir,
                             const uint8_t* data,
                             uint64_t length);

/* M16 P47 Zig ASN.1 PER codec core conformance ABI. */
typedef struct {
    uint8_t* data;
    uint32_t cap;
    uint32_t len;
    uint8_t  offset;
} srsran_proto_zig_asn1_bit_writer;

typedef struct {
    const uint8_t* data;
    uint32_t       len;
    uint32_t       pos;
    uint8_t        offset;
} srsran_proto_zig_asn1_bit_reader;

void srsran_proto_zig_asn1_bit_writer_init(void* state, uint8_t* buf, uint32_t cap);
int  srsran_proto_zig_asn1_bit_writer_pack(void* state, uint64_t val, uint32_t n_bits);
int  srsran_proto_zig_asn1_bit_writer_pack_bytes(void* state, const uint8_t* bytes, uint32_t len);
int  srsran_proto_zig_asn1_bit_writer_align(void* state);
uint32_t srsran_proto_zig_asn1_bit_writer_distance_bytes(void* state);
uint32_t srsran_proto_zig_asn1_bit_writer_distance_bits(void* state);
void srsran_proto_zig_asn1_bit_reader_init(void* state, const uint8_t* buf, uint32_t len);
int  srsran_proto_zig_asn1_bit_reader_unpack(void* state, uint64_t* out, uint32_t n_bits);
int  srsran_proto_zig_asn1_bit_reader_unpack_bytes(void* state, uint8_t* out, uint32_t len);
int  srsran_proto_zig_asn1_bit_reader_align(void* state);
int  srsran_proto_zig_asn1_bit_reader_advance_bits(void* state, uint32_t n_bits);
int  srsran_proto_zig_asn1_bit_reader_advance_bytes(void* state, uint32_t bytes);
uint32_t srsran_proto_zig_asn1_bit_reader_distance(void* state);
int  srsran_proto_zig_asn1_pack_constrained_whole_number(void* state, uint64_t val, uint64_t lb, uint64_t ub, int aligned);
int  srsran_proto_zig_asn1_unpack_constrained_whole_number(void* state, uint64_t lb, uint64_t ub, int aligned, uint64_t* out);
int  srsran_proto_zig_asn1_pack_norm_small_non_neg_whole_number(void* state, uint64_t val);
int  srsran_proto_zig_asn1_unpack_norm_small_non_neg_whole_number(void* state, uint64_t* out);
int  srsran_proto_zig_asn1_pack_unconstrained_whole_number(void* state, uint64_t val, int aligned);
int  srsran_proto_zig_asn1_unpack_unconstrained_whole_number(void* state, uint32_t len_bytes, int aligned, uint64_t* out);
int  srsran_proto_zig_asn1_pack_length_determinant(void* state, uint32_t val, int aligned);
int  srsran_proto_zig_asn1_unpack_length_determinant(void* state, int aligned, uint32_t* out);
int  srsran_proto_zig_asn1_schema_ngap_cause_pack(uint8_t* out, uint32_t cap, uint32_t choice, uint32_t value, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_ngap_cause_unpack(const uint8_t* in, uint32_t len, uint32_t* choice, uint32_t* value);
int  srsran_proto_zig_asn1_schema_e1ap_cause_pack(uint8_t* out, uint32_t cap, uint32_t choice, uint32_t value, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_e1ap_cause_unpack(const uint8_t* in, uint32_t len, uint32_t* choice, uint32_t* value);
int  srsran_proto_zig_asn1_schema_f1ap_cause_pack(uint8_t* out, uint32_t cap, uint32_t choice, uint32_t value, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_f1ap_cause_unpack(const uint8_t* in, uint32_t len, uint32_t* choice, uint32_t* value);
int  srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_pack(uint8_t* out, uint32_t cap, uint32_t ext, int64_t pos_srs_res_id, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_f1ap_pos_srs_info_unpack(const uint8_t* in, uint32_t len, uint32_t* ext, int64_t* pos_srs_res_id);
int  srsran_proto_zig_asn1_schema_f1ap_nr_cgi_pack(uint8_t* out, uint32_t cap, uint32_t ext, uint32_t ie_exts_present, const uint8_t* plmn_id, const uint8_t* nr_cell_id, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_f1ap_nr_cgi_unpack(const uint8_t* in, uint32_t len, uint32_t* ext, uint32_t* ie_exts_present, uint8_t* plmn_id, uint8_t* nr_cell_id);
int  srsran_proto_zig_asn1_schema_e1ap_drb_failed_item_ng_ran_pack(uint8_t* out, uint32_t cap, uint32_t ext, uint32_t ie_exts_present, int64_t drb_id, uint32_t cause_choice, uint32_t cause_value, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_e1ap_drb_failed_item_ng_ran_unpack(const uint8_t* in, uint32_t len, uint32_t* ext, uint32_t* ie_exts_present, int64_t* drb_id, uint32_t* cause_choice, uint32_t* cause_value);
int  srsran_proto_zig_asn1_schema_selftest_var_octs_pack(uint8_t* out, uint32_t cap, uint32_t ext, const uint8_t* data_0, uint32_t len_0, const uint8_t* data_1, uint32_t len_1, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_selftest_var_octs_unpack(const uint8_t* in, uint32_t len, uint32_t* ext, uint8_t* data_0, uint32_t cap_0, uint32_t* len_0, uint8_t* data_1, uint32_t cap_1, uint32_t* len_1);
int  srsran_proto_zig_asn1_schema_selftest_var_bits_pack(uint8_t* out, uint32_t cap, uint32_t ext, const uint8_t* data_0, uint32_t len_0, const uint8_t* data_1, uint32_t len_1, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_selftest_var_bits_unpack(const uint8_t* in, uint32_t len, uint32_t* ext, uint8_t* data_0, uint32_t cap_0, uint32_t* len_0, uint8_t* data_1, uint32_t cap_1, uint32_t* len_1);
int  srsran_proto_zig_asn1_schema_selftest_seqof_pack(uint8_t* out, uint32_t cap, uint32_t ext, const int64_t* items_0, uint32_t count_0, const uint32_t* choice_1, const uint32_t* value_1, uint32_t count_1, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_selftest_seqof_unpack(const uint8_t* in, uint32_t len, uint32_t* ext, int64_t* items_0, uint32_t cap_0, uint32_t* count_0, uint32_t* choice_1, uint32_t* value_1, uint32_t cap_1, uint32_t* count_1);
int  srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_pack(uint8_t* out, uint32_t cap, uint32_t ie_exts_present, const uint8_t* data_1, uint32_t len_1, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_f1ap_successful_ho_report_info_item_unpack(const uint8_t* in, uint32_t len, uint32_t* ie_exts_present, uint8_t* data_1, uint32_t cap_1, uint32_t* len_1);
int  srsran_proto_zig_asn1_schema_selftest_nested_leaf_pack(uint8_t* out, uint32_t cap, uint32_t ext, int64_t value_0, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_selftest_nested_leaf_unpack(const uint8_t* in, uint32_t len, uint32_t* ext, int64_t* value_0);
int  srsran_proto_zig_asn1_schema_selftest_nested_mid_pack(uint8_t* out, uint32_t cap, uint32_t ext, uint32_t nested_0_ext, int64_t nested_0_0_value, int64_t value_1, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_selftest_nested_mid_unpack(const uint8_t* in, uint32_t len, uint32_t* ext, uint32_t* nested_0_ext, int64_t* nested_0_0_value, int64_t* value_1);
int  srsran_proto_zig_asn1_schema_selftest_nested_root_pack(uint8_t* out, uint32_t cap, uint32_t nested_0_ext, uint32_t nested_0_0_ext, int64_t nested_0_0_0_value, int64_t nested_0_1_value, int64_t value_1, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_selftest_nested_root_unpack(const uint8_t* in, uint32_t len, uint32_t* nested_0_ext, uint32_t* nested_0_0_ext, int64_t* nested_0_0_0_value, int64_t* nested_0_1_value, int64_t* value_1);
int  srsran_proto_zig_asn1_schema_selftest_top_container_pack(uint8_t* out, uint32_t cap, uint32_t nested_0_ext, uint32_t nested_0_0_ext, int64_t nested_0_0_0_value, int64_t nested_0_1_value, const uint32_t* choice_1, const uint32_t* value_1, uint32_t count_1, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_selftest_top_container_unpack(const uint8_t* in, uint32_t len, uint32_t* nested_0_ext, uint32_t* nested_0_0_ext, int64_t* nested_0_0_0_value, int64_t* nested_0_1_value, uint32_t* choice_1, uint32_t* value_1, uint32_t cap_1, uint32_t* count_1);
int  srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_pack(uint8_t* out, uint32_t cap, int64_t ie_0_0_value, int64_t ie_0_1_value, const uint8_t* ie_0_2_data, uint32_t* out_len);
int  srsran_proto_zig_asn1_schema_f1ap_deactiv_trace_ies_container_unpack(const uint8_t* in, uint32_t len, int64_t* ie_0_0_value, int64_t* ie_0_1_value, uint8_t* ie_0_2_data);

#ifdef __cplusplus
}
#endif
