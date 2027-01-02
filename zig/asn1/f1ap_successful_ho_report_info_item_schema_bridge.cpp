/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 *
 * Linker --wrap bridge for generated F1AP SuccessfulHOReportInformation-Item
 * schema codec (unbounded aligned OCTET STRING + extension-container guard).
 */

#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/asn1/f1ap/f1ap_ies.h"
#include "srsran/asn1/f1ap/f1ap_successful_ho_report_info_item_schema_bridge.h"
#include "srsran/asn1/generated_schema_adapters.h"
#include "srsran/asn1/schema_codec_bit_io.h"
#include <array>
#include <cstdint>

namespace {
constexpr uint32_t max_container_bytes = 4096U;
unsigned long      f1ap_successful_ho_report_info_item_schema_calls = 0;

uint32_t length_determinant_bytes(uint32_t len)
{
  if (len < 128U) {
    return 1U;
  }
  if (len < 16384U) {
    return 2U;
  }
  return 3U;
}
} // namespace

namespace asn1::f1ap {

unsigned long f1ap_successful_ho_report_info_item_schema_backend_calls()
{
  return f1ap_successful_ho_report_info_item_schema_calls;
}

} // namespace asn1::f1ap

extern "C" asn1::SRSASN_CODE
real_successful_ho_report_info_item_pack(const asn1::f1ap::successful_ho_report_info_item_s* self,
                                         asn1::bit_ref*                                      bref)
    asm("__real__ZNK4asn14f1ap32successful_ho_report_info_item_s4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE
wrap_successful_ho_report_info_item_pack(const asn1::f1ap::successful_ho_report_info_item_s* self,
                                         asn1::bit_ref*                                      bref)
    asm("__wrap__ZNK4asn14f1ap32successful_ho_report_info_item_s4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE
wrap_successful_ho_report_info_item_pack(const asn1::f1ap::successful_ho_report_info_item_s* self,
                                         asn1::bit_ref*                                      bref)
{
  if (not asn1::zig_codec_bridge_active() or self->ie_exts_present) {
    return real_successful_ho_report_info_item_pack(self, bref);
  }
  const uint32_t container_len = static_cast<uint32_t>(self->successful_ho_report_container.size());
  if (container_len > max_container_bytes) {
    return real_successful_ho_report_info_item_pack(self, bref);
  }
  std::array<uint8_t, max_container_bytes> container = {};
  uint32_t                                 idx       = 0;
  for (uint8_t b : self->successful_ho_report_container) {
    container[idx++] = b;
  }
  std::array<uint8_t, max_container_bytes + 8U> buf = {};
  uint32_t                                     len = 0;
  if (srsran::asn1_schema_adapters::pack_f1ap_successful_ho_report_info_item(
          buf.data(), buf.size(), 0U, container.data(), container_len, &len)
      != 0
      or len < 2U) {
    return real_successful_ho_report_info_item_pack(self, bref);
  }
  const auto rc = bref->pack(0U, 1);
  if (rc != asn1::SRSASN_SUCCESS) {
    return rc;
  }
  if (bref->align_bytes_zero() != asn1::SRSASN_SUCCESS) {
    return asn1::SRSASN_ERROR_ENCODE_FAIL;
  }
  ++f1ap_successful_ho_report_info_item_schema_calls;
  return asn1::schema_codec_io::pack_bits(*bref, buf.data() + 1, (len - 1U) * 8U);
}

extern "C" asn1::SRSASN_CODE
real_successful_ho_report_info_item_unpack(asn1::f1ap::successful_ho_report_info_item_s* self,
                                           asn1::cbit_ref*                                     bref)
    asm("__real__ZN4asn14f1ap32successful_ho_report_info_item_s6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE
wrap_successful_ho_report_info_item_unpack(asn1::f1ap::successful_ho_report_info_item_s* self,
                                           asn1::cbit_ref*                                     bref)
    asm("__wrap__ZN4asn14f1ap32successful_ho_report_info_item_s6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE
wrap_successful_ho_report_info_item_unpack(asn1::f1ap::successful_ho_report_info_item_s* self,
                                           asn1::cbit_ref*                                     bref)
{
  if (not asn1::zig_codec_bridge_active()) {
    return real_successful_ho_report_info_item_unpack(self, bref);
  }
  constexpr uint32_t                            tmp_cap = max_container_bytes + 8U;
  std::array<uint8_t, tmp_cap>                  tmp     = {};
  asn1::cbit_ref                                probe   = *bref;
  uint64_t                                      presence = 0;
  if (probe.unpack(presence, 1U) != asn1::SRSASN_SUCCESS or (presence & 1U) != 0U) {
    return real_successful_ho_report_info_item_unpack(self, bref);
  }
  if (probe.align_bytes() != asn1::SRSASN_SUCCESS) {
    return real_successful_ho_report_info_item_unpack(self, bref);
  }
  tmp[0]        = 0;
  uint32_t nbytes = 0;
  for (uint32_t i = 1; i < tmp_cap; ++i) {
    uint8_t byte = 0;
    if (probe.unpack(byte, 8U) != asn1::SRSASN_SUCCESS) {
      break;
    }
    tmp[i] = byte;
    ++nbytes;
  }
  std::array<uint8_t, max_container_bytes> out       = {};
  uint32_t                                 present   = 1;
  uint32_t                                 out_len   = 0;
  if (nbytes == 0
      or srsran::asn1_schema_adapters::unpack_f1ap_successful_ho_report_info_item(
             tmp.data(), nbytes + 1U, &present, out.data(), out.size(), &out_len)
             != 0
      or present != 0
      or out_len > max_container_bytes) {
    return real_successful_ho_report_info_item_unpack(self, bref);
  }
  const uint32_t det_bytes = length_determinant_bytes(out_len);
  asn1::cbit_ref advanced  = *bref;
  if (advanced.advance_bits(1U) != asn1::SRSASN_SUCCESS
      or advanced.align_bytes() != asn1::SRSASN_SUCCESS
      or advanced.advance_bytes(det_bytes + out_len) != asn1::SRSASN_SUCCESS) {
    return real_successful_ho_report_info_item_unpack(self, bref);
  }
  *bref                   = advanced;
  self->ie_exts_present   = false;
  self->successful_ho_report_container.from_bytes(srsran::span<const uint8_t>(out.data(), out_len));
  ++f1ap_successful_ho_report_info_item_schema_calls;
  return asn1::SRSASN_SUCCESS;
}
