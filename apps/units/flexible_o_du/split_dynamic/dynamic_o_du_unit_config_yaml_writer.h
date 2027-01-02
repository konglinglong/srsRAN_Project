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
#include "apps/helpers/metrics/metrics_config_yaml_writer.h"
#include "apps/units/flexible_o_du/o_du_high/o_du_high_unit_config_yaml_writer.h"
#include "apps/units/flexible_o_du/o_du_low/du_low_config_yaml_writer.h"
#include "apps/units/flexible_o_du/split_7_2/helpers/ru_ofh_config_yaml_writer.h"
#include "apps/units/flexible_o_du/split_8/helpers/ru_sdr_config_yaml_writer.h"
#include "dynamic_o_du_unit_config.h"
#include "fmt/format.h"
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#endif
#include <variant>

namespace srsran {

struct dynamic_o_du_unit_config;

inline void fill_dynamic_o_du_unit_config_in_yaml_schema(YAML::Node& node, const dynamic_o_du_unit_config& config)
{
  fill_o_du_high_config_in_yaml_schema(node, config.odu_high_cfg);
  fill_du_low_config_in_yaml_schema(node, config.du_low_cfg);
  if (std::holds_alternative<ru_dummy_unit_config>(config.ru_cfg)) {
    const auto& cfg = std::get<ru_dummy_unit_config>(config.ru_cfg);
    app_helpers::fill_metrics_appconfig_in_yaml_schema(node, cfg.metrics_cfg.metrics_cfg);
    node["metrics"]["metrics"]["layers"]["enable_ru"] = cfg.metrics_cfg.enable_ru_metrics;
    auto ru_dummy_node                   = node["ru_dummy"];
    ru_dummy_node["dl_processing_delay"] = cfg.dl_processing_delay;
    ru_dummy_node["time_scaling"]        = cfg.time_scaling;
    auto cell_affinities_node            = node["expert_execution"]["cell_affinities"];
    while (cfg.cell_affinities.size() > cell_affinities_node.size()) {
      cell_affinities_node.push_back(YAML::Node());
    }
    unsigned index = 0;
    for (auto cell : cell_affinities_node) {
      const auto& expert = cfg.cell_affinities[index];
#ifdef SRSRAN_USE_ZIG_APPS
      if (srsran_apps_zig_p5_bool_identity(static_cast<double>((expert.ru_cpu_cfg.mask.any()) ? 1 : 0)) != 0) {
#else
      if (expert.ru_cpu_cfg.mask.any()) {
#endif
        cell["ru_cpus"] = fmt::format("{:,}", span<const size_t>(expert.ru_cpu_cfg.mask.get_cpu_ids()));
      }
      cell["ru_pinning"] = to_string(expert.ru_cpu_cfg.pinning_policy);
      ++index;
    }
  } else if (std::holds_alternative<ru_ofh_unit_parsed_config>(config.ru_cfg)) {
    fill_ru_ofh_config_in_yaml_schema(node, std::get<ru_ofh_unit_parsed_config>(config.ru_cfg).config);
  } else if (std::holds_alternative<ru_sdr_unit_config>(config.ru_cfg)) {
    fill_ru_sdr_config_in_yaml_schema(node, std::get<ru_sdr_unit_config>(config.ru_cfg));
  }
}

} // namespace srsran
