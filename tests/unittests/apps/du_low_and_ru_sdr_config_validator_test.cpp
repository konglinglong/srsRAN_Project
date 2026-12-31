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

#include "apps/units/flexible_o_du/o_du_low/du_low_config_translator.h"
#include "apps/units/flexible_o_du/o_du_low/du_low_config.h"
#include "apps/units/flexible_o_du/o_du_low/du_low_config_validator.h"
#include "apps/units/flexible_o_du/o_du_low/o_du_low_unit_factory_config.h"
#include "apps/services/worker_manager/worker_manager_config.h"
#include "srsran/du/du_low/o_du_low_config.h"
#include "apps/units/flexible_o_du/split_8/helpers/ru_sdr_config_validator.h"
#include "srsran/ran/phy_time_unit.h"
#include <gtest/gtest.h>
#include <thread>

using namespace srsran;

namespace {

ru_sdr_cell_validation_config make_valid_ru_sdr_cell()
{
  ru_sdr_cell_validation_config cell{};
  cell.common_scs                = subcarrier_spacing::kHz15;
  cell.prach_format              = prach_format_type::A1;
  cell.preamble_info.cp_length   = phy_time_unit::from_units_of_kappa(16);
  cell.channel_bw_mhz            = bs_channel_bandwidth::MHz20;
  cell.dplx_mode                 = duplex_mode::TDD;
  return cell;
}

ru_sdr_unit_config make_valid_ru_sdr_config()
{
  ru_sdr_unit_config config;
  config.srate_MHz = 23.04;
  return config;
}

bool validate_single_ru_sdr(const ru_sdr_unit_config& config, const ru_sdr_cell_validation_config& cell)
{
  return validate_ru_sdr_config(config, span<const ru_sdr_cell_validation_config>(&cell, 1));
}

du_low_prach_validation_config make_valid_prach_cell()
{
  du_low_prach_validation_config cell{};
  cell.format                = prach_format_type::A1;
  cell.prach_scs             = prach_subcarrier_spacing::kHz30;
  cell.zero_correlation_zone = 0;
  cell.nof_prach_ports       = 1;
  cell.nof_antennas_ul       = 1;
  return cell;
}

bool validate_single_du_low(const du_low_unit_config& config, const du_low_prach_validation_config& cell)
{
  return validate_du_low_config(config, span<const du_low_prach_validation_config>(&cell, 1));
}

} // namespace

TEST(ru_sdr_config_validator_app_test, valid_configuration_passes)
{
  EXPECT_TRUE(validate_single_ru_sdr(make_valid_ru_sdr_config(), make_valid_ru_sdr_cell()));
}

TEST(ru_sdr_config_validator_app_test, cell_affinity_count_mismatch_fails)
{
  ru_sdr_unit_config config = make_valid_ru_sdr_config();
  config.expert_execution_cfg.cell_affinities.push_back({});
  EXPECT_FALSE(validate_single_ru_sdr(config, make_valid_ru_sdr_cell()));
}

TEST(ru_sdr_config_validator_app_test, sampling_rate_must_be_sample_accurate)
{
  ru_sdr_unit_config config = make_valid_ru_sdr_config();
  config.srate_MHz          = 23.045;
  EXPECT_FALSE(validate_single_ru_sdr(config, make_valid_ru_sdr_cell()));
}

TEST(ru_sdr_config_validator_app_test, same_port_rejects_fdd)
{
  ru_sdr_unit_config            config = make_valid_ru_sdr_config();
  ru_sdr_cell_validation_config cell   = make_valid_ru_sdr_cell();
  config.expert_cfg.transmission_mode = "same-port";
  cell.dplx_mode                      = duplex_mode::FDD;
  EXPECT_FALSE(validate_single_ru_sdr(config, cell));
}

TEST(ru_sdr_config_validator_app_test, prach_cp_requires_compatible_sampling_rate)
{
  ru_sdr_unit_config            config = make_valid_ru_sdr_config();
  ru_sdr_cell_validation_config cell   = make_valid_ru_sdr_cell();
  cell.preamble_info.cp_length = phy_time_unit::from_units_of_Tc(1);
  EXPECT_FALSE(validate_single_ru_sdr(config, cell));
}

TEST(ru_sdr_config_validator_app_test, discontinuous_modes_validate_ramping_and_driver)
{
  ru_sdr_unit_config            config = make_valid_ru_sdr_config();
  ru_sdr_cell_validation_config cell   = make_valid_ru_sdr_cell();
  config.expert_cfg.transmission_mode = "discontinuous";
  EXPECT_TRUE(validate_single_ru_sdr(config, cell));

  config.expert_cfg.power_ramping_time_us = 2000.5F;
  EXPECT_FALSE(validate_single_ru_sdr(config, cell));

  config.expert_cfg.power_ramping_time_us = 0.0F;
  config.device_driver                     = "zmq";
  EXPECT_FALSE(validate_single_ru_sdr(config, cell));
}

