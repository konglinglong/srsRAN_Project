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

#include "srsran/support/config_parsers.h"
#include "srsran/support/error_handling.h"
#include <yaml-cpp/yaml.h>
#include <deque>
#ifdef SRSRAN_USE_ZIG_SUPPORT
#include "srsran/zig/support.h"
#endif

using namespace srsran;

namespace {

#ifdef SRSRAN_USE_ZIG_SUPPORT
/// Adapter that exposes yaml-cpp nodes to the Zig flattening implementation.
class zig_yaml_adapter
{
public:
  std::deque<YAML::Node>              nodes;
  std::string                         key_buf;
  std::string                         dump_buf;
  std::string                         error;
  std::vector<CLI::ConfigItem>*       results;

  static int node_type(void* ctx, const void* raw_node)
  {
    auto& adapter = *static_cast<zig_yaml_adapter*>(ctx);
    const auto& n = *static_cast<const YAML::Node*>(raw_node);
    try {
      if (n.IsScalar()) {
        return 1;
      }
      if (n.IsMap()) {
        return 2;
      }
      if (n.IsSequence()) {
        return 3;
      }
      if (n.IsDefined() && n.IsNull()) {
        return 4;
      }
    } catch (const YAML::Exception& ex) {
      adapter.error = std::string("Error parsing YAML configuration file: ") + ex.what();
    }
    return 0;
  }

  static int map_key(void* ctx, const void* raw_node, size_t index, const char** data, size_t* len)
  {
    auto& adapter = *static_cast<zig_yaml_adapter*>(ctx);
    const auto& n = *static_cast<const YAML::Node*>(raw_node);
    try {
      auto it = n.begin();
      std::advance(it, index);
      const YAML::Node key_node = it->first;
      adapter.key_buf    = key_node.as<std::string>();
      *data              = adapter.key_buf.data();
      *len               = adapter.key_buf.size();
      return 1;
    } catch (const YAML::Exception& ex) {
      adapter.error = std::string("Error parsing YAML configuration file: ") + ex.what();
      return 0;
    }
  }

  static size_t child_count(void* ctx, const void* raw_node)
  {
    auto& adapter = *static_cast<zig_yaml_adapter*>(ctx);
    const auto& n = *static_cast<const YAML::Node*>(raw_node);
    (void)adapter;
    try {
      return n.size();
    } catch (...) {
      return 0;
    }
  }

  static const void* map_value(void* ctx, const void* raw_node, size_t index)
  {
    auto& adapter = *static_cast<zig_yaml_adapter*>(ctx);
    const auto& n = *static_cast<const YAML::Node*>(raw_node);
    try {
      auto it = n.begin();
      std::advance(it, index);
      adapter.nodes.emplace_back(it->second);
      return &adapter.nodes.back();
    } catch (const YAML::Exception& ex) {
      adapter.error = std::string("Error parsing YAML configuration file: ") + ex.what();
      return nullptr;
    }
  }

  static const void* seq_item(void* ctx, const void* raw_node, size_t index)
  {
    auto& adapter = *static_cast<zig_yaml_adapter*>(ctx);
    const auto& n = *static_cast<const YAML::Node*>(raw_node);
    try {
      auto it = n.begin();
      std::advance(it, index);
      adapter.nodes.emplace_back(*it);
      return &adapter.nodes.back();
    } catch (const YAML::Exception& ex) {
      adapter.error = std::string("Error parsing YAML configuration file: ") + ex.what();
      return nullptr;
    }
  }

  static const char* scalar_data(void* ctx, const void* raw_node, size_t* len)
  {
    (void)ctx;
    const auto& n = *static_cast<const YAML::Node*>(raw_node);
    try {
      const std::string& scalar = n.Scalar();
      *len                      = scalar.size();
      return scalar.data();
    } catch (...) {
      *len = 0;
      return nullptr;
    }
  }

