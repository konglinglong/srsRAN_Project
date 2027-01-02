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

#include "apps/services/worker_manager/worker_manager_config.h"
#include "gnb_appconfig.h"
#include "srsran/support/error_handling.h"
#include <chrono>
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srsran {

struct gnb_appconfig;
struct worker_manager_config;

/// Fills the gNB worker manager parameters of the given worker manager configuration.
inline void fill_gnb_worker_manager_config(worker_manager_config& config, const gnb_appconfig& app_cfg)
{
  srsran_assert(config.cu_up_cfg, "CU-UP worker config does not exist");
  srsran_assert(config.du_hi_cfg, "DU high worker config does not exist");
#ifdef SRSRAN_USE_ZIG_APPS
  srsran_apps_zig_worker_main_pool_config_result zig_worker_cfg{};
  const auto& mp = app_cfg.expert_execution_cfg.threads.main_pool;
  (void)srsran_apps_zig_translate_worker_main_pool_config(
      mp.nof_threads.has_value() ? 1U : 0U,
      mp.nof_threads.value_or(0),
      mp.task_queue_size,
      mp.backoff_period,
      &zig_worker_cfg);
  if (zig_worker_cfg.has_nof_main_pool_threads != 0) {
    config.nof_main_pool_threads = zig_worker_cfg.nof_main_pool_threads;
  }
  config.main_pool_task_queue_size = zig_worker_cfg.main_pool_task_queue_size;
  config.main_pool_backoff_period   = std::chrono::microseconds{zig_worker_cfg.main_pool_backoff_period_us};
  config.main_pool_affinity_cfg    = app_cfg.expert_execution_cfg.affinities.main_pool_cpu_cfg;
#else
  config.nof_main_pool_threads     = app_cfg.expert_execution_cfg.threads.main_pool.nof_threads;
  config.main_pool_task_queue_size = app_cfg.expert_execution_cfg.threads.main_pool.task_queue_size;
  config.main_pool_backoff_period =
      std::chrono::microseconds{app_cfg.expert_execution_cfg.threads.main_pool.backoff_period};
  config.main_pool_affinity_cfg = app_cfg.expert_execution_cfg.affinities.main_pool_cpu_cfg;
#endif
}

} // namespace srsran
