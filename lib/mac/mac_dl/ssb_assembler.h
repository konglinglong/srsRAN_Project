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

#include "srsran/mac/cell_configuration.h"
#include "srsran/ran/pci.h"
#include "srsran/ran/ssb/ssb_configuration.h"
#include "srsran/scheduler/config/dmrs.h"
#include <cstddef>
#include "srsran/mac/mac_cell_result.h"
#include "srsran/ran/ssb/ssb_mapping.h"
#include "srsran/scheduler/result/pdsch_info.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif

namespace srsran {

struct dl_ssb_pdu;
struct ssb_information;

/// This class implements a helper to compute some SSB-specific parameters from the MAC's Cell configuration. These
/// parameters are passed to the scheduler and then used to assemble the SSB message to be sent to the PHY.
class ssb_assembler
{
public:
  explicit ssb_assembler(const mac_cell_creation_request& cell_cfg) :
    pci(cell_cfg.pci),
    ssb_cfg(cell_cfg.ssb_cfg),
#ifdef SRSRAN_USE_ZIG_MAC
    pdcch_config_sib1(srsran_mac_zig_ssb_pdcch_config_sib1(cell_cfg.sched_req.coreset0, cell_cfg.sched_req.searchspace0)),
#else
    pdcch_config_sib1((cell_cfg.sched_req.coreset0 << 4U) + cell_cfg.sched_req.searchspace0),
#endif
    dmrs_typeA_pos(cell_cfg.sched_req.dmrs_typeA_pos),
    cell_barred(cell_cfg.cell_barred),
    intra_f_resel(cell_cfg.intra_freq_resel),
    ssb_case(band_helper::get_ssb_pattern(cell_cfg.dl_carrier.band, ssb_cfg.scs)),
    L_max(ssb_get_L_max(ssb_cfg.scs, cell_cfg.dl_carrier.arfcn_f_ref, cell_cfg.dl_carrier.band))
  {
  }

  /// \brief Assemble SSB message to be sent to PHY.
  /// This function fills the SSB msg to send to PHY using parameters from: (i) MAC configuration (general and SSB);(ii)
  /// SSB-specific dependent parameters; (iii) SSB scheduling results.
  /// \param[out] ssb_pdu SSB message to be sent to PHY.
  /// \param[in]  ssb_info SSB scheduling results.
  void assemble_ssb(dl_ssb_pdu& ssb_pdu, const ssb_information& ssb_info)
  {
    ssb_pdu.pci               = pci;
    ssb_pdu.pss_to_sss_epre   = ssb_pss_to_sss_epre::dB_0;
    ssb_pdu.ssb_index         = ssb_info.ssb_index;
    ssb_pdu.scs               = ssb_cfg.scs;
    ssb_pdu.subcarrier_offset = ssb_cfg.k_ssb;
    ssb_pdu.offset_to_pointA  = ssb_cfg.offset_to_point_A;
    ssb_pdu.ssb_case          = ssb_case;
    ssb_pdu.L_max             = L_max;
    ssb_pdu.mib_data.cell_barred            = cell_barred;
    ssb_pdu.mib_data.intra_freq_reselection = intra_f_resel;
    ssb_pdu.mib_data.dmrs_typeA_pos         = dmrs_typeA_pos;
    ssb_pdu.mib_data.pdcch_config_sib1      = pdcch_config_sib1;
  }

private:
  /// Cell PCI.
  pci_t pci;
  /// SSB configuration for the cell.
  const ssb_configuration ssb_cfg;
  uint8_t                 pdcch_config_sib1;
  dmrs_typeA_position     dmrs_typeA_pos;
  bool                    cell_barred;
  bool                    intra_f_resel;

  /// Other derived SSB parameters.
  ssb_pattern_case ssb_case;
  uint8_t          L_max;
};

} // namespace srsran
