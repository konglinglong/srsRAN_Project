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

#include <yaml-cpp/yaml.h>
#include "apps/helpers/logger/logger_appconfig_yaml_writer.h"
#include "apps/helpers/tracing/tracer_appconfig_yaml_writer.h"
#include "apps/services/app_execution_metrics/executor_metrics_config_yaml_writer.h"
#include "apps/services/app_resource_usage/app_resource_usage_config_yaml_writer.h"
#include "apps/services/buffer_pool/buffer_pool_config_yaml_writer.h"
#include "apps/services/metrics/metrics_config_yaml_writer.h"
#include "fmt/format.h"
#include "gnb_appconfig.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif
#include "srsran/adt/span.h"
#include <optional>

namespace srsran {

struct gnb_appconfig;

inline void fill_gnb_appconfig_in_yaml_schema(YAML::Node& node, const gnb_appconfig& config)
{
  node["gnb_id"]            = config.gnb_id.id;
  node["gnb_id_bit_length"] = static_cast<unsigned>(config.gnb_id.bit_length);
  node["ran_node_name"]     = config.ran_node_name;
  app_services::fill_app_resource_usage_config_in_yaml_schema(node, config.metrics_cfg.rusage_config);
  app_services::fill_metrics_appconfig_in_yaml_schema(node, config.metrics_cfg.metrics_service_cfg);
  app_services::fill_app_exec_metrics_config_in_yaml_schema(node, config.metrics_cfg.executors_metrics_cfg);
  node["metrics"]["autostart_stdout_metrics"] = config.metrics_cfg.autostart_stdout_metrics;
  app_services::fill_buffer_pool_config_in_yaml_schema(node, config.buffer_pool_config);
  fill_logger_appconfig_in_yaml_schema(node, config.log_cfg);
  fill_tracer_appconfig_in_yaml_schema(node, config.trace_cfg);
#ifdef SRSRAN_USE_ZIG_APPS
  if (srsran_apps_zig_p5b_bool_identity(static_cast<double>((!config.hal_config.has_value()) ? 1 : 0)) != 0) {
#else
  if (!config.hal_config.has_value()) {
#endif
  } else {
    node["hal"]["eal_args"] = config.hal_config.value().eal_args;
  }
  YAML::Node affinities_node = node["expert_execution"]["affinities"];
  if (config.expert_execution_cfg.affinities.main_pool_cpu_cfg.mask.any()) {
    affinities_node["main_pool_cpus"] =
        fmt::format("{:,}", span<const size_t>(config.expert_execution_cfg.affinities.main_pool_cpu_cfg.mask.get_cpu_ids()));
  }
  affinities_node["main_pool_pinning"] = to_string(config.expert_execution_cfg.affinities.main_pool_cpu_cfg.pinning_policy);
  YAML::Node main_pool_node = node["expert_execution"]["threads"]["main_pool"];
  if (config.expert_execution_cfg.threads.main_pool.nof_threads.has_value()) {
    main_pool_node["nof_threads"] = config.expert_execution_cfg.threads.main_pool.nof_threads.value();
  } else {
    main_pool_node["nof_threads"] = "auto";
  }
  main_pool_node["task_queue_size"] = config.expert_execution_cfg.threads.main_pool.task_queue_size;
  main_pool_node["backoff_period"]  = config.expert_execution_cfg.threads.main_pool.backoff_period;
  node["remote_control"]["enabled"]      = config.remote_control_config.enabled;
  node["remote_control"]["bind_address"] = config.remote_control_config.bind_addr;
  node["remote_control"]["port"]         = config.remote_control_config.port;
}

} // namespace srsran
