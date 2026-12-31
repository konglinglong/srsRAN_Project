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
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
 * GNU Affero General Public License for more details.
 *
 * A copy of the GNU Affero General Public License can be found in
 * the LICENSE file in the top-level directory of this distribution
 * and at http://www.gnu.org/licenses/.
 *
 */

#include "modulation_mapper_lut_impl.h"
#include "srsran/adt/bit_buffer.h"
#include "srsran/srsvec/bit.h"
#include <cmath>
#include <gtest/gtest.h>
#include <vector>

using namespace srsran;

namespace {

dynamic_bit_buffer make_packed(unsigned nof_bits, std::initializer_list<uint8_t> bytes)
{
  std::vector<uint8_t> unpacked(nof_bits);
  std::vector<uint8_t> byte_vec(bytes);
  for (unsigned i = 0; i != nof_bits; ++i) {
    unpacked[i] = (byte_vec[i / 8] >> (7 - (i % 8))) & 1U;
  }
  dynamic_bit_buffer packed(nof_bits);
  srsvec::bit_pack(packed, unpacked);
  return packed;
}

void check_symbols(const std::vector<cf_t>& cf_symbols,
                   const std::vector<ci8_t>& ci8_symbols,
                   float                     scale,
                   const std::vector<cf_t>& expected)
{
  ASSERT_EQ(cf_symbols.size(), expected.size());
  ASSERT_EQ(ci8_symbols.size(), expected.size());
  for (unsigned i = 0; i != expected.size(); ++i) {
    EXPECT_NEAR(cf_symbols[i].real(), expected[i].real(), 2e-5) << "symbol " << i;
    EXPECT_NEAR(cf_symbols[i].imag(), expected[i].imag(), 2e-5) << "symbol " << i;
    EXPECT_NEAR(scale * static_cast<float>(ci8_symbols[i].real()), expected[i].real(), 2e-5) << "symbol " << i;
    EXPECT_NEAR(scale * static_cast<float>(ci8_symbols[i].imag()), expected[i].imag(), 2e-5) << "symbol " << i;
  }
}

TEST(ModulationMapperLutTest, SpecialSchemes)
{
  static constexpr float inv_sqrt2 = 0.70710678118654752440F;
  modulation_mapper_lut_impl modulator;

  // BPSK.
  dynamic_bit_buffer bits_bpsk = make_packed(4, {0b01100000});
  std::vector<cf_t>  cf(4);
  std::vector<ci8_t> ci8(4);
  modulator.modulate(span<cf_t>(cf), bits_bpsk, modulation_scheme::BPSK);
  float scale = modulator.modulate(span<ci8_t>(ci8), bits_bpsk, modulation_scheme::BPSK);
  check_symbols(cf,
                ci8,
                scale,
                {{inv_sqrt2, inv_sqrt2}, {-inv_sqrt2, -inv_sqrt2}, {-inv_sqrt2, -inv_sqrt2}, {inv_sqrt2, inv_sqrt2}});

  // pi/2-BPSK.
  dynamic_bit_buffer bits_pi2 = make_packed(4, {0b00110000});
  modulator.modulate(span<cf_t>(cf), bits_pi2, modulation_scheme::PI_2_BPSK);
  scale = modulator.modulate(span<ci8_t>(ci8), bits_pi2, modulation_scheme::PI_2_BPSK);
  check_symbols(cf,
                ci8,
                scale,
                {{inv_sqrt2, inv_sqrt2}, {-inv_sqrt2, inv_sqrt2}, {-inv_sqrt2, -inv_sqrt2}, {inv_sqrt2, -inv_sqrt2}});
}

TEST(ModulationMapperLutTest, QamTableSchemes)
{
  modulation_mapper_lut_impl modulator;

  // QPSK: 6 symbols, including a 2-symbol remainder after the 4-symbol byte loop.
  dynamic_bit_buffer bits_qpsk = make_packed(12, {0x1B, 0x90});
  std::vector<cf_t>  cf(6);
  std::vector<ci8_t> ci8(6);
  modulator.modulate(span<cf_t>(cf), bits_qpsk, modulation_scheme::QPSK);
  float scale = modulator.modulate(span<ci8_t>(ci8), bits_qpsk, modulation_scheme::QPSK);
  const float s = 0.70710678118654752440F;
  check_symbols(cf, ci8, scale, {{s, s}, {s, -s}, {-s, s}, {-s, -s}, {-s, s}, {s, -s}});

  // 16-QAM: 5 symbols, including a 1-symbol remainder.
  const float s16 = 0.3162277638912201F;
  dynamic_bit_buffer bits_16 = make_packed(20, {0x0F, 0x12, 0x30});
  cf.resize(5);
  ci8.resize(5);
  modulator.modulate(span<cf_t>(cf), bits_16, modulation_scheme::QAM16);
  scale = modulator.modulate(span<ci8_t>(ci8), bits_16, modulation_scheme::QAM16);
  check_symbols(cf,
                ci8,
                scale,
                {{s16, s16},
                 {-3 * s16, -3 * s16},
                 {s16, 3 * s16},
                 {3 * s16, s16},
                 {3 * s16, 3 * s16}});

  // 64-QAM: indices 0, 63, 1, 2.
  const float s64 = 0.15430335700511932F;
  dynamic_bit_buffer bits_64 = make_packed(24, {0x03, 0xF0, 0x42});
  cf.resize(4);
  ci8.resize(4);
  modulator.modulate(span<cf_t>(cf), bits_64, modulation_scheme::QAM64);
  scale = modulator.modulate(span<ci8_t>(ci8), bits_64, modulation_scheme::QAM64);
  check_symbols(cf,
                ci8,
                scale,
                {{3 * s64, 3 * s64}, {-7 * s64, -7 * s64}, {3 * s64, s64}, {s64, 3 * s64}});

  // 256-QAM: indices 0, 255, 1.
  const float s256 = 0.0766965001821518F;
  dynamic_bit_buffer bits_256 = make_packed(24, {0x00, 0xFF, 0x01});
  cf.resize(3);
  ci8.resize(3);
  modulator.modulate(span<cf_t>(cf), bits_256, modulation_scheme::QAM256);
  scale = modulator.modulate(span<ci8_t>(ci8), bits_256, modulation_scheme::QAM256);
  check_symbols(cf, ci8, scale, {{5 * s256, 5 * s256}, {-15 * s256, -15 * s256}, {5 * s256, 7 * s256}});
}

TEST(ModulationMapperLutTest, EmptyBuffer)
{
  modulation_mapper_lut_impl modulator;
  dynamic_bit_buffer packed(0);
  std::vector<cf_t>  cf;
  std::vector<ci8_t> ci8;
  modulator.modulate(span<cf_t>(cf), packed, modulation_scheme::QAM64);
  float scale = modulator.modulate(span<ci8_t>(ci8), packed, modulation_scheme::QAM64);
  EXPECT_GT(scale, 0.0F);
}

} // namespace
