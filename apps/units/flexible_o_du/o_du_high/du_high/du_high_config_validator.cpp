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

#include "du_high_config_validator.h"
#include "srsran/ran/duplex_mode.h"
#include "srsran/ran/nr_cell_identity.h"
#include "srsran/ran/pdcch/pdcch_type0_css_coreset_config.h"
#include "srsran/ran/prach/prach_configuration.h"
#include "srsran/ran/prach/prach_helper.h"
#include "srsran/ran/pucch/pucch_constants.h"
#include "srsran/ran/pucch/pucch_info.h"
#include "srsran/ran/pucch/pucch_mapping.h"
#include "srsran/ran/transform_precoding/transform_precoding_helpers.h"
#include "srsran/rlc/rlc_config.h"
#include <algorithm>
#ifdef SRSRAN_USE_ZIG_APPS
#include "srsran/zig/apps.h"
#include <vector>
#endif

using namespace srsran;

#ifdef SRSRAN_USE_ZIG_APPS
static bool validate_pcap_configs(const du_high_unit_config& config)
{
  if (!config.pcaps.mac.enabled) {
    return true;
  }
  std::vector<srsran_apps_zig_du_high_pcap_cell_params> cells(config.cells_cfg.size());
  for (unsigned i = 0, e = config.cells_cfg.size(); i != e; ++i) {
    cells[i].nof_antennas_dl = config.cells_cfg[i].cell.nof_antennas_dl;
    cells[i].nof_antennas_ul = config.cells_cfg[i].cell.nof_antennas_ul;
  }
  int rc = srsran_apps_zig_validate_du_high_pcap_configs(
      1,
      config.pcaps.mac.type.data(),
      static_cast<uint32_t>(config.pcaps.mac.type.size()),
      cells.empty() ? nullptr : cells.data(),
      static_cast<uint32_t>(cells.size()));
  if (rc == 0) {
    return true;
  }
  if (rc == 1) {
    fmt::print("Using more than two DL antennas might make the MAC PDU larger than what is supported in the UDP "
               "wrapper. Use PCAP DLT type to avoid pcap corruption.\n");
  } else if (rc == 2) {
    fmt::print("Using more than two UL antennas might make the MAC PDU larger than what is supported in the UDP "
               "wrapper. Use PCAP DLT type to avoid pcap corruption.\n");
  }
  return false;
}
#else
static bool validate_pcap_configs(const du_high_unit_config& config)
{
  if (config.pcaps.mac.enabled) {
    for (const auto& cell : config.cells_cfg) {
      // FIXME don't use just the nof_antennas, but compute MAX PDU size from bandwidth, MCS table, etc.
      if (cell.cell.nof_antennas_dl >= 2 && config.pcaps.mac.type != "dlt") {
        fmt::print("Using more than two DL antennas might make the MAC PDU larger than what is supported in the UDP "
                   "wrapper. Use PCAP DLT type to avoid pcap corruption.\n");
        return false;
      }
      if (cell.cell.nof_antennas_ul >= 2 && config.pcaps.mac.type != "dlt") {
        fmt::print("Using more than two UL antennas might make the MAC PDU larger than what is supported in the UDP "
                   "wrapper. Use PCAP DLT type to avoid pcap corruption.\n");
        return false;
      }
    }
  }
  return true;
}

#endif

#ifndef SRSRAN_USE_ZIG_APPS
template <typename id_type>
static bool validate_rlc_am_unit_config(id_type id, const du_high_unit_rlc_am_config& config)
{
  // Validate TX.
  rlc_am_sn_size tmp_sn_size;
  if (!from_number(tmp_sn_size, config.tx.sn_field_length)) {
    fmt::print("RLC AM TX SN length is neither 12 or 18 bits. {} sn_size={}\n", id, config.tx.sn_field_length);
    return false;
  }

  rlc_t_poll_retransmit tmp_t_poll_retransmit;
  if (!rlc_t_poll_retransmit_from_int(tmp_t_poll_retransmit, config.tx.t_poll_retx)) {
    fmt::print("Invalid RLC AM TX t-PollRetransmission. {} t_poll_retx={}\n", id, config.tx.t_poll_retx);
    fmt::print(" Valid values are: ms5, ms10, ms15, ms20, ms25, ms30, ms35,"
               " ms40, ms45, ms50, ms55, ms60, ms65, ms70, ms75, ms80, ms85,"
               " ms90, ms95, ms100, ms105, ms110, ms115, ms120, ms125, ms130,"
               " ms135, ms140, ms145, ms150, ms155, ms160, ms165, ms170, ms175,"
               " ms180, ms185, ms190, ms195, ms200, ms205, ms210, ms215, ms220,"
               " ms225, ms230, ms235, ms240, ms245, ms250, ms300, ms350, ms400,"
               " ms450, ms500, ms800, ms1000, ms2000, ms4000\n");
    return false;
  }

  rlc_max_retx_threshold tmp_max_retx_threshold;
  if (!rlc_max_retx_threshold_from_int(tmp_max_retx_threshold, config.tx.max_retx_thresh)) {
    fmt::print("Invalid RLC AM TX max retx threshold. {} max_retx_threshold={}\n", id, config.tx.max_retx_thresh);
    fmt::print(" Valid values are: t1, t2, t3, t4, t6, t8, t16, t32\n");
    return false;
  }

  rlc_poll_pdu tmp_poll_pdu;
  if (!rlc_poll_pdu_from_int(tmp_poll_pdu, config.tx.poll_pdu)) {
    fmt::print("Invalid RLC AM TX PollPDU. {} poll_pdu={}\n", id, config.tx.poll_pdu);
    fmt::print(" Valid values are:"
               "p4, p8, p16, p32, p64, p128, p256, p512, p1024, p2048,"
               " p4096, p6144, p8192, p12288, p16384,p20480,"
               " p24576, p28672, p32768, p40960, p49152, p57344, p65536\n");
    return false;
  }

  rlc_poll_kilo_bytes tmp_poll_bytes;
  if (!rlc_poll_kilo_bytes_from_int(tmp_poll_bytes, config.tx.poll_byte)) {
    fmt::print("Invalid RLC AM TX PollBytes. {} poll_bytes={}\n", id, config.tx.poll_byte);
    fmt::print(" Valid values are (in KBytes):"
               " kB1, kB2, kB5, kB8, kB10, kB15, kB25, kB50, kB75,"
               " kB100, kB125, kB250, kB375, kB500, kB750, kB1000,"
               " kB1250, kB1500, kB2000, kB3000, kB4000, kB4500,"
               " kB5000, kB5500, kB6000, kB6500, kB7000, kB7500,"
               " mB8, mB9, mB10, mB11, mB12, mB13, mB14, mB15,"
               " mB16, mB17, mB18, mB20, mB25, mB30, mB40, infinity\n");
    return false;
  }

  if (config.tx.queue_size == 0) {
    fmt::print("RLC AM TX queue size cannot be 0. {}\n", id);
    return false;
  }

  // Validate RX.

  if (!from_number(tmp_sn_size, config.rx.sn_field_length)) {
    fmt::print("RLC AM RX SN length is neither 12 or 18 bits. {} sn_size={}\n", id, config.rx.sn_field_length);
    return false;
  }

  rlc_t_reassembly tmp_t_reassembly;
  if (!rlc_t_reassembly_from_int(tmp_t_reassembly, config.rx.t_reassembly)) {
    fmt::print("RLC AM RX t-Reassembly is invalid. {} t_reassembly={}\n", id, config.rx.t_reassembly);
    fmt::print("Valid values are:"
               " ms40, ms45, ms50, ms55, ms60, ms65, ms70,"
               " ms75, ms80, ms85, ms90, ms95, ms100, ms110,"
               " ms120, ms130, ms140, ms150, ms160, ms170,"
               " ms180, ms190, ms200\n");
    return false;
  }

  rlc_t_status_prohibit tmp_t_status_prohibit;
  if (!rlc_t_status_prohibit_from_int(tmp_t_status_prohibit, config.rx.t_status_prohibit)) {
    fmt::print("RLC AM RX t-statusProhibit is invalid. {} t_status_prohibit={}\n", id, config.rx.t_status_prohibit);
    fmt::print("Valid values are:"
               "ms0, ms5, ms10, ms15, ms20, ms25, ms30, ms35,"
               "ms40, ms45, ms50, ms55, ms60, ms65, ms70,"
               "ms75, ms80, ms85, ms90, ms95, ms100, ms105,"
               "ms110, ms115, ms120, ms125, ms130, ms135,"
               "ms140, ms145, ms150, ms155, ms160, ms165,"
               "ms170, ms175, ms180, ms185, ms190, ms195,"
               "ms200, ms205, ms210, ms215, ms220, ms225,"
               "ms230, ms235, ms240, ms245, ms250, ms300,"
               "ms350, ms400, ms450, ms500, ms800, ms1000,"
               "ms1200, ms1600, ms2000, ms2400\n");
    return false;
  }

  if (config.rx.max_sn_per_status >= window_size(config.rx.sn_field_length)) {
    fmt::print("RLC AM RX max_sn_per_status={} exceeds window_size={}. sn_size={}\n",
               config.rx.max_sn_per_status,
               window_size(config.rx.sn_field_length),
               config.rx.sn_field_length);
    return false;
  }

  return true;
}

#endif

#ifdef SRSRAN_USE_ZIG_APPS
template <typename IdType>
static void print_du_high_rlc_am_error(uint32_t code, IdType id, const du_high_unit_rlc_am_config& config)
{
  switch (code) {
    case 2:
      fmt::print("RLC AM TX SN length is neither 12 or 18 bits. {} sn_size={}\n", id, config.tx.sn_field_length);
      break;
    case 3:
      fmt::print("Invalid RLC AM TX t-PollRetransmission. {} t_poll_retx={}\n", id, config.tx.t_poll_retx);
      fmt::print(" Valid values are: ms5, ms10, ms15, ms20, ms25, ms30, ms35,"
                 " ms40, ms45, ms50, ms55, ms60, ms65, ms70, ms75, ms80, ms85,"
                 " ms90, ms95, ms100, ms105, ms110, ms115, ms120, ms125, ms130,"
                 " ms135, ms140, ms145, ms150, ms155, ms160, ms165, ms170, ms175,"
                 " ms180, ms185, ms190, ms195, ms200, ms205, ms210, ms215, ms220,"
                 " ms225, ms230, ms235, ms240, ms245, ms250, ms300, ms350, ms400,"
                 " ms450, ms500, ms800, ms1000, ms2000, ms4000\n");
      break;
    case 4:
      fmt::print("Invalid RLC AM TX max retx threshold. {} max_retx_threshold={}\n",
                 id,
                 config.tx.max_retx_thresh);
      fmt::print(" Valid values are: t1, t2, t3, t4, t6, t8, t16, t32\n");
      break;
    case 5:
      fmt::print("Invalid RLC AM TX PollPDU. {} poll_pdu={}\n", id, config.tx.poll_pdu);
      fmt::print(" Valid values are:"
                 "p4, p8, p16, p32, p64, p128, p256, p512, p1024, p2048,"
                 " p4096, p6144, p8192, p12288, p16384,p20480,"
                 " p24576, p28672, p32768, p40960, p49152, p57344, p65536\n");
      break;
    case 6:
      fmt::print("Invalid RLC AM TX PollBytes. {} poll_bytes={}\n", id, config.tx.poll_byte);
      fmt::print(" Valid values are (in KBytes):"
                 " kB1, kB2, kB5, kB8, kB10, kB15, kB25, kB50, kB75,"
                 " kB100, kB125, kB250, kB375, kB500, kB750, kB1000,"
                 " kB1250, kB1500, kB2000, kB3000, kB4000, kB4500,"
                 " kB5000, kB5500, kB6000, kB6500, kB7000, kB7500,"
                 " mB8, mB9, mB10, mB11, mB12, mB13, mB14, mB15,"
                 " mB16, mB17, mB18, mB20, mB25, mB30, mB40, infinity\n");
      break;
    case 7:
      fmt::print("RLC AM TX queue size cannot be 0. {}\n", id);
      break;
    case 8:
      fmt::print("RLC AM TX queue size bytes cannot be 0. {}\n", id);
      break;
    case 9:
      fmt::print("RLC AM RX SN length is neither 12 or 18 bits. {} sn_size={}\n", id, config.rx.sn_field_length);
      break;
    case 10:
      fmt::print("RLC AM RX t-Reassembly is invalid. {} t_reassembly={}\n", id, config.rx.t_reassembly);
      fmt::print("Valid values are:"
                 " ms40, ms45, ms50, ms55, ms60, ms65, ms70,"
                 " ms75, ms80, ms85, ms90, ms95, ms100, ms110,"
                 " ms120, ms130, ms140, ms150, ms160, ms170,"
                 " ms180, ms190, ms200\n");
      break;
    case 11:
      fmt::print("RLC AM RX t-statusProhibit is invalid. {} t_status_prohibit={}\n", id, config.rx.t_status_prohibit);
      fmt::print("Valid values are:"
                 "ms0, ms5, ms10, ms15, ms20, ms25, ms30, ms35,"
                 "ms40, ms45, ms50, ms55, ms60, ms65, ms70,"
                 "ms75, ms80, ms85, ms90, ms95, ms100, ms105,"
                 "ms110, ms115, ms120, ms125, ms130, ms135,"
                 "ms140, ms145, ms150, ms155, ms160, ms165,"
                 "ms170, ms175, ms180, ms185, ms190, ms195,"
                 "ms200, ms205, ms210, ms215, ms220, ms225,"
                 "ms230, ms235, ms240, ms245, ms250, ms300,"
                 "ms350, ms400, ms450, ms500, ms800, ms1000,"
                 "ms1200, ms1600, ms2000, ms2400\n");
      break;
    case 12:
      fmt::print("RLC AM RX max_sn_per_status={} exceeds window_size={}. sn_size={}\n",
                 config.rx.max_sn_per_status,
                 window_size(config.rx.sn_field_length),
                 config.rx.sn_field_length);
      break;
    default:
      break;
  }
}

template <typename IdType>
static void print_du_high_rlc_um_error(uint32_t code, IdType id, const du_high_unit_rlc_um_config& config)
{
  switch (code) {
    case 13:
      fmt::print("RLC UM TX SN length is neither 6 or 12 bits. {} sn_size={}\n", id, config.tx.sn_field_length);
      break;
    case 14:
    case 15:
      fmt::print("RLC TX queue size cannot be 0. {}\n", id);
      break;
    case 16:
      fmt::print("RLC UM RX t-Reassembly is invalid. {} t_reassembly={}\n", id, config.rx.t_reassembly);
      fmt::print("Valid values are:"
                 " ms40, ms45, ms50, ms55, ms60, ms65, ms70,"
                 " ms75, ms80, ms85, ms90, ms95, ms100, ms110,"
                 " ms120, ms130, ms140, ms150, ms160, ms170,"
                 " ms180, ms190, ms200\n");
      break;
    default:
      break;
  }
}

/// Validates the given SRB configuration. Returns true on success, otherwise false.
static bool validate_srb_unit_config(const std::map<srb_id_t, du_high_unit_srb_config>& config)
{
  std::vector<srsran_apps_zig_du_high_srb_params> params;
  std::vector<const du_high_unit_srb_config*>      entries;
  params.reserve(config.size());
  entries.reserve(config.size());
  for (const auto& srb : config) {
    srsran_apps_zig_du_high_srb_params entry{};
    entry.srb_id                                 = srb_id_to_uint(srb.first);
    entry.rlc.tx_sn_field_length                 = srb.second.rlc.tx.sn_field_length;
    entry.rlc.tx_t_poll_retx                     = srb.second.rlc.tx.t_poll_retx;
    entry.rlc.tx_max_retx_thresh                 = srb.second.rlc.tx.max_retx_thresh;
    entry.rlc.tx_poll_pdu                        = srb.second.rlc.tx.poll_pdu;
    entry.rlc.tx_poll_byte                       = srb.second.rlc.tx.poll_byte;
    entry.rlc.tx_queue_size                      = srb.second.rlc.tx.queue_size;
    entry.rlc.tx_queue_size_bytes                = srb.second.rlc.tx.queue_size_bytes;
    entry.rlc.rx_sn_field_length                 = srb.second.rlc.rx.sn_field_length;
    entry.rlc.rx_t_reassembly                    = srb.second.rlc.rx.t_reassembly;
    entry.rlc.rx_t_status_prohibit               = srb.second.rlc.rx.t_status_prohibit;
    entry.rlc.rx_max_sn_per_status               = srb.second.rlc.rx.max_sn_per_status;
    params.push_back(entry);
    entries.push_back(&srb.second);
  }

  srsran_apps_zig_du_high_srb_validate_params vparams{};
  vparams.srbs     = params.empty() ? nullptr : params.data();
  vparams.nof_srbs = static_cast<uint32_t>(params.size());
  srsran_apps_zig_du_high_srb_validate_result result{};
  if (srsran_apps_zig_validate_du_high_srb_config(&vparams, &result) != 0) {
    return true;
  }
  if (result.srb_index >= entries.size()) {
    return false;
  }
  srb_id_t id = static_cast<srb_id_t>(result.srb_id);
  if (result.code == 1) {
    fmt::print("Cannot configure SRB{}. Only SRB1, SRB2 and SRB3 can be configured", id);
    return false;
  }
  print_du_high_rlc_am_error(result.code, id, entries[result.srb_index]->rlc);
  return false;
}
#else
/// Validates the given SRB configuration. Returns true on success, otherwise false.
static bool validate_srb_unit_config(const std::map<srb_id_t, du_high_unit_srb_config>& config)
{
  for (const auto& srb : config) {
    if (srb.first != srb_id_t::srb1 && srb.first != srb_id_t::srb2 && srb.first != srb_id_t::srb3) {
      fmt::print("Cannot configure SRB{}. Only SRB1, SRB2 and SRB3 can be configured", srb.first);
      return false;
    }
    if (!validate_rlc_am_unit_config(srb.first, srb.second.rlc)) {
      return false;
    }
  }
  return true;
}

