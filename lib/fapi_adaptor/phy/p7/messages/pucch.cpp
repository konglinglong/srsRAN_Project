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

#include "pucch.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

using namespace srsran;
using namespace fapi_adaptor;

#ifndef SRSRAN_USE_ZIG_FAPI
static void fill_format0_parameters(pucch_processor::format0_configuration& config,
                                    const fapi::ul_pucch_pdu&               fapi_pdu,
                                    slot_point                              slot,
                                    uint16_t                                num_rx_ant)
{
  config.slot         = slot;
  config.bwp_size_rb  = fapi_pdu.bwp_size;
  config.bwp_start_rb = fapi_pdu.bwp_start;
  config.cp           = fapi_pdu.cp;
  config.starting_prb = fapi_pdu.prb_start;
  if (fapi_pdu.intra_slot_frequency_hopping) {
    config.second_hop_prb.emplace(fapi_pdu.second_hop_prb);
  }

  config.n_id           = fapi_pdu.nid_pucch_hopping;
  config.nof_harq_ack   = fapi_pdu.bit_len_harq;
  config.sr_opportunity = fapi_pdu.sr_bit_len == 1U;

  // Fill the antenna port indices starting from 0.
  config.ports.resize(num_rx_ant);
  std::iota(config.ports.begin(), config.ports.end(), 0);

  config.initial_cyclic_shift = fapi_pdu.initial_cyclic_shift;
  config.nof_symbols          = fapi_pdu.nr_of_symbols;
  config.start_symbol_index   = fapi_pdu.start_symbol_index;

  // Fill PUCCH context for logging.
  config.context = pucch_context(fapi_pdu.rnti);
}

static void fill_format1_parameters(pucch_processor::format1_configuration& config,
                                    const fapi::ul_pucch_pdu&               fapi_pdu,
                                    slot_point                              slot,
                                    uint16_t                                num_rx_ant)
{
  config.slot         = slot;
  config.bwp_size_rb  = fapi_pdu.bwp_size;
  config.bwp_start_rb = fapi_pdu.bwp_start;
  config.cp           = fapi_pdu.cp;
  config.starting_prb = fapi_pdu.prb_start;
  if (fapi_pdu.intra_slot_frequency_hopping) {
    config.second_hop_prb.emplace(fapi_pdu.second_hop_prb);
  }

  config.n_id         = fapi_pdu.nid_pucch_hopping;
  config.nof_harq_ack = fapi_pdu.bit_len_harq;

  // Fill the antenna port indices starting from 0.
  config.ports.resize(num_rx_ant);
  std::iota(config.ports.begin(), config.ports.end(), 0);

  config.initial_cyclic_shift = fapi_pdu.initial_cyclic_shift;
  config.nof_symbols          = fapi_pdu.nr_of_symbols;
  config.start_symbol_index   = fapi_pdu.start_symbol_index;
  config.time_domain_occ      = fapi_pdu.time_domain_occ_index;

  // Fill PUCCH context for logging.
  config.context = pucch_context(fapi_pdu.rnti);
}

static void fill_format2_parameters(pucch_processor::format2_configuration& config,
                                    const fapi::ul_pucch_pdu&               fapi_pdu,
                                    slot_point                              slot,
                                    uint16_t                                num_rx_ant)
{
  config.slot         = slot;
  config.cp           = fapi_pdu.cp;
  config.bwp_size_rb  = fapi_pdu.bwp_size;
  config.bwp_start_rb = fapi_pdu.bwp_start;
  config.starting_prb = fapi_pdu.prb_start;
  if (fapi_pdu.intra_slot_frequency_hopping) {
    config.second_hop_prb.emplace(fapi_pdu.second_hop_prb);
  }
  config.nof_prb            = fapi_pdu.prb_size;
  config.start_symbol_index = fapi_pdu.start_symbol_index;
  config.nof_symbols        = fapi_pdu.nr_of_symbols;

  config.rnti   = to_value(fapi_pdu.rnti);
  config.n_id   = fapi_pdu.nid_pucch_scrambling;
  config.n_id_0 = fapi_pdu.nid0_pucch_dmrs_scrambling;

  config.nof_harq_ack  = fapi_pdu.bit_len_harq;
  config.nof_sr        = fapi_pdu.sr_bit_len;
  config.nof_csi_part1 = fapi_pdu.csi_part1_bit_length;
  // CSI Part 2 disabled.
  config.nof_csi_part2 = 0;

  // Fill PUCCH context for logging.
  config.context = pucch_context(fapi_pdu.rnti);

  // Fill the antenna port indices starting from 0.
  config.ports.resize(num_rx_ant);
  std::iota(config.ports.begin(), config.ports.end(), 0);
}

