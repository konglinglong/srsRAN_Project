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

#include "srsran/adt/static_vector.h"
#include "srsran/ran/pdcch/aggregation_level.h"
#include "srsran/ran/pdcch/coreset.h"
#include "srsran/ran/rnti.h"
#include "srsran/ran/subcarrier_spacing.h"
#include "srsran/support/srsran_assert.h"
#include <array>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

/// Maximum number of candidates per aggregation level in a SS as per TS38.331 SearchSpace.
constexpr unsigned PDCCH_MAX_NOF_CANDIDATES_SS = 8;

/// PDCCH candidate and PDCCH candidate list data types.
using pdcch_candidate_type = uint8_t;
using pdcch_candidate_list = static_vector<pdcch_candidate_type, PDCCH_MAX_NOF_CANDIDATES_SS>;

/// \brief Gets the maximum number of monitored PDCCH candidates per slot for a given subcarrier spacing, for a single
/// serving cell, as per TS 38.213, Table 10.1-2.
inline unsigned max_nof_monitored_pdcch_candidates(subcarrier_spacing scs)
{
  static constexpr std::array<uint8_t, 4> max_monitored_pdcch_candidates_per_slot = {44, 36, 22, 20};
  return max_monitored_pdcch_candidates_per_slot[to_numerology_value(scs)];
}

/// \brief Parameters for calculating the PDCCH lowest Control Channel Element (CCE).
///
/// The parameters in this struct allow computing the PDCCH lowest CCE, for all candidates and for a Common SS,
/// following the specifics in TS38.213 Section 10.1.
///
/// Consider an active DL BWP of a serving cell with carrier indicator field \f$n_{CI}\f$. In the search space set
/// \f$s\f$, associated with CORESET \f$p\f$ in slot \f$n_{s,f}^\mu\f$, the lowest CCE index \f$n_{CCE}\f$ corresponding
/// to the PDCCH candidate \f$m_{s,n_{CI}}\f$ is given by
/// \[
/// n_{CCE} = L\cdot \left \{ \left ( Y_{p,n_{s,f}^\mu} + \left \lfloor \frac{m_{s,n_{CI}}\cdot N_{CCE,p}}{L\cdot
/// M_{s,max}} \right \rfloor +n_{CI} \right ) mod \left \lfloor N_{CCE,p}/L \right \rfloor \right \}
/// \]
/// where:
/// - \f$Y_{p,n_{s,f}^\mu}=0\f$,
/// - \f$n_{CI}=0\f$,
/// - \f$m_{s,n_{CI}}\in \{0,...,M_{s,n_{CI}}^{(L)}\}\f$,
struct pdcch_candidates_common_ss_configuration {
  /// Aggregation level \f$L\epsilon\{1,2,4,8,16\}\f$.
  aggregation_level al;
  /// \brief Number of PDCCH candidates \f$M_{s,max}^{(L)}\f$ the UE is configured to monitor for aggregation level
  /// \f$L\f$ of a search space set \f$s\f$ for a serving cell corresponding to \f$n_{CI}\f$.
  unsigned nof_candidates;
  /// Number of CCEs contained in CORESET \f$p\f$, \f$N_{CCE,p}\f$.
  unsigned nof_cce_coreset;
};

/// \brief Parameters for calculating the PDCCH lowest Control Channel Element (CCE).
///
/// The parameters in this struct allow computing the PDCCH lowest CCE, for all candidates and for a UE-Specific SS,
/// following the specifics in TS38.213 Section 10.1.
///
/// Consider an active DL BWP of a serving cell with carrier indicator field \f$n_{CI}\f$. In the search space set
/// \f$s\f$, associated with CORESET \f$p\f$ in slot \f$n_{s,f}^\mu\f$, the lowest CCE index \f$n_{CCE}\f$ corresponding
/// to the PDCCH candidate \f$m_{s,n_{CI}}\f$ is given by
/// \[
/// n_{CCE} = L\cdot \left \{ \left ( Y_{p,n_{s,f}^\mu} + \left \lfloor \frac{m_{s,n_{CI}}\cdot N_{CCE,p}}{L\cdot
/// M_{s,max}} \right \rfloor +n_{CI} \right ) mod \left \lfloor N_{CCE,p}/L \right \rfloor \right \}
/// \]
/// where:
/// - \f$Y_{p,n_{s,f}^\mu}\f$ is calculated as a function of parameters \f$p\f$, \f$n_\textup{RNTI}\f$ and
///   \f$n_{s,f}^\mu\f$;
/// - \f$n_{CI}=0\f$,
/// - \f$m_{s,n_{CI}}\in \{0,...,M_{s,n_{CI}}^{(L)}\}\f$.
struct pdcch_candidates_ue_ss_configuration {
  /// Aggregation level \f$L\epsilon\{1,2,4,8,16\}\f$.
  aggregation_level al;
  /// \brief Number of PDCCH candidates \f$M_{s,max}^{(L)}\f$ the UE is configured to monitor for aggregation level
  /// \f$L\f$ of a search space set \f$s\f$ for a serving cell corresponding to \f$n_{CI}\f$.
  unsigned nof_candidates;
  /// Number of CCEs contained in CORESET \f$p\f$, \f$N_{CCE,p}\f$.
  unsigned nof_cce_coreset;
  /// CORESET identifier. Parameter \f$p\f$.
  coreset_id cs_id;
  /// Parameter \f$n_\textup{RNTI}\f$.
  rnti_t rnti;
  /// Slot index within the radio frame. Parameter \f$n_{s,f}^\mu\f$.
  unsigned slot_index;
};