#endif

#ifdef SRSRAN_USE_ZIG_APPS
static bool validate_pdcch_unit_config(const du_high_unit_base_cell_config& base_cell)
{
  const auto     band = base_cell.band.value_or(band_helper::get_band_from_dl_arfcn(base_cell.dl_f_ref_arfcn));
  const unsigned nof_crbs =
      band_helper::get_n_rbs_from_bw(base_cell.channel_bw_mhz, base_cell.common_scs, band_helper::get_freq_range(band));
  if (base_cell.pdcch_cfg.common.coreset0_index.has_value()) {
    const uint8_t  ss0_idx               = base_cell.pdcch_cfg.common.ss0_index;
    const unsigned cs0_idx               = base_cell.pdcch_cfg.common.coreset0_index.value();
    const auto     ssb_coreset0_freq_loc = band_helper::get_ssb_coreset0_freq_location_for_cset0_idx(
        base_cell.dl_f_ref_arfcn, band, nof_crbs, base_cell.common_scs, base_cell.common_scs, ss0_idx, cs0_idx);
    const bool has_loc = ssb_coreset0_freq_loc.has_value();
    bool       desc_not_reserved = false;
    unsigned   desc_nof_symb     = 0;
    if (has_loc) {
      const pdcch_type0_css_coreset_description desc = srsran::pdcch_type0_css_coreset_get(
          band, base_cell.common_scs, base_cell.common_scs, cs0_idx, ssb_coreset0_freq_loc->k_ssb.to_uint());
      desc_not_reserved = desc.pattern != PDCCH_TYPE0_CSS_CORESET_RESERVED.pattern;
      desc_nof_symb     = desc.nof_symb_coreset;
    }
    srsran_apps_zig_du_high_pdcch_coreset0_params cs0_params{};
    cs0_params.has_freq_loc              = has_loc ? 1U : 0U;
    cs0_params.has_max_coreset0_duration =
        base_cell.pdcch_cfg.common.max_coreset0_duration.has_value() ? 1U : 0U;
    cs0_params.max_coreset0_duration     = base_cell.pdcch_cfg.common.max_coreset0_duration.value_or(0);
    cs0_params.desc_not_reserved         = desc_not_reserved ? 1U : 0U;
    cs0_params.desc_nof_symb_coreset     = desc_nof_symb;
    srsran_apps_zig_du_high_pdcch_coreset0_result cs0_result{};
    if (srsran_apps_zig_validate_du_high_pdcch_coreset0(&cs0_params, &cs0_result) == 0) {
      switch (cs0_result.code) {
        case 1:
          fmt::print("Unable to derive a valid SSB pointA and k_SSB for CORESET#0 index={}, SearchSpace#0 index={} and "
                     "cell bandwidth={}Mhz\n",
                     cs0_idx,
                     ss0_idx,
                     fmt::underlying(base_cell.channel_bw_mhz));
          break;
        case 2:
          fmt::print("CORESET duration of 3 OFDM symbols corresponding to CORESET#0 index={} is not supported\n",
                     cs0_idx);
          break;
        case 3:
          fmt::print("Configured CORESET#0 index={} results in duration={} > maximum CORESET#0 duration configured={}. "
                     "Try increasing maximum CORESET#0 duration or pick another CORESET#0 index\n",
                     cs0_idx,
                     desc_nof_symb,
                     base_cell.pdcch_cfg.common.max_coreset0_duration.value());
          break;
        default:
          break;
      }
      return false;
    }
  }

  const auto& dedicated = base_cell.pdcch_cfg.dedicated;
  srsran_apps_zig_du_high_pdcch_dedicated_params params{};
  params.nof_crbs                 = nof_crbs;
  params.has_coreset1_rb_start    = dedicated.coreset1_rb_start.has_value() ? 1U : 0U;
  params.coreset1_rb_start        = dedicated.coreset1_rb_start.value_or(0);
  params.has_coreset1_l_crb       = dedicated.coreset1_l_crb.has_value() ? 1U : 0U;
  params.coreset1_l_crb           = dedicated.coreset1_l_crb.value_or(0);
  params.is_ss2_common            =
      dedicated.ss2_type == search_space_configuration::type_t::common ? 1U : 0U;
  params.dci_format_0_1_and_1_1   = dedicated.dci_format_0_1_and_1_1 ? 1U : 0U;
  srsran_apps_zig_du_high_pdcch_dedicated_result result{};
  if (srsran_apps_zig_validate_du_high_pdcch_dedicated(&params, &result) != 0) {
    return true;
  }
  switch (result.code) {
    case 1:
      fmt::print("Invalid CORESET#1 RBs start={}\n", dedicated.coreset1_rb_start.value());
      break;
    case 2:
      fmt::print("Invalid CORESET#1 length in RBs={}\n", dedicated.coreset1_l_crb.value());
      break;
    case 3:
      fmt::print("CORESET#1 range={{},{}} outside of cell bandwidth={}CRBs\n",
                 dedicated.coreset1_rb_start.value(),
                 result.range_end,
                 nof_crbs);
      break;
    case 4:
      fmt::print("Non-fallback DCI format not allowed in Common SearchSpace\n");
      break;
    default:
      break;
  }
  return false;
}
#else
static bool validate_pdcch_unit_config(const du_high_unit_base_cell_config& base_cell)
{
  const auto     band = base_cell.band.value_or(band_helper::get_band_from_dl_arfcn(base_cell.dl_f_ref_arfcn));
  const unsigned nof_crbs =
      band_helper::get_n_rbs_from_bw(base_cell.channel_bw_mhz, base_cell.common_scs, band_helper::get_freq_range(band));
  if (base_cell.pdcch_cfg.common.coreset0_index.has_value()) {
    const uint8_t  ss0_idx               = base_cell.pdcch_cfg.common.ss0_index;
    const unsigned cs0_idx               = base_cell.pdcch_cfg.common.coreset0_index.value();
    const auto     ssb_coreset0_freq_loc = band_helper::get_ssb_coreset0_freq_location_for_cset0_idx(
        base_cell.dl_f_ref_arfcn, band, nof_crbs, base_cell.common_scs, base_cell.common_scs, ss0_idx, cs0_idx);
    if (not ssb_coreset0_freq_loc.has_value()) {
      fmt::print("Unable to derive a valid SSB pointA and k_SSB for CORESET#0 index={}, SearchSpace#0 index={} and "
                 "cell bandwidth={}Mhz\n",
                 cs0_idx,
                 ss0_idx,
                 fmt::underlying(base_cell.channel_bw_mhz));
      return false;
    }
    // NOTE: The CORESET duration of 3 symbols is only permitted if the dmrs-typeA-Position information element has
    // been set to 3. And, we use only pos2 or pos1.
    const pdcch_type0_css_coreset_description desc = srsran::pdcch_type0_css_coreset_get(
        band, base_cell.common_scs, base_cell.common_scs, cs0_idx, ssb_coreset0_freq_loc->k_ssb.to_uint());
    if (desc.pattern != PDCCH_TYPE0_CSS_CORESET_RESERVED.pattern and desc.nof_symb_coreset == 3) {
      fmt::print("CORESET duration of 3 OFDM symbols corresponding to CORESET#0 index={} is not supported\n", cs0_idx);
      return false;
    }
    if (base_cell.pdcch_cfg.common.max_coreset0_duration.has_value() and
        desc.pattern != PDCCH_TYPE0_CSS_CORESET_RESERVED.pattern and
        desc.nof_symb_coreset > base_cell.pdcch_cfg.common.max_coreset0_duration.value()) {
      fmt::print("Configured CORESET#0 index={} results in duration={} > maximum CORESET#0 duration configured={}. "
                 "Try increasing maximum CORESET#0 duration or pick another CORESET#0 index\n",
                 cs0_idx,
                 desc.nof_symb_coreset,
                 base_cell.pdcch_cfg.common.max_coreset0_duration.value());
      return false;
    }
  }
  if (base_cell.pdcch_cfg.dedicated.coreset1_rb_start.has_value() and
      base_cell.pdcch_cfg.dedicated.coreset1_rb_start.value() > nof_crbs) {
    fmt::print("Invalid CORESET#1 RBs start={}\n", base_cell.pdcch_cfg.dedicated.coreset1_rb_start.value());
    return false;
  }
  if (base_cell.pdcch_cfg.dedicated.coreset1_l_crb.has_value() and
      base_cell.pdcch_cfg.dedicated.coreset1_l_crb.value() > nof_crbs) {
    fmt::print("Invalid CORESET#1 length in RBs={}\n", base_cell.pdcch_cfg.dedicated.coreset1_l_crb.value());
    return false;
  }
  if (base_cell.pdcch_cfg.dedicated.coreset1_rb_start.has_value() and
      base_cell.pdcch_cfg.dedicated.coreset1_l_crb.has_value() and
      base_cell.pdcch_cfg.dedicated.coreset1_rb_start.value() + base_cell.pdcch_cfg.dedicated.coreset1_l_crb.value() >
          nof_crbs) {
    fmt::print("CORESET#1 range={{},{}} outside of cell bandwidth={}CRBs\n",
               base_cell.pdcch_cfg.dedicated.coreset1_rb_start.value(),
               base_cell.pdcch_cfg.dedicated.coreset1_rb_start.value() +
                   base_cell.pdcch_cfg.dedicated.coreset1_l_crb.value(),
               nof_crbs);
    return false;
  }
  if (base_cell.pdcch_cfg.dedicated.ss2_type == search_space_configuration::type_t::common and
      base_cell.pdcch_cfg.dedicated.dci_format_0_1_and_1_1) {
    fmt::print("Non-fallback DCI format not allowed in Common SearchSpace\n");
    return false;
  }

  return true;
}

#endif

#ifndef SRSRAN_USE_ZIG_APPS
static bool validate_rv_sequence(span<const unsigned> rv_sequence)
{
  if (rv_sequence.empty()) {
    fmt::print("Invalid RV sequence. The RV sequence cannot be empty.\n");
    return false;
  }
  if (rv_sequence[0] != 0) {
    fmt::print("Invalid RV sequence. The first RV must be 0.\n");
    return false;
  }
  return true;
}

#endif

#ifdef SRSRAN_USE_ZIG_APPS
/// Validates the given PDSCH cell application configuration. Returns true on success, otherwise false.
static bool validate_pdsch_cell_unit_config(const du_high_unit_pdsch_config& config,
                                            unsigned                         cell_bw_crbs,
                                            unsigned                         nof_antennas_dl,
                                            bool                             is_ntn_band)
{
  srsran_apps_zig_du_high_pdsch_validate_params params{};
  params.min_ue_mcs      = config.min_ue_mcs;
  params.max_ue_mcs      = config.max_ue_mcs;
  params.is_qam256       = config.mcs_table == pdsch_mcs_table::qam256 ? 1U : 0U;
  params.rv_sequence     = config.rv_sequence.empty() ? nullptr : config.rv_sequence.data();
  params.rv_sequence_len = static_cast<uint32_t>(config.rv_sequence.size());
  params.start_rb        = config.start_rb;
  params.end_rb          = config.end_rb;
  params.min_rb_size     = config.min_rb_size;
  params.max_rb_size     = config.max_rb_size;
  params.cell_bw_crbs    = cell_bw_crbs;
  params.nof_antennas_dl = nof_antennas_dl;
  params.has_max_rank    = config.max_rank.has_value() ? 1U : 0U;
  params.max_rank        = config.max_rank.value_or(0);
  params.nof_harqs       = config.nof_harqs;
  params.is_ntn_band     = is_ntn_band ? 1U : 0U;
  params.harq_mode_b     = config.harq_mode_b ? 1U : 0U;

  srsran_apps_zig_du_high_pdsch_validate_result result{};
  if (srsran_apps_zig_validate_du_high_pdsch_config(&params, &result) != 0) {
    return true;
  }
  switch (result.code) {
    case 1:
      fmt::print("Invalid UE MCS range (i.e., [{}, {}]). The min UE MCS must be less than or equal to the max UE "
                 "MCS.\n",
                 config.min_ue_mcs,
                 config.max_ue_mcs);
      return false;
    case 2:
      fmt::print("Invalid PDSCH min_ue_mcs (i.e., {}) for the selected MCS table (i.e., {}).\n",
                 config.min_ue_mcs,
                 (config.mcs_table == pdsch_mcs_table::qam256) ? "qam256" : "qam64");
      return false;
    case 3:
      fmt::print("Invalid RV sequence. The RV sequence cannot be empty.\n");
      return false;
    case 4:
      fmt::print("Invalid RV sequence. The first RV must be 0.\n");
      return false;
    case 5:
      fmt::print("Invalid RB allocation range [{}, {}) for UE PDSCHs. The start_rb must be less than the end_rb.\n",
                 config.start_rb,
                 config.end_rb);
      return false;
    case 6:
      fmt::print("Invalid UE PDSCH RB range [{}, {}). The min_rb_size must be less or equal to the max_rb_size.\n",
                 config.min_rb_size,
                 config.max_rb_size);
      return false;
    case 7:
      fmt::print("Invalid start RB {} for UE PDSCHs. The start_rb must be less than the cell BW", config.start_rb);
      return false;
    case 8:
      fmt::print("Invalid maximum rank value (i.e., {}). It cannot be greater than number of available downlink "
                 "antennas (i.e., {}).\n",
                 *config.max_rank,
                 nof_antennas_dl);
      return false;
    case 9:
      fmt::print("Invalid maximum rank value (i.e., {}). It must be a positive non-zero value.\n", *config.max_rank);
      return false;
    case 10:
      fmt::print("Number of UE DL HARQ processes can be equal to 32 only in NTN cells.\n");
      return false;
    case 11:
      fmt::print("DL HARQ Mode B can be used only in NTN cells.\n");
      return false;
    default:
      return false;
  }
}
#else
/// Validates the given PDSCH cell application configuration. Returns true on success, otherwise false.
static bool validate_pdsch_cell_unit_config(const du_high_unit_pdsch_config& config,
                                            unsigned                         cell_bw_crbs,
                                            unsigned                         nof_antennas_dl,
                                            bool                             is_ntn_band)
{
  if (config.min_ue_mcs > config.max_ue_mcs) {
    fmt::print("Invalid UE MCS range (i.e., [{}, {}]). The min UE MCS must be less than or equal to the max UE MCS.\n",
               config.min_ue_mcs,
               config.max_ue_mcs);
    return false;
  }

  unsigned max_ue_mcs = 28;
  if (config.mcs_table == pdsch_mcs_table::qam256) {
    max_ue_mcs = 27;
  }

  if (config.min_ue_mcs > max_ue_mcs) {
    fmt::print("Invalid PDSCH min_ue_mcs (i.e., {}) for the selected MCS table (i.e., {}).\n",
               config.min_ue_mcs,
               (config.mcs_table == pdsch_mcs_table::qam256) ? "qam256" : "qam64");
    return false;
  }

  if (not validate_rv_sequence(config.rv_sequence)) {
    return false;
  }

  if (config.end_rb <= config.start_rb) {
    fmt::print("Invalid RB allocation range [{}, {}) for UE PDSCHs. The start_rb must be less than the end_rb.\n",
               config.start_rb,
               config.end_rb);
    return false;
  }

  if (config.max_rb_size < config.min_rb_size) {
    fmt::print("Invalid UE PDSCH RB range [{}, {}). The min_rb_size must be less or equal to the max_rb_size.\n",
               config.min_rb_size,
               config.max_rb_size);
    return false;
  }

  if (config.start_rb >= cell_bw_crbs) {
    fmt::print("Invalid start RB {} for UE PDSCHs. The start_rb must be less than the cell BW", config.start_rb);
    return false;
  }

  if (config.max_rank.has_value()) {
    if (*config.max_rank > nof_antennas_dl) {
      fmt::print("Invalid maximum rank value (i.e., {}). It cannot be greater than number of available downlink "
                 "antennas (i.e., {}).\n",
                 *config.max_rank,
                 nof_antennas_dl);
      return false;
    }

    if (*config.max_rank == 0) {
      fmt::print("Invalid maximum rank value (i.e., {}). It must be a positive non-zero value.\n", *config.max_rank);
      return false;
    }
  }

  if (config.nof_harqs == 32 and not is_ntn_band) {
    fmt::print("Number of UE DL HARQ processes can be equal to 32 only in NTN cells.\n");
    return false;
  }

  if (config.harq_mode_b and not is_ntn_band) {
    fmt::print("DL HARQ Mode B can be used only in NTN cells.\n");
    return false;
  }

  return true;
}

#endif

