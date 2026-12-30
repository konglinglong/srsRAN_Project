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

#include "srsran/fapi/message_validators.h"
#ifdef SRSRAN_USE_ZIG_FAPI
#include "srsran/zig/fapi.h"
#endif

namespace srsran {
namespace fapi {

/// \brief Helper validation function.
///
/// If the value is within the [min, max] range, returns true, otherwise false. If the validation fails, the given
/// report is filled.
template <typename Integer>
inline bool validate_field(Integer           min,
                           Integer           max,
                           Integer           value,
                           const char*       property,
                           message_type_id   msg_type,
                           unsigned          pdu_type,
                           validator_report& report)
{
  static_assert(std::is_integral<Integer>::value, "Integral required");

#ifdef SRSRAN_USE_ZIG_FAPI
  if (srsran_fapi_zig_in_range_i64(static_cast<int64_t>(value), static_cast<int64_t>(min), static_cast<int64_t>(max)) !=
      0) {
    return true;
  }
#else
  if (min <= value && value <= max) {
    return true;
  }
#endif

  report.append(value, std::make_pair(min, max), property, msg_type, pdu_type);
  return false;
}

/// \brief Helper validation function.
///
/// If the value is within the [min, max] range, returns true, otherwise false. If the validation fails, the given
/// report is filled.
template <typename Integer>
inline bool validate_field(Integer           min,
                           Integer           max,
                           Integer           value,
                           const char*       property,
                           message_type_id   msg_type,
                           validator_report& report)
{
  static_assert(std::is_integral<Integer>::value, "Integral required");

#ifdef SRSRAN_USE_ZIG_FAPI
  if (srsran_fapi_zig_in_range_i64(static_cast<int64_t>(value), static_cast<int64_t>(min), static_cast<int64_t>(max)) !=
      0) {
    return true;
  }
#else
  if (min <= value && value <= max) {
    return true;
  }
#endif

  report.append(value, std::make_pair(min, max), property, msg_type);
  return false;
}

/// \brief Helper validation function.
///
/// If expected_value matches value, returns true, otherwise false. If the validation fails, the given report is filled.
template <typename Integer>
inline bool validate_field_eq(Integer           expected_value,
                              Integer           value,
                              const char*       property,
                              message_type_id   msg_type,
                              unsigned          pdu_type,
                              validator_report& report)
{
  static_assert(std::is_integral<Integer>::value, "Integral required");

#ifdef SRSRAN_USE_ZIG_FAPI
  if (srsran_fapi_zig_equal_i64(static_cast<int64_t>(expected_value), static_cast<int64_t>(value)) != 0) {
    return true;
  }
#else
  if (expected_value == value) {
    return true;
  }
#endif

  report.append(value, property, msg_type, pdu_type);
  return false;
}

} // namespace fapi
} // namespace srsran
