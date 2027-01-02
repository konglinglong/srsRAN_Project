/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 *
 * Linker --wrap bridge for generated E1AP DRB-Failed-Item-NG-RAN composite
 * schema codec containing a nested E1AP Cause generated schema.
 */

#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/asn1/e1ap/e1ap_drb_failed_item_schema_bridge.h"
#include "srsran/asn1/e1ap/e1ap_ies.h"
#include "srsran/asn1/generated_schema_adapters.h"
#include <cstdint>

namespace {

using asn1::e1ap::cause_c;

unsigned long e1ap_drb_failed_item_schema_calls = 0;

struct e1ap_cause_spec {
  uint32_t nof_types;
  uint32_t nof_exts;
};

constexpr e1ap_cause_spec cause_specs[] = {
    {40, 15}, // radioNetwork
    {3, 1},   // transport
    {7, 0},   // protocol
    {5, 0},   // misc
};

uint32_t ceil_log2_u32(uint32_t v)
{
  if (v <= 1) {
    return 0;
  }
  uint32_t x    = v - 1;
  uint32_t bits = 0;
  while (x > 0) {
    x >>= 1;
    ++bits;
  }
  return bits;
}

bool cause_to_fields(const cause_c& cause, uint32_t& choice, uint32_t& value)
{
  switch (cause.type()) {
    case cause_c::types_opts::radio_network:
      choice = 0;
      value  = static_cast<uint32_t>(cause.radio_network().value);
      return true;
    case cause_c::types_opts::transport:
      choice = 1;
      value  = static_cast<uint32_t>(cause.transport().value);
      return true;
    case cause_c::types_opts::protocol:
      choice = 2;
      value  = static_cast<uint32_t>(cause.protocol().value);
      return true;
    case cause_c::types_opts::misc:
      choice = 3;
      value  = static_cast<uint32_t>(cause.misc().value);
      return true;
    default:
      return false;
  }
}

bool fields_to_cause(uint32_t choice, uint32_t value, cause_c& cause)
{
  if (choice >= (sizeof(cause_specs) / sizeof(cause_specs[0])) or value >= cause_specs[choice].nof_types) {
    return false;
  }
  switch (choice) {
    case 0:
      cause.set_radio_network() = static_cast<asn1::e1ap::cause_radio_network_opts::options>(value);
      return true;
    case 1:
      cause.set_transport() = static_cast<asn1::e1ap::cause_transport_opts::options>(value);
      return true;
    case 2:
      cause.set_protocol() = static_cast<asn1::e1ap::cause_protocol_opts::options>(value);
      return true;
    case 3:
      cause.set_misc() = static_cast<asn1::e1ap::cause_misc_opts::options>(value);
      return true;
    default:
      return false;
  }
}

uint32_t cause_encoded_bits(uint32_t choice, uint32_t value)
{
  const e1ap_cause_spec spec      = cause_specs[choice];
  const uint32_t        nof_noext = spec.nof_types - spec.nof_exts;
  const uint32_t        enum_bits = value < nof_noext ? (1U + ceil_log2_u32(nof_noext)) : (1U + 7U);
  return 3U + enum_bits;
}

uint32_t drb_item_bits(uint32_t choice, uint32_t value)
{
  // ext(1) + presence(1) + drb_id ext(1) + drb_id(5) + nested cause
  return 3U + 5U + cause_encoded_bits(choice, value);
}

uint64_t get_bit(const uint8_t* buf, uint32_t idx)
{
  return (buf[idx / 8U] >> (7U - (idx % 8U))) & 1U;
}

} // namespace

namespace asn1::e1ap {

unsigned long e1ap_drb_failed_item_schema_backend_calls()
{
  return e1ap_drb_failed_item_schema_calls;
}

} // namespace asn1::e1ap

