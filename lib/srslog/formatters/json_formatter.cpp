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

#include "json_formatter.h"
#include "srsran/srslog/detail/log_entry_metadata.h"
#include "fmt/ranges.h"
#ifdef SRSRAN_USE_ZIG_SRSLOG
#include "srsran/zig/srslog.h"
#endif

using namespace srslog;

#ifdef SRSRAN_USE_ZIG_SRSLOG
static void append_to_memory_buffer(void* ctx, const char* data, size_t len)
{
  auto* buffer = static_cast<fmt::memory_buffer*>(ctx);
  buffer->append(data, data + len);
}
#endif

std::unique_ptr<log_formatter> json_formatter::clone() const
{
  return std::unique_ptr<log_formatter>(new json_formatter);
}

void json_formatter::format(detail::log_entry_metadata&& metadata, fmt::memory_buffer& buffer)
{
  fmt::format_to(std::back_inserter(buffer),
                 "{{\n"
                 "  \"log_entry\": \"");
  if (metadata.fmtstring) {
    if (metadata.store) {
      fmt::basic_format_args<fmt::buffered_context<char>> args(*metadata.store);
      try {
        fmt::vformat_to(std::back_inserter(buffer), fmt::string_view(metadata.fmtstring), args);
      } catch (...) {
        fmt::print(stderr, "srsLog error - Invalid format string: \"{}\"\n", metadata.fmtstring);
        fmt::format_to(
            std::back_inserter(buffer), " -> srsLog error - Invalid format string: \"{}\"", metadata.fmtstring);
#ifdef STOP_ON_WARNING
        std::abort();
#endif
      }
      fmt::format_to(std::back_inserter(buffer), fmt::string_view("\""));
    } else {
      fmt::format_to(std::back_inserter(buffer), "{}\"", metadata.fmtstring);
    }
  }

  if (!metadata.hex_dump.empty()) {
#ifdef SRSRAN_USE_ZIG_SRSLOG
    srslog_zig_format_json_hex_dump(append_to_memory_buffer, &buffer, metadata.hex_dump.data(), metadata.hex_dump.size());
#else
    fmt::format_to(std::back_inserter(buffer),
                   ",\n  \"hex_dump\": \"{:02x}\"",
                   fmt::join(metadata.hex_dump.cbegin(), metadata.hex_dump.cend(), " "));
#endif
  }

  fmt::format_to(std::back_inserter(buffer), "\n}}\n");
}

void json_formatter::format_context_begin(const detail::log_entry_metadata& md,
                                          fmt::string_view                  ctx_name,
                                          unsigned                          size,
                                          fmt::memory_buffer&               buffer)
{
  assert(scope_stack.empty() && "Stack should be empty");
  assert(nest_level == 0 && "Nesting level should be 0");

#ifdef SRSRAN_USE_ZIG_SRSLOG
  srslog_zig_format_json_ctx_begin(append_to_memory_buffer, &buffer);
#else
  fmt::format_to(std::back_inserter(buffer), "{{\n");
#endif
  push_scope(size);

  if (md.fmtstring) {
    if (md.store) {
      fmt::format_to(std::back_inserter(buffer), "  \"log_entry\": \"");
      fmt::basic_format_args<fmt::buffered_context<char>> args(*md.store);
      try {
        fmt::vformat_to(std::back_inserter(buffer), fmt::string_view(md.fmtstring), args);
      } catch (...) {
        fmt::print(stderr, "srsLog error - Invalid format string: \"{}\"\n", md.fmtstring);
        fmt::format_to(std::back_inserter(buffer), " -> srsLog error - Invalid format string: \"{}\"", md.fmtstring);
#ifdef STOP_ON_WARNING
        std::abort();
#endif
      }
      fmt::format_to(std::back_inserter(buffer), "\",\n");
    } else {
      fmt::format_to(std::back_inserter(buffer), "  \"log_entry\": \"{}\",\n", md.fmtstring);
    }
  }
}

void json_formatter::format_context_end(const detail::log_entry_metadata& md,
                                        fmt::string_view                  ctx_name,
                                        fmt::memory_buffer&               buffer)
{
  pop_scope();
#ifdef SRSRAN_USE_ZIG_SRSLOG
  srslog_zig_format_json_ctx_end(append_to_memory_buffer, &buffer);
#else
  fmt::format_to(std::back_inserter(buffer), "}}\n");
#endif

  assert(scope_stack.empty() && "Stack should be empty");
  assert(nest_level == 0 && "Nesting level should be 0");
}

