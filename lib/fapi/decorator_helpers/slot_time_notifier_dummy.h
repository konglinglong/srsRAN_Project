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

#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

#include "srsran/fapi/slot_time_message_notifier.h"

namespace srsran {
namespace fapi {

/// Dummy FAPI slot time message notifier that will close the application if its methods are called.
class slot_time_message_notifier_dummy : public slot_time_message_notifier
{
public:
  // See interface for documentation.
  inline void on_slot_indication(const slot_indication_message& msg) override
  {
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(this) != 0) {
      report_error("Dummy FAPI slot time message notifier cannot handle given slot indication");
    }
#else
    report_error("Dummy FAPI slot time message notifier cannot handle given slot indication");
#endif
  }
};

} // namespace fapi
} // namespace srsran
