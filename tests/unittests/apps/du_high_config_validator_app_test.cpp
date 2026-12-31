/*
 *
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
 *
 */

#include "apps/units/flexible_o_du/o_du_high/du_high/du_high_config_translators.h"
#include "apps/units/flexible_o_du/o_du_high/du_high/du_high_config_validator.h"
#include "srsran/du/du_high/du_high_configuration.h"
#include "srsran/ran/prach/prach_configuration.h"
#include <gtest/gtest.h>

using namespace srsran;

namespace {

du_high_unit_config make_valid_du_high_config()
{
  du_high_unit_config config = du_high_unit_config{};
  config.cells_cfg[0].cell.prach_cfg.prach_config_index = 0;
  config.cells_cfg[0].cell.prach_cfg.ra_resp_window      = 1;
  return config;
}

du_high_unit_config make_valid_tdd_config()
{
  du_high_unit_config config = make_valid_du_high_config();
  config.cells_cfg[0].cell.band = nr_band::n78;
  config.cells_cfg[0].cell.common_scs = subcarrier_spacing::kHz30;
  config.cells_cfg[0].cell.dl_f_ref_arfcn = 643264;
  config.cells_cfg[0].cell.tdd_ul_dl_cfg = du_high_unit_tdd_ul_dl_config{};
  return config;
}

du_high_unit_rlc_am_config make_valid_du_high_rlc_am()
{
  du_high_unit_rlc_am_config am{};
  am.tx.sn_field_length  = 18;
  am.tx.t_poll_retx      = 45;
  am.tx.max_retx_thresh  = 8;
  am.tx.poll_pdu         = 64;
  am.tx.poll_byte        = 1000;
  am.tx.queue_size       = 4096;
  am.tx.queue_size_bytes = 4096 * 1507;
  am.rx.sn_field_length  = 18;
  am.rx.t_reassembly     = 100;
  am.rx.t_status_prohibit = 0;
  am.rx.max_sn_per_status = 0;
  return am;
}

du_high_unit_qos_config make_valid_du_high_qos()
{
  du_high_unit_qos_config qos{};
  qos.five_qi           = uint_to_five_qi(9);
  qos.rlc.mode          = "am";
  qos.rlc.um.tx.sn_field_length = 12;
  qos.rlc.um.tx.queue_size      = 4096;
  qos.rlc.um.rx.sn_field_length = 12;
  qos.rlc.um.rx.t_reassembly    = 40;
  qos.rlc.am            = make_valid_du_high_rlc_am();
  return qos;
}

} // namespace

TEST(du_high_config_validator_app_test, default_configuration_passes)
{
  EXPECT_TRUE(validate_du_high_config(make_valid_du_high_config()));
}

