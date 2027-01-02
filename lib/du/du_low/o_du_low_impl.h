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

#include "o_du_low_metrics_collector_impl.h"
#include "srsran/du/du_low/du_low.h"
#include "srsran/du/du_low/o_du_low.h"
#include "srsran/du/du_operation_controller.h"
#include "srsran/fapi_adaptor/phy/phy_fapi_fastpath_adaptor.h"
#include "srsran/fapi_adaptor/phy/phy_fapi_sector_fastpath_adaptor.h"
#include "srsran/fapi_adaptor/phy/p7/phy_fapi_p7_sector_fastpath_adaptor.h"
#include "srsran/phy/upper/upper_phy.h"
#include "srsran/support/srsran_assert.h"
#include <memory>

namespace srsran {
namespace srs_du {

class o_du_low_impl final : public o_du_low, public du_operation_controller
{
public:
  o_du_low_impl(std::unique_ptr<du_low>                                  du_lo_,
                std::unique_ptr<fapi_adaptor::phy_fapi_fastpath_adaptor> fapi_adaptor_,
                unsigned                                                 nof_cells) :
    du_lo(std::move(du_lo_)),
    fapi_fastpath_adaptor(std::move(fapi_adaptor_)),
    metrics_collector(du_lo->get_metrics_collector())
  {
    srsran_assert(du_lo, "Invalid DU low");
    srsran_assert(fapi_fastpath_adaptor, "Invalid PHY-FAPI adapter");

    for (unsigned i = 0; i != nof_cells; ++i) {
      upper_phy&                                      upper          = du_lo->get_upper_phy(i);
      fapi_adaptor::phy_fapi_sector_fastpath_adaptor& sector_adaptor = fapi_fastpath_adaptor->get_sector_adaptor(i);

      upper.set_rx_results_notifier(sector_adaptor.get_p7_sector_adaptor().get_rx_results_notifier());
      upper.set_timing_notifier(sector_adaptor.get_p7_sector_adaptor().get_timing_notifier());
      upper.set_error_notifier(sector_adaptor.get_p7_sector_adaptor().get_error_notifier());
    }
  }

  // See interface for documentation.
  du_low& get_du_low() override { return *du_lo; }

  // See interface for documentation.
  du_operation_controller& get_operation_controller() override { return *this; }

  // See interface for documentation.
  fapi_adaptor::phy_fapi_fastpath_adaptor& get_phy_fapi_fastpath_adaptor() override
  {
    return *fapi_fastpath_adaptor;
  }

  // See interface for documentation.
  o_du_low_metrics_collector_impl* get_metrics_collector() override
  {
    return metrics_collector.enabled() ? &metrics_collector : nullptr;
  }

  // See interface for documentation.
  void start() override
  {
    // Nothing to do as the FAPI adaptor and DU low are stateless.
  }

  // See interface for documentation.
  void stop() override
  {
    srsran_assert(du_lo, "Invalid DU low object");
    du_lo->get_operation_controller().stop();
  }

private:
  std::unique_ptr<du_low>                                  du_lo;
  std::unique_ptr<fapi_adaptor::phy_fapi_fastpath_adaptor> fapi_fastpath_adaptor;
  o_du_low_metrics_collector_impl                          metrics_collector;
};

} // namespace srs_du
} // namespace srsran
