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

#include "apps/units/flexible_o_du/split_8/helpers/ru_sdr_config_translator.h"
#include "apps/units/flexible_o_du/split_8/helpers/ru_sdr_config.h"
#include "apps/units/o_cu_up/cu_up/cu_up_unit_config.h"
#include "apps/units/o_cu_up/cu_up/cu_up_unit_config_translators.h"
#include "srsran/cu_up/cu_up_config.h"
#include "srsran/ran/band_helper.h"
#include "srsran/ran/gnb_cu_up_id.h"
#include "srsran/ru/dummy/ru_dummy_configuration.h"
#include "apps/units/flexible_o_du/split_dynamic/dynamic_o_du_translators.h"
#include "apps/units/flexible_o_du/split_7_2/helpers/ru_ofh_config_translator.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(ConfigTranslatorsAppTest, ru_sdr_translation)
{
  ru_sdr_unit_config cfg;
  cfg.device_driver              = "zmq";
  cfg.device_arguments           = "tx_port=tcp://tx0,tx_port=tcp://tx1,rx_port=tcp://rx0,rx_port=tcp://rx1";
  cfg.srate_MHz                  = 61.44;
  cfg.center_freq_offset_Hz      = 1000.0;
  cfg.calibrate_clock_ppm        = 2.0;
  cfg.lo_offset_MHz              = 10.0;
  cfg.tx_gain_dB                 = 50.0;
  cfg.rx_gain_dB                 = 60.0;
  cfg.time_alignment_calibration = 5;
  cfg.metrics_cfg.enable_ru_metrics = true;
  cfg.expert_execution_cfg.threads.execution_profile = lower_phy_thread_profile::triple;

  flexible_o_du_ru_config::cell_config cell{};
  cell.scs             = subcarrier_spacing::kHz30;
  cell.cp              = cyclic_prefix::NORMAL;
  cell.bw              = bs_channel_bandwidth::MHz100;
  cell.nof_rx_antennas = 2;
  cell.nof_tx_antennas = 2;
  cell.dl_arfcn        = 640000;
  cell.ul_arfcn        = 640000;
  cell.freq_range      = frequency_range::FR1;

  std::array<flexible_o_du_ru_config::cell_config, 1> cells = {cell};
  const ru_sdr_configuration out = generate_ru_sdr_config(cfg, span<const flexible_o_du_ru_config::cell_config>(cells), 3);

  EXPECT_TRUE(out.are_metrics_enabled);
  EXPECT_EQ(out.device_driver, "zmq");
  ASSERT_EQ(out.lower_phy_config.size(), 1U);
  const lower_phy_configuration& lp = out.lower_phy_config.front();
  EXPECT_EQ(lp.sector_id, 0U);
  EXPECT_EQ(lp.scs, subcarrier_spacing::kHz30);
  EXPECT_EQ(lp.time_alignment_calibration, 5);
  EXPECT_EQ(lp.max_nof_prach_concurrent_requests, 5U);
  EXPECT_EQ(lp.baseband_rx_buffer_size_policy, lower_phy_baseband_buffer_size_policy::slot);
  const double bandwidth_sc = 12.0 * static_cast<double>(band_helper::get_n_rbs_from_bw(cell.bw, cell.scs, cell.freq_range));
  EXPECT_NEAR(lp.amplitude_config.input_gain_dB,
              -10.0 * std::log10(static_cast<float>(bandwidth_sc)) - cfg.amplitude_cfg.gain_backoff_dB,
              1e-4);
  EXPECT_FLOAT_EQ(lp.amplitude_config.ceiling_dBFS, cfg.amplitude_cfg.power_ceiling_dBFS);
  EXPECT_EQ(lp.amplitude_config.enable_clipping, cfg.amplitude_cfg.enable_clipping);
  EXPECT_FLOAT_EQ(lp.amplitude_config.full_scale_lin, 1.0F);

  ASSERT_EQ(out.radio_cfg.tx_streams.size(), 1U);
  ASSERT_EQ(out.radio_cfg.tx_streams[0].channels.size(), 2U);
  EXPECT_EQ(out.radio_cfg.tx_streams[0].channels[0].args, "tcp://tx0");
  EXPECT_EQ(out.radio_cfg.tx_streams[0].channels[1].args, "tcp://tx1");
  ASSERT_EQ(out.radio_cfg.rx_streams.size(), 1U);
  ASSERT_EQ(out.radio_cfg.rx_streams[0].channels.size(), 2U);
  EXPECT_EQ(out.radio_cfg.rx_streams[0].channels[0].args, "tcp://rx0");
  EXPECT_EQ(out.radio_cfg.rx_streams[0].channels[1].args, "tcp://rx1");
  const double base_tx = band_helper::nr_arfcn_to_freq(cell.dl_arfcn);
  const double exp_tx   = (base_tx + 1000.0) * 1.000002;
  EXPECT_NEAR(out.radio_cfg.tx_streams[0].channels[0].freq.center_frequency_Hz, exp_tx, 1e-3);
  EXPECT_NEAR(out.radio_cfg.tx_streams[0].channels[0].freq.lo_frequency_Hz,
              (base_tx + 10e6 + 1000.0) * 1.000002,
              1e-3);
}