TEST(du_high_config_validator_app_test, pcap_config_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.pcaps.mac.enabled   = true;
  config.pcaps.mac.type      = "udp";
  config.cells_cfg[0].cell.nof_antennas_dl = 2;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.pcaps.mac.enabled = true;
  config.pcaps.mac.type    = "udp";
  config.cells_cfg[0].cell.nof_antennas_ul = 2;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.pcaps.mac.enabled = true;
  config.pcaps.mac.type    = "dlt";
  config.cells_cfg[0].cell.nof_antennas_dl = 2;
  EXPECT_TRUE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, pdsch_config_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.min_ue_mcs = 20;
  config.cells_cfg[0].cell.pdsch_cfg.max_ue_mcs = 10;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.mcs_table  = pdsch_mcs_table::qam256;
  config.cells_cfg[0].cell.pdsch_cfg.min_ue_mcs = 28;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.rv_sequence = {1};
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.rv_sequence.clear();
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.start_rb = 10;
  config.cells_cfg[0].cell.pdsch_cfg.end_rb   = 10;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.min_rb_size = 10;
  config.cells_cfg[0].cell.pdsch_cfg.max_rb_size = 5;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.start_rb = 1000;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.max_rank = 2;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.max_rank = 0;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.nof_harqs = 32;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdsch_cfg.harq_mode_b = true;
  EXPECT_FALSE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, csi_and_pusch_config_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.cells_cfg[0].cell.csi_cfg.csi_rs_period_msec = 10;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.min_ue_mcs = 20;
  config.cells_cfg[0].cell.pusch_cfg.max_ue_mcs = 10;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.min_ue_mcs = 28;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.rv_sequence = {2};
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.max_rb_size = 5;
  config.cells_cfg[0].cell.pusch_cfg.min_rb_size = 10;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.enable_transform_precoding = true;
  config.cells_cfg[0].cell.pusch_cfg.min_rb_size               = 7;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.start_rb = 10;
  config.cells_cfg[0].cell.pusch_cfg.end_rb   = 10;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.start_rb = 1000;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.min_k2 = config.cells_cfg[0].cell.pucch_cfg.min_k1 + 1;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.nof_harqs = 32;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pusch_cfg.harq_mode_b = true;
  EXPECT_FALSE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, srs_and_ul_common_config_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.cells_cfg[0].cell.srs_cfg.srs_period_ms = 2.5F;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.srs_cfg.nof_symbols = 5;
  config.cells_cfg[0].cell.srs_cfg.max_nof_symbols_per_slot = 2;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.srs_cfg.tx_comb                   = 2;
  config.cells_cfg[0].cell.srs_cfg.cyclic_shift_reuse_factor = 3;
  config.cells_cfg[0].cell.nof_antennas_ul                   = 2;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.ul_common_cfg.max_ul_grants_per_slot = 16;
  config.cells_cfg[0].cell.ul_common_cfg.max_pucchs_per_slot    = 16;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.ul_common_cfg.min_pucch_pusch_prb_distance = 1000;
  EXPECT_FALSE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, srb_config_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.srb_cfg[srb_id_t::srb1].rlc = make_valid_du_high_rlc_am();
  EXPECT_TRUE(validate_du_high_config(config));

  config.srb_cfg[srb_id_t::srb0].rlc = make_valid_du_high_rlc_am();
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.srb_cfg[srb_id_t::srb1].rlc = make_valid_du_high_rlc_am();
  config.srb_cfg[srb_id_t::srb1].rlc.tx.sn_field_length = 16;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.srb_cfg[srb_id_t::srb1].rlc = make_valid_du_high_rlc_am();
  config.srb_cfg[srb_id_t::srb1].rlc.rx.max_sn_per_status = 131072;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.srb_cfg[srb_id_t::srb1].rlc = make_valid_du_high_rlc_am();
  config.srb_cfg[srb_id_t::srb1].rlc.tx.queue_size_bytes = 0;
  EXPECT_TRUE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, qos_rlc_config_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.qos_cfg.push_back(make_valid_du_high_qos());
  EXPECT_TRUE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.qos_cfg.push_back(make_valid_du_high_qos());
  config.qos_cfg[0].rlc.mode = "invalid";
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.qos_cfg.push_back(make_valid_du_high_qos());
  config.qos_cfg[0].rlc.am.tx.queue_size_bytes = 0;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.qos_cfg.push_back(make_valid_du_high_qos());
  config.qos_cfg[0].rlc.am.tx.sn_field_length = 16;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.qos_cfg.push_back(make_valid_du_high_qos());
  config.qos_cfg[0].rlc.am.rx.max_sn_per_status = 131072;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.qos_cfg.push_back(make_valid_du_high_qos());
  config.qos_cfg[0].rlc.mode = "um-bidir";
  EXPECT_TRUE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.qos_cfg.push_back(make_valid_du_high_qos());
  config.qos_cfg[0].rlc.mode = "um-bidir";
  config.qos_cfg[0].rlc.um.tx.sn_field_length = 8;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.qos_cfg.push_back(make_valid_du_high_qos());
  config.qos_cfg[0].rlc.mode = "um-bidir";
  config.qos_cfg[0].rlc.um.rx.t_reassembly = 7;
  EXPECT_FALSE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, tdd_config_validation)
{
  du_high_unit_config config = make_valid_tdd_config();
  EXPECT_TRUE(validate_du_high_config(config));

  config = make_valid_tdd_config();
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.nof_dl_slots = 7;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_tdd_config();
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.nof_ul_slots = 0;
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.nof_dl_slots = 4;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_tdd_config();
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.nof_ul_symbols = 5;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_tdd_config();
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.dl_ul_period_slots = 22;
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.nof_dl_slots = 5;
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.nof_ul_slots = 5;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_tdd_config();
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.nof_dl_slots = 1;
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.nof_ul_slots = 8;
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern1.nof_dl_symbols = 8;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_tdd_config();
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern2 = tdd_ul_dl_pattern_unit_config{};
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern2->dl_ul_period_slots = 3;
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern2->nof_dl_slots = 2;
  config.cells_cfg[0].cell.tdd_ul_dl_cfg->pattern2->nof_ul_slots = 0;
  EXPECT_FALSE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, sib_and_slicing_config_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  du_high_unit_sib_config::si_sched_info_config si{};
  si.sib_mapping_info = {2};
  config.cells_cfg[0].cell.sib_cfg.si_window_len_slots = 321;
  config.cells_cfg[0].cell.sib_cfg.si_sched_info.push_back(si);
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.sib_cfg.si_window_len_slots = 10;
  config.cells_cfg[0].cell.sib_cfg.si_sched_info.push_back(si);
  EXPECT_TRUE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  si.sib_mapping_info = {2, 19};
  config.cells_cfg[0].cell.sib_cfg.si_window_len_slots = 10;
  config.cells_cfg[0].cell.sib_cfg.si_sched_info.push_back(si);
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  si.sib_mapping_info = {16};
  config.cells_cfg[0].cell.sib_cfg.si_sched_info.push_back(si);
  EXPECT_FALSE(validate_du_high_config(config));
  config.cells_cfg[0].cell.sib_cfg.si_sched_info[0].si_window_position = 1;
  EXPECT_TRUE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  si.sib_mapping_info = {2, 2};
  config.cells_cfg[0].cell.sib_cfg.si_window_len_slots = 10;
  config.cells_cfg[0].cell.sib_cfg.si_sched_info.push_back(si);
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.slice_cfg.push_back(du_high_unit_cell_slice_config{});
  config.cells_cfg[0].cell.slice_cfg[0].sst = 1;
  EXPECT_TRUE(validate_du_high_config(config));
  config.cells_cfg[0].cell.slice_cfg[0].sched_cfg.min_prb_policy_ratio = 101;
  EXPECT_FALSE(validate_du_high_config(config));
  config.cells_cfg[0].cell.slice_cfg[0].sched_cfg.min_prb_policy_ratio = 50;
  config.cells_cfg[0].cell.slice_cfg[0].sched_cfg.ded_prb_policy_ratio = 51;
  EXPECT_FALSE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, test_mode_config_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.test_mode_cfg.test_ue.ri = 2;
  config.cells_cfg[0].cell.pdcch_cfg.dedicated.dci_format_0_1_and_1_1 = false;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.test_mode_cfg.test_ue.ri = 2;
  config.cells_cfg[0].cell.nof_antennas_dl = 1;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.test_mode_cfg.test_ue.ri = 2;
  config.cells_cfg[0].cell.nof_antennas_dl = 4;
  config.test_mode_cfg.test_ue.i_1_3 = 1;
  EXPECT_TRUE(validate_du_high_config(config));
  config.test_mode_cfg.test_ue.ri = 1;
  EXPECT_TRUE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, prach_config_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.cells_cfg[0].cell.prach_cfg.cfra_enabled = true;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.prach_cfg.nof_ssb_per_ro = ssb_per_rach_occasions::two;
  config.cells_cfg[0].cell.prach_cfg.total_nof_ra_preambles = 63;
  config.cells_cfg[0].cell.prach_cfg.nof_cb_preambles_per_ssb = 32;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.prach_cfg.ports = {0, 1};
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.nof_antennas_ul = 2;
  config.cells_cfg[0].cell.prach_cfg.ports = {0, 0};
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.nof_antennas_ul = 2;
  config.cells_cfg[0].cell.prach_cfg.ports = {0, 2};
  EXPECT_FALSE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, cell_aggregation_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.cells_cfg[0].cell.sector_id = 16384;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.sector_id = 16383;
  EXPECT_TRUE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.prach_cfg.ra_resp_window = 11;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  du_high_unit_cell_config second_cell = config.cells_cfg[0];
  second_cell.cell.tac = 8;
  config.cells_cfg.push_back(second_cell);
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  second_cell = config.cells_cfg[0];
  second_cell.cell.sector_id = 1;
  config.cells_cfg[0].cell.sector_id = 0;
  config.cells_cfg.push_back(second_cell);
  EXPECT_TRUE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  second_cell = config.cells_cfg[0];
  config.cells_cfg[0].cell.sector_id = 0;
  second_cell.cell.sector_id = 0;
  config.cells_cfg.push_back(second_cell);
  EXPECT_FALSE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, base_cell_arfcn_pdcch_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pci = 1008;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.nof_antennas_dl = 0;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.nof_antennas_ul = 0;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.common_scs = subcarrier_spacing::kHz15;
  config.cells_cfg[0].cell.channel_bw_mhz = bs_channel_bandwidth::MHz60;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.common_scs = subcarrier_spacing::kHz30;
  config.cells_cfg[0].cell.channel_bw_mhz = bs_channel_bandwidth::MHz5;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.band = nr_band::n46;
  config.cells_cfg[0].cell.common_scs = subcarrier_spacing::kHz30;
  config.cells_cfg[0].cell.channel_bw_mhz = bs_channel_bandwidth::MHz10;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.band = nr_band::n78;
  config.cells_cfg[0].cell.common_scs = subcarrier_spacing::kHz30;
  config.cells_cfg[0].cell.dl_f_ref_arfcn = 643264;
  EXPECT_TRUE(validate_du_high_config(config));
  config.cells_cfg[0].cell.dl_f_ref_arfcn = 643263;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdcch_cfg.dedicated.coreset1_rb_start = 1000;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdcch_cfg.dedicated.coreset1_l_crb = 1000;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pdcch_cfg.dedicated.ss2_type =
      search_space_configuration::type_t::common;
  config.cells_cfg[0].cell.pdcch_cfg.dedicated.dci_format_0_1_and_1_1 = true;
  EXPECT_FALSE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, pucch_early_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.cells_cfg[0].cell.csi_cfg.csi_rs_enabled = false;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pucch_cfg.nof_cell_csi_resources = 0;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pucch_cfg.sr_period_msec = 2.5F;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pucch_cfg.sr_period_msec = 3.0F;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pucch_cfg.res_set_size = 100;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pucch_cfg.formats = pucch_formats::f0_and_f2;
  config.cells_cfg[0].cell.pucch_cfg.pucch_resource_common = 3;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pucch_cfg.formats = pucch_formats::f1_and_f2;
  config.cells_cfg[0].cell.pucch_cfg.pucch_resource_common = 2;
  EXPECT_FALSE(validate_du_high_config(config));

  config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pucch_cfg.formats = pucch_formats::f1_and_f2;
  config.cells_cfg[0].cell.pucch_cfg.pucch_resource_common = 3;
  EXPECT_TRUE(validate_du_high_config(config));
}

