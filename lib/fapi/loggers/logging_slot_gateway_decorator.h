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

#include "srsran/fapi/slot_message_gateway.h"
#include "srsran/srslog/srslog.h"
#include "message_loggers.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi {

/// Adds logging information over the implemented interface.
class logging_slot_gateway_decorator : public slot_message_gateway
{
public:
  logging_slot_gateway_decorator(unsigned sector_id_, srslog::basic_logger& logger_, slot_message_gateway& gateway_) :
    sector_id(sector_id_), logger(logger_), gateway(gateway_)
  {
  }

  // See interface for documentation.
  void dl_tti_request(const dl_tti_request_message& msg) override
  {
    log_dl_tti_request(msg, sector_id, logger);
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_ptr_valid(&gateway) != 0) {
      gateway.dl_tti_request(msg);
    }
#else
    gateway.dl_tti_request(msg);
#endif
  }

  // See interface for documentation.
  void ul_tti_request(const ul_tti_request_message& msg) override
  {
    log_ul_tti_request(msg, sector_id, logger);
    gateway.ul_tti_request(msg);
  }

  // See interface for documentation.
  void ul_dci_request(const ul_dci_request_message& msg) override
  {
    log_ul_dci_request(msg, sector_id, logger);
    gateway.ul_dci_request(msg);
  }

  // See interface for documentation.
  void tx_data_request(const tx_data_request_message& msg) override
  {
    log_tx_data_request(msg, sector_id, logger);
    gateway.tx_data_request(msg);
  }

private:
  const unsigned        sector_id;
  srslog::basic_logger& logger;
  slot_message_gateway& gateway;
};

} // namespace fapi
} // namespace srsran