#ifdef SRSRAN_USE_ZIG_APPS
/// Validates the given CSI cell application configuration. Returns true on success, otherwise false.
static bool validate_csi_cell_unit_config(const du_high_unit_csi_config& config, unsigned cell_bw_crbs)
{
  if (srsran_apps_zig_validate_du_high_csi_config(config.csi_rs_period_msec, cell_bw_crbs) != 0) {
    return true;
  }
  fmt::print("Invalid CSI-RS period. UEs are not expected to be configured with CSI-RS period of 10ms when the "
             "bandwidth exceeds 52 resource blocks.\n");
  return false;
}
#else
/// Validates the given CSI cell application configuration. Returns true on success, otherwise false.
static bool validate_csi_cell_unit_config(const du_high_unit_csi_config& config, unsigned cell_bw_crbs)
{
  // CSI RS period limitation due to TS 38.214 Section 5.1.6.1.1:
  // "- the UE is not expected to be configured with the periodicity of 2 μ × 10 slots if the bandwidth of CSI-RS
  //    resource is larger than 52 resource blocks."
  if ((config.csi_rs_period_msec == 10) && (cell_bw_crbs > 52)) {
    fmt::print("Invalid CSI-RS period. UEs are not expected to be configured with CSI-RS period of 10ms when the "
               "bandwidth exceeds 52 resource blocks.\n");
    return false;
  }

  return true;
}

#endif

#ifdef SRSRAN_USE_ZIG_APPS
/// Validates the given PUSCH cell application configuration. Returns true on success, otherwise false.
static bool validate_pusch_cell_unit_config(const du_high_unit_pusch_config& config,
                                            unsigned                         cell_crbs,
                                            unsigned                         min_k1,
                                            bool                             is_ntn_band)
{
  srsran_apps_zig_du_high_pusch_validate_params params{};
  params.min_ue_mcs               = config.min_ue_mcs;
  params.max_ue_mcs               = config.max_ue_mcs;
  params.is_qam256                = config.mcs_table == pusch_mcs_table::qam256 ? 1U : 0U;
  params.enable_transform_precoding = config.enable_transform_precoding ? 1U : 0U;
  params.rv_sequence              = config.rv_sequence.empty() ? nullptr : config.rv_sequence.data();
  params.rv_sequence_len          = static_cast<uint32_t>(config.rv_sequence.size());
  params.min_rb_size              = config.min_rb_size;
  params.max_rb_size              = config.max_rb_size;
  params.start_rb                 = config.start_rb;
  params.end_rb                   = config.end_rb;
  params.cell_crbs                = cell_crbs;
  params.min_k1                   = min_k1;
  params.min_k2                   = config.min_k2;
  params.nof_harqs                = config.nof_harqs;
  params.is_ntn_band              = is_ntn_band ? 1U : 0U;
  params.harq_mode_b              = config.harq_mode_b ? 1U : 0U;

  srsran_apps_zig_du_high_pusch_validate_result result{};
  if (srsran_apps_zig_validate_du_high_pusch_config(&params, &result) != 0) {
    return true;
  }
  switch (result.code) {
    case 1:
      fmt::print("Invalid UE MCS range (i.e., [{}, {}]). The min UE MCS must be less than or equal to the max UE "
                 "MCS.\n",
                 config.min_ue_mcs,
                 config.max_ue_mcs);
      return false;
    case 2:
      fmt::print(
          "Invalid PUSCH min_ue_mcs (i.e., {}) for the selected MCS table (i.e., {}) with transform precoding {}.\n",
          config.min_ue_mcs,
          (config.mcs_table == pusch_mcs_table::qam256) ? "qam256" : "qam64",
          config.enable_transform_precoding ? "enabled" : "disabled");
      return false;
    case 3:
      fmt::print("Invalid RV sequence. The RV sequence cannot be empty.\n");
      return false;
    case 4:
      fmt::print("Invalid RV sequence. The first RV must be 0.\n");
      return false;
    case 5:
      fmt::print("Invalid UE PUSCH RB range [{}, {}). The min_rb_size must be less or equal to the max_rb_size.\n",
                 config.min_rb_size,
                 config.max_rb_size);
      return false;
    case 6: {
      const std::optional<unsigned> lower =
          result.has_lower_bound != 0 ? std::optional<unsigned>{result.lower_bound} : std::nullopt;
      const std::optional<unsigned> upper =
          result.has_upper_bound != 0 ? std::optional<unsigned>{result.upper_bound} : std::nullopt;
      fmt::print("Invalid minimum UE PUSCH RB (i.e., {}) with transform precoding. The nearest lower number of PRB is "
                 "{} and the higher is {}.\n",
                 config.min_rb_size,
                 lower,
                 upper);
      return false;
    }
    case 7:
      fmt::print("Invalid RB allocation range [{}, {}) for UE PUSCHs. The start_rb must be less than the end_rb.\n",
                 config.start_rb,
                 config.end_rb);
      return false;
    case 8:
      fmt::print("Invalid start RB {} for UE PUSCHs. The start_rb must be less than the cell BW.\n", config.start_rb);
      return false;
    case 9:
      fmt::print("The value min_k2 {} set for PUSCH cannot be greater than the min_k1 {} set for PUCCH config.\n",
                 config.min_k2,
                 min_k1);
      return false;
    case 10:
      fmt::print("Number of UE UL HARQ processes can be equal to 32 only in NTN cells.\n");
      return false;
    case 11:
      fmt::print("UL HARQ Mode B can be used only in NTN cells.\n");
      return false;
    default:
      return false;
  }
}
#else
/// Validates the given PUSCH cell application configuration. Returns true on success, otherwise false.
static bool validate_pusch_cell_unit_config(const du_high_unit_pusch_config& config,
                                            unsigned                         cell_crbs,
                                            unsigned                         min_k1,
                                            bool                             is_ntn_band)
{
  if (config.min_ue_mcs > config.max_ue_mcs) {
    fmt::print("Invalid UE MCS range (i.e., [{}, {}]). The min UE MCS must be less than or equal to the max UE MCS.\n",
               config.min_ue_mcs,
               config.max_ue_mcs);
    return false;
  }

  // Modulation and Code Scheme MCS ranges are given in TS38.214 Section 6.1.4.2.
  unsigned max_ue_mcs = 28;
  if ((config.mcs_table == pusch_mcs_table::qam256) || config.enable_transform_precoding) {
    max_ue_mcs = 27;
  }

  if (config.min_ue_mcs > max_ue_mcs) {
    fmt::print(
        "Invalid PUSCH min_ue_mcs (i.e., {}) for the selected MCS table (i.e., {}) with transform precoding {}.\n",
        config.min_ue_mcs,
        (config.mcs_table == pusch_mcs_table::qam256) ? "qam256" : "qam64",
        config.enable_transform_precoding ? "enabled" : "disabled");
    return false;
  }

  if (not validate_rv_sequence(config.rv_sequence)) {
    return false;
  }

  if (config.max_rb_size < config.min_rb_size) {
    fmt::print("Invalid UE PUSCH RB range [{}, {}). The min_rb_size must be less or equal to the max_rb_size.\n",
               config.min_rb_size,
               config.max_rb_size);
    return false;
  }

  if (config.enable_transform_precoding && !transform_precoding::is_nof_prbs_valid(config.min_rb_size)) {
    fmt::print("Invalid minimum UE PUSCH RB (i.e., {}) with transform precoding. The nearest lower number of PRB is {} "
               "and the higher is {}.\n",
               config.min_rb_size,
               transform_precoding::get_nof_prbs_lower_bound(config.min_rb_size),
               transform_precoding::get_nof_prbs_upper_bound(config.min_rb_size));
    return false;
  }

  if (config.end_rb <= config.start_rb) {
    fmt::print("Invalid RB allocation range [{}, {}) for UE PUSCHs. The start_rb must be less than the end_rb.\n",
               config.start_rb,
               config.end_rb);
    return false;
  }

  if (config.start_rb >= cell_crbs) {
    fmt::print("Invalid start RB {} for UE PUSCHs. The start_rb must be less than the cell BW.\n", config.start_rb);
    return false;
  }

  if (min_k1 < config.min_k2) {
    fmt::print("The value min_k2 {} set for PUSCH cannot be greater than the min_k1 {} set for PUCCH config.\n",
               config.min_k2,
               min_k1);
    return false;
  }

  if (config.nof_harqs == 32 and not is_ntn_band) {
    fmt::print("Number of UE UL HARQ processes can be equal to 32 only in NTN cells.\n");
    return false;
  }

  if (config.harq_mode_b and not is_ntn_band) {
    fmt::print("UL HARQ Mode B can be used only in NTN cells.\n");
    return false;
  }

  return true;
}

#endif

#ifndef SRSRAN_USE_ZIG_APPS
static bool validate_ntn_config(const ntn_config& ntn_cfg)
{
  bool valid = true;

  if (const auto* ecef = std::get_if<ecef_coordinates_t>(&ntn_cfg.ephemeris_info)) {
    if (ecef->position_x == 0 and ecef->position_y == 0 and ecef->position_z == 0 and ecef->velocity_vx == 0 and
        ecef->velocity_vy == 0 and ecef->velocity_vz == 0) {
      fmt::print("Ephemeris info has to be provided (in ECEF State Vector or ECI Orbital Elements format).\n");
      valid = false;
    }
  }

  return valid;
}

#endif

