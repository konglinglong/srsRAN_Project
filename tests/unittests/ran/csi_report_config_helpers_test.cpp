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

#include "srsran/ran/csi_report/csi_report_config_helpers.h"
#include "srsran/ran/csi_rs/codebook_config.h"
#include <gtest/gtest.h>

using namespace srsran;

TEST(csi_report_config_helpers_test, create_configuration)
{
  csi_meas_config meas{};
  meas.csi_report_cfg_list.emplace_back();
  auto& rep = meas.csi_report_cfg_list[0];
  rep.res_for_channel_meas = static_cast<csi_res_config_id_t>(0);
  rep.report_qty_type      = csi_report_config::report_quantity_type_t::cri_ri_cqi;
  rep.report_cfg_type      = csi_report_config::aperiodic_report{};
  rep.codebook_cfg         = codebook_config{};
  auto& type1 = std::get<codebook_config::type1>(rep.codebook_cfg->codebook_type);
  auto& panel = std::get<codebook_config::type1::single_panel>(type1.sub_type);
  panel.nof_antenna_ports = codebook_config::type1::single_panel::more_than_two_antenna_ports{};
  panel.typei_single_panel_ri_restriction = ri_restriction_type(8);
  panel.typei_single_panel_ri_restriction.set(0);

  meas.csi_res_cfg_list.emplace_back();
  auto& res_cfg = meas.csi_res_cfg_list[0];
  std::get<csi_resource_config::nzp_csi_rs_ssb>(res_cfg.csi_rs_res_set_list)
      .nzp_csi_rs_res_set_list.push_back(static_cast<nzp_csi_rs_res_set_id_t>(0));

  meas.nzp_csi_rs_res_set_list.emplace_back();
  auto& res_set = meas.nzp_csi_rs_res_set_list[0];
  res_set.res_set_id = static_cast<nzp_csi_rs_res_set_id_t>(0);
  res_set.nzp_csi_rs_res.push_back(static_cast<nzp_csi_rs_res_id_t>(0));
  res_set.nzp_csi_rs_res.push_back(static_cast<nzp_csi_rs_res_id_t>(1));
  res_set.nzp_csi_rs_res.push_back(static_cast<nzp_csi_rs_res_id_t>(2));

  const csi_report_configuration cfg = create_csi_report_configuration(meas);
  EXPECT_EQ(cfg.nof_csi_rs_resources, 3U);
  EXPECT_EQ(cfg.pmi_codebook, pmi_codebook_type::typeI_single_panel_4ports_mode1);
  EXPECT_EQ(cfg.quantities, csi_report_quantities::cri_ri_cqi);
  EXPECT_TRUE(cfg.ri_restriction.test(0));
  EXPECT_EQ(cfg.ri_restriction.count(), 1U);
}

TEST(csi_report_config_helpers_test, is_valid)
{
  csi_report_configuration cfg{};
  cfg.nof_csi_rs_resources = 4;
  cfg.pmi_codebook         = pmi_codebook_type::two;
  cfg.ri_restriction       = ri_restriction_type(8);
  cfg.ri_restriction.set(0);
  cfg.ri_restriction.set(1);
  cfg.quantities = csi_report_quantities::cri_ri_cqi;
  EXPECT_TRUE(is_valid(cfg));

  cfg.ri_restriction.set(2);
  EXPECT_FALSE(is_valid(cfg));
  cfg.ri_restriction = ri_restriction_type(1);
  cfg.ri_restriction.set(0);
  EXPECT_FALSE(is_valid(cfg));
  cfg.pmi_codebook = pmi_codebook_type::other;
  EXPECT_FALSE(is_valid(cfg));
  cfg.pmi_codebook = pmi_codebook_type::one;
  cfg.quantities   = csi_report_quantities::other;
  EXPECT_FALSE(is_valid(cfg));
  cfg.quantities           = csi_report_quantities::cri_ri_pmi_cqi;
  cfg.nof_csi_rs_resources = 65;
  EXPECT_FALSE(is_valid(cfg));
  cfg.nof_csi_rs_resources = 0;
  EXPECT_FALSE(is_valid(cfg));
}

TEST(csi_report_config_helpers_test, is_pusch_configured)
{
  csi_meas_config meas{};
  meas.csi_report_cfg_list.emplace_back();
  meas.csi_report_cfg_list[0].report_cfg_type = csi_report_config::periodic_or_semi_persistent_report_on_pucch{};
  EXPECT_FALSE(is_pusch_configured(meas));

  meas.csi_report_cfg_list[0].report_cfg_type = csi_report_config::semi_persistent_report_on_pusch{};
  EXPECT_TRUE(is_pusch_configured(meas));

  meas.csi_report_cfg_list[0].report_cfg_type = csi_report_config::aperiodic_report{};
  EXPECT_TRUE(is_pusch_configured(meas));
}
