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

#include "csi_report_on_puxch_helpers.h"
#include <gtest/gtest.h>

using namespace srsran;

namespace {

csi_report_packed make_packed(unsigned size, unsigned value)
{
  csi_report_packed packed(size);
  for (unsigned i = 0; i != size; ++i) {
    packed.set(i, ((value >> (size - 1 - i)) & 1U) != 0);
  }
  return packed;
}

} // namespace

TEST(csi_report_on_puxch_unpack_zig_test, wideband_cqi_and_two_port_pmi)
{
  const csi_report_packed cqi_packed = make_packed(4, 10);
  EXPECT_EQ(csi_report_unpack_wideband_cqi(cqi_packed).value(), 10U);

  const csi_report_packed pmi_packed = make_packed(4, 6);
  const csi_report_pmi pmi = csi_report_unpack_pmi(pmi_packed, pmi_codebook_type::two, 1U);
  ASSERT_TRUE(std::holds_alternative<csi_report_pmi::two_antenna_port>(pmi.type));
  EXPECT_EQ(std::get<csi_report_pmi::two_antenna_port>(pmi.type).pmi, 6U);
}

TEST(csi_report_on_puxch_unpack_zig_test, typeI_four_port_pmi)
{
  const csi_report_pmi ri1 = csi_report_unpack_pmi(
      make_packed(5, 22), pmi_codebook_type::typeI_single_panel_4ports_mode1, 1U);
  ASSERT_TRUE(std::holds_alternative<csi_report_pmi::typeI_single_panel_4ports_mode1>(ri1.type));
  const auto& ri1_fields = std::get<csi_report_pmi::typeI_single_panel_4ports_mode1>(ri1.type);
  EXPECT_EQ(ri1_fields.i_1_1, 5U);
  EXPECT_FALSE(ri1_fields.i_1_3.has_value());
  EXPECT_EQ(ri1_fields.i_2, 2U);

  const csi_report_pmi ri2 = csi_report_unpack_pmi(
      make_packed(5, 14), pmi_codebook_type::typeI_single_panel_4ports_mode1, 2U);
  ASSERT_TRUE(std::holds_alternative<csi_report_pmi::typeI_single_panel_4ports_mode1>(ri2.type));
  const auto& ri2_fields = std::get<csi_report_pmi::typeI_single_panel_4ports_mode1>(ri2.type);
  EXPECT_EQ(ri2_fields.i_1_1, 3U);
  ASSERT_TRUE(ri2_fields.i_1_3.has_value());
  EXPECT_EQ(ri2_fields.i_1_3.value(), 1U);
  EXPECT_EQ(ri2_fields.i_2, 0U);

  const csi_report_pmi ri3 = csi_report_unpack_pmi(
      make_packed(4, 5), pmi_codebook_type::typeI_single_panel_4ports_mode1, 3U);
  ASSERT_TRUE(std::holds_alternative<csi_report_pmi::typeI_single_panel_4ports_mode1>(ri3.type));
  const auto& ri3_fields = std::get<csi_report_pmi::typeI_single_panel_4ports_mode1>(ri3.type);
  EXPECT_EQ(ri3_fields.i_1_1, 2U);
  ASSERT_TRUE(ri3_fields.i_1_3.has_value());
  EXPECT_EQ(ri3_fields.i_1_3.value(), 0U);
  EXPECT_EQ(ri3_fields.i_2, 1U);
}

TEST(csi_report_on_puxch_unpack_zig_test, unpack_ri)
{
  ri_restriction_type restriction(8);
  restriction.set(0, true);
  restriction.set(2, true);
  restriction.set(3, true);

  EXPECT_EQ(csi_report_unpack_ri(csi_report_packed(0), restriction).to_uint(), 1U);
  EXPECT_EQ(csi_report_unpack_ri(make_packed(2, 1), restriction).to_uint(), 3U);
  EXPECT_EQ(csi_report_unpack_ri(make_packed(2, 2), restriction).to_uint(), 4U);
}