/// Validates the given PUCCH cell application configuration. Returns true on success, otherwise false.
static bool validate_pucch_cell_unit_config(const du_high_unit_base_cell_config& config,
                                            subcarrier_spacing                   scs_common,
                                            unsigned                             nof_crbs)
{
  const du_high_unit_pucch_config& pucch_cfg = config.pucch_cfg;
#ifdef SRSRAN_USE_ZIG_APPS
  srsran_apps_zig_du_high_pucch_early_params params{};
  params.csi_rs_enabled                  = config.csi_cfg.csi_rs_enabled ? 1U : 0U;
  params.nof_cell_csi_resources          = pucch_cfg.nof_cell_csi_resources;
  params.slots_per_subframe              = get_nof_slots_per_subframe(scs_common);
  params.sr_period_msec                  = pucch_cfg.sr_period_msec;
  params.has_ntn_cfg                     = config.ntn_cfg.has_value() ? 1U : 0U;
  if (config.ntn_cfg.has_value()) {
    if (const auto* ecef = std::get_if<ecef_coordinates_t>(&config.ntn_cfg->ephemeris_info)) {
      params.ntn_is_ecef    = 1U;
      params.ntn_position_x = ecef->position_x;
      params.ntn_position_y = ecef->position_y;
      params.ntn_position_z = ecef->position_z;
      params.ntn_velocity_vx = ecef->velocity_vx;
      params.ntn_velocity_vy = ecef->velocity_vy;
      params.ntn_velocity_vz = ecef->velocity_vz;
    }
  }
  params.scs                          = static_cast<uint32_t>(scs_common);
  params.res_set_size                 = pucch_cfg.res_set_size;
  params.nof_cell_res_set_configs     = pucch_cfg.nof_cell_res_set_configs;
  params.nof_cell_sr_resources        = pucch_cfg.nof_cell_sr_resources;
  params.has_pucch_resource_common    = pucch_cfg.pucch_resource_common.has_value() ? 1U : 0U;
  params.pucch_resource_common        = pucch_cfg.pucch_resource_common.value_or(0);
  params.f0f1_format                  = static_cast<uint32_t>(pucch_f0f1_format(pucch_cfg.formats));

  srsran_apps_zig_du_high_pucch_early_result result{};
  if (srsran_apps_zig_validate_du_high_pucch_early(&params, &result) == 0) {
    switch (result.code) {
      case 1:
        fmt::print("Number of PUCCH Format 2/3/4 cell resources for CSI must be zero when CSI-RS and CSI report are "
                   "disabled.\n");
        break;
      case 2:
        fmt::print("Number of PUCCH Format 2/3/4 cell resources for CSI must be greater than 0 when CSI-RS and CSI "
                   "report are enabled.\n");
        break;
      case 3:
        fmt::print("SR period (i.e., {}ms) times the number of slots per subframe (i.e., {}) must be an integer number "
                   "of slots.\n",
                   pucch_cfg.sr_period_msec,
                   get_nof_slots_per_subframe(scs_common));
        break;
      case 4:
        fmt::print("Ephemeris info has to be provided (in ECEF State Vector or ECI Orbital Elements format).\n");
        break;
      case 5:
        fmt::print("SR period of {}ms (i.e. {} slots) is not valid for {}kHz SCS.\n",
                   pucch_cfg.sr_period_msec,
                   result.sr_period_slots,
                   scs_to_khz(scs_common));
        break;
      case 6:
        fmt::print("With the given PUCCH parameters, the number of PUCCH resources per cell exceeds the limit={}.\n",
                   pucch_constants::MAX_NOF_CELL_PUCCH_RESOURCES);
        break;
      case 7:
        fmt::print("When using PUCCH Format 0, the valid values for pucch_resource_common are {{0, 1, 2}}.\n");
        break;
      case 8:
        fmt::print("When using PUCCH Format 1, the valid values for pucch_resource_common are {{3, ..., 15}}.\n");
        break;
      default:
        break;
    }
    return false;
  }
#else
  if (not config.csi_cfg.csi_rs_enabled and pucch_cfg.nof_cell_csi_resources > 0) {
    fmt::print(
        "Number of PUCCH Format 2/3/4 cell resources for CSI must be zero when CSI-RS and CSI report are disabled.\n");
    return false;
  }

  if (config.csi_cfg.csi_rs_enabled and pucch_cfg.nof_cell_csi_resources == 0) {
    fmt::print(
        "Number of PUCCH Format 2/3/4 cell resources for CSI must be greater than 0 when CSI-RS and CSI report are "
        "enabled.\n");
    return false;
  }

  // See \c periodicityAndOffset in \c SchedulingRequestResourceConfig of TS 38.331.
  static const std::map<unsigned, std::vector<unsigned>> mu_to_valid_sr_period_slots_lookup{
      {0, {1, 2, 4, 5, 8, 10, 16, 20, 40, 80}},
      {1, {1, 2, 4, 8, 10, 16, 20, 40, 80, 160}},
      {2, {1, 2, 4, 8, 16, 20, 40, 80, 160, 320}},
      {3, {1, 2, 4, 8, 16, 40, 80, 160, 320, 640}},
  };
  const auto sr_period_slots = static_cast<unsigned>(get_nof_slots_per_subframe(scs_common) * pucch_cfg.sr_period_msec);

  // Check that the SR period in milliseconds leads to an integer number of slots.
  if (get_nof_slots_per_subframe(scs_common) * pucch_cfg.sr_period_msec != static_cast<float>(sr_period_slots)) {
    fmt::print("SR period (i.e., {}ms) times the number of slots per subframe (i.e., {}) must be an integer number of "
               "slots.\n",
               pucch_cfg.sr_period_msec,
               get_nof_slots_per_subframe(scs_common));
    return false;
  }
  if (!config.ntn_cfg.has_value()) {
    span<const unsigned> valid_sr_period_slots = mu_to_valid_sr_period_slots_lookup.at(to_numerology_value(scs_common));
    if (std::find(valid_sr_period_slots.begin(), valid_sr_period_slots.end(), sr_period_slots) ==
        valid_sr_period_slots.end()) {
      fmt::print("SR period of {}ms (i.e. {} slots) is not valid for {}kHz SCS.\n",
                 pucch_cfg.sr_period_msec,
                 sr_period_slots,
                 scs_to_khz(scs_common));
      return false;
    }
  } else {
    if (!validate_ntn_config(*config.ntn_cfg)) {
      return false;
    }
  }

  // We need to count pucch_cfg.nof_ue_pucch_res_harq_per_set twice, as we have 2 sets of PUCCH resources for HARQ-ACK
  // (PUCCH Resource Set Id 0 with Format 0/1 and PUCCH Resource Set Id 1 with Format 2/3/4).
  if (pucch_cfg.res_set_size * 2U * pucch_cfg.nof_cell_res_set_configs + pucch_cfg.nof_cell_sr_resources +
          pucch_cfg.nof_cell_csi_resources >
      pucch_constants::MAX_NOF_CELL_PUCCH_RESOURCES) {
    fmt::print("With the given PUCCH parameters, the number of PUCCH resources per cell exceeds the limit={}.\n",
               pucch_constants::MAX_NOF_CELL_PUCCH_RESOURCES);
    return false;
  }

  // [Implementation defined] The scheduler expects the resources from the common resource set and Resource Set 0 to use
  // the same format. The formats from the common resource sets are expressed in TS 38.213 Table 9.2.1-1.
  if (pucch_cfg.pucch_resource_common.has_value()) {
    if (pucch_f0f1_format(pucch_cfg.formats) == pucch_format::FORMAT_0 and
        pucch_cfg.pucch_resource_common.value() > 2) {
      fmt::print("When using PUCCH Format 0, the valid values for pucch_resource_common are {{0, 1, 2}}.\n");
      return false;
    }
    if (pucch_f0f1_format(pucch_cfg.formats) == pucch_format::FORMAT_1 and
        pucch_cfg.pucch_resource_common.value() <= 2) {
      fmt::print("When using PUCCH Format 1, the valid values for pucch_resource_common are {{3, ..., 15}}.\n");
      return false;
    }
  }

#endif

#ifdef SRSRAN_USE_ZIG_APPS
  const unsigned max_nof_srs_symbols =
      config.srs_cfg.srs_period_ms.has_value() ? config.srs_cfg.max_nof_symbols_per_slot : 0U;
  const unsigned max_nof_pucch_symbols = NOF_OFDM_SYM_PER_SLOT_NORMAL_CP - max_nof_srs_symbols;
  const pucch_format f2f3f4_format    = pucch_f2f3f4_format(pucch_cfg.formats);
  unsigned max_rbs     = 0;
  unsigned max_payload = 0;
  switch (f2f3f4_format) {
    case pucch_format::FORMAT_2: {
      constexpr unsigned pucch_f2_nof_symbols = 2U;
      max_rbs =
          pucch_cfg.f2_max_payload_bits.has_value()
              ? get_pucch_format2_max_nof_prbs(pucch_cfg.f2_max_payload_bits.value(),
                                               pucch_f2_nof_symbols,
                                               to_max_code_rate_float(pucch_cfg.f2_max_code_rate))
              : pucch_cfg.f2_max_nof_rbs;
      max_payload = get_pucch_format2_max_payload(
          max_rbs, pucch_f2_nof_symbols, to_max_code_rate_float(pucch_cfg.f2_max_code_rate));
      break;
    }
    case pucch_format::FORMAT_3: {
      const unsigned pucch_f3_nof_symbols = max_nof_pucch_symbols;
      max_rbs =
          pucch_cfg.f3_max_payload_bits.has_value()
              ? get_pucch_format3_max_nof_prbs(pucch_cfg.f3_max_payload_bits.value(),
                                               pucch_f3_nof_symbols,
                                               to_max_code_rate_float(pucch_cfg.f3_max_code_rate),
                                               false,
                                               pucch_cfg.f3_additional_dmrs,
                                               pucch_cfg.f3_pi2_bpsk)
              : pucch_cfg.f3_max_nof_rbs;
      max_payload = get_pucch_format3_max_payload(max_rbs,
                                                  pucch_f3_nof_symbols,
                                                  to_max_code_rate_float(pucch_cfg.f3_max_code_rate),
                                                  false,
                                                  pucch_cfg.f3_additional_dmrs,
                                                  pucch_cfg.f3_pi2_bpsk);
      break;
    }
    case pucch_format::FORMAT_4: {
      const unsigned pucch_f4_nof_symbols = max_nof_pucch_symbols;
      max_payload = get_pucch_format4_max_payload(pucch_f4_nof_symbols,
                                                  to_max_code_rate_float(pucch_cfg.f4_max_code_rate),
                                                  false,
                                                  pucch_cfg.f4_additional_dmrs,
                                                  pucch_cfg.f4_pi2_bpsk,
                                                  static_cast<pucch_f4_occ_len>(pucch_cfg.f4_occ_length));
      break;
    }
    default:
      break;
  }

  const bool def_cfg_for_narrow_bw =
      (config.channel_bw_mhz < bs_channel_bandwidth::MHz10 or
       (config.tdd_ul_dl_cfg.has_value() and config.channel_bw_mhz <= bs_channel_bandwidth::MHz10)) and
      pucch_cfg == du_high_unit_pucch_config{};

  srsran_apps_zig_du_high_pucch_resource_params res_params{};
  res_params.has_srs_period                  = config.srs_cfg.srs_period_ms.has_value() ? 1U : 0U;
  res_params.max_srs_symbols_per_slot       = config.srs_cfg.max_nof_symbols_per_slot;
  res_params.f0f1_format                    = static_cast<uint32_t>(pucch_f0f1_format(pucch_cfg.formats));
  res_params.f2f3f4_format                  = static_cast<uint32_t>(f2f3f4_format);
  res_params.res_set_size                   = pucch_cfg.res_set_size;
  res_params.nof_cell_res_set_configs       = pucch_cfg.nof_cell_res_set_configs;
  res_params.nof_cell_sr_resources          = pucch_cfg.nof_cell_sr_resources;
  res_params.nof_cell_csi_resources         = pucch_cfg.nof_cell_csi_resources;
  res_params.f0_intraslot_freq_hopping      = pucch_cfg.f0_intraslot_freq_hopping ? 1U : 0U;
  res_params.f1_enable_occ                  = pucch_cfg.f1_enable_occ ? 1U : 0U;
  res_params.f1_nof_cyclic_shifts           = pucch_cfg.f1_nof_cyclic_shifts;
  res_params.f1_intraslot_freq_hopping      = pucch_cfg.f1_intraslot_freq_hopping ? 1U : 0U;
  res_params.f2_max_rbs                     = f2f3f4_format == pucch_format::FORMAT_2 ? max_rbs : 0U;
  res_params.f2_max_payload                 = f2f3f4_format == pucch_format::FORMAT_2 ? max_payload : 0U;
  res_params.f2_intraslot_freq_hopping      = pucch_cfg.f2_intraslot_freq_hopping ? 1U : 0U;
  res_params.f3_max_rbs                     = f2f3f4_format == pucch_format::FORMAT_3 ? max_rbs : 0U;
  res_params.f3_max_payload                 = f2f3f4_format == pucch_format::FORMAT_3 ? max_payload : 0U;
  res_params.f3_intraslot_freq_hopping      = pucch_cfg.f3_intraslot_freq_hopping ? 1U : 0U;
  res_params.f4_max_payload                 = f2f3f4_format == pucch_format::FORMAT_4 ? max_payload : 0U;
  res_params.f4_intraslot_freq_hopping      = pucch_cfg.f4_intraslot_freq_hopping ? 1U : 0U;
  res_params.nof_antennas_dl                = config.nof_antennas_dl;
  res_params.nof_crbs                       = nof_crbs;
  res_params.skip_prb_usage_check           = def_cfg_for_narrow_bw ? 1U : 0U;

  srsran_apps_zig_du_high_pucch_resource_result res_result{};
  if (srsran_apps_zig_validate_du_high_pucch_resources(&res_params, &res_result) != 0) {
    return true;
  }
  switch (res_result.code) {
    case 1:
      fmt::print("Invalid PUCCH format for Set Id 1.\n");
      break;
    case 2:
      fmt::print("With the given parameters and 1 DL antenna, PUCCH F2 max payload must be at least 4 bits.\n");
      break;
    case 3:
      fmt::print("With the given parameters and 2 DL antennas, PUCCH F2 max payload must be at least 7 bits.\n");
      break;
    case 4:
      fmt::print("With the given parameters and 4 DL antennas, PUCCH F2 max payload must be at least 11 bits.\n");
      break;
    case 5:
      fmt::print("With the given parameters, the number of PRBs for PUCCH exceeds the 50% of the BWP PRBs.\n");
      break;
    default:
      break;
  }
  return false;
}
#else
  // The number of symbols reserved for PUCCH depends on whether the GNB uses (periodic) Sounding Reference Signals
  // (SRS).
  const unsigned max_nof_srs_symbols =
      config.srs_cfg.srs_period_ms.has_value() ? config.srs_cfg.max_nof_symbols_per_slot : 0U;
  const unsigned max_nof_pucch_symbols = NOF_OFDM_SYM_PER_SLOT_NORMAL_CP - max_nof_srs_symbols;
  unsigned       nof_f0_f1_rbs         = 0U;
  if (pucch_f0f1_format(pucch_cfg.formats) == pucch_format::FORMAT_0) {
    // The number of symbols per PUCCH resource F0 is not exposed to the DU user interface and set by default to 2.
    constexpr unsigned pucch_f0_nof_symbols = 2U;
    // We define a block as a set of Resources (either F0/F1 or F2) aligned over the same starting PRB.
    const unsigned nof_f0_per_block = max_nof_pucch_symbols / pucch_f0_nof_symbols;
    // Each PUCCH resource F0/F1 occupies 1 RB (per block).
    nof_f0_f1_rbs =
        static_cast<unsigned>(std::ceil(static_cast<float>(pucch_cfg.res_set_size * pucch_cfg.nof_cell_res_set_configs +
                                                           pucch_cfg.nof_cell_sr_resources) /
                                        static_cast<float>(nof_f0_per_block)));
    // With intraslot_freq_hopping, the nof of RBs is an even number.
    if (pucch_cfg.f0_intraslot_freq_hopping) {
      nof_f0_f1_rbs = static_cast<unsigned>(std::ceil(static_cast<float>(nof_f0_f1_rbs) / 2.0F)) * 2;
    }
  } else {
    // The number of symbols per PUCCH resource is not exposed to the DU user interface; for PUCCH F1, we use all
    // symbols available for PUCCH within a slot.
    const unsigned pucch_f1_nof_symbols = max_nof_pucch_symbols;
    const unsigned nof_occ_codes =
        pucch_cfg.f1_enable_occ ? format1_symb_to_spreading_factor(pucch_f1_nof_symbols) : 1U;

    // We define a block as a set of Resources (either F0/F1 or F2) aligned over the same starting PRB.
    const unsigned nof_f1_per_block = nof_occ_codes * pucch_cfg.f1_nof_cyclic_shifts;
    // Each PUCCH resource F0/F1 occupies 1 RB (per block).
    nof_f0_f1_rbs =
        static_cast<unsigned>(std::ceil(static_cast<float>(pucch_cfg.res_set_size * pucch_cfg.nof_cell_res_set_configs +
                                                           pucch_cfg.nof_cell_sr_resources) /
                                        static_cast<float>(nof_f1_per_block)));
    // With intraslot_freq_hopping, the nof of RBs is an even number.
    if (pucch_cfg.f1_intraslot_freq_hopping) {
      nof_f0_f1_rbs = static_cast<unsigned>(std::ceil(static_cast<float>(nof_f0_f1_rbs) / 2.0F)) * 2;
    }
  }

  unsigned       nof_f2_f3_f4_rbs;
  const unsigned nof_res_f2_f3_f4 =
      pucch_cfg.res_set_size * pucch_cfg.nof_cell_res_set_configs + pucch_cfg.nof_cell_csi_resources;
  unsigned f2_f3_f4_max_payload = 0U;
  switch (pucch_f2f3f4_format(pucch_cfg.formats)) {
    case pucch_format::FORMAT_2: {
      // The number of symbols per PUCCH resource F2 is not exposed to the DU user interface and set by default to 2.
      constexpr unsigned pucch_f2_nof_symbols = 2U;
      const unsigned     f2_max_rbs =
          pucch_cfg.f2_max_payload_bits.has_value()
                  ? get_pucch_format2_max_nof_prbs(pucch_cfg.f2_max_payload_bits.value(),
                                               pucch_f2_nof_symbols,
                                               to_max_code_rate_float(pucch_cfg.f2_max_code_rate))
                  : pucch_cfg.f2_max_nof_rbs;

      const unsigned nof_f2_blocks = max_nof_pucch_symbols / pucch_f2_nof_symbols;
      nof_f2_f3_f4_rbs =
          static_cast<unsigned>(std::ceil(static_cast<float>(nof_res_f2_f3_f4) / static_cast<float>(nof_f2_blocks))) *
          f2_max_rbs;
      // With intraslot_freq_hopping, the nof of RBs is an even number of the PUCCH resource size in RB.
      if (pucch_cfg.f2_intraslot_freq_hopping) {
        nof_f2_f3_f4_rbs = static_cast<unsigned>(std::ceil(static_cast<float>(nof_f2_f3_f4_rbs) / 2.0F)) * 2;
      }
      f2_f3_f4_max_payload = get_pucch_format2_max_payload(
          f2_max_rbs, pucch_f2_nof_symbols, to_max_code_rate_float(pucch_cfg.f2_max_code_rate));
    } break;
    case pucch_format::FORMAT_3: {
      // The number of symbols per PUCCH resource is not exposed to the DU user interface; for PUCCH F3, we use all
      // symbols available for PUCCH within a slot.
      const unsigned pucch_f3_nof_symbols = max_nof_pucch_symbols;
      const unsigned f3_max_rbs =
          pucch_cfg.f3_max_payload_bits.has_value()
              ? get_pucch_format3_max_nof_prbs(pucch_cfg.f3_max_payload_bits.value(),
                                               pucch_f3_nof_symbols,
                                               to_max_code_rate_float(pucch_cfg.f3_max_code_rate),
                                               // Since we are forcing 14 symbols intraslot_freq_hopping doesn't matter.
                                               false,
                                               pucch_cfg.f3_additional_dmrs,
                                               pucch_cfg.f3_pi2_bpsk)
              : pucch_cfg.f3_max_nof_rbs;

      const unsigned nof_f3_blocks = max_nof_pucch_symbols / pucch_f3_nof_symbols;
      nof_f2_f3_f4_rbs =
          static_cast<unsigned>(std::ceil(static_cast<float>(nof_res_f2_f3_f4) / static_cast<float>(nof_f3_blocks))) *
          f3_max_rbs;
      // With intraslot_freq_hopping, the nof of RBs is an even number of the PUCCH resource size in RB.
      if (pucch_cfg.f3_intraslot_freq_hopping) {
        nof_f2_f3_f4_rbs = static_cast<unsigned>(std::ceil(static_cast<float>(nof_f2_f3_f4_rbs) / 2.0F)) * 2;
      }
      f2_f3_f4_max_payload = get_pucch_format3_max_payload(f3_max_rbs,
                                                           pucch_f3_nof_symbols,
                                                           to_max_code_rate_float(pucch_cfg.f3_max_code_rate),
                                                           false,
                                                           pucch_cfg.f3_additional_dmrs,
                                                           pucch_cfg.f3_pi2_bpsk);
    } break;
    case pucch_format::FORMAT_4: {
      // The number of symbols per PUCCH resource is not exposed to the DU user interface; for PUCCH F4, we use all
      // symbols available for PUCCH within a slot.
      const unsigned pucch_f4_nof_symbols = max_nof_pucch_symbols;
      const unsigned nof_f4_blocks        = max_nof_pucch_symbols / pucch_f4_nof_symbols;
      nof_f2_f3_f4_rbs =
          static_cast<unsigned>(std::ceil(static_cast<float>(nof_res_f2_f3_f4) / static_cast<float>(nof_f4_blocks)));
      // With intraslot_freq_hopping, the nof of RBs is an even number of the PUCCH resource size in RB.
      if (pucch_cfg.f4_intraslot_freq_hopping) {
        nof_f2_f3_f4_rbs = static_cast<unsigned>(std::ceil(static_cast<float>(nof_f2_f3_f4_rbs) / 2.0F)) * 2;
      }
      f2_f3_f4_max_payload = get_pucch_format4_max_payload(pucch_f4_nof_symbols,
                                                           to_max_code_rate_float(pucch_cfg.f4_max_code_rate),
                                                           false,
                                                           pucch_cfg.f4_additional_dmrs,
                                                           pucch_cfg.f4_pi2_bpsk,
                                                           static_cast<pucch_f4_occ_len>(pucch_cfg.f4_occ_length));
    } break;
    default:
      fmt::print("Invalid PUCCH format for Set Id 1.\n");
      return false;
  }

  // Make sure the PUCCH has the minimum required payload for the given number of antennas.
  if (config.nof_antennas_dl == 1 and f2_f3_f4_max_payload < 4U) {
    fmt::print("With the given parameters and 1 DL antenna, PUCCH F2 max payload must be at least 4 bits.\n");
    return false;
  }
  if (config.nof_antennas_dl == 2 and f2_f3_f4_max_payload < 7U) {
    fmt::print("With the given parameters and 2 DL antennas, PUCCH F2 max payload must be at least 7 bits.\n");
    return false;
  }
  if (config.nof_antennas_dl == 4 and f2_f3_f4_max_payload < 11U) {
    fmt::print("With the given parameters and 4 DL antennas, PUCCH F2 max payload must be at least 11 bits.\n");
    return false;
  }

  // Verify the number of RBs for the PUCCH resources does not exceed the BWP size.
  // [Implementation-defined] We do not allow the PUCCH resources to occupy more than 50% of the BWP. This is an extreme
  // case, and ideally the PUCCH configuration should result in a much lower PRBs usage.
  // NOTE: for 5MHz BW or for TDD and 10MHz BW, the default PUCCH config will be overwritten to force it to pass this
  // check; skip this check here.
  const bool def_cfg_for_narrow_bw =
      (config.channel_bw_mhz < bs_channel_bandwidth::MHz10 or
       (config.tdd_ul_dl_cfg.has_value() and config.channel_bw_mhz <= bs_channel_bandwidth::MHz10)) and
      pucch_cfg == du_high_unit_pucch_config{};
  if (not def_cfg_for_narrow_bw) {
    constexpr float max_allowed_prbs_usage = 0.5F;
    if (static_cast<float>(nof_f0_f1_rbs + nof_f2_f3_f4_rbs) / static_cast<float>(nof_crbs) >= max_allowed_prbs_usage) {
      fmt::print("With the given parameters, the number of PRBs for PUCCH exceeds the 50% of the BWP PRBs.\n");
      return false;
    }
  }

  return true;
}

#endif

