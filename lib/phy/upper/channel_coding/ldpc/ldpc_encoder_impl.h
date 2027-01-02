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

/// \file
/// \brief LDPC encoder - Declarations of algorithm template.
#pragma once

#include "ldpc_graph_impl.h"
#include "srsran/phy/upper/channel_coding/ldpc/ldpc_encoder.h"
#include "srsran/phy/upper/channel_coding/ldpc/ldpc_encoder_buffer.h"
#include "ldpc_luts_impl.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

/// \brief LDPC encoder implementation outline.
///
/// This class defines the main steps of the encoder algorithm by means of virtual methods. Derived classes provide
/// a number of implementations of these methods that leverage different instruction sets.
class ldpc_encoder_impl : public ldpc_encoder, private ldpc_encoder_buffer
{
public:
  // See interface for the documentation.
  ldpc_encoder_buffer& encode(const bit_buffer& input, const configuration& cfg) override
  {
    init(cfg);
    uint16_t message_length = bg_K * lifting_size;
    uint16_t cb_length      = bg_N_short * lifting_size;
    srsran_assert(input.size() == message_length,
                  "Input size ({}) and message length ({}) must be equal",
                  input.size(),
                  message_length);
    uint16_t min_codeblock_length = message_length + 4 * lifting_size;
    codeblock_length = std::max(cb_length + 2UL * lifting_size, static_cast<size_t>(min_codeblock_length));
#ifdef SRSRAN_USE_ZIG_PHY
    if (srsran_phy_zig_p4_ne_f64(static_cast<double>(codeblock_length % lifting_size), static_cast<double>(0)) != 0) {
#else
    if (codeblock_length % lifting_size != 0) {
#endif
      codeblock_length = (codeblock_length / lifting_size + 1) * lifting_size;
    }
    load_input(input);
    preprocess_systematic_bits();
    encode_high_rate();
    return *this;
  }

private:
  /// Initializes the encoder inner variables.
  void init(const configuration& cfg)
  {
    uint8_t  pos  = ldpc::get_lifting_size_position(cfg.lifting_size);
    unsigned skip = (cfg.base_graph == ldpc_base_graph_type::BG2) ? ldpc::NOF_LIFTING_SIZES : 0;
    current_graph = &ldpc::graph_array[skip + pos];
    bg_N_full     = current_graph->get_nof_BG_var_nodes_full();
    bg_N_short    = current_graph->get_nof_BG_var_nodes_short();
    bg_M          = current_graph->get_nof_BG_check_nodes();
    bg_K          = current_graph->get_nof_BG_info_nodes();
    srsran_assert(bg_K == bg_N_full - bg_M, "Invalid value for bg_K");
    lifting_size = static_cast<uint16_t>(cfg.lifting_size);
    select_strategy();
  }
  /// Selects the appropriate encoding strategy.
  virtual void select_strategy() {}
  /// Loads the input bits into the inner register.
  virtual void load_input(const bit_buffer& in) = 0;
  /// Computes some intermediate variables required by the actual encoding.
  virtual void preprocess_systematic_bits() = 0;
  /// Computes the shortest possible codeword (systematic part plus high-rate region, that is the first
  /// 4 x lifting size redundancy bits).
  virtual void encode_high_rate() = 0;
  // See ldpc_encoder_buffer interface for documentation.
  virtual void write_codeblock(span<uint8_t> data, unsigned offset) const override = 0;
  // See ldpc_encoder_buffer interface for documentation.
  unsigned get_codeblock_length() const override { return bg_N_short * lifting_size; }

protected:
  /// Number of base graph parity nodes in the high-rate region.
  static constexpr unsigned bg_hr_parity_nodes = 4;
  /// Pointer to the Tanner graph (~ parity check matrix) used by the encoding algorithm.
  const ldpc_graph_impl* current_graph = nullptr;
  /// Lifting size as a natural number (as opposed to an element from srsran::ldpc::lifting_size_t).
  uint16_t lifting_size = 2;
  /// Total number of base graph variable nodes in the current graph.
  uint16_t bg_N_full = 68;
  /// Number of base graph variable nodes after shortening.
  uint16_t bg_N_short = 66;
  /// Number of base graph check nodes.
  uint16_t bg_M = 46;
  /// Number of base graph variable nodes corresponding to information bits.
  uint16_t bg_K = 22;
  /// \brief Number of encoded bits needed to fill the output vector.
  ///
  /// Instead of computing all the variable nodes, the encoder can work with just enough bits
  /// to fill the vector returned by the ldpc_encoder_impl::encode function. It is a multiple of the lifting size.
  uint16_t codeblock_length = 52;
};

} // namespace srsran
