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

#include "../support/uplink_context_repository.h"
#include "srsran/srslog/logger.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif
#include "srsran/instrumentation/traces/ofh_traces.h"
#include "srsran/ofh/serdes/ofh_uplane_message_decoder_properties.h"
#include <algorithm>

namespace srsran {
namespace ofh {

struct uplane_message_decoder_results;

/// \brief Open Fronthaul User-Plane uplink received symbol data flow writer.
///
/// Writes IQ data received in an Open Fronthaul message to the corresponding resource grid.
class uplane_rx_symbol_data_flow_writer
{
public:
  uplane_rx_symbol_data_flow_writer(span<const unsigned>                       ul_eaxc_,
                                    unsigned                                   sector_id_,
                                    srslog::basic_logger&                      logger_,
                                    std::shared_ptr<uplink_context_repository> ul_context_repo_) :
    ul_eaxc(ul_eaxc_.begin(), ul_eaxc_.end()),
    sector_id(sector_id_),
    logger(logger_),
    ul_context_repo(std::move(ul_context_repo_))
  {
    srsran_assert(!ul_eaxc.empty(), "Invalid number of uplink eAxCs");
    srsran_assert(ul_context_repo, "Invalid uplink context repository");
  }

  /// Writes the given decoder results in the corresponding resource grid using the given eAxC. Returns true on success,
  /// otherwise false.
  bool write_to_resource_grid(unsigned eaxc, const uplane_message_decoder_results& results)
  {
    trace_point access_repo_tp = ofh_tracer.now();

    slot_point     slot       = results.params.slot;
    unsigned       symbol     = results.params.symbol_id;
    uplink_context ul_context = ul_context_repo->get(slot, symbol);
    if (SRSRAN_UNLIKELY(ul_context.empty())) {
      logger.info(
          "Sector#{}: dropped received Open Fronthaul message as no uplink slot context was found for slot '{}', symbol "
          "'{}' and eAxC '{}'",
          sector_id,
          results.params.slot,
          results.params.symbol_id,
          eaxc);

      return false;
    }
    ofh_tracer << trace_event("ofh_receiver_access_repo", access_repo_tp);

    unsigned rg_port = std::distance(ul_eaxc.begin(), std::find(ul_eaxc.begin(), ul_eaxc.end(), eaxc));
    srsran_assert(rg_port < ul_eaxc.size(), "Invalid resource grid port value '{}'", rg_port);

    unsigned du_nof_prbs = ul_context.get_grid_nof_prbs();
    for (const auto& section : results.sections) {
#ifdef SRSRAN_USE_ZIG_OFH
      uint32_t      clipped_nof_prbs = 0;
      const int32_t clip_status      = srsran_ofh_zig_uplane_rg_section_clip(
          section.start_prb, section.nof_prbs, du_nof_prbs, &clipped_nof_prbs);
      srsran_assert(clip_status >= 0, "Zig OFH resource grid section clipping failed");
      if (clip_status == 0) {
        continue;
      }
      const unsigned nof_prbs_to_write = clipped_nof_prbs;
#else
      if (section.start_prb >= du_nof_prbs) {
        continue;
      }

      unsigned nof_prbs_to_write = du_nof_prbs - section.start_prb;
      if (section.start_prb + section.nof_prbs < du_nof_prbs) {
        nof_prbs_to_write = section.nof_prbs;
      }
#endif

      trace_point write_rg_tp = ofh_tracer.now();

      ul_context_repo->write_grid(
          slot,
          rg_port,
          symbol,
          section.start_prb * NOF_SUBCARRIERS_PER_RB,
          span<const cbf16_t>(section.iq_samples).first(nof_prbs_to_write * NOF_SUBCARRIERS_PER_RB));

      ofh_tracer << trace_event("ofh_receiver_write_rg", write_rg_tp);

      if (SRSRAN_UNLIKELY(logger.debug.enabled())) {
        logger.debug("Sector#{}: written IQ data into UL resource grid PRB range [{},{}), for slot '{}', symbol '{}' and "
                     "port '{}'",
                     sector_id,
                     section.start_prb,
                     section.start_prb + nof_prbs_to_write,
                     slot,
                     symbol,
                     rg_port);
      }
    }

    return true;
  }

private:
  const static_vector<unsigned, MAX_NOF_SUPPORTED_EAXC> ul_eaxc;
  const unsigned                                        sector_id;
  srslog::basic_logger&                                 logger;
  std::shared_ptr<uplink_context_repository>            ul_context_repo;
};

} // namespace ofh
} // namespace srsran
