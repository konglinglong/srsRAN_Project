/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 *
 * Linker --wrap bridge for generated F1AP NR-CGI schema codec (fixed OCTET STRING
 * + fixed BIT STRING + extension-container presence guard).
 */

#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/asn1/f1ap/f1ap_ies.h"
#include "srsran/asn1/f1ap/f1ap_nr_cgi_schema_bridge.h"
#include "srsran/asn1/generated_schema_adapters.h"
#include <cstdint>

namespace {
unsigned long f1ap_nr_cgi_schema_calls = 0;
constexpr uint32_t nr_cgi_prefix_bits = 2; // ext + iE-Extensions presence
constexpr uint32_t nr_cgi_tail_bits   = 60; // 3 octets PLMN + 36 bits NR-CGI
constexpr uint32_t nr_cgi_total_bits  = 8 + nr_cgi_tail_bits;

void put_bit(uint8_t* buf, uint32_t idx, uint64_t bit)
{
  if ((bit & 1U) != 0U) {
    buf[idx / 8U] |= static_cast<uint8_t>(1U << (7U - (idx % 8U)));
  }
}

uint64_t get_bit(const uint8_t* buf, uint32_t idx)
{
  return (buf[idx / 8U] >> (7U - (idx % 8U))) & 1U;
}
} // namespace

namespace asn1::f1ap {

unsigned long f1ap_nr_cgi_schema_backend_calls()
{
  return f1ap_nr_cgi_schema_calls;
}

} // namespace asn1::f1ap

extern "C" asn1::SRSASN_CODE real_nr_cgi_pack(const asn1::f1ap::nr_cgi_s* self, asn1::bit_ref* bref)
    asm("__real__ZNK4asn14f1ap8nr_cgi_s4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE wrap_nr_cgi_pack(const asn1::f1ap::nr_cgi_s* self, asn1::bit_ref* bref)
    asm("__wrap__ZNK4asn14f1ap8nr_cgi_s4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE wrap_nr_cgi_pack(const asn1::f1ap::nr_cgi_s* self, asn1::bit_ref* bref)
{
  if (not asn1::zig_codec_bridge_active()) {
    return real_nr_cgi_pack(self, bref);
  }
  uint8_t  buf[12] = {};
  uint32_t len     = 0;
  if (srsran::asn1_schema_adapters::pack_f1ap_nr_cgi(buf,
                                                    sizeof(buf),
                                                    self->ext ? 1U : 0U,
                                                    self->ie_exts_present ? 1U : 0U,
                                                    self->plmn_id.data(),
                                                    self->nr_cell_id.data(),
                                                    &len)
      != 0) {
    return real_nr_cgi_pack(self, bref);
  }
  if ((nr_cgi_total_bits + 7U) / 8U > len) {
    return real_nr_cgi_pack(self, bref);
  }
  ++f1ap_nr_cgi_schema_calls;
  for (uint32_t i = 0; i != nr_cgi_prefix_bits; ++i) {
    const auto rc = bref->pack(get_bit(buf, i), 1);
    if (rc != asn1::SRSASN_SUCCESS) {
      return rc;
    }
  }
  if (bref->align_bytes_zero() != asn1::SRSASN_SUCCESS) {
    return asn1::SRSASN_ERROR_ENCODE_FAIL;
  }
  for (uint32_t i = 0; i != nr_cgi_tail_bits; ++i) {
    const auto rc = bref->pack(get_bit(buf, 8U + i), 1);
    if (rc != asn1::SRSASN_SUCCESS) {
      return rc;
    }
  }
  return asn1::SRSASN_SUCCESS;
}

extern "C" asn1::SRSASN_CODE real_nr_cgi_unpack(asn1::f1ap::nr_cgi_s* self, asn1::cbit_ref* bref)
    asm("__real__ZN4asn14f1ap8nr_cgi_s6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE wrap_nr_cgi_unpack(asn1::f1ap::nr_cgi_s* self, asn1::cbit_ref* bref)
    asm("__wrap__ZN4asn14f1ap8nr_cgi_s6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE wrap_nr_cgi_unpack(asn1::f1ap::nr_cgi_s* self, asn1::cbit_ref* bref)
{
  if (not asn1::zig_codec_bridge_active()) {
    return real_nr_cgi_unpack(self, bref);
  }
  uint8_t        buf[12] = {};
  asn1::cbit_ref probe   = *bref;
  for (uint32_t i = 0; i != nr_cgi_prefix_bits; ++i) {
    uint64_t bit = 0;
    if (probe.unpack(bit, 1) != asn1::SRSASN_SUCCESS) {
      return real_nr_cgi_unpack(self, bref);
    }
    put_bit(buf, i, bit);
  }
  if (probe.align_bytes() != asn1::SRSASN_SUCCESS) {
    return real_nr_cgi_unpack(self, bref);
  }
  for (uint32_t i = 0; i != nr_cgi_tail_bits; ++i) {
    uint64_t bit = 0;
    if (probe.unpack(bit, 1) != asn1::SRSASN_SUCCESS) {
      return real_nr_cgi_unpack(self, bref);
    }
    put_bit(buf, 8U + i, bit);
  }
  uint32_t ext     = 0;
  uint32_t present = 0;
  uint8_t  plmn[3] = {};
  uint8_t  cell[5] = {};
  if (srsran::asn1_schema_adapters::unpack_f1ap_nr_cgi(buf, 9, &ext, &present, plmn, cell) != 0) {
    return real_nr_cgi_unpack(self, bref);
  }
  asn1::cbit_ref advanced = *bref;
  if (advanced.advance_bits(nr_cgi_prefix_bits) != asn1::SRSASN_SUCCESS
      or advanced.align_bytes() != asn1::SRSASN_SUCCESS
      or advanced.advance_bits(nr_cgi_tail_bits) != asn1::SRSASN_SUCCESS) {
    return real_nr_cgi_unpack(self, bref);
  }
  *bref                   = advanced;
  self->ext               = ext != 0;
  self->ie_exts_present   = false;
  for (uint32_t i = 0; i != 3; ++i) {
    self->plmn_id[i] = plmn[i];
  }
  for (uint32_t i = 0; i != 5; ++i) {
    self->nr_cell_id.data()[i] = cell[i];
  }
  ++f1ap_nr_cgi_schema_calls;
  return asn1::SRSASN_SUCCESS;
}