#ifdef SRSRAN_USE_ZIG_APPS
static bool validate_srs_cell_unit_config(const du_high_unit_srs_config& config,
                                          subcarrier_spacing             scs_common,
                                          unsigned                       nof_ul_ports)
{
  srsran_apps_zig_du_high_srs_validate_params params{};
  params.has_srs_period            = config.srs_period_ms.has_value() ? 1U : 0U;
  params.srs_period_ms             = config.srs_period_ms.value_or(0.0F);
  params.slots_per_subframe        = get_nof_slots_per_subframe(scs_common);
  params.is_scs30khz               = scs_common == subcarrier_spacing::kHz30 ? 1U : 0U;
  params.nof_symbols               = config.nof_symbols;
  params.max_nof_symbols_per_slot  = config.max_nof_symbols_per_slot;
  params.tx_comb                   = config.tx_comb;
  params.nof_ul_ports              = nof_ul_ports;
  params.cyclic_shift_reuse_factor = config.cyclic_shift_reuse_factor;

  srsran_apps_zig_du_high_srs_validate_result result{};
  if (srsran_apps_zig_validate_du_high_srs_config(&params, &result) != 0) {
    return true;
  }
  switch (result.code) {
    case 1:
      fmt::print(
          "SRS period (i.e., {}ms) times the number of slots per subframe (i.e., {}) must be an integer number of "
          "slots\n",
          config.srs_period_ms.has_value(),
          get_nof_slots_per_subframe(scs_common));
      return false;
    case 2:
      fmt::print("With 30kHz SCS the maximum SRS period is 1280ms\n");
      return false;
    case 3:
      fmt::print("The number of symbols per SRS resource ({}) should be less than or equal to the maximum number of "
                 "SRS symbols per slot"
                 "({})\n",
                 config.nof_symbols,
                 config.max_nof_symbols_per_slot);
      return false;
    case 4:
      fmt::print("With TX comb n2 and 2 UL antenna ports, valid cyclic-reuse-factor values are 1, 2, 4\n",
                 config.nof_symbols,
                 config.max_nof_symbols_per_slot);
      return false;
    case 5:
      fmt::print("With TX comb n2 and 4 UL antenna ports, valid cyclic-reuse-factor values are 1, 2\n",
                 config.nof_symbols,
                 config.max_nof_symbols_per_slot);
      return false;
    case 6:
      fmt::print("With TX comb n4 and 4 UL antenna ports, valid cyclic-reuse-factor values are 1, 3\n",
                 config.nof_symbols,
                 config.max_nof_symbols_per_slot);
      return false;
    default:
      return false;
  }
}
#else
static bool validate_srs_cell_unit_config(const du_high_unit_srs_config& config,
                                          subcarrier_spacing             scs_common,
                                          unsigned                       nof_ul_ports)
{
  if (config.srs_period_ms.has_value()) {
    const auto srs_period_slots =
        static_cast<unsigned>(get_nof_slots_per_subframe(scs_common) * config.srs_period_ms.value());

    // Check that the SR period in milliseconds leads to an integer number of slots.
    if (static_cast<float>(get_nof_slots_per_subframe(scs_common) * config.srs_period_ms.value()) !=
        static_cast<float>(srs_period_slots)) {
      fmt::print(
          "SRS period (i.e., {}ms) times the number of slots per subframe (i.e., {}) must be an integer number of "
          "slots\n",
          config.srs_period_ms.has_value(),
          get_nof_slots_per_subframe(scs_common));
      return false;
    }

    if (scs_common == srsran::subcarrier_spacing::kHz30 and config.srs_period_ms.value() > 1280) {
      fmt::print("With 30kHz SCS the maximum SRS period is 1280ms\n");
      return false;
    }
  }

  if (config.nof_symbols > config.max_nof_symbols_per_slot) {
    fmt::print("The number of symbols per SRS resource ({}) should be less than or equal to the maximum number of "
               "SRS symbols per slot"
               "({})\n",
               config.nof_symbols,
               config.max_nof_symbols_per_slot);
    return false;
  }

  if (config.tx_comb == 2U) {
    if (nof_ul_ports == 2 and (config.cyclic_shift_reuse_factor == 3 or config.cyclic_shift_reuse_factor == 6)) {
      fmt::print("With TX comb n2 and 2 UL antenna ports, valid cyclic-reuse-factor values are 1, 2, 4\n",
                 config.nof_symbols,
                 config.max_nof_symbols_per_slot);
      return false;
    }
    if (nof_ul_ports == 4 and (config.cyclic_shift_reuse_factor == 3 or config.cyclic_shift_reuse_factor == 4 or
                               config.cyclic_shift_reuse_factor == 6)) {
      fmt::print("With TX comb n2 and 4 UL antenna ports, valid cyclic-reuse-factor values are 1, 2\n",
                 config.nof_symbols,
                 config.max_nof_symbols_per_slot);
      return false;
    }
  } else {
    if (nof_ul_ports == 4 and (config.cyclic_shift_reuse_factor == 2 or config.cyclic_shift_reuse_factor == 4 or
                               config.cyclic_shift_reuse_factor == 6)) {
      fmt::print("With TX comb n4 and 4 UL antenna ports, valid cyclic-reuse-factor values are 1, 3\n",
                 config.nof_symbols,
                 config.max_nof_symbols_per_slot);
      return false;
    }
  }

  return true;
}

#endif

/// Validates the given PUCCH cell application configuration. Returns true on success, otherwise false.
#ifdef SRSRAN_USE_ZIG_APPS
static bool validate_ul_common_unit_config(const du_high_unit_ul_common_config& config, unsigned nof_crbs)
{
  srsran_apps_zig_du_high_ul_common_validate_params params{};
  params.max_ul_grants_per_slot         = config.max_ul_grants_per_slot;
  params.max_pucchs_per_slot            = config.max_pucchs_per_slot;
  params.min_pucch_pusch_prb_distance   = config.min_pucch_pusch_prb_distance;
  params.nof_crbs                       = nof_crbs;

  srsran_apps_zig_du_high_ul_common_validate_result result{};
  if (srsran_apps_zig_validate_du_high_ul_common_config(&params, &result) != 0) {
    return true;
  }
  if (result.code == 1) {
    fmt::print("The max number of UL grants per slot should be greater than the maximum number of PUCCH grants.\n");
  } else if (result.code == 2) {
    fmt::print("The minimum distance between PUCCH and PUSCH PRBs ({}) should be less than half of the BWP size "
               "({}/2 = {}).\n",
               config.min_pucch_pusch_prb_distance,
               nof_crbs,
               nof_crbs / 2);
  }
  return false;
}
#else
static bool validate_ul_common_unit_config(const du_high_unit_ul_common_config& config, unsigned nof_crbs)
{
  if (config.max_ul_grants_per_slot <= config.max_pucchs_per_slot) {
    fmt::print("The max number of UL grants per slot should be greater than the maximum number of PUCCH grants.\n");
    return false;
  }

  if (config.min_pucch_pusch_prb_distance >= nof_crbs / 2) {
    fmt::print("The minimum distance between PUCCH and PUSCH PRBs ({}) should be less than half of the BWP size "
               "({}/2 = {}).\n",
               config.min_pucch_pusch_prb_distance,
               nof_crbs,
               nof_crbs / 2);
    return false;
  }

  return true;
}

#endif

/// Validates that the given ports are not duplicated. Returns true on success, otherwise false.
template <typename T>
[[gnu::noinline]] static bool validate_duplicated_ports(span<const T> ports)
{
  std::vector<T> temp_ports(ports.begin(), ports.end());
  std::sort(temp_ports.begin(), temp_ports.end());

  return std::unique(temp_ports.begin(), temp_ports.end()) == temp_ports.end();
}

#ifdef SRSRAN_USE_ZIG_APPS
/// Validates the given PRACH cell application configuration. Returns true on success, otherwise false.
static bool
validate_prach_cell_unit_config(const du_high_unit_prach_config& config, nr_band band, unsigned nof_rx_atennas)
{
  srsran_assert(config.prach_config_index.has_value(), "The PRACH configuration index must be set.");

  frequency_range freq_range = band_helper::get_freq_range(band);
  duplex_mode     dplx_mode  = band_helper::get_duplex_mode(band);

  auto code = prach_helper::prach_config_index_is_valid(config.prach_config_index.value(), freq_range, dplx_mode);
  if (not code.has_value()) {
    fmt::print("{}", code.error());
    return false;
  }

  const prach_configuration prach_config =
      prach_configuration_get(freq_range, dplx_mode, config.prach_config_index.value());
  code = prach_helper::prach_root_sequence_index_is_valid(config.prach_root_sequence_index, prach_config.format);
  if (not code.has_value()) {
    fmt::print("{}", code.error());
    return false;
  }

  code = prach_helper::zero_correlation_zone_is_valid(
      config.zero_correlation_zone, config.prach_config_index.value(), freq_range, dplx_mode);
  if (not code.has_value()) {
    fmt::print("{}", code.error());
    return false;
  }

  code = prach_helper::nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid(config.nof_ssb_per_ro,
                                                                            config.nof_cb_preambles_per_ssb);
  if (not code.has_value()) {
    fmt::print("{}", code.error());
    return false;
  }

  srsran_apps_zig_du_high_prach_validate_params params{};
  params.nof_ssb_per_ro            = static_cast<uint32_t>(config.nof_ssb_per_ro);
  params.nof_cb_preambles_per_ssb  = config.nof_cb_preambles_per_ssb;
  params.cfra_enabled              = config.cfra_enabled ? 1U : 0U;
  params.total_nof_ra_preambles    = config.total_nof_ra_preambles;
  params.ports                     = config.ports.empty() ? nullptr : config.ports.data();
  params.nof_ports                 = static_cast<uint32_t>(config.ports.size());
  params.nof_rx_antennas           = nof_rx_atennas;

  srsran_apps_zig_du_high_prach_validate_result result{};
  if (srsran_apps_zig_validate_du_high_prach_config(&params, &result) != 0) {
    return true;
  }
  switch (result.code) {
    case 1:
      fmt::print("Total nof. RA preambles per occasion ({}) used for Contention-based Random Access should be lower than "
                 "{}, if Contention-free Random Access is enabled.\n",
                 config.nof_cb_preambles_per_ssb,
                 config.total_nof_ra_preambles);
      return false;
    case 2:
      fmt::print("Total nof. RA preambles ({}) should be a multiple of the number of SSBs per RACH occasion ({}).\n",
                 config.total_nof_ra_preambles,
                 ssb_per_rach_occ_to_float(config.nof_ssb_per_ro));
      return false;
    case 3:
      fmt::print("PRACH number of ports ({}) is bigger than the number of reception antennas ({}).\n",
                 config.ports.size(),
                 nof_rx_atennas);
      return false;
    case 4:
      fmt::print("Detected duplicated PRACH port cell identifiers\n");
      return false;
    case 5:
      fmt::print("PRACH port id '{}' out of range. Valid range {}-{}.\n", result.port_id, 0, nof_rx_atennas - 1);
      return false;
    default:
      return false;
  }
}
#else
/// Validates the given PRACH cell application configuration. Returns true on success, otherwise false.
static bool
validate_prach_cell_unit_config(const du_high_unit_prach_config& config, nr_band band, unsigned nof_rx_atennas)
{
  srsran_assert(config.prach_config_index.has_value(), "The PRACH configuration index must be set.");

  frequency_range freq_range = band_helper::get_freq_range(band);
  duplex_mode     dplx_mode  = band_helper::get_duplex_mode(band);

  auto code = prach_helper::prach_config_index_is_valid(config.prach_config_index.value(), freq_range, dplx_mode);
  if (not code.has_value()) {
    fmt::print("{}", code.error());
    return false;
  }

  const prach_configuration prach_config =
      prach_configuration_get(freq_range, dplx_mode, config.prach_config_index.value());
  code = prach_helper::prach_root_sequence_index_is_valid(config.prach_root_sequence_index, prach_config.format);
  if (not code.has_value()) {
    fmt::print("{}", code.error());
    return false;
  }

  code = prach_helper::zero_correlation_zone_is_valid(
      config.zero_correlation_zone, config.prach_config_index.value(), freq_range, dplx_mode);
  if (not code.has_value()) {
    fmt::print("{}", code.error());
    return false;
  }

  code = prach_helper::nof_ssb_per_ro_and_nof_cb_preambles_per_ssb_is_valid(config.nof_ssb_per_ro,
                                                                            config.nof_cb_preambles_per_ssb);
  if (not code.has_value()) {
    fmt::print("{}", code.error());
    return false;
  }

  if (config.cfra_enabled and config.total_nof_ra_preambles == config.nof_cb_preambles_per_ssb) {
    fmt::print("Total nof. RA preambles per occasion ({}) used for Contention-based Random Access should be lower than "
               "{}, if Contention-free Random Access is enabled.\n",
               config.nof_cb_preambles_per_ssb,
               config.total_nof_ra_preambles);
    return false;
  }

  // See TS 38.331, ssb-perRACH-OccasionAndCB-PreamblesPerSSB and totalNumberOfRA-Preambles.
  // totalNumberOfRA-Preambles should be a multiple of the number of SSBs per RACH occasion.
  bool is_total_nof_ra_preambles_valid = true;
  if (config.nof_ssb_per_ro >= ssb_per_rach_occasions::one) {
    if (config.total_nof_ra_preambles % static_cast<uint8_t>(ssb_per_rach_occ_to_float(config.nof_ssb_per_ro)) != 0) {
      is_total_nof_ra_preambles_valid = false;
    }
    // Ensure \c config.total_nof_ra_preambles can accommodate contention based RA preambles.
    // NOTE: \c config.total_nof_ra_preambles nof. RA preambles are shared among \c config.nof_ssb_per_ro nof. SSB
    // beams.
    if (config.nof_cb_preambles_per_ssb * static_cast<unsigned>(ssb_per_rach_occ_to_float(config.nof_ssb_per_ro)) >
        config.total_nof_ra_preambles) {
      is_total_nof_ra_preambles_valid = false;
    }
  } else {
    // Number of SSBs per RACH occasion is 1/8 or 1/4 or 1/2.
    const auto product =
        static_cast<float>(config.total_nof_ra_preambles) * ssb_per_rach_occ_to_float(config.nof_ssb_per_ro);
    if ((product - static_cast<uint8_t>(product)) > 0) {
      is_total_nof_ra_preambles_valid = false;
    }
    // Ensure \c config.total_nof_ra_preambles can accommodate contention based RA preambles.
    // NOTE: Each SSB beam has multiple RACH occasions and each occasion has \c config.total_nof_ra_preambles RA
    // preambles.
    if (config.nof_cb_preambles_per_ssb > config.total_nof_ra_preambles) {
      is_total_nof_ra_preambles_valid = false;
    }
  }

  if (not is_total_nof_ra_preambles_valid) {
    fmt::print("Total nof. RA preambles ({}) should be a multiple of the number of SSBs per RACH occasion ({}).\n",
               config.total_nof_ra_preambles,
               ssb_per_rach_occ_to_float(config.nof_ssb_per_ro));
    return false;
  }

  if (config.ports.size() > nof_rx_atennas) {
    fmt::print("PRACH number of ports ({}) is bigger than the number of reception antennas ({}).\n",
               config.ports.size(),
               nof_rx_atennas);

    return false;
  }

  if (!validate_duplicated_ports<uint8_t>(config.ports)) {
    fmt::print("Detected duplicated PRACH port cell identifiers\n");
    return false;
  }

  for (auto port_id : config.ports) {
    if (port_id >= nof_rx_atennas) {
      fmt::print("PRACH port id '{}' out of range. Valid range {}-{}.\n", port_id, 0, nof_rx_atennas - 1);

      return false;
    }
  }

  return true;
}
#endif