TEST(du_high_config_validator_app_test, pucch_resource_validation)
{
  du_high_unit_config config = make_valid_du_high_config();
  config.cells_cfg[0].cell.pucch_cfg.res_set_size = 50;
  EXPECT_FALSE(validate_du_high_config(config));
}


TEST(du_high_config_translator_app_test, rlc_am_and_ntn_translation)
{
  du_high_unit_config config = make_valid_tdd_config();
  config.cells_cfg[0].cell.sector_id = 0;
  config.metrics.layers_cfg.enable_rlc = true;
  config.metrics.du_report_period = 500;
  config.srb_cfg[srb_id_t::srb1].rlc = make_valid_du_high_rlc_am();
  config.srb_cfg[srb_id_t::srb1].rlc.rx.max_sn_per_status = 4096;
  config.qos_cfg = {make_valid_du_high_qos()};

  srs_du::du_high_configuration du_cfg{};
  generate_du_high_config(du_cfg, config);

  const rlc_config& srb_rlc = du_cfg.ran.srbs.at(srb_id_t::srb1).rlc;
  EXPECT_EQ(srb_rlc.mode, rlc_mode::am);
  EXPECT_EQ(srb_rlc.am.tx.sn_field_length, rlc_am_sn_size::size18bits);
  EXPECT_EQ(srb_rlc.am.tx.pdcp_sn_len, pdcp_sn_size::size12bits);
  EXPECT_EQ(srb_rlc.am.tx.t_poll_retx, 45);
  EXPECT_EQ(srb_rlc.am.tx.max_retx_thresh, 8U);
  EXPECT_EQ(srb_rlc.am.tx.poll_pdu, 64);
  EXPECT_EQ(srb_rlc.am.tx.poll_byte, 1000);
  EXPECT_EQ(srb_rlc.am.tx.queue_size, 4096U);
  EXPECT_EQ(srb_rlc.am.tx.queue_size_bytes, 4096U * 1507U);
  EXPECT_EQ(srb_rlc.am.rx.sn_field_length, rlc_am_sn_size::size18bits);
  EXPECT_EQ(srb_rlc.am.rx.t_reassembly, 100);
  EXPECT_EQ(srb_rlc.am.rx.t_status_prohibit, 0);
  ASSERT_TRUE(srb_rlc.am.rx.max_sn_per_status.has_value());
  EXPECT_EQ(srb_rlc.am.rx.max_sn_per_status.value(), 4096U);

  const rlc_config& qos_rlc = du_cfg.ran.qos.at(uint_to_five_qi(9)).rlc;
  EXPECT_EQ(qos_rlc.mode, rlc_mode::am);
  EXPECT_EQ(qos_rlc.metrics_period, timer_duration{std::chrono::milliseconds{500}});
  EXPECT_EQ(qos_rlc.am.tx.sn_field_length, rlc_am_sn_size::size18bits);
  EXPECT_FALSE(qos_rlc.am.rx.max_sn_per_status.has_value());
}

