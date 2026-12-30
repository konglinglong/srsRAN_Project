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

#include "ngap_validators.h"
#include "srsran/ran/cause/common.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif
#include <algorithm>
#include <unordered_set>
#include <vector>

using namespace srsran;
using namespace srs_cu_cp;

pdu_session_resource_setup_validation_outcome srsran::srs_cu_cp::verify_pdu_session_resource_setup_request(
    const cu_cp_pdu_session_resource_setup_request&    request,
    const asn1::ngap::pdu_session_res_setup_request_s& asn1_request,
    const ngap_ue_logger&                              ue_logger)
{
  pdu_session_resource_setup_validation_outcome verification_outcome;

#ifdef SRSRAN_USE_ZIG_PROTO
  std::vector<uint32_t> asn1_psis;
  for (const auto& asn1_pdu_session_item : asn1_request->pdu_session_res_setup_list_su_req) {
    asn1_psis.push_back(pdu_session_id_to_uint(uint_to_pdu_session_id(asn1_pdu_session_item.pdu_session_id)));
  }
  std::vector<srsran_proto_zig_ngap_setup_item> zig_items;
  for (const auto& pdu_session_item : request.pdu_session_res_setup_items) {
    bool has_non_gbr = false;
    for (const auto& qos_flow_item : pdu_session_item.qos_flow_setup_request_items) {
      if (qos_flow_item.qos_flow_level_qos_params.reflective_qos_attribute_subject_to ||
          qos_flow_item.qos_flow_level_qos_params.add_qos_flow_info) {
        has_non_gbr = true;
        break;
      }
    }
    zig_items.push_back(srsran_proto_zig_ngap_setup_item{
        pdu_session_id_to_uint(pdu_session_item.pdu_session_id),
        pdu_session_item.pdu_session_type == pdu_session_type_t::ipv4v6 ? 1U : 0U,
        has_non_gbr ? 1U : 0U});
  }
  std::vector<srsran_proto_zig_ngap_failure> zig_failures(asn1_psis.size() + zig_items.size() + 1);
  size_t nof_failures = srsran_proto_zig_ngap_validate_setup_items(asn1_psis.empty() ? nullptr : asn1_psis.data(),
                                                                    asn1_psis.size(),
                                                                    zig_items.empty() ? nullptr : zig_items.data(),
                                                                    zig_items.size(),
                                                                    asn1_request->ue_aggr_max_bit_rate_present ? 1 : 0,
                                                                    zig_failures.data(),
                                                                    zig_failures.size());
  nof_failures = std::min(nof_failures, zig_failures.size());
  zig_failures.resize(nof_failures);

  for (const auto& failure : zig_failures) {
    pdu_session_id_t psi = uint_to_pdu_session_id(failure.pdu_session_id);
    cu_cp_pdu_session_res_setup_failed_item failed_item;
    failed_item.pdu_session_id = psi;
    if (failure.cause_code == 1) {
      ue_logger.log_warning("Duplicate {} in PduSessionResourceSetupRequest", psi);
      failed_item.unsuccessful_transfer.cause = ngap_cause_radio_network_t::multiple_pdu_session_id_instances;
    } else if (failure.cause_code == 2) {
      ue_logger.log_warning("Unsupported PDU Session Type: ipv4v6");
      failed_item.unsuccessful_transfer.cause = cause_protocol_t::unspecified;
    } else {
      ue_logger.log_warning("Non-GBR QoS flow for {} present but PduSessionAggregateMaximumBitRate not set", psi);
      failed_item.unsuccessful_transfer.cause = ngap_cause_radio_network_t::invalid_qos_combination;
    }
    verification_outcome.response.pdu_session_res_failed_to_setup_items.emplace(psi, failed_item);
  }

  auto is_failed = [&zig_failures](pdu_session_id_t psi) {
    const uint32_t psi_uint = pdu_session_id_to_uint(psi);
    return std::any_of(zig_failures.begin(), zig_failures.end(), [psi_uint](const auto& f) {
      return f.pdu_session_id == psi_uint;
    });
  };

  for (const auto& pdu_session_item : request.pdu_session_res_setup_items) {
    if (!is_failed(pdu_session_item.pdu_session_id)) {
      verification_outcome.request.pdu_session_res_setup_items.emplace(pdu_session_item.pdu_session_id,
                                                                       pdu_session_item);
    }
  }
  verification_outcome.request.ue_index                         = request.ue_index;
  verification_outcome.request.ue_aggregate_maximum_bit_rate_dl = request.ue_aggregate_maximum_bit_rate_dl;
  verification_outcome.request.ue_aggregate_maximum_bit_rate_ul = request.ue_aggregate_maximum_bit_rate_ul;
  verification_outcome.request.serving_plmn                     = request.serving_plmn;
  return verification_outcome;
#else
  std::unordered_set<pdu_session_id_t> psis;
  std::unordered_set<pdu_session_id_t> failed_psis;
  for (const auto& asn1_pdu_session_item : asn1_request->pdu_session_res_setup_list_su_req) {
    pdu_session_id_t psi = uint_to_pdu_session_id(asn1_pdu_session_item.pdu_session_id);
    // Check for duplicate PDU Session IDs.
    if (!psis.emplace(psi).second) {
      ue_logger.log_warning("Duplicate {} in PduSessionResourceSetupRequest", psi);
      // Make sure to only add each duplicate psi once.
      if (failed_psis.emplace(psi).second) {
        // Add failed psi to response.
        cu_cp_pdu_session_res_setup_failed_item failed_item;
        failed_item.pdu_session_id              = psi;
        failed_item.unsuccessful_transfer.cause = ngap_cause_radio_network_t::multiple_pdu_session_id_instances;
        verification_outcome.response.pdu_session_res_failed_to_setup_items.emplace(psi, failed_item);
      }
    }
  }

  // Check for unsupported PDU Session Types.
  for (const auto& pdu_session_item : request.pdu_session_res_setup_items) {
    if (pdu_session_item.pdu_session_type == pdu_session_type_t::ipv4v6) {
      ue_logger.log_warning("Unsupported PDU Session Type: {}", pdu_session_item.pdu_session_type);
      failed_psis.emplace(pdu_session_item.pdu_session_id);
      // Add failed psi to response.
      cu_cp_pdu_session_res_setup_failed_item failed_item;
      failed_item.pdu_session_id              = pdu_session_item.pdu_session_id;
      failed_item.unsuccessful_transfer.cause = cause_protocol_t::unspecified;
      verification_outcome.response.pdu_session_res_failed_to_setup_items.emplace(pdu_session_item.pdu_session_id,
                                                                                  failed_item);
    }
  }

  // Remove failed psis from psis.
  for (const auto& failed_psi : failed_psis) {
    psis.erase(failed_psi);
  }

  // If only duplicate PDU session IDs are present, return.
  if (psis.empty()) {
    return verification_outcome;
  }

  // If Non-GBR QoS flow present then PDU Session Aggregate Maximum Bit Rate must be present.
  for (const auto& psi : psis) {
    for (const auto& qos_flow_item : request.pdu_session_res_setup_items[psi].qos_flow_setup_request_items) {
      if (qos_flow_item.qos_flow_level_qos_params.reflective_qos_attribute_subject_to ||
          qos_flow_item.qos_flow_level_qos_params.add_qos_flow_info) {
        if (!asn1_request->ue_aggr_max_bit_rate_present) {
          ue_logger.log_warning("Non-GBR QoS flow for {} present but PduSessionAggregateMaximumBitRate not set", psi);
          failed_psis.emplace(psi);
          // Add failed psi to response.
          cu_cp_pdu_session_res_setup_failed_item failed_item;
          failed_item.pdu_session_id              = psi;
          failed_item.unsuccessful_transfer.cause = ngap_cause_radio_network_t::invalid_qos_combination;
          verification_outcome.response.pdu_session_res_failed_to_setup_items.emplace(psi, failed_item);
          // If single QoS flow fails, then the whole PDU session fails.
          break;
        }
      }
    }
  }

  // Remove failed psis from psis.
  for (const auto& failed_psi : failed_psis) {
    psis.erase(failed_psi);
  }

  // Add remaining PDU sessions to verified request.
  for (const auto& psi : psis) {
    verification_outcome.request.pdu_session_res_setup_items.emplace(psi, request.pdu_session_res_setup_items[psi]);
  }
  verification_outcome.request.ue_index                         = request.ue_index;
  verification_outcome.request.ue_aggregate_maximum_bit_rate_dl = request.ue_aggregate_maximum_bit_rate_dl;
  verification_outcome.request.ue_aggregate_maximum_bit_rate_ul = request.ue_aggregate_maximum_bit_rate_ul;
  verification_outcome.request.serving_plmn                     = request.serving_plmn;

  return verification_outcome;
#endif
}

