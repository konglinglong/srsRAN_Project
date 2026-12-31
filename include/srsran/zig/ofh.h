/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#pragma once

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* M10 Open Fronthaul / RU helpers backed by Zig. */

/* Compression packing helpers. Return 1 on success, 0 on invalid arguments. */
int32_t srsran_ofh_zig_pack_bits(uint8_t*       out,
                                 uint32_t       out_len,
                                 const int16_t* samples,
                                 uint32_t       nof_samples,
                                 uint32_t       iq_width);

/* Extracts up to 16 bits in MSB-first order starting at bit offset. Returns -1 on invalid arguments. */
int32_t srsran_ofh_zig_unpack_bits(const uint8_t* data,
                                   uint32_t       data_len,
                                   uint32_t       offset,
                                   uint32_t       length);

/* Returns the BFP exponent for a sample and bit width, or -1 on invalid arguments. */
int32_t srsran_ofh_zig_bfp_determine_exponent(uint32_t sample, uint32_t data_width);

/* BFP per-PRB compression/decompression (O-RAN.WG4.CUS Annex A.1.2/A.1.3). Return 1 on success, 0 on error. */
int32_t srsran_ofh_zig_bfp_compress_prb(uint8_t*       out,
                                        uint32_t       out_len,
                                        const int16_t* input,
                                        uint32_t       input_len,
                                        uint32_t       data_width);
int32_t srsran_ofh_zig_bfp_decompress_prb(uint16_t*      out,
                                          uint32_t       out_len,
                                          const uint8_t* comp_prb,
                                          uint32_t       comp_prb_len,
                                          uint32_t       data_width);

/* No-compression per-PRB compress/decompress (quantize bf16 IQ to data_width bits or expand back). Return 1 on success. */
int32_t srsran_ofh_zig_none_compress(uint8_t*        out,
                                     uint32_t        out_len,
                                     const uint16_t* iq_data,
                                     uint32_t        iq_data_u16_len,
                                     uint32_t        nof_prbs,
                                     uint32_t        data_width,
                                     float           iq_scaling);
int32_t srsran_ofh_zig_none_decompress(uint16_t*      out,
                                       uint32_t       out_len_u16,
                                       const uint8_t* input,
                                       uint32_t       input_len,
                                       uint32_t       nof_prbs,
                                       uint32_t       data_width);

/* Compression factory/selector decision helpers. */
int32_t srsran_ofh_zig_impl_type_class(const uint8_t* name, uint32_t name_len);
int32_t srsran_ofh_zig_compression_impl_select(uint32_t compr_type,
                                               uint32_t impl_class,
                                               int      supports_avx2,
                                               int      supports_avx512,
                                               int      supports_neon);
int32_t srsran_ofh_zig_type_index_valid(uint32_t compr_type, uint32_t nof_types);

/* Control/User plane dynamic compression header encode/decode helpers. */
int32_t srsran_ofh_zig_cplane_dynamic_compr_header(int is_downlink, uint32_t data_width, uint32_t compr_type);
int32_t srsran_ofh_zig_uplane_dynamic_compr_header(uint32_t data_width, uint32_t compr_type);
int32_t srsran_ofh_zig_uplane_compr_header_size(int is_static, uint32_t compr_type);

typedef struct {
    uint32_t data_width;
    uint32_t compr_type;
} srsran_ofh_zig_compr_header_decoded;

/* Returns 0 on success, 1 malformed/reserved type, 2 invalid pointer. */
int32_t srsran_ofh_zig_decode_dynamic_compr_header(uint8_t value, srsran_ofh_zig_compr_header_decoded* out);

/* User-plane section compression-length presence and PRB IQ data byte-size helpers. */
int32_t srsran_ofh_zig_uplane_compr_length_present(uint32_t compr_type);
int32_t srsran_ofh_zig_uplane_prb_iq_data_size(uint32_t data_width, uint32_t compr_type);

/* User-plane builder udCompLen decision and one-PRB length helpers. */
int32_t srsran_ofh_zig_uplane_ud_comp_len_present(int ud_comp_length_support, uint32_t compr_type);
int32_t srsran_ofh_zig_uplane_ud_comp_len(uint32_t data_width);

/* U-plane receiver section clipping helpers. Return 1 write, 0 skip, -1 invalid. */
int32_t srsran_ofh_zig_uplane_rg_section_clip(uint32_t start_prb,
                                                uint32_t section_nof_prbs,
                                                uint32_t du_nof_prbs,
                                                uint32_t* out_nof_prbs_to_write);