TEST(du_high_config_translator_app_test, ntn_t_poll_augmentation)
{
  du_high_unit_config config = make_valid_tdd_config();
  config.cells_cfg[0].cell.sector_id = 0;
  config.cells_cfg[0].cell.ntn_cfg.emplace();
  config.cells_cfg[0].cell.ntn_cfg->cell_specific_koffset = 1001;

  srs_du::du_high_configuration du_cfg{};
  generate_du_high_config(du_cfg, config);
  for (const auto& srb : du_cfg.ran.srbs) {
    EXPECT_GE(srb.second.rlc.am.tx.t_poll_retx, 4000);
  }
}


TEST(du_high_config_translator_app_test, qos_translation)
{
  du_high_unit_config config = make_valid_tdd_config();
  config.cells_cfg[0].cell.sector_id = 0;
  config.warn_on_drop = true;
  config.metrics.layers_cfg.enable_rlc = true;
  config.metrics.du_report_period = 500;

  du_high_unit_qos_config am_qos = make_valid_du_high_qos();
  am_qos.rlc.am.tx.queue_size_bytes = 3333;
  am_qos.f1u_du.t_notify = 11;
  am_qos.f1u_du.ul_buffer_size = 2222;

  du_high_unit_qos_config um_qos{};
  um_qos.five_qi = uint_to_five_qi(5);
  um_qos.rlc.mode = "um-bidir";
  um_qos.rlc.um.tx.sn_field_length = 6;
  um_qos.rlc.um.tx.queue_size = 100;
  um_qos.rlc.um.tx.queue_size_bytes = 200;
  um_qos.rlc.um.rx.sn_field_length = 12;
  um_qos.rlc.um.rx.t_reassembly = 40;
  um_qos.f1u_du.t_notify = 12;
  um_qos.f1u_du.ul_buffer_size = 3333;

  config.qos_cfg = {am_qos, um_qos};
  srs_du::du_high_configuration du_cfg{};
  generate_du_high_config(du_cfg, config);

  const srs_du::du_qos_config& am_out = du_cfg.ran.qos.at(uint_to_five_qi(9));
  EXPECT_EQ(am_out.rlc.mode, rlc_mode::am);
  EXPECT_EQ(am_out.rlc.metrics_period, timer_duration{std::chrono::milliseconds{500}});
  EXPECT_EQ(am_out.rlc.am.tx.sn_field_length, rlc_am_sn_size::size18bits);
  EXPECT_FALSE(am_out.rlc.am.rx.max_sn_per_status.has_value());
  EXPECT_EQ(am_out.f1u.t_notify, 11);
  EXPECT_EQ(am_out.f1u.rlc_queue_bytes_limit, 3333U);
  EXPECT_TRUE(am_out.f1u.warn_on_drop);
  EXPECT_EQ(am_out.f1u.ul_buffer_size, 2222U);

  const srs_du::du_qos_config& um_out = du_cfg.ran.qos.at(uint_to_five_qi(5));
  EXPECT_EQ(um_out.rlc.mode, rlc_mode::um_bidir);
  EXPECT_EQ(um_out.rlc.metrics_period, timer_duration{std::chrono::milliseconds{500}});
  EXPECT_EQ(um_out.rlc.um.tx.sn_field_length, rlc_um_sn_size::size6bits);
  EXPECT_EQ(um_out.rlc.um.tx.queue_size, 100U);
  EXPECT_EQ(um_out.rlc.um.tx.queue_size_bytes, 200U);
  EXPECT_EQ(um_out.rlc.um.rx.sn_field_length, rlc_um_sn_size::size12bits);
  EXPECT_EQ(um_out.rlc.um.rx.t_reassembly, 40);
  EXPECT_EQ(um_out.f1u.t_notify, 12);
  EXPECT_EQ(um_out.f1u.rlc_queue_bytes_limit, 200U);
  EXPECT_TRUE(um_out.f1u.warn_on_drop);
  EXPECT_EQ(um_out.f1u.ul_buffer_size, 3333U);
}