TEST(ru_sdr_config_validator_app_test, throttling_amplitude_and_bandwidth_are_checked)
{
  ru_sdr_unit_config            config = make_valid_ru_sdr_config();
  ru_sdr_cell_validation_config cell   = make_valid_ru_sdr_cell();

  config.expert_cfg.lphy_dl_throttling = 1.0F;
  EXPECT_FALSE(validate_single_ru_sdr(config, cell));
  config.expert_cfg.lphy_dl_throttling = 0.0F;

  config.amplitude_cfg.gain_backoff_dB = -1.0F;
  EXPECT_FALSE(validate_single_ru_sdr(config, cell));
  config.amplitude_cfg.gain_backoff_dB = 12.0F;

  config.amplitude_cfg.power_ceiling_dBFS = 0.1F;
  EXPECT_FALSE(validate_single_ru_sdr(config, cell));
  config.amplitude_cfg.power_ceiling_dBFS = -0.1F;

  config.srate_MHz = 15.36;
  cell.channel_bw_mhz = bs_channel_bandwidth::MHz20;
  EXPECT_FALSE(validate_single_ru_sdr(config, cell));
}

TEST(du_low_config_validator_app_test, valid_configuration_passes)
{
  EXPECT_TRUE(validate_single_du_low(du_low_unit_config{}, make_valid_prach_cell()));
}

TEST(du_low_config_validator_app_test, iq_dump_port_is_validated)
{
  du_low_unit_config config = du_low_unit_config{};
  config.loggers.phy_rx_symbols_filename = "rx_symbols.bin";
  config.loggers.phy_rx_symbols_port     = 1;
  EXPECT_FALSE(validate_single_du_low(config, make_valid_prach_cell()));
}

TEST(du_low_config_validator_app_test, expert_phy_fields_are_validated)
{
  du_low_unit_config config = du_low_unit_config{};
  config.expert_phy_cfg.pusch_sinr_calc_method = "invalid";
  EXPECT_FALSE(validate_single_du_low(config, make_valid_prach_cell()));

  config = du_low_unit_config{};
  config.expert_phy_cfg.pusch_decoder_max_iterations = 0;
  EXPECT_FALSE(validate_single_du_low(config, make_valid_prach_cell()));
}

TEST(du_low_config_validator_app_test, thread_concurrency_and_processor_type_are_validated)
{
  const unsigned max_concurrency = std::thread::hardware_concurrency();
  du_low_unit_config config      = du_low_unit_config{};
  config.expert_execution_cfg.threads.max_pucch_concurrency = max_concurrency + 1;
  config.expert_execution_cfg.threads.max_pusch_and_srs_concurrency = max_concurrency + 1;
  config.expert_execution_cfg.threads.max_pdsch_concurrency = max_concurrency + 1;
  config.expert_execution_cfg.threads.pdsch_processor_type  = "invalid";
  EXPECT_FALSE(validate_single_du_low(config, make_valid_prach_cell()));
}

TEST(du_low_config_validator_app_test, prach_configuration_is_validated)
{
  du_low_prach_validation_config cell = make_valid_prach_cell();
  cell.zero_correlation_zone          = 1;
  EXPECT_FALSE(validate_single_du_low(du_low_unit_config{}, cell));
}