#ifdef SRSRAN_USE_ZIG_APPS
/// Validates the given TDD UL DL pattern application configuration. Returns true on success, otherwise false.
static bool validate_tdd_ul_dl_unit_config(const du_high_unit_tdd_ul_dl_config& config,
                                           subcarrier_spacing                   common_scs,
                                           std::optional<unsigned>              dmrs_add_pos = std::nullopt)
{
  srsran_apps_zig_du_high_tdd_validate_params params{};
  params.common_scs        = static_cast<uint32_t>(common_scs);
  params.pattern1.dl_ul_period_slots = config.pattern1.dl_ul_period_slots;
  params.pattern1.nof_dl_slots       = config.pattern1.nof_dl_slots;
  params.pattern1.nof_dl_symbols     = config.pattern1.nof_dl_symbols;
  params.pattern1.nof_ul_slots       = config.pattern1.nof_ul_slots;
  params.pattern1.nof_ul_symbols     = config.pattern1.nof_ul_symbols;
  params.has_pattern2 = config.pattern2.has_value() ? 1U : 0U;
  if (config.pattern2.has_value()) {
    params.pattern2.dl_ul_period_slots = config.pattern2->dl_ul_period_slots;
    params.pattern2.nof_dl_slots       = config.pattern2->nof_dl_slots;
    params.pattern2.nof_dl_symbols     = config.pattern2->nof_dl_symbols;
    params.pattern2.nof_ul_slots       = config.pattern2->nof_ul_slots;
    params.pattern2.nof_ul_symbols     = config.pattern2->nof_ul_symbols;
  }
  params.has_dmrs_add_pos = dmrs_add_pos.has_value() ? 1U : 0U;
  params.dmrs_add_pos     = dmrs_add_pos.value_or(0);

  srsran_apps_zig_du_high_tdd_validate_result result{};
  if (srsran_apps_zig_validate_du_high_tdd_config(&params, &result) != 0) {
    return true;
  }
  switch (result.code) {
    case 1:
      fmt::print("Invalid TDD UL DL reference SCS={}kHz. Must be 15, 30 or 60 kHz for FR1 and 120 kHz for FR2.\n",
                 scs_to_khz(common_scs));
      return false;
    case 2:
      fmt::print("Invalid TDD pattern: the sum of DL and UL slots is not compatible with TDD period.\n");
      return false;
    case 3:
      fmt::print("Invalid TDD pattern: the number of DL slots is not compatible with the TDD configuration.\n");
      return false;
    case 4:
      fmt::print("Invalid TDD pattern: the sum of DL and UL symbols in the special slot should not exceed 12.\n");
      return false;
    case 5: {
      static constexpr std::array<float, 10> valid_periods = {0.5F, 0.625, 1.0, 1.25, 2.0, 2.5, 3.0, 4.0, 5.0, 10.0};
      fmt::print("Invalid TDD pattern periodicity={}ms. It must be in {{{}}}.\n",
                 result.period_msec,
                 fmt::join(valid_periods, ", "));
      return false;
    }
    case 6:
      fmt::print("Invalid TDD pattern. Cause: CSI-RS resources do not fit in the grid. When CSI-RS is enabled, the TDD "
                 "pattern must have at least 2 initial DL slots, or, 1 initial DL slot and {} DL symbols in the "
                 "special slot with dmrs-AdditionalPosition={}\n",
                 result.max_csi_rs_symbol + 1,
                 result.dmrs_add_pos);
      return false;
    case 7:
      fmt::print("Invalid TDD pattern total periodicity={}ms. It must divide 20 msec.\n", result.period_msec);
      return false;
    default:
      return false;
  }
}
#else
static bool validate_tdd_ul_dl_pattern_unit_config(const tdd_ul_dl_pattern_unit_config& config,
                                                   subcarrier_spacing                   common_scs,
                                                   std::optional<unsigned>              dmrs_add_pos = std::nullopt)
{
  // NOTE: TDD pattern is assumed to use common SCS as reference SCS.
  if (common_scs > subcarrier_spacing::kHz120) {
    fmt::print("Invalid TDD UL DL reference SCS={}kHz. Must be 15, 30 or 60 kHz for FR1 and 120 kHz for FR2.\n",
               scs_to_khz(common_scs));
    return false;
  }

  if (config.nof_ul_slots != 0) {
    // NOTE: 1 of the slots in the TDD pattern is the special slot.
    if (config.nof_dl_slots + config.nof_ul_slots > config.dl_ul_period_slots - 1) {
      fmt::print("Invalid TDD pattern: the sum of DL and UL slots is not compatible with TDD period.\n");
      return false;
    }
  } else {
    // NOTE: If there are only DL slots in the TDD pattern, then the special slot is optional.
    if (config.nof_dl_slots < config.dl_ul_period_slots - 1 or config.nof_dl_slots > config.dl_ul_period_slots) {
      fmt::print("Invalid TDD pattern: the number of DL slots is not compatible with the TDD configuration.\n");
      return false;
    }
  }

  // Extended CP not currently supported: assume 14 symbols per slot; 2 symbols for DL-to-UL switching.
  // As per "5G-NR in Bullets", Table 352, we consider a number of guard symbols that accommodates both SCS 15kHz and
  // 30kHz.
  if (config.nof_dl_symbols + config.nof_ul_symbols > NOF_OFDM_SYM_PER_SLOT_NORMAL_CP - 2U) {
    fmt::print("Invalid TDD pattern: the sum of DL and UL symbols in the special slot should not exceed 12.\n");
    return false;
  }

  const unsigned period_msec = config.dl_ul_period_slots / get_nof_slots_per_subframe(common_scs);

  static constexpr std::array<float, 10> valid_periods = {0.5F, 0.625, 1.0, 1.25, 2.0, 2.5, 3.0, 4.0, 5.0, 10.0};
  if (std::none_of(valid_periods.begin(), valid_periods.end(), [period_msec](float v) {
        return std::abs(period_msec - v) < 1e-3;
      })) {
    fmt::print(
        "Invalid TDD pattern periodicity={}ms. It must be in {{{}}}.\n", period_msec, fmt::join(valid_periods, ", "));
    return false;
  }

  // This input is provided when the CSI is enabled. If so, we need to make sure that the CSI-RS resources (whose
  // symbols depends on the DMRS position) fit within the given TDD pattern.
  if (dmrs_add_pos.has_value()) {
    // We ensure that DSUUU pattern has enough DL symbols in the Special slot (S) to accommodate the CSI-RS resources.
    // By default, in our configuration, the CSI-RS resources are in symbols {4,8}, or in symbols {6,10} id the
    // dmrs-AdditionalPosition is 3.
    const unsigned max_csi_rs_symbol = dmrs_add_pos.value() != 3U ? 8U : 10U;
    if (config.nof_dl_slots < 2U and config.nof_dl_symbols <= max_csi_rs_symbol) {
      fmt::print("Invalid TDD pattern. Cause: CSI-RS resources do not fit in the grid. When CSI-RS is enabled, the TDD "
                 "pattern must have at least 2 initial DL slots, or, 1 initial DL slot and {} DL symbols in the "
                 "special slot with dmrs-AdditionalPosition={}\n",
                 max_csi_rs_symbol + 1,
                 dmrs_add_pos.value());
      return false;
    }
  }

  return true;
}

/// Validates the given TDD UL DL pattern application configuration. Returns true on success, otherwise false.
static bool validate_tdd_ul_dl_unit_config(const du_high_unit_tdd_ul_dl_config& config,
                                           subcarrier_spacing                   common_scs,
                                           std::optional<unsigned>              dmrs_add_pos = std::nullopt)
{
  if (not validate_tdd_ul_dl_pattern_unit_config(config.pattern1, common_scs, dmrs_add_pos)) {
    return false;
  }
  if (config.pattern2.has_value() and not validate_tdd_ul_dl_pattern_unit_config(config.pattern2.value(), common_scs)) {
    return false;
  }

  const unsigned period_msec =
      (config.pattern1.dl_ul_period_slots + (config.pattern2.has_value() ? config.pattern2->dl_ul_period_slots : 0)) /
      get_nof_slots_per_subframe(common_scs);
  // As per TS 38.213, clause 11.1, "A UE expects that P + P2 divides 20 msec".
  if (20 % period_msec != 0) {
    fmt::print("Invalid TDD pattern total periodicity={}ms. It must divide 20 msec.\n", period_msec);
    return false;
  }

  return true;
}

#endif

#ifdef SRSRAN_USE_ZIG_APPS
static bool validate_dl_ul_arfcn_and_band(const du_high_unit_base_cell_config& config)
{
  const nr_band band = config.band.value_or(band_helper::get_band_from_dl_arfcn(config.dl_f_ref_arfcn));
  const frequency_range fr = band_helper::get_freq_range(band);
  const min_channel_bandwidth min_bw = band_helper::get_min_channel_bw(band, config.common_scs);
  const bool min_bw_valid = min_bw != min_channel_bandwidth::invalid;
  const uint32_t min_bw_mhz = min_bw_valid ? min_channel_bandwidth_to_MHz(min_bw) : 0U;

  bool        dl_valid = true;
  bool        ul_valid = true;
  std::string dl_error;
  std::string ul_error;
  if (config.band.has_value()) {
    auto ret = band_helper::is_dl_arfcn_valid_given_band(
        *config.band, config.dl_f_ref_arfcn, config.common_scs, config.channel_bw_mhz);
    dl_valid = ret.has_value();
    if (!dl_valid) {
      dl_error = ret.error();
    } else {
      const uint32_t ul_arfcn = band_helper::get_ul_arfcn_from_dl_arfcn(config.dl_f_ref_arfcn, config.band.value());
      ret = band_helper::is_ul_arfcn_valid_given_band(*config.band, ul_arfcn, config.channel_bw_mhz);
      ul_valid = ret.has_value();
      if (!ul_valid) {
        ul_error = ret.error();
      }
    }
  }

  srsran_apps_zig_du_high_arfcn_band_params params{};
  params.is_n46            = band == nr_band::n46 ? 1U : 0U;
  params.channel_bw_mhz    = bs_channel_bandwidth_to_MHz(config.channel_bw_mhz);
  params.common_scs        = static_cast<uint32_t>(config.common_scs);
  params.freq_range        = static_cast<uint32_t>(fr);
  params.min_bw_valid      = min_bw_valid ? 1U : 0U;
  params.min_bw_mhz        = min_bw_mhz;
  params.has_band          = config.band.has_value() ? 1U : 0U;
  params.band_invalid      = band == nr_band::invalid ? 1U : 0U;
  params.dl_valid          = dl_valid ? 1U : 0U;
  params.ul_valid          = ul_valid ? 1U : 0U;
  srsran_apps_zig_du_high_arfcn_band_result result{};
  if (srsran_apps_zig_validate_du_high_arfcn_band(&params, &result) != 0) {
    return true;
  }
  switch (result.code) {
    case 1:
      fmt::print("Minimum supported bandwidth for n46 is 20MHz.\n");
      break;
    case 2:
      fmt::print("Frequency range 1 does not support the subcarrier spacing of {}.\n", to_string(config.common_scs));
      break;
    case 3:
      fmt::print("Frequency range 2 does not support the subcarrier spacing of {}.\n", to_string(config.common_scs));
      break;
    case 4:
      fmt::print("Invalid combination for band n{} and subcarrier spacing {}.\n",
                 fmt::underlying(band),
                 to_string(config.common_scs));
      break;
    case 5:
      fmt::print("Minimum supported bandwidth for n{} with SCS {} is {}MHz.\n",
                 fmt::underlying(band),
                 to_string(config.common_scs),
                 min_bw_mhz);
      break;
    case 6:
      fmt::print("Invalid DL ARFCN={} for band {}. Cause: {}.\n",
                 config.dl_f_ref_arfcn,
                 fmt::underlying(band),
                 dl_error);
      break;
    case 7:
      fmt::print("Invalid DL ARFCN={} for band {}. Cause: {}.\n",
                 config.dl_f_ref_arfcn,
                 fmt::underlying(band),
                 ul_error);
      break;
    case 8:
      fmt::print("Invalid DL ARFCN={}. Cause: Could not find a valid band.\n", config.dl_f_ref_arfcn);
      break;
    default:
      break;
  }
  return false;
}
#else
static bool validate_dl_ul_arfcn_and_band(const du_high_unit_base_cell_config& config)
{
  const nr_band band = config.band.value_or(band_helper::get_band_from_dl_arfcn(config.dl_f_ref_arfcn));

  // Check if the band is supported with given SCS or band.
  // NOTE: Band n46 would be compatible with the 10MHz BW, but there is no sync raster that falls within the band
  // limits. Also, the Coreset#0 width in RBs given in Table 13-4A, TS 38.213, is larger than the band itself, which is
  // odd. Therefore, we limit the band to minimum 20MHz BW.
  if (band == srsran::nr_band::n46 and config.channel_bw_mhz < bs_channel_bandwidth::MHz20) {
    fmt::print("Minimum supported bandwidth for n46 is 20MHz.\n");
    return false;
  }

  // Check if the subcarier spacing is valid for the frequency range.
  frequency_range fr = band_helper::get_freq_range(band);
  if ((fr == frequency_range::FR1) && (config.common_scs > subcarrier_spacing::kHz60)) {
    fmt::print("Frequency range 1 does not support the subcarrier spacing of {}.\n", to_string(config.common_scs));
    return false;
  }

  if ((fr == frequency_range::FR2) && (config.common_scs < subcarrier_spacing::kHz60)) {
    fmt::print("Frequency range 2 does not support the subcarrier spacing of {}.\n", to_string(config.common_scs));
    return false;
  }

  // Obtain the minimum bandwidth for the subcarrier and band combination.
  min_channel_bandwidth min_chan_bw = band_helper::get_min_channel_bw(band, config.common_scs);
  if (min_chan_bw == min_channel_bandwidth::invalid) {
    fmt::print("Invalid combination for band n{} and subcarrier spacing {}.\n",
               fmt::underlying(band),
               to_string(config.common_scs));
    return false;
  }

  // Check that the configured bandwidth is greater than or equal to the minimum bandwidth
  if (bs_channel_bandwidth_to_MHz(config.channel_bw_mhz) < min_channel_bandwidth_to_MHz(min_chan_bw)) {
    fmt::print("Minimum supported bandwidth for n{} with SCS {} is {}MHz.\n",
               fmt::underlying(band),
               to_string(config.common_scs),
               min_channel_bandwidth_to_MHz(min_chan_bw));
    return false;
  }

  // Check whether the DL-ARFCN and the UL-ARFCN are within the band and follow the Raster step.
  if (config.band.has_value()) {
    error_type<std::string> ret = band_helper::is_dl_arfcn_valid_given_band(
        *config.band, config.dl_f_ref_arfcn, config.common_scs, config.channel_bw_mhz);
    if (not ret.has_value()) {
      fmt::print(
          "Invalid DL ARFCN={} for band {}. Cause: {}.\n", config.dl_f_ref_arfcn, fmt::underlying(band), ret.error());
      return false;
    }
    // Check if also the corresponding UL ARFCN is valid.
    const uint32_t ul_arfcn = band_helper::get_ul_arfcn_from_dl_arfcn(config.dl_f_ref_arfcn, config.band.value());
    ret                     = band_helper::is_ul_arfcn_valid_given_band(*config.band, ul_arfcn, config.channel_bw_mhz);
    if (not ret.has_value()) {
      // NOTE: The message must say that it's the DL ARFCN that is invalid, as that is the parameters set by the user.
      fmt::print(
          "Invalid DL ARFCN={} for band {}. Cause: {}.\n", config.dl_f_ref_arfcn, fmt::underlying(band), ret.error());
      return false;
    }
  } else {
    if (band == nr_band::invalid) {
      fmt::print("Invalid DL ARFCN={}. Cause: Could not find a valid band.\n", config.dl_f_ref_arfcn);
      return false;
    }
  }

  return true;
}
#endif

#ifdef SRSRAN_USE_ZIG_APPS
static bool validate_cell_sib_config(const du_high_unit_base_cell_config& cell_cfg)
{
  const du_high_unit_sib_config& sib_cfg = cell_cfg.sib_cfg;
  std::vector<srsran_apps_zig_du_high_si_msg_params> messages(sib_cfg.si_sched_info.size());
  std::vector<uint8_t>                               sib_values;
  for (unsigned i = 0, e = sib_cfg.si_sched_info.size(); i != e; ++i) {
    const auto& si_msg = sib_cfg.si_sched_info[i];
    messages[i].si_period_rf         = si_msg.si_period_rf;
    messages[i].has_window_position  = si_msg.si_window_position.has_value() ? 1U : 0U;
    messages[i].window_position      = si_msg.si_window_position.value_or(0);
    messages[i].sib_mapping_offset   = static_cast<uint32_t>(sib_values.size());
    messages[i].nof_sib_mappings     = static_cast<uint32_t>(si_msg.sib_mapping_info.size());
    for (uint8_t sib : si_msg.sib_mapping_info) {
      sib_values.push_back(sib);
    }
  }

  srsran_apps_zig_du_high_sib_validate_params params{};
  params.slots_per_subframe = get_nof_slots_per_subframe(cell_cfg.common_scs);
  params.si_window_len_slots = sib_cfg.si_window_len_slots;
  params.has_ntn_cfg         = cell_cfg.ntn_cfg.has_value() ? 1U : 0U;
  params.messages            = messages.empty() ? nullptr : messages.data();
  params.nof_messages        = static_cast<uint32_t>(messages.size());
  params.sib_mappings        = sib_values.empty() ? nullptr : sib_values.data();
  params.nof_sib_mappings    = static_cast<uint32_t>(sib_values.size());

  srsran_apps_zig_du_high_sib_validate_result result{};
  if (srsran_apps_zig_validate_du_high_sib_config(&params, &result) != 0) {
    return true;
  }
  switch (result.code) {
    case 1:
      fmt::print("The SI message period (i.e., {} frames) is too small given the SI window length (i.e., {} slots). "
                 "Increase the SI period or decrease the SI window length.\n",
                 sib_cfg.si_sched_info[result.msg_index].si_period_rf,
                 sib_cfg.si_window_len_slots);
      return false;
    case 2:
      fmt::print("SIB19 cannot be included in the SI messages together with other SIBs.\n");
      return false;
    case 3:
      fmt::print("The SIB{} cannot be configured with SI-window position.\n", result.sib_value);
      return false;
    case 4:
      fmt::print("The SIB{} must be configured with SI-window position.\n", result.sib_value);
      return false;
    case 5:
      fmt::print("The SIB{} cannot be included more than once in the broadcast SI messages.\n", result.sib_value);
      return false;
    case 6:
      fmt::print("NTN-Config is present, but SIB19 scheduling information was not provided.\n");
      return false;
    case 7:
      fmt::print("The SI window position in the subsequent entry in SI scheduling information must have higher value "
                 "than in the previous entry ({}>{})",
                 result.prev_window,
                 result.cur_window);
      return false;
    default:
      return false;
  }
}
#else
static bool validate_cell_sib_config(const du_high_unit_base_cell_config& cell_cfg)
{
  // See TS 38.331, V17.0.0, \c type1-r17 in \c SIB-TypeInfo-v1700.
  static constexpr unsigned r17_min_sib_type = 15;

  const du_high_unit_sib_config& sib_cfg = cell_cfg.sib_cfg;

  // Compute how many slots it takes to transmit all SI messages in sequence.
  const unsigned all_si_msg_slots = sib_cfg.si_sched_info.size() * sib_cfg.si_window_len_slots;

  // If the SI period of any SI message is shorter than the number of slots required to transmit the SI messages, the
  // configuration is invalid.
  for (const auto& si_msg : sib_cfg.si_sched_info) {
    const unsigned si_period_slots =
        si_msg.si_period_rf * get_nof_slots_per_subframe(cell_cfg.common_scs) * NOF_SUBFRAMES_PER_FRAME;
    if (all_si_msg_slots > si_period_slots) {
      fmt::print("The SI message period (i.e., {} frames) is too small given the SI window length (i.e., {} slots). "
                 "Increase the SI period or decrease the SI window length.\n",
                 si_msg.si_period_rf,
                 sib_cfg.si_window_len_slots);
      return false;
    }

    // Check if SIB19 is included together with any other SIB, which is not allowed.
    const auto sib19_included = std::find(si_msg.sib_mapping_info.begin(),
                                          si_msg.sib_mapping_info.end(),
                                          static_cast<std::underlying_type_t<sib_type>>(sib_type::sib19));
    if (sib19_included != si_msg.sib_mapping_info.end() && si_msg.sib_mapping_info.size() > 1) {
      fmt::print("SIB19 cannot be included in the SI messages together with other SIBs.\n");
      return false;
    }
  }

  std::vector<uint8_t>  sibs_included;
  std::vector<unsigned> si_window_positions;
  for (const auto& si_msg : sib_cfg.si_sched_info) {
    for (const uint8_t sib_it : si_msg.sib_mapping_info) {
      // si-WindowPosition-r17 is part of release 17 specification only. See TS 38.331, V17.0.0, \c SchedulingInfo2-r17.
      if (sib_it < r17_min_sib_type and si_msg.si_window_position.has_value()) {
        fmt::print("The SIB{} cannot be configured with SI-window position.\n", sib_it);
        return false;
      } else if (sib_it >= r17_min_sib_type and !si_msg.si_window_position.has_value()) {
        fmt::print("The SIB{} must be configured with SI-window position.\n", sib_it);
        return false;
      }
      sibs_included.push_back(sib_it);
    }
    if (si_msg.si_window_position.has_value()) {
      si_window_positions.push_back(si_msg.si_window_position.value());
    }
  }
  std::sort(sibs_included.begin(), sibs_included.end());
  // Check if there are repeated SIBs in the SI messages.
  const auto duplicate_it = std::adjacent_find(sibs_included.begin(), sibs_included.end());
  if (duplicate_it != sibs_included.end()) {
    fmt::print("The SIB{} cannot be included more than once in the broadcast SI messages.\n", *duplicate_it);
    return false;
  }

  // If NTN-config present, check if SIB19 sched info is provided.
  const auto sib19_included = std::find(
      sibs_included.begin(), sibs_included.end(), static_cast<std::underlying_type_t<sib_type>>(sib_type::sib19));
  if (cell_cfg.ntn_cfg.has_value() and sib19_included == sibs_included.end()) {
    fmt::print("NTN-Config is present, but SIB19 scheduling information was not provided.\n");
    return false;
  }

  // Check whether SI window position when provided in SI scheduling information is in ascending order. See TS 38.331,
  // \c si-WindowPosition.
  for (unsigned i = 0; i + 1 < si_window_positions.size(); ++i) {
    if (si_window_positions[i] > si_window_positions[i + 1]) {
      fmt::print("The SI window position in the subsequent entry in SI scheduling information must have higher value "
                 "than in the previous entry ({}>{})",
                 si_window_positions[i],
                 si_window_positions[i + 1]);
      return false;
    }
  }

  return true;
}
#endif

