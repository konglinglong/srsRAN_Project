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

#include "srsran/fapi/slot_time_message_notifier.h"
#include "srsran/phy/upper/upper_phy_timing_handler.h"
#include "srsran/phy/upper/upper_phy_timing_notifier.h"
#include "fapi_to_phy_fastpath_translator.h"
#include "srsran/fapi/message_builders.h"
#include "srsran/phy/upper/upper_phy_timing_context.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi_adaptor {

class phy_to_fapi_slot_time_notifier_dummy : public fapi::slot_time_message_notifier
{
public:
  void on_slot_indication(const fapi::slot_indication_message& msg) override {}
};

inline phy_to_fapi_slot_time_notifier_dummy& get_phy_to_fapi_time_dummy_notifier()
{
  static phy_to_fapi_slot_time_notifier_dummy dummy_time_notifier;
  return dummy_time_notifier;
}

class fapi_to_phy_fastpath_translator;

/// \brief PHY-to-FAPI time event fastpath translator.
///
/// This class listens to upper PHY timing events and translates them into FAPI indication messages that are sent
/// through the FAPI time-specific message notifier.
class phy_to_fapi_time_event_fastpath_translator : public upper_phy_timing_notifier
{
public:
  /// \brief Constructor for the PHY-to-FAPI time event fastpath translator.
  ///
  /// \param[in] translator_ FAPI-to-PHY translator.
  explicit phy_to_fapi_time_event_fastpath_translator(fapi_to_phy_fastpath_translator& translator_) :
    translator(translator_), time_notifier(&get_phy_to_fapi_time_dummy_notifier())
  {
  }

  // See interface for documentation.
  void on_tti_boundary(const upper_phy_timing_context& context) override
  {
    translator.handle_new_slot(context.slot);
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(time_notifier) != 0) {
      time_notifier->on_slot_indication(
          fapi::build_slot_indication_message(context.slot.sfn(), context.slot.slot_index(), context.time_point));
    }
#else
    time_notifier->on_slot_indication(
        fapi::build_slot_indication_message(context.slot.sfn(), context.slot.slot_index(), context.time_point));
#endif
  }

  /// \brief Configures the FAPI slot-based, time-specific notifier to the given one.
  void set_slot_time_message_notifier(fapi::slot_time_message_notifier& fapi_time_slot_notifier)
  {
    time_notifier = &fapi_time_slot_notifier;
  }

private:
  /// FAPI to PHY data translator.
  fapi_to_phy_fastpath_translator& translator;
  /// FAPI slot-based, time-specific message notifier.
  fapi::slot_time_message_notifier* time_notifier;
};

} // namespace fapi_adaptor
} // namespace srsran
