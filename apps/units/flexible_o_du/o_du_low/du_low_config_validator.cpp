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

#include "du_low_config_validator.h"
#include "srsran/adt/interval.h"
#include "srsran/phy/upper/channel_processors/prach_detector_phy_validator.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif
#include <thread>

using namespace srsran;

static bool validate_phy_prach_configuration(span<const du_low_prach_validation_config>& prach_cells_config)
{
  for (const auto& prach_cell_cfg : prach_cells_config) {
    error_type<std::string> valid_prach = validate_prach_detector_phy(prach_cell_cfg.format,
                                                                      prach_cell_cfg.prach_scs,
                                                                      prach_cell_cfg.zero_correlation_zone,
                                                                      prach_cell_cfg.nof_prach_ports);
    if (!valid_prach.has_value()) {
      fmt::print("Invalid configuration:\n    {}", valid_prach.error());
      return false;
    }
  }

  return true;
}

#ifdef SRSRAN_USE_ZIG_APPS

bool srsran::validate_du_low_config(const du_low_unit_config&                  config,
                                    span<const du_low_prach_validation_config> prach_cells_config)
{
  srsran_apps_zig_du_low_validate_params params{};
  params.max_pucch_concurrency          = config.expert_execution_cfg.threads.max_pucch_concurrency;
  params.max_pusch_and_srs_concurrency  = config.expert_execution_cfg.threads.max_pusch_and_srs_concurrency;
  params.max_pdsch_concurrency          = config.expert_execution_cfg.threads.max_pdsch_concurrency;
  params.max_concurrency                = std::thread::hardware_concurrency();
  params.pdsch_processor_type           = config.expert_execution_cfg.threads.pdsch_processor_type.data();
  params.pdsch_processor_type_len       = config.expert_execution_cfg.threads.pdsch_processor_type.size();
  params.pusch_sinr_calc_method         = config.expert_phy_cfg.pusch_sinr_calc_method.data();
  params.pusch_sinr_calc_method_len     = config.expert_phy_cfg.pusch_sinr_calc_method.size();
  params.pusch_decoder_max_iterations   = config.expert_phy_cfg.pusch_decoder_max_iterations;
  params.phy_rx_symbols_filename_len    = config.loggers.phy_rx_symbols_filename.size();
  params.has_phy_rx_symbols_port        = config.loggers.phy_rx_symbols_port.has_value() ? 1U : 0U;
  params.phy_rx_symbols_port            = config.loggers.phy_rx_symbols_port.value_or(0);
  params.nof_antennas_ul_first_cell     = prach_cells_config.front().nof_antennas_ul;

  srsran_apps_zig_du_low_validate_result result{};
  if (srsran_apps_zig_validate_du_low_config(&params, &result) == 0) {
    switch (result.code) {
      case 1:
        fmt::print("Requested IQ dump from Rx port {}, valid Rx ports are 0-{}.\n",
                   config.loggers.phy_rx_symbols_port.value(),
                   prach_cells_config.front().nof_antennas_ul - 1);
        return false;
      case 2:
        if ((result.flags & 1U) != 0) {
          fmt::print(
              "Invalid PUSCH SINR calculation method. Valid types are: channel_estimator, post_equalization and "
              "evm.\n");
        }
        if ((result.flags & 2U) != 0) {
          fmt::print("Maximum PUSCH LDPC decoder iterations cannot be zero.\n");
        }
        return false;
      case 3: {
        static const interval<unsigned, true> max_concurrency_range(0, std::thread::hardware_concurrency());
        if ((result.flags & 1U) != 0) {
          fmt::print("Maximum PUCCH concurrency (i.e., {}) must be in range {}.\n",
                     config.expert_execution_cfg.threads.max_pucch_concurrency,
                     max_concurrency_range);
        }
        if ((result.flags & 2U) != 0) {
          fmt::print("Maximum joint PUSCH and SRS concurrency (i.e., {}) must be in range {}.\n",
                     config.expert_execution_cfg.threads.max_pusch_and_srs_concurrency,
                     max_concurrency_range);
        }
        if ((result.flags & 4U) != 0) {
          fmt::print("Invalid PDSCH processor type. Valid types are: auto, generic and flexible.\n");
        }
        if ((result.flags & 8U) != 0) {
          fmt::print("Maximum PDSCH concurrency (i.e., {}) must be in range {}.\n",
                     config.expert_execution_cfg.threads.max_pdsch_concurrency,
                     max_concurrency_range);
        }
        return false;
      }
      default:
        return false;
    }
  }

  if (!validate_phy_prach_configuration(prach_cells_config)) {
    return false;
  }

  return true;
}

