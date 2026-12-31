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

#include "srsran/adt/bounded_bitset.h"
#include "srsran/adt/interval.h"
#include "srsran/ran/cyclic_prefix.h"
#include "srsran/ran/dmrs.h"
#include "srsran/ran/ptrs/ptrs.h"
#include "srsran/ran/ptrs/ptrs_constants.h"
#include "srsran/ran/resource_allocation/rb_bitmap.h"
#include "srsran/ran/resource_block.h"
#include "srsran/adt/span.h"
#include "srsran/adt/static_vector.h"
#include "srsran/ran/rnti.h"
#include "srsran/support/srsran_assert.h"
#include <algorithm>
#include <array>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

/// Required parameters to compute a PT-RS allocation pattern in a resource grid.
struct ptrs_pattern_configuration {
  /// RNTI associated with the DCI scheduling the transmission, parameter \f$n_{RNTI}\f$.
  rnti_t rnti;
  /// DM-RS config type (\e dmrsConfigType).
  dmrs_config_type dmrs_type;
  /// DM-RS position mask. Indicates the OFDM symbols carrying DM-RS within the slot.
  bounded_bitset<MAX_NSYMB_PER_SLOT> dmrs_symbol_mask;
  /// Frequency domain allocation as CRB mask. The entries set to true are used for transmission.
  crb_bitmap rb_mask;
  /// Time domain allocation of the transmission containing PT-RS.
  interval<uint8_t> time_allocation;
  /// Frequency domain density.
  ptrs_frequency_density freq_density;
  /// Time domain density.
  ptrs_time_density time_density;
  /// Resource element offset.
  ptrs_re_offset re_offset;
  /// Number of transmit ports.
  unsigned nof_ports;
};

/// PT-RS allocation pattern in a resource grid.
struct ptrs_pattern {
  /// Resource block where the pattern begins in frequency domain, the range is {0, ..., 274}.
  unsigned rb_begin;
  /// Resource block where the pattern ends in frequency domain (excluded), the range is {1, ..., 275}.
  unsigned rb_end;
  /// Resource block index jump.
  unsigned rb_stride;
  /// RE used within the RB that contains PT-RS for a certain port.
  static_vector<uint8_t, ptrs_constants::max_nof_ports> re_offset;
  /// Symbol mask. True entries indicate the symbols affected by the pattern within the slot.
  bounded_bitset<MAX_NSYMB_PER_SLOT> symbol_mask;
};

/// Generates the PT-RS pattern from the given PT-RS parameters.


#ifndef SRSRAN_USE_ZIG_RAN
static span<const uint8_t> get_k_re_ref(dmrs_config_type dmrs_type, ptrs_re_offset offset, unsigned nof_ports)
{
  // TS38.211 Table 7.4.1.2.2-1 for DM-RS Configuration type 1.
  static constexpr std::array<std::array<uint8_t, 4>, 4> k_re_ref_type1 = {
      {{0, 2, 1, 3}, {2, 4, 3, 5}, {6, 8, 7, 9}, {8, 10, 9, 11}}};

  // TS38.211 Table 7.4.1.2.2-1 for DM-RS Configuration type 2.
  static constexpr std::array<std::array<uint8_t, 6>, 4> k_re_ref_type2 = {
      {{0, 1, 2, 3, 4, 5}, {1, 6, 3, 8, 5, 10}, {6, 7, 8, 9, 10, 11}, {7, 0, 9, 2, 11, 4}}};

  // Convert RE offset to a value.
  unsigned re_offset = to_value(offset);

  // Select the correct subcarrier reference table depending on the DM-RS for PDSCH type and RE offset parameter.
  span<const uint8_t> k_re_ref = (dmrs_type == dmrs_config_type::type1)
                                     ? span<const uint8_t>(k_re_ref_type1[re_offset])
                                     : span<const uint8_t>(k_re_ref_type2[re_offset]);

  interval<unsigned, true> nof_ports_range(1, k_re_ref.size());
  srsran_assert(nof_ports_range.contains(nof_ports),
                "The number of ports (i.e., {}), is out of the range {} for DM-RS type {}.",
                nof_ports,
                nof_ports_range,
                static_cast<unsigned>(dmrs_type));

  return k_re_ref.first(nof_ports);
}

#endif

