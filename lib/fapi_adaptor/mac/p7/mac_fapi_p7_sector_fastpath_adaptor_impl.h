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

#include "fapi_to_mac_data_msg_fastpath_translator.h"
#include "fapi_to_mac_error_msg_fastpath_translator.h"
#include "fapi_to_mac_time_msg_fastpath_translator.h"
#include "mac_to_fapi_fastpath_translator.h"
#include "srsran/fapi_adaptor/mac/p7/mac_fapi_p7_sector_fastpath_adaptor.h"
#include "srsran/fapi_adaptor/mac/p7/mac_fapi_p7_sector_fastpath_adaptor_config.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif
#include "srsran/srslog/srslog.h"

namespace srsran {
namespace fapi_adaptor {

inline mac_to_fapi_fastpath_translator_config
generate_mac_fapi_translator_config(const mac_fapi_p7_sector_fastpath_adaptor_config& config)
{
  mac_to_fapi_fastpath_translator_config out_config;
  out_config.cell_nof_prbs = config.cell_nof_prbs;
  out_config.sector_id     = config.sector_id;

#ifdef SRSRAN_USE_ZIG_FAPI
  if (srsran_fapi_zig_p4_ptr_valid(&out_config) != 0) {
    return out_config;
  }
  return out_config;
#else
  return out_config;
#endif
}

inline mac_to_fapi_fastpath_translator_dependencies
generate_mac_fapi_translator_dependencies(mac_fapi_p7_sector_fastpath_adaptor_dependencies dependencies)
{
  return {srslog::fetch_basic_logger("FAPI"),
          dependencies.gateway,
          dependencies.last_msg_notifier,
          std::move(dependencies.pm_mapper),
          std::move(dependencies.part2_mapper)};
}

/// MAC-FAPI P7 bidirectional sector fastpath adaptor implementation.
class mac_fapi_p7_sector_fastpath_adaptor_impl : public mac_fapi_p7_sector_fastpath_adaptor
{
public:
  /// Constructor for the MAC-FAPI bidirectional sector adaptor.
  mac_fapi_p7_sector_fastpath_adaptor_impl(const mac_fapi_p7_sector_fastpath_adaptor_config& config,
                                           mac_fapi_p7_sector_fastpath_adaptor_dependencies  dependencies) :
    mac_translator(generate_mac_fapi_translator_config(config),
                   generate_mac_fapi_translator_dependencies(std::move(dependencies))),
    fapi_data_translator(config.scs, config.sector_id),
    fapi_time_translator(config.scs),
    fapi_error_translator(config.scs)
  {
  }

  // See interface for documentation.
  void stop() override { mac_translator.stop(); }

  // See interface for documentation.
  fapi::slot_time_message_notifier& get_slot_time_message_notifier() override { return fapi_time_translator; }

  // See interface for documentation.
  fapi::error_message_notifier& get_error_message_notifier() override { return fapi_error_translator; }

  // See interface for documentation.
  fapi::slot_data_message_notifier& get_slot_data_message_notifier() override { return fapi_data_translator; }

  // See interface for documentation.
  mac_cell_result_notifier& get_cell_result_notifier() override { return mac_translator; }

  // See interface for documentation.
  void set_cell_slot_handler(mac_cell_slot_handler& mac_slot_handler) override
  {
    fapi_time_translator.set_cell_slot_handler(mac_slot_handler);
    fapi_error_translator.set_cell_slot_handler(mac_slot_handler);
    mac_translator.set_cell_slot_handler(mac_slot_handler);
  }

  // See interface for documentation.
  void set_cell_rach_handler(mac_cell_rach_handler& mac_rach_handler) override
  {
    fapi_data_translator.set_cell_rach_handler(mac_rach_handler);
  }

  // See interface for documentation.
  void set_cell_pdu_handler(mac_pdu_handler& handler) override
  {
    fapi_data_translator.set_cell_pdu_handler(handler);
  }

  // See interface for documentation.
  void set_cell_crc_handler(mac_cell_control_information_handler& handler) override
  {
    fapi_data_translator.set_cell_crc_handler(handler);
  }

private:
  /// MAC-to-FAPI data translator.
  mac_to_fapi_fastpath_translator mac_translator;
  /// FAPI-to-MAC data-specific message translator.
  fapi_to_mac_data_msg_fastpath_translator fapi_data_translator;
  /// FAPI-to-MAC time-specific message translator.
  fapi_to_mac_time_msg_fastpath_translator fapi_time_translator;
  /// FAPI-to-MAC error-specific message translator.
  fapi_to_mac_error_msg_fastpath_translator fapi_error_translator;
};

} // namespace fapi_adaptor
} // namespace srsran
