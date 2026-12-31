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

#include "srsran/ofh/ofh_constants.h"
#include "srsran/ru/ofh/ru_ofh_configuration.h"
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/support/srsran_assert.h"
#include "srsran/zig/ofh.h"
#include <array>
#endif

using namespace srsran;

#ifndef SRSRAN_USE_ZIG_OFH
static bool check_compression_params(const ofh::ru_compression_params& params)
{
  if (!(params.type == ofh::compression_type::none) && !(params.type == ofh::compression_type::BFP)) {
    fmt::println("Compression method '{}' is not supported. Valid values are [none,bfp]", to_string(params.type));
    return false;
  }

  if (params.type == ofh::compression_type::BFP && !(params.data_width == 8) && !(params.data_width == 9) &&
      !(params.data_width == 12) && !(params.data_width == 14) && !(params.data_width == 16)) {
    fmt::println("BFP compression bit width '{}' is not supported. Valid values are [8,9,12,14,16]", params.data_width);

    return false;
  }

  return true;
}

static bool check_eaxc_id(unsigned eaxc)
{
  bool result = eaxc < ofh::MAX_SUPPORTED_EAXC_ID_VALUE;
  if (!result) {
    fmt::println(
        "Configured eAxC id '{}' is out of range. Valid range is [0-{}]", eaxc, ofh::MAX_SUPPORTED_EAXC_ID_VALUE - 1U);
  }

  return result;
}

static bool check_eaxcs_id(const ofh::sector_configuration& config)
{
  // Check PRACH eAxC.
  for (auto eaxc : config.prach_eaxc) {
    if (!check_eaxc_id(eaxc)) {
      return false;
    }
  }

  // Check uplink eAxCs.
  for (auto eaxc : config.ul_eaxc) {
    if (!check_eaxc_id(eaxc)) {
      return false;
    }
  }

  // Check downlink eAxCs.
  for (auto eaxc : config.dl_eaxc) {
    if (!check_eaxc_id(eaxc)) {
      return false;
    }
  }

  return true;
}
#endif

bool srsran::is_valid_ru_ofh_config(const ru_ofh_configuration& config)
{
#ifdef SRSRAN_USE_ZIG_OFH
  for (const auto& sector : config.sector_configs) {
    const uint32_t compr_types[3] = {ofh::to_value(sector.ul_compression_params.type),
                                     ofh::to_value(sector.dl_compression_params.type),
                                     ofh::to_value(sector.prach_compression_params.type)};
    const uint32_t compr_widths[3] = {sector.ul_compression_params.data_width,
                                      sector.dl_compression_params.data_width,
                                      sector.prach_compression_params.data_width};
    std::array<uint32_t, 3 * ofh::MAX_NOF_SUPPORTED_EAXC> eaxcs{};
    unsigned                                              nof_eaxcs = 0;
    auto append = [&eaxcs, &nof_eaxcs](const auto& list) {
      for (auto eaxc : list) {
        srsran_assert(nof_eaxcs < eaxcs.size(), "Too many eAxC identifiers");
        eaxcs[nof_eaxcs++] = eaxc;
      }
    };
    append(sector.prach_eaxc);
    append(sector.ul_eaxc);
    append(sector.dl_eaxc);

    uint32_t bad_value = 0;
    int32_t  status = srsran_ofh_zig_ru_ofh_validate_sector(
        compr_types, compr_widths, 3, eaxcs.data(), nof_eaxcs, &bad_value);
    if (status == 1) {
      fmt::println("Compression method '{}' is not supported. Valid values are [none,bfp]",
                   to_string(static_cast<ofh::compression_type>(bad_value)));
      return false;
    }
    if (status == 2) {
      fmt::println("BFP compression bit width '{}' is not supported. Valid values are [8,9,12,14,16]", bad_value);
      return false;
    }
    if (status == 3) {
      fmt::println("Configured eAxC id '{}' is out of range. Valid range is [0-{}]",
                   bad_value,
                   ofh::MAX_SUPPORTED_EAXC_ID_VALUE - 1U);
      return false;
    }
    srsran_assert(status == 0, "Invalid arguments passed to Zig RU OFH validator");
  }
  return true;
#else
  for (const auto& sector : config.sector_configs) {
    if (!check_compression_params(sector.ul_compression_params)) {
      return false;
    }

    if (!check_compression_params(sector.dl_compression_params)) {
      return false;
    }

    if (!check_compression_params(sector.prach_compression_params)) {
      return false;
    }

    if (!check_eaxcs_id(sector)) {
      return false;
    }
  }

  return true;
#endif
}
