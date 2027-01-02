/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 *
 * Linker --wrap bridge for generated F1AP Cause codec. When a Zig codec
 * scope is active, the five standard Cause branches are encoded/decoded by
 * the Zig schema codec; choice-Extensions and any invalid input fall back to
 * the original generated C++ implementation.
 */

#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/asn1/f1ap/f1ap_cause_schema_bridge.h"
#include "srsran/asn1/f1ap/f1ap_ies.h"
#include "srsran/asn1/generated_schema_adapters.h"
#include <cstdint>

namespace {

using asn1::f1ap::cause_c;

static unsigned long f1ap_cause_schema_calls = 0;

struct f1ap_cause_spec {
  uint32_t nof_types;
  uint32_t nof_exts;
};

constexpr f1ap_cause_spec cause_specs[] = {
    {41, 30}, // radioNetwork
    {4, 2},   // transport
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
      cause.set_radio_network() = static_cast<asn1::f1ap::cause_radio_network_opts::options>(value);
      return true;
    case 1:
      cause.set_transport() = static_cast<asn1::f1ap::cause_transport_opts::options>(value);
      return true;
    case 2:
      cause.set_protocol() = static_cast<asn1::f1ap::cause_protocol_opts::options>(value);
      return true;
    case 3:
      cause.set_misc() = static_cast<asn1::f1ap::cause_misc_opts::options>(value);
      return true;
    default:
      return false;
  }
}

uint32_t encoded_bits(uint32_t choice, uint32_t value)
{
  const f1ap_cause_spec spec = cause_specs[choice];
  const uint32_t        nof_noext = spec.nof_types - spec.nof_exts;
  const uint32_t        enum_bits =
      value < nof_noext ? (1U + ceil_log2_u32(nof_noext)) : (1U + 7U); // ext bit + norm-small(7)
  return 3U + enum_bits;
}

} // namespace

namespace asn1::f1ap {

unsigned long f1ap_cause_schema_backend_calls()
{
  return f1ap_cause_schema_calls;
}

} // namespace asn1::f1ap

extern "C" asn1::SRSASN_CODE real_cause_pack(const asn1::f1ap::cause_c* self, asn1::bit_ref* bref)
    asm("__real__ZNK4asn14f1ap7cause_c4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE wrap_cause_pack(const asn1::f1ap::cause_c* self, asn1::bit_ref* bref)
    asm("__wrap__ZNK4asn14f1ap7cause_c4packERNS_7bit_refE");
extern "C" asn1::SRSASN_CODE wrap_cause_pack(const asn1::f1ap::cause_c* self, asn1::bit_ref* bref)
{
  if (not asn1::zig_codec_bridge_active()) {
    return real_cause_pack(self, bref);
  }
  uint32_t choice = 0;
  uint32_t value  = 0;
  if (not cause_to_fields(*self, choice, value)) {
    return real_cause_pack(self, bref);
  }
  uint8_t  buf[4] = {};
  uint32_t len    = 0;
  if (srsran::asn1_schema_adapters::pack_f1ap_cause(buf, sizeof(buf), choice, value, &len) != 0) {
    return real_cause_pack(self, bref);
  }
  const uint32_t bits = encoded_bits(choice, value);
  if ((bits + 7U) / 8U > len) {
    return real_cause_pack(self, bref);
  }
  ++f1ap_cause_schema_calls;
  for (uint32_t i = 0; i != bits; ++i) {
    const uint64_t bit = (buf[i / 8U] >> (7U - (i % 8U))) & 1U;
    const auto     rc  = bref->pack(bit, 1);
    if (rc != asn1::SRSASN_SUCCESS) {
      return rc;
    }
  }
  return asn1::SRSASN_SUCCESS;
}

extern "C" asn1::SRSASN_CODE real_cause_unpack(asn1::f1ap::cause_c* self, asn1::cbit_ref* bref)
    asm("__real__ZN4asn14f1ap7cause_c6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE wrap_cause_unpack(asn1::f1ap::cause_c* self, asn1::cbit_ref* bref)
    asm("__wrap__ZN4asn14f1ap7cause_c6unpackERNS_8cbit_refE");
extern "C" asn1::SRSASN_CODE wrap_cause_unpack(asn1::f1ap::cause_c* self, asn1::cbit_ref* bref)
{
  if (not asn1::zig_codec_bridge_active()) {
    return real_cause_unpack(self, bref);
  }
  uint8_t  tmp[2] = {};
  uint32_t nbytes = 0;
  asn1::cbit_ref probe = *bref;
  for (uint32_t i = 0; i != sizeof(tmp); ++i) {
    uint8_t byte = 0;
    if (probe.unpack(byte, 8) != asn1::SRSASN_SUCCESS) {
      break;
    }
    tmp[nbytes++] = byte;
  }
  uint32_t choice = 0;
  uint32_t value  = 0;
  if (nbytes == 0 or srsran::asn1_schema_adapters::unpack_f1ap_cause(tmp, nbytes, &choice, &value) != 0) {
    return real_cause_unpack(self, bref);
  }
  const uint32_t bits = encoded_bits(choice, value);
  if (bref->advance_bits(bits) != asn1::SRSASN_SUCCESS) {
    return real_cause_unpack(self, bref);
  }
  if (not fields_to_cause(choice, value, *self)) {
    return real_cause_unpack(self, bref);
  }
  ++f1ap_cause_schema_calls;
  return asn1::SRSASN_SUCCESS;
}
