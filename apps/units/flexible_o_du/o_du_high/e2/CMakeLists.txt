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

add_library(srsran_o_du_high_app_unit_e2 INTERFACE)
target_include_directories(srsran_o_du_high_app_unit_e2 INTERFACE ${CMAKE_SOURCE_DIR})
target_link_libraries(srsran_o_du_high_app_unit_e2 INTERFACE srsran_e2_app_helpers)
if (ENABLE_ZIG_APPS)
    target_compile_definitions(srsran_o_du_high_app_unit_e2 INTERFACE SRSRAN_USE_ZIG_APPS)
    target_link_libraries(srsran_o_du_high_app_unit_e2 INTERFACE srsran_apps_zig)
endif()
