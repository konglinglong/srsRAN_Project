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

#include "srsran/adt/tensor.h"
#include "srsran/phy/constants.h"
#include "srsran/phy/upper/sequence_generators/low_papr_sequence_collection.h"
#include "srsran/phy/upper/sequence_generators/low_papr_sequence_generator.h"
#include "srsran/support/math/math_utils.h"
#ifdef SRSRAN_USE_ZIG_PHY
#include "srsran/zig/phy.h"
#endif

namespace srsran {

/// Pre-generates and collects low PAPR sequences.
class low_papr_sequence_collection_impl : public low_papr_sequence_collection
{
public:
  /// \brief Constructor: Initializes the sequence generator with the given list of \f$\alpha\f$ indices and the proper
  /// length.
  ///
  /// This method generates a collection of low PAPR sequences \f$r^{(\alpha, \delta)}_{u,v}\f$ as per TS38.211
  /// Section 5.2.2 that can be later accessed by the method get(). The sequence length is
  /// \f$M_{ZC}=m \cdot N^{RB}_{sc}/2^\delta\f$.
  ///
  /// \param[in] generator Low PAPR sequence generator.
  /// \param[in] m         Parameter \f$m\f$.
  /// \param[in] delta     Parameter \f$\delta\f$.
  /// \param[in] alphas    List with the possible \f$\alpha\f$.
  low_papr_sequence_collection_impl(low_papr_sequence_generator& generator,
                                    unsigned                     m,
                                    unsigned                     delta,
                                    span<const float>            alphas)
  {
    unsigned M_zc       = (NRE * m) / pow2(delta);
    unsigned nof_bases  = MAX_NOF_BASES;
#ifdef SRSRAN_USE_ZIG_PHY
    if (srsran_phy_zig_p4_bool_identity(static_cast<double>(((NRE / 2) <= M_zc && M_zc <= (5 * NRE)) ? 1 : 0)) != 0) {
#else
    if ((NRE / 2) <= M_zc && M_zc <= (5 * NRE)) {
#endif
      nof_bases = 1;
    }
    unsigned nof_alphas = alphas.size();
    pregen_signals.reserve({M_zc, NOF_GROUPS, nof_bases, nof_alphas});
    for (unsigned u = 0; u != NOF_GROUPS; ++u) {
      for (unsigned v = 0; v != nof_bases; ++v) {
        for (unsigned alpha_idx = 0; alpha_idx != nof_alphas; ++alpha_idx) {
          generator.generate(pregen_signals.get_view<1>({u, v, alpha_idx}), u, v, alpha_idx, nof_alphas);
        }
      }
    }
  }

  // See interface for documentation.
  span<const cf_t> get(unsigned u, unsigned v, unsigned alpha_idx) const override
  {
    std::array<unsigned, 4> dimensions = pregen_signals.get_dimensions_size();
    std::array<unsigned, 3> indexes    = {u, v, alpha_idx};
    srsran_assert(u < dimensions[1] && v < dimensions[2] && alpha_idx < dimensions[3],
                  "The sequence collection was initialized with dimension sizes {} and it is trying to access {}",
                  span<const unsigned>(dimensions),
                  span<const unsigned>(indexes));
    return pregen_signals.get_view<1>({u, v, alpha_idx});
  }

private:
  /// Stores generated signals indexed by sample, group \f$u\f$, base sequence \f$v\f$ and parameter \f$\alpha\f$
  /// indexes.
  dynamic_tensor<4, cf_t> pregen_signals;
};

} // namespace srsran
