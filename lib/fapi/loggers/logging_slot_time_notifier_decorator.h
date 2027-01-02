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
#include "srsran/srslog/srslog.h"
#include "../decorator_helpers/slot_time_notifier_dummy.h"
#include "message_loggers.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi {

static slot_time_message_notifier_dummy slot_time_dummy_notifier;

/// Adds logging information over the implemented interface.
class logging_slot_time_notifier_decorator : public slot_time_message_notifier
{
public:
  explicit logging_slot_time_notifier_decorator(unsigned sector_id_, srslog::basic_logger& logger_) :
    sector_id(sector_id_), logger(logger_), notifier(&slot_time_dummy_notifier)
  {
  }

  // See interface for documentation.
  void on_slot_indication(const slot_indication_message& msg) override
  {
    log_slot_indication(msg, sector_id, logger);
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(notifier) != 0) {
      notifier->on_slot_indication(msg);
    }
#else
    notifier->on_slot_indication(msg);
#endif
  }

  /// Sets the slot time message notifier to the given one.
  void set_slot_time_message_notifier(slot_time_message_notifier& time_notifier)
  {
    notifier = &time_notifier;
  }

private:
  const unsigned              sector_id;
  srslog::basic_logger&       logger;
  slot_time_message_notifier* notifier;
};

} // namespace fapi
} // namespace srsran
