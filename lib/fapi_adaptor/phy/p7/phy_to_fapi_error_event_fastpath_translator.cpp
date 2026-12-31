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

#include "phy_to_fapi_error_event_fastpath_translator.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif
#include "srsran/fapi/message_builders.h"

using namespace srsran;
using namespace fapi_adaptor;

namespace {
class error_notifier_dummy : public fapi::error_message_notifier
{
public:
  void on_error_indication(const fapi::error_indication_message& msg) override {}
};

} // namespace

static error_notifier_dummy dummy_notifier;

phy_to_fapi_error_event_fastpath_translator::phy_to_fapi_error_event_fastpath_translator() :
  error_notifier(&dummy_notifier)
{
}

void phy_to_fapi_error_event_fastpath_translator::on_late_downlink_message(srsran::slot_point dl_frame_slot)
{
#ifdef SRSRAN_USE_ZIG_FAPI
  if (srsran_fapi_zig_p4_ptr_valid(error_notifier) != 0) {
    error_notifier->on_error_indication(fapi::build_msg_error_indication(
        dl_frame_slot.sfn(), dl_frame_slot.slot_index(), fapi::message_type_id::dl_tti_request));
  }
#else
  error_notifier->on_error_indication(fapi::build_msg_error_indication(
      dl_frame_slot.sfn(), dl_frame_slot.slot_index(), fapi::message_type_id::dl_tti_request));
#endif
}

void phy_to_fapi_error_event_fastpath_translator::on_late_uplink_message(srsran::slot_point ul_frame_slot)
{
  error_notifier->on_error_indication(fapi::build_msg_error_indication(
      ul_frame_slot.sfn(), ul_frame_slot.slot_index(), fapi::message_type_id::ul_tti_request));
}

void phy_to_fapi_error_event_fastpath_translator::on_late_prach_message(slot_point prach_msg_slot)
{
  // Do nothing.
}
