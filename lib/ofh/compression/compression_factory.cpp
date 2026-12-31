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

#include "srsran/ofh/compression/compression_factory.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif
#ifdef SRSRAN_USE_ZIG_OFH
#include "srsran/zig/ofh.h"
#endif
#include "iq_compression_bfp_impl.h"
#include "iq_compression_death_impl.h"
#include "iq_compression_none_impl.h"
#include "iq_compressor_selector.h"
#include "iq_decompressor_selector.h"
#include "srsran/support/cpu_features.h"
#include "srsran/support/error_handling.h"

#ifdef __x86_64__
#include "iq_compression_bfp_avx2.h"
#include "iq_compression_bfp_avx512.h"
#include "iq_compression_none_avx2.h"
#include "iq_compression_none_avx512.h"
#endif

#ifdef __ARM_NEON
#include "iq_compression_bfp_neon.h"
#include "iq_compression_none_neon.h"
#endif // __ARM_NEON
#ifdef SRSRAN_USE_ZIG_RAN
namespace {
[[maybe_unused]] const uint32_t srsran_ran_p7_anchor_value = srsran_ran_zig_p7_anchor();
} // namespace
#endif

using namespace srsran;
using namespace ofh;

std::unique_ptr<iq_compressor> srsran::ofh::create_iq_compressor(compression_type      type,
                                                                 srslog::basic_logger& logger,
                                                                 float                 iq_scaling,
                                                                 const std::string&    impl_type)
{
#ifdef SRSRAN_USE_ZIG_OFH
  const uint32_t type_val = static_cast<uint32_t>(type);
  const int32_t impl_class = srsran_ofh_zig_impl_type_class(reinterpret_cast<const uint8_t*>(impl_type.data()), static_cast<uint32_t>(impl_type.size()));
  bool supports_avx2 = false;
  bool supports_avx512 = false;
#ifdef __x86_64__
  supports_avx2 = cpu_supports_feature(cpu_feature::avx2);
  if (type_val == 0) {
    supports_avx512 = cpu_supports_feature(cpu_feature::avx512f) && cpu_supports_feature(cpu_feature::avx512vl) && cpu_supports_feature(cpu_feature::avx512bw);
  } else if (type_val == 1) {
    supports_avx512 = cpu_supports_feature(cpu_feature::avx512f) && cpu_supports_feature(cpu_feature::avx512vl) && cpu_supports_feature(cpu_feature::avx512bw) && cpu_supports_feature(cpu_feature::avx512dq) && cpu_supports_feature(cpu_feature::avx512cd);
  }
#endif
#ifdef __ARM_NEON
  const int supports_neon = 1;
#else
  const int supports_neon = 0;
#endif
  const int32_t selected = srsran_ofh_zig_compression_impl_select(type_val, static_cast<uint32_t>(impl_class), supports_avx2 ? 1 : 0, supports_avx512 ? 1 : 0, supports_neon);
  if (selected == 4) {
    return std::make_unique<iq_compression_death_impl>();
  }
  if (selected < 0) {
    report_fatal_error("Compression type '{}' is not implemented", to_string(type));
  }
  if (selected == 0) {
    if (type_val == 0) return std::make_unique<iq_compression_none_impl>(logger, iq_scaling);
    if (type_val == 1) return std::make_unique<iq_compression_bfp_impl>(logger, iq_scaling);
  }
  if (selected == 1) {
#ifdef __x86_64__
    if (type_val == 0) return std::make_unique<iq_compression_none_avx512>(logger, iq_scaling);
    if (type_val == 1) return std::make_unique<iq_compression_bfp_avx512>(logger, iq_scaling);
#endif
  }
  if (selected == 2) {
#ifdef __x86_64__
    if (type_val == 0) return std::make_unique<iq_compression_none_avx2>(logger, iq_scaling);
    if (type_val == 1) return std::make_unique<iq_compression_bfp_avx2>(logger, iq_scaling);
#endif
  }
  if (selected == 3) {
#ifdef __ARM_NEON
    if (type_val == 0) return std::make_unique<iq_compression_none_neon>(logger, iq_scaling);
    if (type_val == 1) return std::make_unique<iq_compression_bfp_neon>(logger, iq_scaling);
#endif
  }
  if (type_val == 0) return std::make_unique<iq_compression_none_impl>(logger, iq_scaling);
  if (type_val == 1) return std::make_unique<iq_compression_bfp_impl>(logger, iq_scaling);
  return std::make_unique<iq_compression_death_impl>();
#else
  switch (type) {
    case compression_type::none:
#ifdef __x86_64__
    {
      bool supports_avx2   = cpu_supports_feature(cpu_feature::avx2);
      bool supports_avx512 = cpu_supports_feature(cpu_feature::avx512f) &&
                             cpu_supports_feature(cpu_feature::avx512vl) && cpu_supports_feature(cpu_feature::avx512bw);
      if (((impl_type == "avx512") || (impl_type == "auto")) && supports_avx512) {
        return std::make_unique<iq_compression_none_avx512>(logger, iq_scaling);
      }
      if (((impl_type == "avx2") || (impl_type == "auto")) && supports_avx2) {
        return std::make_unique<iq_compression_none_avx2>(logger, iq_scaling);
      }
    }
#endif
#ifdef __ARM_NEON
      if ((impl_type == "neon") || (impl_type == "auto")) {
        return std::make_unique<iq_compression_none_neon>(logger, iq_scaling);
      }
#endif // __ARM_NEON
      return std::make_unique<iq_compression_none_impl>(logger, iq_scaling);
    case compression_type::BFP:
#ifdef __x86_64__
    {
      bool supports_avx2   = cpu_supports_feature(cpu_feature::avx2);
      bool supports_avx512 = cpu_supports_feature(cpu_feature::avx512f) &&
                             cpu_supports_feature(cpu_feature::avx512vl) &&
                             cpu_supports_feature(cpu_feature::avx512bw) &&
                             cpu_supports_feature(cpu_feature::avx512dq) && cpu_supports_feature(cpu_feature::avx512cd);
      if (((impl_type == "avx512") || (impl_type == "auto")) && supports_avx512) {
        return std::make_unique<iq_compression_bfp_avx512>(logger, iq_scaling);
      }
      if (((impl_type == "avx2") || (impl_type == "auto")) && supports_avx2) {
        return std::make_unique<iq_compression_bfp_avx2>(logger, iq_scaling);
      }
    }
#endif
#ifdef __ARM_NEON
      if ((impl_type == "neon") || (impl_type == "auto")) {
        return std::make_unique<iq_compression_bfp_neon>(logger, iq_scaling);
      }
#endif // __ARM_NEON
      return std::make_unique<iq_compression_bfp_impl>(logger, iq_scaling);
    case compression_type::block_scaling:
      return std::make_unique<iq_compression_death_impl>();
    case compression_type::mu_law:
      return std::make_unique<iq_compression_death_impl>();
    case compression_type::modulation:
      return std::make_unique<iq_compression_death_impl>();
    case compression_type::bfp_selective:
      return std::make_unique<iq_compression_death_impl>();
    case compression_type::mod_selective:
      return std::make_unique<iq_compression_death_impl>();
    default:
      report_fatal_error("Compression type '{}' is not implemented", to_string(type));
  }
#endif
}