  static const char* dump_data(void* ctx, const void* raw_node, size_t* len)
  {
    auto& adapter = *static_cast<zig_yaml_adapter*>(ctx);
    const auto& n = *static_cast<const YAML::Node*>(raw_node);
    try {
      adapter.dump_buf = YAML::Dump(n);
      *len             = adapter.dump_buf.size();
      return adapter.dump_buf.data();
    } catch (const YAML::Exception& ex) {
      adapter.error = std::string("Error parsing YAML configuration file: ") + ex.what();
      *len = 0;
      return nullptr;
    }
  }

  static int emit_item(void* ctx,
                       const char* name,
                       size_t name_len,
                       const char* const* parents,
                       const size_t* parent_lens,
                       size_t nof_parents,
                       const char* const* inputs,
                       const size_t* input_lens,
                       size_t nof_inputs)
  {
    auto& adapter = *static_cast<zig_yaml_adapter*>(ctx);
    try {
      CLI::ConfigItem item;
      item.name.assign(name, name_len);
      for (size_t i = 0; i != nof_parents; ++i) {
        item.parents.emplace_back(parents[i], parent_lens[i]);
      }
      for (size_t i = 0; i != nof_inputs; ++i) {
        item.inputs.emplace_back(inputs[i], input_lens[i]);
      }
      adapter.results->push_back(std::move(item));
      return 1;
    } catch (...) {
      return 0;
    }
  }
};
#endif

/// \brief YAML configuration parser implementation.
class yaml_config_parser : public CLI::Config
{
public:
  std::string to_config(const CLI::App* app, bool default_also, bool, std::string) const override;

  std::vector<CLI::ConfigItem> from_config(std::istream& input) const override;

private:
  std::vector<CLI::ConfigItem> from_config_impl(const YAML::Node&               config,
                                                const std::vector<std::string>& prefix = {}) const;
};

} // namespace

std::string
yaml_config_parser::to_config(const CLI::App* app, bool default_also, bool write_description, std::string) const
{
  YAML::Node config;

  for (const CLI::Option* opt : app->get_options()) {
    // Only process the option that has a long-name (starts with a --) and is configurable.
    if (opt->get_lnames().empty() || !opt->get_configurable()) {
      continue;
    }

    const std::string& name = opt->get_lnames().front();

    // Non-flags.
    if (opt->get_type_size() != 0) {
      // If the option was found on command line.
      if (opt->count() == 1) {
        config[name] = opt->results().front();
      } else if (opt->count() > 1) {
        // Recover the items from the string.
        for (const auto& str : opt->results()) {
          YAML::Node node(YAML::Load(str));
          // Write the arrays as YAML flow instead of YAML block.
          config[name].SetStyle((node.size() == 0) ? YAML::EmitterStyle::Flow : YAML::EmitterStyle::Block);
          config[name].push_back(node);
        }
      } else if (default_also && !opt->get_default_str().empty()) {
        // If the option has a default and is requested by optional argument.
        config[name] = YAML::Load(opt->get_default_str());
      }

      continue;
    }

    // Flags.
    if (opt->count() == 1) {
      // Flag, one passed.
      config[name] = true;
      continue;
    }
    if (opt->count() > 1) {
      // Flag, multiples passed.
      config[name] = opt->count();
      continue;
    }
    if (opt->count() == 0 && default_also) {
      // Flag, not present.
      config[name] = false;
      continue;
    }
  }

  for (const CLI::App* subcom : app->get_subcommands({})) {
    if ((!default_also && !subcom->count()) || subcom->get_disabled()) {
      continue;
    }
    config[subcom->get_name()] = YAML::Load(to_config(subcom, default_also, false, ""));
  }

  return YAML::Dump(config);
}

