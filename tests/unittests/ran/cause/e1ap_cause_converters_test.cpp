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

#include "srsran/ran/cause/e1ap_cause_converters.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(e1ap_cause_converters_test, radio_network_and_transport)
{
  ngap_cause_t converted =
      e1ap_to_ngap_cause(e1ap_cause_t{e1ap_cause_radio_network_t::encryption_algorithms_not_supported});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_radio_network_t>(converted),
            ngap_cause_radio_network_t::encryption_and_or_integrity_protection_algorithms_not_supported);

  converted = e1ap_to_ngap_cause(e1ap_cause_t{e1ap_cause_radio_network_t::res_not_available_for_the_slice});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_radio_network_t>(converted),
            ngap_cause_radio_network_t::res_not_available_for_the_slice);

  converted = e1ap_to_ngap_cause(e1ap_cause_t{e1ap_cause_radio_network_t::meas_not_supported_for_the_obj});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_radio_network_t>(converted), ngap_cause_radio_network_t::unspecified);

  converted = e1ap_to_ngap_cause(e1ap_cause_t{e1ap_cause_transport_t::unspecified});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_transport_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_transport_t>(converted), ngap_cause_transport_t::transport_res_unavailable);

  converted = e1ap_to_ngap_cause(e1ap_cause_t{e1ap_cause_transport_t::transport_res_unavailable});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_transport_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_transport_t>(converted), ngap_cause_transport_t::unspecified);

  converted = e1ap_to_ngap_cause(e1ap_cause_t{e1ap_cause_transport_t::unknown_tnl_address_for_iab});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_transport_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_transport_t>(converted), ngap_cause_transport_t::unspecified);
}

TEST(e1ap_cause_converters_test, protocol_and_misc)
{
  ngap_cause_t converted = e1ap_to_ngap_cause(e1ap_cause_t{cause_protocol_t::semantic_error});
  ASSERT_TRUE(std::holds_alternative<cause_protocol_t>(converted));
  EXPECT_EQ(std::get<cause_protocol_t>(converted), cause_protocol_t::semantic_error);

  converted = e1ap_to_ngap_cause(e1ap_cause_t{cause_misc_t::hardware_fail});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_misc_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_misc_t>(converted), ngap_cause_misc_t::hardware_fail);

  converted = e1ap_to_ngap_cause(e1ap_cause_t{cause_misc_t::unspecified});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_misc_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_misc_t>(converted), ngap_cause_misc_t::unspecified);
}
