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

#include "worker_manager_appconfig.h"
#include "srsran/support/cpu_architecture_info.h"
#include "srsran/support/format/fmt_to_c_str.h"
#ifdef SRSRAN_USE_ZIG_CONFIG
#include "srsran/zig/config.h"
#endif

namespace srsran {

struct expert_execution_appconfig;

/// Validates the given expert configuration of the application. Returns true on success, false otherwise.
inline bool validate_expert_execution_appconfig(const expert_execution_appconfig& config)
{
  auto&    cpu_desc  = cpu_architecture_info::get();
  uint32_t nof_cores = cpu_desc.get_host_nof_available_cpus();
#ifdef SRSRAN_USE_ZIG_CONFIG
  const bool has_nof_threads = config.threads.main_pool.nof_threads.has_value();
  const uint64_t nof_threads = has_nof_threads ? config.threads.main_pool.nof_threads.value() : 0;
  if (srsran_config_zig_nof_threads_valid(has_nof_threads ? 1 : 0, nof_threads, nof_cores) == 0) {
#else
  if (config.threads.main_pool.nof_threads and config.threads.main_pool.nof_threads.value() > nof_cores) {
#endif
    fmt::print("Invalid expert execution config: main_pool.nof_threads={} must not exceed nof_cores={}\n",
               config.threads.main_pool.nof_threads.value(),
               nof_cores);
    return false;
  }
  return true;
}

} // namespace srsran
