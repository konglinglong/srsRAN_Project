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

#include "srsran/e2/e2.h"
#include "srsran/e2/e2sm/e2sm.h"
#include <map>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_PROTO
#include "srsran/zig/proto.h"
#endif

namespace srsran {
class e2sm_ccc_impl : public e2sm_interface
{
public:
  e2sm_ccc_impl(srslog::basic_logger& logger_, e2sm_handler& e2sm_packer_) :
    logger(logger_), e2sm_packer(e2sm_packer_)
  {
  }

  e2sm_handler& get_e2sm_packer() override { return e2sm_packer; }

  bool action_supported(const asn1::e2ap::ric_action_to_be_setup_item_s& ric_action) override
  {
    logger.debug("No action supported.");
    return false;
  }

  std::unique_ptr<e2sm_report_service> get_e2sm_report_service(const srsran::byte_buffer& action_definition) override
  {
    logger.debug("Report service not supported.");
    return nullptr;
  }

  e2sm_control_service* get_e2sm_control_service(const e2sm_ric_control_request& request) override
  {
    using namespace asn1::e2ap;
    using namespace asn1::e2sm_ccc;
    const auto& ctrl_hdr       = std::get<ric_ctrl_hdr_s>(request.request_ctrl_hdr);
    int64_t     ric_style_type = ctrl_hdr.ctrl_hdr_format.ctrl_hdr_format1().ric_style_type;

    if (control_services.find(ric_style_type) != control_services.end()) {
      return control_services.at(ric_style_type).get();
    }
    return nullptr;
  }

  bool add_e2sm_control_service(std::unique_ptr<e2sm_control_service> control_service) override
  {
    if (control_service == nullptr) {
      return false;
    }
    // Only 2 control service styles are defined.
#ifdef SRSRAN_USE_ZIG_PROTO
    if (srsran_proto_zig_e2sm_ccc_control_style_valid(control_service->get_style_type()) == 0) {
#else
    if (control_service->get_style_type() == 0 or control_service->get_style_type() > 2) {
#endif
      return false;
    }
    control_services.emplace(control_service->get_style_type(), std::move(control_service));
    return true;
  }

private:
  srslog::basic_logger&                                     logger;
  e2sm_handler&                                             e2sm_packer;
  std::map<uint32_t, std::unique_ptr<e2sm_control_service>> control_services;
};

} // namespace srsran