pdu_session_resource_modify_validation_outcome srsran::srs_cu_cp::verify_pdu_session_resource_modify_request(
    const cu_cp_pdu_session_resource_modify_request&    request,
    const asn1::ngap::pdu_session_res_modify_request_s& asn1_request,
    const ngap_ue_logger&                               ue_logger)
{
  pdu_session_resource_modify_validation_outcome verification_outcome;

#ifdef SRSRAN_USE_ZIG_PROTO
  std::vector<uint32_t> asn1_psis;
  for (const auto& pdu_session_item : asn1_request->pdu_session_res_modify_list_mod_req) {
    asn1_psis.push_back(pdu_session_id_to_uint(uint_to_pdu_session_id(pdu_session_item.pdu_session_id)));
  }
  std::vector<uint32_t> duplicates(asn1_psis.size());
  size_t nof_duplicates = srsran_proto_zig_ngap_find_duplicate_psis(
      asn1_psis.empty() ? nullptr : asn1_psis.data(), asn1_psis.size(), duplicates.data(), duplicates.size());
  duplicates.resize(std::min(nof_duplicates, duplicates.size()));
  for (uint32_t psi_uint : duplicates) {
    pdu_session_id_t psi = uint_to_pdu_session_id(psi_uint);
    ue_logger.log_warning("Duplicate {} in PduSessionResourceModifyRequest", psi);
    cu_cp_pdu_session_res_setup_failed_item failed_item;
    failed_item.pdu_session_id = psi;
    failed_item.unsuccessful_transfer.cause = ngap_cause_radio_network_t::multiple_pdu_session_id_instances;
    verification_outcome.response.pdu_session_res_failed_to_modify_list.emplace(psi, failed_item);
  }
  for (const auto& pdu_session_item : request.pdu_session_res_modify_items) {
    const uint32_t psi_uint = pdu_session_id_to_uint(pdu_session_item.pdu_session_id);
    if (std::find(duplicates.begin(), duplicates.end(), psi_uint) == duplicates.end()) {
      verification_outcome.request.pdu_session_res_modify_items.emplace(pdu_session_item.pdu_session_id,
                                                                        pdu_session_item);
    }
  }
  verification_outcome.request.ue_index = request.ue_index;
  return verification_outcome;
#else
  std::unordered_set<pdu_session_id_t> psis;
  std::unordered_set<pdu_session_id_t> failed_psis;
  for (const auto& pdu_session_item : asn1_request->pdu_session_res_modify_list_mod_req) {
    pdu_session_id_t psi = uint_to_pdu_session_id(pdu_session_item.pdu_session_id);
    // Check for duplicate PDU Session IDs.
    if (!psis.emplace(psi).second) {
      ue_logger.log_warning("Duplicate {} in PduSessionResourceModifyRequest", psi);
      // Make sure to only add each duplicate psi once.
      if (failed_psis.emplace(psi).second) {
        // Add failed psi to response.
        cu_cp_pdu_session_res_setup_failed_item failed_item;
        failed_item.pdu_session_id              = psi;
        failed_item.unsuccessful_transfer.cause = ngap_cause_radio_network_t::multiple_pdu_session_id_instances;
        verification_outcome.response.pdu_session_res_failed_to_modify_list.emplace(psi, failed_item);
      }
    }
  }

  // Remove failed psis from psis.
  for (const auto& failed_psi : failed_psis) {
    psis.erase(failed_psi);
  }

  // Add remaining PDU sessions to verified request.
  for (const auto& psi : psis) {
    verification_outcome.request.pdu_session_res_modify_items.emplace(psi, request.pdu_session_res_modify_items[psi]);
  }
  verification_outcome.request.ue_index = request.ue_index;

  return verification_outcome;
#endif
}
