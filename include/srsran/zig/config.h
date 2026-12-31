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

/// \brief Parses a comma-separated NEA/NIA preference list into algorithm numbers 0..3.
/// Ignores whitespace and lowercases tokens. Zero-initializes out_codes[0..out_cap], maps each token
/// (up to out_cap) to its algorithm number, and returns the number of comma-separated tokens found.
/// Unknown or empty tokens map to 0, matching the C++ default-initialized preference array.
size_t srsran_config_zig_security_algo_list(const char* list,
                                            size_t      len,
                                            int         is_integrity,
                                            uint32_t*   out_codes,
                                            size_t      out_cap);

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


/// \\brief Returns 1 if a non-empty string is present.
int srsran_config_zig_non_empty(const char* data, size_t len);

/// \\brief Returns 1 if configured main_pool nof_threads does not exceed host CPU count.
int srsran_config_zig_nof_threads_valid(int has_value, uint64_t nof_threads, uint32_t host_nof_cpus);

/// \\brief Callbacks used by Zig to clear and repopulate CU-CP supported tracking areas from DU cells.
struct srsran_config_zig_autoderive_tas_api {
  void* ctx;
  size_t (*cell_count)(void* ctx);
  int (*cell_info)(void* ctx, size_t idx, uint32_t* tac, const char** plmn, size_t* plmn_len);
  void (*clear_supported_tas)(void* ctx);
  void (*add_supported_ta)(void* ctx, uint32_t tac, const char* plmn, size_t plmn_len);
};

/// \\brief Autoderives CU-CP supported TAs (PLMN + TAC, SST=1) from DU cell configuration.
void srsran_config_zig_autoderive_supported_tas_from_cells(const struct srsran_config_zig_autoderive_tas_api* api);


#ifdef __cplusplus
}
#endif
