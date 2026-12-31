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

#include "srsran/ran/csi_report/csi_report_configuration.h"
#include "srsran/ran/csi_report/csi_report_on_puxch_utils.h"
#include "srsran/ran/csi_rs/csi_meas_config.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

/// \brief Returns the Channel State Information (CSI) report configuration parameters based on CSI-MeasConfig.
/// \param csi_meas CSI-RS measurement configuration.
/// \return Returns CSI report configuration parameters.


/// CSI report configuration validator.


/// \brief Tells whether the CSI report is configured for PUSCH.
///
/// \remark There is no explicit statement defining this in the TS; however, we can infer from \c reportConfigType in \c
/// CSI-ReportConfig, TS 38.331, that the CSI report is configured for PUSCH if it is either \c semiPersistentOnPUSCH or
/// \c aperiodic, while it's configured for PUCCH if it is \c periodic or \c semiPersistentOnPUCCH.


inline csi_report_configuration create_csi_report_configuration(const csi_meas_config& csi_meas)
{
#ifdef SRSRAN_USE_ZIG_RAN
  csi_report_configuration csi_rep = {};
  csi_rep.pmi_codebook             = pmi_codebook_type::one;

  // TODO: support more CSI reports.
  const csi_report_config& csi_rep_cfg = csi_meas.csi_report_cfg_list[0];

  // TODO: support more CSI resource sets.
  nzp_csi_rs_res_set_id_t nzp_csi_set_id =
      std::get<csi_resource_config::nzp_csi_rs_ssb>(
          csi_meas.csi_res_cfg_list[csi_rep_cfg.res_for_channel_meas].csi_rs_res_set_list)
          .nzp_csi_rs_res_set_list[0];
  csi_rep.nof_csi_rs_resources = csi_meas.nzp_csi_rs_res_set_list[nzp_csi_set_id].nzp_csi_rs_res.size();

  srsran_ran_zig_csi_report_meas_params params{};
  params.has_codebook     = csi_rep_cfg.codebook_cfg.has_value() ? 1 : 0;
  params.report_qty_type  = static_cast<uint8_t>(csi_rep_cfg.report_qty_type);
  params.nof_ports_variant = 2;
  if (csi_rep_cfg.codebook_cfg.has_value()) {
    if (const auto* type1 = std::get_if<codebook_config::type1>(&csi_rep_cfg.codebook_cfg->codebook_type)) {
      if (const auto* panel = std::get_if<codebook_config::type1::single_panel>(&type1->sub_type)) {
        using single_panel = codebook_config::type1::single_panel;
        if (std::holds_alternative<single_panel::two_antenna_ports_two_tx_codebook_subset_restriction>(
                panel->nof_antenna_ports)) {
          params.nof_ports_variant = 0;
        } else if (std::holds_alternative<single_panel::more_than_two_antenna_ports>(panel->nof_antenna_ports)) {
          params.nof_ports_variant = 1;
        }
        csi_rep.ri_restriction = panel->typei_single_panel_ri_restriction;
      } else {
        report_fatal_error("Codebook panel type not supported");
      }
    } else {
      report_fatal_error("Codebook type not supported");
    }
  }

  srsran_ran_zig_csi_report_config_mapping mapping{};
  const int rc = srsran_ran_zig_csi_report_config_from_meas(&params, &mapping);
  srsran_assert(rc != 0, "Invalid CSI report configuration.");
  csi_rep.pmi_codebook = static_cast<pmi_codebook_type>(mapping.pmi_codebook);
  csi_rep.quantities   = static_cast<csi_report_quantities>(mapping.quantities);
  return csi_rep;
#else
  csi_report_configuration csi_rep = {};
  csi_rep.pmi_codebook             = pmi_codebook_type::one;

  // TODO: support more CSI reports.
  const csi_report_config& csi_rep_cfg = csi_meas.csi_report_cfg_list[0];

  // TODO: support more CSI resource sets.
  nzp_csi_rs_res_set_id_t nzp_csi_set_id =
      std::get<csi_resource_config::nzp_csi_rs_ssb>(
          csi_meas.csi_res_cfg_list[csi_rep_cfg.res_for_channel_meas].csi_rs_res_set_list)
          .nzp_csi_rs_res_set_list[0];
  csi_rep.nof_csi_rs_resources = csi_meas.nzp_csi_rs_res_set_list[nzp_csi_set_id].nzp_csi_rs_res.size();

  // Enable indicators
  switch (csi_rep_cfg.report_qty_type) {
    case csi_report_config::report_quantity_type_t::none:
      break;
    case csi_report_config::report_quantity_type_t::cri_ri_li_pmi_cqi:
      csi_rep.quantities = csi_report_quantities::cri_ri_li_pmi_cqi;
      break;
    case csi_report_config::report_quantity_type_t::cri_ri_pmi_cqi:
      csi_rep.quantities = csi_report_quantities::cri_ri_pmi_cqi;
      break;
    case csi_report_config::report_quantity_type_t::cri_ri_cqi:
      csi_rep.quantities = csi_report_quantities::cri_ri_cqi;
      break;
    default:
      csi_rep.quantities = csi_report_quantities::other;
      break;
  }

  if (csi_rep_cfg.codebook_cfg.has_value()) {
    if (const auto* type1 = std::get_if<codebook_config::type1>(&csi_rep_cfg.codebook_cfg->codebook_type)) {
      if (const auto* panel = std::get_if<codebook_config::type1::single_panel>(&type1->sub_type)) {
        using single_panel = codebook_config::type1::single_panel;

        if (std::holds_alternative<single_panel::two_antenna_ports_two_tx_codebook_subset_restriction>(
                panel->nof_antenna_ports)) {
          csi_rep.pmi_codebook = pmi_codebook_type::two;
        } else if (std::holds_alternative<single_panel::more_than_two_antenna_ports>(panel->nof_antenna_ports)) {
          csi_rep.pmi_codebook = pmi_codebook_type::typeI_single_panel_4ports_mode1;
        } else {
          csi_rep.pmi_codebook = pmi_codebook_type::other;
        }

        csi_rep.ri_restriction = panel->typei_single_panel_ri_restriction;
      } else {
        report_fatal_error("Codebook panel type not supported");
      }
    } else {
      report_fatal_error("Codebook type not supported");
    }
  }

  return csi_rep;
#endif
}