static void fill_format3_parameters(pucch_processor::format3_configuration& config,
                                    const fapi::ul_pucch_pdu&               fapi_pdu,
                                    slot_point                              slot,
                                    uint16_t                                num_rx_ant)
{
  config.slot         = slot;
  config.cp           = fapi_pdu.cp;
  config.bwp_size_rb  = fapi_pdu.bwp_size;
  config.bwp_start_rb = fapi_pdu.bwp_start;
  config.starting_prb = fapi_pdu.prb_start;
  if (fapi_pdu.intra_slot_frequency_hopping) {
    config.second_hop_prb.emplace(fapi_pdu.second_hop_prb);
  }
  config.nof_prb            = fapi_pdu.prb_size;
  config.start_symbol_index = fapi_pdu.start_symbol_index;
  config.nof_symbols        = fapi_pdu.nr_of_symbols;

  config.rnti            = to_value(fapi_pdu.rnti);
  config.n_id_hopping    = fapi_pdu.nid_pucch_hopping;
  config.n_id_scrambling = fapi_pdu.nid_pucch_scrambling;

  config.nof_harq_ack  = fapi_pdu.bit_len_harq;
  config.nof_sr        = fapi_pdu.sr_bit_len;
  config.nof_csi_part1 = fapi_pdu.csi_part1_bit_length;
  // CSI Part 2 disabled.
  config.nof_csi_part2 = 0;

  config.additional_dmrs = fapi_pdu.add_dmrs_flag;
  config.pi2_bpsk        = fapi_pdu.pi2_bpsk;

  // Fill PUCCH context for logging.
  config.context = pucch_context(fapi_pdu.rnti);

  // Fill the antenna port indices starting from 0.
  config.ports.resize(num_rx_ant);
  std::iota(config.ports.begin(), config.ports.end(), 0);
}

static void fill_format4_parameters(pucch_processor::format4_configuration& config,
                                    const fapi::ul_pucch_pdu&               fapi_pdu,
                                    slot_point                              slot,
                                    uint16_t                                num_rx_ant)
{
  config.slot         = slot;
  config.cp           = fapi_pdu.cp;
  config.bwp_size_rb  = fapi_pdu.bwp_size;
  config.bwp_start_rb = fapi_pdu.bwp_start;
  config.starting_prb = fapi_pdu.prb_start;
  if (fapi_pdu.intra_slot_frequency_hopping) {
    config.second_hop_prb.emplace(fapi_pdu.second_hop_prb);
  }
  config.start_symbol_index = fapi_pdu.start_symbol_index;
  config.nof_symbols        = fapi_pdu.nr_of_symbols;

  config.rnti            = to_value(fapi_pdu.rnti);
  config.n_id_hopping    = fapi_pdu.nid_pucch_hopping;
  config.n_id_scrambling = fapi_pdu.nid_pucch_scrambling;

  config.nof_harq_ack  = fapi_pdu.bit_len_harq;
  config.nof_sr        = fapi_pdu.sr_bit_len;
  config.nof_csi_part1 = fapi_pdu.csi_part1_bit_length;
  // CSI Part 2 disabled.
  config.nof_csi_part2 = 0;

  config.additional_dmrs = fapi_pdu.add_dmrs_flag;
  config.pi2_bpsk        = fapi_pdu.pi2_bpsk;
  config.occ_index       = fapi_pdu.pre_dft_occ_idx;
  config.occ_length      = fapi_pdu.pre_dft_occ_len;

  // Fill PUCCH context for logging.
  config.context = pucch_context(fapi_pdu.rnti);

  // Fill the antenna port indices starting from 0.
  config.ports.resize(num_rx_ant);
  std::iota(config.ports.begin(), config.ports.end(), 0);
}

