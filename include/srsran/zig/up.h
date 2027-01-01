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

/* M7 user-plane helpers backed by Zig. */

uint32_t srsran_up_zig_pdcp_sn_size_valid(uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_sn_cardinality(uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_window_size(uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_data_header_size(uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_data_trailer_size(int is_srb, int integrity_enabled);
uint32_t srsran_up_zig_pdcp_compute_sn(uint32_t count, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_compute_hfn(uint32_t count, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_compute_count(uint32_t hfn, uint32_t sn, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_rx_count(uint32_t rx_deliv, uint32_t sn, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_notification_count(uint32_t notification_sn, uint32_t tx_lower, uint32_t sn_bits);
uint32_t srsran_up_zig_pdcp_tx_window_pdu_bytes(
    uint32_t sdu_bytes, uint32_t nof_sdus, uint32_t sn_bits, int is_srb, int integrity_enabled);
uint32_t srsran_up_zig_pdcp_unpack_sn(uint32_t sn_bits, uint8_t b0, uint8_t b1, uint8_t b2, uint32_t* out_sn);
uint32_t srsran_up_zig_pdcp_pack_header(uint32_t sn_bits, int is_srb, uint32_t sn, uint8_t* out_bytes);
uint32_t srsran_up_zig_pdcp_dc_field(uint8_t first_byte);
uint32_t srsran_up_zig_pdcp_control_cpt(uint8_t first_byte);
uint32_t srsran_up_zig_pdcp_discard_timer_valid(int32_t value);

/* M7 RLC helpers. */
uint32_t srsran_up_zig_rlc_am_status_nack_size(uint32_t sn_bits, int has_so, int has_nack_range);
uint32_t srsran_up_zig_rlc_am_status_can_merge(uint32_t left_nack_sn,
                                               int      left_has_so,
                                               uint32_t left_so_end,
                                               int      left_has_range,
                                               uint32_t left_range,
                                               uint32_t right_nack_sn,
                                               int      right_has_so,
                                               uint32_t right_so_start,
                                               int      right_has_range,
                                               uint32_t right_range,
                                               uint32_t mod_nr);
uint32_t srsran_up_zig_rlc_um_tx_si_action(uint32_t so,
                                           uint32_t sdu_len,
                                           uint32_t grant_len,
                                           uint32_t head_len_full,
                                           uint32_t head_len_first,
                                           uint32_t head_len_not_first,
                                           uint32_t* out_si,
                                           uint32_t* out_head_len);
uint32_t srsran_up_zig_rlc_um_rx_mod_base(uint32_t x,
                                          uint32_t rx_next_highest,
                                          uint32_t window_size,
                                          uint32_t mod);
uint32_t srsran_up_zig_rlc_um_sn_in_reassembly_window(uint32_t sn,
                                                      uint32_t rx_next_highest,
                                                      uint32_t window_size,
                                                      uint32_t mod);
uint32_t srsran_up_zig_rlc_um_sn_invalid_for_rx_buffer(uint32_t sn,
                                                       uint32_t rx_next_highest,
                                                       uint32_t rx_next_reassembly,
                                                       uint32_t window_size,
                                                       uint32_t mod);
uint32_t srsran_up_zig_rlc_am_tx_mod_base(uint32_t x, uint32_t tx_next_ack, uint32_t mod);
uint32_t srsran_up_zig_rlc_am_inside_tx_window(uint32_t sn,
                                               uint32_t tx_next_ack,
                                               uint32_t mod,
                                               uint32_t am_window_size);
uint32_t srsran_up_zig_rlc_am_valid_ack_sn(uint32_t sn,
                                           uint32_t tx_next_ack,
                                           uint32_t mod,
                                           uint32_t am_window_size);
uint32_t srsran_up_zig_rlc_am_is_tx_window_full(int      tx_window_full,
                                                uint32_t tx_next,
                                                uint32_t max_window,
                                                uint32_t tx_next_ack,
                                                uint32_t mod);


/* M7 SDAP / GTP-U / NR-U helpers. */
uint32_t srsran_up_zig_sdap_add_mapping_action(int qfi_mapped, int drb_mapped);
uint32_t srsran_up_zig_sdap_handle_sdu_action(int tx_mapping_exists);
uint32_t srsran_up_zig_gtpu_flags_valid(uint32_t version, uint32_t protocol_type, int n_pdu);
uint32_t srsran_up_zig_gtpu_msg_type_valid(uint32_t msg_type);
uint32_t srsran_up_zig_gtpu_get_length(
    uint32_t sdu_len, int has_optional_hdr, uint32_t ext_count, uint32_t ext_container_bytes);
uint32_t srsran_up_zig_gtpu_ext_comprehension_check(uint32_t ext_type);
uint32_t srsran_up_zig_nru_get_pdu_type(uint8_t first_byte);
uint32_t srsran_up_zig_nru_pdu_length_valid(size_t pdu_len);
uint32_t srsran_up_zig_nru_pdu_type_matches(uint32_t actual_type, uint32_t expected_type);


/* M7 PSUP / F1-U helpers. */
typedef struct {
    uint32_t pdu_type;
    uint32_t rqi;
    uint32_t qos_flow_id;
    uint32_t has_ppi;
    uint32_t ppi;
    uint32_t spare_first;
    uint32_t spare_third;
    uint32_t has_timestamp;
    uint64_t timestamp;
    uint32_t has_qfi_sn;
    uint32_t qfi_sn;
} srsran_up_zig_psup_dl_info;

uint32_t srsran_up_zig_psup_encode_dl_header(const srsran_up_zig_psup_dl_info* info, uint8_t* out, size_t out_cap);
uint32_t srsran_up_zig_psup_decode_dl_header(
    const uint8_t* bytes, size_t len, uint32_t expected_pdu_type, srsran_up_zig_psup_dl_info* out);
uint32_t srsran_up_zig_psup_pdu_type_matches(uint32_t actual_type, uint32_t expected_type);
uint32_t srsran_up_zig_psup_padding_bytes(uint32_t payload_len);
uint32_t srsran_up_zig_f1u_discard_block_action(uint32_t last_pdcp_sn_start,
                                                uint32_t last_block_size,
                                                uint32_t pdcp_sn);
uint32_t srsran_up_zig_f1u_status_changed(uint32_t current, uint32_t last_notified);
uint32_t srsran_up_zig_f1u_send_dd_status_action(int fresh_values, int force);


/* M11 GTP-U base/optional header encode and decode. */
typedef struct {
    uint32_t version;
    uint32_t protocol_type;
    uint32_t ext_hdr;
    uint32_t seq_number_present;
    uint32_t n_pdu_present;
    uint32_t message_type;
    uint32_t length;
    uint32_t teid;
    uint32_t seq_number;
    uint32_t n_pdu;
    uint32_t next_ext_hdr_type;
} srsran_up_zig_gtpu_header_encode_info;

typedef struct {
    uint32_t version;
    uint32_t protocol_type;
    uint32_t ext_hdr;
    uint32_t seq_number_present;
    uint32_t n_pdu_present;
    uint32_t message_type;
    uint32_t length;
    uint32_t teid;
    uint32_t seq_number;
    uint32_t n_pdu;
    uint32_t next_ext_hdr_type;
} srsran_up_zig_gtpu_header_info;

uint32_t srsran_up_zig_gtpu_encode_header(const srsran_up_zig_gtpu_header_encode_info* info,
                                          uint8_t* out,
                                          size_t   out_cap);
uint32_t srsran_up_zig_gtpu_decode_header(const uint8_t* bytes, size_t len, srsran_up_zig_gtpu_header_info* out);

/* GTP-U information elements and TEID/error-indication parsing. */
uint32_t srsran_up_zig_gtpu_encode_ie_recovery(uint8_t restart_counter, uint8_t* out, size_t out_cap);
uint32_t srsran_up_zig_gtpu_encode_ie_private_extension(uint16_t extension_identifier,
                                                        const uint8_t* value,
                                                        size_t         value_len,
                                                        uint8_t*       out,
                                                        size_t         out_cap);
/* M13 P23 GTP-U demux effective TEID and drop-warning helpers. */
uint32_t srsran_up_zig_gtpu_demux_read_teid_required(int test_mode);
uint32_t srsran_up_zig_gtpu_demux_effective_teid(int test_mode, uint32_t read_teid, uint32_t test_teid);
uint32_t srsran_up_zig_gtpu_demux_drop_warning(int queue_full, int warn_on_drop);

uint32_t srsran_up_zig_gtpu_read_teid(const uint8_t* bytes, size_t len, uint32_t* out_teid);

typedef struct {
    uint32_t code;
    uint32_t bad_ie_type;
    uint32_t teid_i;
    uint32_t peer_addr_len;
    uint8_t  peer_addr[16];
} srsran_up_zig_gtpu_error_indication;

uint32_t srsran_up_zig_gtpu_decode_error_indication(const uint8_t* bytes,
                                                    size_t         len,
                                                    srsran_up_zig_gtpu_error_indication* out);

/* M7 gateway / CU-UP integration helpers. */
uint32_t srsran_up_zig_gateway_udp_pdu_too_long(uint32_t pdu_len, uint32_t max_len);
uint32_t srsran_up_zig_gateway_udp_segment_limit_reached(uint32_t segment_index, uint32_t max_segments);
uint32_t srsran_up_zig_gateway_udp_burst_limit_exceeded(uint32_t msg_index);
uint32_t srsran_up_zig_gateway_sctp_notif_size_ok(uint32_t payload_size, uint32_t required_size);
uint32_t srsran_up_zig_cu_up_security_update_action(int has_security_info);
uint32_t srsran_up_zig_cu_up_no_ng_ran_action(int has_ng_ran);
uint32_t srsran_up_zig_cu_up_response_success_update(int accumulated, int session_success);
uint32_t srsran_up_zig_cu_up_conn_loss_break_action(int reconnected, int stop_command);
uint32_t srsran_up_zig_cu_up_setup_result_action(int success);

/* M7 NR-U / ROHC helpers. */
uint32_t srsran_up_zig_nru_nof_discard_blocks_valid(uint32_t nof_blocks, uint32_t max_blocks);
uint32_t srsran_up_zig_nru_nof_lost_sn_ranges_valid(uint32_t nof_ranges, uint32_t max_ranges);
uint32_t srsran_up_zig_nru_padding_bytes(uint32_t payload_len);
uint32_t srsran_up_zig_rohc_profile_bitmap_valid(uint32_t bitmap);
uint32_t srsran_up_zig_rohc_profile_is_enabled(uint32_t bitmap, uint32_t profile_index);
uint32_t srsran_up_zig_rohc_profile_set(uint32_t bitmap, uint32_t profile_index, int enable);

/* M11 P4 UP (PDCP/RLC) migration helpers. */
uint32_t srsran_up_zig_pdcp_factory_nof_crypto_workers(uint32_t max_nof_crypto_workers);
uint32_t srsran_up_zig_pdcp_metrics_should_report(int same_report, uint32_t tx_counter, uint32_t rx_counter);
uint32_t srsran_up_zig_pdcp_pdu_dc_mask(void);
uint32_t srsran_up_zig_rlc_mode_class(uint32_t mode);
uint32_t srsran_up_zig_rlc_metrics_should_report(uint32_t lower_counter, uint32_t higher_counter, uint32_t rx_high_counter);
uint32_t srsran_up_zig_rlc_tm_rx_sdu_length(uint32_t pdu_len);
uint32_t srsran_up_zig_rlc_tm_tx_sdu_fits(uint32_t sdu_len, uint32_t grant_len);
uint32_t srsran_up_zig_rlc_tm_tx_sdu_empty(uint32_t buf_len);
uint32_t srsran_up_zig_rlc_am_pdu_empty(uint32_t buf_len);
uint32_t srsran_up_zig_rlc_am_has_payload(uint32_t buf_len, uint32_t header_len);
uint32_t srsran_up_zig_rlc_am_poll_requested(uint32_t poll_bit);
uint32_t srsran_up_zig_rlc_am_status_needed(int status_changed, int status_requested);

#ifdef __cplusplus
}
#endif
