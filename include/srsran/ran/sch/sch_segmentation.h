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

#include "srsran/phy/upper/channel_coding/ldpc/ldpc.h"
#include "srsran/ran/sch/ldpc_base_graph.h"
#include "srsran/support/srsran_assert.h"
#include "srsran/support/units.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

/// Collects Shared Channel (SCH) parameters derived from the transport block size and the target code rate.
struct sch_information {
  /// Codeblock CRC size.
  static constexpr units::bits CB_CRC_SIZE{24};
  /// Transport block CRC size {16, 24}.
  units::bits tb_crc_size;
  /// LDPC base graph.
  ldpc_base_graph_type base_graph;
  /// Number of codeblocks {1, ..., 52}. Parameter \f$C\f$.
  unsigned nof_cb;
  /// Number of filler bits per codeblock. Parameter \f$F\f$.
  units::bits nof_filler_bits_per_cb;
  /// LDPC lifting size. Parameter \f$Z_c\f$.
  unsigned lifting_size;
  /// Number of bits per codeblock including filler bits. Parameter \f$K\f$.
  units::bits nof_bits_per_cb;
};

/// Gets the Shared Channel (SCH) derived parameters from the transport block size and target code rate, expressed as
/// \f$R\f$.
inline sch_information get_sch_segmentation_info(units::bits tbs, float target_code_rate)
{
#ifdef SRSRAN_USE_ZIG_RAN
  srsran_assert(target_code_rate > 0.F && target_code_rate < 1.F,
                "Invalid target code rate {}, expected a value between 0 and 1",
                target_code_rate);
  srsran_ran_zig_sch_segmentation_info zig_out{};
  const int rc = srsran_ran_zig_get_sch_segmentation_info(tbs.value(), target_code_rate, &zig_out);
  srsran_assert(rc != 0, "Invalid SCH segmentation parameters tbs={} rate={}", tbs.value(), target_code_rate);

  sch_information result;
  result.tb_crc_size            = units::bits(zig_out.tb_crc_size);
  result.base_graph             = static_cast<ldpc_base_graph_type>(zig_out.base_graph);
  result.nof_cb                 = zig_out.nof_cb;
  result.lifting_size           = zig_out.lifting_size;
  result.nof_bits_per_cb        = units::bits(zig_out.nof_bits_per_cb);
  result.nof_filler_bits_per_cb = units::bits(zig_out.nof_filler_bits_per_cb);
  return result;
#else

  srsran_assert(target_code_rate > 0.F && target_code_rate < 1.F,
                "Invalid target code rate {}, expected a value between 0 and 1",
                target_code_rate);

  sch_information result;

  // Calculate the transport block CRC size.
  result.tb_crc_size = ldpc::compute_tb_crc_size(tbs);

  // Select base graph.
  result.base_graph = get_ldpc_base_graph(target_code_rate, tbs);

  // Calculate the number of codeblocks.
  result.nof_cb = ldpc::compute_nof_codeblocks(tbs, result.base_graph);

  // Calculate the number of bits per codeblock.
  units::bits nof_payload_bits_per_cb((tbs + result.tb_crc_size).value() / result.nof_cb);
  if (result.nof_cb > 1) {
    nof_payload_bits_per_cb += sch_information::CB_CRC_SIZE;
  }

  // Calculate lifting size.
  result.lifting_size = ldpc::compute_lifting_size(tbs, result.base_graph, result.nof_cb);

  // Calculate the codeblock size.
  result.nof_bits_per_cb = ldpc::compute_codeblock_size(result.base_graph, result.lifting_size);

  // Calculate the number of filler bits per codeblock.
  result.nof_filler_bits_per_cb = result.nof_bits_per_cb - nof_payload_bits_per_cb;

  return result;
#endif
}

} // namespace srsran