/// Fills the context for Format 0 and Format 1.
static void fill_pucch_format_0_1_context(ul_pucch_context& context, const fapi::ul_pucch_pdu& fapi_pdu)
{
  ul_pucch_f0_f1_context& ctx = context.context_f0_f1.emplace();
  ctx.is_sr_opportunity       = fapi_pdu.sr_bit_len == 1U;
}

#endif

void srsran::fapi_adaptor::convert_pucch_fapi_to_phy(uplink_pdu_slot_repository::pucch_pdu& pdu,
                                                     const fapi::ul_pucch_pdu&              fapi_pdu,
                                                     uint16_t                               sfn,
                                                     uint16_t                               slot,
                                                     uint16_t                               num_rx_ant)
{
#ifdef SRSRAN_USE_ZIG_FAPI
  srsran_fapi_zig_pucch_phy_config in{};
  in.sfn = sfn;
  in.slot = slot;
  in.scs = static_cast<uint32_t>(fapi_pdu.scs);
  in.rnti = to_value(fapi_pdu.rnti);
  in.bwp_size = fapi_pdu.bwp_size;
  in.bwp_start = fapi_pdu.bwp_start;
  in.cp = static_cast<uint32_t>(fapi_pdu.cp);
  in.format_type = static_cast<uint32_t>(fapi_pdu.format_type);
  in.prb_start = fapi_pdu.prb_start;
  in.prb_size = fapi_pdu.prb_size;
  in.start_symbol_index = fapi_pdu.start_symbol_index;
  in.nr_of_symbols = fapi_pdu.nr_of_symbols;
  in.intra_slot_frequency_hopping = fapi_pdu.intra_slot_frequency_hopping ? 1U : 0U;
  in.second_hop_prb = fapi_pdu.second_hop_prb;
  in.nid_pucch_hopping = fapi_pdu.nid_pucch_hopping;
  in.initial_cyclic_shift = fapi_pdu.initial_cyclic_shift;
  in.nid_pucch_scrambling = fapi_pdu.nid_pucch_scrambling;
  in.time_domain_occ_index = fapi_pdu.time_domain_occ_index;
  in.nid0_pucch_dmrs_scrambling = fapi_pdu.nid0_pucch_dmrs_scrambling;
  in.sr_bit_len = fapi_pdu.sr_bit_len;
  in.bit_len_harq = fapi_pdu.bit_len_harq;
  in.csi_part1_bit_length = fapi_pdu.csi_part1_bit_length;
  in.add_dmrs_flag = fapi_pdu.add_dmrs_flag ? 1U : 0U;
  in.pi2_bpsk = fapi_pdu.pi2_bpsk ? 1U : 0U;
  in.pre_dft_occ_idx = fapi_pdu.pre_dft_occ_idx;
  in.pre_dft_occ_len = fapi_pdu.pre_dft_occ_len;
  srsran_fapi_zig_pucch_phy_config out{};
  srsran_fapi_zig_convert_pucch_fapi_to_phy(&in, &out);

  ul_pucch_context& context = pdu.context;
  context.slot = slot_point(fapi_pdu.scs, sfn, slot);
  context.rnti = fapi_pdu.rnti;
  context.format = static_cast<pucch_format>(out.out_format);
  if (out.out_context_has_f0_f1 != 0) {
    ul_pucch_f0_f1_context& ctx = context.context_f0_f1.emplace();
    ctx.is_sr_opportunity = (out.out_sr_opportunity != 0);
  }
  const slot_point slot_pt(fapi_pdu.scs, sfn, slot);

  switch (context.format) {
    case pucch_format::FORMAT_0: {
      auto& config = pdu.config.emplace<pucch_processor::format0_configuration>();
      config.slot = slot_pt;
      config.bwp_size_rb = fapi_pdu.bwp_size;
      config.bwp_start_rb = fapi_pdu.bwp_start;
      config.cp = fapi_pdu.cp;
      config.starting_prb = fapi_pdu.prb_start;
      if (out.out_second_hop_present != 0) {
        config.second_hop_prb.emplace(out.out_second_hop_prb);
      }
      config.n_id = out.out_n_id;
      config.nof_harq_ack = out.out_nof_harq_ack;
      config.sr_opportunity = (out.out_sr_opportunity != 0);
      config.ports.resize(num_rx_ant);
      std::iota(config.ports.begin(), config.ports.end(), 0);
      config.initial_cyclic_shift = out.out_initial_cyclic_shift;
      config.nof_symbols = out.out_nof_symbols;
      config.start_symbol_index = out.out_start_symbol_index;
      config.context = pucch_context(fapi_pdu.rnti);
    } break;
    case pucch_format::FORMAT_1: {
      auto& config = pdu.config.emplace<pucch_processor::format1_configuration>();
      config.slot = slot_pt;
      config.bwp_size_rb = fapi_pdu.bwp_size;
      config.bwp_start_rb = fapi_pdu.bwp_start;
      config.cp = fapi_pdu.cp;
      config.starting_prb = fapi_pdu.prb_start;
      if (out.out_second_hop_present != 0) {
        config.second_hop_prb.emplace(out.out_second_hop_prb);
      }
      config.n_id = out.out_n_id;
      config.nof_harq_ack = out.out_nof_harq_ack;
      config.ports.resize(num_rx_ant);
      std::iota(config.ports.begin(), config.ports.end(), 0);
      config.initial_cyclic_shift = out.out_initial_cyclic_shift;
      config.nof_symbols = out.out_nof_symbols;
      config.start_symbol_index = out.out_start_symbol_index;
      config.time_domain_occ = out.out_time_domain_occ;
      config.context = pucch_context(fapi_pdu.rnti);
    } break;
    case pucch_format::FORMAT_2: {
      auto& config = pdu.config.emplace<pucch_processor::format2_configuration>();
      config.slot = slot_pt;
      config.cp = fapi_pdu.cp;
      config.bwp_size_rb = fapi_pdu.bwp_size;
      config.bwp_start_rb = fapi_pdu.bwp_start;
      config.starting_prb = fapi_pdu.prb_start;
      if (out.out_second_hop_present != 0) {
        config.second_hop_prb.emplace(out.out_second_hop_prb);
      }
      config.nof_prb = fapi_pdu.prb_size;
      config.start_symbol_index = out.out_start_symbol_index;
      config.nof_symbols = out.out_nof_symbols;
      config.rnti = to_value(fapi_pdu.rnti);
      config.n_id = out.out_n_id;
      config.n_id_0 = out.out_n_id_0;
      config.nof_harq_ack = out.out_nof_harq_ack;
      config.nof_sr = out.out_nof_sr;
      config.nof_csi_part1 = out.out_nof_csi_part1;
      config.nof_csi_part2 = out.out_nof_csi_part2;
      config.context = pucch_context(fapi_pdu.rnti);
      config.ports.resize(num_rx_ant);
      std::iota(config.ports.begin(), config.ports.end(), 0);
    } break;
    case pucch_format::FORMAT_3: {
      auto& config = pdu.config.emplace<pucch_processor::format3_configuration>();
      config.slot = slot_pt;
      config.cp = fapi_pdu.cp;
      config.bwp_size_rb = fapi_pdu.bwp_size;
      config.bwp_start_rb = fapi_pdu.bwp_start;
      config.starting_prb = fapi_pdu.prb_start;
      if (out.out_second_hop_present != 0) {
        config.second_hop_prb.emplace(out.out_second_hop_prb);
      }
      config.nof_prb = fapi_pdu.prb_size;
      config.start_symbol_index = out.out_start_symbol_index;
      config.nof_symbols = out.out_nof_symbols;
      config.rnti = to_value(fapi_pdu.rnti);
      config.n_id_hopping = out.out_n_id_hopping;
      config.n_id_scrambling = out.out_n_id_scrambling;
      config.nof_harq_ack = out.out_nof_harq_ack;
      config.nof_sr = out.out_nof_sr;
      config.nof_csi_part1 = out.out_nof_csi_part1;
      config.nof_csi_part2 = out.out_nof_csi_part2;
      config.additional_dmrs = (out.out_additional_dmrs != 0);
      config.pi2_bpsk = (out.out_pi2_bpsk != 0);
      config.context = pucch_context(fapi_pdu.rnti);
      config.ports.resize(num_rx_ant);
      std::iota(config.ports.begin(), config.ports.end(), 0);
    } break;
    case pucch_format::FORMAT_4: {
      auto& config = pdu.config.emplace<pucch_processor::format4_configuration>();
      config.slot = slot_pt;
      config.cp = fapi_pdu.cp;
      config.bwp_size_rb = fapi_pdu.bwp_size;
      config.bwp_start_rb = fapi_pdu.bwp_start;
      config.starting_prb = fapi_pdu.prb_start;
      if (out.out_second_hop_present != 0) {
        config.second_hop_prb.emplace(out.out_second_hop_prb);
      }
      config.start_symbol_index = out.out_start_symbol_index;
      config.nof_symbols = out.out_nof_symbols;
      config.rnti = to_value(fapi_pdu.rnti);
      config.n_id_hopping = out.out_n_id_hopping;
      config.n_id_scrambling = out.out_n_id_scrambling;
      config.nof_harq_ack = out.out_nof_harq_ack;
      config.nof_sr = out.out_nof_sr;
      config.nof_csi_part1 = out.out_nof_csi_part1;
      config.nof_csi_part2 = out.out_nof_csi_part2;
      config.additional_dmrs = (out.out_additional_dmrs != 0);
      config.pi2_bpsk = (out.out_pi2_bpsk != 0);
      config.occ_index = out.out_occ_index;
      config.occ_length = out.out_occ_length;
      config.context = pucch_context(fapi_pdu.rnti);
      config.ports.resize(num_rx_ant);
      std::iota(config.ports.begin(), config.ports.end(), 0);
    } break;
    default:
      srsran_assert(0, "Unsupported PUCCH format {}", fmt::underlying(context.format));
  }
#else

  // Fill main context fields.
  ul_pucch_context& context = pdu.context;
  context.slot              = slot_point(fapi_pdu.scs, sfn, slot);
  context.rnti              = fapi_pdu.rnti;
  context.format            = fapi_pdu.format_type;
  // Format specific context fields.
  if (context.format == pucch_format::FORMAT_0 || context.format == pucch_format::FORMAT_1) {
    fill_pucch_format_0_1_context(context, fapi_pdu);
  }

  switch (context.format) {
    case pucch_format::FORMAT_0: {
      auto& format0 = pdu.config.emplace<pucch_processor::format0_configuration>();
      fill_format0_parameters(format0, fapi_pdu, slot_point(fapi_pdu.scs, sfn, slot), num_rx_ant);
    } break;
    case pucch_format::FORMAT_1: {
      auto& format1 = pdu.config.emplace<pucch_processor::format1_configuration>();
      fill_format1_parameters(format1, fapi_pdu, slot_point(fapi_pdu.scs, sfn, slot), num_rx_ant);
    } break;
    case pucch_format::FORMAT_2: {
      auto& format2 = pdu.config.emplace<pucch_processor::format2_configuration>();
      fill_format2_parameters(format2, fapi_pdu, slot_point(fapi_pdu.scs, sfn, slot), num_rx_ant);
    } break;
    case pucch_format::FORMAT_3: {
      auto& format3 = pdu.config.emplace<pucch_processor::format3_configuration>();
      fill_format3_parameters(format3, fapi_pdu, slot_point(fapi_pdu.scs, sfn, slot), num_rx_ant);
    } break;
    case pucch_format::FORMAT_4: {
      auto& format4 = pdu.config.emplace<pucch_processor::format4_configuration>();
      fill_format4_parameters(format4, fapi_pdu, slot_point(fapi_pdu.scs, sfn, slot), num_rx_ant);
    } break;
    default:
      srsran_assert(0, "Unsupported PUCCH format {}", fmt::underlying(context.format));
  }
#endif
}

