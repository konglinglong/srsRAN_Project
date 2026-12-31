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

#include "cu_up_appconfig_validator.h"
#include "apps/helpers/f1u/f1u_appconfig_validator.h"
#include "apps/helpers/logger/logger_appconfig_validator.h"
#include "apps/services/worker_manager/worker_manager_appconfig_validator.h"
#include "cu_up_appconfig.h"

#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

using namespace srsran;

bool srsran::validate_cu_up_appconfig(const cu_up_appconfig& config)
{
#ifdef SRSRAN_USE_ZIG_APPS
  const bool logger_ok = validate_logger_appconfig(config.log_cfg);
  const bool expert_ok = logger_ok && validate_expert_execution_appconfig(config.expert_execution_cfg);
  const bool f1u_ok    = expert_ok && validate_f1u_sockets_appconfig(config.f1u_cfg);
  return srsran_apps_zig_validate_compose3(logger_ok ? 1U : 0U, expert_ok ? 1U : 0U, f1u_ok ? 1U : 0U) != 0;
#else
  if (!validate_logger_appconfig(config.log_cfg)) {
    return false;
  }

  if (!validate_expert_execution_appconfig(config.expert_execution_cfg)) {
    return false;
  }

  if (!validate_f1u_sockets_appconfig(config.f1u_cfg)) {
    return false;
  }

  return true;
#endif
}
