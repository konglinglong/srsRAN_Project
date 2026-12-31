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

#include "../../../../lib/ofh/compression/iq_compression_bfp_impl.h"
#include "../../../../lib/ofh/compression/packing_utils_generic.h"
#include "srsran/adt/bit_buffer.h"
#include "srsran/ofh/compression/compression_factory.h"
#include "srsran/ofh/compression/compression_properties.h"
#include "srsran/ran/resource_block.h"
#include "srsran/srslog/srslog.h"
#include "srsran/srsvec/conversion.h"
#include <gtest/gtest.h>

using namespace srsran;
using namespace ofh;

namespace {

class test_bfp_impl : public iq_compression_bfp_impl
{
public:
  using iq_compression_bfp_impl::determine_exponent;
};

} // namespace

TEST(ofh_compression_helpers_test, pack_and_unpack_bits)
{
  const int16_t samples[] = {0x05, -1, 0x12};
  uint8_t       bytes[3]  = {0, 0, 0};
  bit_buffer    buffer    = bit_buffer::from_bytes(bytes);
  pack_bytes(buffer, samples, 8);
  ASSERT_EQ(bytes[0], 0x05);
  ASSERT_EQ(bytes[1], 0xFF);
  ASSERT_EQ(bytes[2], 0x12);
  bit_buffer_reader reader = bit_buffer_reader::from_bytes(bytes);
  ASSERT_EQ(unpack_bits(reader, 0, 8), 0x05);
  ASSERT_EQ(unpack_bits(reader, 8, 8), 255);
  ASSERT_EQ(unpack_bits(reader, 16, 8), 0x12);

  uint8_t tail[1] = {0xFF};
  const int16_t small[] = {0x0F};
  bit_buffer tail_buffer = bit_buffer::from_bytes(tail);
  pack_bytes(tail_buffer, small, 5);
  ASSERT_EQ(tail[0], 0x78);
}

TEST(ofh_compression_helpers_test, bfp_exponent)
{
  using bfp = test_bfp_impl;
  ASSERT_EQ(bfp::determine_exponent(0, 9), 0);
  ASSERT_EQ(bfp::determine_exponent(255, 9), 0);
  ASSERT_EQ(bfp::determine_exponent(256, 9), 1);
  ASSERT_EQ(bfp::determine_exponent(32767, 9), 7);
  ASSERT_EQ(bfp::determine_exponent(32767, 16), 0);
}

TEST(ofh_compression_helpers_test, bfp_compress_decompress_generic)
{
  srslog::basic_logger& logger = srslog::fetch_basic_logger("OFH_COMP_TEST", false);
  std::unique_ptr<iq_compressor> compressor =
      create_iq_compressor(compression_type::BFP, logger, 1.0F, "generic");
  std::unique_ptr<iq_decompressor> decompressor =
      create_iq_decompressor(compression_type::BFP, logger, "generic");
  ASSERT_NE(compressor, nullptr);
  ASSERT_NE(decompressor, nullptr);

  const unsigned        nof_prbs = 4;
  ru_compression_params params = {compression_type::BFP, 9};
  std::vector<cf_t>     input(nof_prbs * NOF_SUBCARRIERS_PER_RB);
  for (unsigned i = 0; i != input.size(); ++i) {
    input[i] = cf_t(std::sin(0.13F * static_cast<float>(i)), std::cos(0.07F * static_cast<float>(i)));
  }
  std::vector<cbf16_t> input_bf16(input.size());
  srsvec::convert(input_bf16, input);

  std::vector<uint8_t> compressed(nof_prbs * get_compressed_prb_size(params).value());
  compressor->compress(compressed, input_bf16, params);

  std::vector<cbf16_t> output(input.size());
  decompressor->decompress(output, compressed, params);
  std::vector<cf_t> output_cf(output.size());
  srsvec::convert(output_cf, output);

  const float resolution = 2.0F / (1U << (params.data_width - 1)) + 1.0F / 256.0F;
  for (unsigned i = 0; i != input.size(); ++i) {
    ASSERT_NEAR(std::real(input[i]), std::real(output_cf[i]), resolution);
    ASSERT_NEAR(std::imag(input[i]), std::imag(output_cf[i]), resolution);
  }

  // Zero input must roundtrip exactly.
  std::fill(input_bf16.begin(), input_bf16.end(), cbf16_t{});
  compressor->compress(compressed, input_bf16, params);
  decompressor->decompress(output, compressed, params);
  for (const cbf16_t& sample : output) {
    ASSERT_EQ(sample, cbf16_t{});
  }
}

TEST(ofh_compression_helpers_test, none_compress_decompress_generic)
{
  srslog::basic_logger& logger = srslog::fetch_basic_logger("OFH_COMP_TEST", false);
  std::unique_ptr<iq_compressor> compressor =
      create_iq_compressor(compression_type::none, logger, 1.0F, "generic");
  std::unique_ptr<iq_decompressor> decompressor =
      create_iq_decompressor(compression_type::none, logger, "generic");
  ASSERT_NE(compressor, nullptr);
  ASSERT_NE(decompressor, nullptr);

  const unsigned        nof_prbs = 2;
  ru_compression_params params = {compression_type::none, 16};
  std::vector<cbf16_t>  input(nof_prbs * NOF_SUBCARRIERS_PER_RB);
  for (unsigned i = 0; i != input.size(); ++i) {
    input[i] = cbf16_t(static_cast<float>(i) / 100.0F, -static_cast<float>(i) / 200.0F);
  }
  std::vector<uint8_t> compressed(nof_prbs * get_compressed_prb_size(params).value());
  compressor->compress(compressed, input, params);
  std::vector<cbf16_t> output(input.size());
  decompressor->decompress(output, compressed, params);
  std::vector<cf_t> input_cf(input.size());
  std::vector<cf_t> output_cf(output.size());
  srsvec::convert(input_cf, input);
  srsvec::convert(output_cf, output);
  for (unsigned i = 0; i != input.size(); ++i) {
    ASSERT_NEAR(std::real(input_cf[i]), std::real(output_cf[i]), 1.0F / 128.0F);
    ASSERT_NEAR(std::imag(input_cf[i]), std::imag(output_cf[i]), 1.0F / 128.0F);
  }
}
