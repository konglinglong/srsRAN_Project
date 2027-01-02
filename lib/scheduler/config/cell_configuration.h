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

#include "srsran/adt/slotted_vector.h"
#include "srsran/scheduler/config/scheduler_expert_config.h"
#include "srsran/scheduler/scheduler_configurator.h"
#include "srsran/ran/band_helper.h"
#include "srsran/ran/resource_block.h"
#include "srsran/ran/ssb/ssb_mapping.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif

namespace srsran {

/// Holds the configuration of a cell.
/// Additionally, this class pre-caches the computation of some const values related to the cell configuration
/// and provide parameter getter helpers.
class cell_configuration
{
public:
  explicit cell_configuration(const scheduler_expert_config&                  expert_cfg_,
                              const sched_cell_configuration_request_message& msg) :
    expert_cfg(expert_cfg_),
    cell_index(msg.cell_index),
    cell_group_index(msg.cell_group_index),
    pci(msg.pci),
    scs_common(msg.scs_common),
    nof_dl_prbs(
        get_max_Nprb(msg.dl_carrier.carrier_bw_mhz, scs_common, band_helper::get_freq_range(msg.dl_carrier.band))),
    nof_ul_prbs(
        get_max_Nprb(msg.ul_carrier.carrier_bw_mhz, scs_common, band_helper::get_freq_range(msg.dl_carrier.band))),
#ifdef SRSRAN_USE_ZIG_MAC
    nof_slots_per_frame(
        srsran_mac_zig_nof_slots_per_frame(static_cast<uint32_t>(msg.dl_cfg_common.init_dl_bwp.generic_params.scs))),
#else
    nof_slots_per_frame(get_nof_slots_per_subframe(msg.dl_cfg_common.init_dl_bwp.generic_params.scs) *
                        NOF_SUBFRAMES_PER_FRAME),
#endif
    dl_cfg_common(msg.dl_cfg_common),
    ul_cfg_common(msg.ul_cfg_common),
    tdd_cfg_common(msg.tdd_ul_dl_cfg_common),
    dl_carrier(msg.dl_carrier),
    ssb_cfg(msg.ssb_config),
    dmrs_typeA_pos(msg.dmrs_typeA_pos),
    ul_carrier(msg.ul_carrier),
    coreset0(msg.coreset0),
    searchspace0(msg.searchspace0),
    ded_pucch_resources(msg.ded_pucch_resources),
    zp_csi_rs_list(msg.zp_csi_rs_list),
    nzp_csi_rs_list(msg.nzp_csi_rs_res_list),
    dl_data_to_ul_ack(msg.dl_data_to_ul_ack),
    rrm_policy_members(msg.rrm_policy_members),
    cfra_enabled(msg.cfra_enabled),
    // SSB derived params.
    ssb_case(band_helper::get_ssb_pattern(msg.dl_carrier.band, msg.ssb_config.scs)),
    paired_spectrum(band_helper::is_paired_spectrum(msg.dl_carrier.band)),
    band(msg.dl_carrier.band),
    L_max(ssb_get_L_max(msg.ssb_config.scs, msg.dl_carrier.arfcn_f_ref, msg.dl_carrier.band)),
    ntn_cs_koffset(msg.ntn_cs_koffset),
    dl_harq_mode_b(msg.dl_harq_mode_b),
    ul_harq_mode_b(msg.ul_harq_mode_b)
  {
    if (tdd_cfg_common.has_value()) {
      // Cache list of DL and UL slots in case of TDD
      const unsigned tdd_period_slots = nof_slots_per_tdd_period(*msg.tdd_ul_dl_cfg_common);
      dl_symbols_per_slot_lst.resize(tdd_period_slots);
      ul_symbols_per_slot_lst.resize(tdd_period_slots);
      for (unsigned slot_period_idx = 0; slot_period_idx < dl_symbols_per_slot_lst.size(); ++slot_period_idx) {
        dl_symbols_per_slot_lst[slot_period_idx] = get_active_tdd_dl_symbols(*msg.tdd_ul_dl_cfg_common,
                                                                             slot_period_idx,
                                                                             dl_cfg_common.init_dl_bwp.generic_params.cp)
                                                       .length();
        ul_symbols_per_slot_lst[slot_period_idx] = get_active_tdd_ul_symbols(*msg.tdd_ul_dl_cfg_common,
                                                                             slot_period_idx,
                                                                             ul_cfg_common.init_ul_bwp.generic_params.cp)
                                                       .length();
      }
    }
  }
  cell_configuration(const cell_configuration&) = delete;
  cell_configuration(cell_configuration&&)      = delete;

