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

#include "srsran/ran/csi_report/csi_report_on_pucch_helpers.h"
#include "csi_report_on_puxch_helpers.h"
#include "srsran/ran/csi_report/csi_report_config_helpers.h"
#include "srsran/ran/csi_report/csi_report_configuration.h"
#include "srsran/ran/csi_report/csi_report_data.h"
#include "srsran/ran/csi_report/csi_report_on_puxch_utils.h"
#include "srsran/support/error_handling.h"
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

using namespace srsran;

#ifndef SRSRAN_USE_ZIG_RAN
static units::bits get_csi_report_pucch_size_cri_ri_li_pmi_cqi(const csi_report_configuration& config,
                                                               csi_report_data::ri_type        ri)
{
#ifdef SRSRAN_USE_ZIG_RAN
  uint32_t  count = 0;
  const int rc    = srsran_ran_zig_csi_report_pucch_size_for_ri(static_cast<uint8_t>(config.pmi_codebook),
                                                                static_cast<uint8_t>(config.quantities),
                                                                static_cast<uint32_t>(config.ri_restriction.count()),
                                                                config.nof_csi_rs_resources,
                                                                static_cast<uint8_t>(ri.value()),
                                                                &count);
  srsran_assert(rc == 0, "Invalid CSI PUCCH rank report size calculation (error code {}).", rc);
  return units::bits(count);
#else
  // Counts number of bits following the order in TS38.212 Table 6.3.1.1.2-7.
  unsigned count = 0;

  // Gets RI, LI, CQI and CRI field sizes.
  ri_li_cqi_cri_sizes sizes =
      get_ri_li_cqi_cri_sizes(config.pmi_codebook, config.ri_restriction, ri, config.nof_csi_rs_resources);

  // CRI.
  count += sizes.cri;

  // RI.
  count += sizes.ri;

  // LI.
  if (config.quantities == csi_report_quantities::cri_ri_li_pmi_cqi) {
    count += sizes.li;
  }

  // Ignore padding.

  // PMI.
  if ((config.quantities == csi_report_quantities::cri_ri_pmi_cqi) ||
      (config.quantities == csi_report_quantities::cri_ri_li_pmi_cqi)) {
    count += csi_report_get_size_pmi(config.pmi_codebook, ri);
  }

  // Wideband CQI ...
  if ((config.quantities == csi_report_quantities::cri_ri_pmi_cqi) ||
      (config.quantities == csi_report_quantities::cri_ri_cqi) ||
      (config.quantities == csi_report_quantities::cri_ri_li_pmi_cqi)) {
    // For the first TB.
    count += sizes.wideband_cqi_first_tb;

    // For the second TB.
    count += sizes.wideband_cqi_second_tb;
  }

  return units::bits{count};
#endif
}

#endif