TEST(du_high_config_translator_app_test, pcch_and_slicing_translation)
{
  du_high_unit_config config = make_valid_tdd_config();
  config.cells_cfg[0].cell.sector_id = 0;
  config.cells_cfg[0].cell.paging_cfg.default_paging_cycle = 64;
  config.cells_cfg[0].cell.paging_cfg.nof_pf = pcch_config::nof_pf_per_drx_cycle::halfT;
  config.cells_cfg[0].cell.paging_cfg.pf_offset = 1;
  config.cells_cfg[0].cell.paging_cfg.nof_po_per_pf = 4;

  du_high_unit_cell_slice_config slice{};
  slice.sst = 1;
  slice.sched_cfg.min_prb_policy_ratio = 20;
  slice.sched_cfg.max_prb_policy_ratio = 80;
  slice.sched_cfg.ded_prb_policy_ratio = 10;
  slice.sched_cfg.priority = 5;
  config.cells_cfg[0].cell.slice_cfg = {slice};
  config.cells_cfg[0].cell.scheduler_cfg.policy_cfg.emplace();

  srs_du::du_high_configuration du_cfg{};
  generate_du_high_config(du_cfg, config);
  ASSERT_EQ(du_cfg.ran.cells.size(), 1U);
  const pcch_config& pcch = du_cfg.ran.cells[0].dl_cfg_common.pcch_cfg;
  EXPECT_EQ(pcch.default_paging_cycle, paging_cycle::rf64);
  EXPECT_EQ(pcch.nof_pf, pcch_config::nof_pf_per_drx_cycle::halfT);
  EXPECT_EQ(pcch.paging_frame_offset, 1U);
  EXPECT_EQ(pcch.ns, pcch_config::nof_po_per_pf::four);

  ASSERT_EQ(du_cfg.ran.cells[0].rrm_policy_members.size(), 1U);
  const slice_rrm_policy_config& policy = du_cfg.ran.cells[0].rrm_policy_members[0];
  EXPECT_EQ(policy.rbs.dedicated(), 5U);
  EXPECT_EQ(policy.rbs.min(), 10U);
  EXPECT_EQ(policy.rbs.max(), 40U);
  EXPECT_EQ(policy.priority, 5U);
  EXPECT_EQ(policy.rrc_member.plmn_id, plmn_identity::parse("00101").value());
  EXPECT_EQ(policy.rrc_member.s_nssai.sst, slice_service_type{1});
}

