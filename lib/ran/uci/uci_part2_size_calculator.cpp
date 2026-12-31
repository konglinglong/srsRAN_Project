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

#include "srsran/ran/uci/uci_part2_size_calculator.h"
#include "srsran/support/math/math_utils.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#include <array>
#endif

using namespace srsran;

#ifndef SRSRAN_USE_ZIG_RAN
static unsigned extract_parameter(unsigned offset, unsigned width, const uci_payload_type& payload)
{
  // Verify the payload read range is valid.
  srsran_assert(offset + width <= payload.size(),
                "The offset (i.e., {}) plus the width (i.e., {}) exceeds the payload size (i.e., {}).",
                offset,
                width,
                payload.size());

  // Ignore for zero width.
  if (width == 0) {
    return 0;
  }

  // Get slice of the CSI Part 1.
  uci_payload_type slice = payload.slice(offset, offset + width);

  // Extract parameter value.
  uint64_t param = slice.to_uint64();

  // Reverse parameter bits.
  param = bit_reverse(param) >> (64 - width);

  return static_cast<unsigned>(param);
}
#endif

unsigned srsran::uci_part2_get_size(const uci_payload_type& part1, const uci_part2_size_description& descr)
{
#ifdef SRSRAN_USE_ZIG_RAN
  static constexpr size_t max_payload_words = (uci_constants::MAX_NOF_PAYLOAD_BITS + 63U) / 64U;
  std::array<uint64_t, max_payload_words> payload_words{};
  const size_t nof_payload_words =
      part1.to_packed_bits(span<uint64_t>(payload_words.data(), payload_words.size()));

  std::array<srsran_ran_zig_uci_part2_entry, uci_part2_size_description::max_nof_entries> zig_entries{};
  const size_t nof_entries = descr.entries.size();
  for (size_t i = 0; i != nof_entries; ++i) {
    const uci_part2_size_description::entry& entry = descr.entries[i];
    zig_entries[i].nof_parameters = static_cast<uint32_t>(entry.parameters.size());
    for (size_t j = 0; j != entry.parameters.size(); ++j) {
      zig_entries[i].parameters[j].offset = entry.parameters[j].offset;
      zig_entries[i].parameters[j].width  = entry.parameters[j].width;
    }
    zig_entries[i].nof_map = static_cast<uint32_t>(entry.map.size());
    for (size_t j = 0; j != entry.map.size(); ++j) {
      zig_entries[i].map[j] = entry.map[j];
    }
  }

  uint32_t result = 0;
  const int rc = srsran_ran_zig_uci_part2_get_size(payload_words.data(),
                                                    static_cast<uint32_t>(nof_payload_words),
                                                    static_cast<uint32_t>(part1.size()),
                                                    zig_entries.data(),
                                                    static_cast<uint32_t>(nof_entries),
                                                    &result);
  if (rc == 2) {
    srsran_assert(false,
                  "The offset plus the width exceeds the payload size (i.e., {}).",
                  part1.size());
  }
  if (rc == 3) {
    srsran_assert(false, "Invalid map size in UCI Part 2 size description.");
  }
  if (rc == 4) {
    srsran_assert(false, "Index value exceeds the map size in UCI Part 2 size description.");
  }
  srsran_assert(rc == 0, "Invalid UCI Part 2 size description (error code {}).", rc);
  return result;
#else
  unsigned result = 0;

  // Iterate all entries.
  for (const uci_part2_size_description::entry& entry : descr.entries) {
    unsigned index          = 0;
    unsigned index_bitwidth = 0;

    for (const uci_part2_size_description::parameter& parameter : entry.parameters) {
      // Extract the value of the parameter.
      unsigned value = extract_parameter(parameter.offset, parameter.width, part1);

      // Combine the parameter value with the current index.
      index = (index << parameter.width) | value;

      // Accumulate the index bit width.
      index_bitwidth += parameter.width;
    }

    // Verify the map size is according to the index bit width.
    srsran_assert(entry.map.size() == (1U << index_bitwidth),
                  "Invalid map size (i.e., {}), expected {} entries.",
                  entry.map.size(),
                  (1U << index_bitwidth));

    // Verify that the index is within the map size.
    srsran_assert(
        index < entry.map.size(), "Index value (i.e., {}) exceeds the map size (i.e., {}).", index, entry.map.size());

    // Add the Part 2 size corresponding to this entry.
    result += entry.map[index];
  }

  return result;
#endif
}