static csi_report_data csi_report_unpack_pucch_cri_ri_li_pmi_cqi(const csi_report_packed&        packed,
                                                                 const csi_report_configuration& config)
{
#ifdef SRSRAN_USE_ZIG_RAN
  csi_report_data data{.valid = true};
  csi_report_size csi_report_size = get_csi_report_pucch_size(config);
  srsran_assert(csi_report_size.part1_size <= csi_report_max_size,
                "The report size (i.e., {}) exceeds the maximum report size (i.e., {}).",
                csi_report_size.part1_size,
                csi_report_max_size);
  srsran_assert(packed.size() == csi_report_size.part1_size.value(),
                "The number of packed bits (i.e., {}) is not equal to the CSI report size (i.e., {}).",
                units::bits(packed.size()),
                csi_report_size.part1_size);

  uint8_t restriction_mask = 0;
  for (unsigned i = 0; i != config.ri_restriction.size() && i != 8; ++i) {
    if (config.ri_restriction.test(i)) {
      restriction_mask |= static_cast<uint8_t>(1U << i);
    }
  }
  const uint64_t raw_bits = packed.empty() ? 0ULL : packed.to_uint64();
  srsran_ran_zig_csi_report_pucch_unpack_result zig_result{};
  const int rc = srsran_ran_zig_csi_report_unpack_pucch(raw_bits,
                                                        static_cast<uint32_t>(packed.size()),
                                                        static_cast<uint8_t>(config.pmi_codebook),
                                                        static_cast<uint8_t>(config.quantities),
                                                        restriction_mask,
                                                        static_cast<uint32_t>(config.ri_restriction.count()),
                                                        config.nof_csi_rs_resources,
                                                        &zig_result);
  if (rc == 4) {
    srsran_assert(false,
                  "Packed RI, i.e., {}, is out of bounds given the number of allowed rank values, i.e., {}.",
                  zig_result.packed_ri,
                  config.ri_restriction.count());
  }
  if (rc == 2) {
    srsran_assert(false,
                  "The report size (i.e., {}) must be equal to or greater than the report size without padding (i.e., {}).",
                  units::bits(zig_result.part1_size),
                  units::bits(zig_result.size_without_padding));
  }
  if (rc == 3) {
    srsran_assert(false,
                  "The number of read bits (i.e., {}) is not equal to the CSI report size (i.e., {})",
                  units::bits(zig_result.final_count),
                  units::bits(zig_result.part1_size));
  }
  srsran_assert(rc == 0, "Invalid CSI PUCCH unpack (error code {}).", rc);

  data.cri.emplace(zig_result.cri);
  const unsigned ri_uint = zig_result.ri;
  data.ri.emplace(ri_uint);
  if (zig_result.has_li != 0) {
    data.li.emplace(zig_result.li);
  }
  if (zig_result.has_pmi != 0) {
    if (zig_result.pmi_kind == 0) {
      csi_report_pmi::two_antenna_port pmi;
      pmi.pmi = zig_result.pmi_two;
      data.pmi.emplace(csi_report_pmi{pmi});
    } else {
      csi_report_pmi::typeI_single_panel_4ports_mode1 pmi;
      pmi.i_1_1 = zig_result.pmi_i_1_1;
      if (zig_result.pmi_has_i_1_3 != 0) {
        pmi.i_1_3.emplace(zig_result.pmi_i_1_3);
      }
      pmi.i_2 = zig_result.pmi_i_2;
      data.pmi.emplace(csi_report_pmi{pmi});
    }
  }
  if (zig_result.has_first_tb_cqi != 0) {
    data.first_tb_wideband_cqi.emplace(zig_result.first_tb_cqi);
  }
  if (zig_result.has_second_tb_cqi != 0) {
    data.second_tb_wideband_cqi.emplace(zig_result.second_tb_cqi);
  }
  return data;
#else

  csi_report_data data{.valid = true};

  // Validate input size.
  csi_report_size csi_report_size = get_csi_report_pucch_size(config);
  srsran_assert(csi_report_size.part1_size <= csi_report_max_size,
                "The report size (i.e., {}) exceeds the maximum report size (i.e., {}).",
                csi_report_size.part1_size,
                csi_report_max_size);

  // Verify the CSI payload size.
  srsran_assert(packed.size() == csi_report_size.part1_size.value(),
                "The number of packed bits (i.e., {}) is not equal to the CSI report size (i.e., {}).",
                units::bits(packed.size()),
                csi_report_size.part1_size);

  // Gets RI, LI, CQI and CRI field sizes as the rank was one.
  ri_li_cqi_cri_sizes sizes =
      get_ri_li_cqi_cri_sizes(config.pmi_codebook, config.ri_restriction, 1U, config.nof_csi_rs_resources);

  // Unpacks bits following the order in TS38.212 Table 6.3.1.1.2-7.
  unsigned count = 0;

  // CRI.
  unsigned cri = 0;
  if (sizes.cri > 0) {
    cri = packed.extract(count, sizes.cri);
  }
  data.cri.emplace(cri);
  count += sizes.cri;

  // RI.
  csi_report_data::ri_type ri = csi_report_unpack_ri(packed.slice(count, count + sizes.ri), config.ri_restriction);
  data.ri.emplace(ri.to_uint());
  count += sizes.ri;

  // LI.
  if (config.quantities == csi_report_quantities::cri_ri_li_pmi_cqi) {
    // Gets RI, LI, CQI and CRI field sizes.
    ri_li_cqi_cri_sizes sizes_ri =
        get_ri_li_cqi_cri_sizes(config.pmi_codebook, config.ri_restriction, ri, config.nof_csi_rs_resources);

    unsigned li = 0;
    if (sizes_ri.li != 0) {
      li = packed.extract(count, sizes_ri.li);
    }

    data.li.emplace(li);
    count += sizes_ri.li;
  }

  // Padding.
  units::bits csi_report_size_ri = get_csi_report_pucch_size_cri_ri_li_pmi_cqi(config, ri);
  srsran_assert(
      csi_report_size.part1_size >= csi_report_size_ri,
      "The report size (i.e., {}) must be equal to or greater than the report size without padding (i.e., {}).",
      csi_report_size.part1_size,
      csi_report_size_ri);
  count += csi_report_size.part1_size.value() - csi_report_size_ri.value();

  // PMI.
  if ((config.quantities == csi_report_quantities::cri_ri_pmi_cqi) ||
      (config.quantities == csi_report_quantities::cri_ri_li_pmi_cqi)) {
    unsigned pmi_size = csi_report_get_size_pmi(config.pmi_codebook, ri);

    if (pmi_size != 0) {
      data.pmi.emplace(csi_report_unpack_pmi(packed.slice(count, count + pmi_size), config.pmi_codebook, ri));
      count += pmi_size;
    }
  }

  // Wideband CQI ...
  if ((config.quantities == csi_report_quantities::cri_ri_pmi_cqi) ||
      (config.quantities == csi_report_quantities::cri_ri_cqi) ||
      (config.quantities == csi_report_quantities::cri_ri_li_pmi_cqi)) {
    // For the first TB.
    data.first_tb_wideband_cqi.emplace(
        csi_report_unpack_wideband_cqi(packed.slice(count, count + sizes.wideband_cqi_first_tb)));
    count += sizes.wideband_cqi_first_tb;

    // For the second TB.
    if (sizes.wideband_cqi_second_tb != 0) {
      data.second_tb_wideband_cqi.emplace(
          csi_report_unpack_wideband_cqi(packed.slice(count, count + sizes.wideband_cqi_second_tb)));
      count += sizes.wideband_cqi_second_tb;
    }
  }

  srsran_assert(count == csi_report_size.part1_size.value(),
                "The number of read bits (i.e., {}) is not equal to the CSI report size (i.e., {})",
                units::bits(count),
                csi_report_size.part1_size);

  return data;
#endif
}

