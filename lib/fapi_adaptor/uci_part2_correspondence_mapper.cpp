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

#include "srsran/fapi_adaptor/uci_part2_correspondence_mapper.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif
#include "uci_part2_mapper_functions.h"
#include "srsran/ran/csi_report/csi_report_configuration.h"

using namespace srsran;
using namespace fapi_adaptor;

span<const uci_part2_correspondence_information>
uci_part2_correspondence_mapper::map(const csi_report_configuration& csi_report) const
{
  srsran_assert(csi_report.nof_csi_rs_resources && csi_report.nof_csi_rs_resources <= MAX_NUM_CSI_RESOURCES,
                "Unsupported number of CSI-RS resources");
  srsran_assert(!csi_report.ri_restriction.empty(), "Empty RI restriction field");
  srsran_assert(csi_report.ri_restriction.to_uint64() < MAX_NUM_RI_RESTRICTIONS, "Unsupported RI restriction value");

  unsigned index = get_uci_part2_correspondence_index(csi_report.nof_csi_rs_resources,
                                                      static_cast<unsigned>(csi_report.pmi_codebook),
                                                      static_cast<unsigned>(csi_report.ri_restriction.to_uint64()),
                                                      static_cast<unsigned>(csi_report.quantities));

  srsran_assert(
#ifdef SRSRAN_USE_ZIG_FAPI
      srsran_fapi_zig_p4_index_exceeds(index, static_cast<uint32_t>(correspondence_map.size())) == 0,
#else
      index < correspondence_map.size(),
#endif
      "Invalid UCI Part2 correspondence calculated index, index value is '{}' while map size has '{}' entries",
      index,
      correspondence_map.size());

  return correspondence_map[index];
}
