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

#ifdef __cplusplus
}
#endif
