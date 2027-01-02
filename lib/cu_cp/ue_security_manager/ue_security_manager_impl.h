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

#include "srsran/cu_cp/security_manager_config.h"
#include <map>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "fmt/ranges.h"
#include "srsran/srslog/srslog.h"

namespace srsran::srs_cu_cp {

/// UE security manager implementation
class ue_security_manager
{
public:
  ue_security_manager(const security_manager_config& cfg_) :
    cfg(cfg_), logger(srslog::fetch_basic_logger("CU-CP"))
  {
  }
  ~ue_security_manager() = default;

  [[nodiscard]] bool is_security_context_initialized() const { return sec_context.sel_algos.algos_selected; }
  [[nodiscard]] security::sec_as_config get_up_as_config() const
  {
    return sec_context.get_as_config(security::sec_domain::up);
  }
  [[nodiscard]] security::sec_128_as_config get_up_128_as_config() const
  {
    return sec_context.get_128_as_config(security::sec_domain::up);
  }
  [[nodiscard]] uint8_t get_ncc() const { return sec_context.ncc; }

  bool init_security_context(const security::security_context& sec_ctxt)
  {
    sec_context = sec_ctxt;

    logger.debug("Integrity protection algorithms preference list: {}", cfg.int_algo_pref_list);
    logger.debug("Ciphering algorithms preference list: {}", cfg.enc_algo_pref_list);
    logger.debug("Integrity protection algorithms supported list: {}", sec_context.supported_int_algos);
    logger.debug("Ciphering algorithms preference list: {}", sec_context.supported_enc_algos);
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_cu_cp_security_select_ok(
            sec_context.select_algorithms(cfg.int_algo_pref_list, cfg.enc_algo_pref_list) ? 1 : 0) == 0) {
#else
    if (not sec_context.select_algorithms(cfg.int_algo_pref_list, cfg.enc_algo_pref_list)) {
#endif
      logger.error("Could not select security algorithm");
      return false;
    }
    logger.debug("Selected security algorithms integrity=NIA{} ciphering=NEA{}",
                 fmt::underlying(sec_context.sel_algos.integ_algo),
                 fmt::underlying(sec_context.sel_algos.cipher_algo));

    sec_context.generate_as_keys();

    return true;
  }
  [[nodiscard]] bool is_security_enabled() const { return security_enabled; }

  void enable_security() { security_enabled = true; }
  [[nodiscard]] security::security_context get_security_context() const { return sec_context; }
  [[nodiscard]] security::sec_selected_algos get_security_algos() const { return sec_context.sel_algos; }
  [[nodiscard]] security::sec_as_config get_rrc_as_config() const
  {
    return sec_context.get_as_config(security::sec_domain::rrc);
  }
  [[nodiscard]] security::sec_128_as_config get_rrc_128_as_config() const
  {
    return sec_context.get_128_as_config(security::sec_domain::rrc);
  }
  void update_security_context(const security::security_context& sec_ctxt) { sec_context = sec_ctxt; }
  void perform_horizontal_key_derivation(pci_t target_pci, unsigned target_ssb_arfcn)
  {
    sec_context.horizontal_key_derivation(target_pci, target_ssb_arfcn);
  }

private:
  security_manager_config    cfg;
  security::security_context sec_context;
  bool                       security_enabled = false;

  srslog::basic_logger& logger;
};

} // namespace srsran::srs_cu_cp