inline ptrs_pattern get_ptrs_pattern(const ptrs_pattern_configuration& pattern_config)
{
#ifdef SRSRAN_USE_ZIG_RAN
  srsran_assert(pattern_config.rb_mask.is_contiguous(), "Only contiguous allocations are supported.");
  int rb_begin = pattern_config.rb_mask.find_lowest();
  int rb_end   = pattern_config.rb_mask.find_highest();
  srsran_assert((rb_begin >= 0) && (rb_begin <= rb_end), "Invalid RB mask (i.e., {}).", pattern_config.rb_mask);

  srsran_ran_zig_ptrs_pattern_params params{};
  params.rnti             = to_value(pattern_config.rnti);
  params.dmrs_type        = static_cast<unsigned>(pattern_config.dmrs_type);
  params.rb_begin         = static_cast<uint32_t>(rb_begin);
  params.rb_count         = static_cast<uint32_t>(pattern_config.rb_mask.count());
  params.time_start       = pattern_config.time_allocation.start();
  params.time_stop        = pattern_config.time_allocation.stop();
  params.freq_density     = to_value(pattern_config.freq_density);
  params.time_density     = to_value(pattern_config.time_density);
  params.re_offset        = to_value(pattern_config.re_offset);
  params.nof_ports        = pattern_config.nof_ports;
  uint32_t dmrs_symbol_mask = 0;
  for (size_t i = 0; i != pattern_config.dmrs_symbol_mask.size(); ++i) {
    if (pattern_config.dmrs_symbol_mask.test(i)) {
      dmrs_symbol_mask |= (1U << i);
    }
  }
  params.dmrs_symbol_mask = dmrs_symbol_mask;

  srsran_ran_zig_ptrs_pattern_result result{};
  const int rc = srsran_ran_zig_get_ptrs_pattern(&params, &result);
  srsran_assert(rc != 0, "Invalid PT-RS pattern configuration.");

  ptrs_pattern pattern;
  pattern.rb_begin  = result.rb_begin;
  pattern.rb_end    = result.rb_end;
  pattern.rb_stride = result.rb_stride;
  for (uint32_t i = 0; i != result.nof_re_offsets; ++i) {
    pattern.re_offset.push_back(result.re_offset[i]);
  }
  pattern.symbol_mask = bounded_bitset<MAX_NSYMB_PER_SLOT>(pattern_config.dmrs_symbol_mask.size());
  for (size_t i = 0; i != pattern_config.dmrs_symbol_mask.size(); ++i) {
    if (((result.symbol_mask >> i) & 1U) != 0) {
      pattern.symbol_mask.set(i);
    }
  }
  return pattern;
#else

  srsran_assert(pattern_config.rb_mask.is_contiguous(), "Only contiguous allocations are supported.");
  int rb_begin = pattern_config.rb_mask.find_lowest();
  int rb_end   = pattern_config.rb_mask.find_highest();
  srsran_assert((rb_begin >= 0) && (rb_begin <= rb_end), "Invalid RB mask (i.e., {}).", pattern_config.rb_mask);

  // Count number of RB used for the transmission, parameter N_{RB}.
  unsigned N_rb = pattern_config.rb_mask.count();

  // Obtain frequency density, parameter K_{PT-RS}.
  unsigned K_ptrs = to_value(pattern_config.freq_density);

  // Obtain time density, parameter L_{PT-RS}.
  unsigned L_ptrs = to_value(pattern_config.time_density);

  // Compute the reference resource block.
  unsigned k_rb_ref = to_value(pattern_config.rnti) % K_ptrs;
  if (N_rb % K_ptrs != 0) {
    k_rb_ref = to_value(pattern_config.rnti) % (N_rb % K_ptrs);
  }

  // Get the RE offsets for each port.
  span<const uint8_t> k_re_ref =
      get_k_re_ref(pattern_config.dmrs_type, pattern_config.re_offset, pattern_config.nof_ports);

  // Creates time domain allocation.
  bounded_bitset<MAX_NSYMB_PER_SLOT> symbol_mask(pattern_config.dmrs_symbol_mask.size());

  // Fill the PT-RS time domain allocation.
  // Step 1.
  int i = 0, l_ref = pattern_config.time_allocation.start();

  // Iterate Step 2.
  while (l_ref + i * L_ptrs < pattern_config.time_allocation.stop()) {
    // Check for an interval if it contains DM-RS
    unsigned startpos = std::max(l_ref + (i - 1) * static_cast<int>(L_ptrs) + 1, l_ref);
    unsigned endpos   = l_ref + i * L_ptrs;
    int      dmrs_pos = pattern_config.dmrs_symbol_mask.find_highest(startpos, endpos + 1);

    // If it contains DM-RS.
    if (dmrs_pos >= 0) {
      i     = 1;
      l_ref = dmrs_pos;
      continue;
    }

    // Otherwise it is a valid symbol for PT-RS.
    symbol_mask.set(l_ref + i * L_ptrs);
    ++i;
  }

  // Return pattern.
  return ptrs_pattern{.rb_begin    = k_rb_ref + rb_begin,
                      .rb_end      = rb_begin + N_rb,
                      .rb_stride   = K_ptrs,
                      .re_offset   = {k_re_ref.begin(), k_re_ref.end()},
                      .symbol_mask = symbol_mask};
#endif
}

} // namespace srsran
