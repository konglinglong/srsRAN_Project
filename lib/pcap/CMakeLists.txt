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
        backend_pcap_writer.cpp
        dlt_pcap_impl.cpp
        mac_pcap_impl.cpp
        pcap_file_writer.cpp
        rlc_pcap_impl.cpp
        pcap_rlc_pdu_context.cpp
)

add_library(srsran_pcap STATIC ${SOURCES})

if (ENABLE_ZIG_PCAP)
    if (NOT SRSRAN_ZIG_PCAP_LIB)
        message(FATAL_ERROR "ENABLE_ZIG_PCAP requires SRSRAN_ZIG_PCAP_LIB to point to libsrsran_pcap_zig.a")
    endif()
    if (NOT EXISTS "${SRSRAN_ZIG_PCAP_LIB}")
        message(FATAL_ERROR "SRSRAN_ZIG_PCAP_LIB does not exist: ${SRSRAN_ZIG_PCAP_LIB}")
    endif()
    add_library(srsran_pcap_zig STATIC IMPORTED)
    set_target_properties(srsran_pcap_zig PROPERTIES IMPORTED_LOCATION "${SRSRAN_ZIG_PCAP_LIB}")
    target_compile_definitions(srsran_pcap PRIVATE SRSRAN_USE_ZIG_PCAP)
    target_link_libraries(srsran_pcap PRIVATE srsran_pcap_zig)
endif()
