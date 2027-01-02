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

#include "ngap_asn1_utils.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "srsran/asn1/ngap/ngap.h"
#include "srsran/asn1/ngap/ngap_pdu_contents.h"
#include "srsran/ngap/ngap_types.h"
#include "srsran/ran/cu_types.h"
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif
#include <vector>

using namespace srsran;
using namespace srsran::srs_cu_cp;
using namespace asn1::ngap;

const char* srsran::srs_cu_cp::asn1_utils::get_cause_str(const asn1::ngap::cause_c& cause)
{
  using namespace asn1::ngap;
  switch (cause.type()) {
    case cause_c::types_opts::radio_network:
      return cause.radio_network().to_string();
    case cause_c::types_opts::transport:
      return cause.transport().to_string();
    case cause_c::types_opts::nas:
      return cause.nas().to_string();
    case cause_c::types_opts::protocol:
      return cause.protocol().to_string();
    case cause_c::types_opts::misc:
      return cause.misc().to_string();
    default:
      break;
  }
  return "unknown";
}

namespace {

bool ngap_cause_to_pilot_fields(const asn1::ngap::cause_c& cause, uint32_t& choice, uint32_t& value)
{
  switch (cause.type()) {
    case asn1::ngap::cause_c::types_opts::radio_network:
      choice = 0;
      value  = static_cast<uint32_t>(cause.radio_network().value);
      return true;
    case asn1::ngap::cause_c::types_opts::transport:
      choice = 1;
      value  = static_cast<uint32_t>(cause.transport().value);
      return true;
    case asn1::ngap::cause_c::types_opts::nas:
      choice = 2;
      value  = static_cast<uint32_t>(cause.nas().value);
      return true;
    case asn1::ngap::cause_c::types_opts::protocol:
      choice = 3;
      value  = static_cast<uint32_t>(cause.protocol().value);
      return true;
    case asn1::ngap::cause_c::types_opts::misc:
      choice = 4;
      value  = static_cast<uint32_t>(cause.misc().value);
      return true;
    default:
      return false;
  }
}

#ifdef SRSRAN_USE_ZIG_PROTO
bool pilot_fields_to_ngap_cause(uint32_t choice, uint32_t value, asn1::ngap::cause_c& cause)
{
  switch (choice) {
    case 0:
      if (value >= static_cast<uint32_t>(asn1::ngap::cause_radio_network_opts::nulltype)) {
        return false;
      }
      cause.set_radio_network() = static_cast<asn1::ngap::cause_radio_network_opts::options>(value);
      return true;
    case 1:
      if (value >= static_cast<uint32_t>(asn1::ngap::cause_transport_opts::nulltype)) {
        return false;
      }
      cause.set_transport() = static_cast<asn1::ngap::cause_transport_opts::options>(value);
      return true;
    case 2:
      if (value >= static_cast<uint32_t>(asn1::ngap::cause_nas_opts::nulltype)) {
        return false;
      }
      cause.set_nas() = static_cast<asn1::ngap::cause_nas_opts::options>(value);
      return true;
    case 3:
      if (value >= static_cast<uint32_t>(asn1::ngap::cause_protocol_opts::nulltype)) {
        return false;
      }
      cause.set_protocol() = static_cast<asn1::ngap::cause_protocol_opts::options>(value);
      return true;
    case 4:
      if (value >= static_cast<uint32_t>(asn1::ngap::cause_misc_opts::nulltype)) {
        return false;
      }
      cause.set_misc() = static_cast<asn1::ngap::cause_misc_opts::options>(value);
      return true;
    default:
      return false;
  }
}
#endif

} // namespace

bool srsran::srs_cu_cp::asn1_utils::pack_ngap_cause_schema_pilot(const asn1::ngap::cause_c& cause, byte_buffer& out)
{
  uint32_t choice = 0;
  uint32_t value  = 0;
  if (not ngap_cause_to_pilot_fields(cause, choice, value)) {
    return false;
  }
  out.clear();
#ifdef SRSRAN_USE_ZIG_PROTO
  uint8_t  buf[16] = {};
  uint32_t len     = 0;
  if (srsran_proto_zig_asn1_schema_ngap_cause_pack(buf, sizeof(buf), choice, value, &len) != 0) {
    return false;
  }
  return out.append(span<const uint8_t>(buf, len));
#else
  asn1::bit_ref bref(out);
  return cause.pack(bref) == asn1::SRSASN_SUCCESS;
#endif
}