int32_t srsran_ofh_zig_prach_section_window(uint32_t prach_nof_res,
                                             uint32_t nof_re_to_prach_data,
                                             uint32_t section_start_prb,
                                             uint32_t section_nof_prbs,
                                             uint32_t* out_start_re,
                                             uint32_t* out_iq_start_re,
                                             uint32_t* out_iq_size_re);

/* OFH receiver packet filtering: filter class, symbol validation, and U-plane section PRB validation. */
int32_t srsran_ofh_zig_uplane_filter_class(uint32_t filter_index);
int32_t srsran_ofh_zig_cplane_symbol_valid(uint32_t start_symbol,
                                            uint32_t cp_start_symbol,
                                            uint32_t cp_nof_symbols);
int32_t srsran_ofh_zig_prach_start_symbol_valid(uint32_t start_symbol,
                                                 uint32_t cp_start_symbol,
                                                 uint32_t cp_nof_symbols,
                                                 int      filter_is_1p25khz,
                                                 int      ignore_prach_start_symbol);

/* Returns 0 valid, 1 invalid start PRB, 2 invalid end PRB, 3 unsupported RB mode,
 * 4 unsupported symbol increment, 5 PRB range outside C-Plane context. */
int32_t srsran_ofh_zig_uplane_section_prb_status(uint32_t start_prb,
                                                  uint32_t nof_prbs,
                                                  int      is_every_rb_used,
                                                  int      use_current_symbol,
                                                  uint32_t cp_prb_start,
                                                  uint32_t cp_nof_prb);

/* OFH Control-Plane scheduling helpers. */
int32_t srsran_ofh_zig_cplane_prach_scs_convert(uint32_t prach_scs);
int32_t srsran_ofh_zig_cplane_prach_frequency_offset(uint32_t prach_start_re,
                                                      uint32_t prach_scs_hz,
                                                      uint32_t scs_khz,
                                                      uint32_t ru_nof_prb);
int32_t srsran_ofh_zig_ecpri_control_seq_id(uint32_t seq_id);

/* OFH transmitter uplink-request PRACH and downlink data-flow helpers. */
int32_t srsran_ofh_zig_prach_cplane_filter_index(uint32_t format, uint32_t preamble_scs);
int32_t srsran_ofh_zig_prach_start_symbol_offset(double cp_length_seconds, double symbol_duration_seconds);
int32_t srsran_ofh_zig_ecpri_data_seq_id(uint32_t seq_id);
int32_t srsran_ofh_zig_uplane_dl_bandwidth_mismatch(uint32_t ru_nof_prbs, uint32_t grid_nof_subc);

/* OFH receiver Ethernet/eCPRI frame filtering helpers. Return 0 accept, positive filter reason, -1 invalid. */
int32_t srsran_ofh_zig_eth_frame_filter_status(const uint8_t* detected_src,
                                                const uint8_t* expected_src,
                                                const uint8_t* detected_dst,
                                                const uint8_t* expected_dst,
                                                uint32_t       detected_eth_type,
                                                uint32_t       expected_eth_type);
int32_t srsran_ofh_zig_ecpri_rx_filter_status(uint32_t       msg_type,
                                               uint32_t       eaxc,
                                               const uint32_t* ul_eaxc,
                                               uint32_t       ul_eaxc_len,
                                               const uint32_t* prach_eaxc,
                                               uint32_t       prach_eaxc_len);

/* OFH realtime timing worker calculations. */
int32_t srsran_ofh_zig_timing_symbol_index(uint64_t fractional_ns, double symbol_duration_ns);
int32_t srsran_ofh_zig_timing_circular_distance(uint32_t cur, uint32_t prev, uint32_t size);
int32_t srsran_ofh_zig_timing_slot_components(uint64_t gps_seconds,
                                               uint32_t fractional_us,
                                               uint32_t slot_duration_us,
                                               uint32_t nof_slots_per_subframe,
                                               uint32_t* out_sfn,
                                               uint32_t* out_subframe,
                                               uint32_t* out_slot_subframe);
/* Poll flags: bit0 backward, bit1 same symbol, bit2 skipped>1, bit3 warn>=3, bit4 warn>=symbols_per_slot. */
int32_t srsran_ofh_zig_timing_poll_flags(int64_t time_delta_ns,
                                          uint32_t delta_symbols,
                                          uint32_t nof_symbols_per_slot);

