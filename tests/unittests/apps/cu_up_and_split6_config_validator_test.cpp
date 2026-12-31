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

#include "apps/units/flexible_o_du/split_6/o_du_low/split6_o_du_low_unit_config_validator.h"
#include "apps/units/o_cu_up/cu_up/cu_up_unit_config_validator.h"
#include <chrono>
#include <gtest/gtest.h>

using namespace srsran;

TEST(cu_up_config_validator_app_test, valid_configuration_passes)
{
  EXPECT_TRUE(validate_cu_up_unit_config(cu_up_unit_config{}, false));
}

TEST(cu_up_config_validator_app_test, qos_rlc_mode_is_validated)
{
  cu_up_unit_config  config = cu_up_unit_config{};
  cu_up_unit_qos_config qos{};
  qos.mode = "invalid";
  config.qos_cfg.push_back(qos);
  EXPECT_FALSE(validate_cu_up_unit_config(config, false));

  config.qos_cfg[0].mode = "am";
  EXPECT_TRUE(validate_cu_up_unit_config(config, false));

  config.qos_cfg[0].mode = "um-bidir";
  EXPECT_TRUE(validate_cu_up_unit_config(config, false));
}

TEST(cu_up_config_validator_app_test, tracing_requires_tracing_enabled)
{
  cu_up_unit_config config = cu_up_unit_config{};
  config.trace_cfg.cu_up_enable = true;
  EXPECT_FALSE(validate_cu_up_unit_config(config, false));
  EXPECT_TRUE(validate_cu_up_unit_config(config, true));
}

TEST(cu_up_config_validator_app_test, test_mode_periods_are_mutually_exclusive)
{
  cu_up_unit_config config = cu_up_unit_config{};
  config.test_mode_cfg.attach_detach_period = std::chrono::milliseconds{100};
  EXPECT_TRUE(validate_cu_up_unit_config(config, false));

  config.test_mode_cfg.reestablish_period = std::chrono::milliseconds{100};
  EXPECT_FALSE(validate_cu_up_unit_config(config, false));
}

TEST(split6_o_du_low_config_validator_app_test, sdr_zmq_driver_is_rejected)
{
  split6_o_du_low_unit_config config;
  EXPECT_TRUE(validate_split6_o_du_low_unit_config(config));

  std::get<ru_sdr_unit_config>(config.ru_cfg).device_driver = "zmq";
  EXPECT_FALSE(validate_split6_o_du_low_unit_config(config));

  config.ru_cfg = ru_ofh_unit_parsed_config{};
  EXPECT_TRUE(validate_split6_o_du_low_unit_config(config));
}