  const scheduler_expert_config& expert_cfg;

  const du_cell_index_t                        cell_index;
  const du_cell_group_index_t                  cell_group_index;
  const pci_t                                  pci;
  const subcarrier_spacing                     scs_common;
  const unsigned                               nof_dl_prbs;
  const unsigned                               nof_ul_prbs;
  const unsigned                               nof_slots_per_frame;
  const dl_config_common                       dl_cfg_common;
  const ul_config_common                       ul_cfg_common;
  const std::optional<tdd_ul_dl_config_common> tdd_cfg_common;

  /// Imported from mac_cell_configuration.
  carrier_configuration   dl_carrier;
  const ssb_configuration ssb_cfg;
  dmrs_typeA_position     dmrs_typeA_pos;
  carrier_configuration   ul_carrier;
  const uint8_t           coreset0;
  const uint8_t           searchspace0;

  /// List of dedicated PUCCH resources.
  std::vector<pucch_resource> ded_pucch_resources;

  /// List of zp-CSI-RS resources.
  std::vector<zp_csi_rs_resource> zp_csi_rs_list;

  /// List of nzp-CSI-RS resources.
  std::vector<nzp_csi_rs_resource> nzp_csi_rs_list;

  /// List of dl-DataToUL-ACK values sent to UE in its dedicated configuration.
  static_vector<uint8_t, 8> dl_data_to_ul_ack;

  /// List of RRM Policy members configured for this cell.
  std::vector<slice_rrm_policy_config> rrm_policy_members;

  const bool cfra_enabled;

  // Derived Parameters.
  ssb_pattern_case ssb_case;
  bool             paired_spectrum;
  const nr_band    band;
  uint8_t          L_max;

  /// NTN parameters.
  /// Cell-Specific K-offset.
  unsigned ntn_cs_koffset;
  /// DL HARQ Mode B.
  bool dl_harq_mode_b;
  /// UL HARQ Mode B.
  bool ul_harq_mode_b;

  /// Checks if the cell is configured in TDD mode.
  bool is_tdd() const { return tdd_cfg_common.has_value(); }

  /// Checks if DL is active for all symbols in the given slot.
  bool is_fully_dl_enabled(slot_point sl) const
  {
    if (dl_symbols_per_slot_lst.empty()) {
      // Note: dl_enabled_slot_lst is empty in the FDD case.
      return true;
    }
    if (sl.numerology() != to_numerology_value(tdd_cfg_common->ref_scs)) {
      // Convert slot into equivalent reference SCS.
      sl = set_slot_numerology(sl, to_numerology_value(tdd_cfg_common->ref_scs));
    }
    return dl_symbols_per_slot_lst[sl.to_uint() % dl_symbols_per_slot_lst.size()] ==
           get_nsymb_per_slot(dl_cfg_common.init_dl_bwp.generic_params.cp);
  }

  /// Checks if UL is active for all symbols in the given slot.
  bool is_fully_ul_enabled(slot_point sl) const
  {
    if (ul_symbols_per_slot_lst.empty()) {
      // Note: ul_enabled_slot_lst is empty in the FDD case.
      return true;
    }
    if (sl.numerology() != to_numerology_value(tdd_cfg_common->ref_scs)) {
      // Convert slot into equivalent reference SCS.
      sl = set_slot_numerology(sl, to_numerology_value(tdd_cfg_common->ref_scs));
    }
    return ul_symbols_per_slot_lst[sl.to_uint() % ul_symbols_per_slot_lst.size()] ==
           get_nsymb_per_slot(ul_cfg_common.init_ul_bwp.generic_params.cp);
  }

  /// Checks if DL is active for at least one symbol in the given slot.
  bool is_dl_enabled(slot_point sl) const
  {
    if (dl_symbols_per_slot_lst.empty()) {
      // Note: dl_enabled_slot_lst is empty in the FDD case.
      return true;
    }
    if (sl.numerology() != to_numerology_value(tdd_cfg_common->ref_scs)) {
      // Convert slot into equivalent reference SCS.
      sl = set_slot_numerology(sl, to_numerology_value(tdd_cfg_common->ref_scs));
    }
    return dl_symbols_per_slot_lst[sl.to_uint() % dl_symbols_per_slot_lst.size()] > 0;
  }