/* Returns number of bytes for one PRB (fragment calculator definition), or -1 on invalid arguments. */
int32_t srsran_ofh_zig_prb_data_size(uint32_t compr_type, uint32_t data_width);

/* eCPRI packet header construction and decoding. */
int32_t srsran_ofh_zig_ecpri_build_header(uint8_t* out,
                                          uint32_t out_len,
                                          uint32_t msg_type,
                                          uint32_t payload_size,
                                          uint32_t id,
                                          uint32_t seq_id);

typedef struct {
    uint32_t revision;
    uint32_t is_last_packet;
    uint32_t msg_type;
    uint32_t payload_size;
    uint32_t payload_offset;
    uint32_t payload_len;
    uint32_t id;
    uint32_t seq_id;
} srsran_ofh_zig_ecpri_decoded;

/* Returns 0 on success, positive error code on decoding failure. */
int32_t srsran_ofh_zig_ecpri_decode(const uint8_t*                 packet,
                                    uint32_t                       packet_len,
                                    uint32_t                       use_header_payload_size,
                                    srsran_ofh_zig_ecpri_decoded*  out);

/* Ethernet frame header construction and decoding. */
int32_t srsran_ofh_zig_build_eth_header(uint8_t*       out,
                                        uint32_t       out_len,
                                        const uint8_t* dst_mac,
                                        const uint8_t* src_mac,
                                        uint32_t       has_vlan,
                                        uint32_t       tci,
                                        uint32_t       eth_type);

typedef struct {
    uint8_t  dst_mac[6];
    uint8_t  src_mac[6];
    uint32_t eth_type;
    uint32_t payload_offset;
} srsran_ofh_zig_eth_header;

int32_t srsran_ofh_zig_decode_eth_header(const uint8_t*          frame,
                                         uint32_t                frame_len,
                                         srsran_ofh_zig_eth_header* out);

/* Control-Plane message builders. Return number of bytes written, or 0 on error. */
typedef struct {
    uint32_t direction;
    uint32_t filter_index;
    uint32_t sfn;
    uint32_t subframe;
    uint32_t slot_subframe;
    uint32_t start_symbol;
    uint32_t section_id;
    uint32_t prb_start;
    uint32_t nof_prb;
    uint32_t re_mask;
    uint32_t nof_symbols;
    uint32_t compr_hdr;
} srsran_ofh_zig_cplane_type1_params;

int32_t srsran_ofh_zig_cplane_build_type1(uint8_t*                              out,
                                         uint32_t                              out_len,
                                         const srsran_ofh_zig_cplane_type1_params* params);

typedef struct {
    uint32_t direction;
    uint32_t filter_index;
    uint32_t sfn;
    uint32_t subframe;
    uint32_t slot_subframe;
    uint32_t start_symbol;
    uint32_t time_offset;
    uint32_t scs;
    uint32_t section_id;
    uint32_t prb_start;
    uint32_t nof_prb;
    uint32_t re_mask;
    uint32_t nof_symbols;
} srsran_ofh_zig_cplane_type0_params;

int32_t srsran_ofh_zig_cplane_build_type0(uint8_t*                              out,
                                         uint32_t                              out_len,
                                         const srsran_ofh_zig_cplane_type0_params* params);

typedef struct {
    uint32_t direction;
    uint32_t filter_index;
    uint32_t sfn;
    uint32_t subframe;
    uint32_t slot_subframe;
    uint32_t start_symbol;
    uint32_t time_offset;
    uint32_t scs;
    uint32_t fft_size;
    uint32_t cp_length;
    uint32_t compr_hdr;
    uint32_t section_id;
    uint32_t prb_start;
    uint32_t nof_prb;
    uint32_t re_mask;
    uint32_t nof_symbols;
    int32_t  frequency_offset;
} srsran_ofh_zig_cplane_type3_params;

int32_t srsran_ofh_zig_cplane_build_type3(uint8_t*                              out,
                                         uint32_t                              out_len,
                                         const srsran_ofh_zig_cplane_type3_params* params);

/* User-Plane header builder. Returns number of header bytes written, or 0 on error. */
typedef struct {
    uint32_t direction;
    uint32_t sfn;
    uint32_t subframe;
    uint32_t slot_subframe;
    uint32_t symbol_id;
    uint32_t start_prb;
    uint32_t nof_prb;
    uint32_t compr_hdr_len;
    uint8_t  compr_hdr[2];
    uint32_t has_ud_comp_len;
    uint32_t ud_comp_len;
} srsran_ofh_zig_uplane_header_params;

