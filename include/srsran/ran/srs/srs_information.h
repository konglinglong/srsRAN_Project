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

#include "srsran/ran/srs/srs_bandwidth_configuration.h"
#include "srsran/ran/srs/srs_resource_configuration.h"
#include "srsran/support/srsran_assert.h"
#include <cmath>
#include <optional>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

/// \brief Collects Sounding Reference Signal information.
///
/// Contains the derived parameters that are used for the SRS sequence generation and mapping, as per TS38.211 Sections
/// 6.4.1.4.2 and 6.4.1.4.3.
///
/// The parameters describe the sequence and its allocation for a certain transmission port and OFDM symbol.
struct srs_information {
  /// Sequence length, parameter \f$M_{sc,b}^{SRS}\f$.
  unsigned sequence_length;
  /// Sequence group, parameter \f$u\f$.
  unsigned sequence_group;
  /// Sequence number, parameter \f$v\f$.
  unsigned sequence_number;
  /// Sequence cyclic shift, parameter \f$n_{SRS}^{cs,i}\f$.
  unsigned n_cs;
  /// Sequence maximum cyclic shift, parameter \f$n_{SRS}^{cs,max}\f$.
  unsigned n_cs_max;
  /// First subcarrier used for mapping the sequence within the BWP, parameter \f$k_{0}^{(p_i)}\f$.
  unsigned mapping_initial_subcarrier;
  /// Comb size, parameter \f$K_{TC}\f$.
  unsigned comb_size;

  /// Gets the sequence cyclic shift, parameter \f$\alpha\f$.
  float get_alpha() const { return static_cast<float>(2 * M_PI * n_cs) / static_cast<float>(n_cs_max); }
};

/// \brief Get Sounding Reference Signal information.
///
/// Simplified SRS information. It does not implement sequence, group or frequency hopping.
///
/// \param resource       SRS resource configuration.
/// \param i_antenna_port Transmit antenna 0-based port index.
/// \return The SRS information.
/// \remark An assertion is triggered if one or more resource parameters are invalid or not supported.


#ifndef SRSRAN_USE_ZIG_RAN
static constexpr unsigned N_RB_SC = 12;

static constexpr unsigned get_sequence_length(unsigned m_srs_b, srs_resource_configuration::comb_size_enum comb_size)
{
  return (m_srs_b * N_RB_SC) / static_cast<unsigned>(comb_size);
}
#endif

