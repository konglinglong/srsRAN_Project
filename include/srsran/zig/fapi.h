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

/// \brief Cross-language ABI struct carrying scalar fields of a DL SSB PDU for validation.
struct srsran_fapi_zig_dl_ssb_fields {
  uint32_t phys_cell_id;
  uint32_t beta_pss_profile_nr;
  uint32_t ssb_block_index;
  uint32_t ssb_subcarrier_offset;
  uint32_t ssb_offset_point_a;
  uint32_t bch_payload_is_phy_full;
  uint32_t dmrs_type_a_position;
  uint32_t case_type;
  uint32_t scs;
  uint32_t l_max;
};

/// \brief Cross-language ABI struct for FAPI SFN/slot metadata.
struct srsran_fapi_zig_slot_info {
  uint16_t sfn;
  uint16_t slot;
};

/// \brief Failure bit masks returned by srsran_fapi_zig_validate_dl_ssb.
enum {
  SRSRAN_FAPI_ZIG_SSB_ERR_PCI       = 1u << 0,
  SRSRAN_FAPI_ZIG_SSB_ERR_BETA_PSS  = 1u << 1,
  SRSRAN_FAPI_ZIG_SSB_ERR_BLOCK_IDX = 1u << 2,
  SRSRAN_FAPI_ZIG_SSB_ERR_K_SSB     = 1u << 3,
  SRSRAN_FAPI_ZIG_SSB_ERR_OFFSET_A  = 1u << 4,
  SRSRAN_FAPI_ZIG_SSB_ERR_DMRS_POS  = 1u << 5,
  SRSRAN_FAPI_ZIG_SSB_ERR_CASE      = 1u << 6,
  SRSRAN_FAPI_ZIG_SSB_ERR_SCS       = 1u << 7,
  SRSRAN_FAPI_ZIG_SSB_ERR_L_MAX     = 1u << 8
};

/// \brief Returns a mask of failed validation fields (0 if valid).
uint32_t srsran_fapi_zig_validate_dl_ssb(const struct srsran_fapi_zig_dl_ssb_fields* fields);

int srsran_fapi_zig_sfn_valid(uint32_t sfn);
int srsran_fapi_zig_slot_valid(uint32_t slot);

#ifdef __cplusplus
}
#endif