#else

static bool validate_upper_phy_threads_appconfig(const du_low_unit_expert_threads_config& config)
{
  static const interval<unsigned, true> max_concurrency_range(0, std::thread::hardware_concurrency());

  bool valid = true;

  if (!max_concurrency_range.contains(config.max_pucch_concurrency)) {
    fmt::print("Maximum PUCCH concurrency (i.e., {}) must be in range {}.\n",
               config.max_pucch_concurrency,
               max_concurrency_range);
    valid = false;
  }

  if (!max_concurrency_range.contains(config.max_pusch_and_srs_concurrency)) {
    fmt::print("Maximum joint PUSCH and SRS concurrency (i.e., {}) must be in range {}.\n",
               config.max_pusch_and_srs_concurrency,
               max_concurrency_range);
    valid = false;
  }

  if ((config.pdsch_processor_type != "auto") && (config.pdsch_processor_type != "flexible") &&
      (config.pdsch_processor_type != "generic")) {
    fmt::print("Invalid PDSCH processor type. Valid types are: auto, generic and flexible.\n");
    valid = false;
  }

  if (!max_concurrency_range.contains(config.max_pdsch_concurrency)) {
    fmt::print("Maximum PDSCH concurrency (i.e., {}) must be in range {}.\n",
               config.max_pdsch_concurrency,
               max_concurrency_range);
    valid = false;
  }

  return valid;
}

static bool validate_expert_execution_unit_config(const du_low_unit_config& config)
{
  return validate_upper_phy_threads_appconfig(config.expert_execution_cfg.threads);
}

/// Validates expert physical layer configuration parameters.
static bool validate_expert_phy_unit_config(const du_low_unit_expert_upper_phy_config& config)
{
  bool valid = true;

  if ((config.pusch_sinr_calc_method != "channel_estimator") &&
      (config.pusch_sinr_calc_method != "post_equalization") && (config.pusch_sinr_calc_method != "evm")) {
    fmt::print(
        "Invalid PUSCH SINR calculation method. Valid types are: channel_estimator, post_equalization and evm.\n");
    valid = false;
  }

  if (config.pusch_decoder_max_iterations == 0) {
    fmt::print("Maximum PUSCH LDPC decoder iterations cannot be zero.\n");
    valid = false;
  }

  return valid;
}

static bool validate_log_options(const du_low_unit_logger_config& config, const du_low_prach_validation_config& cell)
{
  if (!config.phy_rx_symbols_filename.empty() && config.phy_rx_symbols_port.has_value() &&
      (config.phy_rx_symbols_port.value() >= cell.nof_antennas_ul)) {
    fmt::print("Requested IQ dump from Rx port {}, valid Rx ports are 0-{}.\n",
               config.phy_rx_symbols_port.value(),
               cell.nof_antennas_ul - 1);
    return false;
  }

  return true;
}

bool srsran::validate_du_low_config(const du_low_unit_config&                  config,
                                    span<const du_low_prach_validation_config> prach_cells_config)
{
  if (!validate_log_options(config.loggers, prach_cells_config.front())) {
    return false;
  }

  if (!validate_expert_phy_unit_config(config.expert_phy_cfg)) {
    return false;
  }

  if (!validate_expert_execution_unit_config(config)) {
    return false;
  }

  if (!validate_phy_prach_configuration(prach_cells_config)) {
    return false;
  }

  return true;
}

#endif
