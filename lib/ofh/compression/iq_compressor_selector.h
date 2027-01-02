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

#include "srsran/ofh/compression/iq_compressor.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif

namespace srsran {
namespace ofh {

/// \brief IQ compressor selector implementation.
///
/// The selector will select the IQ compressor between the registered ones to compress IQ samples, based on the
/// given compression parameters.
class iq_compressor_selector : public iq_compressor
{
public:
  explicit iq_compressor_selector(
      std::array<std::unique_ptr<iq_compressor>, NOF_COMPRESSION_TYPES_SUPPORTED> compressors_) :
    compressors(std::move(compressors_))
  {
    for (unsigned i = 0, e = compressors.size(); i != e; ++i) {
      report_fatal_error_if_not(compressors[i],
                                "Null compressor detected for compression type '{}'",
                                to_string(static_cast<compression_type>(i)));
    }
  }

  // See interface for documentation.
  void compress(span<uint8_t> buffer, span<const cbf16_t> iq_data, const ru_compression_params& params) override
  {
#ifdef SRSRAN_USE_ZIG_OFH
    srsran_assert(srsran_ofh_zig_type_index_valid(static_cast<uint32_t>(params.type), static_cast<uint32_t>(compressors.size())) != 0,
                  "Compression type '{}' is out of range",
                  to_string(params.type));
#endif
    auto& compressor = compressors[static_cast<unsigned>(params.type)];
    compressor->compress(buffer, iq_data, params);
  }

private:
  std::array<std::unique_ptr<iq_compressor>, NOF_COMPRESSION_TYPES_SUPPORTED> compressors;
};

} // namespace ofh
} // namespace srsran
