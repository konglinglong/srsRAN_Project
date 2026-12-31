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

#include "srsran/ran/tdd/tdd_ul_dl_config.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

using namespace srsran;

#ifdef SRSRAN_USE_ZIG_RAN
static srsran_ran_zig_tdd_config make_zig_tdd_config(const tdd_ul_dl_config_common& cfg)
{
  srsran_ran_zig_tdd_config out{};
  out.p1_period_slots = cfg.pattern1.dl_ul_tx_period_nof_slots;
  out.p1_dl_slots     = cfg.pattern1.nof_dl_slots;
  out.p1_dl_symbols   = cfg.pattern1.nof_dl_symbols;
  out.p1_ul_slots     = cfg.pattern1.nof_ul_slots;
  out.p1_ul_symbols   = cfg.pattern1.nof_ul_symbols;
  if (cfg.pattern2.has_value()) {
    out.has_p2         = 1U;
    out.p2_period_slots = cfg.pattern2->dl_ul_tx_period_nof_slots;
    out.p2_dl_slots     = cfg.pattern2->nof_dl_slots;
    out.p2_dl_symbols   = cfg.pattern2->nof_dl_symbols;
    out.p2_ul_slots     = cfg.pattern2->nof_ul_slots;
    out.p2_ul_symbols   = cfg.pattern2->nof_ul_symbols;
  }
  return out;
}

static unsigned
nof_active_symbols(const tdd_ul_dl_config_common& cfg, unsigned slot_index, cyclic_prefix cp, bool is_dl)
{
  const srsran_ran_zig_tdd_config zig_cfg = make_zig_tdd_config(cfg);
  return srsran_ran_zig_tdd_nof_active_symbols(
      &zig_cfg, slot_index, cp == cyclic_prefix::EXTENDED ? 1U : 0U, is_dl ? 1U : 0U);
}

static std::optional<unsigned>
find_next_tdd_slot_for_kind(const tdd_ul_dl_config_common& cfg, uint32_t kind, unsigned start_slot_index)
{
  const srsran_ran_zig_tdd_config zig_cfg = make_zig_tdd_config(cfg);
  uint32_t                       next_slot = 0;
  if (srsran_ran_zig_tdd_find_next(&zig_cfg, kind, start_slot_index, &next_slot) == 0) {
    return std::nullopt;
  }
  return next_slot;
}
#else
static unsigned
nof_active_symbols(const tdd_ul_dl_config_common& cfg, unsigned slot_index, cyclic_prefix cp, bool is_dl)
{
  const unsigned period_slots = nof_slots_per_tdd_period(cfg);

  // Calculate slot index within the TDD overall period.
  unsigned slot_idx_period = slot_index % period_slots; // Slot index within the TDD pattern period.

  // Select pattern
  const tdd_ul_dl_pattern* pattern = &cfg.pattern1;
  if (slot_idx_period >= cfg.pattern1.dl_ul_tx_period_nof_slots) {
    pattern = &cfg.pattern2.value();
    slot_idx_period -= cfg.pattern1.dl_ul_tx_period_nof_slots; // Remove pattern 1 offset
  }

  if (is_dl) {
    // Check DL boundaries. Both fully DL slots and partially DL slots return a positive value.
    if (slot_idx_period < pattern->nof_dl_slots) {
      return get_nsymb_per_slot(cp);
    } else if (slot_idx_period == pattern->nof_dl_slots) {
      return pattern->nof_dl_symbols;
    }
    return 0;
  }

  // UL case.
  const unsigned ul_pattern_start = pattern->dl_ul_tx_period_nof_slots - pattern->nof_ul_slots;
  if (slot_idx_period >= ul_pattern_start) {
    return get_nsymb_per_slot(cp);
  }
  if (slot_idx_period == ul_pattern_start - 1) {
    return pattern->nof_ul_symbols;
  }
  return 0;
}

#endif

bool srsran::has_active_tdd_dl_symbols(const tdd_ul_dl_config_common& cfg, unsigned slot_index)
{
  return nof_active_symbols(cfg, slot_index, cyclic_prefix::NORMAL, true) > 0;
}

bool srsran::has_active_tdd_ul_symbols(const tdd_ul_dl_config_common& cfg, unsigned slot_index)
{
  return nof_active_symbols(cfg, slot_index, cyclic_prefix::NORMAL, false) > 0;
}