TEST(du_high_config_translator_app_test, srb_translation)
{
  du_high_unit_config default_cfg = make_valid_tdd_config();
  default_cfg.cells_cfg[0].cell.sector_id = 0;
  srs_du::du_high_configuration du_cfg{};
  generate_du_high_config(du_cfg, default_cfg);
  ASSERT_EQ(du_cfg.ran.srbs.size(), 3U);
  const rlc_config& def_srb1 = du_cfg.ran.srbs.at(srb_id_t::srb1).rlc;
  EXPECT_EQ(def_srb1.mode, rlc_mode::am);
  EXPECT_EQ(def_srb1.am.tx.sn_field_length, rlc_am_sn_size::size12bits);
  EXPECT_EQ(def_srb1.am.tx.pdcp_sn_len, pdcp_sn_size::size12bits);
  EXPECT_EQ(def_srb1.am.tx.t_poll_retx, 45);
  EXPECT_EQ(def_srb1.am.tx.max_retx_thresh, 8U);
  EXPECT_EQ(def_srb1.am.tx.poll_pdu, -1);
  EXPECT_EQ(def_srb1.am.tx.poll_byte, -1);
  EXPECT_EQ(def_srb1.am.tx.max_window, 0U);
  EXPECT_EQ(def_srb1.am.tx.queue_size, 32U);
  EXPECT_EQ(def_srb1.am.tx.queue_size_bytes, 64000U);
  EXPECT_EQ(def_srb1.am.rx.sn_field_length, rlc_am_sn_size::size12bits);
  EXPECT_EQ(def_srb1.am.rx.t_reassembly, 35);
  EXPECT_EQ(def_srb1.am.rx.t_status_prohibit, 0);
  EXPECT_FALSE(def_srb1.am.rx.max_sn_per_status.has_value());
  EXPECT_EQ(def_srb1.metrics_period, timer_duration{std::chrono::milliseconds{0}});

  du_high_unit_config custom_cfg = make_valid_tdd_config();
  custom_cfg.cells_cfg[0].cell.sector_id = 0;
  custom_cfg.cells_cfg[0].cell.ntn_cfg.emplace();
  custom_cfg.cells_cfg[0].cell.ntn_cfg->cell_specific_koffset = 1001;
  du_high_unit_rlc_am_config custom_am{};
  custom_am.tx.sn_field_length = 18;
  custom_am.tx.t_poll_retx = 45;
  custom_am.tx.max_retx_thresh = 16;
  custom_am.tx.poll_pdu = 32;
  custom_am.tx.poll_byte = 500;
  custom_am.tx.max_window = 512;
  custom_am.tx.queue_size = 256;
  custom_am.tx.queue_size_bytes = 128000;
  custom_am.rx.sn_field_length = 18;
  custom_am.rx.t_reassembly = 50;
  custom_am.rx.t_status_prohibit = 10;
  custom_am.rx.max_sn_per_status = 1234;
  custom_cfg.srb_cfg[srb_id_t::srb2].rlc = custom_am;

  srs_du::du_high_configuration custom_out{};
  generate_du_high_config(custom_out, custom_cfg);
  const rlc_config& custom_srb2 = custom_out.ran.srbs.at(srb_id_t::srb2).rlc;
  EXPECT_EQ(custom_srb2.mode, rlc_mode::am);
  EXPECT_EQ(custom_srb2.am.tx.sn_field_length, rlc_am_sn_size::size18bits);
  EXPECT_EQ(custom_srb2.am.tx.pdcp_sn_len, pdcp_sn_size::size12bits);
  EXPECT_EQ(custom_srb2.am.tx.t_poll_retx, 4000);
  EXPECT_EQ(custom_srb2.am.tx.max_retx_thresh, 16U);
  EXPECT_EQ(custom_srb2.am.tx.poll_pdu, 32);
  EXPECT_EQ(custom_srb2.am.tx.poll_byte, 500);
  EXPECT_EQ(custom_srb2.am.tx.max_window, 512U);
  EXPECT_EQ(custom_srb2.am.tx.queue_size, 256U);
  EXPECT_EQ(custom_srb2.am.tx.queue_size_bytes, 128000U);
  EXPECT_EQ(custom_srb2.am.rx.sn_field_length, rlc_am_sn_size::size18bits);
  EXPECT_EQ(custom_srb2.am.rx.t_reassembly, 50);
  EXPECT_EQ(custom_srb2.am.rx.t_status_prohibit, 10);
  ASSERT_TRUE(custom_srb2.am.rx.max_sn_per_status.has_value());
  EXPECT_EQ(custom_srb2.am.rx.max_sn_per_status.value(), 1234U);
  EXPECT_EQ(custom_out.ran.srbs.at(srb_id_t::srb1).rlc.am.tx.t_poll_retx, 4000);
}
