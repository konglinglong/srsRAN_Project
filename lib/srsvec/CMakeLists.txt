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

set(SOURCES
        accumulate.cpp
        add.cpp
        binary.cpp
        bit.cpp
        circ_shift.cpp
        clip.cpp
        compare.cpp
        conversion.cpp
        convolution.cpp
        copy.cpp
        division.cpp
        dot_prod.cpp
        mean.cpp
        modulus_square.cpp
        prod.cpp
        sc_prod.cpp
        subtract.cpp
        unwrap.cpp
)

add_library(srsvec STATIC ${SOURCES})
target_link_libraries(srsvec srslog)

if (ENABLE_ZIG_SRSVEC)
    if (NOT SRSRAN_ZIG_SRSVEC_LIB)
        message(FATAL_ERROR "ENABLE_ZIG_SRSVEC requires SRSRAN_ZIG_SRSVEC_LIB to point to libsrsvec_zig.a")
    endif()
    if (NOT EXISTS "${SRSRAN_ZIG_SRSVEC_LIB}")
        message(FATAL_ERROR "SRSRAN_ZIG_SRSVEC_LIB does not exist: ${SRSRAN_ZIG_SRSVEC_LIB}")
    endif()
    add_library(srsvec_zig STATIC IMPORTED)
    set_target_properties(srsvec_zig PROPERTIES IMPORTED_LOCATION "${SRSRAN_ZIG_SRSVEC_LIB}")
    target_compile_definitions(srsvec PRIVATE SRSRAN_USE_ZIG_SRSVEC)
    target_link_libraries(srsvec srsvec_zig)
endif()

add_to_exported_libs(srsvec)