/// \brief Generates a PDCCH candidate list for Common SS as per TS38.213 Section 10.1.
///
/// An assertion is triggered if the number of CCEs for the aggregation level exceeds the number of CCE in the CORESET.
///
/// The resultant list contains the lowest CCE index of the \c config.nof_candidates.


/// \brief Generates a PDCCH candidate list for UE-Specific SS as per TS38.213 Section 10.1.
///
/// An assertion is triggered if the number of candidates times the aggregation level exceeds the number of CCE in the
/// CORESET.
///
/// The resultant list contains the lowest CCE index of the \c config.nof_candidates.


#ifndef SRSRAN_USE_ZIG_RAN
static pdcch_candidate_list pdcch_candidates_get_lowest_cce(unsigned Y_p,
                                                            unsigned n_ci,
                                                            unsigned L,
                                                            unsigned nof_candidates,
                                                            unsigned nof_cce_coreset)
{
  // Assertions avoid zero division.
  srsran_assert(nof_cce_coreset > 0, "Number of CORESET CCEs must be greater than zero.");
  srsran_assert(L > 0, "The aggregation level must be greater than zero.");
  srsran_assert(L <= nof_cce_coreset or nof_candidates == 0,
                "The aggregation level must be less than or equal to the number of CORESET CCEs.");

  pdcch_candidate_list candidates;

  for (unsigned candidate = 0; candidate != nof_candidates; ++candidate) {
    unsigned n_cce = L * ((Y_p + (candidate * nof_cce_coreset) / (L * nof_candidates) + n_ci) % (nof_cce_coreset / L));
    candidates.push_back(n_cce);
  }

  return candidates;
}

static unsigned pdcch_candidates_ue_ss_get_Y_p(unsigned A_p, unsigned D, unsigned rnti, unsigned n)
{
  if (n == 0) {
    return (A_p * rnti) % D;
  }

  return (A_p * pdcch_candidates_ue_ss_get_Y_p(A_p, D, rnti, n - 1)) % D;
}

#endif

inline pdcch_candidate_list
pdcch_candidates_common_ss_get_lowest_cce(const pdcch_candidates_common_ss_configuration& config)
{
#ifdef SRSRAN_USE_ZIG_RAN
  unsigned L = to_nof_cces(config.al);
  srsran_assert(config.nof_cce_coreset > 0, "Number of CORESET CCEs must be greater than zero.");
  srsran_assert(L > 0, "The aggregation level must be greater than zero.");
  srsran_assert(L <= config.nof_cce_coreset or config.nof_candidates == 0,
                "The aggregation level must be less than or equal to the number of CORESET CCEs.");
  pdcch_candidate_list candidates;
  uint8_t              storage[PDCCH_MAX_NOF_CANDIDATES_SS];
  size_t               count = srsran_ran_zig_pdcch_candidates_common_ss(
      storage, sizeof(storage), L, config.nof_candidates, config.nof_cce_coreset);
  for (size_t i = 0; i != count; ++i) {
    candidates.push_back(storage[i]);
  }
  return candidates;
#else
  unsigned Y_p  = 0;
  unsigned n_ci = 0;

  return pdcch_candidates_get_lowest_cce(
      Y_p, n_ci, to_nof_cces(config.al), config.nof_candidates, config.nof_cce_coreset);
#endif
}

inline pdcch_candidate_list pdcch_candidates_ue_ss_get_lowest_cce(const pdcch_candidates_ue_ss_configuration& config)
{
#ifdef SRSRAN_USE_ZIG_RAN
  unsigned L = to_nof_cces(config.al);
  srsran_assert(config.nof_cce_coreset > 0, "Number of CORESET CCEs must be greater than zero.");
  srsran_assert(L > 0, "The aggregation level must be greater than zero.");
  srsran_assert(L <= config.nof_cce_coreset or config.nof_candidates == 0,
                "The aggregation level must be less than or equal to the number of CORESET CCEs.");
  pdcch_candidate_list candidates;
  uint8_t              storage[PDCCH_MAX_NOF_CANDIDATES_SS];
  size_t               count = srsran_ran_zig_pdcch_candidates_ue_ss(storage,
                                                       sizeof(storage),
                                                       L,
                                                       config.nof_candidates,
                                                       config.nof_cce_coreset,
                                                       static_cast<unsigned>(config.cs_id),
                                                       to_value(config.rnti),
                                                       config.slot_index);
  for (size_t i = 0; i != count; ++i) {
    candidates.push_back(storage[i]);
  }
  return candidates;
#else
  static const std::array<unsigned, 3> A_p_values = {39827, 39829, 39839};
  const unsigned                       n_ci       = 0;

  const unsigned A_p = A_p_values[static_cast<size_t>(config.cs_id) % A_p_values.size()];
  const unsigned D   = 65537;
  const unsigned Y_p = pdcch_candidates_ue_ss_get_Y_p(A_p, D, to_value(config.rnti), config.slot_index);

  return pdcch_candidates_get_lowest_cce(
      Y_p, n_ci, to_nof_cces(config.al), config.nof_candidates, config.nof_cce_coreset);

#endif
}

} // namespace srsran
