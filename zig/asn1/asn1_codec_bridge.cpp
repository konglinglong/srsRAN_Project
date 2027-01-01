/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 *
 * C++ thin bridge between the generated asn1::bit_ref/cbit_ref codec interface
 * and the Zig PER codec core. Only built when ENABLE_ZIG_PROTO=ON; the
 * ENABLE_ZIG_PROTO=OFF build links the original asn1_utils.cpp unmodified.
 */

#include "srsran/asn1/asn1_utils.h"
#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/zig/proto.h"

namespace asn1 {

thread_local unsigned zig_codec_depth = 0;
static unsigned long zig_codec_calls = 0;

unsigned long zig_codec_backend_calls()
{
  return zig_codec_calls;
}

struct zig_codec_bridge {
  static bool active() { return zig_codec_depth != 0; }

  static SRSASN_CODE pack_bits(bit_ref& self, uint64_t val, uint32_t n_bits);
  static SRSASN_CODE unpack_bits(cbit_ref& self, uint64_t& out, uint32_t n_bits);
  static SRSASN_CODE pack_length(bit_ref& self, uint32_t val, bool aligned);
  static SRSASN_CODE unpack_length(uint32_t& val, cbit_ref& self, bool aligned);
  static bool         append_new_bytes(bit_ref& self, const uint8_t* buf, uint32_t len, bool seeded);
};

zig_codec_scope::zig_codec_scope()
{
  prev_enabled = zig_codec_bridge::active();
  ++zig_codec_depth;
}

zig_codec_scope::~zig_codec_scope()
{
  --zig_codec_depth;
}

bool zig_codec_bridge::append_new_bytes(bit_ref& self, const uint8_t* buf, uint32_t len, bool seeded)
{
  if (seeded) {
    if (len == 0) {
      return true;
    }
    self.writer.back() = buf[0];
    for (uint32_t i = 1; i < len; ++i) {
      if (not self.writer.append(buf[i])) {
        return false;
      }
    }
    return true;
  }
  for (uint32_t i = 0; i < len; ++i) {
    if (not self.writer.append(buf[i])) {
      return false;
    }
  }
  return true;
}

SRSASN_CODE zig_codec_bridge::pack_bits(bit_ref& self, uint64_t val, uint32_t n_bits)
{
  ++zig_codec_calls;
  if (n_bits > 64) {
    return SRSASN_ERROR_ENCODE_FAIL;
  }
  uint8_t  buf[16] = {};
  uint32_t len     = 0;
  bool     seeded  = false;
  if (self.offset != 0) {
    if (self.writer.empty()) {
      return SRSASN_ERROR_ENCODE_FAIL;
    }
    buf[0] = self.writer.back();
    len    = 1;
    seeded = true;
  }
  srsran_proto_zig_asn1_bit_writer state{};
  srsran_proto_zig_asn1_bit_writer_init(&state, buf, sizeof(buf));
  state.len    = len;
  state.offset = self.offset;
  if (srsran_proto_zig_asn1_bit_writer_pack(&state, val, n_bits) != 0) {
    return SRSASN_ERROR_ENCODE_FAIL;
  }
  if (not append_new_bytes(self, buf, state.len, seeded)) {
    return SRSASN_ERROR_ENCODE_FAIL;
  }
  self.offset = state.offset;
  return SRSASN_SUCCESS;
}

SRSASN_CODE zig_codec_bridge::unpack_bits(cbit_ref& self, uint64_t& out, uint32_t n_bits)
{
  ++zig_codec_calls;
  if (n_bits > 64) {
    return SRSASN_ERROR_DECODE_FAIL;
  }
  uint8_t  buf[10] = {};
  uint32_t len     = 0;
  auto     it      = self.it;
  auto     end     = self.buffer.end();
  while (len < sizeof(buf) and it != end) {
    buf[len++] = *it;
    ++it;
  }
  srsran_proto_zig_asn1_bit_reader state{};
  srsran_proto_zig_asn1_bit_reader_init(&state, buf, len);
  state.offset = self.offset;
  uint64_t  val = 0;
  const int rc  = srsran_proto_zig_asn1_bit_reader_unpack(&state, &val, n_bits);
  self.it += state.pos;
  self.offset = state.offset;
  if (rc != 0) {
    return SRSASN_ERROR_DECODE_FAIL;
  }
  out = val;
  return SRSASN_SUCCESS;
}

SRSASN_CODE zig_codec_bridge::pack_length(bit_ref& self, uint32_t val, bool aligned)
{
  ++zig_codec_calls;
  uint8_t  buf[16] = {};
  uint32_t len     = 0;
  bool     seeded  = false;
  if (self.offset != 0) {
    if (self.writer.empty()) {
      return SRSASN_ERROR_ENCODE_FAIL;
    }
    buf[0] = self.writer.back();
    len    = 1;
    seeded = true;
  }
  srsran_proto_zig_asn1_bit_writer state{};
  srsran_proto_zig_asn1_bit_writer_init(&state, buf, sizeof(buf));
  state.len    = len;
  state.offset = self.offset;
  const int rc = srsran_proto_zig_asn1_pack_length_determinant(&state, val, aligned ? 1 : 0);
  if (rc != 0) {
    return SRSASN_ERROR_ENCODE_FAIL;
  }
  if (not append_new_bytes(self, buf, state.len, seeded)) {
    return SRSASN_ERROR_ENCODE_FAIL;
  }
  self.offset = state.offset;
  return SRSASN_SUCCESS;
}

SRSASN_CODE zig_codec_bridge::unpack_length(uint32_t& val, cbit_ref& self, bool aligned)
{
  ++zig_codec_calls;
  uint8_t  buf[10] = {};
  uint32_t len     = 0;
  auto     it      = self.it;
  auto     end     = self.buffer.end();
  while (len < sizeof(buf) and it != end) {
    buf[len++] = *it;
    ++it;
  }
  srsran_proto_zig_asn1_bit_reader state{};
  srsran_proto_zig_asn1_bit_reader_init(&state, buf, len);
  state.offset = self.offset;
  uint32_t  decoded = 0;
  const int rc      = srsran_proto_zig_asn1_unpack_length_determinant(&state, aligned ? 1 : 0, &decoded);
  self.it += state.pos;
  self.offset = state.offset;
  if (rc != 0) {
    return SRSASN_ERROR_DECODE_FAIL;
  }
  val = decoded;
  return SRSASN_SUCCESS;
}

} // namespace asn1

