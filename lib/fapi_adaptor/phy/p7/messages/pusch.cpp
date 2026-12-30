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

#include "pusch.h"
#include "srsran/fapi_adaptor/uci_part2_correspondence_repository.h"
#include "srsran/ran/pusch/pusch_uci_beta_offset.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

using namespace srsran;
using namespace fapi_adaptor;

#ifndef SRSRAN_USE_ZIG_FAPI
/// Fills the optional codeword description parameter of the PUSCH PDU, if present.
static void fill_codeword(uplink_pdu_slot_repository::pusch_pdu& pdu, const fapi::ul_pusch_pdu& fapi_pdu)
{
  if (!fapi_pdu.pdu_bitmap[fapi::ul_pusch_pdu::PUSCH_DATA_BIT]) {
    return;
  }
  pusch_processor::codeword_description cw;
  cw.rv              = fapi_pdu.pusch_data.rv_index;
  cw.ldpc_base_graph = fapi_pdu.pusch_maintenance_v3.ldpc_base_graph;
  cw.new_data        = fapi_pdu.pusch_data.new_data;

  pdu.harq_id = fapi_pdu.pusch_data.harq_process_id;
  pdu.tb_size = fapi_pdu.pusch_data.tb_size;

  pdu.pdu.codeword = std::optional<pusch_processor::codeword_description>(std::move(cw));
}

/// Fills the \c rb_allocation parameter of the PUSCH PDU.
static void fill_rb_allocation(pusch_processor::pdu_t& proc_pdu, const fapi::ul_pusch_pdu& fapi_pdu)
{
  if (fapi_pdu.resource_alloc == fapi::resource_allocation_type::type_1) {
    proc_pdu.freq_alloc = rb_allocation::make_type1(fapi_pdu.rb_start, fapi_pdu.rb_size, {});
    return;
  }

  // Unpack the VRB bitmap. LSB of byte 0 of the bitmap represents the VRB 0.
  vrb_bitmap vrb_bitmap(fapi_pdu.bwp_size);
  for (unsigned vrb_index = 0, vrb_index_end = fapi_pdu.bwp_size; vrb_index != vrb_index_end; ++vrb_index) {
    unsigned byte = vrb_index / 8;
    unsigned bit  = vrb_index % 8;
    if ((fapi_pdu.rb_bitmap[byte] >> bit) & 1U) {
      vrb_bitmap.set(vrb_index);
    }
  }

  proc_pdu.freq_alloc = rb_allocation::make_type0(vrb_bitmap, {});
}

/// Fills the \c UCI parameters of the PUSCH PDU.
static void fill_uci(pusch_processor::pdu_t&              proc_pdu,
                     const fapi::ul_pusch_pdu&            fapi_pdu,
                     uci_part2_correspondence_repository& part2_repo)
{
  if (!fapi_pdu.pdu_bitmap.test(fapi::ul_pusch_pdu::PUSCH_UCI_BIT)) {
    // Set every bitlength to 0.
    proc_pdu.uci.nof_harq_ack   = 0U;
    proc_pdu.uci.nof_csi_part1  = 0U;
    proc_pdu.uci.csi_part2_size = {};

    return;
  }

  // Fill the UCI parameters.
  pusch_processor::uci_description& phy_uci  = proc_pdu.uci;
  const fapi::ul_pusch_uci&         fapi_uci = fapi_pdu.pusch_uci;

  phy_uci.nof_harq_ack          = fapi_uci.harq_ack_bit_length;
  phy_uci.nof_csi_part1         = fapi_uci.csi_part1_bit_length;
  phy_uci.alpha_scaling         = alpha_scaling_to_float(fapi_uci.alpha_scaling);
  phy_uci.beta_offset_harq_ack  = beta_harq_ack_to_float(fapi_uci.beta_offset_harq_ack);
  phy_uci.beta_offset_csi_part1 = beta_csi_to_float(fapi_uci.beta_offset_csi1);
  phy_uci.beta_offset_csi_part2 = beta_csi_to_float(fapi_uci.beta_offset_csi2);
  if (!fapi_uci.flags_csi_part2) {
    phy_uci.csi_part2_size = {};
    return;
  }

  // UCI Part2 present.
  for (const auto& part2 : fapi_pdu.uci_correspondence.part2) {
    srsran_assert(part2.param_offsets.size() == part2.param_sizes.size(), "Both vectors sizes should be equal");
    uci_part2_size_description::entry& entry = phy_uci.csi_part2_size.entries.emplace_back();

    for (unsigned i = 0, e = part2.param_offsets.size(); i != e; ++i) {
      entry.parameters.push_back({part2.param_offsets[i], part2.param_sizes[i]});
    }

    span<const uint16_t> indices = part2_repo.get_uci_part2_correspondence(part2.part2_size_map_index);
    entry.map.assign(indices.begin(), indices.end());
  }
}