#ifdef SRSRAN_USE_ZIG_APPS
static bool validate_cell_slicing_config(const du_high_unit_cell_slice_config& slice_cfg)
{
  srsran_apps_zig_du_high_slice_validate_params params{};
  params.sst                   = slice_cfg.sst;
  params.sd                    = slice_cfg.sd;
  params.min_prb_policy_ratio  = slice_cfg.sched_cfg.min_prb_policy_ratio;
  params.max_prb_policy_ratio  = slice_cfg.sched_cfg.max_prb_policy_ratio;
  params.ded_prb_policy_ratio  = slice_cfg.sched_cfg.ded_prb_policy_ratio;
  srsran_apps_zig_du_high_slice_validate_result result{};
  if (srsran_apps_zig_validate_du_high_slice_config(&params, &result) != 0) {
    return true;
  }
  if (result.code == 1) {
    fmt::print("Invalid parameters for slice sst={} sd={}: expected min_prb_policy_ratio <= max_prb_policy_ratio, but "
               "this was found instead ({}>{})\n",
               slice_cfg.sst,
               slice_cfg.sd,
               slice_cfg.sched_cfg.min_prb_policy_ratio,
               slice_cfg.sched_cfg.max_prb_policy_ratio);
  } else if (result.code == 2) {
    fmt::print("Invalid parameters for slice sst={} sd={}: expected ded_prb_policy_ratio <= min_prb_policy_ratio, but "
               "this was found instead ({}>{})\n",
               slice_cfg.sst,
               slice_cfg.sd,
               slice_cfg.sched_cfg.ded_prb_policy_ratio,
               slice_cfg.sched_cfg.min_prb_policy_ratio);
  }
  return false;
}
#else
static bool validate_cell_slicing_config(const du_high_unit_cell_slice_config& slice_cfg)
{
  const auto& slice_sched_cfg = slice_cfg.sched_cfg;

  if (slice_sched_cfg.min_prb_policy_ratio > slice_sched_cfg.max_prb_policy_ratio) {
    fmt::print("Invalid parameters for slice sst={} sd={}: expected min_prb_policy_ratio <= max_prb_policy_ratio, but "
               "this was found instead ({}>{})\n",
               slice_cfg.sst,
               slice_cfg.sd,
               slice_sched_cfg.min_prb_policy_ratio,
               slice_sched_cfg.max_prb_policy_ratio);
    return false;
  }

  if (slice_sched_cfg.ded_prb_policy_ratio > slice_sched_cfg.min_prb_policy_ratio) {
    fmt::print("Invalid parameters for slice sst={} sd={}: expected ded_prb_policy_ratio <= min_prb_policy_ratio, but "
               "this was found instead ({}>{})\n",
               slice_cfg.sst,
               slice_cfg.sd,
               slice_sched_cfg.ded_prb_policy_ratio,
               slice_sched_cfg.min_prb_policy_ratio);
    return false;
  }

  return true;
}

#endif

/// Validates the given cell application configuration. Returns true on success, otherwise false.
static bool validate_base_cell_unit_config(const du_high_unit_base_cell_config& config)
{
#ifdef SRSRAN_USE_ZIG_APPS
  srsran_apps_zig_du_high_base_cell_scalar_params scalar_params{};
  scalar_params.pci               = config.pci;
  scalar_params.nof_antennas_dl   = config.nof_antennas_dl;
  scalar_params.nof_antennas_ul   = config.nof_antennas_ul;
  scalar_params.common_scs        = static_cast<uint32_t>(config.common_scs);
  scalar_params.channel_bw_mhz    = bs_channel_bandwidth_to_MHz(config.channel_bw_mhz);
  srsran_apps_zig_du_high_base_cell_scalar_result scalar_result{};
  if (srsran_apps_zig_validate_du_high_base_cell_scalars(&scalar_params, &scalar_result) == 0) {
    switch (scalar_result.code) {
      case 1:
        fmt::print("Invalid PCI (i.e. {}). PCI ranges from 0 to {}.\n", config.pci, MAX_PCI);
        break;
      case 2:
        fmt::print("The number of DL antennas cannot be zero.\n");
        break;
      case 3:
        fmt::print("The number of UL antennas cannot be zero.\n");
        break;
      case 4:
        fmt::print("Maximum Channel BW with SCS common 15kHz is 50MHz.\n");
        break;
      case 5:
        fmt::print("Minimum supported Channel BW with SCS common 30kHz is 10MHz.\n");
        break;
      case 6:
        fmt::print("Maximum Channel BW with SCS common 30kHz is 100MHz.\n");
        break;
      case 7:
        fmt::print("Maximum Channel BW with SCS common 60kHz is 200MHz.\n");
        break;
      case 8:
        fmt::print("Maximum Channel BW with SCS common 120kHz is 400MHz.\n");
        break;
      default:
        break;
    }
    return false;
  }
#else
  if (config.pci >= INVALID_PCI) {
    fmt::print("Invalid PCI (i.e. {}). PCI ranges from 0 to {}.\n", config.pci, MAX_PCI);
    return false;
  }
  if (config.nof_antennas_dl == 0) {
    fmt::print("The number of DL antennas cannot be zero.\n");
    return false;
  }
  if (config.nof_antennas_ul == 0) {
    fmt::print("The number of UL antennas cannot be zero.\n");
    return false;
  }
  if (config.common_scs == srsran::subcarrier_spacing::kHz15 and
      config.channel_bw_mhz > srsran::bs_channel_bandwidth::MHz50) {
    fmt::print("Maximum Channel BW with SCS common 15kHz is 50MHz.\n");
    return false;
  }
  if (config.common_scs == srsran::subcarrier_spacing::kHz30 and
      config.channel_bw_mhz < srsran::bs_channel_bandwidth::MHz10) {
    fmt::print("Minimum supported Channel BW with SCS common 30kHz is 10MHz.\n");
    return false;
  }
  if (config.common_scs == srsran::subcarrier_spacing::kHz30 and
      config.channel_bw_mhz > srsran::bs_channel_bandwidth::MHz100) {
    fmt::print("Maximum Channel BW with SCS common 30kHz is 100MHz.\n");
    return false;
  }
  if (config.common_scs == srsran::subcarrier_spacing::kHz60 and
      config.channel_bw_mhz > srsran::bs_channel_bandwidth::MHz200) {
    fmt::print("Maximum Channel BW with SCS common 60kHz is 200MHz.\n");
    return false;
  }
  if (config.common_scs == srsran::subcarrier_spacing::kHz120 and
      config.channel_bw_mhz > srsran::bs_channel_bandwidth::MHz400) {
    fmt::print("Maximum Channel BW with SCS common 120kHz is 400MHz.\n");
    return false;
  }
#endif

  if (!validate_dl_ul_arfcn_and_band(config)) {
    return false;
  }

  const nr_band band    = config.band.value_or(band_helper::get_band_from_dl_arfcn(config.dl_f_ref_arfcn));
  const auto    ssb_scs = band_helper::get_most_suitable_ssb_scs(band, config.common_scs);
  if (ssb_scs != config.common_scs) {
    fmt::print("Common SCS {}kHz is not equal to SSB SCS {}kHz. Different SCS for common and SSB is not supported.\n",
               scs_to_khz(config.common_scs),
               scs_to_khz(ssb_scs));
    return false;
  }

  const unsigned nof_crbs =
      band_helper::get_n_rbs_from_bw(config.channel_bw_mhz, config.common_scs, band_helper::get_freq_range(band));

  const bool is_ntn_band = band_helper::is_ntn_band(band);
  if (!validate_pdsch_cell_unit_config(config.pdsch_cfg, nof_crbs, config.nof_antennas_dl, is_ntn_band)) {
    return false;
  }

  if (!validate_csi_cell_unit_config(config.csi_cfg, nof_crbs)) {
    return false;
  }

  if (!validate_pdcch_unit_config(config)) {
    return false;
  }

  if (!validate_pucch_cell_unit_config(config, config.common_scs, nof_crbs)) {
    return false;
  }

  if (!validate_srs_cell_unit_config(config.srs_cfg, config.common_scs, config.nof_antennas_ul)) {
    return false;
  }

  if (!validate_ul_common_unit_config(config.ul_common_cfg, nof_crbs)) {
    return false;
  }

  if (!validate_pusch_cell_unit_config(config.pusch_cfg, nof_crbs, config.pucch_cfg.min_k1, is_ntn_band)) {
    return false;
  }

  if (!validate_prach_cell_unit_config(config.prach_cfg, band, config.nof_antennas_ul)) {
    return false;
  }

  if (band_helper::get_duplex_mode(band) == duplex_mode::TDD and config.tdd_ul_dl_cfg.has_value() and
      !validate_tdd_ul_dl_unit_config(
          config.tdd_ul_dl_cfg.value(),
          config.common_scs,
          config.csi_cfg.csi_rs_enabled ? std::optional<unsigned>{config.pdsch_cfg.dmrs_add_pos} : std::nullopt)) {
    return false;
  }

  if (!validate_cell_sib_config(config)) {
    return false;
  }

  if ((config.rlm_cfg.resource_type == rlm_resource_type::csi_rs or
       config.rlm_cfg.resource_type == rlm_resource_type::ssb_and_csi_rs) and
      not config.csi_cfg.csi_rs_enabled) {
    fmt::print("CSI-RS based Radio Link Monitoring requires CSI-RS to be enabled.\n");
    return false;
  }

  for (const auto& slice_cfg : config.slice_cfg) {
    if (not validate_cell_slicing_config(slice_cfg)) {
      return false;
    }
  }

  return true;
}

static bool validate_cell_unit_config(const du_high_unit_cell_config& config)
{
  return validate_base_cell_unit_config(config.cell);
}

#ifdef SRSRAN_USE_ZIG_APPS
/// Validates the given list of cell application configuration. Returns true on success, otherwise false.
static bool validate_cells_unit_config(span<const du_high_unit_cell_config> config, const gnb_id_t& gnb_id)
{
  tac_t tac = config[0].cell.tac;
  for (const auto& cell : config) {
    if (!validate_cell_unit_config(cell)) {
      return false;
    }
    const auto band          = cell.cell.band.value_or(band_helper::get_band_from_dl_arfcn(cell.cell.dl_f_ref_arfcn));
    const bool is_unlicensed = band_helper::is_unlicensed_band(band);

    srsran_apps_zig_du_high_cell_common_params params{};
    params.tac_ref               = tac;
    params.tac                   = cell.cell.tac;
    params.has_sector_id         = cell.cell.sector_id.has_value() ? 1U : 0U;
    params.sector_id             = cell.cell.sector_id.value_or(0);
    params.gnb_id_id             = gnb_id.id;
    params.gnb_id_bit_length     = gnb_id.bit_length;
    params.ra_resp_window        = cell.cell.prach_cfg.ra_resp_window.value();
    params.common_scs            = static_cast<uint32_t>(cell.cell.common_scs);
    params.is_unlicensed         = is_unlicensed ? 1U : 0U;
    srsran_apps_zig_du_high_cell_common_result result{};
    if (srsran_apps_zig_validate_du_high_cell_common(&params, &result) != 0) {
      continue;
    }
    if (result.code == 1) {
      fmt::print("The TAC must be the same for all cells\n");
    } else if (result.code == 2) {
      fmt::print("Invalid Sector ID {}, for a gNB Id of {} bits\n", cell.cell.sector_id.value(), gnb_id.bit_length);
    } else if (result.code == 3) {
      fmt::print("RA Response Window ({}sl -> {}ms) must be smaller than {}ms in {} bands.\n",
                 cell.cell.prach_cfg.ra_resp_window,
                 result.ra_resp_window_ms,
                 result.max_ra_resp_window_ms,
                 is_unlicensed ? "unlicensed" : "licensed");
    }
    return false;
  }

  auto make_pair_params = [](const du_high_unit_cell_config& cell) {
    srsran_apps_zig_du_high_cell_pair_params p{};
    p.dl_f_ref_arfcn                  = cell.cell.dl_f_ref_arfcn;
    p.pci                             = cell.cell.pci;
    p.has_sector_id                   = cell.cell.sector_id.has_value() ? 1U : 0U;
    p.sector_id                       = cell.cell.sector_id.value_or(0);
    p.plmn                            = cell.cell.plmn.data();
    p.plmn_len                        = static_cast<uint32_t>(cell.cell.plmn.size());
    p.has_prach_frequency_start       = cell.cell.prach_cfg.prach_frequency_start.has_value() ? 1U : 0U;
    p.prach_frequency_start           = cell.cell.prach_cfg.prach_frequency_start.value_or(0);
    p.prach_root_sequence_index       = cell.cell.prach_cfg.prach_root_sequence_index;
    return p;
  };

  for (const auto* it = config.begin(); it != config.end(); ++it) {
    for (const auto* it2 = it + 1; it2 != config.end(); ++it2) {
      const auto& cell1 = *it;
      const auto& cell2 = *it2;
      auto        a     = make_pair_params(cell1);
      auto        b     = make_pair_params(cell2);
      srsran_apps_zig_du_high_cell_pair_result result{};
      if (srsran_apps_zig_validate_du_high_cell_pair(&a, &b, &result) == 0) {
        return false;
      }
      if ((result.warning_flags & 1U) != 0) {
        fmt::print("Warning: two cells with the same DL ARFCN (i.e., {}) have the same PCI (i.e., {}).\n",
                   cell1.cell.dl_f_ref_arfcn,
                   cell1.cell.pci);
      }
      if ((result.error_flags & 2U) != 0) {
        fmt::print("Error: two cells with the same PLMN (i.e., {}) and cell ID (i.e., {})\n",
                   cell1.cell.plmn,
                   cell1.cell.sector_id);
        return false;
      }
      if ((result.warning_flags & 4U) != 0) {
        fmt::print("Warning: cells with PCI {} and {} with the same DL ARFCN (i.e., {}) have the same PRACH root "
                   "sequence index (i.e., {}).\n",
                   cell1.cell.pci,
                   cell2.cell.pci,
                   cell1.cell.dl_f_ref_arfcn,
                   cell1.cell.prach_cfg.prach_root_sequence_index);
      }
    }
  }

  return true;
}
#else
/// Validates the given list of cell application configuration. Returns true on success, otherwise false.
static bool validate_cells_unit_config(span<const du_high_unit_cell_config> config, const gnb_id_t& gnb_id)
{
  tac_t tac = config[0].cell.tac;
  for (const auto& cell : config) {
    if (!validate_cell_unit_config(cell)) {
      return false;
    }
    if (cell.cell.tac != tac) {
      fmt::print("The TAC must be the same for all cells\n");
      return false;
    }

    if (cell.cell.sector_id.has_value() and
        not nr_cell_identity::create(gnb_id, cell.cell.sector_id.value()).has_value()) {
      fmt::print("Invalid Sector ID {}, for a gNB Id of {} bits\n", cell.cell.sector_id.value(), gnb_id.bit_length);
      return false;
    }
    const auto band          = cell.cell.band.value_or(band_helper::get_band_from_dl_arfcn(cell.cell.dl_f_ref_arfcn));
    bool       is_unlicensed = band_helper::is_unlicensed_band(band);
    // Check if the RA Response Window (in ms) is within the limits for licensed and unlicensed bands.
    unsigned max_ra_resp_window = is_unlicensed ? 40 : 10;
    unsigned ra_resp_window_ms =
        cell.cell.prach_cfg.ra_resp_window.value() >> to_numerology_value(cell.cell.common_scs);
    if (ra_resp_window_ms > max_ra_resp_window) {
      fmt::print("RA Response Window ({}sl -> {}ms) must be smaller than {}ms in {} bands.\n",
                 cell.cell.prach_cfg.ra_resp_window,
                 ra_resp_window_ms,
                 max_ra_resp_window,
                 is_unlicensed ? "unlicensed" : "licensed");
      return false;
    }
  }

  // Checks parameter collisions between cells that can lead to problems.
  for (const auto* it = config.begin(); it != config.end(); ++it) {
    for (const auto* it2 = it + 1; it2 != config.end(); ++it2) {
      const auto& cell1 = *it;
      const auto& cell2 = *it2;

      // Check if both cells are on the same frequency.
      if (cell1.cell.dl_f_ref_arfcn == cell2.cell.dl_f_ref_arfcn) {
        // Two cells on the same frequency should not have the same physical cell identifier.
        if (cell1.cell.pci == cell2.cell.pci) {
          fmt::print("Warning: two cells with the same DL ARFCN (i.e., {}) have the same PCI (i.e., {}).\n",
                     cell1.cell.dl_f_ref_arfcn,
                     cell1.cell.pci);
        }
        if (cell1.cell.sector_id.has_value() and cell1.cell.sector_id == cell2.cell.sector_id and
            cell1.cell.plmn == cell2.cell.plmn) {
          fmt::print("Error: two cells with the same PLMN (i.e., {}) and cell ID (i.e., {})\n",
                     cell1.cell.plmn,
                     cell1.cell.sector_id);
          return false;
        }

        // Two cells on the same frequency should not share the same PRACH root sequence index.
        if ((cell1.cell.prach_cfg.prach_frequency_start == cell2.cell.prach_cfg.prach_frequency_start) &&
            (cell1.cell.prach_cfg.prach_root_sequence_index == cell2.cell.prach_cfg.prach_root_sequence_index)) {
          fmt::print("Warning: cells with PCI {} and {} with the same DL ARFCN (i.e., {}) have the same PRACH root "
                     "sequence index (i.e., {}).\n",
                     cell1.cell.pci,
                     cell2.cell.pci,
                     cell1.cell.dl_f_ref_arfcn,
                     cell1.cell.prach_cfg.prach_root_sequence_index);
        }
      }
    }
  }

  return true;
}
#endif

