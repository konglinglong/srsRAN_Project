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

#include "apps/units/flexible_o_du/o_du_high/du_high/du_high_config_validator.h"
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
