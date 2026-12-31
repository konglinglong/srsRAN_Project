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

#include "apps/units/o_cu_cp/cu_cp/cu_cp_config_translators.h"
#include "apps/units/o_cu_cp/cu_cp/cu_cp_unit_config.h"
#include "apps/units/o_cu_cp/cu_cp/cu_cp_unit_config_validator.h"
#include "srsran/ran/nr_cell_identity.h"
#include "srsran/ran/nr_band.h"
#include <gtest/gtest.h>
#include <variant>

using namespace srsran;

namespace {

cu_cp_unit_report_config make_valid_a1_report(unsigned id)
{
  cu_cp_unit_report_config report{};
  report.report_cfg_id                                      = id;
  report.report_type                                        = "event_triggered";
  report.event_triggered_report_type                        = "a1";
  report.meas_trigger_quantity                              = "rsrp";
  report.meas_trigger_quantity_threshold_db                 = -100;
  report.hysteresis_db                                      = 2;
  report.time_to_trigger_ms                                 = 100;
  return report;
}

cu_cp_unit_cell_config_item make_local_cell(gnb_id_t gnb_id, uint16_t sector)
{
  cu_cp_unit_cell_config_item cell{};
  cell.nr_cell_id = nr_cell_identity::create(gnb_id, sector).value().value();
  return cell;
}

cu_cp_unit_qos_config make_valid_am_qos()
{
  cu_cp_unit_qos_config qos{};
  qos.five_qi                            = uint_to_five_qi(9);
  qos.pdcp.tx.sn_field_length            = 12;
  qos.pdcp.tx.status_report_required     = false;
  qos.pdcp.rx.sn_field_length            = 12;
  qos.pdcp.rx.t_reordering               = 100;
  qos.pdcp.rx.out_of_order_delivery      = false;
  qos.rlc.mode                           = "am";
  qos.rlc.um.tx.sn_field_length          = 12;
  qos.rlc.um.tx.queue_size               = 4096;
  qos.rlc.um.rx.sn_field_length          = 12;
  qos.rlc.um.rx.t_reassembly             = 40;
  qos.rlc.am.tx.sn_field_length          = 18;
  qos.rlc.am.tx.t_poll_retx              = 45;
  qos.rlc.am.tx.max_retx_thresh          = 8;
  qos.rlc.am.tx.poll_pdu                 = 64;
  qos.rlc.am.tx.poll_byte                = 1000;
  qos.rlc.am.tx.queue_size               = 4096;
  qos.rlc.am.rx.sn_field_length          = 18;
  qos.rlc.am.rx.t_reassembly             = 100;
  qos.rlc.am.rx.t_status_prohibit        = 0;
  qos.rlc.am.rx.max_sn_per_status        = 0;
  return qos;
}

} // namespace

TEST(cu_cp_config_validator_app_test, default_configuration_passes)
{
  cu_cp_unit_config config;
  EXPECT_TRUE(validate_cu_cp_unit_config(config));
}

TEST(cu_cp_config_validator_app_test, security_preference_translation)
{
  cu_cp_unit_config config;
  config.security_config.nea_preference_list = " NEA2, nea0 ,NEA3,nea1";
  config.security_config.nia_preference_list = "NIA3, nia1, nia2";
  const srs_cu_cp::cu_cp_configuration out_cfg = generate_cu_cp_config(config);
  EXPECT_EQ(out_cfg.security.enc_algo_pref_list[0], security::ciphering_algorithm::nea2);
  EXPECT_EQ(out_cfg.security.enc_algo_pref_list[1], security::ciphering_algorithm::nea0);
  EXPECT_EQ(out_cfg.security.enc_algo_pref_list[2], security::ciphering_algorithm::nea3);
  EXPECT_EQ(out_cfg.security.enc_algo_pref_list[3], security::ciphering_algorithm::nea1);
  EXPECT_EQ(out_cfg.security.int_algo_pref_list[0], security::integrity_algorithm::nia3);
  EXPECT_EQ(out_cfg.security.int_algo_pref_list[1], security::integrity_algorithm::nia1);
  EXPECT_EQ(out_cfg.security.int_algo_pref_list[2], security::integrity_algorithm::nia2);
  EXPECT_EQ(out_cfg.security.int_algo_pref_list[3], security::integrity_algorithm::nia0);
}

