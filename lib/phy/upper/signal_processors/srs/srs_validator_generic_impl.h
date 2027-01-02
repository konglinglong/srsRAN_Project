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

#include "srsran/phy/upper/signal_processors/srs/srs_estimator_configuration_validator.h"
#include "srsran/phy/upper/signal_processors/srs/srs_estimator_configuration.h"
#include "srsran/ran/resource_block.h"
#include "srsran/ran/srs/srs_information.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

/// \brief Implements a Sounding Reference Signal channel estimator configuration validator.
///
/// The validator is aligned with \ref srs_estimator_generic_impl implementation of \ref srs_estimator.
class srs_validator_generic_impl : public srs_estimator_configuration_validator
{
public:
  /// Constructs an SRS estimator configuration validator with the maximum number of PRB.
  srs_validator_generic_impl(unsigned max_nof_prb_) : max_nof_prb(max_nof_prb_) {}

  // See interface for documentation.
  error_type<std::string> is_valid(const srs_estimator_configuration& config) const override
  {
#ifdef SRSRAN_USE_ZIG_PHY
    if (srsran_phy_zig_p4_bool_identity(static_cast<double>((!config.resource.is_valid()) ? 1 : 0)) != 0) {
#else
    if (!config.resource.is_valid()) {
#endif
      return make_unexpected("Invalid SRS resource configuration.");
    }
    if (config.resource.has_frequency_hopping()) {
      return make_unexpected("The SRS estimator does not support frequency hopping.");
    }
    if (config.resource.hopping != srs_resource_configuration::group_or_sequence_hopping_enum::neither) {
      return make_unexpected("The SRS estimator does not support group or sequence hopping.");
    }
    if (config.ports.empty()) {
      return make_unexpected("Empty list of Rx ports for the SRS estimator.");
    }
    for (unsigned i_port = 0, i_port_end = config.ports.size(); i_port != i_port_end; ++i_port) {
      srs_information info = get_srs_information(config.resource, i_port);
      if (info.mapping_initial_subcarrier + (info.sequence_length - 1) * info.comb_size >=
          max_nof_prb * NOF_SUBCARRIERS_PER_RB) {
        return make_unexpected("SRS resource exceeds maximum bandwidth.");
      }
    }
    return default_success_t();
  }

private:
  unsigned max_nof_prb;
};

} // namespace srsran