bool srsran::srs_cu_cp::asn1_utils::unpack_ngap_cause_schema_pilot(byte_buffer_view     bytes,
                                                                   asn1::ngap::cause_c& cause)
{
#ifdef SRSRAN_USE_ZIG_PROTO
  std::vector<uint8_t> tmp(bytes.begin(), bytes.end());
  uint32_t             choice = 0;
  uint32_t             value  = 0;
  if (srsran_proto_zig_asn1_schema_ngap_cause_unpack(tmp.data(), static_cast<uint32_t>(tmp.size()), &choice, &value) !=
      0) {
    return false;
  }
  return pilot_fields_to_ngap_cause(choice, value, cause);
#else
  asn1::cbit_ref bref{bytes};
  if (cause.unpack(bref) != asn1::SRSASN_SUCCESS) {
    return false;
  }
  uint32_t choice = 0;
  uint32_t value  = 0;
  return ngap_cause_to_pilot_fields(cause, choice, value);
#endif
}

const char* srsran::srs_cu_cp::asn1_utils::get_message_type_str(const asn1::ngap::ngap_pdu_c& pdu)
{
  using namespace asn1::ngap;
  switch (pdu.type().value) {
    case ngap_pdu_c::types_opts::init_msg:
      return pdu.init_msg().value.type().to_string();
    case ngap_pdu_c::types_opts::successful_outcome:
      return pdu.successful_outcome().value.type().to_string();
    case ngap_pdu_c::types_opts::unsuccessful_outcome:
      return pdu.unsuccessful_outcome().value.type().to_string();
    default:
      break;
  }
  report_fatal_error("Invalid NGAP PDU type \"{}\"", pdu.type().to_string());
}

