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

#include "decorator_helpers/slot_last_message_notifier_dispatcher.h"
#include "logging_error_notifier_decorator.h"
#include "logging_slot_data_notifier_decorator.h"
#include "logging_slot_gateway_decorator.h"
#include "logging_slot_time_notifier_decorator.h"
#include "srsran/fapi/decorator.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi {

class logging_decorator_impl : public fapi_decorator
{
public:
  logging_decorator_impl(unsigned                    sector_id,
                         srslog::basic_logger&       logger,
                         slot_message_gateway&       gateway_,
                         slot_last_message_notifier& last_msg_notifier_) :
    fapi_decorator({}),
    data_notifier(sector_id, logger),
    error_notifier(sector_id, logger),
    time_notifier(sector_id, logger),
    gateway(sector_id, logger, gateway_)
  {
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(&last_msg_notifier_) != 0) {
      last_msg_notifier.set_slot_last_message_notifier(last_msg_notifier_);
    }
#else
    last_msg_notifier.set_slot_last_message_notifier(last_msg_notifier_);
#endif
  }

  logging_decorator_impl(unsigned                        sector_id,
                         srslog::basic_logger&           logger,
                         std::unique_ptr<fapi_decorator> next_decorator_) :
    fapi_decorator({std::move(next_decorator_)}),
    data_notifier(sector_id, logger),
    error_notifier(sector_id, logger),
    time_notifier(sector_id, logger),
    gateway(sector_id, logger, next_decorator->get_slot_message_gateway())
  {
    last_msg_notifier.set_slot_last_message_notifier(next_decorator->get_slot_last_message_notifier());
    connect_notifiers();
  }

  // See interface for documentation.
  slot_last_message_notifier& get_slot_last_message_notifier() override { return last_msg_notifier; }

  // See interface for documentation.
  slot_message_gateway& get_slot_message_gateway() override { return gateway; }

  // See interface for documentation.
  void set_slot_data_message_notifier(slot_data_message_notifier& notifier) override
  {
    data_notifier.set_slot_data_message_notifier(notifier);
  }

  // See interface for documentation.
  void set_error_message_notifier(error_message_notifier& notifier) override
  {
    error_notifier.set_error_message_notifier(notifier);
  }

  // See interface for documentation.
  void set_slot_time_message_notifier(slot_time_message_notifier& notifier) override
  {
    time_notifier.set_slot_time_message_notifier(notifier);
  }

private:
  // See interface for documentation.
  slot_data_message_notifier& get_slot_data_message_notifier_from_this_decorator() override
  {
    return data_notifier;
  }

  // See interface for documentation.
  error_message_notifier& get_error_message_notifier_from_this_decorator() override
  {
    return error_notifier;
  }

  // See interface for documentation.
  slot_time_message_notifier& get_slot_time_message_notifier_from_this_decorator() override
  {
    return time_notifier;
  }

private:
  logging_slot_data_notifier_decorator  data_notifier;
  logging_error_notifier_decorator      error_notifier;
  logging_slot_time_notifier_decorator  time_notifier;
  slot_last_message_notifier_dispatcher last_msg_notifier;
  logging_slot_gateway_decorator        gateway;
};

} // namespace fapi
} // namespace srsran