std::unique_ptr<iq_decompressor>
srsran::ofh::create_iq_decompressor(compression_type type, srslog::basic_logger& logger, const std::string& impl_type)
{
#ifdef SRSRAN_USE_ZIG_OFH
  const uint32_t type_val = static_cast<uint32_t>(type);
  const int32_t impl_class = srsran_ofh_zig_impl_type_class(reinterpret_cast<const uint8_t*>(impl_type.data()), static_cast<uint32_t>(impl_type.size()));
  bool supports_avx2 = false;
  bool supports_avx512 = false;
#ifdef __x86_64__
  supports_avx2 = cpu_supports_feature(cpu_feature::avx2);
  if (type_val == 0 || type_val == 1) {
    supports_avx512 = cpu_supports_feature(cpu_feature::avx512f) && cpu_supports_feature(cpu_feature::avx512vl) && cpu_supports_feature(cpu_feature::avx512bw) && cpu_supports_feature(cpu_feature::avx512vbmi);
  }
#endif
#ifdef __ARM_NEON
  const int supports_neon = 1;
#else
  const int supports_neon = 0;
#endif
  const int32_t selected = srsran_ofh_zig_compression_impl_select(type_val, static_cast<uint32_t>(impl_class), supports_avx2 ? 1 : 0, supports_avx512 ? 1 : 0, supports_neon);
  if (selected == 4) {
    return std::make_unique<iq_compression_death_impl>();
  }
  if (selected < 0) {
    report_fatal_error("Compression type '{}' is not implemented", to_string(type));
  }
  if (selected == 0) {
    if (type_val == 0) return std::make_unique<iq_compression_none_impl>(logger);
    if (type_val == 1) return std::make_unique<iq_compression_bfp_impl>(logger);
  }
  if (selected == 1) {
#ifdef __x86_64__
    if (type_val == 0) return std::make_unique<iq_compression_none_avx512>(logger);
    if (type_val == 1) return std::make_unique<iq_compression_bfp_avx512>(logger);
#endif
  }
  if (selected == 2) {
#ifdef __x86_64__
    if (type_val == 0) return std::make_unique<iq_compression_none_avx2>(logger);
    if (type_val == 1) return std::make_unique<iq_compression_bfp_avx2>(logger);
#endif
  }
  if (selected == 3) {
#ifdef __ARM_NEON
    if (type_val == 0) return std::make_unique<iq_compression_none_neon>(logger);
    if (type_val == 1) return std::make_unique<iq_compression_bfp_neon>(logger);
#endif
  }
  if (type_val == 0) return std::make_unique<iq_compression_none_impl>(logger);
  if (type_val == 1) return std::make_unique<iq_compression_bfp_impl>(logger);
  return std::make_unique<iq_compression_death_impl>();
#else
  switch (type) {
    case compression_type::none:
#ifdef __x86_64__
    {
      bool supports_avx2 = cpu_supports_feature(cpu_feature::avx2);
      bool supports_avx512 =
          cpu_supports_feature(cpu_feature::avx512f) && cpu_supports_feature(cpu_feature::avx512vl) &&
          cpu_supports_feature(cpu_feature::avx512bw) && cpu_supports_feature(cpu_feature::avx512vbmi);
      if (((impl_type == "avx512") || (impl_type == "auto")) && supports_avx512) {
        return std::make_unique<iq_compression_none_avx512>(logger);
      }
      if (((impl_type == "avx2") || (impl_type == "auto")) && supports_avx2) {
        return std::make_unique<iq_compression_none_avx2>(logger);
      }
    }
#endif
#ifdef __ARM_NEON
      if ((impl_type == "neon") || (impl_type == "auto")) {
        return std::make_unique<iq_compression_none_neon>(logger);
      }
#endif // __ARM_NEON
      return std::make_unique<iq_compression_none_impl>(logger);
    case compression_type::BFP:
#ifdef __x86_64__
    {
      bool supports_avx2 = cpu_supports_feature(cpu_feature::avx2);
      bool supports_avx512 =
          cpu_supports_feature(cpu_feature::avx512f) && cpu_supports_feature(cpu_feature::avx512vl) &&
          cpu_supports_feature(cpu_feature::avx512bw) && cpu_supports_feature(cpu_feature::avx512vbmi);
      if (((impl_type == "avx512") || (impl_type == "auto")) && supports_avx512) {
        return std::make_unique<iq_compression_bfp_avx512>(logger);
      }
      if (((impl_type == "avx2") || (impl_type == "auto")) && supports_avx2) {
        return std::make_unique<iq_compression_bfp_avx2>(logger);
      }
    }
#endif
#ifdef __ARM_NEON
      if ((impl_type == "neon") || (impl_type == "auto")) {
        return std::make_unique<iq_compression_bfp_neon>(logger);
      }
#endif // __ARM_NEON
      return std::make_unique<iq_compression_bfp_impl>(logger);
    case compression_type::block_scaling:
      return std::make_unique<iq_compression_death_impl>();
    case compression_type::mu_law:
      return std::make_unique<iq_compression_death_impl>();
    case compression_type::modulation:
      return std::make_unique<iq_compression_death_impl>();
    case compression_type::bfp_selective:
      return std::make_unique<iq_compression_death_impl>();
    case compression_type::mod_selective:
      return std::make_unique<iq_compression_death_impl>();
    default:
      report_fatal_error("Compression type '{}' is not implemented", to_string(type));
  }
#endif
}

std::unique_ptr<iq_decompressor> srsran::ofh::create_iq_decompressor_selector(
    std::array<std::unique_ptr<iq_decompressor>, NOF_COMPRESSION_TYPES_SUPPORTED> decompressors)
{
  return std::make_unique<iq_decompressor_selector>(std::move(decompressors));
}

std::unique_ptr<iq_compressor> srsran::ofh::create_iq_compressor_selector(
    std::array<std::unique_ptr<iq_compressor>, NOF_COMPRESSION_TYPES_SUPPORTED> compressors)
{
  return std::make_unique<iq_compressor_selector>(std::move(compressors));
}
