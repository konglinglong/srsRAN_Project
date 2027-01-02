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

#include "du_ue_resource_config.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif
#include <algorithm>
#include <vector>

namespace srsran::srs_du {

/// Contains the parameters for the SRS resources of a cell.
struct du_srs_resource {
  /// Id of the cell SRS resource.
  unsigned cell_res_id;
  /// Comb offset, as per \c transmissionComb, \c SRS-Resource, \c SRS-Config, TS 38.331.
  bounded_integer<uint8_t, 0, 4> tx_comb_offset;
  /// OFDM symbol range where the SRS resource is placed.
  ofdm_symbol_range symbols;
  /// \c freqDomainPosition, as per \c SRS-Resource, \c SRS-Config, TS 38.331.
  unsigned freq_dom_position = 0;
  /// \c sequenceId, as per \c SRS-Resource, \c SRS-Config, TS 38.331.
  unsigned sequence_id = 0;
  /// Cyclic shift, as per \c transmissionComb, \c SRS-Resource, \c SRS-Config, TS 38.331.
  unsigned cs = 0;
};

/// \brief Generates the list of orthogonal SRS resources available in a cell.
/// The resources of this cells are meant to be used by the UEs; the same resources can be reused by different UEs over
/// different slots. Note that this function does not allocate the resources to the UEs, it only creates the cell
/// resource list.
/// \param[in] du_cell_cfg Cell configuration parameters.
/// \return List of orthogonal SRS resources.
inline std::vector<du_srs_resource> generate_cell_srs_list(const du_cell_config& du_cell_cfg)
{
  std::vector<du_srs_resource> srs_res_list;
  std::vector<unsigned>        tx_comb_offsets = du_cell_cfg.srs_cfg.tx_comb == srsran::tx_comb_size::n2
                                                     ? std::vector<unsigned>{0U, 1U}
                                                     : std::vector<unsigned>{0U, 1U, 2U, 3U};

  const unsigned        max_cs  = du_cell_cfg.srs_cfg.tx_comb == srsran::tx_comb_size::n2 ? 8U : 12U;
  const unsigned        cs_step = max_cs / static_cast<unsigned>(du_cell_cfg.srs_cfg.cyclic_shift_reuse_factor);
  std::vector<unsigned> cs_values;
  for (unsigned cs = 0; cs < max_cs; cs += cs_step) {
    cs_values.push_back(cs);
  }

  constexpr unsigned max_seq_id_values = 30U;
  constexpr unsigned nof_sequence_ids  = 1024;
  const unsigned     seq_id_step = max_seq_id_values / static_cast<unsigned>(du_cell_cfg.srs_cfg.sequence_id_reuse_factor);
  std::vector<unsigned> seq_id_values;
  for (unsigned seq_id = 0; seq_id < max_seq_id_values; seq_id += seq_id_step) {
    seq_id_values.push_back((static_cast<unsigned>(du_cell_cfg.pci) + seq_id) % nof_sequence_ids);
  }

#ifdef SRSRAN_USE_ZIG_MAC
  unsigned starting_sym = 0;
  if (du_cell_cfg.tdd_ul_dl_cfg_common.has_value()) {
    const auto& tdd_cfg = du_cell_cfg.tdd_ul_dl_cfg_common.value();
    starting_sym        = srsran_mac_zig_srs_start_symbol(du_cell_cfg.srs_cfg.max_nof_symbols.to_uint(),
                                                 1,
                                                 tdd_cfg.pattern1.nof_ul_symbols,
                                                 tdd_cfg.pattern2.has_value() ? 1 : 0,
                                                 tdd_cfg.pattern2.has_value() ? tdd_cfg.pattern2.value().nof_ul_symbols
                                                                              : 0);
  } else {
    starting_sym = srsran_mac_zig_srs_start_symbol(
        du_cell_cfg.srs_cfg.max_nof_symbols.to_uint(), 0, 0, 0, 0);
  }
#else
  unsigned starting_sym = NOF_OFDM_SYM_PER_SLOT_NORMAL_CP - du_cell_cfg.srs_cfg.max_nof_symbols.to_uint();
  if (du_cell_cfg.tdd_ul_dl_cfg_common.has_value()) {
    const auto& tdd_cfg = du_cell_cfg.tdd_ul_dl_cfg_common.value();
    starting_sym        = std::min(starting_sym, NOF_OFDM_SYM_PER_SLOT_NORMAL_CP - tdd_cfg.pattern1.nof_ul_symbols);
    if (tdd_cfg.pattern2.has_value()) {
      starting_sym = std::min(starting_sym, NOF_OFDM_SYM_PER_SLOT_NORMAL_CP - tdd_cfg.pattern2.value().nof_ul_symbols);
    }
  }
  starting_sym = std::max(starting_sym, NOF_OFDM_SYM_PER_SLOT_NORMAL_CP - du_cell_cfg.srs_cfg.max_nof_symbols.max());
#endif

  unsigned srs_res_cnt = 0;
  for (unsigned sym_start = NOF_OFDM_SYM_PER_SLOT_NORMAL_CP - static_cast<unsigned>(du_cell_cfg.srs_cfg.nof_symbols);
       sym_start >= starting_sym;
       sym_start -= static_cast<unsigned>(du_cell_cfg.srs_cfg.nof_symbols)) {
    const ofdm_symbol_range srs_res_symbols{sym_start,
                                            sym_start + static_cast<unsigned>(du_cell_cfg.srs_cfg.nof_symbols)};
    for (auto tx_comb_offset : tx_comb_offsets) {
      for (auto cs : cs_values) {
        for (auto seq_id : seq_id_values) {
          du_srs_resource srs_res;
          srs_res.cell_res_id    = srs_res_cnt;
          srs_res.tx_comb_offset = tx_comb_offset;
          srs_res.symbols        = srs_res_symbols;
          srs_res.sequence_id    = seq_id;
          srs_res.cs             = cs;
          srs_res_list.push_back(srs_res);
          ++srs_res_cnt;
        }
      }
    }
  }
  return srs_res_list;
}

} // namespace srsran::srs_du
