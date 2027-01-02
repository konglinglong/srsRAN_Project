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

# ASN1 utils
add_library(asn1_utils STATIC asn1_utils.cpp)
target_compile_options(asn1_utils PRIVATE -fno-exceptions)
target_link_libraries(asn1_utils srslog srsran_support)
if (ENABLE_ZIG_PROTO)
  target_sources(asn1_utils PRIVATE ${CMAKE_SOURCE_DIR}/zig/asn1/asn1_codec_bridge.cpp)
  target_compile_definitions(asn1_utils PRIVATE SRSRAN_USE_ZIG_PROTO SRSRAN_ASN1_ZIG_BRIDGE)
  target_include_directories(asn1_utils PRIVATE ${CMAKE_SOURCE_DIR})
  target_link_libraries(asn1_utils srsran_proto_zig)
  file(STRINGS "${CMAKE_SOURCE_DIR}/zig/asn1/asn1_wrap_symbols.txt" ZIG_ASN1_WRAP_SYMBOLS)
  set(ZIG_ASN1_WRAP_OPTIONS "")
  foreach(sym IN LISTS ZIG_ASN1_WRAP_SYMBOLS)
    list(APPEND ZIG_ASN1_WRAP_OPTIONS "-Wl,--wrap=${sym}")
  endforeach()
  target_link_options(asn1_utils INTERFACE ${ZIG_ASN1_WRAP_OPTIONS})
endif()

# RRC NR ASN1
add_subdirectory(rrc_nr)

# F1AP ASN1
add_library(f1ap_asn1 STATIC f1ap/common.cpp f1ap/f1ap_ies.cpp f1ap/f1ap_pdu_items.cpp f1ap/f1ap_pdu_contents_ue.cpp
        f1ap/f1ap_pdu_contents.cpp f1ap/f1ap.cpp)
target_compile_options(f1ap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(f1ap_asn1 asn1_utils)
if (ENABLE_ZIG_PROTO)
  target_sources(f1ap_asn1 PRIVATE
    ${CMAKE_SOURCE_DIR}/zig/asn1/f1ap_cause_schema_bridge.cpp
    ${CMAKE_SOURCE_DIR}/zig/asn1/f1ap_pos_srs_info_schema_bridge.cpp
    ${CMAKE_SOURCE_DIR}/zig/asn1/f1ap_nr_cgi_schema_bridge.cpp
    ${CMAKE_SOURCE_DIR}/zig/asn1/f1ap_successful_ho_report_info_item_schema_bridge.cpp)
  set_source_files_properties(
    ${CMAKE_SOURCE_DIR}/zig/asn1/f1ap_cause_schema_bridge.cpp
    ${CMAKE_SOURCE_DIR}/zig/asn1/f1ap_pos_srs_info_schema_bridge.cpp
    ${CMAKE_SOURCE_DIR}/zig/asn1/f1ap_nr_cgi_schema_bridge.cpp
    ${CMAKE_SOURCE_DIR}/zig/asn1/f1ap_successful_ho_report_info_item_schema_bridge.cpp
    PROPERTIES COMPILE_DEFINITIONS "SRSRAN_USE_ZIG_PROTO;SRSRAN_ASN1_ZIG_BRIDGE")
  target_include_directories(f1ap_asn1 PRIVATE ${CMAKE_SOURCE_DIR})
  target_link_libraries(f1ap_asn1 srsran_proto_zig)
endif()

# E1AP ASN1
add_library(e1ap_asn1 STATIC e1ap/e1ap.cpp e1ap/e1ap_ies.cpp e1ap/e1ap_pdu_contents.cpp)
target_compile_options(e1ap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(e1ap_asn1 asn1_utils)
if (ENABLE_ZIG_PROTO)
  target_sources(e1ap_asn1 PRIVATE
    ${CMAKE_SOURCE_DIR}/zig/asn1/e1ap_cause_schema_bridge.cpp
    ${CMAKE_SOURCE_DIR}/zig/asn1/e1ap_drb_failed_item_schema_bridge.cpp)
  set_source_files_properties(
    ${CMAKE_SOURCE_DIR}/zig/asn1/e1ap_cause_schema_bridge.cpp
    ${CMAKE_SOURCE_DIR}/zig/asn1/e1ap_drb_failed_item_schema_bridge.cpp
    PROPERTIES COMPILE_DEFINITIONS "SRSRAN_USE_ZIG_PROTO;SRSRAN_ASN1_ZIG_BRIDGE")
  target_include_directories(e1ap_asn1 PRIVATE ${CMAKE_SOURCE_DIR})
  target_link_libraries(e1ap_asn1 srsran_proto_zig)
endif()

# E2AP ASN1
add_library(e2ap_asn1 STATIC e2ap/e2ap.cpp e2sm/e2sm_common_ies.cpp e2sm/e2sm_kpm_ies.cpp e2sm/e2sm_rc_ies.cpp e2sm/e2sm_ccc.cpp)
target_compile_options(e2ap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(e2ap_asn1 asn1_utils)

# NGAP ASN1
add_library(ngap_asn1 STATIC ngap/common.cpp ngap/ngap_ies.cpp ngap/ngap_pdu_contents.cpp ngap/ngap.cpp)
target_compile_options(ngap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(ngap_asn1 asn1_utils)
if (ENABLE_ZIG_PROTO)
  target_sources(ngap_asn1 PRIVATE ${CMAKE_SOURCE_DIR}/zig/asn1/ngap_cause_schema_bridge.cpp)
  set_source_files_properties(${CMAKE_SOURCE_DIR}/zig/asn1/ngap_cause_schema_bridge.cpp
    PROPERTIES COMPILE_DEFINITIONS "SRSRAN_USE_ZIG_PROTO;SRSRAN_ASN1_ZIG_BRIDGE")
  target_include_directories(ngap_asn1 PRIVATE ${CMAKE_SOURCE_DIR})
  target_link_libraries(ngap_asn1 srsran_proto_zig)
endif()

# XnAP ASN1
add_library(xnap_asn1 STATIC xnap/common.cpp xnap/xnap_ies.cpp xnap/xnap_pdu_contents.cpp xnap/xnap.cpp)
target_compile_options(xnap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(xnap_asn1 asn1_utils)
