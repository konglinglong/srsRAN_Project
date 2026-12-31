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

#include "srsran/ran/cause/f1ap_cause_converters.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(f1ap_cause_converters_test, to_ngap)
{
  ngap_cause_t converted = f1ap_to_ngap_cause(f1ap_cause_t{f1ap_cause_radio_network_t::rl_fail_rlc});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_radio_network_t>(converted), ngap_cause_radio_network_t::radio_conn_with_ue_lost);

  converted = f1ap_to_ngap_cause(f1ap_cause_t{f1ap_cause_radio_network_t::interaction_with_other_proc});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_radio_network_t>(converted), ngap_cause_radio_network_t::interaction_with_other_proc);

  converted = f1ap_to_ngap_cause(f1ap_cause_t{f1ap_cause_radio_network_t::no_radio_res_available});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_radio_network_t>(converted),
            ngap_cause_radio_network_t::no_radio_res_available_in_target_cell);

  converted = f1ap_to_ngap_cause(f1ap_cause_t{f1ap_cause_radio_network_t::cell_not_available});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_radio_network_t>(converted), ngap_cause_radio_network_t::cell_not_available);

  converted = f1ap_to_ngap_cause(f1ap_cause_t{f1ap_cause_radio_network_t::res_not_available_for_the_slice});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_radio_network_t>(converted),
            ngap_cause_radio_network_t::res_not_available_for_the_slice);

  converted = f1ap_to_ngap_cause(f1ap_cause_t{f1ap_cause_transport_t::unspecified});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_transport_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_transport_t>(converted), ngap_cause_transport_t::transport_res_unavailable);

  converted = f1ap_to_ngap_cause(f1ap_cause_t{f1ap_cause_transport_t::unknown_up_tnl_info_for_iab});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_transport_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_transport_t>(converted), ngap_cause_transport_t::unspecified);

  converted = f1ap_to_ngap_cause(f1ap_cause_t{cause_protocol_t::unspecified});
  ASSERT_TRUE(std::holds_alternative<cause_protocol_t>(converted));
  EXPECT_EQ(std::get<cause_protocol_t>(converted), cause_protocol_t::unspecified);

  converted = f1ap_to_ngap_cause(f1ap_cause_t{cause_misc_t::hardware_fail});
  ASSERT_TRUE(std::holds_alternative<ngap_cause_misc_t>(converted));
  EXPECT_EQ(std::get<ngap_cause_misc_t>(converted), ngap_cause_misc_t::hardware_fail);
}

TEST(f1ap_cause_converters_test, to_nrppa)
{
  nrppa_cause_t converted = f1ap_to_nrppa_cause(f1ap_cause_t{f1ap_cause_radio_network_t::rl_fail_rlc});
  ASSERT_TRUE(std::holds_alternative<nrppa_cause_radio_network_t>(converted));
  EXPECT_EQ(std::get<nrppa_cause_radio_network_t>(converted), nrppa_cause_radio_network_t::unspecified);

  converted = f1ap_to_nrppa_cause(f1ap_cause_t{f1ap_cause_transport_t::transport_res_unavailable});
  ASSERT_TRUE(std::holds_alternative<nrppa_cause_misc_t>(converted));
  EXPECT_EQ(std::get<nrppa_cause_misc_t>(converted), nrppa_cause_misc_t::unspecified);

  converted = f1ap_to_nrppa_cause(f1ap_cause_t{cause_protocol_t::semantic_error});
  ASSERT_TRUE(std::holds_alternative<nrppa_cause_protocol_t>(converted));
  EXPECT_EQ(std::get<nrppa_cause_protocol_t>(converted), nrppa_cause_protocol_t::semantic_error);

  converted = f1ap_to_nrppa_cause(f1ap_cause_t{cause_protocol_t::abstract_syntax_error_falsely_constructed_msg});
  ASSERT_TRUE(std::holds_alternative<nrppa_cause_protocol_t>(converted));
  EXPECT_EQ(std::get<nrppa_cause_protocol_t>(converted),
            nrppa_cause_protocol_t::abstract_syntax_error_falsely_constructed_msg);

  converted = f1ap_to_nrppa_cause(f1ap_cause_t{cause_protocol_t::unspecified});
  ASSERT_TRUE(std::holds_alternative<nrppa_cause_protocol_t>(converted));
  EXPECT_EQ(std::get<nrppa_cause_protocol_t>(converted), nrppa_cause_protocol_t::unspecified);

  converted = f1ap_to_nrppa_cause(f1ap_cause_t{cause_misc_t::om_intervention});
  ASSERT_TRUE(std::holds_alternative<nrppa_cause_misc_t>(converted));
  EXPECT_EQ(std::get<nrppa_cause_misc_t>(converted), nrppa_cause_misc_t::unspecified);
}
