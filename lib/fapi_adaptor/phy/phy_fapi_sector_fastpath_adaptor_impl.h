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
#include "srsran/support/srsran_assert.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

#include "srsran/fapi_adaptor/phy/p7/phy_fapi_p7_sector_fastpath_adaptor.h"
#include "srsran/fapi_adaptor/phy/phy_fapi_sector_fastpath_adaptor.h"
#include <memory>

namespace srsran {
class uplink_request_processor;

namespace fapi_adaptor {

/// PHY-FAPI bidirectional sector fastpath adaptor implementation.
class phy_fapi_sector_fastpath_adaptor_impl : public phy_fapi_sector_fastpath_adaptor
{
public:
  explicit phy_fapi_sector_fastpath_adaptor_impl(std::unique_ptr<phy_fapi_p7_sector_fastpath_adaptor> p7_adaptor_) :
    p7_adaptor(std::move(p7_adaptor_))
  {
#ifdef SRSRAN_USE_ZIG_FAPI
    srsran_assert(srsran_fapi_zig_p4_ptr_valid(p7_adaptor.get()) != 0, "Invalid PHY-FAPI P7 sector adaptor");
#else
    srsran_assert(p7_adaptor, "Invalid PHY-FAPI P7 sector adaptor");
#endif
  }

  // See interface for documentation.
  phy_fapi_p7_sector_fastpath_adaptor& get_p7_sector_adaptor() override { return *p7_adaptor; }

private:
  std::unique_ptr<phy_fapi_p7_sector_fastpath_adaptor> p7_adaptor;
};

} // namespace fapi_adaptor
} // namespace srsran