#ifdef SRSRAN_USE_ZIG_APPS
static bool validate_test_mode_unit_config(const du_high_unit_config& config)
{
  srsran_apps_zig_du_high_test_mode_validate_params params{};
  params.ri                      = config.test_mode_cfg.test_ue.ri;
  params.i_1_3                   = config.test_mode_cfg.test_ue.i_1_3;
  params.i_2                     = config.test_mode_cfg.test_ue.i_2;
  params.dci_format_0_1_and_1_1  =
      config.cells_cfg.front().cell.pdcch_cfg.dedicated.dci_format_0_1_and_1_1 ? 1U : 0U;
  params.nof_antennas_dl         = config.cells_cfg.front().cell.nof_antennas_dl;

  srsran_apps_zig_du_high_test_mode_validate_result result{};
  if (srsran_apps_zig_validate_du_high_test_mode_config(&params, &result) != 0) {
    if ((result.warning_flags & 1U) != 0) {
      fmt::print("For test mode with 4 antennas, i_1_3 can only be set for RI=2\n");
    }
    if ((result.warning_flags & 2U) != 0) {
      fmt::print("For test mode with 4 antennas, i_2 can only be higher than 1 for RI=1\n");
    }
    return true;
  }
  if (result.code == 1) {
    fmt::print("For test mode, RI shall not be set if UE is configured to use DCI format 1_0\n");
  } else if (result.code == 2) {
    fmt::print("For test mode, RI cannot be higher than the number of DL antenna ports ({} > {})\n",
               config.test_mode_cfg.test_ue.ri,
               config.cells_cfg.front().cell.nof_antennas_dl);
  }
  return false;
}
#else
static bool validate_test_mode_unit_config(const du_high_unit_config& config)
{
  if ((config.test_mode_cfg.test_ue.ri > 1) and
      not config.cells_cfg.front().cell.pdcch_cfg.dedicated.dci_format_0_1_and_1_1) {
    fmt::print("For test mode, RI shall not be set if UE is configured to use DCI format 1_0\n");
    return false;
  }
  if (config.test_mode_cfg.test_ue.ri > config.cells_cfg.front().cell.nof_antennas_dl) {
    fmt::print("For test mode, RI cannot be higher than the number of DL antenna ports ({} > {})\n",
               config.test_mode_cfg.test_ue.ri,
               config.cells_cfg.front().cell.nof_antennas_dl);
    return false;
  }

  if (config.test_mode_cfg.test_ue.ri != 2 and config.test_mode_cfg.test_ue.i_1_3 != 0) {
    fmt::print("For test mode with 4 antennas, i_1_3 can only be set for RI=2\n");
  }

  if (config.test_mode_cfg.test_ue.ri != 1 and config.test_mode_cfg.test_ue.i_2 > 1) {
    fmt::print("For test mode with 4 antennas, i_2 can only be higher than 1 for RI=1\n");
  }

  return true;
}

#endif

#ifdef SRSRAN_USE_ZIG_APPS
/// Validates the given QoS configuration. Returns true on success, otherwise false.
static bool validate_qos_config(span<const du_high_unit_qos_config> config)
{
  std::vector<srsran_apps_zig_du_high_qos_params> qos(config.size());
  for (unsigned i = 0, e = config.size(); i != e; ++i) {
    const auto& rlc = config[i].rlc;
    qos[i].five_qi                = five_qi_to_uint(config[i].five_qi);
    qos[i].rlc_mode              = rlc.mode.data();
    qos[i].rlc_mode_len          = static_cast<uint32_t>(rlc.mode.size());
    qos[i].rlc_um.tx_sn_field_length  = rlc.um.tx.sn_field_length;
    qos[i].rlc_um.tx_queue_size       = rlc.um.tx.queue_size;
    qos[i].rlc_um.rx_sn_field_length  = rlc.um.rx.sn_field_length;
    qos[i].rlc_um.rx_t_reassembly     = rlc.um.rx.t_reassembly;
    qos[i].rlc_am.tx_sn_field_length  = rlc.am.tx.sn_field_length;
    qos[i].rlc_am.tx_t_poll_retx      = rlc.am.tx.t_poll_retx;
    qos[i].rlc_am.tx_max_retx_thresh  = rlc.am.tx.max_retx_thresh;
    qos[i].rlc_am.tx_poll_pdu         = rlc.am.tx.poll_pdu;
    qos[i].rlc_am.tx_poll_byte        = rlc.am.tx.poll_byte;
    qos[i].rlc_am.tx_queue_size       = rlc.am.tx.queue_size;
    qos[i].rlc_am.tx_queue_size_bytes = rlc.am.tx.queue_size_bytes;
    qos[i].rlc_am.rx_sn_field_length  = rlc.am.rx.sn_field_length;
    qos[i].rlc_am.rx_t_reassembly     = rlc.am.rx.t_reassembly;
    qos[i].rlc_am.rx_t_status_prohibit = rlc.am.rx.t_status_prohibit;
    qos[i].rlc_am.rx_max_sn_per_status = rlc.am.rx.max_sn_per_status;
  }

  srsran_apps_zig_du_high_qos_validate_params params{};
  params.qos     = qos.empty() ? nullptr : qos.data();
  params.nof_qos = static_cast<uint32_t>(qos.size());
  srsran_apps_zig_du_high_qos_validate_result result{};
  if (srsran_apps_zig_validate_du_high_qos_config(&params, &result) != 0) {
    return true;
  }
  if (result.qos_index >= config.size()) {
    return false;
  }
  const auto& qos_cfg = config[result.qos_index];
  if (result.code == 1) {
    fmt::print("RLC mode is neither \"am\" or \"um-bidir\". {} mode={}\n", qos_cfg.five_qi, qos_cfg.rlc.mode);
    return false;
  }
  if (result.code >= 2 && result.code <= 12) {
    print_du_high_rlc_am_error(result.code, qos_cfg.five_qi, qos_cfg.rlc.am);
    fmt::print("RLC AM config is invalid. {}\n", qos_cfg.five_qi);
    return false;
  }
  if (result.code >= 13 && result.code <= 16) {
    print_du_high_rlc_um_error(result.code, qos_cfg.five_qi, qos_cfg.rlc.um);
    fmt::print("RLC UM config is invalid. {}\n", qos_cfg.five_qi);
    return false;
  }
  return false;
}
#else
template <typename id_type>
static bool validate_rlc_am_appconfig(id_type id, const du_high_unit_rlc_am_config& config)
{
  // Validate TX.

  rlc_am_sn_size tmp_sn_size;
  if (!from_number(tmp_sn_size, config.tx.sn_field_length)) {
    fmt::print("RLC AM TX SN length is neither 12 or 18 bits. {} sn_size={}\n", id, config.tx.sn_field_length);
    return false;
  }

  rlc_t_poll_retransmit tmp_t_poll_retransmit;
  if (!rlc_t_poll_retransmit_from_int(tmp_t_poll_retransmit, config.tx.t_poll_retx)) {
    fmt::print("Invalid RLC AM TX t-PollRetransmission. {} t_poll_retx={}\n", id, config.tx.t_poll_retx);
    fmt::print(" Valid values are: ms5, ms10, ms15, ms20, ms25, ms30, ms35,"
               " ms40, ms45, ms50, ms55, ms60, ms65, ms70, ms75, ms80, ms85,"
               " ms90, ms95, ms100, ms105, ms110, ms115, ms120, ms125, ms130,"
               " ms135, ms140, ms145, ms150, ms155, ms160, ms165, ms170, ms175,"
               " ms180, ms185, ms190, ms195, ms200, ms205, ms210, ms215, ms220,"
               " ms225, ms230, ms235, ms240, ms245, ms250, ms300, ms350, ms400,"
               " ms450, ms500, ms800, ms1000, ms2000, ms4000\n");
    return false;
  }

  rlc_max_retx_threshold tmp_max_retx_threshold;
  if (!rlc_max_retx_threshold_from_int(tmp_max_retx_threshold, config.tx.max_retx_thresh)) {
    fmt::print("Invalid RLC AM TX max retx threshold. {} max_retx_threshold={}\n", id, config.tx.max_retx_thresh);
    fmt::print(" Valid values are: t1, t2, t3, t4, t6, t8, t16, t32\n");
    return false;
  }

  rlc_poll_pdu tmp_poll_pdu;
  if (!rlc_poll_pdu_from_int(tmp_poll_pdu, config.tx.poll_pdu)) {
    fmt::print("Invalid RLC AM TX PollPDU. {} poll_pdu={}\n", id, config.tx.poll_pdu);
    fmt::print(" Valid values are:"
               "p4, p8, p16, p32, p64, p128, p256, p512, p1024, p2048,"
               " p4096, p6144, p8192, p12288, p16384,p20480,"
               " p24576, p28672, p32768, p40960, p49152, p57344, p65536\n");
    return false;
  }

  rlc_poll_kilo_bytes tmp_poll_bytes;
  if (!rlc_poll_kilo_bytes_from_int(tmp_poll_bytes, config.tx.poll_byte)) {
    fmt::print("Invalid RLC AM TX PollBytes. {} poll_bytes={}\n", id, config.tx.poll_byte);
    fmt::print(" Valid values are (in KBytes):"
               " kB1, kB2, kB5, kB8, kB10, kB15, kB25, kB50, kB75,"
               " kB100, kB125, kB250, kB375, kB500, kB750, kB1000,"
               " kB1250, kB1500, kB2000, kB3000, kB4000, kB4500,"
               " kB5000, kB5500, kB6000, kB6500, kB7000, kB7500,"
               " mB8, mB9, mB10, mB11, mB12, mB13, mB14, mB15,"
               " mB16, mB17, mB18, mB20, mB25, mB30, mB40, infinity\n");
    return false;
  }

  if (config.tx.queue_size == 0) {
    fmt::print("RLC AM TX queue size cannot be 0. {}\n", id);
    return false;
  }
  if (config.tx.queue_size_bytes == 0) {
    fmt::print("RLC AM TX queue size bytes cannot be 0. {}\n", id);
    return false;
  }

  // Validate RX.

  if (!from_number(tmp_sn_size, config.rx.sn_field_length)) {
    fmt::print("RLC AM RX SN length is neither 12 or 18 bits. {} sn_size={}\n", id, config.rx.sn_field_length);
    return false;
  }

  rlc_t_reassembly tmp_t_reassembly;
  if (!rlc_t_reassembly_from_int(tmp_t_reassembly, config.rx.t_reassembly)) {
    fmt::print("RLC AM RX t-Reassembly is invalid. {} t_reassembly={}\n", id, config.rx.t_reassembly);
    fmt::print("Valid values are:"
               " ms40, ms45, ms50, ms55, ms60, ms65, ms70,"
               " ms75, ms80, ms85, ms90, ms95, ms100, ms110,"
               " ms120, ms130, ms140, ms150, ms160, ms170,"
               " ms180, ms190, ms200\n");
    return false;
  }

  rlc_t_status_prohibit tmp_t_status_prohibit;
  if (!rlc_t_status_prohibit_from_int(tmp_t_status_prohibit, config.rx.t_status_prohibit)) {
    fmt::print("RLC AM RX t-statusProhibit is invalid. {} t_status_prohibit={}\n", id, config.rx.t_status_prohibit);
    fmt::print("Valid values are:"
               "ms0, ms5, ms10, ms15, ms20, ms25, ms30, ms35,"
               "ms40, ms45, ms50, ms55, ms60, ms65, ms70,"
               "ms75, ms80, ms85, ms90, ms95, ms100, ms105,"
               "ms110, ms115, ms120, ms125, ms130, ms135,"
               "ms140, ms145, ms150, ms155, ms160, ms165,"
               "ms170, ms175, ms180, ms185, ms190, ms195,"
               "ms200, ms205, ms210, ms215, ms220, ms225,"
               "ms230, ms235, ms240, ms245, ms250, ms300,"
               "ms350, ms400, ms450, ms500, ms800, ms1000,"
               "ms1200, ms1600, ms2000, ms2400\n");
    return false;
  }

  if (config.rx.max_sn_per_status >= window_size(config.rx.sn_field_length)) {
    fmt::print("RLC AM RX max_sn_per_status={} exceeds window_size={}. sn_size={}\n",
               config.rx.max_sn_per_status,
               window_size(config.rx.sn_field_length),
               config.rx.sn_field_length);
    return false;
  }

  return true;
}

static bool validate_rlc_um_appconfig(five_qi_t five_qi, const du_high_unit_rlc_um_config& config)
{
  // Validate TX.

  rlc_um_sn_size tmp_sn_size;
  if (!from_number(tmp_sn_size, config.tx.sn_field_length)) {
    fmt::print("RLC UM TX SN length is neither 6 or 12 bits. {} sn_size={}\n", five_qi, config.tx.sn_field_length);
    return false;
  }

  if (config.tx.queue_size == 0) {
    fmt::print("RLC TX queue size cannot be 0. {}\n", five_qi);
    return false;
  }

  // Validate RX.

  if (!from_number(tmp_sn_size, config.rx.sn_field_length)) {
    fmt::print("RLC TX queue size cannot be 0. {}\n", five_qi);
    return false;
  }

  rlc_t_reassembly tmp_t_reassembly;
  if (!rlc_t_reassembly_from_int(tmp_t_reassembly, config.rx.t_reassembly)) {
    fmt::print("RLC UM RX t-Reassembly is invalid. {} t_reassembly={}\n", five_qi, config.rx.t_reassembly);
    fmt::print("Valid values are:"
               " ms40, ms45, ms50, ms55, ms60, ms65, ms70,"
               " ms75, ms80, ms85, ms90, ms95, ms100, ms110,"
               " ms120, ms130, ms140, ms150, ms160, ms170,"
               " ms180, ms190, ms200\n");
    return false;
  }
  return true;
}

static bool validate_rlc_unit_config(five_qi_t five_qi, const du_high_unit_rlc_config& config)
{
  // Check mode.
  if (config.mode != "am" && config.mode != "um-bidir") {
    fmt::print("RLC mode is neither \"am\" or \"um-bidir\". {} mode={}\n", five_qi, config.mode);
    return false;
  }

  // Check AM.
  if (config.mode == "am" && !validate_rlc_am_appconfig(five_qi, config.am)) {
    fmt::print("RLC AM config is invalid. {}\n", five_qi);
    return false;
  }

  // Check UM.
  if (config.mode == "um-bidir" && !validate_rlc_um_appconfig(five_qi, config.um)) {
    fmt::print("RLC UM config is invalid. {}\n", five_qi);
    return false;
  }
  return true;
}

/// Validates the given QoS configuration. Returns true on success, otherwise false.
static bool validate_qos_config(span<const du_high_unit_qos_config> config)
{
  for (const auto& qos : config) {
    if (!validate_rlc_unit_config(qos.five_qi, qos.rlc)) {
      return false;
    }
  }
  return true;
}

#endif

bool srsran::validate_du_high_config(const du_high_unit_config& config)
{
  if (!validate_cells_unit_config(config.cells_cfg, config.gnb_id)) {
    return false;
  }

  if (!validate_srb_unit_config(config.srb_cfg)) {
    return false;
  }

  if (!validate_test_mode_unit_config(config)) {
    return false;
  }

  if (!validate_qos_config(config.qos_cfg)) {
    return false;
  }

  if (!validate_pcap_configs(config)) {
    return false;
  }

  return true;
}
