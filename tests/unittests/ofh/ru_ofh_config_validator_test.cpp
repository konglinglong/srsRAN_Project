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

#include "srsran/ofh/ofh_sector_config.h"
#include "srsran/ru/ofh/ru_ofh_configuration.h"
#include <gtest/gtest.h>

using namespace srsran;

namespace {

ru_ofh_configuration make_valid_config()
{
  ofh::sector_configuration sector{};
  sector.ul_compression_params    = {ofh::compression_type::none, 16};
  sector.dl_compression_params    = {ofh::compression_type::BFP, 9};
  sector.prach_compression_params = {ofh::compression_type::none, 16};
  sector.prach_eaxc               = {0, 1};
  sector.ul_eaxc                  = {2, 3};
  sector.dl_eaxc                  = {4, 5};
  ru_ofh_configuration config{};
  config.sector_configs.push_back(sector);
  return config;
}

} // namespace

TEST(ru_ofh_config_validator_test, valid_configuration_passes)
{
  ru_ofh_configuration config = make_valid_config();
  EXPECT_TRUE(is_valid_ru_ofh_config(config));
}

TEST(ru_ofh_config_validator_test, invalid_compression_type_fails)
{
  ru_ofh_configuration config = make_valid_config();
  config.sector_configs.front().ul_compression_params.type = static_cast<ofh::compression_type>(2);
  EXPECT_FALSE(is_valid_ru_ofh_config(config));
}

TEST(ru_ofh_config_validator_test, invalid_bfp_width_fails)
{
  ru_ofh_configuration config = make_valid_config();
  config.sector_configs.front().dl_compression_params = {ofh::compression_type::BFP, 10};
  EXPECT_FALSE(is_valid_ru_ofh_config(config));
}

TEST(ru_ofh_config_validator_test, invalid_eaxc_fails)
{
  ru_ofh_configuration config = make_valid_config();
  config.sector_configs.front().dl_eaxc = {32};
  EXPECT_FALSE(is_valid_ru_ofh_config(config));
}