#define SRSRAN_DEFINE_WRAP_PACK()                                                                                       \
  extern "C" asn1::SRSASN_CODE real_bit_ref_pack(asn1::bit_ref*, uint64_t, uint32_t)                                    \
      asm("__real__ZN4asn17bit_ref4packEmj");                                                                           \
  extern "C" asn1::SRSASN_CODE wrap_bit_ref_pack(asn1::bit_ref* self, uint64_t val, uint32_t n_bits)                    \
      asm("__wrap__ZN4asn17bit_ref4packEmj");                                                                           \
  extern "C" asn1::SRSASN_CODE wrap_bit_ref_pack(asn1::bit_ref* self, uint64_t val, uint32_t n_bits)                    \
  {                                                                                                                     \
    if (not asn1::zig_codec_bridge::active()) {                                                                         \
      return real_bit_ref_pack(self, val, n_bits);                                                                      \
    }                                                                                                                   \
    return asn1::zig_codec_bridge::pack_bits(*self, val, n_bits);                                                       \
  }

SRSRAN_DEFINE_WRAP_PACK()

extern "C" asn1::SRSASN_CODE real_pack_length(asn1::bit_ref*, uint32_t, bool)
    asm("__real__ZN4asn111pack_lengthERNS_7bit_refEjb");
extern "C" asn1::SRSASN_CODE wrap_pack_length(asn1::bit_ref* self, uint32_t val, bool aligned)
    asm("__wrap__ZN4asn111pack_lengthERNS_7bit_refEjb");
