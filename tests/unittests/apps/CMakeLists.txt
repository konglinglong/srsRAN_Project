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

add_subdirectory(units)

add_executable(worker_manager_cpu_affinity_test worker_manager_cpu_affinity_test.cpp)
target_link_libraries(worker_manager_cpu_affinity_test srsran_cpu_affinities_helper srsran_support gtest gtest_main)
target_include_directories(worker_manager_cpu_affinity_test PRIVATE ${CMAKE_SOURCE_DIR})
if (ENABLE_ZIG_APPS)
    target_compile_definitions(worker_manager_cpu_affinity_test PRIVATE SRSRAN_USE_ZIG_APPS)
    target_link_libraries(worker_manager_cpu_affinity_test srsran_apps_zig)
endif()
gtest_discover_tests(worker_manager_cpu_affinity_test)

add_executable(ru_ofh_config_validator_app_test ru_ofh_config_validator_test.cpp)
target_link_libraries(ru_ofh_config_validator_app_test srsran_split_7_2_app_unit_helpers srsran_support gtest gtest_main)
target_include_directories(ru_ofh_config_validator_app_test PRIVATE ${CMAKE_SOURCE_DIR})
if (ENABLE_ZIG_APPS)
    target_compile_definitions(ru_ofh_config_validator_app_test PRIVATE SRSRAN_USE_ZIG_APPS)
    target_link_libraries(ru_ofh_config_validator_app_test srsran_apps_zig)
endif()
gtest_discover_tests(ru_ofh_config_validator_app_test)

add_executable(du_low_and_ru_sdr_config_validator_test du_low_and_ru_sdr_config_validator_test.cpp)
target_link_libraries(du_low_and_ru_sdr_config_validator_test srsran_o_du_low_unit_helpers srsran_split_8_app_unit_helpers srsran_support gtest gtest_main)
target_include_directories(du_low_and_ru_sdr_config_validator_test PRIVATE ${CMAKE_SOURCE_DIR})
if (ENABLE_ZIG_APPS)
    target_compile_definitions(du_low_and_ru_sdr_config_validator_test PRIVATE SRSRAN_USE_ZIG_APPS)
    target_link_libraries(du_low_and_ru_sdr_config_validator_test srsran_apps_zig)
endif()
gtest_discover_tests(du_low_and_ru_sdr_config_validator_test)

add_executable(cu_up_and_split6_config_validator_test cu_up_and_split6_config_validator_test.cpp)
target_link_libraries(cu_up_and_split6_config_validator_test srsran_cu_up_app_unit srsran_flexible_o_du_low_split_6 srsran_support gtest gtest_main)
target_include_directories(cu_up_and_split6_config_validator_test PRIVATE ${CMAKE_SOURCE_DIR})
if (ENABLE_ZIG_APPS)
    target_compile_definitions(cu_up_and_split6_config_validator_test PRIVATE SRSRAN_USE_ZIG_APPS)
    target_link_libraries(cu_up_and_split6_config_validator_test srsran_apps_zig)
endif()
gtest_discover_tests(cu_up_and_split6_config_validator_test)

add_executable(config_translators_app_test config_translators_app_test.cpp)
target_link_libraries(config_translators_app_test
        srsran_split_8_app_unit_helpers
        srsran_o_du_low_unit_helpers
        srsran_cu_up_app_unit
        srsran_support
        gtest
        gtest_main)
target_include_directories(config_translators_app_test PRIVATE ${CMAKE_SOURCE_DIR})
if (ENABLE_ZIG_APPS)
    target_compile_definitions(config_translators_app_test PRIVATE SRSRAN_USE_ZIG_APPS)
    target_link_libraries(config_translators_app_test srsran_apps_zig)
endif()
gtest_discover_tests(config_translators_app_test)

add_executable(cu_cp_config_validator_app_test cu_cp_config_validator_app_test.cpp)
target_link_libraries(cu_cp_config_validator_app_test srsran_cu_cp_app_unit srsran_cu_cp_cell_meas_manager srsran_support gtest gtest_main)
target_include_directories(cu_cp_config_validator_app_test PRIVATE ${CMAKE_SOURCE_DIR})
if (ENABLE_ZIG_APPS)
    target_compile_definitions(cu_cp_config_validator_app_test PRIVATE SRSRAN_USE_ZIG_APPS)
    target_link_libraries(cu_cp_config_validator_app_test srsran_apps_zig)
endif()
gtest_discover_tests(cu_cp_config_validator_app_test)

add_executable(du_high_config_validator_app_test du_high_config_validator_app_test.cpp)
target_link_libraries(du_high_config_validator_app_test srsran_du_high_unit_helpers srsran_support gtest gtest_main)
target_include_directories(du_high_config_validator_app_test PRIVATE ${CMAKE_SOURCE_DIR})
if (ENABLE_ZIG_APPS)
    target_compile_definitions(du_high_config_validator_app_test PRIVATE SRSRAN_USE_ZIG_APPS)
    target_link_libraries(du_high_config_validator_app_test srsran_apps_zig)
endif()
gtest_discover_tests(du_high_config_validator_app_test)