#ifndef SRSRAN_USE_ZIG_RAN
/// Gets the CSI report size in function of the RI.
static units::bits get_csi_report_size_ri(const csi_report_configuration& config, csi_report_data::ri_type ri)
{
  switch (config.quantities) {
    case csi_report_quantities::cri_ri_pmi_cqi:
    case csi_report_quantities::cri_ri_cqi:
    case csi_report_quantities::cri_ri_li_pmi_cqi:
      return get_csi_report_pucch_size_cri_ri_li_pmi_cqi(config, ri);
    case csi_report_quantities::other:
    default:
      return units::bits{0};
  }
}

#endif

csi_report_size srsran::get_csi_report_pucch_size(const csi_report_configuration& config)
{
  srsran_assert(!config.subband.has_value(), "Subbands CSI reports are not supported on PUCCH.");
#ifdef SRSRAN_USE_ZIG_RAN
  uint32_t  part1_size = 0;
  const int rc         = srsran_ran_zig_csi_report_pucch_part1_size(static_cast<uint8_t>(config.pmi_codebook),
                                                                    static_cast<uint8_t>(config.quantities),
                                                                    static_cast<uint32_t>(config.ri_restriction.count()),
                                                                    config.nof_csi_rs_resources,
                                                                    &part1_size);
  if (rc == 1) {
    srsran_assert(false,
                  "The RI restriction field (i.e., {}) must have at least one true value.",
                  config.ri_restriction);
  }
  if (rc == 2) {
    constexpr interval<unsigned, true> nof_csi_res_range(1, 64);
    srsran_assert(false,
                  "The number of CSI-RS resources in the resource set, i.e., {} exceeds the valid range {}.",
                  config.nof_csi_rs_resources,
                  nof_csi_res_range);
  }
  srsran_assert(rc == 0, "Invalid CSI PUCCH report size calculation (error code {}).", rc);
  return {.part1_size         = units::bits(part1_size),
          .part2_correspondence = {},
          .part2_min_size       = units::bits(0),
          .part2_max_size       = units::bits(0)};
#else
  using namespace units::literals;

  unsigned nof_csi_antenna_ports = csi_report_get_nof_csi_rs_antenna_ports(config.pmi_codebook);

  // Case for wideband PMI and CQI, TS38.214 Table 6.3.1.1.2-7.
  if (!config.subband.has_value()) {
    units::bits csi_report_size(0);

    // For each possible RI, find the largest CSI report size.
    for (unsigned ri = 1, ri_end = nof_csi_antenna_ports + 1; ri != ri_end; ++ri) {
      csi_report_size = std::max(csi_report_size, get_csi_report_size_ri(config, ri));
    }

    return {
        .part1_size = csi_report_size, .part2_correspondence = {}, .part2_min_size = 0_bits, .part2_max_size = 0_bits};
  }

  return {};
#endif
}

