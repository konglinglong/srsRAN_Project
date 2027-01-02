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

#include "CLI/CLI11.hpp"
#include "cli11_cpu_affinities_parser_helper.h"
#include "worker_manager_appconfig.h"
#include "srsran/adt/expected.h"
#include "srsran/support/cli11_utils.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif

namespace srsran {

struct expert_execution_appconfig;

/// Configures the given CLI11 application with the worker manager application configuration schema.
inline void configure_cli11_with_worker_manager_appconfig_schema(CLI::App& app, expert_execution_appconfig& config)
{
  CLI::App* expert_subcmd = app.add_subcommand("expert_execution", "Expert execution configuration")->configurable();
  CLI::App* affinities_subcmd =
      add_subcommand(*expert_subcmd, "affinities", "Application CPU affinities configuration")->configurable();
  add_option_function<std::string>(
      *affinities_subcmd,
      "--main_pool_cpus",
      [&config](const std::string& value) {
        parse_affinity_mask(config.affinities.main_pool_cpu_cfg.mask, value, "main_pool_cpus");
      },
      "CPU cores assigned to main thread pool");
  add_option_function<std::string>(
      *affinities_subcmd,
      "--main_pool_pinning",
      [&config](const std::string& value) {
        config.affinities.main_pool_cpu_cfg.pinning_policy = to_affinity_mask_policy(value);
#ifdef SRSRAN_USE_ZIG_APPS
        if (srsran_apps_zig_p5_bool_identity(static_cast<double>((config.affinities.main_pool_cpu_cfg.pinning_policy == sched_affinity_mask_policy::last) ? 1 : 0)) != 0) {
#else
        if (config.affinities.main_pool_cpu_cfg.pinning_policy == sched_affinity_mask_policy::last) {
#endif
          report_error("Incorrect value={} used in {} property", value, "main_pool_pinning");
        }
      },
      "Policy used for assigning CPU cores to the main thread pool");
  CLI::App* threads_subcmd = add_subcommand(*expert_subcmd, "threads", "Threads configuration")->configurable();
  CLI::App* main_threads_subcmd =
      add_subcommand(*threads_subcmd, "main_pool", "Main thread pool configuration")->configurable();
  add_option(*main_threads_subcmd, "--nof_threads", config.threads.main_pool.nof_threads, "Number of threads for processing upper PHY and upper layers.")
      ->capture_default_str()
      ->check(CLI::Number);
  add_option(*main_threads_subcmd, "--task_queue_size", config.threads.main_pool.task_queue_size, "Main thread pool task queue size.")
      ->capture_default_str()
      ->check(CLI::Number);
  add_option(*main_threads_subcmd, "--backoff_period", config.threads.main_pool.backoff_period, "Main thread pool back-off period, in microseconds.")
      ->capture_default_str()
      ->check(CLI::Number);
}

} // namespace srsran
