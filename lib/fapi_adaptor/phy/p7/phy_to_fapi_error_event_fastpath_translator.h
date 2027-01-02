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

#include "srsran/fapi/error_message_notifier.h"
#include "srsran/phy/upper/upper_phy_error_notifier.h"
#include "srsran/fapi/message_builders.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi_adaptor {

class phy_to_fapi_error_notifier_dummy : public fapi::error_message_notifier
{
public:
  void on_error_indication(const fapi::error_indication_message& msg) override {}
};

inline phy_to_fapi_error_notifier_dummy& get_phy_to_fapi_error_dummy_notifier()
{
  static phy_to_fapi_error_notifier_dummy dummy_notifier;
  return dummy_notifier;
}

/// \brief PHY-to-FAPI error event fastpath translator.
///
/// This class listens to upper PHY error events and translates them into FAPI ERROR.indication messages that are sent
/// through the FAPI error-specific message notifier.
class phy_to_fapi_error_event_fastpath_translator : public upper_phy_error_notifier
{
public:
  phy_to_fapi_error_event_fastpath_translator() : error_notifier(&get_phy_to_fapi_error_dummy_notifier()) {}

  // See interface for documentation.
  void on_late_downlink_message(slot_point dl_frame_slot) override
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

  // See interface for documentation.
  void on_late_uplink_message(slot_point ul_frame_slot) override
  {
    error_notifier->on_error_indication(fapi::build_msg_error_indication(
        ul_frame_slot.sfn(), ul_frame_slot.slot_index(), fapi::message_type_id::ul_tti_request));
  }

  // See interface for documentation.
  void on_late_prach_message(slot_point prach_msg_slot) override {}

  /// Configures the FAPI error-specific notifier to the given one.
  void set_error_message_notifier(fapi::error_message_notifier& fapi_error_notifier)
  {
    error_notifier = &fapi_error_notifier;
  }

private:
  /// Error indication notifier.
  fapi::error_message_notifier* error_notifier;
};

} // namespace fapi_adaptor
} // namespace srsran