std::vector<CLI::ConfigItem> yaml_config_parser::from_config(std::istream& input) const
{
  YAML::Node config;
  try {
    config = YAML::Load(input);
  } catch (const YAML::ParserException& ex) {
    throw CLI::FileError(std::string("Error parsing YAML configuration file: ") + ex.what());
  }
#ifdef SRSRAN_USE_ZIG_SUPPORT
  std::vector<CLI::ConfigItem> results;
  zig_yaml_adapter             adapter;
  adapter.results = &results;
  srsran_support_zig_yaml_node_api node_api{
      &adapter,
      zig_yaml_adapter::node_type,
      zig_yaml_adapter::map_key,
      zig_yaml_adapter::child_count,
      zig_yaml_adapter::map_value,
      zig_yaml_adapter::seq_item,
      zig_yaml_adapter::scalar_data,
      zig_yaml_adapter::dump_data};
  srsran_support_zig_yaml_emit_api emit_api{&adapter, zig_yaml_adapter::emit_item};
  if (srsran_support_zig_yaml_flatten(&node_api, &emit_api, &config) != SRSRAN_SUPPORT_ZIG_OK) {
    throw CLI::FileError(adapter.error.empty() ? std::string("Error parsing YAML configuration file")
                                                : adapter.error);
  }
  return results;
#else
  return from_config_impl(config);
#endif
}

#ifndef SRSRAN_USE_ZIG_SUPPORT
std::vector<CLI::ConfigItem> yaml_config_parser::from_config_impl(const YAML::Node&               config,
                                                                  const std::vector<std::string>& prefix) const
{
  std::vector<CLI::ConfigItem> results;

  // Opening ConfigItem that enables subcommand callbacks.
  // This block inserts an especial ConfigItem in CLI that enables the subcommand to execute callbacks (preparse, parse
  // and finish CLI callbacks). It is done by surrounding the subcommand with an ConfigItem with name '++' before the
  // subcommand and another ConfigItem with name '--' when the subcommand finishes.
  {
    CLI::ConfigItem& res = results.emplace_back();
    res.name             = "++";
    res.parents          = prefix;
    res.inputs           = {};
  }

  for (const auto& node : config) {
    const auto& key   = node.first;
    const auto& value = node.second;

    std::string key_name;
    try {
      key_name = key.as<std::string>();
    } catch (const YAML::Exception& ex) {
      throw CLI::FileError(std::string("Error parsing YAML configuration file: ") + ex.what());
    }

    if (value.IsScalar()) {
      CLI::ConfigItem& res = results.emplace_back();
      res.name             = key_name;
      res.parents          = prefix;
      res.inputs           = {value.Scalar()};
      continue;
    }

    if (value.IsMap()) {
      auto copy_prefix = prefix;
      copy_prefix.push_back(key_name);

      auto sub_results = from_config_impl(value, copy_prefix);
      results.insert(results.end(), sub_results.begin(), sub_results.end());
      continue;
    }

    // Sequences are stored as a vector of strings.
    if (value.IsSequence()) {
      CLI::ConfigItem& res = results.emplace_back();
      res.name             = key_name;
      res.parents          = prefix;
      for (const auto& str : value) {
        res.inputs.push_back(YAML::Dump(str));
      }
      continue;
    }

    // If the item is not one of the previous, is defined but is null, just add an empty section, so CLI parses it.
    if (value.IsDefined() && value.IsNull()) {
      auto copy_prefix = prefix;
      copy_prefix.push_back(key_name);
      {
        CLI::ConfigItem& res = results.emplace_back();
        res.name             = "++";
        res.parents          = copy_prefix;
        res.inputs           = {};
      }
      {
        CLI::ConfigItem& res = results.emplace_back();
        res.name             = "--";
        res.parents          = copy_prefix;
        res.inputs           = {};
      }
    }
  }

  // Closing ConfigItem that enables subcommand callbacks.
  {
    CLI::ConfigItem& res = results.emplace_back();
    res.name             = "--";
    res.parents          = prefix;
    res.inputs           = {};
  }

  return results;
}

#endif

std::unique_ptr<CLI::Config> srsran::create_yaml_config_parser()
{
  return std::make_unique<yaml_config_parser>();
}