#endif

void srsran::fapi_adaptor::convert_pusch_fapi_to_phy(uplink_pdu_slot_repository::pusch_pdu& pdu,
                                                     const fapi::ul_pusch_pdu&              fapi_pdu,
                                                     uint16_t                               sfn,
                                                     uint16_t                               slot,
                                                     uint16_t                               num_rx_ant,
                                                     uci_part2_correspondence_repository&   part2_repo)
{
#ifdef SRSRAN_USE_ZIG_FAPI
  srsran_fapi_zig_pusch_phy_config in{};
  in.sfn = sfn;
  in.slot = slot;
  in.scs = static_cast<uint32_t>(fapi_pdu.scs);
  in.rnti = to_value(fapi_pdu.rnti);
  in.bwp_start = fapi_pdu.bwp_start;
  in.bwp_size = fapi_pdu.bwp_size;
  in.cp = static_cast<uint32_t>(fapi_pdu.cp);
  in.qam_mod_order = static_cast<uint32_t>(fapi_pdu.qam_mod_order);
  in.target_code_rate_tenths = fapi_pdu.target_code_rate;
  in.nid_pusch = fapi_pdu.nid_pusch;
  in.num_layers = fapi_pdu.num_layers;
  in.ul_dmrs_symb_pos = fapi_pdu.ul_dmrs_symb_pos;
  in.transform_precoding = fapi_pdu.transform_precoding ? 1U : 0U;
  in.pusch_dmrs_identity = fapi_pdu.pusch_dmrs_identity;
  in.dmrs_type = static_cast<uint32_t>(fapi_pdu.dmrs_type);
  in.pusch_dmrs_scrambling_id = fapi_pdu.pusch_dmrs_scrambling_id;
  in.nscid = fapi_pdu.nscid;
  in.num_dmrs_cdm_grps_no_data = fapi_pdu.num_dmrs_cdm_grps_no_data;
  in.start_symbol_index = fapi_pdu.start_symbol_index;
  in.nr_of_symbols = fapi_pdu.nr_of_symbols;
  in.tb_size_lbrm_bytes = fapi_pdu.pusch_maintenance_v3.tb_size_lbrm_bytes.value();
  in.tx_direct_current_location = fapi_pdu.tx_direct_current_location;
  in.resource_alloc = static_cast<uint32_t>(fapi_pdu.resource_alloc);
  in.rb_start = fapi_pdu.rb_start;
  in.rb_size = fapi_pdu.rb_size;
  for (unsigned i = 0, e = fapi_pdu.rb_bitmap.size(); i != e; ++i) {
    in.rb_bitmap[i] = fapi_pdu.rb_bitmap[i];
  }
  in.pusch_data_present = fapi_pdu.pdu_bitmap.test(fapi::ul_pusch_pdu::PUSCH_DATA_BIT) ? 1U : 0U;
  in.rv_index = fapi_pdu.pusch_data.rv_index;
  in.ldpc_base_graph = static_cast<uint32_t>(fapi_pdu.pusch_maintenance_v3.ldpc_base_graph);
  in.new_data = fapi_pdu.pusch_data.new_data ? 1U : 0U;
  in.harq_process_id = fapi_pdu.pusch_data.harq_process_id;
  in.tb_size = fapi_pdu.pusch_data.tb_size.value();
  in.uci_present = fapi_pdu.pdu_bitmap.test(fapi::ul_pusch_pdu::PUSCH_UCI_BIT) ? 1U : 0U;
  in.harq_ack_bit_length = fapi_pdu.pusch_uci.harq_ack_bit_length;
  in.csi_part1_bit_length = fapi_pdu.pusch_uci.csi_part1_bit_length;
  in.alpha_scaling = static_cast<uint32_t>(fapi_pdu.pusch_uci.alpha_scaling);
  in.flags_csi_part2 = fapi_pdu.pusch_uci.flags_csi_part2;
  srsran_fapi_zig_pusch_phy_config out{};
  srsran_fapi_zig_convert_pusch_fapi_to_phy(&in, &out);

  pusch_processor::pdu_t& proc_pdu = pdu.pdu;
  proc_pdu.slot = slot_point(fapi_pdu.scs, sfn, slot);
  proc_pdu.rnti = to_value(fapi_pdu.rnti);
  proc_pdu.bwp_start_rb = fapi_pdu.bwp_start;
  proc_pdu.bwp_size_rb = fapi_pdu.bwp_size;
  proc_pdu.cp = fapi_pdu.cp;
  proc_pdu.mcs_descr.modulation = static_cast<modulation_scheme>(out.out_modulation);
  proc_pdu.mcs_descr.target_code_rate = out.out_target_code_rate;
  proc_pdu.n_id = fapi_pdu.nid_pusch;
  proc_pdu.nof_tx_layers = fapi_pdu.num_layers;

  static constexpr unsigned DL_DMRS_SYMBOL_POS_SIZE = 14U;
  for (unsigned i = 0; i != DL_DMRS_SYMBOL_POS_SIZE; ++i) {
    proc_pdu.dmrs_symbol_mask.set(i, ((static_cast<unsigned>(fapi_pdu.ul_dmrs_symb_pos >> i) & 1U) == 1U));
  }

  if (out.out_dmrs_kind == 0) {
    proc_pdu.dmrs = pusch_processor::dmrs_transform_precoding_configuration{.n_rs_id = fapi_pdu.pusch_dmrs_identity};
  } else {
    proc_pdu.dmrs = pusch_processor::dmrs_configuration{
        .dmrs = (out.out_dmrs_type == 0) ? dmrs_type::options::TYPE1 : dmrs_type::options::TYPE2,
        .scrambling_id = fapi_pdu.pusch_dmrs_scrambling_id,
        .n_scid = (out.out_n_scid != 0),
        .nof_cdm_groups_without_data = fapi_pdu.num_dmrs_cdm_grps_no_data};
  }
  proc_pdu.start_symbol_index = fapi_pdu.start_symbol_index;
  proc_pdu.nof_symbols = fapi_pdu.nr_of_symbols;
  proc_pdu.tbs_lbrm = fapi_pdu.pusch_maintenance_v3.tb_size_lbrm_bytes;

  if (out.out_has_dc_position != 0) {
    proc_pdu.dc_position = out.out_dc_position;
  }

  if (fapi_pdu.resource_alloc == fapi::resource_allocation_type::type_1) {
    proc_pdu.freq_alloc = rb_allocation::make_type1(fapi_pdu.rb_start, fapi_pdu.rb_size, {});
  } else {
    vrb_bitmap vrb_bitmap(fapi_pdu.bwp_size);
    for (unsigned vrb_index = 0, vrb_index_end = fapi_pdu.bwp_size; vrb_index != vrb_index_end; ++vrb_index) {
      if (((out.out_rb_bitmap_words[vrb_index / 32] >> (vrb_index % 32)) & 1U) != 0) {
        vrb_bitmap.set(vrb_index);
      }
    }
    proc_pdu.freq_alloc = rb_allocation::make_type0(vrb_bitmap, {});
  }

  if (out.out_codeword_present != 0) {
    pusch_processor::codeword_description cw;
    cw.rv = out.out_rv;
    cw.ldpc_base_graph = static_cast<ldpc_base_graph_type>(out.out_ldpc_base_graph);
    cw.new_data = (out.out_new_data != 0);
    pdu.harq_id = out.out_harq_process_id;
    pdu.tb_size = units::bytes{out.out_tb_size};
    pdu.pdu.codeword = std::optional<pusch_processor::codeword_description>(std::move(cw));
  }

  if (out.out_uci_present == 0) {
    proc_pdu.uci.nof_harq_ack = 0U;
    proc_pdu.uci.nof_csi_part1 = 0U;
    proc_pdu.uci.csi_part2_size = {};
  } else {
    pusch_processor::uci_description& phy_uci = proc_pdu.uci;
    const fapi::ul_pusch_uci& fapi_uci = fapi_pdu.pusch_uci;
    phy_uci.nof_harq_ack = out.out_nof_harq_ack;
    phy_uci.nof_csi_part1 = out.out_nof_csi_part1;
    phy_uci.alpha_scaling = out.out_alpha_scaling;
    phy_uci.beta_offset_harq_ack = beta_harq_ack_to_float(fapi_uci.beta_offset_harq_ack);
    phy_uci.beta_offset_csi_part1 = beta_csi_to_float(fapi_uci.beta_offset_csi1);
    phy_uci.beta_offset_csi_part2 = beta_csi_to_float(fapi_uci.beta_offset_csi2);
    if (out.out_csi_part2_present == 0) {
      phy_uci.csi_part2_size = {};
    } else {
      for (const auto& part2 : fapi_pdu.uci_correspondence.part2) {
        srsran_assert(part2.param_offsets.size() == part2.param_sizes.size(), "Both vectors sizes should be equal");
        uci_part2_size_description::entry& entry = phy_uci.csi_part2_size.entries.emplace_back();
        for (unsigned i = 0, e = part2.param_offsets.size(); i != e; ++i) {
          entry.parameters.push_back({part2.param_offsets[i], part2.param_sizes[i]});
        }
        span<const uint16_t> indices = part2_repo.get_uci_part2_correspondence(part2.part2_size_map_index);
        entry.map.assign(indices.begin(), indices.end());
      }
    }
  }

  proc_pdu.context = fapi_pdu.context;

  proc_pdu.rx_ports.resize(num_rx_ant);
  std::iota(proc_pdu.rx_ports.begin(), proc_pdu.rx_ports.end(), 0);
#else

  // Fill the PUSCH processor parameters.
  pusch_processor::pdu_t& proc_pdu    = pdu.pdu;
  proc_pdu.slot                       = slot_point(fapi_pdu.scs, sfn, slot);
  proc_pdu.rnti                       = to_value(fapi_pdu.rnti);
  proc_pdu.bwp_start_rb               = fapi_pdu.bwp_start;
  proc_pdu.bwp_size_rb                = fapi_pdu.bwp_size;
  proc_pdu.cp                         = fapi_pdu.cp;
  proc_pdu.mcs_descr.modulation       = fapi_pdu.qam_mod_order;
  proc_pdu.mcs_descr.target_code_rate = fapi_pdu.target_code_rate * 0.1F;
  proc_pdu.n_id                       = fapi_pdu.nid_pusch;
  proc_pdu.nof_tx_layers              = fapi_pdu.num_layers;
  // This value is defined in field DL DMRS symbol position in SCF-222 v4.0 Section 3.4.3.2, in table PUSCH PDU, DMRS
  // subsection.
  static constexpr unsigned DL_DMRS_SYMBOL_POS_SIZE = 14U;
  for (unsigned i = 0; i != DL_DMRS_SYMBOL_POS_SIZE; ++i) {
    proc_pdu.dmrs_symbol_mask.set(i, ((static_cast<unsigned>(fapi_pdu.ul_dmrs_symb_pos >> i) & 1U) == 1U));
  }

  if (fapi_pdu.transform_precoding) {
    proc_pdu.dmrs = pusch_processor::dmrs_transform_precoding_configuration{.n_rs_id = fapi_pdu.pusch_dmrs_identity};
  } else {
    proc_pdu.dmrs = pusch_processor::dmrs_configuration{
        .dmrs =
            fapi_pdu.dmrs_type == fapi::dmrs_cfg_type::type_1 ? dmrs_type::options::TYPE1 : dmrs_type::options::TYPE2,
        .scrambling_id               = fapi_pdu.pusch_dmrs_scrambling_id,
        .n_scid                      = (fapi_pdu.nscid == 1),
        .nof_cdm_groups_without_data = fapi_pdu.num_dmrs_cdm_grps_no_data};
  }
  proc_pdu.start_symbol_index = fapi_pdu.start_symbol_index;
  proc_pdu.nof_symbols        = fapi_pdu.nr_of_symbols;
  proc_pdu.tbs_lbrm           = fapi_pdu.pusch_maintenance_v3.tb_size_lbrm_bytes;

  if (fapi_pdu.tx_direct_current_location < 3300) {
    proc_pdu.dc_position = static_cast<unsigned>(fapi_pdu.tx_direct_current_location);
  }

  fill_rb_allocation(proc_pdu, fapi_pdu);

  fill_codeword(pdu, fapi_pdu);

  fill_uci(proc_pdu, fapi_pdu, part2_repo);

  proc_pdu.context = fapi_pdu.context;

  // Fill the antenna port indices starting from 0.
  proc_pdu.rx_ports.resize(num_rx_ant);
  std::iota(proc_pdu.rx_ports.begin(), proc_pdu.rx_ports.end(), 0);
#endif
}

