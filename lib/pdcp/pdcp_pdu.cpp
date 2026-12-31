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

#include "pdcp_pdu.h"
#ifdef SRSRAN_USE_ZIG_UP
#include "srsran/zig/up.h"
#endif

using namespace srsran;

namespace {
#ifdef SRSRAN_USE_ZIG_UP
[[maybe_unused]] const uint32_t pdcp_pdu_zig_dc_mask = srsran_up_zig_pdcp_pdu_dc_mask();
#endif
} // namespace