int32_t srsran_ofh_zig_uplane_build_header(uint8_t*                               out,
                                          uint32_t                               out_len,
                                          const srsran_ofh_zig_uplane_header_params* params);

/* User-Plane header/section decoders. Return 0 on success, positive error code otherwise. */
typedef struct {
    uint32_t direction;
    uint32_t filter_index;
    uint32_t version;
    uint32_t symbol_id;
    uint32_t sfn;
    uint32_t subframe;
    uint32_t slot_id;
} srsran_ofh_zig_uplane_decoded_header;

int32_t srsran_ofh_zig_uplane_decode_header(const uint8_t*                     msg,
                                            uint32_t                           msg_len,
                                            uint32_t                           nof_slots_per_subframe,
                                            uint32_t                           nof_symbols,
                                            srsran_ofh_zig_uplane_decoded_header* out);

typedef struct {
    uint32_t section_id;
    uint32_t is_every_rb_used;
    uint32_t use_current_symbol_number;
    uint32_t start_prb;
    uint32_t nof_prbs;
} srsran_ofh_zig_uplane_section_header;

int32_t srsran_ofh_zig_uplane_decode_section_header(const uint8_t*                       msg,
                                                    uint32_t                             msg_len,
                                                    uint32_t                             ru_nof_prbs,
                                                    srsran_ofh_zig_uplane_section_header* out);

int32_t srsran_ofh_zig_uplane_peek_filter_index(const uint8_t* msg,
                                                uint32_t       msg_len,
                                                uint32_t*      out_filter_index);

int32_t srsran_ofh_zig_uplane_peek_slot_symbol(const uint8_t* msg,
                                               uint32_t       msg_len,
                                               uint32_t       nof_symbols,
                                               uint32_t       nof_slots_per_subframe,
                                               uint32_t*      out_sfn,
                                               uint32_t*      out_subframe,
                                               uint32_t*      out_slot_id,
                                               uint32_t*      out_symbol_id);

/* U-Plane fragment size calculations. */
int32_t srsran_ofh_zig_uplane_fragment_next(uint32_t start_prb,
                                            uint32_t nof_prbs,
                                            uint32_t prb_size,
                                            uint32_t frame_size,
                                            uint32_t* next_prb,
                                            uint32_t* fragment_start_prb,
                                            uint32_t* fragment_nof_prbs);

int32_t srsran_ofh_zig_uplane_nof_segments(uint32_t frame_size,
                                           uint32_t nof_prbs,
                                           uint32_t compr_type,
                                           uint32_t data_width,
                                           uint32_t headers_size);

/* eAxC sequence identifier checker state transition. Returns skipped sequence count. */
int32_t srsran_ofh_zig_sequence_id_update(uint8_t* counters,
                                          uint32_t counters_len,
                                          uint8_t* initialized,
                                          uint32_t initialized_len,
                                          uint32_t eaxc,
                                          uint32_t seq_id);

/* Reception window timing classification. Return 0 on time, 1 early, 2 late. */
int32_t srsran_ofh_zig_rx_window_distance(uint32_t lhs, uint32_t rhs, uint32_t wrap);
int32_t srsran_ofh_zig_rx_window_classify(uint32_t ota,
                                          uint32_t msg,
                                          uint32_t wrap,
                                          int32_t  sym_start,
                                          int32_t  sym_end);

/* OFH processing symbols before OTA. */
int32_t srsran_ofh_zig_symbols_before_ota(uint32_t nof_symbols_per_slot,
                                         uint32_t nof_slots_per_subframe,
                                         uint32_t processing_time_us,
                                         uint32_t sym_cp_dl_end,
                                         uint32_t sym_cp_ul_end,
                                         uint32_t sym_up_dl_end);

/* RU OFH configuration validation. Returns 0 valid, 1 invalid compression type,
 * 2 invalid BFP width, 3 invalid eAxC. out_bad_value receives the offending value. */
int32_t srsran_ofh_zig_ru_ofh_validate_sector(const uint32_t* compr_types,
                                               const uint32_t* compr_widths,
                                               uint32_t        nof_compr,
                                               const uint32_t* eaxcs,
                                               uint32_t        nof_eaxcs,
                                               uint32_t*       out_bad_value);

/* M10 RAII HAL note: DPDK backends remain optional third-party C API wrappers. */

#ifdef __cplusplus
}
#endif
