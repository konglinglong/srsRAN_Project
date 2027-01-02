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
  target_link_options(asn1_utils INTERFACE
    "-Wl,--wrap=_ZN4asn17bit_ref4packEmj"
    "-Wl,--wrap=_ZN4asn111pack_lengthERNS_7bit_refEjb"
    "-Wl,--wrap=_ZN4asn113unpack_lengthERjRNS_8cbit_refEb"
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIbEENS_11SRSASN_CODEERT_j"
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIhEENS_11SRSASN_CODEERT_j"
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackItEENS_11SRSASN_CODEERT_j"
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIjEENS_11SRSASN_CODEERT_j"
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackImEENS_11SRSASN_CODEERT_j"
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIaEENS_11SRSASN_CODEERT_j"
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIsEENS_11SRSASN_CODEERT_j"
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIiEENS_11SRSASN_CODEERT_j"
    "-Wl,--wrap=_ZN4asn18cbit_ref6unpackIlEENS_11SRSASN_CODEERT_j"
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIaEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b"
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIhEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b"
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIsEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b"
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberItEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b"
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIiEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b"
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIjEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b"
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberIlEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b"
    "-Wl,--wrap=_ZN4asn129pack_constrained_whole_numberImEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b"
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIaEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b"
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIhEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b"
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIsEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b"
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberItEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b"
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIiEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b"
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIjEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b"
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberIlEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b"
    "-Wl,--wrap=_ZN4asn131unpack_constrained_whole_numberImEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b"
    "-Wl,--wrap=_ZN4asn136pack_norm_small_non_neg_whole_numberIhEENS_11SRSASN_CODEERNS_7bit_refET_"
    "-Wl,--wrap=_ZN4asn136pack_norm_small_non_neg_whole_numberItEENS_11SRSASN_CODEERNS_7bit_refET_"
    "-Wl,--wrap=_ZN4asn136pack_norm_small_non_neg_whole_numberIjEENS_11SRSASN_CODEERNS_7bit_refET_"
    "-Wl,--wrap=_ZN4asn136pack_norm_small_non_neg_whole_numberImEENS_11SRSASN_CODEERNS_7bit_refET_"
    "-Wl,--wrap=_ZN4asn138unpack_norm_small_non_neg_whole_numberIhEENS_11SRSASN_CODEERT_RNS_8cbit_refE"
    "-Wl,--wrap=_ZN4asn138unpack_norm_small_non_neg_whole_numberItEENS_11SRSASN_CODEERT_RNS_8cbit_refE"
    "-Wl,--wrap=_ZN4asn138unpack_norm_small_non_neg_whole_numberIjEENS_11SRSASN_CODEERT_RNS_8cbit_refE"
    "-Wl,--wrap=_ZN4asn138unpack_norm_small_non_neg_whole_numberImEENS_11SRSASN_CODEERT_RNS_8cbit_refE"
    "-Wl,--wrap=_ZN4asn19pack_enumERNS_7bit_refEjj"
    "-Wl,--wrap=_ZN4asn19pack_enumERNS_7bit_refEjjj"
    "-Wl,--wrap=_ZN4asn19pack_enumERNS_7bit_refEjjjb"
    "-Wl,--wrap=_ZN4asn111unpack_enumEjjbRNS_8cbit_refE")
endif()

# RRC NR ASN1
add_subdirectory(rrc_nr)

# F1AP ASN1
add_library(f1ap_asn1 STATIC f1ap/common.cpp f1ap/f1ap_ies.cpp f1ap/f1ap_pdu_items.cpp f1ap/f1ap_pdu_contents_ue.cpp
        f1ap/f1ap_pdu_contents.cpp f1ap/f1ap.cpp)
target_compile_options(f1ap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(f1ap_asn1 asn1_utils)

# E1AP ASN1
add_library(e1ap_asn1 STATIC e1ap/e1ap.cpp e1ap/e1ap_ies.cpp e1ap/e1ap_pdu_contents.cpp)
target_compile_options(e1ap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(e1ap_asn1 asn1_utils)

# E2AP ASN1
add_library(e2ap_asn1 STATIC e2ap/e2ap.cpp e2sm/e2sm_common_ies.cpp e2sm/e2sm_kpm_ies.cpp e2sm/e2sm_rc_ies.cpp e2sm/e2sm_ccc.cpp)
target_compile_options(e2ap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(e2ap_asn1 asn1_utils)

# NGAP ASN1
add_library(ngap_asn1 STATIC ngap/common.cpp ngap/ngap_ies.cpp ngap/ngap_pdu_contents.cpp ngap/ngap.cpp)
target_compile_options(ngap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(ngap_asn1 asn1_utils)

# XnAP ASN1
add_library(xnap_asn1 STATIC xnap/common.cpp xnap/xnap_ies.cpp xnap/xnap_pdu_contents.cpp xnap/xnap.cpp)
target_compile_options(xnap_asn1 PRIVATE -Os -fno-exceptions)
target_link_libraries(xnap_asn1 asn1_utils)
