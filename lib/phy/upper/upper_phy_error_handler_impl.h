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

#include "srsran/phy/upper/uplink_slot_processor.h"
#include "srsran/phy/upper/upper_phy_error_handler.h"
#include "srsran/phy/upper/upper_phy_error_notifier.h"
#include <functional>

namespace srsran {

class upper_phy_error_notifier_dummy : public upper_phy_error_notifier
{
public:
  void on_late_downlink_message(slot_point dl_msg_slot) override {}
  void on_late_uplink_message(slot_point ul_msg_slot) override {}
  void on_late_prach_message(slot_point prach_msg_slot) override {}
};

inline upper_phy_error_notifier_dummy& get_upper_phy_error_notifier_dummy()
{
  static upper_phy_error_notifier_dummy dummy_notifier;
  return dummy_notifier;
}

/// Upper physical layer error handler implementation.
class upper_phy_error_handler_impl : public upper_phy_error_handler
{
public:
  upper_phy_error_handler_impl(uplink_slot_processor_pool& ul_proc_pool_) :
    ul_proc_pool(ul_proc_pool_), error_notifier(get_upper_phy_error_notifier_dummy())
  {
  }

  // See interface for documentation.
  void handle_late_downlink_message(slot_point slot) override
  {
    error_notifier.get().on_late_downlink_message(slot);
  }

  // See interface for documentation.
  void handle_late_uplink_message(slot_point slot) override
  {
    error_notifier.get().on_late_uplink_message(slot);
    ul_proc_pool.get_slot_processor(slot).discard_slot();
  }

  // See interface for documentation.
  void handle_late_prach_message(slot_point slot) override
  {
    error_notifier.get().on_late_prach_message(slot);
  }

  /// Sets the given notifier as the error notifier of this handler.
  void set_error_notifier(upper_phy_error_notifier& notifier) { error_notifier = std::ref(notifier); }

private:
  uplink_slot_processor_pool&                      ul_proc_pool;
  std::reference_wrapper<upper_phy_error_notifier> error_notifier;
};

} // namespace srsran
