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

#include "downlink_processor_baseband_impl.h"
#include "srsran/adt/blocking_queue.h"
#include "srsran/phy/lower/processors/downlink/downlink_processor.h"
#include "srsran/phy/lower/processors/downlink/pdxch/pdxch_processor.h"
#include "srsran/phy/lower/lower_phy_timing_context.h"
#include "srsran/phy/lower/processors/downlink/pdxch/pdxch_processor_baseband.h"
#include "srsran/phy/support/resource_grid_context.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

/// Implements a software generic lower PHY downlink processor.
class downlink_processor_impl : public lower_phy_downlink_processor
{
public:
  /// \brief Constructs a software generic lower PHY downlink processor that can process downlink resource grids.
  /// \param[in] pdxch_proc PDxCH processor.
  /// \param[in] config     Downlink processor configuration.
  downlink_processor_impl(std::unique_ptr<pdxch_processor>                 pdxch_proc_,
                          const downlink_processor_baseband_configuration& config) :
    pdxch_proc(std::move(pdxch_proc_)), downlink_proc_baseband(pdxch_proc->get_baseband(), config)
  {
    srsran_assert(pdxch_proc, "Invalid PDxCH processor.");
  }

  // See interface for documentation.
  void connect(downlink_processor_notifier& notifier, pdxch_processor_notifier& pdxch_notifier) override
  {
    downlink_proc_baseband.connect(notifier);
    pdxch_proc->connect(pdxch_notifier);
  }

  // See interface for documentation.
  void stop() override { pdxch_proc->stop(); }

  // See interface for documentation.
  baseband_cfo_processor& get_cfo_control() override { return downlink_proc_baseband.get_cfo_control(); }

  // See interface for documentation.
  lower_phy_center_freq_controller& get_carrier_center_frequency_control() override
  {
    return pdxch_proc->get_center_freq_control();
  }

  // See interface for documentation.
  lower_phy_tx_time_offset_controller& get_tx_time_offset_control() override { return downlink_proc_baseband; }

  // See interface for documentation.
  pdxch_processor_request_handler& get_downlink_request_handler() override
  {
    return pdxch_proc->get_request_handler();
  }

  // See interface for documentation.
  downlink_processor_baseband& get_baseband() override { return downlink_proc_baseband; }

private:
  /// PDxCH processor.
  std::unique_ptr<pdxch_processor> pdxch_proc;
  /// Baseband processor.
  downlink_processor_baseband_impl downlink_proc_baseband;
};

} // namespace srsran
