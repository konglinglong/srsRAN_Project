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

#ifdef __cplusplus
}
#endif
