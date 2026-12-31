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

#include "apps/units/flexible_o_du/split_7_2/helpers/ru_ofh_config_validator.h"
#include <gtest/gtest.h>

using namespace srsran;

namespace {

ru_ofh_cell_validation_config make_valid_cell_validation_config()
{
  ru_ofh_cell_validation_config cell{};
  cell.scs              = subcarrier_spacing::kHz30;
  cell.nof_antennas_dl  = 1;
  cell.nof_antennas_ul  = 1;
  cell.nof_prach_ports  = 1;
  return cell;
}

bool validate_single_cell(const ru_ofh_unit_config& config, const ru_ofh_cell_validation_config& cell)
{
  return validate_ru_ofh_config(config, span<const ru_ofh_cell_validation_config>(&cell, 1));
}

ru_ofh_unit_config make_valid_config()
{
  ru_ofh_unit_config config;
  config.cells[0].cell.iq_scaling_config = ru_ofh_legacy_scaling_config{};
  return config;
}

} // namespace

TEST(ru_ofh_config_validator_app_test, valid_configuration_passes)
{
  ru_ofh_unit_config                 config = make_valid_config();
  ru_ofh_cell_validation_config       cell   = make_valid_cell_validation_config();
  EXPECT_TRUE(validate_single_cell(config, cell));
}

TEST(ru_ofh_config_validator_app_test, cell_count_mismatch_fails)
{
  ru_ofh_unit_config                 config = make_valid_config();
  ru_ofh_cell_validation_config       cell   = make_valid_cell_validation_config();
  std::vector<ru_ofh_cell_validation_config> cells = {cell, cell};
  EXPECT_FALSE(validate_ru_ofh_config(config, cells));
}

TEST(ru_ofh_config_validator_app_test, timing_window_fails)
{
  ru_ofh_unit_config                 config = make_valid_config();
  ru_ofh_cell_validation_config       cell   = make_valid_cell_validation_config();
  config.cells[0].cell.T1a_max_cp_dl = config.cells[0].cell.T1a_min_cp_dl;
  EXPECT_FALSE(validate_single_cell(config, cell));
}

TEST(ru_ofh_config_validator_app_test, port_count_and_duplicate_fail)
{
  ru_ofh_unit_config                 config = make_valid_config();
  ru_ofh_cell_validation_config       cell   = make_valid_cell_validation_config();
  cell.nof_antennas_dl = 2;
  EXPECT_FALSE(validate_single_cell(config, cell));

  config = make_valid_config();
  cell   = make_valid_cell_validation_config();
  config.cells[0].ru_dl_port_id = {0, 0};
  cell.nof_antennas_dl          = 2;
  EXPECT_FALSE(validate_single_cell(config, cell));
}

TEST(ru_ofh_config_validator_app_test, scaling_fails)
{
  ru_ofh_unit_config                 config = make_valid_config();
  ru_ofh_cell_validation_config       cell   = make_valid_cell_validation_config();
  config.cells[0].cell.iq_scaling_config = ru_ofh_legacy_scaling_config{-1.0F};
  EXPECT_FALSE(validate_single_cell(config, cell));
}
