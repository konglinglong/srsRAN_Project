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

#include "srsran/fapi_adaptor/mac/mac_fapi_fastpath_adaptor_factory.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif
#include "mac_fapi_fastpath_adaptor_impl.h"
#include "mac_fapi_sector_fastpath_adaptor_impl.h"
#include "p7/mac_fapi_p7_sector_fastpath_adaptor_factory_impl.h"
#include "srsran/fapi_adaptor/mac/mac_fapi_fastpath_adaptor_config.h"

namespace srsran {
namespace fapi_adaptor {

/// Implementation of the MAC-FAPI adaptor factory.
class mac_fapi_fastpath_adaptor_factory_impl : public mac_fapi_fastpath_adaptor_factory
{
public:
  // See interface for documentation.
  std::unique_ptr<mac_fapi_fastpath_adaptor> create(const mac_fapi_fastpath_adaptor_config& config,
                                                    mac_fapi_fastpath_adaptor_dependencies  dependencies) override
  {
    std::vector<std::unique_ptr<mac_fapi_sector_fastpath_adaptor>> sectors;
    for (unsigned i = 0, e = config.sectors.size(); i != e; ++i) {
      const auto& p7_sector_cfg          = config.sectors[i].p7_config;
      auto&       p7_sector_dependencies = dependencies.sectors[i].p7_dependencies;
      auto        p7_adaptor = create_mac_fapi_p7_sector_fastpath_adaptor(p7_sector_cfg, std::move(p7_sector_dependencies));
      auto        sector_adaptor = std::make_unique<mac_fapi_sector_fastpath_adaptor_impl>(std::move(p7_adaptor));
      sectors.push_back(std::move(sector_adaptor));
    }
#ifdef SRSRAN_USE_ZIG_FAPI
    if (srsran_fapi_zig_p4_factory_enabled() != 0) {
      return std::make_unique<mac_fapi_fastpath_adaptor_impl>(std::move(sectors));
    }
    return nullptr;
#else
    return std::make_unique<mac_fapi_fastpath_adaptor_impl>(std::move(sectors));
#endif
  }
};

inline std::unique_ptr<mac_fapi_fastpath_adaptor_factory> create_mac_fapi_fastpath_adaptor_factory()
{
  return std::make_unique<mac_fapi_fastpath_adaptor_factory_impl>();
}

} // namespace fapi_adaptor
} // namespace srsran