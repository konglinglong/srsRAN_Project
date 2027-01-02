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
#include "tracer_appconfig.h"
#include "srsran/support/cli11_utils.h"

namespace srsran {

struct tracer_appconfig;

/// Configures the given CLI11 application with the tracer application configuration schema.
inline void configure_cli11_with_tracer_appconfig_schema(CLI::App& app, tracer_appconfig& config)
{
  CLI::App* trace_subcmd = add_subcommand(app, "trace", "General tracer configuration")->configurable();
  trace_subcmd->add_option("--filename", config.filename, "Set to a valid file path to enable tracing and write the trace to the file")
      ->capture_default_str();
  trace_subcmd->add_option("--max_tracing_events_per_file", config.max_tracing_events_per_file, "Maximum number of events per file. Set to zero for no limit")
      ->capture_default_str();
  trace_subcmd->add_option("--nof_tracing_events_after_severe", config.nof_tracing_events_after_severe, "Number of events to write prior to a severe event. Set to zero for writing all events")
      ->capture_default_str();
}

} // namespace srsran
