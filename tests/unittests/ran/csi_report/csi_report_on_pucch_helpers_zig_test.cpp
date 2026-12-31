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

#include "srsran/ran/csi_report/csi_report_on_pucch_helpers.h"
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

void set_bits(csi_report_packed& packed, unsigned offset, unsigned width, unsigned value)
{
  for (unsigned i = 0; i != width; ++i) {
    packed.set(offset + i, ((value >> (width - 1 - i)) & 1U) != 0);
  }
}

} // namespace

TEST(csi_report_on_pucch_helpers_zig_test, part1_size_by_codebook)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::one;
  config.ri_restriction       = ri_restriction_type(1);
  config.ri_restriction.set(0, true);
  config.quantities = csi_report_quantities::cri_ri_pmi_cqi;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 7U);

  config.pmi_codebook   = pmi_codebook_type::two;
  config.ri_restriction = ri_restriction_type(2);
  config.ri_restriction.set(0, true);
  config.ri_restriction.set(1, true);
  config.quantities = csi_report_quantities::cri_ri_li_pmi_cqi;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 10U);

  config.pmi_codebook   = pmi_codebook_type::typeI_single_panel_4ports_mode1;
  config.ri_restriction = ri_restriction_type(4);
  config.ri_restriction.fill();
  config.nof_csi_rs_resources = 64;
  config.quantities           = csi_report_quantities::cri_ri_cqi;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 12U);

  config.quantities = csi_report_quantities::cri_ri_li_pmi_cqi;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 18U);
}

TEST(csi_report_on_pucch_helpers_zig_test, other_quantities)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 64;
  config.pmi_codebook         = pmi_codebook_type::typeI_single_panel_4ports_mode1;
  config.ri_restriction       = ri_restriction_type(4);
  config.ri_restriction.fill();
  config.quantities = csi_report_quantities::other;
  EXPECT_EQ(get_csi_report_pucch_size(config).part1_size.value(), 0U);
}

TEST(csi_report_on_pucch_helpers_zig_test, validate_payload_size_mismatch)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::one;
  config.ri_restriction       = ri_restriction_type(1);
  config.ri_restriction.set(0, true);
  config.quantities = csi_report_quantities::cri_ri_pmi_cqi;

  EXPECT_TRUE(validate_pucch_csi_payload(csi_report_packed(7), config));
  EXPECT_FALSE(validate_pucch_csi_payload(csi_report_packed(6), config));
}

TEST(csi_report_on_pucch_helpers_zig_test, validate_payload_ri_bounds)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::typeI_single_panel_4ports_mode1;
  config.ri_restriction       = ri_restriction_type(4);
  config.ri_restriction.set(0, true);
  config.ri_restriction.set(1, true);
  config.ri_restriction.set(2, true);
  config.quantities = csi_report_quantities::cri_ri_cqi;

  EXPECT_TRUE(validate_pucch_csi_payload(csi_report_packed(9), config));
  csi_report_packed out_of_bounds(9);
  out_of_bounds.set(3, true);
  out_of_bounds.set(4, true);
  EXPECT_FALSE(validate_pucch_csi_payload(out_of_bounds, config));
}

TEST(csi_report_on_pucch_helpers_zig_test, unpack_pucch_one_port)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::one;
  config.ri_restriction       = ri_restriction_type(1);
  config.ri_restriction.set(0, true);
  config.quantities = csi_report_quantities::cri_ri_pmi_cqi;

  const csi_report_data data = csi_report_unpack_pucch(make_packed(7, 0b1011010), config);
  EXPECT_TRUE(data.valid);
  ASSERT_TRUE(data.cri.has_value());
  EXPECT_EQ(data.cri.value(), 5U);
  ASSERT_TRUE(data.ri.has_value());
  EXPECT_EQ(data.ri.value().to_uint(), 1U);
  EXPECT_FALSE(data.li.has_value());
  EXPECT_FALSE(data.pmi.has_value());
  ASSERT_TRUE(data.first_tb_wideband_cqi.has_value());
  EXPECT_EQ(data.first_tb_wideband_cqi.value().value(), 10U);
}

TEST(csi_report_on_pucch_helpers_zig_test, unpack_pucch_two_port)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::two;
  config.ri_restriction       = ri_restriction_type(2);
  config.ri_restriction.set(0, true);
  config.ri_restriction.set(1, true);
  config.quantities = csi_report_quantities::cri_ri_li_pmi_cqi;

  const csi_report_data data = csi_report_unpack_pucch(make_packed(10, 0b0110101001), config);
  ASSERT_TRUE(data.cri.has_value());
  EXPECT_EQ(data.cri.value(), 3U);
  ASSERT_TRUE(data.ri.has_value());
  EXPECT_EQ(data.ri.value().to_uint(), 1U);
  ASSERT_TRUE(data.li.has_value());
  EXPECT_EQ(data.li.value().value(), 0U);
  ASSERT_TRUE(data.pmi.has_value());
  ASSERT_TRUE(std::holds_alternative<csi_report_pmi::two_antenna_port>(data.pmi->type));
  EXPECT_EQ(std::get<csi_report_pmi::two_antenna_port>(data.pmi->type).pmi, 2U);
  ASSERT_TRUE(data.first_tb_wideband_cqi.has_value());
  EXPECT_EQ(data.first_tb_wideband_cqi.value().value(), 9U);
}

TEST(csi_report_on_pucch_helpers_zig_test, unpack_pucch_four_port_padding)
{
  csi_report_configuration config{};
  config.nof_csi_rs_resources = 8;
  config.pmi_codebook         = pmi_codebook_type::typeI_single_panel_4ports_mode1;
  config.ri_restriction       = ri_restriction_type(4);
  config.ri_restriction.set(0, true);
  config.ri_restriction.set(1, true);
  config.ri_restriction.set(3, true);
  config.quantities = csi_report_quantities::cri_ri_pmi_cqi;

  csi_report_packed packed(14);
  set_bits(packed, 0, 3, 6);  // CRI
  set_bits(packed, 3, 2, 2);  // RI packed index 2 -> RI = 4
  set_bits(packed, 5, 1, 1);  // padding
  set_bits(packed, 6, 3, 5);  // i_1_1
  set_bits(packed, 9, 1, 1);  // i_2 (RI > 1 but i_1_3 width 0)
  set_bits(packed, 10, 4, 9); // wideband CQI

  const csi_report_data data = csi_report_unpack_pucch(packed, config);
  ASSERT_TRUE(data.cri.has_value());
  EXPECT_EQ(data.cri.value(), 6U);
  ASSERT_TRUE(data.ri.has_value());
  EXPECT_EQ(data.ri.value().to_uint(), 4U);
  ASSERT_TRUE(data.pmi.has_value());
  ASSERT_TRUE(std::holds_alternative<csi_report_pmi::typeI_single_panel_4ports_mode1>(data.pmi->type));
  const auto& pmi = std::get<csi_report_pmi::typeI_single_panel_4ports_mode1>(data.pmi->type);
  EXPECT_EQ(pmi.i_1_1, 5U);
  ASSERT_TRUE(pmi.i_1_3.has_value());
  EXPECT_EQ(pmi.i_1_3.value(), 0U);
  EXPECT_EQ(pmi.i_2, 1U);
  ASSERT_TRUE(data.first_tb_wideband_cqi.has_value());
  EXPECT_EQ(data.first_tb_wideband_cqi.value().value(), 9U);
}
