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

#include "srsran/ran/precoding/precoding_codebooks.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(precoding_codebooks_test, one_port_all_ports_identity)
{
  const precoding_weight_matrix single = make_single_port();
  EXPECT_EQ(single.get_nof_layers(), 1U);
  EXPECT_EQ(single.get_nof_ports(), 1U);
  EXPECT_EQ(single.get_coefficient(0, 0), cf_t(1.0F, 0.0F));

  const precoding_weight_matrix selected = make_one_layer_one_port(4, 2);
  EXPECT_EQ(selected.get_nof_layers(), 1U);
  EXPECT_EQ(selected.get_nof_ports(), 4U);
  for (unsigned p = 0; p != 4; ++p) {
    EXPECT_EQ(selected.get_coefficient(0, p), cf_t(p == 2 ? 1.0F : 0.0F, 0.0F));
  }

  const precoding_weight_matrix all = make_one_layer_all_ports(4);
  for (unsigned p = 0; p != 4; ++p) {
    EXPECT_NEAR(all.get_coefficient(0, p).real(), 0.5F, 1e-6F);
    EXPECT_EQ(all.get_coefficient(0, p).imag(), 0.0F);
  }

  const precoding_weight_matrix identity = make_identity(2);
  EXPECT_EQ(identity.get_nof_layers(), 2U);
  EXPECT_EQ(identity.get_nof_ports(), 2U);
  EXPECT_NEAR(identity.get_coefficient(0, 0).real(), 0.70710678F, 1e-6F);
  EXPECT_EQ(identity.get_coefficient(0, 1), cf_t(0.0F, 0.0F));
  EXPECT_EQ(identity.get_coefficient(1, 0), cf_t(0.0F, 0.0F));
  EXPECT_NEAR(identity.get_coefficient(1, 1).real(), 0.70710678F, 1e-6F);
}

TEST(precoding_codebooks_test, two_port_codebooks)
{
  const precoding_weight_matrix cb0 = make_one_layer_two_ports(0);
  EXPECT_NEAR(cb0.get_coefficient(0, 0).real(), 0.70710678F, 1e-6F);
  EXPECT_NEAR(cb0.get_coefficient(0, 1).real(), 0.70710678F, 1e-6F);
  EXPECT_EQ(cb0.get_coefficient(0, 1).imag(), 0.0F);

  const precoding_weight_matrix cb1 = make_one_layer_two_ports(1);
  EXPECT_NEAR(cb1.get_coefficient(0, 0).real(), 0.70710678F, 1e-6F);
  EXPECT_NEAR(cb1.get_coefficient(0, 1).imag(), 0.70710678F, 1e-6F);

  const precoding_weight_matrix cb2 = make_one_layer_two_ports(2);
  EXPECT_NEAR(cb2.get_coefficient(0, 1).real(), -0.70710678F, 1e-6F);

  const precoding_weight_matrix cb3 = make_one_layer_two_ports(3);
  EXPECT_NEAR(cb3.get_coefficient(0, 1).imag(), -0.70710678F, 1e-6F);

  const precoding_weight_matrix tl0 = make_two_layer_two_ports(0);
  EXPECT_EQ(tl0.get_nof_layers(), 2U);
  EXPECT_EQ(tl0.get_nof_ports(), 2U);
  EXPECT_EQ(tl0.get_coefficient(0, 0), cf_t(0.5F, 0.0F));
  EXPECT_EQ(tl0.get_coefficient(0, 1), cf_t(0.5F, 0.0F));
  EXPECT_EQ(tl0.get_coefficient(1, 0), cf_t(0.5F, 0.0F));
  EXPECT_EQ(tl0.get_coefficient(1, 1), cf_t(-0.5F, 0.0F));

  const precoding_weight_matrix tl1 = make_two_layer_two_ports(1);
  EXPECT_EQ(tl1.get_coefficient(1, 0), cf_t(0.0F, 0.5F));
  EXPECT_EQ(tl1.get_coefficient(1, 1), cf_t(0.0F, -0.5F));
}

TEST(precoding_codebooks_test, four_port_one_and_two_layers)
{
  const precoding_weight_matrix one = make_one_layer_four_ports_type1_sp_mode1(0, 0);
  EXPECT_EQ(one.get_nof_layers(), 1U);
  EXPECT_EQ(one.get_nof_ports(), 4U);
  for (unsigned p = 0; p != 4; ++p) {
    EXPECT_NEAR(one.get_coefficient(0, p).real(), 0.5F, 1e-6F);
    EXPECT_NEAR(one.get_coefficient(0, p).imag(), 0.0F, 1e-6F);
  }

  const precoding_weight_matrix beam4 = make_one_layer_four_ports_type1_sp_mode1(4, 2);
  EXPECT_NEAR(beam4.get_coefficient(0, 0).real(), 0.5F, 1e-5F);
  EXPECT_NEAR(beam4.get_coefficient(0, 1).real(), -0.5F, 1e-5F);
  EXPECT_NEAR(beam4.get_coefficient(0, 2).real(), -0.5F, 1e-5F);
  EXPECT_NEAR(beam4.get_coefficient(0, 3).real(), 0.5F, 1e-5F);

  const precoding_weight_matrix two = make_two_layer_four_ports_type1_sp_mode1(0, 0, 0);
  EXPECT_EQ(two.get_nof_layers(), 2U);
  EXPECT_EQ(two.get_nof_ports(), 4U);
  const float s2 = 0.35355339F;
  EXPECT_NEAR(two.get_coefficient(0, 0).real(), s2, 1e-5F);
  EXPECT_NEAR(two.get_coefficient(0, 3).real(), s2, 1e-5F);
  EXPECT_NEAR(two.get_coefficient(1, 0).real(), s2, 1e-5F);
  EXPECT_NEAR(two.get_coefficient(1, 2).real(), -s2, 1e-5F);
}

TEST(precoding_codebooks_test, four_port_three_and_four_layers)
{
  const float s3 = 1.0F / std::sqrt(12.0F);
  const precoding_weight_matrix three = make_three_layer_four_ports_type1_sp(0, 0);
  EXPECT_EQ(three.get_nof_layers(), 3U);
  EXPECT_EQ(three.get_nof_ports(), 4U);
  EXPECT_NEAR(three.get_coefficient(0, 0).real(), s3, 1e-5F);
  EXPECT_NEAR(three.get_coefficient(1, 0).real(), s3, 1e-5F);
  EXPECT_NEAR(three.get_coefficient(1, 1).real(), -s3, 1e-5F);
  EXPECT_NEAR(three.get_coefficient(2, 2).real(), -s3, 1e-5F);

  const precoding_weight_matrix four = make_four_layer_four_ports_type1_sp(0, 0);
  EXPECT_EQ(four.get_nof_layers(), 4U);
  EXPECT_EQ(four.get_nof_ports(), 4U);
  EXPECT_NEAR(four.get_coefficient(0, 0).real(), 0.25F, 1e-6F);
  EXPECT_NEAR(four.get_coefficient(1, 1).real(), -0.25F, 1e-6F);
  EXPECT_NEAR(four.get_coefficient(2, 3).real(), -0.25F, 1e-6F);
  EXPECT_NEAR(four.get_coefficient(3, 3).real(), 0.25F, 1e-6F);
}
