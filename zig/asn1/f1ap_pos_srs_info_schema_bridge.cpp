/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 *
 * Linker --wrap bridge for generated F1AP PosSRSInfo schema codec.
 */

#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/asn1/f1ap/f1ap_ies.h"
#include "srsran/asn1/f1ap/f1ap_pos_srs_info_schema_bridge.h"
#include "srsran/asn1/generated_schema_adapters.h"
#include <cstdint>

namespace {
unsigned long f1ap_pos_srs_info_schema_calls = 0;
constexpr uint32_t pos_srs_res_id_bits = 6;
constexpr uint32_t pos_srs_info_bits  = 1 + pos_srs_res_id_bits;
} // namespace

namespace asn1::f1ap {

unsigned long f1ap_pos_srs_info_schema_backend_calls()
{
  return f1ap_pos_srs_info_schema_calls;
}

} // namespace asn1::f1ap

extern "C" asn1::SRSASN_CODE real_pos_srs_info_pack(const asn1::f1ap::pos_srs_info_s* self, asn1::bit_ref* bref)
    asm("__real__ZNK4asn14f1ap14pos_srs_info_s4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE wrap_pos_srs_info_pack(const asn1::f1ap::pos_srs_info_s* self, asn1::bit_ref* bref)
    asm("__wrap__ZNK4asn14f1ap14pos_srs_info_s4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE wrap_pos_srs_info_pack(const asn1::f1ap::pos_srs_info_s* self, asn1::bit_ref* bref)
{
  if (not asn1::zig_codec_bridge_active()) {
    return real_pos_srs_info_pack(self, bref);
  }
  uint8_t  buf[4] = {};
  uint32_t len    = 0;
  if (srsran::asn1_schema_adapters::pack_f1ap_pos_srs_info(
          buf, sizeof(buf), self->ext ? 1U : 0U, self->pos_srs_res_id, &len) != 0) {
    return real_pos_srs_info_pack(self, bref);
  }
  ++f1ap_pos_srs_info_schema_calls;
  for (uint32_t i = 0; i != pos_srs_info_bits; ++i) {
    const uint64_t bit = (buf[i / 8U] >> (7U - (i % 8U))) & 1U;
    const auto     rc  = bref->pack(bit, 1);
    if (rc != asn1::SRSASN_SUCCESS) {
      return rc;
    }
  }
  return asn1::SRSASN_SUCCESS;
}

extern "C" asn1::SRSASN_CODE real_pos_srs_info_unpack(asn1::f1ap::pos_srs_info_s* self, asn1::cbit_ref* bref)
    asm("__real__ZN4asn14f1ap14pos_srs_info_s6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE wrap_pos_srs_info_unpack(asn1::f1ap::pos_srs_info_s* self, asn1::cbit_ref* bref)
    asm("__wrap__ZN4asn14f1ap14pos_srs_info_s6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE wrap_pos_srs_info_unpack(asn1::f1ap::pos_srs_info_s* self, asn1::cbit_ref* bref)
{
  if (not asn1::zig_codec_bridge_active()) {
    return real_pos_srs_info_unpack(self, bref);
  }
  uint8_t        tmp[2] = {};
  uint32_t       nbytes = 0;
  asn1::cbit_ref probe  = *bref;
  for (uint32_t i = 0; i != sizeof(tmp); ++i) {
    uint8_t byte = 0;
    if (probe.unpack(byte, 8) != asn1::SRSASN_SUCCESS) {
      break;
    }
    tmp[nbytes++] = byte;
  }
  uint32_t ext   = 0;
  int64_t  value = 0;
  if (nbytes == 0
      or srsran::asn1_schema_adapters::unpack_f1ap_pos_srs_info(tmp, nbytes, &ext, &value) != 0) {
    return real_pos_srs_info_unpack(self, bref);
  }
  if (bref->advance_bits(pos_srs_info_bits) != asn1::SRSASN_SUCCESS) {
    return real_pos_srs_info_unpack(self, bref);
  }
  self->ext            = ext != 0;
  self->pos_srs_res_id = static_cast<uint8_t>(value);
  ++f1ap_pos_srs_info_schema_calls;
  return asn1::SRSASN_SUCCESS;
}
