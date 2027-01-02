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
#include "srsran/ran/subcarrier_spacing.h"
#include "srsran/fapi/messages/slot_indication.h"
#include "srsran/mac/mac_cell_slot_handler.h"
#include "srsran/mac/mac_cell_timing_context.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {

class mac_cell_slot_handler;

namespace fapi_adaptor {

class mac_cell_slot_handler_dummy : public mac_cell_slot_handler
{
public:
  void handle_slot_indication(const mac_cell_timing_context& context) override {}
  void handle_error_indication(slot_point sl_tx, error_event event) override {}
  void handle_stop_indication() override {}
};

inline mac_cell_slot_handler_dummy& get_fapi_to_mac_dummy_slot_handler()
{
  static mac_cell_slot_handler_dummy mac_dummy_handler;
  return mac_dummy_handler;
}

/// \brief FAPI-to-MAC timing message fastpath translator.
///
/// This class listens to slot-based, time-specific FAPI message events and translates them to the suitable data types
/// for the MAC layer.
class fapi_to_mac_time_msg_fastpath_translator : public fapi::slot_time_message_notifier
{
public:
  explicit fapi_to_mac_time_msg_fastpath_translator(subcarrier_spacing scs_) :
    scs(scs_), mac_slot_handler(&get_fapi_to_mac_dummy_slot_handler())
  {
  }

  // See interface for documentation.
  void on_slot_indication(const fapi::slot_indication_message& msg) override
  {
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(mac_slot_handler) != 0) {
      mac_slot_handler->handle_slot_indication({slot_point(to_numerology_value(scs), msg.sfn, msg.slot), msg.time_point});
    }
#else
    mac_slot_handler->handle_slot_indication({slot_point(to_numerology_value(scs), msg.sfn, msg.slot), msg.time_point});
#endif
  }

  /// Sets the given cell-specific slot handler. This handler will be used to receive new slot notifications.
  void set_cell_slot_handler(mac_cell_slot_handler& handler) { mac_slot_handler = &handler; }

private:
  const subcarrier_spacing scs;
  mac_cell_slot_handler*   mac_slot_handler;
};

} // namespace fapi_adaptor
} // namespace srsran