std::optional<ran_ue_id_t> srsran::srs_cu_cp::asn1_utils::get_ran_ue_id(const asn1::ngap::init_msg_s& init_msg)
{
  using namespace asn1::ngap;
  using init_types = ngap_elem_procs_o::init_msg_c::types_opts;

  switch (init_msg.value.type()) {
    case init_types::ho_cancel:
      return uint_to_ran_ue_id(init_msg.value.ho_cancel()->ran_ue_ngap_id);
    case init_types::ho_required:
      return uint_to_ran_ue_id(init_msg.value.ho_required()->ran_ue_ngap_id);
    case init_types::init_context_setup_request:
      return uint_to_ran_ue_id(init_msg.value.init_context_setup_request()->ran_ue_ngap_id);
    case init_types::pdu_session_res_modify_request:
      return uint_to_ran_ue_id(init_msg.value.pdu_session_res_modify_request()->ran_ue_ngap_id);
    case init_types::pdu_session_res_modify_ind:
      return uint_to_ran_ue_id(init_msg.value.pdu_session_res_modify_ind()->ran_ue_ngap_id);
    case init_types::pdu_session_res_release_cmd:
      return uint_to_ran_ue_id(init_msg.value.pdu_session_res_release_cmd()->ran_ue_ngap_id);
    case init_types::pdu_session_res_setup_request:
      return uint_to_ran_ue_id(init_msg.value.pdu_session_res_setup_request()->ran_ue_ngap_id);
    case init_types::ue_context_mod_request:
      return uint_to_ran_ue_id(init_msg.value.ue_context_mod_request()->ran_ue_ngap_id);
    case init_types::ue_context_release_cmd:
      if (init_msg.value.ue_context_release_cmd()->ue_ngap_ids.type().value ==
          ue_ngap_ids_c::types_opts::ue_ngap_id_pair) {
        return uint_to_ran_ue_id(init_msg.value.ue_context_release_cmd()->ue_ngap_ids.ue_ngap_id_pair().ran_ue_ngap_id);
      }
      return std::nullopt;
    case init_types::ue_context_resume_request:
      return uint_to_ran_ue_id(init_msg.value.ue_context_resume_request()->ran_ue_ngap_id);
    case init_types::ue_context_suspend_request:
      return uint_to_ran_ue_id(init_msg.value.ue_context_suspend_request()->ran_ue_ngap_id);
    case init_types::ue_radio_cap_info_ind:
      return uint_to_ran_ue_id(init_msg.value.ue_radio_cap_info_ind()->ran_ue_ngap_id);
    case init_types::dl_nas_transport:
      return uint_to_ran_ue_id(init_msg.value.dl_nas_transport()->ran_ue_ngap_id);
    case init_types::dl_ue_associated_nrppa_transport:
      return uint_to_ran_ue_id(init_msg.value.dl_ue_associated_nrppa_transport()->ran_ue_ngap_id);
    case init_types::error_ind:
#ifdef SRSRAN_USE_ZIG_RAN
      if (srsran_ran_zig_p7_bool_identity(static_cast<double>((init_msg.value.error_ind()->ran_ue_ngap_id_present) ? 1 : 0)) != 0) {
#else
      if (init_msg.value.error_ind()->ran_ue_ngap_id_present) {
#endif
        return uint_to_ran_ue_id(init_msg.value.error_ind()->ran_ue_ngap_id);
      }
      break;
    case init_types::init_ue_msg:
      return uint_to_ran_ue_id(init_msg.value.init_ue_msg()->ran_ue_ngap_id);
    case init_types::ul_nas_transport:
      return uint_to_ran_ue_id(init_msg.value.ul_nas_transport()->ran_ue_ngap_id);
    default:
      break;
  }
  return std::nullopt;
}

std::optional<ran_ue_id_t>
srsran::srs_cu_cp::asn1_utils::get_ran_ue_id(const asn1::ngap::successful_outcome_s& success_outcome)
{
  using namespace asn1::ngap;
  using success_types = ngap_elem_procs_o::successful_outcome_c::types_opts;

  switch (success_outcome.value.type().value) {
    case success_types::ho_cancel_ack:
      return uint_to_ran_ue_id(success_outcome.value.ho_cancel_ack()->ran_ue_ngap_id);
    case success_types::ho_cmd:
      return uint_to_ran_ue_id(success_outcome.value.ho_cmd()->ran_ue_ngap_id);
    case success_types::ho_request_ack:
      return uint_to_ran_ue_id(success_outcome.value.ho_request_ack()->ran_ue_ngap_id);
    case success_types::init_context_setup_resp:
      return uint_to_ran_ue_id(success_outcome.value.init_context_setup_resp()->ran_ue_ngap_id);
    case success_types::pdu_session_res_modify_resp:
      return uint_to_ran_ue_id(success_outcome.value.pdu_session_res_modify_resp()->ran_ue_ngap_id);
    case success_types::pdu_session_res_modify_confirm:
      return uint_to_ran_ue_id(success_outcome.value.pdu_session_res_modify_confirm()->ran_ue_ngap_id);
    case success_types::pdu_session_res_release_resp:
      return uint_to_ran_ue_id(success_outcome.value.pdu_session_res_release_resp()->ran_ue_ngap_id);
    case success_types::pdu_session_res_setup_resp:
      return uint_to_ran_ue_id(success_outcome.value.pdu_session_res_setup_resp()->ran_ue_ngap_id);
    case success_types::ue_context_mod_resp:
      return uint_to_ran_ue_id(success_outcome.value.ue_context_mod_resp()->ran_ue_ngap_id);
    case success_types::ue_context_release_complete:
      return uint_to_ran_ue_id(success_outcome.value.ue_context_release_complete()->ran_ue_ngap_id);
    case success_types::ue_context_resume_resp:
      return uint_to_ran_ue_id(success_outcome.value.ue_context_resume_resp()->ran_ue_ngap_id);
    case success_types::ue_context_suspend_resp:
      return uint_to_ran_ue_id(success_outcome.value.ue_context_suspend_resp()->ran_ue_ngap_id);
    default:
      break;
  }

  return std::nullopt;
}

std::optional<ran_ue_id_t>
srsran::srs_cu_cp::asn1_utils::get_ran_ue_id(const asn1::ngap::unsuccessful_outcome_s& unsuccessful_outcome)
{
  using namespace asn1::ngap;
  using unsuccess_types = ngap_elem_procs_o::unsuccessful_outcome_c::types_opts;

  switch (unsuccessful_outcome.value.type().value) {
    case unsuccess_types::ho_prep_fail:
      return uint_to_ran_ue_id(unsuccessful_outcome.value.ho_prep_fail()->ran_ue_ngap_id);
    case unsuccess_types::ue_context_mod_fail:
      return uint_to_ran_ue_id(unsuccessful_outcome.value.ue_context_mod_fail()->ran_ue_ngap_id);
    case unsuccess_types::ue_context_resume_fail:
      return uint_to_ran_ue_id(unsuccessful_outcome.value.ue_context_resume_fail()->ran_ue_ngap_id);
    case unsuccess_types::ue_context_suspend_fail:
      return uint_to_ran_ue_id(unsuccessful_outcome.value.ue_context_suspend_fail()->ran_ue_ngap_id);
    default:
      break;
  }

  return std::nullopt;
}

std::optional<ran_ue_id_t> srsran::srs_cu_cp::asn1_utils::get_ran_ue_id(const asn1::ngap::ngap_pdu_c& pdu)
{
  using namespace asn1::ngap;
  switch (pdu.type().value) {
    case ngap_pdu_c::types_opts::init_msg:
      return get_ran_ue_id(pdu.init_msg());
    case ngap_pdu_c::types_opts::successful_outcome:
      return get_ran_ue_id(pdu.successful_outcome());
    case ngap_pdu_c::types_opts::unsuccessful_outcome:
      return get_ran_ue_id(pdu.unsuccessful_outcome());
    default:
      break;
  }
  return std::nullopt;
}

std::optional<amf_ue_id_t> srsran::srs_cu_cp::asn1_utils::get_amf_ue_id(const asn1::ngap::init_msg_s& init_msg)
{
  using namespace asn1::ngap;
  using init_types = ngap_elem_procs_o::init_msg_c::types_opts;

  switch (init_msg.value.type()) {
    case init_types::ho_cancel:
      return uint_to_amf_ue_id(init_msg.value.ho_cancel()->amf_ue_ngap_id);
    case init_types::ho_required:
      return uint_to_amf_ue_id(init_msg.value.ho_required()->amf_ue_ngap_id);
    case init_types::ho_request:
      return uint_to_amf_ue_id(init_msg.value.ho_request()->amf_ue_ngap_id);
    case init_types::init_context_setup_request:
      return uint_to_amf_ue_id(init_msg.value.init_context_setup_request()->amf_ue_ngap_id);
    case init_types::pdu_session_res_modify_request:
      return uint_to_amf_ue_id(init_msg.value.pdu_session_res_modify_request()->amf_ue_ngap_id);
    case init_types::pdu_session_res_modify_ind:
      return uint_to_amf_ue_id(init_msg.value.pdu_session_res_modify_ind()->amf_ue_ngap_id);
    case init_types::pdu_session_res_release_cmd:
      return uint_to_amf_ue_id(init_msg.value.pdu_session_res_release_cmd()->amf_ue_ngap_id);
    case init_types::pdu_session_res_setup_request:
      return uint_to_amf_ue_id(init_msg.value.pdu_session_res_setup_request()->amf_ue_ngap_id);
    case init_types::ue_context_mod_request:
      return uint_to_amf_ue_id(init_msg.value.ue_context_mod_request()->amf_ue_ngap_id);
    case init_types::ue_context_release_cmd:
      switch (init_msg.value.ue_context_release_cmd()->ue_ngap_ids.type().value) {
        case asn1::ngap::ue_ngap_ids_c::types_opts::ue_ngap_id_pair:
          return uint_to_amf_ue_id(
              init_msg.value.ue_context_release_cmd()->ue_ngap_ids.ue_ngap_id_pair().amf_ue_ngap_id);
        case asn1::ngap::ue_ngap_ids_c::types_opts::amf_ue_ngap_id:
          return uint_to_amf_ue_id(init_msg.value.ue_context_release_cmd()->ue_ngap_ids.amf_ue_ngap_id());
        default:
          break;
      }
      return std::nullopt;
    case init_types::dl_nas_transport:
      return uint_to_amf_ue_id(init_msg.value.dl_nas_transport()->amf_ue_ngap_id);
    case init_types::error_ind:
      if (init_msg.value.error_ind()->amf_ue_ngap_id_present) {
        return uint_to_amf_ue_id(init_msg.value.error_ind()->amf_ue_ngap_id);
      }
      break;
    case init_types::init_ue_msg:
      return std::nullopt;
    case init_types::ul_nas_transport:
      return uint_to_amf_ue_id(init_msg.value.ul_nas_transport()->amf_ue_ngap_id);
    default:
      break;
  }

  return std::nullopt;
}

std::optional<amf_ue_id_t>
srsran::srs_cu_cp::asn1_utils::get_amf_ue_id(const asn1::ngap::successful_outcome_s& success_outcome)
{
  using namespace asn1::ngap;
  using success_types = ngap_elem_procs_o::successful_outcome_c::types_opts;

  switch (success_outcome.value.type()) {
    case success_types::ho_cancel_ack:
      return uint_to_amf_ue_id(success_outcome.value.ho_cancel_ack()->amf_ue_ngap_id);
    case success_types::ho_cmd:
      return uint_to_amf_ue_id(success_outcome.value.ho_cmd()->amf_ue_ngap_id);
    case success_types::ho_request_ack:
      return uint_to_amf_ue_id(success_outcome.value.ho_request_ack()->amf_ue_ngap_id);
    case success_types::init_context_setup_resp:
      return uint_to_amf_ue_id(success_outcome.value.init_context_setup_resp()->amf_ue_ngap_id);
    case success_types::pdu_session_res_modify_resp:
      return uint_to_amf_ue_id(success_outcome.value.pdu_session_res_modify_resp()->amf_ue_ngap_id);
    case success_types::pdu_session_res_modify_confirm:
      return uint_to_amf_ue_id(success_outcome.value.pdu_session_res_modify_confirm()->amf_ue_ngap_id);
    case success_types::pdu_session_res_release_resp:
      return uint_to_amf_ue_id(success_outcome.value.pdu_session_res_release_resp()->amf_ue_ngap_id);
    case success_types::pdu_session_res_setup_resp:
      return uint_to_amf_ue_id(success_outcome.value.pdu_session_res_setup_resp()->amf_ue_ngap_id);
    case success_types::ue_context_mod_resp:
      return uint_to_amf_ue_id(success_outcome.value.ue_context_mod_resp()->amf_ue_ngap_id);
    case success_types::ue_context_release_complete:
      return uint_to_amf_ue_id(success_outcome.value.ue_context_release_complete()->amf_ue_ngap_id);
    case success_types::ue_context_resume_resp:
      return uint_to_amf_ue_id(success_outcome.value.ue_context_resume_resp()->amf_ue_ngap_id);
    case success_types::ue_context_suspend_resp:
      return uint_to_amf_ue_id(success_outcome.value.ue_context_suspend_resp()->amf_ue_ngap_id);
    case success_types::ue_radio_cap_check_resp:
      return uint_to_amf_ue_id(success_outcome.value.ue_radio_cap_check_resp()->amf_ue_ngap_id);
    default:
      break;
  }

  return std::nullopt;
}

std::optional<amf_ue_id_t>
srsran::srs_cu_cp::asn1_utils::get_amf_ue_id(const asn1::ngap::unsuccessful_outcome_s& unsuccessful_outcome)
{
  using namespace asn1::ngap;
  using unsuccess_types = ngap_elem_procs_o::unsuccessful_outcome_c::types_opts;

  switch (unsuccessful_outcome.value.type()) {
    case unsuccess_types::ho_prep_fail:
      return uint_to_amf_ue_id(unsuccessful_outcome.value.ho_prep_fail()->amf_ue_ngap_id);
    case unsuccess_types::ho_fail:
      return uint_to_amf_ue_id(unsuccessful_outcome.value.ho_fail()->amf_ue_ngap_id);
    case unsuccess_types::init_context_setup_fail:
      return uint_to_amf_ue_id(unsuccessful_outcome.value.init_context_setup_fail()->amf_ue_ngap_id);
    case unsuccess_types::ue_context_mod_fail:
      return uint_to_amf_ue_id(unsuccessful_outcome.value.ue_context_mod_fail()->amf_ue_ngap_id);
    case unsuccess_types::ue_context_resume_fail:
      return uint_to_amf_ue_id(unsuccessful_outcome.value.ue_context_resume_fail()->amf_ue_ngap_id);
    case unsuccess_types::ue_context_suspend_fail:
      return uint_to_amf_ue_id(unsuccessful_outcome.value.ue_context_suspend_fail()->amf_ue_ngap_id);
    default:
      break;
  }

  return std::nullopt;
}

std::optional<amf_ue_id_t> srsran::srs_cu_cp::asn1_utils::get_amf_ue_id(const asn1::ngap::ngap_pdu_c& pdu)
{
  using namespace asn1::ngap;
  switch (pdu.type().value) {
    case ngap_pdu_c::types_opts::init_msg:
      return get_amf_ue_id(pdu.init_msg());
    case ngap_pdu_c::types_opts::successful_outcome:
      return get_amf_ue_id(pdu.successful_outcome());
    case ngap_pdu_c::types_opts::unsuccessful_outcome:
      return get_amf_ue_id(pdu.unsuccessful_outcome());
    default:
      break;
  }
  return std::nullopt;
}