TEST(cu_cp_config_validator_app_test, event_trigger_report_translation)
{
  cu_cp_unit_config config;
  cu_cp_unit_report_config a5{};
  a5.report_cfg_id = 1;
  a5.report_type = "event_triggered";
  a5.event_triggered_report_type = "a5";
  a5.meas_trigger_quantity = "sinr";
  a5.meas_trigger_quantity_threshold_db = -80;
  a5.meas_trigger_quantity_threshold_2_db = -70;
  a5.hysteresis_db = 3;
  a5.time_to_trigger_ms = 200;
  a5.report_interval_ms = 1024;

  cu_cp_unit_report_config a3{};
  a3.report_cfg_id = 2;
  a3.report_type = "event_triggered";
  a3.event_triggered_report_type = "a3";
  a3.meas_trigger_quantity = "rsrp";
  a3.meas_trigger_quantity_offset_db = -6;
  a3.hysteresis_db = 2;
  a3.time_to_trigger_ms = 100;
  a3.report_interval_ms = 1024;

  config.mobility_config.report_configs = {a5, a3};
  const srs_cu_cp::cu_cp_configuration out_cfg = generate_cu_cp_config(config);
  const auto& report_map = out_cfg.mobility.meas_manager_config.report_config_ids;
  auto it5 = report_map.find(srs_cu_cp::uint_to_report_cfg_id(1));
  ASSERT_NE(it5, report_map.end());
  const auto* event5 = std::get_if<srs_cu_cp::rrc_event_trigger_cfg>(&it5->second);
  ASSERT_NE(event5, nullptr);
  EXPECT_EQ(event5->event_id.id, srs_cu_cp::rrc_event_id::event_id_t::a5);
  EXPECT_EQ(event5->event_id.hysteresis, 3U);
  EXPECT_EQ(event5->event_id.time_to_trigger, 200U);
  ASSERT_TRUE(event5->event_id.meas_trigger_quant_thres_or_offset.has_value());
  EXPECT_EQ(event5->event_id.meas_trigger_quant_thres_or_offset->sinr, static_cast<uint8_t>(-80));
  ASSERT_TRUE(event5->event_id.meas_trigger_quant_thres_2.has_value());
  EXPECT_EQ(event5->event_id.meas_trigger_quant_thres_2->sinr, static_cast<uint8_t>(-70));
  ASSERT_TRUE(event5->event_id.use_allowed_cell_list.has_value());
  EXPECT_FALSE(event5->event_id.use_allowed_cell_list.value());

  auto it3 = report_map.find(srs_cu_cp::uint_to_report_cfg_id(2));
  ASSERT_NE(it3, report_map.end());
  const auto* event3 = std::get_if<srs_cu_cp::rrc_event_trigger_cfg>(&it3->second);
  ASSERT_NE(event3, nullptr);
  EXPECT_EQ(event3->event_id.id, srs_cu_cp::rrc_event_id::event_id_t::a3);
  ASSERT_TRUE(event3->event_id.meas_trigger_quant_thres_or_offset.has_value());
  EXPECT_EQ(event3->event_id.meas_trigger_quant_thres_or_offset->rsrp, static_cast<uint8_t>(-6));
  EXPECT_FALSE(event3->event_id.meas_trigger_quant_thres_2.has_value());
  ASSERT_TRUE(event3->event_id.use_allowed_cell_list.has_value());
  EXPECT_FALSE(event3->event_id.use_allowed_cell_list.value());
}