TEST(du_low_config_translator_app_test, cell_pipeline_math)
{
  du_low_unit_config unit_cfg{};
  unit_cfg.expert_phy_cfg.max_processing_delay_slots = 5;

  o_du_low_unit_config::du_low_config fdd_cell{};
  fdd_cell.bw_rb                 = 51;
  fdd_cell.scs_common            = subcarrier_spacing::kHz30;
  fdd_cell.duplex                = duplex_mode::FDD;
  fdd_cell.freq_range            = frequency_range::FR1;
  fdd_cell.prach_config_index    = 1;
  fdd_cell.max_puschs_per_slot   = 2;
  fdd_cell.pusch_max_nof_layers  = 1;
  fdd_cell.nof_tx_antennas       = 1;
  fdd_cell.nof_rx_antennas       = 1;

  o_du_low_unit_config::du_low_config tdd_cell = fdd_cell;
  tdd_cell.duplex                              = duplex_mode::TDD;
  tdd_cell.tdd_pattern.emplace();
  tdd_cell.tdd_pattern->ref_scs                = subcarrier_spacing::kHz30;
  tdd_cell.tdd_pattern->pattern1.dl_ul_tx_period_nof_slots = 10;
  tdd_cell.tdd_pattern->pattern1.nof_ul_slots              = 3;
  tdd_cell.tdd_pattern->pattern1.nof_ul_symbols            = 0;
  tdd_cell.tdd_pattern->pattern2.emplace();
  tdd_cell.tdd_pattern->pattern2->dl_ul_tx_period_nof_slots = 10;
  tdd_cell.tdd_pattern->pattern2->nof_ul_slots              = 2;
  tdd_cell.tdd_pattern->pattern2->nof_ul_symbols            = 4;

  o_du_low_unit_config::du_low_config cells[] = {fdd_cell, tdd_cell};
  srs_du::o_du_low_config out_cfg{};
  generate_o_du_low_config(out_cfg, unit_cfg, span<const o_du_low_unit_config::du_low_config>(cells));

  ASSERT_EQ(out_cfg.du_low_cfg.cells.size(), 2U);
  const upper_phy_configuration& fdd_phy = out_cfg.du_low_cfg.cells[0].upper_phy_cfg;
  EXPECT_EQ(fdd_phy.rx_buffer_config.expire_timeout_slots, 205U);
  EXPECT_EQ(fdd_phy.rx_buffer_config.nof_buffers, 410U);
  EXPECT_EQ(fdd_phy.rx_buffer_config.nof_codeblocks, 1640U);
  EXPECT_EQ(fdd_phy.nof_dl_rg, 22U);
  EXPECT_EQ(fdd_phy.nof_ul_rg, 20U);
  EXPECT_EQ(fdd_phy.nof_dl_processors, 20U);
  EXPECT_EQ(fdd_phy.nof_prach_buffer, 2U);

  const upper_phy_configuration& tdd_phy = out_cfg.du_low_cfg.cells[1].upper_phy_cfg;
  EXPECT_EQ(tdd_phy.rx_buffer_config.expire_timeout_slots, 205U);
  EXPECT_EQ(tdd_phy.rx_buffer_config.nof_buffers, 132U);
  EXPECT_EQ(tdd_phy.rx_buffer_config.nof_codeblocks, 528U);
  EXPECT_EQ(tdd_phy.nof_dl_rg, 22U);
  EXPECT_EQ(tdd_phy.nof_ul_rg, 20U);
  EXPECT_EQ(tdd_phy.nof_dl_processors, 20U);
  EXPECT_EQ(tdd_phy.nof_prach_buffer, 2U);
}


TEST(du_low_config_translator_app_test, concurrency_override_selection)
{
  du_low_unit_config unit_cfg{};
  unit_cfg.expert_execution_cfg.threads.max_pdsch_concurrency         = 4;
  unit_cfg.expert_execution_cfg.threads.max_pusch_and_srs_concurrency = 3;
  unit_cfg.expert_execution_cfg.threads.max_pucch_concurrency         = 2;
  unit_cfg.hal_config.emplace();
  unit_cfg.hal_config->bbdev_hwacc.emplace();
  hwacc_pdsch_appconfig pdsch_enc{};
  pdsch_enc.nof_hwacc = 2;
  unit_cfg.hal_config->bbdev_hwacc->pdsch_enc = pdsch_enc;
  hwacc_pusch_appconfig pusch_dec{};
  pusch_dec.nof_hwacc = 5;
  unit_cfg.hal_config->bbdev_hwacc->pusch_dec = pusch_dec;

  worker_manager_config wm_cfg{};
  unsigned             dl_antennas[] = {1};
  unsigned             ul_antennas[] = {2};
  fill_du_low_worker_manager_config(wm_cfg,
                                    unit_cfg,
                                    0,
                                    span<const unsigned>(dl_antennas),
                                    span<const unsigned>(ul_antennas));
  ASSERT_TRUE(wm_cfg.du_low_cfg.has_value());
  EXPECT_EQ(wm_cfg.du_low_cfg->max_pdsch_concurrency, 2U);
  EXPECT_EQ(wm_cfg.du_low_cfg->max_pusch_and_srs_concurrency, 5U);
  EXPECT_EQ(wm_cfg.du_low_cfg->max_pucch_concurrency, 2U);
  EXPECT_EQ(wm_cfg.du_low_cfg->cell_nof_dl_antennas.size(), 1U);
  EXPECT_EQ(wm_cfg.du_low_cfg->cell_nof_ul_antennas.size(), 1U);
}
