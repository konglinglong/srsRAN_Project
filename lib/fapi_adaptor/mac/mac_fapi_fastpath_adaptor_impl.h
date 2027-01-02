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

#include "srsran/fapi_adaptor/mac/mac_fapi_fastpath_adaptor.h"
#include "srsran/fapi_adaptor/mac/mac_fapi_sector_fastpath_adaptor.h"
#include "srsran/fapi_adaptor/mac/operation_controller.h"
#include "srsran/support/srsran_assert.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif
#include <memory>
#include <vector>

namespace srsran {
namespace fapi_adaptor {

/// MAC-FAPI fastpath adaptor implementation.
class mac_fapi_fastpath_adaptor_impl : public mac_fapi_fastpath_adaptor
{
public:
  explicit mac_fapi_fastpath_adaptor_impl(
      std::vector<std::unique_ptr<mac_fapi_sector_fastpath_adaptor>> sector_adaptors_) :
    sector_adaptors(std::move(sector_adaptors_))
  {
    srsran_assert(!sector_adaptors.empty(), "Cannot create a MAC FAPI adaptor with zero cells");
  }

  // See interface for documentation.
  mac_fapi_sector_fastpath_adaptor& get_sector_adaptor(unsigned cell_id) override
  {
#ifdef SRSRAN_USE_ZIG_FAPI
    srsran_assert(srsran_fapi_zig_p4_index_exceeds(cell_id, static_cast<uint32_t>(sector_adaptors.size())) == 0,
#else
    srsran_assert(cell_id < sector_adaptors.size(),
#endif
                  "Invalid cell identifier '{}'. Valid cell id range '[0-{})'",
                  cell_id,
                  sector_adaptors.size());
    return *sector_adaptors[cell_id];
  }

  // See interface for documentation.
  void stop() override
  {
    for (auto& sector : sector_adaptors) {
      sector->get_operation_controller().stop();
    }
  }

private:
  std::vector<std::unique_ptr<mac_fapi_sector_fastpath_adaptor>> sector_adaptors;
};

} // namespace fapi_adaptor
} // namespace srsran