inline srs_information get_srs_information(const srs_resource_configuration& resource, unsigned i_antenna_port)
{
#ifdef SRSRAN_USE_ZIG_RAN
  // Select BW configuration.
  std::optional<srs_configuration> srs_bw_config =
      srs_configuration_get(resource.configuration_index.value(), resource.bandwidth_index.value());
  srsran_assert(srs_bw_config.has_value(),
                "Invalid combination of c-SRS (i.e., {}) and b-SRS (i.e., {})",
                resource.configuration_index,
                resource.bandwidth_index);

  // Assert configuration parameters.
  srsran_assert(resource.hopping == srs_resource_configuration::group_or_sequence_hopping_enum::neither,
                "No sequence nor group hopping supported.");
  srsran_assert(!resource.has_frequency_hopping(), "Frequency hopping is not supported.");
  for (unsigned b = 0; b <= resource.bandwidth_index; ++b) {
    srsran_assert(srs_configuration_get(resource.configuration_index.value(), b),
                  "Invalid configuration.");
  }

  srsran_ran_zig_srs_information_params params{};
  params.configuration_index = resource.configuration_index.value();
  params.bandwidth_index     = resource.bandwidth_index.value();
  params.comb_size           = static_cast<uint8_t>(resource.comb_size);
  params.sequence_id         = resource.sequence_id.value();
  params.cyclic_shift        = resource.cyclic_shift.value();
  params.nof_antenna_ports   = static_cast<uint8_t>(resource.nof_antenna_ports);
  params.comb_offset         = resource.comb_offset.value();
  params.freq_shift          = resource.freq_shift.value();
  params.freq_position       = resource.freq_position.value();
  params.i_antenna_port      = i_antenna_port;

  srsran_ran_zig_srs_information_result result{};
  const int rc = srsran_ran_zig_get_srs_information(&params, &result);
  srsran_assert(rc != 0, "Invalid SRS resource configuration.");

  return srs_information{.sequence_length            = result.sequence_length,
                         .sequence_group             = result.sequence_group,
                         .sequence_number            = result.sequence_number,
                         .n_cs                       = result.n_cs,
                         .n_cs_max                   = result.n_cs_max,
                         .mapping_initial_subcarrier = result.mapping_initial_subcarrier,
                         .comb_size                  = result.comb_size};
#else

  // Select BW configuration.
  std::optional<srs_configuration> srs_bw_config =
      srs_configuration_get(resource.configuration_index.value(), resource.bandwidth_index.value());
  srsran_assert(srs_bw_config.has_value(),
                "Invalid combination of c-SRS (i.e., {}) and b-SRS (i.e., {})",
                resource.configuration_index,
                resource.bandwidth_index);

  // Assert configuration parameters.
  srsran_assert(resource.hopping == srs_resource_configuration::group_or_sequence_hopping_enum::neither,
                "No sequence nor group hopping supported.");
  srsran_assert(!resource.has_frequency_hopping(), "Frequency hopping is not supported.");

  // Calculate sequence length.
  unsigned sequence_length = get_sequence_length(srs_bw_config->m_srs, resource.comb_size);

  // Extract comb size.
  unsigned comb_size = static_cast<unsigned>(resource.comb_size);

  // Calculate sequence group.
  unsigned f_gh = 0;
  unsigned u    = (f_gh + resource.sequence_id.value()) % 30;

  // Calculate sequence number.
  unsigned v = 0;

  // Maximum number of cyclic shifts depending on the comb size.
  unsigned n_cs_max = (resource.comb_size == srs_resource_configuration::comb_size_enum::four) ? 12 : 8;

  // Calculate cyclic shift. Note that n_cs_max is always multiple of the number of antenna ports (one, two or four).
  unsigned cyclic_shift_port = (resource.cyclic_shift.value() +
                                (n_cs_max * i_antenna_port) / static_cast<unsigned>(resource.nof_antenna_ports)) %
                               n_cs_max;

  // Calculate initial subcarrier index.
  unsigned k_tc = resource.comb_offset.value();
  if ((resource.cyclic_shift >= n_cs_max / 2) && (resource.cyclic_shift < n_cs_max) &&
      (resource.nof_antenna_ports == srs_resource_configuration::one_two_four_enum::four) &&
      ((i_antenna_port == 1) || (i_antenna_port == 3))) {
    k_tc = (k_tc + comb_size / 2) % comb_size;
  }
  unsigned k0_bar = resource.freq_shift.value() * N_RB_SC + k_tc;
  unsigned sum    = 0;
  for (unsigned b = 0; b <= resource.bandwidth_index; ++b) {
    std::optional<srs_configuration> bw_config = srs_configuration_get(resource.configuration_index.value(), b);
    srsran_assert(bw_config, "Invalid configuration.");

    unsigned M_srs = get_sequence_length(bw_config->m_srs, resource.comb_size);
    unsigned n_b   = ((4 * resource.freq_position.value()) / bw_config->m_srs) % bw_config->N;
    sum += comb_size * M_srs * n_b;
  }
  unsigned initial_subcarrier = k0_bar + sum;

  // Fill derived parameters.
  srs_information info = {.sequence_length            = sequence_length,
                          .sequence_group             = u,
                          .sequence_number            = v,
                          .n_cs                       = cyclic_shift_port,
                          .n_cs_max                   = n_cs_max,
                          .mapping_initial_subcarrier = initial_subcarrier,
                          .comb_size                  = comb_size};

  return info;
#endif
}

} // namespace srsran
