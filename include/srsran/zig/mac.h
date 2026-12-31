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

#ifdef __cplusplus
}
#endif
