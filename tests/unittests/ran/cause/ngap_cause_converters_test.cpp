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

#include "srsran/ran/cause/ngap_cause_converters.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(ngap_cause_converters_test, to_f1ap)
{
  f1ap_cause_t converted = ngap_to_f1ap_cause(ngap_cause_t{ngap_cause_radio_network_t::interaction_with_other_proc});
  ASSERT_TRUE(std::holds_alternative<f1ap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<f1ap_cause_radio_network_t>(converted), f1ap_cause_radio_network_t::unspecified);

  converted = ngap_to_f1ap_cause(ngap_cause_t{ngap_cause_transport_t::transport_res_unavailable});
  ASSERT_TRUE(std::holds_alternative<f1ap_cause_transport_t>(converted));
  EXPECT_EQ(std::get<f1ap_cause_transport_t>(converted), f1ap_cause_transport_t::transport_res_unavailable);

  converted = ngap_to_f1ap_cause(ngap_cause_t{ngap_cause_transport_t::unspecified});
  ASSERT_TRUE(std::holds_alternative<f1ap_cause_transport_t>(converted));
  EXPECT_EQ(std::get<f1ap_cause_transport_t>(converted), f1ap_cause_transport_t::unspecified);

  converted = ngap_to_f1ap_cause(ngap_cause_t{cause_nas_t::normal_release});
  ASSERT_TRUE(std::holds_alternative<f1ap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<f1ap_cause_radio_network_t>(converted), f1ap_cause_radio_network_t::normal_release);

  converted = ngap_to_f1ap_cause(ngap_cause_t{cause_nas_t::authentication_fail});
  ASSERT_TRUE(std::holds_alternative<f1ap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<f1ap_cause_radio_network_t>(converted), f1ap_cause_radio_network_t::unspecified);

  converted = ngap_to_f1ap_cause(ngap_cause_t{cause_nas_t::deregister});
  ASSERT_TRUE(std::holds_alternative<f1ap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<f1ap_cause_radio_network_t>(converted), f1ap_cause_radio_network_t::normal_release);

  converted = ngap_to_f1ap_cause(ngap_cause_t{cause_protocol_t::semantic_error});
  ASSERT_TRUE(std::holds_alternative<cause_protocol_t>(converted));
  EXPECT_EQ(std::get<cause_protocol_t>(converted), cause_protocol_t::semantic_error);

  converted = ngap_to_f1ap_cause(ngap_cause_t{ngap_cause_misc_t::unspecified});
  ASSERT_TRUE(std::holds_alternative<cause_misc_t>(converted));
  EXPECT_EQ(std::get<cause_misc_t>(converted), cause_misc_t::unspecified);
}

TEST(ngap_cause_converters_test, to_e1ap)
{
  e1ap_cause_t converted = ngap_to_e1ap_cause(ngap_cause_t{ngap_cause_radio_network_t::res_not_available_for_the_slice});
  ASSERT_TRUE(std::holds_alternative<e1ap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<e1ap_cause_radio_network_t>(converted), e1ap_cause_radio_network_t::unspecified);

  converted = ngap_to_e1ap_cause(ngap_cause_t{ngap_cause_transport_t::transport_res_unavailable});
  ASSERT_TRUE(std::holds_alternative<e1ap_cause_transport_t>(converted));
  EXPECT_EQ(std::get<e1ap_cause_transport_t>(converted), e1ap_cause_transport_t::transport_res_unavailable);

  converted = ngap_to_e1ap_cause(ngap_cause_t{ngap_cause_transport_t::unspecified});
  ASSERT_TRUE(std::holds_alternative<e1ap_cause_transport_t>(converted));
  EXPECT_EQ(std::get<e1ap_cause_transport_t>(converted), e1ap_cause_transport_t::unspecified);

  converted = ngap_to_e1ap_cause(ngap_cause_t{cause_nas_t::normal_release});
  ASSERT_TRUE(std::holds_alternative<e1ap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<e1ap_cause_radio_network_t>(converted), e1ap_cause_radio_network_t::normal_release);

  converted = ngap_to_e1ap_cause(ngap_cause_t{cause_nas_t::authentication_fail});
  ASSERT_TRUE(std::holds_alternative<e1ap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<e1ap_cause_radio_network_t>(converted), e1ap_cause_radio_network_t::unspecified);

  converted = ngap_to_e1ap_cause(ngap_cause_t{cause_nas_t::deregister});
  ASSERT_TRUE(std::holds_alternative<e1ap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<e1ap_cause_radio_network_t>(converted), e1ap_cause_radio_network_t::normal_release);

  converted = ngap_to_e1ap_cause(ngap_cause_t{cause_protocol_t::unspecified});
  ASSERT_TRUE(std::holds_alternative<cause_protocol_t>(converted));
  EXPECT_EQ(std::get<cause_protocol_t>(converted), cause_protocol_t::unspecified);

  converted = ngap_to_e1ap_cause(ngap_cause_t{ngap_cause_misc_t::hardware_fail});
  ASSERT_TRUE(std::holds_alternative<cause_misc_t>(converted));
  EXPECT_EQ(std::get<cause_misc_t>(converted), cause_misc_t::unspecified);
}