TEST(cu_cp_config_validator_app_test, qos_translation)
{
  cu_cp_unit_config config;
  cu_cp_unit_qos_config am_qos{};
  am_qos.five_qi = uint_to_five_qi(9);
  am_qos.rlc.mode = "am";
  am_qos.pdcp.tx.sn_field_length = 18;
  am_qos.pdcp.tx.discard_timer = 1500;
  am_qos.pdcp.tx.status_report_required = true;
  am_qos.pdcp.rx.sn_field_length = 18;
  am_qos.pdcp.rx.t_reordering = -1;
  am_qos.pdcp.rx.out_of_order_delivery = true;

  cu_cp_unit_qos_config um_qos{};
  um_qos.five_qi = uint_to_five_qi(5);
  um_qos.rlc.mode = "um-unidir-ul";
  um_qos.pdcp.tx.sn_field_length = 12;
  um_qos.pdcp.tx.discard_timer = 10;
  um_qos.pdcp.tx.status_report_required = false;
  um_qos.pdcp.rx.sn_field_length = 12;
  um_qos.pdcp.rx.t_reordering = 3000;
  um_qos.pdcp.rx.out_of_order_delivery = false;

  config.qos_cfg = {am_qos, um_qos};
  const srs_cu_cp::cu_cp_configuration out_cfg = generate_cu_cp_config(config);
  const auto& drb_cfg = out_cfg.bearers.drb_config;
  ASSERT_EQ(drb_cfg.count(uint_to_five_qi(9)), 1U);
  ASSERT_EQ(drb_cfg.count(uint_to_five_qi(5)), 1U);

  const pdcp_config& am_pdcp = drb_cfg.at(uint_to_five_qi(9)).pdcp;
  EXPECT_EQ(am_pdcp.rb_type, pdcp_rb_type::drb);
  EXPECT_EQ(am_pdcp.rlc_mode, pdcp_rlc_mode::am);
  EXPECT_FALSE(am_pdcp.integrity_protection_required);
  EXPECT_TRUE(am_pdcp.ciphering_required);
  EXPECT_EQ(am_pdcp.tx.sn_size, pdcp_sn_size::size18bits);
  EXPECT_EQ(am_pdcp.tx.discard_timer, pdcp_discard_timer::ms1500);
  EXPECT_TRUE(am_pdcp.tx.status_report_required);
  EXPECT_EQ(am_pdcp.rx.sn_size, pdcp_sn_size::size18bits);
  EXPECT_EQ(am_pdcp.rx.t_reordering, pdcp_t_reordering::infinity);
  EXPECT_TRUE(am_pdcp.rx.out_of_order_delivery);

  const pdcp_config& um_pdcp = drb_cfg.at(uint_to_five_qi(5)).pdcp;
  EXPECT_EQ(um_pdcp.rlc_mode, pdcp_rlc_mode::um);
  EXPECT_EQ(um_pdcp.tx.sn_size, pdcp_sn_size::size12bits);
  EXPECT_EQ(um_pdcp.tx.discard_timer, pdcp_discard_timer::ms10);
  EXPECT_FALSE(um_pdcp.tx.status_report_required);
  EXPECT_EQ(um_pdcp.rx.sn_size, pdcp_sn_size::size12bits);
  EXPECT_EQ(um_pdcp.rx.t_reordering, pdcp_t_reordering::ms3000);
  EXPECT_FALSE(um_pdcp.rx.out_of_order_delivery);
}

TEST(cu_cp_config_validator_app_test, amf_address_and_tai_validation)
{
  cu_cp_unit_config config = cu_cp_unit_config{};
  config.amf_config.amf.ip_addr.clear();
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  config = cu_cp_unit_config{};
  cu_cp_unit_supported_ta_item ta{};
  ta.tac = config.amf_config.amf.supported_tas[0].tac;
  ta.plmn_list = config.amf_config.amf.supported_tas[0].plmn_list;
  config.amf_config.amf.supported_tas.push_back(ta);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  config = cu_cp_unit_config{};
  cu_cp_unit_amf_config_item extra{};
  extra.ip_addr = "127.0.0.2";
  extra.supported_tas[0].plmn_list[0].tai_slice_support_list.clear();
  config.extra_amfs.push_back(extra);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  config = cu_cp_unit_config{};
  cu_cp_unit_amf_config_item extra2{};
  extra2.ip_addr = "127.0.0.3";
  config.extra_amfs.push_back(extra2);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
}

TEST(cu_cp_config_validator_app_test, mobility_report_config_validation)
{
  cu_cp_unit_config config = cu_cp_unit_config{};
  config.mobility_config.report_configs.push_back(make_valid_a1_report(1));
  config.mobility_config.report_configs.push_back(make_valid_a1_report(2));
  config.mobility_config.report_configs[1].report_cfg_id = 1;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  config = cu_cp_unit_config{};
  cu_cp_unit_report_config report{};
  report.report_cfg_id = 1;
  report.report_type   = "event_triggered";
  config.mobility_config.report_configs.push_back(report);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  config.mobility_config.report_configs[0] = make_valid_a1_report(1);
  config.mobility_config.report_configs[0].hysteresis_db.reset();
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
}

TEST(cu_cp_config_validator_app_test, mobility_cell_and_periodic_report_validation)
{
  cu_cp_unit_config config = cu_cp_unit_config{};
  cu_cp_unit_report_config periodical{};
  periodical.report_cfg_id = 3;
  periodical.report_type   = "periodical";
  config.mobility_config.report_configs.push_back(periodical);

  cu_cp_unit_cell_config_item cell = make_local_cell(config.gnb_id, 0);
  config.mobility_config.cells.push_back(cell);
  EXPECT_TRUE(validate_cu_cp_unit_config(config));

  config.mobility_config.cells.push_back(cell);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  config.mobility_config.cells.clear();
  cell = make_local_cell(config.gnb_id, 0);
  cell.ssb_period = 20;
  cell.ssb_offset = 20;
  config.mobility_config.cells.push_back(cell);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  config.mobility_config.cells.clear();
  cell = make_local_cell(config.gnb_id, 0);
  cell.periodic_report_cfg_id = 3;
  config.mobility_config.cells.push_back(cell);
  EXPECT_TRUE(validate_cu_cp_unit_config(config));

  config.mobility_config.report_configs[0] = make_valid_a1_report(3);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
}