TEST(ConfigTranslatorsAppTest, cu_up_translation)
{
  cu_up_unit_config cfg;
  cfg.gnb_cu_up_id = static_cast<gnb_cu_up_id_t>(7);
  cfg.metrics.cu_up_report_period = 1000;
  cfg.metrics.layers_cfg.enable_e1ap = true;
  cfg.metrics.common_metrics_cfg.enable_log_metrics = false;
  cfg.metrics.layers_cfg.enable_pdcp = true;
  cfg.warn_on_drop = true;
  cfg.test_mode_cfg.enabled = true;

  const srs_cu_up::cu_up_config out = generate_cu_up_config(cfg);
  EXPECT_EQ(out.cu_up_id, cfg.gnb_cu_up_id);
  EXPECT_EQ(out.cu_up_name, "srs_cu_up_7");
  EXPECT_EQ(out.e1ap.metrics_period.count(), 0);

  const auto default_qos = generate_cu_up_qos_config(cfg);
  EXPECT_EQ(default_qos.size(), 24U);
  EXPECT_EQ(default_qos.begin()->first, uint_to_five_qi(1));
  EXPECT_EQ(default_qos.begin()->second.pdcp_custom_cfg.metrics_period.count(), 1000);
  EXPECT_TRUE(default_qos.begin()->second.pdcp_custom_cfg.tx.warn_on_drop);
  EXPECT_TRUE(default_qos.begin()->second.pdcp_custom_cfg.tx.test_mode);

  cfg.qos_cfg.resize(1);
  cfg.qos_cfg[0].five_qi = uint_to_five_qi(9);
  cfg.qos_cfg[0].f1u_cu_up.t_notify = 12;
  cfg.qos_cfg[0].f1u_cu_up.queue_size = 4096;
  cfg.qos_cfg[0].f1u_cu_up.batch_size = 128;
  const auto custom_qos = generate_cu_up_qos_config(cfg);
  ASSERT_EQ(custom_qos.size(), 1U);
  const auto& q = custom_qos.at(uint_to_five_qi(9));
  EXPECT_EQ(q.pdcp_custom_cfg.metrics_period.count(), 1000);
  EXPECT_TRUE(q.pdcp_custom_cfg.tx.warn_on_drop);
  EXPECT_TRUE(q.pdcp_custom_cfg.tx.test_mode);
  EXPECT_TRUE(q.f1u_cfg.warn_on_drop);
  EXPECT_EQ(q.f1u_cfg.dl_t_notif_timer.count(), 12);
  EXPECT_EQ(q.f1u_cfg.queue_size, 4096U);
  EXPECT_EQ(q.f1u_cfg.batch_size, 128U);
}
