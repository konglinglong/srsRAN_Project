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

# P84 cutover: rohc_support and the no-library rohc_factory are header-inline Zig/default paths.
if(ROHC_FOUND)
  add_subdirectory(rohc_lib)
  add_library(srsran_rohc STATIC rohc_factory.cpp)
  target_compile_definitions(srsran_rohc PUBLIC ENABLE_ROHC_LIB)
  target_link_libraries(srsran_rohc PUBLIC srsran_rohc_lib)
else()
  add_library(srsran_rohc INTERFACE)
endif()

if (ENABLE_ZIG_UP)
    target_compile_definitions(srsran_rohc INTERFACE SRSRAN_USE_ZIG_UP)
    target_link_libraries(srsran_rohc INTERFACE srsran_up_zig)
endif()