TEST(cu_cp_config_validator_app_test, mobility_external_local_and_neighbor_validation)
{
  cu_cp_unit_config config = cu_cp_unit_config{};
  cu_cp_unit_cell_config_item external_cell{};
  external_cell.nr_cell_id = 1;
  config.mobility_config.cells.push_back(external_cell);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  external_cell.gnb_id_bit_length = config.gnb_id.bit_length;
  external_cell.pci               = 1;
  external_cell.band              = nr_band::n3;
  external_cell.ssb_arfcn          = 620000;
  external_cell.ssb_scs            = 15;
  external_cell.ssb_period         = 20;
  external_cell.ssb_offset         = 0;
  external_cell.ssb_duration       = 1;
  config.mobility_config.cells[0] = external_cell;
  EXPECT_TRUE(validate_cu_cp_unit_config(config));

  config.mobility_config.cells[0] = make_local_cell(config.gnb_id, 0);
  config.mobility_config.cells[0].ssb_scs = 15;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  config = cu_cp_unit_config{};
  config.mobility_config.cells.push_back(make_local_cell(config.gnb_id, 0));
  cu_cp_unit_neighbor_cell_config_item neighbor{};
  neighbor.nr_cell_id = 99;
  config.mobility_config.cells[0].ncells.push_back(neighbor);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));

  config.mobility_config.cells.push_back(make_local_cell(config.gnb_id, 1));
  cu_cp_unit_report_config periodical{};
  periodical.report_cfg_id = 4;
  periodical.report_type   = "periodical";
  config.mobility_config.report_configs.push_back(periodical);
  config.mobility_config.cells[0].ncells[0].nr_cell_id = config.mobility_config.cells[1].nr_cell_id;
  config.mobility_config.cells[0].ncells[0].report_cfg_ids.push_back(4);
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
}

TEST(cu_cp_config_validator_app_test, qos_pdcp_validation)
{
  cu_cp_unit_config config = cu_cp_unit_config{};
  config.qos_cfg.push_back(make_valid_am_qos());
  EXPECT_TRUE(validate_cu_cp_unit_config(config));

  config.qos_cfg[0].pdcp.tx.sn_field_length = 16;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].pdcp.tx.status_report_required = true;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].pdcp.rx.sn_field_length = 16;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].pdcp.rx.t_reordering = 7;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].pdcp.rx.t_reordering = -1;
  EXPECT_TRUE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0].pdcp.rx.out_of_order_delivery = true;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
}

TEST(cu_cp_config_validator_app_test, qos_rlc_am_validation)
{
  cu_cp_unit_config config = cu_cp_unit_config{};
  config.qos_cfg.push_back(make_valid_am_qos());
  EXPECT_TRUE(validate_cu_cp_unit_config(config));

  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.mode = "invalid";
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.tx.sn_field_length = 16;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.tx.t_poll_retx = 7;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.tx.max_retx_thresh = 5;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.tx.poll_pdu = 10;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.tx.poll_byte = 3;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.tx.queue_size = 0;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.rx.sn_field_length = 16;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.rx.t_reassembly = 7;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.rx.t_status_prohibit = 7;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.am.rx.max_sn_per_status = 131072;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
}

TEST(cu_cp_config_validator_app_test, qos_rlc_um_validation)
{
  cu_cp_unit_config config = cu_cp_unit_config{};
  config.qos_cfg.push_back(make_valid_am_qos());
  config.qos_cfg[0].rlc.mode = "um-bidir";
  EXPECT_TRUE(validate_cu_cp_unit_config(config));

  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.mode = "um-bidir";
  config.qos_cfg[0].rlc.um.tx.sn_field_length = 8;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.mode = "um-bidir";
  config.qos_cfg[0].rlc.um.tx.queue_size = 0;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.mode = "um-bidir";
  config.qos_cfg[0].rlc.um.rx.sn_field_length = 8;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
  config.qos_cfg[0] = make_valid_am_qos();
  config.qos_cfg[0].rlc.mode = "um-bidir";
  config.qos_cfg[0].rlc.um.rx.t_reassembly = 7;
  EXPECT_FALSE(validate_cu_cp_unit_config(config));
}
