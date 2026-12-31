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

#include "cu_up_unit_config_validator.h"
#include "cu_up_unit_config.h"
#include "srsran/adt/span.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#include <vector>
#endif

using namespace srsran;

#ifdef SRSRAN_USE_ZIG_APPS

bool srsran::validate_cu_up_unit_config(const cu_up_unit_config& config, bool tracing_enabled)
{
  std::vector<srsran_apps_zig_cu_up_qos_params> qos(config.qos_cfg.size());
  for (unsigned i = 0, e = config.qos_cfg.size(); i != e; ++i) {
    qos[i].five_qi  = five_qi_to_uint(config.qos_cfg[i].five_qi);
    qos[i].mode     = config.qos_cfg[i].mode.data();
    qos[i].mode_len = static_cast<uint32_t>(config.qos_cfg[i].mode.size());
  }

  srsran_apps_zig_cu_up_validate_params params{};
  params.qos                   = qos.empty() ? nullptr : qos.data();
  params.nof_qos               = static_cast<uint32_t>(qos.size());
  params.cu_up_trace_enabled   = config.trace_cfg.cu_up_enable ? 1U : 0U;
  params.tracing_enabled       = tracing_enabled ? 1U : 0U;
  params.attach_detach_period_ms = config.test_mode_cfg.attach_detach_period.count();
  params.reestablish_period_ms   = config.test_mode_cfg.reestablish_period.count();

  srsran_apps_zig_cu_up_validate_result result{};
  if (srsran_apps_zig_validate_cu_up_config(&params, &result) != 0) {
    return true;
  }

  switch (result.code) {
    case 1: {
      const auto& qos_cfg = config.qos_cfg[result.qos_index];
      fmt::println("RLC mode is neither \"am\" or \"um-bidir\". {} mode={}", qos_cfg.five_qi, qos_cfg.mode);
      return false;
    }
    case 2:
      fmt::println("Tracing requested for CU-UP executors, but tracing is disabled");
      return false;
    case 3:
      fmt::println("Cannot run attach-detach tests simultaniously with re-establish tests");
      return false;
    default:
      return false;
  }
}

#else

/// Validates the given QoS configuration. Returns true on success, otherwise false.
static bool validate_qos_appconfig(span<const cu_up_unit_qos_config> config)
{
  for (const auto& qos : config) {
    if (qos.mode != "am" && qos.mode != "um-bidir") {
      fmt::println("RLC mode is neither \"am\" or \"um-bidir\". {} mode={}", qos.five_qi, qos.mode);
      return false;
    }
  }
  return true;
}

static bool validate_cu_up_trace_appconfig(const cu_up_unit_trace_config& exec_cfg, bool tracing_enabled)
{
  if (exec_cfg.cu_up_enable && !tracing_enabled) {
    fmt::println("Tracing requested for CU-UP executors, but tracing is disabled");
    return false;
  }
  return true;
}

static bool validate_cu_up_test_mode_appconfig(const cu_up_unit_test_mode_config& config)
{
  if (config.attach_detach_period.count() != 0 && config.reestablish_period.count() != 0) {
    fmt::println("Cannot run attach-detach tests simultaniously with re-establish tests");
    return false;
  }
  return true;
}

bool srsran::validate_cu_up_unit_config(const cu_up_unit_config& config, bool tracing_enabled)
{
  if (!validate_qos_appconfig(config.qos_cfg)) {
    return false;
  }

  if (!validate_cu_up_trace_appconfig(config.trace_cfg, tracing_enabled)) {
    return false;
  }

  if (!validate_cu_up_test_mode_appconfig(config.test_mode_cfg)) {
    return false;
  }

  return true;
}

#endif
