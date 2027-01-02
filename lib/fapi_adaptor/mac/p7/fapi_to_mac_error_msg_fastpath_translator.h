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
#include "srsran/ran/subcarrier_spacing.h"
#include "srsran/fapi/messages/error_indication.h"
#include "srsran/mac/mac_cell_slot_handler.h"
#include "srsran/mac/mac_cell_timing_context.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {

class mac_cell_slot_handler;

namespace fapi_adaptor {

class fapi_to_mac_error_msg_dummy_slot_handler : public mac_cell_slot_handler
{
public:
  void handle_slot_indication(const mac_cell_timing_context& context) override {}
  void handle_error_indication(slot_point sl_tx, error_event event) override {}
  void handle_stop_indication() override {}
};

inline mac_cell_slot_handler& get_fapi_to_mac_error_msg_dummy_slot_handler()
{
  static fapi_to_mac_error_msg_dummy_slot_handler dummy;
  return dummy;
}

inline mac_cell_slot_handler::error_event fapi_to_mac_to_error_event(fapi::error_code_id code,
                                                                     fapi::message_type_id id)
{
  mac_cell_slot_handler::error_event mac_event{};

  switch (code) {
    case fapi::error_code_id::out_of_sync:
    case fapi::error_code_id::msg_slot_err:
      if (id == fapi::message_type_id::dl_tti_request) {
        mac_event.pdsch_discarded = true;
        mac_event.pdcch_discarded = true;
      } else {
        mac_event.pusch_and_pucch_discarded = true;
      }
      break;
    case fapi::error_code_id::msg_invalid_sfn:
      if (id == fapi::message_type_id::ul_dci_request) {
        mac_event.pdcch_discarded = true;
      } else {
        mac_event.pdsch_discarded = true;
      }
      break;
    case fapi::error_code_id::msg_ul_dci_err:
      mac_event.pdcch_discarded = true;
      break;
    case fapi::error_code_id::msg_tx_err:
      mac_event.pdsch_discarded = true;
      break;
    default:
      break;
  }

  return mac_event;
}

/// \brief FAPI-to-MAC error message fastpath translator.
///
/// This class listens to slot-based, error-specific FAPI message events and translates them to the suitable data types
/// for the MAC layer.
class fapi_to_mac_error_msg_fastpath_translator : public fapi::error_message_notifier
{
public:
  explicit fapi_to_mac_error_msg_fastpath_translator(subcarrier_spacing scs_) :
    scs(scs_), mac_slot_handler(&get_fapi_to_mac_error_msg_dummy_slot_handler())
  {
  }

  // See interface for documentation.
  void on_error_indication(const fapi::error_indication_message& msg) override
  {
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(mac_slot_handler) == 0) {
      return;
    }
#endif
    mac_slot_handler->handle_error_indication(slot_point(to_numerology_value(scs), msg.sfn, msg.slot),
                                              fapi_to_mac_to_error_event(msg.error_code, msg.message_id));
  }

  /// Sets the given cell-specific slot handler. This handler will be used to receive error notifications.
  void set_cell_slot_handler(mac_cell_slot_handler& handler) { mac_slot_handler = &handler; }

private:
  const subcarrier_spacing scs;
  mac_cell_slot_handler*   mac_slot_handler;
};

} // namespace fapi_adaptor
} // namespace srsran
