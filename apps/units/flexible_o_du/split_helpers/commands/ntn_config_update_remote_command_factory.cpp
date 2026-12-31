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

#include "ntn_config_update_remote_command_factory.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif
#ifdef SRSRAN_USE_ZIG_APPS
namespace {
[[maybe_unused]] const uint32_t srsran_apps_p5_anchor_value = srsran_apps_zig_p5_anchor();
} // namespace
#endif

using namespace srsran;

#ifndef SRSRAN_HAS_ENTERPRISE_NTN

void srsran::add_ntn_config_update_remote_command(application_unit_commands&          commands,
                                                  srs_ntn::ntn_configuration_manager& ntn_manager)
{
}

#endif // SRSRAN_HAS_ENTERPRISE_NTN
