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
#include "srsran/srslog/srslog.h"
#include "../decorator_helpers/error_notifier_dummy.h"
#include "message_loggers.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi {

static error_message_notifier_dummy error_dummy_notifier;

/// Adds logging information over the implemented interface.
class logging_error_notifier_decorator : public error_message_notifier
{
public:
  logging_error_notifier_decorator(unsigned sector_id_, srslog::basic_logger& logger_) :
    sector_id(sector_id_), logger(logger_), notifier(&error_dummy_notifier)
  {
  }

  // See interface for documentation.
  void on_error_indication(const error_indication_message& msg) override
  {
    log_error_indication(msg, sector_id, logger);
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(notifier) != 0) {
      notifier->on_error_indication(msg);
    }
#else
    notifier->on_error_indication(msg);
#endif
  }

  /// Sets the error message notifier to the given one.
  void set_error_message_notifier(error_message_notifier& error_notifier)
  {
    notifier = &error_notifier;
  }

private:
  /// Sector identifier.
  const unsigned sector_id;
  /// FAPI logger.
  srslog::basic_logger& logger;
  /// Error notifier.
  error_message_notifier* notifier;
};

} // namespace fapi
} // namespace srsran