bool srsran::is_tdd_full_dl_slot(const tdd_ul_dl_config_common& cfg, unsigned slot_index)
{
  return nof_active_symbols(cfg, slot_index, cyclic_prefix::NORMAL, true) == NOF_OFDM_SYM_PER_SLOT_NORMAL_CP;
}

bool srsran::is_tdd_full_ul_slot(const tdd_ul_dl_config_common& cfg, unsigned slot_index)
{
  return nof_active_symbols(cfg, slot_index, cyclic_prefix::NORMAL, false) == NOF_OFDM_SYM_PER_SLOT_NORMAL_CP;
}

bool srsran::is_tdd_partial_ul_slot(const tdd_ul_dl_config_common& cfg, unsigned slot_index)
{
  const unsigned nof_symbols = nof_active_symbols(cfg, slot_index, cyclic_prefix::NORMAL, false);
  return nof_symbols != 0U and nof_symbols != NOF_OFDM_SYM_PER_SLOT_NORMAL_CP;
}

ofdm_symbol_range
srsran::get_active_tdd_dl_symbols(const tdd_ul_dl_config_common& cfg, unsigned slot_index, cyclic_prefix cp)
{
  const unsigned nof_symbols = nof_active_symbols(cfg, slot_index, cp, true);
  return {0, nof_symbols};
}

ofdm_symbol_range
srsran::get_active_tdd_ul_symbols(const tdd_ul_dl_config_common& cfg, unsigned slot_index, cyclic_prefix cp)
{
  const unsigned nof_symbols      = nof_active_symbols(cfg, slot_index, cp, false);
  const unsigned symbols_per_slot = get_nsymb_per_slot(cp);
  return nof_symbols > 0 ? ofdm_symbol_range{symbols_per_slot - nof_symbols, symbols_per_slot} : ofdm_symbol_range{};
}

std::optional<unsigned> srsran::find_next_tdd_dl_slot(const tdd_ul_dl_config_common& cfg, unsigned start_slot_index)
{
#ifdef SRSRAN_USE_ZIG_RAN
  return find_next_tdd_slot_for_kind(cfg, 0U, start_slot_index);
#else

  const unsigned period = nof_slots_per_tdd_period(cfg);

  std::optional<unsigned> ret;
  for (unsigned i = start_slot_index; i < period; ++i) {
    if (has_active_tdd_dl_symbols(cfg, i)) {
      ret = i;
      break;
    }
  }
  return ret;
#endif
}

std::optional<unsigned> srsran::find_next_tdd_full_dl_slot(const tdd_ul_dl_config_common& cfg,
                                                           unsigned                       start_slot_index)
{
#ifdef SRSRAN_USE_ZIG_RAN
  return find_next_tdd_slot_for_kind(cfg, 1U, start_slot_index);
#else

  const unsigned period = nof_slots_per_tdd_period(cfg);

  std::optional<unsigned> ret;
  for (unsigned i = start_slot_index; i < period; ++i) {
    if (get_active_tdd_dl_symbols(cfg, i, cyclic_prefix::NORMAL).length() == NOF_OFDM_SYM_PER_SLOT_NORMAL_CP) {
      ret = i;
      break;
    }
  }
  return ret;
#endif
}

std::optional<unsigned> srsran::find_next_tdd_ul_slot(const tdd_ul_dl_config_common& cfg, unsigned start_slot_index)
{
#ifdef SRSRAN_USE_ZIG_RAN
  return find_next_tdd_slot_for_kind(cfg, 2U, start_slot_index);
#else

  const unsigned period = nof_slots_per_tdd_period(cfg);

  std::optional<unsigned> ret;
  for (unsigned i = start_slot_index; i < period; ++i) {
    if (has_active_tdd_ul_symbols(cfg, i)) {
      ret = i;
      break;
    }
  }
  return ret;
#endif
}

std::optional<unsigned> srsran::find_next_tdd_full_ul_slot(const tdd_ul_dl_config_common& cfg,
                                                           unsigned                       start_slot_index)
{
#ifdef SRSRAN_USE_ZIG_RAN
  return find_next_tdd_slot_for_kind(cfg, 3U, start_slot_index);
#else

  const unsigned period = nof_slots_per_tdd_period(cfg);

  std::optional<unsigned> ret;
  for (unsigned i = start_slot_index; i < period; ++i) {
    if (get_active_tdd_ul_symbols(cfg, i, cyclic_prefix::NORMAL).length() == NOF_OFDM_SYM_PER_SLOT_NORMAL_CP) {
      ret = i;
      break;
    }
  }
  return ret;
#endif
}
