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
/// \brief PDSCH encoder declaration.

#pragma once

#include "srsran/phy/upper/channel_coding/ldpc/ldpc_encoder.h"
#include "srsran/phy/upper/channel_coding/ldpc/ldpc_rate_matcher.h"
#include "srsran/phy/upper/channel_coding/ldpc/ldpc_segmenter_buffer.h"
#include "srsran/phy/upper/channel_coding/ldpc/ldpc_segmenter_tx.h"
#include "srsran/phy/upper/channel_processors/pdsch/pdsch_encoder.h"
#include "srsran/phy/upper/codeblock_metadata.h"
#include "srsran/ran/pdsch/pdsch_constants.h"
#include "srsran/srsvec/bit.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

/// Generic implementation of the PDSCH encoder.
class pdsch_encoder_impl : public pdsch_encoder
{
public:
  /// \brief Initializes the internal LDPC blocks.
  /// \param[in] seg Unique pointer to an LDPC segmenter.
  /// \param[in] enc Unique pointer to an LDPC encoder.
  /// \param[in] rm  Unique pointer to an LDPC rate matcher.
  pdsch_encoder_impl(std::unique_ptr<ldpc_segmenter_tx> seg,
                     std::unique_ptr<ldpc_encoder>      enc,
                     std::unique_ptr<ldpc_rate_matcher> rm) :
    segmenter(std::move(seg)), encoder(std::move(enc)), rate_matcher(std::move(rm))
  {
    srsran_assert(segmenter, "Invalid LDPC segmenter.");
    srsran_assert(encoder, "Invalid LDPC encoder.");
    srsran_assert(rate_matcher, "Invalid LDPC rate matcher.");
  }

  // See interface for the documentation.
  void encode(span<uint8_t> codeword, span<const uint8_t> transport_block, const configuration& config) override
  {
    segmenter_config segmenter_cfg;
    segmenter_cfg.base_graph     = config.base_graph;
    segmenter_cfg.rv             = config.rv;
    segmenter_cfg.mod            = config.mod;
    segmenter_cfg.Nref           = config.Nref;
    segmenter_cfg.nof_layers     = config.nof_layers;
    segmenter_cfg.nof_ch_symbols = config.nof_ch_symbols;
    const ldpc_segmenter_buffer& segment_buffer = segmenter->new_transmission(transport_block, segmenter_cfg);
    units::bits cb_size = segment_buffer.get_segment_length();
    cb_data.resize(cb_size.value());
    unsigned offset = 0;
    for (unsigned i_cb = 0, i_cb_end = segment_buffer.get_nof_codeblocks(); i_cb != i_cb_end; ++i_cb) {
      const codeblock_metadata cb_metadata = segment_buffer.get_cb_metadata(i_cb);
      segment_buffer.read_codeblock(cb_data, transport_block, i_cb);
      ldpc_encoder::configuration ldpc_config = {
          .base_graph   = cb_metadata.tb_common.base_graph,
          .lifting_size = cb_metadata.tb_common.lifting_size,
          .Nref         = cb_metadata.tb_common.Nref,
      };
      const ldpc_encoder_buffer& rm_buffer = encoder->encode(cb_data, ldpc_config);
      unsigned rm_length = segment_buffer.get_rm_length(i_cb);
      srsran_assert(offset + rm_length <= codeword.size(), "Wrong codeword length.");
      span<uint8_t> codeblock = span<uint8_t>(codeword).subspan(offset, rm_length);
      codeblock_packed.resize(rm_length);
      rate_matcher->rate_match(codeblock_packed, rm_buffer, cb_metadata);
      srsvec::bit_unpack(codeblock, codeblock_packed);
      offset += rm_length;
    }
  }

private:
  /// Pointer to an LDPC segmenter.
  std::unique_ptr<ldpc_segmenter_tx> segmenter;
  /// Pointer to an LDPC encoder.
  std::unique_ptr<ldpc_encoder> encoder;
  /// Pointer to an LDPC rate matcher.
  std::unique_ptr<ldpc_rate_matcher> rate_matcher;

  /// \brief Temporary codeblock message.
  ///
  /// It contains codeblock information bits, codeblock CRC (if applicable) and filler bits.
  static_bit_buffer<ldpc::MAX_CODEBLOCK_SIZE> cb_data;
  /// \brief Maximum codeblock length.
  ///
  /// This is the maximum length of an encoded codeblock, achievable with base graph 1 (rate 1/3).
  static constexpr units::bits MAX_CB_LENGTH{3 * MAX_SEG_LENGTH.value()};
  /// Buffer for storing temporary encoded and packed codeblock.
  static_bit_buffer<pdsch_constants::CODEWORD_MAX_SIZE.value()> codeblock_packed;
};

} // namespace srsran
