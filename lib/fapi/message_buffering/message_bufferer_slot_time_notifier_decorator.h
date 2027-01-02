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
#include "message_bufferer_slot_gateway_task_dispatcher.h"
#include "srsran/fapi/message_builders.h"
#include "srsran/fapi/messages/slot_indication.h"
#include "srsran/ran/slot_point.h"
#include "srsran/ran/subcarrier_spacing.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif
#include <chrono>
#include <functional>

namespace srsran {
namespace fapi {

class message_bufferer_slot_gateway_task_dispatcher;

/// Dummy slot time message notifier.
class message_bufferer_slot_time_notifier_dummy : public slot_time_message_notifier
{
public:
  // See interface for documentation.
  void on_slot_indication(const slot_indication_message& msg) override {}
};

inline slot_time_message_notifier& get_message_bufferer_slot_time_notifier_dummy()
{
  static message_bufferer_slot_time_notifier_dummy dummy_notifier;
  return dummy_notifier;
}

/// Advances the slot indication message by the value configured in construction.
class message_bufferer_slot_time_notifier_decorator : public slot_time_message_notifier
{
public:
  message_bufferer_slot_time_notifier_decorator(
      unsigned                                       l2_nof_slots_ahead_,
      subcarrier_spacing                             scs_,
      message_bufferer_slot_gateway_task_dispatcher& gateway_task_dispatcher_) :
    scs(scs_),
    l2_nof_slots_ahead(l2_nof_slots_ahead_),
#ifdef SRSRAN_USE_ZIG_FAPI
    l2_nof_slots_ahead_ns(srsran_fapi_zig_p4_slots_ahead_ns(l2_nof_slots_ahead,
                                                            slot_point(scs, 0).nof_slots_per_subframe())),
#else
    l2_nof_slots_ahead_ns(l2_nof_slots_ahead * 1000000 / slot_point(scs, 0).nof_slots_per_subframe()),
#endif
    gateway_task_dispatcher(gateway_task_dispatcher_),
    notifier(get_message_bufferer_slot_time_notifier_dummy())
  {
  }

  // See interface for documentation.
  void on_slot_indication(const slot_indication_message& msg) override
  {
    slot_point slot(scs, msg.sfn, msg.slot);

    // First update the current slot of the gateway task dispatcher.
    gateway_task_dispatcher.update_current_slot(slot);

    // Notify the upper layers.
    slot_point delayed_slot = slot + l2_nof_slots_ahead;
    notifier.get().on_slot_indication(build_slot_indication_message(
        delayed_slot.sfn(), delayed_slot.slot_index(), msg.time_point + l2_nof_slots_ahead_ns));

    // Forward cached messages.
    gateway_task_dispatcher.forward_cached_messages(slot);
  }

  // Configures the message bufferer notifier to the given one.
  void set_slot_time_notifier(slot_time_message_notifier& time_notifier) { notifier = std::ref(time_notifier); }

private:
  const subcarrier_spacing                           scs;
  const unsigned                                     l2_nof_slots_ahead;
  const std::chrono::nanoseconds                     l2_nof_slots_ahead_ns;
  message_bufferer_slot_gateway_task_dispatcher&     gateway_task_dispatcher;
  std::reference_wrapper<slot_time_message_notifier> notifier;
};

} // namespace fapi
} // namespace srsran
