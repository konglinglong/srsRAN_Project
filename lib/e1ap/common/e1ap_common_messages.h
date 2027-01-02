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

#pragma once

#include "srsran/asn1/e1ap/e1ap_ies.h"
#include "srsran/e1ap/common/e1ap_message.h"
#include "srsran/e1ap/common/e1ap_types.h"
#include "srsran/asn1/e1ap/common.h"
#include "srsran/asn1/e1ap/e1ap_pdu_contents.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {

/// Generate an E1AP Error Indication message.
inline e1ap_message generate_error_indication(uint8_t                                      transaction_id,
                                              const std::optional<gnb_cu_up_ue_e1ap_id_t>& cu_up_ue_id,
                                              const std::optional<gnb_cu_cp_ue_e1ap_id_t>& cu_cp_ue_id,
                                              const std::optional<asn1::e1ap::cause_c>&    cause)
{
  e1ap_message msg;
  msg.pdu.set_init_msg().load_info_obj(ASN1_E1AP_ID_ERROR_IND);
  asn1::e1ap::error_ind_s& error_ind = msg.pdu.init_msg().value.error_ind();
#ifdef SRSRAN_USE_ZIG_PROTO
  srsran_proto_zig_error_indication_ids ids{};
  srsran_proto_zig_normalize_error_indication_ids(transaction_id,
                                                  cu_up_ue_id.has_value() ? 1 : 0,
                                                  cu_up_ue_id.has_value() ? gnb_cu_up_ue_e1ap_id_to_uint(*cu_up_ue_id) : 0,
                                                  cu_cp_ue_id.has_value() ? 1 : 0,
                                                  cu_cp_ue_id.has_value() ? gnb_cu_cp_ue_e1ap_id_to_uint(*cu_cp_ue_id) : 0,
                                                  &ids);
  error_ind->transaction_id               = ids.transaction_id;
  error_ind->gnb_cu_up_ue_e1ap_id_present = ids.has_peer_id != 0;
  error_ind->gnb_cu_up_ue_e1ap_id         = ids.peer_id;
  error_ind->gnb_cu_cp_ue_e1ap_id_present = ids.has_local_id != 0;
  error_ind->gnb_cu_cp_ue_e1ap_id         = ids.local_id;
#else
  error_ind->transaction_id = transaction_id;
  error_ind->gnb_cu_up_ue_e1ap_id_present = cu_up_ue_id.has_value();
  if (cu_up_ue_id.has_value()) {
    error_ind->gnb_cu_up_ue_e1ap_id = gnb_cu_up_ue_e1ap_id_to_uint(*cu_up_ue_id);
  }
  error_ind->gnb_cu_cp_ue_e1ap_id_present = cu_cp_ue_id.has_value();
  if (cu_cp_ue_id.has_value()) {
    error_ind->gnb_cu_cp_ue_e1ap_id = gnb_cu_cp_ue_e1ap_id_to_uint(*cu_cp_ue_id);
  }
#endif
  error_ind->cause_present = cause.has_value();
  if (error_ind->cause_present) {
    error_ind->cause = *cause;
  }
  return msg;
}

} // namespace srsran
