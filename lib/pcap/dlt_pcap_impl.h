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

#include "backend_pcap_writer.h"
#include "srsran/adt/byte_buffer.h"
#include "srsran/pcap/dlt_pcap.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "pcap_dlts.h"
#include "srsran/adt/byte_buffer.h"
#include "srsran/support/srsran_assert.h"
#include <memory>

namespace srsran {

class dlt_pcap_impl final : public dlt_pcap
{
public:
  dlt_pcap_impl(uint32_t           dlt,
                const std::string& layer_name_,
                const std::string& filename,
                const std::string& dissector_,
                task_executor&     backend_exec_) :
    logger(srslog::fetch_basic_logger("ALL")), writer(dlt, layer_name_, filename, dissector_, backend_exec_)
  {
  }

  ~dlt_pcap_impl() override { close(); }

  dlt_pcap_impl(const dlt_pcap_impl& other)            = delete;
  dlt_pcap_impl& operator=(const dlt_pcap_impl& other) = delete;
  dlt_pcap_impl(dlt_pcap_impl&& other)                 = delete;
  dlt_pcap_impl& operator=(dlt_pcap_impl&& other)      = delete;

  void flush() override { writer.flush(); }

  void close() override { writer.close(); }

  bool is_write_enabled() const override { return writer.is_write_enabled(); }

  void push_pdu(byte_buffer pdu) override
  {
    if (not is_write_enabled() or pdu.empty()) {
      return;
    }
    writer.write_pdu(std::move(pdu));
  }

  void push_pdu(const_span<uint8_t> pdu) override
  {
#ifdef SRSRAN_USE_ZIG_RAN
    if (srsran_ran_zig_p7_bool_identity(static_cast<double>((not is_write_enabled() or pdu.empty()) ? 1 : 0)) != 0) {
#else
    if (not is_write_enabled() or pdu.empty()) {
#endif
      return;
    }
    auto pdu_buffer = byte_buffer::create(pdu);
    if (not pdu_buffer.has_value()) {
      return;
    }
    writer.write_pdu(std::move(pdu_buffer.value()));
  }

private:
  srslog::basic_logger& logger;
  backend_pcap_writer   writer;
};

inline std::unique_ptr<dlt_pcap> create_dlt_pcap_impl(unsigned           dlt,
                                                     const std::string& layer_name,
                                                     const std::string& filename,
                                                     const char*        dissector,
                                                     task_executor&     backend_exec)
{
  srsran_assert(not filename.empty(), "File name is empty");
  return std::make_unique<dlt_pcap_impl>(dlt, layer_name, filename, dissector, backend_exec);
}

inline std::unique_ptr<dlt_pcap> create_null_dlt_pcap() { return std::make_unique<null_dlt_pcap>(); }

inline std::unique_ptr<dlt_pcap> create_ngap_pcap(const std::string& filename, task_executor& backend_exec)
{
  return create_dlt_pcap_impl(PCAP_EXPORT_PDU_DLT, "NGAP", filename, "ngap", backend_exec);
}

inline std::unique_ptr<dlt_pcap> create_f1ap_pcap(const std::string& filename, task_executor& backend_exec)
{
  return create_dlt_pcap_impl(PCAP_EXPORT_PDU_DLT, "F1AP", filename, "f1ap", backend_exec);
}

inline std::unique_ptr<dlt_pcap> create_e1ap_pcap(const std::string& filename, task_executor& backend_exec)
{
  return create_dlt_pcap_impl(PCAP_EXPORT_PDU_DLT, "E1AP", filename, "e1ap", backend_exec);
}

inline std::unique_ptr<dlt_pcap> create_gtpu_pcap(const std::string& filename, task_executor& backend_exec)
{
  return create_dlt_pcap_impl(PCAP_EXPORT_PDU_DLT, "GTPU", filename, "gtp", backend_exec);
}

inline std::unique_ptr<dlt_pcap> create_e2ap_pcap(const std::string& filename, task_executor& backend_exec)
{
  return create_dlt_pcap_impl(PCAP_EXPORT_PDU_DLT, "E2AP", filename, "e2ap", backend_exec);
}

} // namespace srsran
