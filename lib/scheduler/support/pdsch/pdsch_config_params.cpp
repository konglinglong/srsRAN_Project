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

#include "pdsch_config_params.h"
#include "../dmrs_helpers.h"
#ifdef SRSRAN_USE_ZIG_MAC
#include "srsran/zig/mac.h"
#endif

using namespace srsran;
using namespace sched_helper;

#ifdef SRSRAN_USE_ZIG_MAC
static void apply_zig_pdsch_defaults(pdsch_config_params& pdsch,
                                     bool                 is_f1_1,
                                     bool                 has_serving,
                                     unsigned             x_overhead,
                                     bool                 is_max_cw_two,
                                     unsigned             nof_layers)
{
  srsran_mac_zig_pdsch_config_defaults_result d{};
  (void)srsran_mac_zig_pdsch_config_defaults(
      is_f1_1 ? 1U : 0U, has_serving ? 1U : 0U, x_overhead, is_max_cw_two ? 1U : 0U, nof_layers, &d);
  if (not is_f1_1) {
    pdsch.mcs_table = static_cast<pdsch_mcs_table>(d.mcs_table);
  }
  pdsch.nof_oh_prb                   = d.nof_oh_prb;
  pdsch.tb_scaling_field             = d.tb_scaling_field;
  pdsch.nof_layers                   = d.nof_layers;
  pdsch.max_nof_cws_scheduled_by_dci = d.max_nof_cws_scheduled_by_dci;
}
#endif

pdsch_config_params
sched_helper::get_pdsch_config_f1_0_tc_rnti(const cell_configuration&                    cell_cfg_common,
                                            const pdsch_time_domain_resource_allocation& pdsch_td_cfg)
{
#ifndef SRSRAN_USE_ZIG_MAC
  static constexpr pdsch_mcs_table mcs_table = pdsch_mcs_table::qam64;
  static constexpr unsigned tb_scaling_field = 0;
  static constexpr unsigned nof_oh_prb = 0;
#endif
  static constexpr unsigned nof_layers = 1;

  pdsch_config_params pdsch;

  pdsch.dmrs = make_dmrs_info_common(pdsch_td_cfg, cell_cfg_common.pci, cell_cfg_common.dmrs_typeA_pos);

#ifdef SRSRAN_USE_ZIG_MAC
  apply_zig_pdsch_defaults(pdsch, false, false, 0, false, nof_layers);
#else
  pdsch.nof_oh_prb                   = nof_oh_prb;
  pdsch.mcs_table                    = mcs_table;
  pdsch.tb_scaling_field             = tb_scaling_field;
  pdsch.nof_layers                   = nof_layers;
  pdsch.max_nof_cws_scheduled_by_dci = 1;
#endif
  pdsch.symbols = pdsch_td_cfg.symbols;

  return pdsch;
}

pdsch_config_params
sched_helper::get_pdsch_config_f1_0_c_rnti(const cell_configuration&                    cell_cfg_common,
                                           const pdsch_time_domain_resource_allocation& pdsch_td_cfg)
{
#ifndef SRSRAN_USE_ZIG_MAC
  static constexpr unsigned        tb_scaling_field = 0;
  static constexpr pdsch_mcs_table mcs_table        = pdsch_mcs_table::qam64;
#endif
  static constexpr unsigned        nof_layers       = 1;

  pdsch_config_params pdsch;

  pdsch.dmrs = make_dmrs_info_common(pdsch_td_cfg, cell_cfg_common.pci, cell_cfg_common.dmrs_typeA_pos);
  // NOTE: x_overhead::not_set is mapped to 0.
#ifdef SRSRAN_USE_ZIG_MAC
  apply_zig_pdsch_defaults(pdsch, false, false, 0, false, nof_layers);
#else
  pdsch.nof_oh_prb                   = static_cast<unsigned>(0);
  pdsch.mcs_table                    = mcs_table;
  pdsch.tb_scaling_field             = tb_scaling_field;
  pdsch.nof_layers                   = nof_layers;
  pdsch.max_nof_cws_scheduled_by_dci = 1;
#endif
  pdsch.symbols = pdsch_td_cfg.symbols;

  return pdsch;
}

pdsch_config_params
sched_helper::get_pdsch_config_f1_0_c_rnti(const cell_configuration&                    cell_cfg_common,
                                           const pdsch_serving_cell_config*             pdsch_serv_cfg,
                                           const pdsch_time_domain_resource_allocation& pdsch_td_cfg)
{
  pdsch_config_params params = get_pdsch_config_f1_0_c_rnti(cell_cfg_common, pdsch_td_cfg);
#ifdef SRSRAN_USE_ZIG_MAC
  apply_zig_pdsch_defaults(params,
                           false,
                           pdsch_serv_cfg != nullptr,
                           pdsch_serv_cfg != nullptr ? static_cast<unsigned>(pdsch_serv_cfg->x_ov_head) : 0U,
                           false,
                           1);
#else
  if (pdsch_serv_cfg != nullptr) {
    params.nof_oh_prb = static_cast<unsigned>(pdsch_serv_cfg->x_ov_head);
  }
#endif
  return params;
}

pdsch_config_params
sched_helper::get_pdsch_config_f1_1_c_rnti(const cell_configuration&                    cell_cfg_common,
                                           const pdsch_config&                          pdsch_cfg,
                                           const pdsch_serving_cell_config*             pdsch_serv_cfg,
                                           const pdsch_time_domain_resource_allocation& pdsch_td_cfg,
                                           unsigned                                     nof_layers)
{
#ifndef SRSRAN_USE_ZIG_MAC
  static constexpr unsigned tb_scaling_field = 0;
#endif

  // TODO: Update the value based on nof. CWs enabled.
  static const bool are_both_cws_enabled = false;

  pdsch_config_params pdsch;

  pdsch.dmrs = make_dmrs_info_dedicated(pdsch_td_cfg,
                                        cell_cfg_common.pci,
                                        cell_cfg_common.dmrs_typeA_pos,
                                        pdsch_cfg.pdsch_mapping_type_a_dmrs.value(),
                                        nof_layers,
                                        cell_cfg_common.dl_carrier.nof_ant,
                                        are_both_cws_enabled);

#ifdef SRSRAN_USE_ZIG_MAC
  apply_zig_pdsch_defaults(pdsch,
                           true,
                           pdsch_serv_cfg != nullptr,
                           pdsch_serv_cfg != nullptr ? static_cast<unsigned>(pdsch_serv_cfg->x_ov_head)
                                                     : static_cast<unsigned>(x_overhead::not_set),
                           pdsch_cfg.is_max_cw_sched_by_dci_is_two,
                           nof_layers);
#else
  pdsch.nof_oh_prb                   = pdsch_serv_cfg != nullptr ? static_cast<unsigned>(pdsch_serv_cfg->x_ov_head)
                                                                 : static_cast<unsigned>(x_overhead::not_set);
  pdsch.tb_scaling_field             = tb_scaling_field;
  pdsch.nof_layers                   = nof_layers;
  pdsch.max_nof_cws_scheduled_by_dci = pdsch_cfg.is_max_cw_sched_by_dci_is_two ? 2 : 1;
#endif
  pdsch.symbols   = pdsch_td_cfg.symbols;
  pdsch.mcs_table = pdsch_cfg.mcs_table;

  return pdsch;
}
