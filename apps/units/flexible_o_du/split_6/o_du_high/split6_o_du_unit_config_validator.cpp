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

#include "split6_o_du_unit_config_validator.h"
#include "apps/units/flexible_o_du/o_du_high/o_du_high_unit_config_validator.h"

#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

using namespace srsran;

bool srsran::validate_split6_o_du_unit_config(const split6_o_du_unit_config& config)
{
#ifdef SRSRAN_USE_ZIG_APPS
  const bool high_ok = validate_o_du_high_config(config.odu_high_cfg);
  return srsran_apps_zig_validate_compose1(high_ok ? 1U : 0U) != 0;
#else
  if (!validate_o_du_high_config(config.odu_high_cfg)) {
    return false;
  }

  return true;
#endif
}
