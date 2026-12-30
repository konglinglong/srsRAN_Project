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

/// \brief Validates a comma-separated NEA/NIA preference list.
/// Ignores whitespace, lowercases tokens. On failure copies the offending token (without whitespace, lowercased)
/// into invalid_out and sets invalid_len to its full length.
/// \return 0 valid, 1 invalid algorithm, 2 forbidden NIA0.
int srsran_config_zig_validate_security_algos(const char* list,
                                              size_t      len,
                                              int         is_integrity,
                                              char*       invalid_out,
                                              size_t      invalid_cap,
                                              size_t*     invalid_len);

/// \brief Returns 1 if S-NSSAI and 5QI presence flags form a valid pair.
int srsran_config_zig_f1u_pair_valid(int has_sst, int has_five_qi);

/// \brief Callbacks exposing CU-CP supported TAs and DU cells to Zig PLMN/TAC validation.
struct srsran_config_zig_plmn_tac_api {
  void* ctx;
  int (*no_core)(void* ctx);
  size_t (*supported_ta_count)(void* ctx);
  int (*supported_ta_tac)(void* ctx, size_t ta_idx, uint32_t* tac);
  size_t (*supported_ta_plmn_count)(void* ctx, size_t ta_idx);
  int (*supported_plmn)(void* ctx, size_t ta_idx, size_t plmn_idx, const char** data, size_t* len);
  size_t (*cell_count)(void* ctx);
  int (*cell_info)(void* ctx, size_t cell_idx, uint32_t* tac, const char** plmn, size_t* plmn_len);
};

/// \brief Validates that each DU cell PLMN/TAC appears in CU-CP supported TAs.
/// Preserves existing behavior: no_core returns true; otherwise requires at least one matching cell and checks the
/// first cell; empty cell list returns false.
/// \return 1 valid, 0 invalid.
int srsran_config_zig_validate_plmn_and_tacs(const struct srsran_config_zig_plmn_tac_api* api);

#ifdef __cplusplus
}
#endif
