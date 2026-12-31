#
# Copyright 2021-2026 Software Radio Systems Limited
#
# This file is part of srsRAN
#
# srsRAN is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as
# published by the Free Software Foundation, either version 3 of
# the License, or (at your option) any later version.
#
# srsRAN is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
# GNU Affero General Public License for more details.
#
# A copy of the GNU Affero General Public License can be found in
# the LICENSE file in the top-level directory of this distribution
# and at http://www.gnu.org/licenses/.
#

set_directory_properties(PROPERTIES LABELS "mac")

include_directories(../../..)

add_executable(mac_dl_sch_pdu_helpers_test mac_dl_sch_pdu_helpers_test.cpp)
target_link_libraries(mac_dl_sch_pdu_helpers_test srsran_mac srslog gtest gtest_main)
add_test(mac_dl_sch_pdu_helpers_test mac_dl_sch_pdu_helpers_test)

add_executable(mac_ul_subpdu_parse_helpers_test mac_ul_subpdu_parse_helpers_test.cpp)
target_link_libraries(mac_ul_subpdu_parse_helpers_test srsran_mac srslog gtest gtest_main)
add_test(mac_ul_subpdu_parse_helpers_test mac_ul_subpdu_parse_helpers_test)

add_executable(mac_rar_encoder_helpers_test mac_rar_encoder_helpers_test.cpp)
target_link_libraries(mac_rar_encoder_helpers_test srsran_mac srslog gtest gtest_main)
add_test(mac_rar_encoder_helpers_test mac_rar_encoder_helpers_test)

add_executable(mac_pbr_lc_helpers_test mac_pbr_lc_helpers_test.cpp)
target_link_libraries(mac_pbr_lc_helpers_test srsran_mac srslog gtest gtest_main)
add_test(mac_pbr_lc_helpers_test mac_pbr_lc_helpers_test)

add_executable(mac_test
        mac_test_helpers.cpp
        mac_ctrl_test_dummies.cpp
        mac_ue_create_test.cpp
        mac_ctrl_test.cpp
        mac_ul_pdu_test.cpp
        mac_ul_processor_test.cpp
        mac_rlf_detector_test.cpp
        mac_cell_processor_test.cpp
        dl_sch_pdu_assembler_test.cpp
        mac_rar_pdu_assembler_test.cpp
        sib_pdu_assembler_test.cpp
        rnti_manager_test.cpp
        mac_rach_handler_test.cpp
        mac_dl_cfg_test.cpp
        mac_metrics_test.cpp
        mac_config_helpers_test.cpp
        slot_point_time_mapper_test.cpp
)
target_link_libraries(mac_test
        srsran_pcap
        srsran_support
        srslog
        rrc_nr_asn1
        srsran_mac
        sched_config
        sched_test_doubles
        gtest
        gtest_main)
gtest_discover_tests(mac_test)
