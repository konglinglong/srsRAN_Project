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

#pragma once

#include "logger_appconfig.h"
#ifdef SRSRAN_USE_ZIG_CONFIG
#include "srsran/zig/config.h"
#endif

namespace srsran {

struct logger_appconfig;

/// Validates the given logger application configuration. Returns true on success, false otherwise.
inline bool validate_logger_appconfig(const logger_appconfig& config)
{
#ifdef SRSRAN_USE_ZIG_CONFIG
  return srsran_config_zig_non_empty(config.filename.data(), config.filename.size()) != 0;
#else
  return !config.filename.empty();
#endif
}

} // namespace srsran
