/*
 * Copyright 2021-2026 Software Radio Systems Limited
 *
 * This file is part of srsRAN.
 *
 * srsRAN is free software: you can redistribute it and/or modify
 * it under the terms of the GNU Affero General Public License as
 * published by the Free Software Foundation, either version 3 of
 * the License, or (at your option) any later version.
 *
 * srsRAN is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU Affero General Public License for more details.
 *
 * A copy of the GNU Affero General Public License can be found in
 * the LICENSE file in the top-level directory of this distribution
 * and at http://www.gnu.org/licenses/.
 */

#include "srsran/zig/mac.h"
#include "srsran/zig/ran.h"
#include "srsran/zig/apps.h"

#include <cstddef>
#include <cstdint>

#define SRSRAN_ABI_SIZE(type, expected) static_assert(sizeof(type) == (expected), #type " size")
#define SRSRAN_ABI_OFF(type, field, expected) \
  static_assert(offsetof(type, field) == (expected), #type "." #field " offset")

/* MAC C ABI structs mirrored by extern structs in zig/mac. */
SRSRAN_ABI_SIZE(struct srsran_mac_zig_mac_ul_subpdu_parse, 24);
SRSRAN_ABI_OFF(struct srsran_mac_zig_mac_ul_subpdu_parse, lcid, 0);
SRSRAN_ABI_OFF(struct srsran_mac_zig_mac_ul_subpdu_parse, header_length, 4);
SRSRAN_ABI_OFF(struct srsran_mac_zig_mac_ul_subpdu_parse, payload_offset, 8);
SRSRAN_ABI_OFF(struct srsran_mac_zig_mac_ul_subpdu_parse, payload_length, 12);
SRSRAN_ABI_OFF(struct srsran_mac_zig_mac_ul_subpdu_parse, total_length, 16);
SRSRAN_ABI_OFF(struct srsran_mac_zig_mac_ul_subpdu_parse, f_bit, 20);

SRSRAN_ABI_SIZE(struct srsran_mac_zig_mac_dl_sdu_encoder_plan, 16);
SRSRAN_ABI_OFF(struct srsran_mac_zig_mac_dl_sdu_encoder_plan, subheader_len, 4);
SRSRAN_ABI_OFF(struct srsran_mac_zig_mac_dl_sdu_encoder_plan, max_sdu_size, 8);
SRSRAN_ABI_OFF(struct srsran_mac_zig_mac_dl_sdu_encoder_plan, payload_offset, 12);

SRSRAN_ABI_SIZE(struct srsran_mac_zig_rar_ul_grant, 36);
SRSRAN_ABI_OFF(struct srsran_mac_zig_rar_ul_grant, tpc, 24);
SRSRAN_ABI_OFF(struct srsran_mac_zig_rar_ul_grant, freq_hop_flag, 32);

SRSRAN_ABI_SIZE(struct srsran_mac_zig_pucch_default_resource_info, 24);
SRSRAN_ABI_OFF(struct srsran_mac_zig_pucch_default_resource_info, cs_indexes, 16);
SRSRAN_ABI_OFF(struct srsran_mac_zig_pucch_default_resource_info, nof_cs, 20);

SRSRAN_ABI_SIZE(struct srsran_mac_zig_prbs_tbs, 8);
SRSRAN_ABI_OFF(struct srsran_mac_zig_prbs_tbs, tbs_bytes, 4);

/* RAN C ABI structs mirrored by extern structs in zig/ran. */
SRSRAN_ABI_SIZE(struct srsran_ran_zig_qos_mapping, 24);
SRSRAN_ABI_OFF(struct srsran_ran_zig_qos_mapping, priority, 4);
SRSRAN_ABI_OFF(struct srsran_ran_zig_qos_mapping, packet_delay_budget_ms, 8);
SRSRAN_ABI_OFF(struct srsran_ran_zig_qos_mapping, average_window_ms, 16);
SRSRAN_ABI_OFF(struct srsran_ran_zig_qos_mapping, max_data_burst_volume, 22);

SRSRAN_ABI_SIZE(struct srsran_ran_zig_ulsch_result, 36);
SRSRAN_ABI_OFF(struct srsran_ran_zig_ulsch_result, nof_dc_overlap_bits, 32);

SRSRAN_ABI_SIZE(struct srsran_ran_zig_tdd_config, 44);
SRSRAN_ABI_OFF(struct srsran_ran_zig_tdd_config, has_p2, 20);
SRSRAN_ABI_OFF(struct srsran_ran_zig_tdd_config, p2_ul_symbols, 40);

SRSRAN_ABI_SIZE(struct srsran_ran_zig_dci_field, 12);
SRSRAN_ABI_OFF(struct srsran_ran_zig_dci_field, present, 8);


/* App configuration batch C ABI structs mirrored by extern structs in zig/apps. */
SRSRAN_ABI_SIZE(srsran_apps_zig_str_span, 8);
SRSRAN_ABI_OFF(srsran_apps_zig_str_span, len, 4);
SRSRAN_ABI_SIZE(srsran_apps_zig_ru_sdr_lower_phy_params, 36);
SRSRAN_ABI_OFF(srsran_apps_zig_ru_sdr_lower_phy_params, gain_backoff_db, 24);
SRSRAN_ABI_OFF(srsran_apps_zig_ru_sdr_lower_phy_params, enable_clipping, 32);
SRSRAN_ABI_SIZE(srsran_apps_zig_ru_sdr_lower_phy_result, 28);
SRSRAN_ABI_OFF(srsran_apps_zig_ru_sdr_lower_phy_result, full_scale_lin, 24);
SRSRAN_ABI_SIZE(srsran_apps_zig_ru_sdr_radio_freq_params, 40);
SRSRAN_ABI_OFF(srsran_apps_zig_ru_sdr_radio_freq_params, calibrate_clock_ppm, 32);
SRSRAN_ABI_SIZE(srsran_apps_zig_ru_sdr_radio_freq_result, 40);
SRSRAN_ABI_OFF(srsran_apps_zig_ru_sdr_radio_freq_result, lo_offset_normal, 32);
SRSRAN_ABI_SIZE(srsran_apps_zig_cu_up_qos_input, 16);
SRSRAN_ABI_OFF(srsran_apps_zig_cu_up_qos_input, t_notify_ms, 4);
SRSRAN_ABI_SIZE(srsran_apps_zig_cu_up_qos_output, 28);
SRSRAN_ABI_OFF(srsran_apps_zig_cu_up_qos_output, dl_t_notif_timer_ms, 16);
SRSRAN_ABI_OFF(srsran_apps_zig_cu_up_qos_output, batch_size, 24);
SRSRAN_ABI_SIZE(srsran_apps_zig_e2_config_flags_result, 16);
SRSRAN_ABI_OFF(srsran_apps_zig_e2_config_flags_result, pcap_e2ap_enabled, 12);
SRSRAN_ABI_SIZE(srsran_apps_zig_ru_dummy_config_result, 24);
SRSRAN_ABI_OFF(srsran_apps_zig_ru_dummy_config_result, time_scaling, 20);

SRSRAN_ABI_SIZE(srsran_apps_zig_worker_main_pool_config_result, 16);
SRSRAN_ABI_OFF(srsran_apps_zig_worker_main_pool_config_result, nof_main_pool_threads, 4);
SRSRAN_ABI_OFF(srsran_apps_zig_worker_main_pool_config_result, main_pool_backoff_period_us, 12);
SRSRAN_ABI_SIZE(srsran_ran_zig_prach_validation_info_result, 24);
SRSRAN_ABI_OFF(srsran_ran_zig_prach_validation_info_result, preamble_scs, 4);
SRSRAN_ABI_OFF(srsran_ran_zig_prach_validation_info_result, support_restricted_sets, 20);

SRSRAN_ABI_SIZE(srsran_mac_zig_mac_cell_group_params, 32);
SRSRAN_ABI_OFF(srsran_mac_zig_mac_cell_group_params, phr_prohibit_timer, 28);
SRSRAN_ABI_SIZE(srsran_mac_zig_mac_cell_group_defaults, 76);
SRSRAN_ABI_OFF(srsran_mac_zig_mac_cell_group_defaults, phr_mode, 60);
SRSRAN_ABI_SIZE(srsran_mac_zig_pdsch_config_defaults_result, 20);
SRSRAN_ABI_OFF(srsran_mac_zig_pdsch_config_defaults_result, max_nof_cws_scheduled_by_dci, 16);

SRSRAN_ABI_SIZE(srsran_mac_zig_latency_update, 40);
SRSRAN_ABI_OFF(srsran_mac_zig_latency_update, min_ns, 8);
SRSRAN_ABI_OFF(srsran_mac_zig_latency_update, update_max_slot, 32);
SRSRAN_ABI_SIZE(srsran_mac_zig_latency_report_result, 32);
SRSRAN_ABI_OFF(srsran_mac_zig_latency_report_result, average_ns, 8);

#undef SRSRAN_ABI_SIZE
#undef SRSRAN_ABI_OFF

int main()
{
  return 0;
}