extern "C" asn1::SRSASN_CODE wrap_pack_length(asn1::bit_ref* self, uint32_t val, bool aligned)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_pack_length(self, val, aligned);
  }
  return asn1::zig_codec_bridge::pack_length(*self, val, aligned);
}

extern "C" asn1::SRSASN_CODE real_unpack_length(uint32_t&, asn1::cbit_ref&, bool)
    asm("__real__ZN4asn113unpack_lengthERjRNS_8cbit_refEb");
extern "C" asn1::SRSASN_CODE wrap_unpack_length(uint32_t& val, asn1::cbit_ref* self, bool aligned)
    asm("__wrap__ZN4asn113unpack_lengthERjRNS_8cbit_refEb");
extern "C" asn1::SRSASN_CODE wrap_unpack_length(uint32_t& val, asn1::cbit_ref* self, bool aligned)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_unpack_length(val, *self, aligned);
  }
  return asn1::zig_codec_bridge::unpack_length(val, *self, aligned);
}

#define SRSRAN_DEFINE_WRAP_UNPACK(SUFFIX, TYPE, MANGLED)                                                                 \
  extern "C" asn1::SRSASN_CODE real_cbit_unpack_##SUFFIX(asn1::cbit_ref*, TYPE*, uint32_t)                              \
      asm("__real_" MANGLED);                                                                                           \
  extern "C" asn1::SRSASN_CODE wrap_cbit_unpack_##SUFFIX(asn1::cbit_ref* self, TYPE* out, uint32_t n_bits)              \
      asm("__wrap_" MANGLED);                                                                                           \
  extern "C" asn1::SRSASN_CODE wrap_cbit_unpack_##SUFFIX(asn1::cbit_ref* self, TYPE* out, uint32_t n_bits)              \
  {                                                                                                                     \
    if (not asn1::zig_codec_bridge::active()) {                                                                         \
      return real_cbit_unpack_##SUFFIX(self, out, n_bits);                                                              \
    }                                                                                                                   \
    uint64_t   val = 0;                                                                                                 \
    const auto rc  = asn1::zig_codec_bridge::unpack_bits(*self, val, n_bits);                                           \
    if (rc == asn1::SRSASN_SUCCESS) {                                                                                   \
      *out = static_cast<TYPE>(val);                                                                                    \
    }                                                                                                                   \
    return rc;                                                                                                          \
  }

SRSRAN_DEFINE_WRAP_UNPACK(bool, bool, "_ZN4asn18cbit_ref6unpackIbEENS_11SRSASN_CODEERT_j")
SRSRAN_DEFINE_WRAP_UNPACK(u8, uint8_t, "_ZN4asn18cbit_ref6unpackIhEENS_11SRSASN_CODEERT_j")
SRSRAN_DEFINE_WRAP_UNPACK(u16, uint16_t, "_ZN4asn18cbit_ref6unpackItEENS_11SRSASN_CODEERT_j")
SRSRAN_DEFINE_WRAP_UNPACK(u32, uint32_t, "_ZN4asn18cbit_ref6unpackIjEENS_11SRSASN_CODEERT_j")
SRSRAN_DEFINE_WRAP_UNPACK(u64, uint64_t, "_ZN4asn18cbit_ref6unpackImEENS_11SRSASN_CODEERT_j")
SRSRAN_DEFINE_WRAP_UNPACK(i8, int8_t, "_ZN4asn18cbit_ref6unpackIaEENS_11SRSASN_CODEERT_j")
SRSRAN_DEFINE_WRAP_UNPACK(i16, int16_t, "_ZN4asn18cbit_ref6unpackIsEENS_11SRSASN_CODEERT_j")
SRSRAN_DEFINE_WRAP_UNPACK(i32, int32_t, "_ZN4asn18cbit_ref6unpackIiEENS_11SRSASN_CODEERT_j")
SRSRAN_DEFINE_WRAP_UNPACK(i64, int64_t, "_ZN4asn18cbit_ref6unpackIlEENS_11SRSASN_CODEERT_j")

#undef SRSRAN_DEFINE_WRAP_PACK
#undef SRSRAN_DEFINE_WRAP_UNPACK