  /// Checks if UL is active for at least one symbol in the given slot.
  bool is_ul_enabled(slot_point sl) const
  {
    if (ul_symbols_per_slot_lst.empty()) {
      // Note: ul_enabled_slot_lst is empty in the FDD case.
      return true;
    }
    if (sl.numerology() != to_numerology_value(tdd_cfg_common->ref_scs)) {
      // Convert slot into equivalent reference SCS.
      sl = set_slot_numerology(sl, to_numerology_value(tdd_cfg_common->ref_scs));
    }
    return ul_symbols_per_slot_lst[sl.to_uint() % ul_symbols_per_slot_lst.size()] > 0;
  }

  /// Returns the number of active DL symbols in the given slot.
  unsigned get_nof_dl_symbol_per_slot(slot_point sl) const
  {
    if (dl_symbols_per_slot_lst.empty()) {
      // Note: dl_enabled_slot_lst is empty in the FDD case.
      return get_nsymb_per_slot(dl_cfg_common.init_dl_bwp.generic_params.cp);
    }
    if (sl.numerology() != to_numerology_value(tdd_cfg_common->ref_scs)) {
      // Convert slot into equivalent reference SCS.
      sl = set_slot_numerology(sl, to_numerology_value(tdd_cfg_common->ref_scs));
    }
    return dl_symbols_per_slot_lst[sl.to_uint() % dl_symbols_per_slot_lst.size()];
  }

  /// Returns the number of active UL symbols in the given slot.
  unsigned get_nof_ul_symbol_per_slot(slot_point sl) const
  {
    if (ul_symbols_per_slot_lst.empty()) {
      // Note: ul_enabled_slot_lst is empty in the FDD case.
      return get_nsymb_per_slot(ul_cfg_common.init_ul_bwp.generic_params.cp);
    }
    if (sl.numerology() != to_numerology_value(tdd_cfg_common->ref_scs)) {
      // Convert slot into equivalent reference SCS.
      sl = set_slot_numerology(sl, to_numerology_value(tdd_cfg_common->ref_scs));
    }
    return ul_symbols_per_slot_lst[sl.to_uint() % ul_symbols_per_slot_lst.size()];
  }

  /// Returns the coreset configuration for the given coreset ID.
  const coreset_configuration& get_common_coreset(coreset_id cs_id) const
  {
    // The existence of the Coreset (either CommonCoreset or Coreset0) has been verified by the validator.
    return dl_cfg_common.init_dl_bwp.pdcch_common.common_coreset.has_value() and
                   dl_cfg_common.init_dl_bwp.pdcch_common.common_coreset.value().id == cs_id
               ? dl_cfg_common.init_dl_bwp.pdcch_common.common_coreset.value()
               : dl_cfg_common.init_dl_bwp.pdcch_common.coreset0.value();
  }

  /// Checks if the cell is configured with PUCCH Format 0 and Format 2 resources.
  bool is_pucch_f0_and_f2() const
  {
    // [Implementation-defined] Format 0/1 resources are at the beginning of the list, while Format 2/3/4 are at the
    // end.
    return not ded_pucch_resources.empty() and ded_pucch_resources.front().format == pucch_format::FORMAT_0 and
           ded_pucch_resources.back().format == pucch_format::FORMAT_2;
  }

  /// \brief Determines the use of transform precoding according to the parameter \e msg3-transformPrecoder.
  ///
  /// The UE determines the use of the transform precoder in TS 38.214 Section 6.1.3. It uses this parameter when a
  /// PUSCH is scheduled by:
  /// - a RAR UL grant;
  /// - DCI Format 0_0; or
  /// - DCI Format 0_1 and the parameter \e transformPrecoder in \e pusch-Config is not present.
  bool use_msg3_transform_precoder() const
  {
    if (!ul_cfg_common.init_ul_bwp.rach_cfg_common) {
      return false;
    }
    return ul_cfg_common.init_ul_bwp.rach_cfg_common->msg3_transform_precoder;
  }

private:
  /// Vector circularly indexed by slot with the list of nof active DL/UL symbols per slot.
  std::vector<unsigned> dl_symbols_per_slot_lst;
  std::vector<unsigned> ul_symbols_per_slot_lst;
};

/// \brief List of common configurations for the cells currently added in the scheduler.
///
/// Note: Pointers to cell configurations should remain valid on cell removal/addition.
using cell_common_configuration_list = slotted_id_vector<du_cell_index_t, std::unique_ptr<cell_configuration>>;

} // namespace srsran
