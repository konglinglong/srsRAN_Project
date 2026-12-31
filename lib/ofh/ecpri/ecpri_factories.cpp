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

#include "srsran/ofh/ecpri/ecpri_factories.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#include "ecpri_packet_builder_impl.h"
#include "ecpri_packet_decoder_impl.h"
#ifdef SRSRAN_USE_ZIG_RAN
namespace {
[[maybe_unused]] const uint32_t srsran_ran_p7_anchor_value = srsran_ran_zig_p7_anchor();
} // namespace
#endif

using namespace srsran;
using namespace ecpri;

std::unique_ptr<packet_builder> srsran::ecpri::create_ecpri_packet_builder()
{
  return std::make_unique<packet_builder_impl>();
}

std::unique_ptr<packet_decoder>
srsran::ecpri::create_ecpri_packet_decoder_using_payload_size(srslog::basic_logger& logger, unsigned sector)
{
  return std::make_unique<packet_decoder_use_header_payload_size>(logger, sector);
}

std::unique_ptr<packet_decoder>
srsran::ecpri::create_ecpri_packet_decoder_ignoring_payload_size(srslog::basic_logger& logger, unsigned sector)
{
  return std::make_unique<packet_decoder_ignore_header_payload_size>(logger, sector);
}
