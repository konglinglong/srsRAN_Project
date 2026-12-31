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

#include "srsran/ran/pdsch/pdsch_mcs.h"
#include "srsran/ran/sch/sch_mcs.h"
#include <array>
#ifdef SRSRAN_USE_ZIG_RAN
#include "srsran/zig/ran.h"
#endif

namespace srsran {

/// \brief Modulation and Code Scheme table identifiers for PUSCH.
///
/// The identifiers are inspired by TS38.331 Section as 6.3.2 (see field \e mcs-Table in various Information Elements).
/// For the actual tables and the selection procedure, see TS38.214 Section 6.1.4.1.
enum class pusch_mcs_table {
  /// Identifies MCS index table 1, TS38.214 Table 5.1.3.1-1.
  qam64 = 0,
  /// Identifies MCS index table 2, TS38.214 Table 5.1.3.1-2.
  qam256 = 1,
  /// Identifies MCS index table 3, TS38.214 Table 5.1.3.1-3.
  qam64LowSe = 2,
};

/// Convert PUSCH MCS table to string.
constexpr const char* pusch_mcs_table_to_string(pusch_mcs_table table)
{
  switch (table) {
    case pusch_mcs_table::qam64:
      return "qam64";
    case pusch_mcs_table::qam256:
      return "qam256";
    case pusch_mcs_table::qam64LowSe:
      return "qam64LowSe";
    default:
      break;
  }
  return "invalid";
}

/// \brief Gets the Modulation and Coding Scheme configuration for PUSCH.
///
/// Reserved target code rates and spectral efficiencies are indicated with zero.
///
/// \param[in] table                  MCS table.
/// \param[in] index                  MCS index.
/// \param[in] use_transform_precoder Set to true if transform precoding is enabled.
/// \param[in] tp_pi2bpsk_present     Set to true if higher layer parameter \e tp-pi2BPSK is enabled. See TS38.331
///                                   Section 6.3.2 Information Element \e PUSCH-Config for more information.
/// \return Modulation and Coding Scheme parameters.
inline sch_mcs_description
pusch_mcs_get_config(pusch_mcs_table table, sch_mcs_index index, bool use_transform_precoder, bool tp_pi2bpsk_present)
{
#ifdef SRSRAN_USE_ZIG_RAN
  srsran_ran_zig_mcs_config out{};
  srsran_ran_zig_pusch_mcs_config(static_cast<unsigned>(table),
                                  index.to_uint(),
                                  use_transform_precoder ? 1 : 0,
                                  tp_pi2bpsk_present ? 1 : 0,
                                  &out);
  return sch_mcs_description{static_cast<modulation_scheme>(out.modulation), out.target_code_rate};
#else
  // TS38.214 Table 6.1.4.1-1.
  static constexpr std::array<sch_mcs_description, 32> MCS_INDEX_TABLE_1_TP = {
      {{modulation_scheme::PI_2_BPSK, 240.0F}, {modulation_scheme::PI_2_BPSK, 314.0F},
       {modulation_scheme::QPSK, 193.0F},      {modulation_scheme::QPSK, 251.0F},
       {modulation_scheme::QPSK, 308.0F},      {modulation_scheme::QPSK, 379.0F},
       {modulation_scheme::QPSK, 449.0F},      {modulation_scheme::QPSK, 526.0F},
       {modulation_scheme::QPSK, 602.0F},      {modulation_scheme::QPSK, 679.0F},
       {modulation_scheme::QAM16, 340.0F},     {modulation_scheme::QAM16, 378.0F},
       {modulation_scheme::QAM16, 434.0F},     {modulation_scheme::QAM16, 490.0F},
       {modulation_scheme::QAM16, 553.0F},     {modulation_scheme::QAM16, 616.0F},
       {modulation_scheme::QAM16, 658.0F},     {modulation_scheme::QAM64, 466.0F},
       {modulation_scheme::QAM64, 517.0F},     {modulation_scheme::QAM64, 567.0F},
       {modulation_scheme::QAM64, 616.0F},     {modulation_scheme::QAM64, 666.0F},
       {modulation_scheme::QAM64, 719.0F},     {modulation_scheme::QAM64, 772.0F},
       {modulation_scheme::QAM64, 822.0F},     {modulation_scheme::QAM64, 873.0F},
       {modulation_scheme::QAM64, 910.0F},     {modulation_scheme::QAM64, 948.0F},
       {modulation_scheme::PI_2_BPSK, 0.0F},   {modulation_scheme::QPSK, 0.0F},
       {modulation_scheme::QAM16, 0.0F},       {modulation_scheme::QAM64, 0.0F}}};

  // TS38.214 Table 6.1.4.1-2.
  static constexpr std::array<sch_mcs_description, 32> MCS_INDEX_TABLE_2_TP = {
      {{modulation_scheme::PI_2_BPSK, 60.0F},  {modulation_scheme::PI_2_BPSK, 80.0F},
       {modulation_scheme::PI_2_BPSK, 100.0F}, {modulation_scheme::PI_2_BPSK, 128.0F},
       {modulation_scheme::PI_2_BPSK, 156.0F}, {modulation_scheme::PI_2_BPSK, 198.0F},
       {modulation_scheme::QPSK, 120.0F},      {modulation_scheme::QPSK, 157.0F},
       {modulation_scheme::QPSK, 193.0F},      {modulation_scheme::QPSK, 251.0F},
       {modulation_scheme::QPSK, 308.0F},      {modulation_scheme::QPSK, 379.0F},
       {modulation_scheme::QPSK, 449.0F},      {modulation_scheme::QPSK, 526.0F},
       {modulation_scheme::QPSK, 602.0F},      {modulation_scheme::QPSK, 679.0F},
       {modulation_scheme::QAM16, 378.0F},     {modulation_scheme::QAM16, 434.0F},
       {modulation_scheme::QAM16, 490.0F},     {modulation_scheme::QAM16, 553.0F},
       {modulation_scheme::QAM16, 616.0F},     {modulation_scheme::QAM16, 658.0F},
       {modulation_scheme::QAM16, 699.0F},     {modulation_scheme::QAM16, 772.0F},
       {modulation_scheme::QAM64, 567.0F},     {modulation_scheme::QAM64, 616.0F},
       {modulation_scheme::QAM64, 666.0F},     {modulation_scheme::QAM64, 772.0F},
       {modulation_scheme::PI_2_BPSK, 0.0F},   {modulation_scheme::QPSK, 0.0F},
       {modulation_scheme::QAM16, 0.0F},       {modulation_scheme::QAM64, 0.0F}}};

  // Use PDSCH tables if no transform precoding is selected.
  if (!use_transform_precoder || (table == pusch_mcs_table::qam256)) {
    return pdsch_mcs_get_config(static_cast<pdsch_mcs_table>(table), index);
  }

  // Return the MCS configuration from the selected table.
  sch_mcs_description result = {};
  switch (table) {
    case pusch_mcs_table::qam64:
      result = MCS_INDEX_TABLE_1_TP[index.to_uint()];
      break;
    case pusch_mcs_table::qam64LowSe:
      result = MCS_INDEX_TABLE_2_TP[index.to_uint()];
      break;
    default:
      break;
  }

  if (result.modulation == modulation_scheme::PI_2_BPSK && !tp_pi2bpsk_present) {
    result.modulation = modulation_scheme::QPSK;
    result.target_code_rate /= 2;
  }

  return result;
#endif
}

} // namespace srsran