extern "C" asn1::SRSASN_CODE real_drb_failed_item_pack(const asn1::e1ap::drb_failed_item_ng_ran_s* self,
                                                        asn1::bit_ref*                               bref)
    asm("__real__ZNK4asn14e1ap24drb_failed_item_ng_ran_s4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE wrap_drb_failed_item_pack(const asn1::e1ap::drb_failed_item_ng_ran_s* self,
                                                        asn1::bit_ref*                               bref)
    asm("__wrap__ZNK4asn14e1ap24drb_failed_item_ng_ran_s4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE wrap_drb_failed_item_pack(const asn1::e1ap::drb_failed_item_ng_ran_s* self,
                                                        asn1::bit_ref*                               bref)
{
  if (not asn1::zig_codec_bridge_active() or self->ie_exts_present) {
    return real_drb_failed_item_pack(self, bref);
  }
  uint32_t choice = 0;
  uint32_t value  = 0;
  if (not cause_to_fields(self->cause, choice, value)) {
    return real_drb_failed_item_pack(self, bref);
  }
  uint8_t  buf[8] = {};
  uint32_t len    = 0;
  if (srsran::asn1_schema_adapters::pack_e1ap_drb_failed_item_ng_ran(
          buf, sizeof(buf), self->ext ? 1U : 0U, 0U, self->drb_id, choice, value, &len)
      != 0) {
    return real_drb_failed_item_pack(self, bref);
  }
  const uint32_t bits = drb_item_bits(choice, value);
  if ((bits + 7U) / 8U > len) {
    return real_drb_failed_item_pack(self, bref);
  }
  ++e1ap_drb_failed_item_schema_calls;
  for (uint32_t i = 0; i != bits; ++i) {
    const auto rc = bref->pack(get_bit(buf, i), 1);
    if (rc != asn1::SRSASN_SUCCESS) {
      return rc;
    }
  }
  return asn1::SRSASN_SUCCESS;
}

extern "C" asn1::SRSASN_CODE real_drb_failed_item_unpack(asn1::e1ap::drb_failed_item_ng_ran_s* self,
                                                          asn1::cbit_ref*                      bref)
    asm("__real__ZN4asn14e1ap24drb_failed_item_ng_ran_s6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE wrap_drb_failed_item_unpack(asn1::e1ap::drb_failed_item_ng_ran_s* self,
                                                          asn1::cbit_ref*                      bref)
    asm("__wrap__ZN4asn14e1ap24drb_failed_item_ng_ran_s6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE wrap_drb_failed_item_unpack(asn1::e1ap::drb_failed_item_ng_ran_s* self,
                                                          asn1::cbit_ref*                      bref)
{
  if (not asn1::zig_codec_bridge_active()) {
    return real_drb_failed_item_unpack(self, bref);
  }
  uint8_t        tmp[3] = {};
  uint32_t       nbytes = 0;
  asn1::cbit_ref probe  = *bref;
  for (uint32_t i = 0; i != sizeof(tmp); ++i) {
    uint8_t byte = 0;
    if (probe.unpack(byte, 8) != asn1::SRSASN_SUCCESS) {
      break;
    }
    tmp[nbytes++] = byte;
  }
  uint32_t ext     = 0;
  uint32_t present = 0;
  int64_t  drb_id  = 0;
  uint32_t choice  = 0;
  uint32_t value   = 0;
  if (nbytes == 0
      or srsran::asn1_schema_adapters::unpack_e1ap_drb_failed_item_ng_ran(
             tmp, nbytes, &ext, &present, &drb_id, &choice, &value)
             != 0) {
    return real_drb_failed_item_unpack(self, bref);
  }
  const uint32_t bits = drb_item_bits(choice, value);
  if (bref->advance_bits(bits) != asn1::SRSASN_SUCCESS) {
    return real_drb_failed_item_unpack(self, bref);
  }
  if (not fields_to_cause(choice, value, self->cause)) {
    return real_drb_failed_item_unpack(self, bref);
  }
  self->ext             = ext != 0;
  self->ie_exts_present = false;
  self->drb_id          = static_cast<uint8_t>(drb_id);
  ++e1ap_drb_failed_item_schema_calls;
  return asn1::SRSASN_SUCCESS;
}
