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

#include "srsran/fapi_adaptor/precoding_matrix_repository.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

using namespace srsran;
using namespace fapi_adaptor;

const precoding_weight_matrix& precoding_matrix_repository::get_precoding_matrix(unsigned index) const
{
#ifdef SRSRAN_USE_ZIG_FAPI
  srsran_assert(srsran_fapi_zig_p4_index_exceeds(index, static_cast<uint32_t>(repo.size())) == 0,
                "Invalid precoding matrix index={}, repository size={}",
                index,
                repo.size());
#else
  srsran_assert(index < repo.size(), "Invalid precoding matrix index={}, repository size={}", index, repo.size());
#endif
  srsran_assert(repo[index].get_nof_layers() != 0, "Invalid precoding matrix index={}", index);

  return repo[index];
}