void json_formatter::format_metric_set_begin(fmt::string_view    set_name,
                                             unsigned            size,
                                             unsigned            level,
                                             fmt::memory_buffer& buffer)
{
  // Arrays in JSON require an additional nesting level before inserting the
  // object.
  // array: [
  //   {
  //     "obj: {}
  //   }
  // ]
  if (in_list_scope()) {
#ifdef SRSRAN_USE_ZIG_SRSLOG
    srslog_zig_format_json_list_open_object(append_to_memory_buffer, &buffer, indents(level));
#else
    fmt::format_to(std::back_inserter(buffer), "{: <{}}{{\n", ' ', indents(level));
#endif
    increment_nest_level();
  }

  consume_element();

#ifdef SRSRAN_USE_ZIG_SRSLOG
  srslog_zig_format_json_set_begin(append_to_memory_buffer, &buffer, indents(level), set_name.data(), set_name.size());
#else
  fmt::format_to(std::back_inserter(buffer), "{: <{}}\"{}\": {{\n", ' ', indents(level), set_name);
#endif
  push_scope(size);
}

void json_formatter::format_metric_set_end(fmt::string_view set_name, unsigned level, fmt::memory_buffer& buffer)
{
  pop_scope();
#ifdef SRSRAN_USE_ZIG_SRSLOG
  srslog_zig_format_json_close_scope(
      append_to_memory_buffer, &buffer, indents(level), needs_comma() && !in_list_scope() ? 1 : 0);
#else
  fmt::format_to(
      std::back_inserter(buffer), "{: <{}}}}{}\n", ' ', indents(level), needs_comma() && !in_list_scope() ? "," : "");
#endif

  if (in_list_scope()) {
    decrement_nest_level();
#ifdef SRSRAN_USE_ZIG_SRSLOG
    srslog_zig_format_json_close_scope(append_to_memory_buffer, &buffer, indents(level), needs_comma() ? 1 : 0);
#else
    fmt::format_to(std::back_inserter(buffer), "{: <{}}}}{}\n", ' ', indents(level), needs_comma() ? "," : "");
#endif
  }
}

void json_formatter::format_metric(fmt::string_view    metric_name,
                                   fmt::string_view    metric_value,
                                   fmt::string_view    metric_units,
                                   metric_kind         kind,
                                   unsigned            level,
                                   fmt::memory_buffer& buffer)
{
  consume_element();

#ifdef SRSRAN_USE_ZIG_SRSLOG
  srslog_zig_format_json_metric(append_to_memory_buffer,
                                &buffer,
                                indents(level),
                                metric_name.data(),
                                metric_name.size(),
                                metric_value.data(),
                                metric_value.size(),
                                kind == metric_kind::string ? 1 : 0,
                                needs_comma() ? 1 : 0);
#else
  fmt::format_to(std::back_inserter(buffer),
                 "{: <{}}\"{}\": {}{}{}{}\n",
                 ' ',
                 indents(level),
                 metric_name,
                 kind == metric_kind::string ? "\"" : "",
                 metric_value,
                 kind == metric_kind::string ? "\"" : "",
                 needs_comma() ? "," : "");
#endif
}

void json_formatter::format_list_begin(fmt::string_view    list_name,
                                       unsigned            size,
                                       unsigned            level,
                                       fmt::memory_buffer& buffer)
{
  consume_element();

#ifdef SRSRAN_USE_ZIG_SRSLOG
  srslog_zig_format_json_list_begin(append_to_memory_buffer, &buffer, indents(level), list_name.data(), list_name.size());
#else
  fmt::format_to(std::back_inserter(buffer), "{: <{}}\"{}\": [\n", ' ', indents(level), list_name);
#endif
  push_list_scope(size);
}

void json_formatter::format_list_end(fmt::string_view list_name, unsigned level, fmt::memory_buffer& buffer)
{
  pop_scope();
#ifdef SRSRAN_USE_ZIG_SRSLOG
  srslog_zig_format_json_list_end(append_to_memory_buffer, &buffer, indents(level), needs_comma() ? 1 : 0);
#else
  fmt::format_to(std::back_inserter(buffer), "{: <{}}]{}\n", ' ', indents(level), needs_comma() ? "," : "");
#endif
}