inline bool is_valid(const csi_report_configuration& config)
{
#ifdef SRSRAN_USE_ZIG_RAN
  srsran_ran_zig_csi_report_validation_params params{};
  params.nof_csi_rs_resources  = config.nof_csi_rs_resources;
  params.pmi_codebook          = static_cast<uint8_t>(config.pmi_codebook);
  params.ri_restriction_size   = static_cast<uint32_t>(config.ri_restriction.size());
  params.ri_restriction_highest = config.ri_restriction.find_highest();
  params.quantities            = static_cast<uint8_t>(config.quantities);
  return srsran_ran_zig_csi_report_config_is_valid(&params) != 0;
#else
  // The number of CSI resources in the corresponding resource set must be at least one and up to 64 (see TS38.331
  // Section 6.3.2, Information Element \c NZP-CSI-RS-ResourceSet).
  constexpr interval<unsigned, true> nof_csi_res_range(1, 64);
  if (!nof_csi_res_range.contains(config.nof_csi_rs_resources)) {
    return false;
  }

  // The PMI codebook type is not supported.
  if (config.pmi_codebook == pmi_codebook_type::other) {
    return false;
  }

  if (config.pmi_codebook != pmi_codebook_type::one) {
    unsigned nof_csi_rs_ports = csi_report_get_nof_csi_rs_antenna_ports(config.pmi_codebook);

    // The RI restriction set size is too small to cover all possible ranks given the number of CSI-RS ports.
    if (config.ri_restriction.size() < nof_csi_rs_ports) {
      return false;
    }

    // The RI Restriction set cannot allow a higher rank than the number of CSI-RS ports.
    if (config.ri_restriction.find_highest() >= static_cast<int>(nof_csi_rs_ports)) {
      return false;
    }
  }

  // The CSI report quantities are not supported.
  if (config.quantities == csi_report_quantities::other) {
    return false;
  }

  return true;
#endif
}

inline bool is_pusch_configured(const csi_meas_config& csi_meas)
{
#ifdef SRSRAN_USE_ZIG_RAN
  srsran_assert(csi_meas.csi_report_cfg_list.size() == 1, "Only one CSI report configuration is supported");
  return srsran_ran_zig_csi_report_is_pusch_configured(
             static_cast<uint8_t>(csi_meas.csi_report_cfg_list[0].report_cfg_type.index())) != 0;
#else
  srsran_assert(csi_meas.csi_report_cfg_list.size() == 1, "Only one CSI report configuration is supported");
  return not std::holds_alternative<csi_report_config::periodic_or_semi_persistent_report_on_pucch>(
      csi_meas.csi_report_cfg_list[0].report_cfg_type);
#endif
}

} // namespace srsran