bool srsran::validate_pucch_csi_payload(const csi_report_packed& packed, const csi_report_configuration& config)
{
  // CSI report configuration is invalid.
  if (!is_valid(config)) {
    return false;
  }
#ifdef SRSRAN_USE_ZIG_RAN
  const uint64_t raw_bits = packed.empty() ? 0ULL : packed.to_uint64();
  uint32_t       valid    = 0;
  const int      rc       = srsran_ran_zig_csi_report_validate_pucch_payload(raw_bits,
                                                                              static_cast<uint32_t>(packed.size()),
                                                                              static_cast<uint8_t>(config.pmi_codebook),
                                                                              static_cast<uint8_t>(config.quantities),
                                                                              static_cast<uint32_t>(config.ri_restriction.count()),
                                                                              config.nof_csi_rs_resources,
                                                                              &valid);
  return rc == 0 and valid != 0;
#else
  // The number of packed bits does not match the expected CSI report size.
  if (packed.size() != get_csi_report_pucch_size(config).part1_size.value()) {
    return false;
  }

  ri_li_cqi_cri_sizes sizes =
      get_ri_li_cqi_cri_sizes(config.pmi_codebook, config.ri_restriction, 1U, config.nof_csi_rs_resources);
  unsigned ri_packed = packed.extract(sizes.cri, sizes.ri);

  // The RI is out of bounds given the number of allowed rank values.
  if (ri_packed >= config.ri_restriction.count()) {
    return false;
  }

  return true;
#endif
}

csi_report_data srsran::csi_report_unpack_pucch(const csi_report_packed& packed, const csi_report_configuration& config)
{
  srsran_assert(config.pmi_codebook != pmi_codebook_type::other, "Unsupported PMI codebook type.");

  srsran_assert((config.pmi_codebook == pmi_codebook_type::one) ||
                    (config.ri_restriction.size() >= csi_report_get_nof_csi_rs_antenna_ports(config.pmi_codebook)),
                "The RI restriction set size, i.e., {}, is smaller than the number of CSI-RS ports, i.e., {}.",
                config.ri_restriction.size(),
                csi_report_get_nof_csi_rs_antenna_ports(config.pmi_codebook));

  srsran_assert(
      (config.pmi_codebook == pmi_codebook_type::one) ||
          (config.ri_restriction.find_highest() <
           static_cast<int>(csi_report_get_nof_csi_rs_antenna_ports(config.pmi_codebook))),
      "The RI restriction set, i.e., {}, allows higher rank values than the number of CSI-RS ports, i.e., {}.",
      config.ri_restriction,
      csi_report_get_nof_csi_rs_antenna_ports(config.pmi_codebook));

  // Select unpacking depending on the CSI report quantities.
  switch (config.quantities) {
    case csi_report_quantities::cri_ri_pmi_cqi:
    case csi_report_quantities::cri_ri_cqi:
    case csi_report_quantities::cri_ri_li_pmi_cqi:
      return csi_report_unpack_pucch_cri_ri_li_pmi_cqi(packed, config);
    case csi_report_quantities::other:
    default:
      report_error("Invalid CSI report quantities.");
  }
}
