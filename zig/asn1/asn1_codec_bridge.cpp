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
#include <cmath>
#include <cstring>
#include <limits>
#include <string>
#include <type_traits>

namespace asn1 {

thread_local unsigned zig_codec_depth = 0;
static unsigned long zig_codec_calls = 0;

unsigned long zig_codec_backend_calls()
{
  return zig_codec_calls;
}

bool zig_codec_bridge_active()
{
  return zig_codec_depth != 0;
}

struct zig_codec_bridge {
  static bool active() { return zig_codec_depth != 0; }

  static SRSASN_CODE pack_bits(bit_ref& self, uint64_t val, uint32_t n_bits);
  static SRSASN_CODE unpack_bits(cbit_ref& self, uint64_t& out, uint32_t n_bits);
  static SRSASN_CODE pack_length(bit_ref& self, uint32_t val, bool aligned);
  static SRSASN_CODE unpack_length(uint32_t& val, cbit_ref& self, bool aligned);
  static bool         append_new_bytes(bit_ref& self, const uint8_t* buf, uint32_t len, bool seeded);

  static SRSASN_CODE pack_constrained(bit_ref& self, uint64_t val, uint64_t lb, uint64_t ub, bool aligned);
  static SRSASN_CODE unpack_constrained(uint64_t& out, cbit_ref& self, uint64_t lb, uint64_t ub, bool aligned);
  static SRSASN_CODE pack_norm_small(bit_ref& self, uint64_t val);
  static SRSASN_CODE unpack_norm_small(uint64_t& out, cbit_ref& self);

  static uint32_t ceil_log2_u32(uint64_t v)
  {
    if (v <= 1) {
      return 0;
    }
    uint64_t x = v - 1;
    uint32_t bits = 0;
    while (x > 0) {
      x >>= 1;
      ++bits;
    }
    return bits;
  }

  template <typename T>
  static SRSASN_CODE pack_constrained_typed(bit_ref& self, T n, T lb, T ub, bool aligned)
  {
    if (ub < lb or n < lb or n > ub) {
      return SRSASN_ERROR_ENCODE_FAIL;
    }
    using U = std::make_unsigned_t<T>;
    const uint64_t ra = static_cast<uint64_t>(static_cast<U>(static_cast<U>(ub) - static_cast<U>(lb))) + 1ULL;
    if (ra == 0) {
      return SRSASN_ERROR_ENCODE_FAIL;
    }
    if (ra == 1) {
      return SRSASN_SUCCESS;
    }
    const uint64_t delta = static_cast<uint64_t>(static_cast<U>(static_cast<U>(n) - static_cast<U>(lb)));
    return pack_constrained(self, delta, 0, ra - 1, aligned);
  }

  template <typename T>
  static SRSASN_CODE unpack_constrained_typed(T& out, cbit_ref& self, T lb, T ub, bool aligned)
  {
    if (ub < lb) {
      return SRSASN_ERROR_DECODE_FAIL;
    }
    using U = std::make_unsigned_t<T>;
    const uint64_t ra = static_cast<uint64_t>(static_cast<U>(static_cast<U>(ub) - static_cast<U>(lb))) + 1ULL;
    if (ra == 0) {
      return SRSASN_ERROR_DECODE_FAIL;
    }
    if (ra == 1) {
      out = lb;
      return SRSASN_SUCCESS;
    }
    uint64_t delta = 0;
    const auto rc = unpack_constrained(delta, self, 0, ra - 1, aligned);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    out = static_cast<T>(static_cast<U>(static_cast<U>(lb) + static_cast<U>(delta)));
    return SRSASN_SUCCESS;
  }

  template <typename T>
  static SRSASN_CODE pack_norm_small_typed(bit_ref& self, T n)
  {
    if (static_cast<uint64_t>(n) > 63) {
      return pack_norm_small(self, static_cast<uint64_t>(n));
    }
    return pack_norm_small(self, static_cast<uint64_t>(n));
  }

  template <typename T>
  static SRSASN_CODE unpack_norm_small_typed(T& out, cbit_ref& self)
  {
    uint64_t val = 0;
    const auto rc = unpack_norm_small(val, self);
    if (rc == SRSASN_SUCCESS) {
      out = static_cast<T>(val);
    }
    return rc;
  }

  static SRSASN_CODE pack_enum3(bit_ref& self, uint32_t e, uint32_t nbits)
  {
    return pack_bits(self, e, nbits);
  }

  static SRSASN_CODE pack_enum4(bit_ref& self, uint32_t e, uint32_t nbits, uint32_t nof_noext)
  {
    const bool ext = e >= nof_noext;
    auto       rc  = pack_bits(self, ext ? 1U : 0U, 1);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    if (not ext) {
      return pack_bits(self, e, nbits);
    }
    return pack_norm_small(self, static_cast<uint64_t>(e - nof_noext));
  }

  static SRSASN_CODE pack_enum_full(bit_ref& self, uint32_t e, uint32_t nof_types, uint32_t nof_exts, bool has_ext)
  {
    if (e >= nof_types) {
      return SRSASN_ERROR_ENCODE_FAIL;
    }
    if (has_ext) {
      const uint32_t nof_noext = nof_types - nof_exts;
      const uint32_t nbits     = ceil_log2_u32(nof_noext);
      return pack_enum4(self, e, nbits, nof_noext);
    }
    return pack_bits(self, e, ceil_log2_u32(nof_types));
  }

  static ValOrError unpack_enum_full(uint32_t nof_types, uint32_t nof_exts, bool has_ext, cbit_ref& self)
  {
    ValOrError ret;
    ret.val  = 0;
    ret.code = SRSASN_SUCCESS;
    uint64_t val = 0;
    if (has_ext) {
      const uint32_t nof_noext = nof_types - nof_exts;
      const uint32_t nbits     = ceil_log2_u32(nof_noext);
      uint64_t       ext       = 0;
      ret.code                 = unpack_bits(self, ext, 1);
      if (ret.code != SRSASN_SUCCESS) {
        return ret;
      }
      if (ext == 0) {
        ret.code = unpack_bits(self, val, nbits);
        if (ret.code != SRSASN_SUCCESS) {
          return ret;
        }
      } else {
        ret.code = unpack_norm_small(val, self);
        if (ret.code != SRSASN_SUCCESS) {
          return ret;
        }
        val += nof_noext;
      }
    } else {
      ret.code = unpack_bits(self, val, ceil_log2_u32(nof_types));
      if (ret.code != SRSASN_SUCCESS) {
        return ret;
      }
    }
    ret.val = static_cast<uint32_t>(val);
    if (val >= nof_types) {
      ret.code = SRSASN_ERROR_DECODE_FAIL;
    }
    return ret;
  }

  static SRSASN_CODE pack_length_prefix(bit_ref& self,
                                        uint32_t len,
                                        uint32_t lb,
                                        uint32_t ub,
                                        bool has_ext,
                                        bool is_aligned)
  {
    if (has_ext and ub == std::numeric_limits<uint32_t>::max()) {
      return SRSASN_ERROR_ENCODE_FAIL;
    }
    const bool within_bounds = len >= lb and len <= ub;
    if (not within_bounds and not has_ext) {
      return SRSASN_ERROR_ENCODE_FAIL;
    }
    if (has_ext) {
      auto rc = pack_bits(self, within_bounds ? 0U : 1U, 1);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    if (lb == ub and within_bounds) {
      return SRSASN_SUCCESS;
    }
    if (ub == std::numeric_limits<uint32_t>::max() or not within_bounds) {
      return pack_length(self, len, false);
    }
    const uint32_t len_bits = ceil_log2_u32(ub - lb);
    auto           rc       = pack_bits(self, len - lb, len_bits);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    if (is_aligned) {
      self.offset = 0;
    }
    return SRSASN_SUCCESS;
  }

  static SRSASN_CODE unpack_length_prefix(uint32_t& len,
                                          cbit_ref& self,
                                          uint32_t lb,
                                          uint32_t ub,
                                          bool has_ext,
                                          bool is_aligned)
  {
    bool ext = false;
    if (has_ext) {
      uint64_t ev = 0;
      auto     rc = unpack_bits(self, ev, 1);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
      ext = ev != 0;
    }
    if (ub == std::numeric_limits<uint32_t>::max() or ext) {
      return unpack_length(len, self, is_aligned);
    }
    if (lb == ub) {
      len = lb;
      return SRSASN_SUCCESS;
    }
    if (ub >= 65536U) {
      return unpack_length(len, self, is_aligned);
    }
    uint64_t delta = 0;
    auto     rc    = unpack_constrained(delta, self, 0, ub - lb, is_aligned);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    len = static_cast<uint32_t>(delta + lb);
    return SRSASN_SUCCESS;
  }

  static SRSASN_CODE pack_bitfield(bit_ref& self, const uint8_t* buf, uint32_t nbits, uint32_t lb, uint32_t ub, bool is_aligned)
  {
    if (nbits == 0) {
      return SRSASN_ERROR_ENCODE_FAIL;
    }
    if (is_aligned and (lb != ub or ub > 16)) {
      self.offset = 0;
    }
    const uint32_t n_octs = (nbits + 7U) / 8U;
    const uint32_t offset = ((nbits - 1U) % 8U) + 1U;
    auto           rc     = pack_bits(self, buf[n_octs - 1U], offset);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    for (uint32_t i = 1; i < n_octs; ++i) {
      rc = pack_bits(self, buf[n_octs - 1U - i], 8);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    return SRSASN_SUCCESS;
  }

  static SRSASN_CODE pack_bitstring(bit_ref& self,
                                    const uint8_t* data,
                                    uint32_t len,
                                    uint32_t lb,
                                    uint32_t ub,
                                    bool has_ext,
                                    bool is_aligned)
  {
    auto rc = pack_length_prefix(self, len, lb, ub, has_ext, is_aligned);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    return pack_bitfield(self, data, len, lb, ub, is_aligned);
  }

  static SRSASN_CODE unpack_bitfield(uint8_t* buf,
                                     cbit_ref& self,
                                     uint32_t n,
                                     uint32_t lb,
                                     uint32_t ub,
                                     bool is_aligned)
  {
    if (n > 65536U) {
      return SRSASN_ERROR_DECODE_FAIL;
    }
    if (n == 0) {
      return SRSASN_SUCCESS;
    }
    if (is_aligned and (lb != ub or ub > 16)) {
      auto rc = self.align_bytes();
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    const uint32_t n_octs = (n + 7U) / 8U;
    const uint32_t offset = ((n - 1U) % 8U) + 1U;
    uint64_t       v      = 0;
    auto           rc     = unpack_bits(self, v, offset);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    buf[n_octs - 1U] = static_cast<uint8_t>(v);
    for (uint32_t i = 1; i < n_octs; ++i) {
      rc = unpack_bits(self, v, 8);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
      buf[n_octs - 1U - i] = static_cast<uint8_t>(v);
    }
    return SRSASN_SUCCESS;
  }

  static size_t nof_bits_per_char(size_t lb, size_t ub, bool aligned)
  {
    const size_t n = ub - lb + 1U;
    size_t       b = static_cast<size_t>(std::ceil(std::log2(static_cast<double>(n))));
    if (aligned) {
      b = static_cast<size_t>(std::pow(2.0, std::ceil(std::log2(static_cast<double>(b)))));
    }
    return b;
  }

  static bool is_octet_aligned(size_t bits_per_char, size_t alb, size_t aub, bool aligned)
  {
    const size_t max_nof_bits = bits_per_char * aub;
    return aligned and (max_nof_bits > 16U or (alb != aub and max_nof_bits == 16U));
  }

  static bool is_length_encoded(size_t alb, size_t aub, bool /*aligned*/)
  {
    return alb != aub or aub >= 65536U;
  }

  static SRSASN_CODE pack_string(bit_ref& self,
                                 const std::string& s,
                                 size_t lb,
                                 size_t ub,
                                 size_t alb,
                                 size_t aub,
                                 bool ext,
                                 bool aligned)
  {
    if (s.size() < alb or s.size() > aub) {
      return SRSASN_ERROR_ENCODE_FAIL;
    }
    const size_t b              = nof_bits_per_char(lb, ub, aligned);
    const bool   octet_aligned  = is_octet_aligned(b, alb, aub, aligned);
    const bool   length_encoded = is_length_encoded(alb, aub, aligned);
    if (ext) {
      auto rc = pack_bits(self, 0, 1);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    if (length_encoded) {
      if (aub >= 65536U) {
        auto rc = pack_length(self, static_cast<uint32_t>(s.size()), octet_aligned);
        if (rc != SRSASN_SUCCESS) {
          return rc;
        }
      } else {
        auto rc = pack_constrained_typed<uint64_t>(
            self, static_cast<uint64_t>(s.size()), static_cast<uint64_t>(alb), static_cast<uint64_t>(aub), octet_aligned);
        if (rc != SRSASN_SUCCESS) {
          return rc;
        }
      }
    }
    if (octet_aligned) {
      self.offset = 0;
    }
    for (char c : s) {
      auto rc = pack_bits(self, static_cast<uint8_t>(c), static_cast<uint32_t>(b));
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    return SRSASN_SUCCESS;
  }

  static SRSASN_CODE unpack_string(std::string& s,
                                   cbit_ref& self,
                                   size_t lb,
                                   size_t ub,
                                   size_t alb,
                                   size_t aub,
                                   bool ext,
                                   bool aligned)
  {
    const size_t b              = nof_bits_per_char(lb, ub, aligned);
    const bool   octet_aligned  = is_octet_aligned(b, alb, aub, aligned);
    const bool   length_encoded = is_length_encoded(alb, aub, aligned);
    if (ext) {
      uint64_t is_ext = 0;
      auto     rc     = unpack_bits(self, is_ext, 1);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
      if (is_ext != 0) {
        return SRSASN_ERROR_DECODE_FAIL;
      }
    }
    if (length_encoded) {
      if (aub >= 65536U) {
        uint32_t n = 0;
        auto     rc = unpack_length(n, self, octet_aligned);
        if (rc != SRSASN_SUCCESS) {
          return rc;
        }
        s.resize(n);
      } else {
        uint64_t delta = 0;
        auto     rc    = unpack_constrained(
            delta, self, 0, static_cast<uint64_t>(aub - alb), octet_aligned);
        if (rc != SRSASN_SUCCESS) {
          return rc;
        }
        s.resize(static_cast<size_t>(delta + alb));
      }
    }
    if (octet_aligned) {
      auto rc = self.align_bytes();
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    for (char& c : s) {
      uint64_t v = 0;
      auto     rc = unpack_bits(self, v, static_cast<uint32_t>(b));
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
      c = static_cast<char>(v);
    }
    return SRSASN_SUCCESS;
  }

  static uint32_t trailing_zeros32(uint32_t v)
  {
    uint32_t c = 0;
    while (c < 32U and (v & 1U) == 0U) {
      v >>= 1;
      ++c;
    }
    return c;
  }

  static uint32_t leading_zeros32(uint32_t v)
  {
    uint32_t c = 0;
    while (c < 32U and (v & 0x80000000U) == 0U) {
      v <<= 1;
      ++c;
    }
    return c;
  }

  static SRSASN_CODE pack_real(bit_ref& self, float n, bool aligned)
  {
    if (aligned) {
      self.offset = 0;
    }
    if (std::isinf(n)) {
      auto rc = pack_length(self, 1, aligned);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
      return pack_bits(self, n > 0 ? 0x40U : 0x41U, 8);
    }
    if (std::isnan(n)) {
      auto rc = pack_length(self, 1, aligned);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
      return pack_bits(self, 0x42U, 8);
    }
    if (n == 0.0f) {
      return pack_length(self, 0, aligned);
    }
    uint32_t bits = 0;
    std::memcpy(&bits, &n, sizeof(bits));
    const bool     sign     = ((bits >> 31U) & 1U) != 0;
    const int      exponent = static_cast<int>((bits >> 23U) & 0xffU);
    uint32_t       mantissa = (bits & 0x7fffffU) | 0x800000U;
    uint8_t        info     = 0x80;
    if (sign) {
      info |= 0x40;
    }
    const uint32_t tz          = trailing_zeros32(mantissa);
    mantissa >>= tz;
    const uint8_t inv_tz      = static_cast<uint8_t>(23U - tz);
    const int     asn_exp_s   = exponent - (127 + static_cast<int>(inv_tz));
    const uint8_t asn1_exp    = static_cast<uint8_t>(asn_exp_s & 0xff);
    const uint8_t mant_bitlen = static_cast<uint8_t>(24U - tz);
    const uint8_t mant_octlen = static_cast<uint8_t>((mant_bitlen + 7U) / 8U);
    const uint32_t len        = static_cast<uint32_t>(mant_octlen) + 2U;
    auto           rc         = pack_length(self, len, aligned);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    rc = pack_bits(self, info, 8);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    rc = pack_bits(self, asn1_exp, 8);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    for (int i = static_cast<int>(mant_octlen) - 1; i >= 0; --i) {
      rc = pack_bits(self, (mantissa >> (i * 8)) & 0xffU, 8);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    return SRSASN_SUCCESS;
  }

  static SRSASN_CODE unpack_real(float& n, cbit_ref& self, bool aligned)
  {
    if (aligned) {
      auto rc = self.align_bytes();
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    uint32_t len = 0;
    auto     rc  = unpack_length(len, self, aligned);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    if (len == 0) {
      n = 0.0f;
      return SRSASN_SUCCESS;
    }
    if (len == 2U) {
      return SRSASN_ERROR_DECODE_FAIL;
    }
    uint8_t buf[16] = {};
    if (len > sizeof(buf)) {
      return SRSASN_ERROR_DECODE_FAIL;
    }
    for (uint32_t i = 0; i < len; ++i) {
      uint64_t v = 0;
      rc         = unpack_bits(self, v, 8);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
      buf[i] = static_cast<uint8_t>(v);
    }
    const uint8_t info = buf[0];
    if (info == 0x40) {
      n = std::numeric_limits<float>::infinity();
      return SRSASN_SUCCESS;
    }
    if (info == 0x41) {
      n = -std::numeric_limits<float>::infinity();
      return SRSASN_SUCCESS;
    }
    if (info == 0x42) {
      n = std::numeric_limits<float>::quiet_NaN();
      return SRSASN_SUCCESS;
    }
    const uint8_t exponent_length = static_cast<uint8_t>((info & 0x3U) + 1U);
    if (exponent_length != 1U) {
      return SRSASN_ERROR_DECODE_FAIL;
    }
    if (len < 2U + exponent_length) {
      return SRSASN_ERROR_DECODE_FAIL;
    }
    const uint8_t mantissa_length = static_cast<uint8_t>(len - exponent_length - 1U);
    if (mantissa_length > 3U) {
      return SRSASN_ERROR_DECODE_FAIL;
    }
    const bool     sign      = ((info >> 6U) & 1U) != 0;
    const int8_t   asn1_exp  = static_cast<int8_t>(buf[1]);
    uint32_t       mantissa  = 0;
    for (uint32_t i = 2; i < len; ++i) {
      mantissa = (mantissa << 8U) | buf[i];
    }
    const uint32_t lz          = leading_zeros32(mantissa);
    const uint8_t  leading     = static_cast<uint8_t>(lz - 8U);
    mantissa <<= leading;
    int32_t  ieee_exponent = static_cast<int32_t>(asn1_exp) + 127;
    uint32_t ieee_mantissa = mantissa & 0x7fffffU;
    if (ieee_mantissa != 0) {
      ieee_exponent += (23 - static_cast<int32_t>(leading));
    }
    const uint32_t ieee_bits = (sign ? 0x80000000U : 0U) | (static_cast<uint32_t>(ieee_exponent) << 23U) | ieee_mantissa;
    std::memcpy(&n, &ieee_bits, sizeof(n));
    return SRSASN_SUCCESS;
  }

  template <typename T>
  static uint32_t unconstrained_whole_number_len(T n)
  {
    return static_cast<uint32_t>(static_cast<T>(std::ceil((std::log2(n) + 1.0f) / 8.0f)));
  }

  template <typename T>
  static SRSASN_CODE pack_unconstrained_whole_typed(bit_ref& self, T n, bool aligned)
  {
    const uint32_t len = unconstrained_whole_number_len<T>(n);
    if (aligned) {
      self.offset = 0;
    }
    return pack_bits(self, static_cast<uint64_t>(n), len * 8U);
  }

  template <typename T>
  static SRSASN_CODE unpack_unconstrained_whole_typed(T& out, cbit_ref& self, uint32_t len, bool aligned)
  {
    if (aligned) {
      auto rc = self.align_bytes();
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    uint64_t val = 0;
    auto     rc  = unpack_bits(self, val, len * 8U);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    out = static_cast<T>(val);
    return SRSASN_SUCCESS;
  }

  template <typename T>
  static SRSASN_CODE pack_unconstrained_integer_typed(bit_ref& self, T n, bool has_ext, bool aligned)
  {
    if (has_ext) {
      auto rc = pack_bits(self, 0, 1);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    const uint32_t len = unconstrained_whole_number_len<T>(n);
    auto           rc  = pack_length(self, len, aligned);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    return pack_unconstrained_whole_typed<T>(self, n, aligned);
  }

  template <typename T>
  static SRSASN_CODE unpack_unconstrained_integer_typed(T& out, cbit_ref& self, bool has_ext, bool aligned)
  {
    if (has_ext) {
      uint64_t e = 0;
      auto     rc = unpack_bits(self, e, 1);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    uint32_t len = 0;
    auto     rc  = unpack_length(len, self, aligned);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    return unpack_unconstrained_whole_typed<T>(out, self, len, aligned);
  }

  static SRSASN_CODE pack_byte_range(bit_ref& self, const uint8_t* data, uint32_t len)
  {
    if (len == 0) {
      return SRSASN_SUCCESS;
    }
    if (self.offset == 0) {
      return append_new_bytes(self, data, len, false) ? SRSASN_SUCCESS : SRSASN_ERROR_ENCODE_FAIL;
    }
    for (uint32_t i = 0; i != len; ++i) {
      auto rc = pack_bits(self, data[i], 8);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    return SRSASN_SUCCESS;
  }

  template <typename Range>
  static SRSASN_CODE pack_byte_view(bit_ref& self, const Range& bytes)
  {
    if (bytes.empty()) {
      return SRSASN_SUCCESS;
    }
    if (self.offset == 0) {
      for (uint8_t b : bytes) {
        if (not self.writer.append(b)) {
          return SRSASN_ERROR_ENCODE_FAIL;
        }
      }
      return SRSASN_SUCCESS;
    }
    for (uint8_t b : bytes) {
      auto rc = pack_bits(self, b, 8);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    return SRSASN_SUCCESS;
  }

  static SRSASN_CODE unpack_byte_range(cbit_ref& self, uint8_t* data, uint32_t len)
  {
    if (len == 0) {
      return SRSASN_SUCCESS;
    }
    if (static_cast<decltype(self.buffer.end() - self.it)>(len) > self.buffer.end() - self.it) {
      return SRSASN_ERROR_DECODE_FAIL;
    }
    if (self.offset == 0) {
      // Preserve the existing C++ aligned-path semantics exactly for byte-for-byte fallback parity.
      for (uint32_t i = 0; i != len; ++i) {
        data[i] = *(self.buffer.begin() + i);
      }
      self.it += len;
      return SRSASN_SUCCESS;
    }
    for (uint32_t i = 0; i != len; ++i) {
      uint64_t v  = 0;
      auto     rc = unpack_bits(self, v, 8);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
      data[i] = static_cast<uint8_t>(v);
    }
    return SRSASN_SUCCESS;
  }

  template <bool Al, typename OctString>
  static SRSASN_CODE pack_unbounded_octstring(const OctString& os, bit_ref& self)
  {
    auto rc = pack_length(self, static_cast<uint32_t>(os.length()), Al);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    for (uint8_t b : os) {
      rc = pack_bits(self, b, 8);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
    }
    return SRSASN_SUCCESS;
  }

  template <bool Al, typename OctString>
  static SRSASN_CODE unpack_unbounded_octstring(OctString& os, cbit_ref& self)
  {
    uint32_t len = 0;
    auto     rc  = unpack_length(len, self, Al);
    if (rc != SRSASN_SUCCESS) {
      return rc;
    }
    os.clear();
    for (uint32_t i = 0; i != len; ++i) {
      uint64_t v = 0;
      rc = unpack_bits(self, v, 8);
      if (rc != SRSASN_SUCCESS) {
        return rc;
      }
      if (not os.append(static_cast<uint8_t>(v))) {
        return SRSASN_ERROR_DECODE_FAIL;
      }
    }
    return SRSASN_SUCCESS;
  }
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

SRSASN_CODE zig_codec_bridge::pack_constrained(bit_ref& self, uint64_t val, uint64_t lb, uint64_t ub, bool aligned)
{
  ++zig_codec_calls;
  uint8_t  buf[32] = {};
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
  const int rc = srsran_proto_zig_asn1_pack_constrained_whole_number(&state, val, lb, ub, aligned ? 1 : 0);
  if (rc != 0) {
    return SRSASN_ERROR_ENCODE_FAIL;
  }
  if (not append_new_bytes(self, buf, state.len, seeded)) {
    return SRSASN_ERROR_ENCODE_FAIL;
  }
  self.offset = state.offset;
  return SRSASN_SUCCESS;
}

SRSASN_CODE zig_codec_bridge::unpack_constrained(uint64_t& out, cbit_ref& self, uint64_t lb, uint64_t ub, bool aligned)
{
  ++zig_codec_calls;
  uint8_t  buf[16] = {};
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
  uint64_t  decoded = 0;
  const int rc      = srsran_proto_zig_asn1_unpack_constrained_whole_number(&state, lb, ub, aligned ? 1 : 0, &decoded);
  self.it += state.pos;
  self.offset = state.offset;
  if (rc != 0) {
    return SRSASN_ERROR_DECODE_FAIL;
  }
  out = decoded;
  return SRSASN_SUCCESS;
}

SRSASN_CODE zig_codec_bridge::pack_norm_small(bit_ref& self, uint64_t val)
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
  const int rc = srsran_proto_zig_asn1_pack_norm_small_non_neg_whole_number(&state, val);
  if (rc != 0) {
    return SRSASN_ERROR_ENCODE_FAIL;
  }
  if (not append_new_bytes(self, buf, state.len, seeded)) {
    return SRSASN_ERROR_ENCODE_FAIL;
  }
  self.offset = state.offset;
  return SRSASN_SUCCESS;
}

SRSASN_CODE zig_codec_bridge::unpack_norm_small(uint64_t& out, cbit_ref& self)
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
  uint64_t  decoded = 0;
  const int rc      = srsran_proto_zig_asn1_unpack_norm_small_non_neg_whole_number(&state, &decoded);
  self.it += state.pos;
  self.offset = state.offset;
  if (rc != 0) {
    return SRSASN_ERROR_DECODE_FAIL;
  }
  out = decoded;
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


#define SRSRAN_DEFINE_WRAP_CONSTRAINED(SUFFIX, TYPE, MANGLED_PACK, MANGLED_UNPACK)                                       \
  extern "C" asn1::SRSASN_CODE real_pack_c_##SUFFIX(asn1::bit_ref*, TYPE, TYPE, TYPE, bool)                             \
      asm("__real_" MANGLED_PACK);                                                                                      \
  extern "C" asn1::SRSASN_CODE wrap_pack_c_##SUFFIX(asn1::bit_ref* self, TYPE n, TYPE lb, TYPE ub, bool aligned)        \
      asm("__wrap_" MANGLED_PACK);                                                                                      \
  extern "C" asn1::SRSASN_CODE wrap_pack_c_##SUFFIX(asn1::bit_ref* self, TYPE n, TYPE lb, TYPE ub, bool aligned)        \
  {                                                                                                                     \
    if (not asn1::zig_codec_bridge::active()) {                                                                         \
      return real_pack_c_##SUFFIX(self, n, lb, ub, aligned);                                                            \
    }                                                                                                                   \
    return asn1::zig_codec_bridge::pack_constrained_typed<TYPE>(*self, n, lb, ub, aligned);                             \
  }                                                                                                                     \
  extern "C" asn1::SRSASN_CODE real_unpack_c_##SUFFIX(TYPE&, asn1::cbit_ref*, TYPE, TYPE, bool)                         \
      asm("__real_" MANGLED_UNPACK);                                                                                    \
  extern "C" asn1::SRSASN_CODE wrap_unpack_c_##SUFFIX(TYPE& out, asn1::cbit_ref* self, TYPE lb, TYPE ub, bool aligned)  \
      asm("__wrap_" MANGLED_UNPACK);                                                                                    \
  extern "C" asn1::SRSASN_CODE wrap_unpack_c_##SUFFIX(TYPE& out, asn1::cbit_ref* self, TYPE lb, TYPE ub, bool aligned)  \
  {                                                                                                                     \
    if (not asn1::zig_codec_bridge::active()) {                                                                         \
      return real_unpack_c_##SUFFIX(out, self, lb, ub, aligned);                                                        \
    }                                                                                                                   \
    return asn1::zig_codec_bridge::unpack_constrained_typed<TYPE>(out, *self, lb, ub, aligned);                         \
  }

SRSRAN_DEFINE_WRAP_CONSTRAINED(i8, int8_t, "_ZN4asn129pack_constrained_whole_numberIaEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b", "_ZN4asn131unpack_constrained_whole_numberIaEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b")
SRSRAN_DEFINE_WRAP_CONSTRAINED(u8, uint8_t, "_ZN4asn129pack_constrained_whole_numberIhEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b", "_ZN4asn131unpack_constrained_whole_numberIhEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b")
SRSRAN_DEFINE_WRAP_CONSTRAINED(i16, int16_t, "_ZN4asn129pack_constrained_whole_numberIsEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b", "_ZN4asn131unpack_constrained_whole_numberIsEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b")
SRSRAN_DEFINE_WRAP_CONSTRAINED(u16, uint16_t, "_ZN4asn129pack_constrained_whole_numberItEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b", "_ZN4asn131unpack_constrained_whole_numberItEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b")
SRSRAN_DEFINE_WRAP_CONSTRAINED(i32, int32_t, "_ZN4asn129pack_constrained_whole_numberIiEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b", "_ZN4asn131unpack_constrained_whole_numberIiEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b")
SRSRAN_DEFINE_WRAP_CONSTRAINED(u32, uint32_t, "_ZN4asn129pack_constrained_whole_numberIjEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b", "_ZN4asn131unpack_constrained_whole_numberIjEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b")
SRSRAN_DEFINE_WRAP_CONSTRAINED(i64, int64_t, "_ZN4asn129pack_constrained_whole_numberIlEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b", "_ZN4asn131unpack_constrained_whole_numberIlEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b")
SRSRAN_DEFINE_WRAP_CONSTRAINED(u64, uint64_t, "_ZN4asn129pack_constrained_whole_numberImEENS_11SRSASN_CODEERNS_7bit_refET_S4_S4_b", "_ZN4asn131unpack_constrained_whole_numberImEENS_11SRSASN_CODEERT_RNS_8cbit_refES2_S2_b")

#define SRSRAN_DEFINE_WRAP_NORM(SUFFIX, TYPE, MANGLED_PACK, MANGLED_UNPACK)                                             \
  extern "C" asn1::SRSASN_CODE real_pack_n_##SUFFIX(asn1::bit_ref*, TYPE) asm("__real_" MANGLED_PACK);                 \
  extern "C" asn1::SRSASN_CODE wrap_pack_n_##SUFFIX(asn1::bit_ref* self, TYPE n) asm("__wrap_" MANGLED_PACK);           \
  extern "C" asn1::SRSASN_CODE wrap_pack_n_##SUFFIX(asn1::bit_ref* self, TYPE n)                                        \
  {                                                                                                                     \
    if (not asn1::zig_codec_bridge::active()) {                                                                         \
      return real_pack_n_##SUFFIX(self, n);                                                                             \
    }                                                                                                                   \
    return asn1::zig_codec_bridge::pack_norm_small_typed<TYPE>(*self, n);                                               \
  }                                                                                                                     \
  extern "C" asn1::SRSASN_CODE real_unpack_n_##SUFFIX(TYPE&, asn1::cbit_ref*)                                           \
      asm("__real_" MANGLED_UNPACK);                                                                                    \
  extern "C" asn1::SRSASN_CODE wrap_unpack_n_##SUFFIX(TYPE& out, asn1::cbit_ref* self)                                  \
      asm("__wrap_" MANGLED_UNPACK);                                                                                    \
  extern "C" asn1::SRSASN_CODE wrap_unpack_n_##SUFFIX(TYPE& out, asn1::cbit_ref* self)                                  \
  {                                                                                                                     \
    if (not asn1::zig_codec_bridge::active()) {                                                                         \
      return real_unpack_n_##SUFFIX(out, self);                                                                         \
    }                                                                                                                   \
    return asn1::zig_codec_bridge::unpack_norm_small_typed<TYPE>(out, *self);                                           \
  }

SRSRAN_DEFINE_WRAP_NORM(u8, uint8_t, "_ZN4asn136pack_norm_small_non_neg_whole_numberIhEENS_11SRSASN_CODEERNS_7bit_refET_", "_ZN4asn138unpack_norm_small_non_neg_whole_numberIhEENS_11SRSASN_CODEERT_RNS_8cbit_refE")
SRSRAN_DEFINE_WRAP_NORM(u16, uint16_t, "_ZN4asn136pack_norm_small_non_neg_whole_numberItEENS_11SRSASN_CODEERNS_7bit_refET_", "_ZN4asn138unpack_norm_small_non_neg_whole_numberItEENS_11SRSASN_CODEERT_RNS_8cbit_refE")
SRSRAN_DEFINE_WRAP_NORM(u32, uint32_t, "_ZN4asn136pack_norm_small_non_neg_whole_numberIjEENS_11SRSASN_CODEERNS_7bit_refET_", "_ZN4asn138unpack_norm_small_non_neg_whole_numberIjEENS_11SRSASN_CODEERT_RNS_8cbit_refE")
SRSRAN_DEFINE_WRAP_NORM(u64, uint64_t, "_ZN4asn136pack_norm_small_non_neg_whole_numberImEENS_11SRSASN_CODEERNS_7bit_refET_", "_ZN4asn138unpack_norm_small_non_neg_whole_numberImEENS_11SRSASN_CODEERT_RNS_8cbit_refE")

extern "C" asn1::SRSASN_CODE real_pack_enum3(asn1::bit_ref*, uint32_t, uint32_t)
    asm("__real__ZN4asn19pack_enumERNS_7bit_refEjj");
extern "C" asn1::SRSASN_CODE wrap_pack_enum3(asn1::bit_ref* self, uint32_t e, uint32_t nbits)
    asm("__wrap__ZN4asn19pack_enumERNS_7bit_refEjj");
extern "C" asn1::SRSASN_CODE wrap_pack_enum3(asn1::bit_ref* self, uint32_t e, uint32_t nbits)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_pack_enum3(self, e, nbits);
  }
  return asn1::zig_codec_bridge::pack_enum3(*self, e, nbits);
}

extern "C" asn1::SRSASN_CODE real_pack_enum4(asn1::bit_ref*, uint32_t, uint32_t, uint32_t)
    asm("__real__ZN4asn19pack_enumERNS_7bit_refEjjj");
extern "C" asn1::SRSASN_CODE wrap_pack_enum4(asn1::bit_ref* self, uint32_t e, uint32_t nbits, uint32_t nof_noext)
    asm("__wrap__ZN4asn19pack_enumERNS_7bit_refEjjj");
extern "C" asn1::SRSASN_CODE wrap_pack_enum4(asn1::bit_ref* self, uint32_t e, uint32_t nbits, uint32_t nof_noext)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_pack_enum4(self, e, nbits, nof_noext);
  }
  return asn1::zig_codec_bridge::pack_enum4(*self, e, nbits, nof_noext);
}

extern "C" asn1::SRSASN_CODE real_pack_enum5(asn1::bit_ref*, uint32_t, uint32_t, uint32_t, bool)
    asm("__real__ZN4asn19pack_enumERNS_7bit_refEjjjb");
extern "C" asn1::SRSASN_CODE wrap_pack_enum5(asn1::bit_ref* self, uint32_t e, uint32_t nof_types, uint32_t nof_exts, bool has_ext)
    asm("__wrap__ZN4asn19pack_enumERNS_7bit_refEjjjb");
extern "C" asn1::SRSASN_CODE wrap_pack_enum5(asn1::bit_ref* self, uint32_t e, uint32_t nof_types, uint32_t nof_exts, bool has_ext)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_pack_enum5(self, e, nof_types, nof_exts, has_ext);
  }
  return asn1::zig_codec_bridge::pack_enum_full(*self, e, nof_types, nof_exts, has_ext);
}

extern "C" asn1::ValOrError real_unpack_enum(uint32_t, uint32_t, bool, asn1::cbit_ref*)
    asm("__real__ZN4asn111unpack_enumEjjbRNS_8cbit_refE");
extern "C" asn1::ValOrError wrap_unpack_enum(uint32_t nof_types, uint32_t nof_exts, bool has_ext, asn1::cbit_ref* self)
    asm("__wrap__ZN4asn111unpack_enumEjjbRNS_8cbit_refE");
extern "C" asn1::ValOrError wrap_unpack_enum(uint32_t nof_types, uint32_t nof_exts, bool has_ext, asn1::cbit_ref* self)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_unpack_enum(nof_types, nof_exts, has_ext, self);
  }
  return asn1::zig_codec_bridge::unpack_enum_full(nof_types, nof_exts, has_ext, *self);
}

extern "C" asn1::SRSASN_CODE real_bitstring_pack(asn1::bit_ref*, const uint8_t*, uint32_t, uint32_t, uint32_t, bool, bool)
    asm("__real__ZN4asn115bitstring_utils4packERNS_7bit_refEPKhjjjbb");
extern "C" asn1::SRSASN_CODE wrap_bitstring_pack(asn1::bit_ref* self, const uint8_t* data, uint32_t len, uint32_t lb, uint32_t ub, bool has_ext, bool is_aligned)
    asm("__wrap__ZN4asn115bitstring_utils4packERNS_7bit_refEPKhjjjbb");
extern "C" asn1::SRSASN_CODE wrap_bitstring_pack(asn1::bit_ref* self, const uint8_t* data, uint32_t len, uint32_t lb, uint32_t ub, bool has_ext, bool is_aligned)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_bitstring_pack(self, data, len, lb, ub, has_ext, is_aligned);
  }
  return asn1::zig_codec_bridge::pack_bitstring(*self, data, len, lb, ub, has_ext, is_aligned);
}

extern "C" asn1::SRSASN_CODE real_bitstring_unpack_length_prefix(uint32_t&, asn1::cbit_ref*, uint32_t, uint32_t, bool, bool)
    asm("__real__ZN4asn115bitstring_utils20unpack_length_prefixERjRNS_8cbit_refEjjbb");
extern "C" asn1::SRSASN_CODE wrap_bitstring_unpack_length_prefix(uint32_t& len, asn1::cbit_ref* self, uint32_t lb, uint32_t ub, bool has_ext, bool is_aligned)
    asm("__wrap__ZN4asn115bitstring_utils20unpack_length_prefixERjRNS_8cbit_refEjjbb");
extern "C" asn1::SRSASN_CODE wrap_bitstring_unpack_length_prefix(uint32_t& len, asn1::cbit_ref* self, uint32_t lb, uint32_t ub, bool has_ext, bool is_aligned)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_bitstring_unpack_length_prefix(len, self, lb, ub, has_ext, is_aligned);
  }
  return asn1::zig_codec_bridge::unpack_length_prefix(len, *self, lb, ub, has_ext, is_aligned);
}

extern "C" asn1::SRSASN_CODE real_bitstring_unpack_bitfield(uint8_t*, asn1::cbit_ref*, uint32_t, uint32_t, uint32_t, bool)
    asm("__real__ZN4asn115bitstring_utils15unpack_bitfieldEPhRNS_8cbit_refEjjjb");
extern "C" asn1::SRSASN_CODE wrap_bitstring_unpack_bitfield(uint8_t* buf, asn1::cbit_ref* self, uint32_t n, uint32_t lb, uint32_t ub, bool is_aligned)
    asm("__wrap__ZN4asn115bitstring_utils15unpack_bitfieldEPhRNS_8cbit_refEjjjb");
extern "C" asn1::SRSASN_CODE wrap_bitstring_unpack_bitfield(uint8_t* buf, asn1::cbit_ref* self, uint32_t n, uint32_t lb, uint32_t ub, bool is_aligned)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_bitstring_unpack_bitfield(buf, self, n, lb, ub, is_aligned);
  }
  return asn1::zig_codec_bridge::unpack_bitfield(buf, *self, n, lb, ub, is_aligned);
}

extern "C" asn1::SRSASN_CODE real_string_pack(asn1::bit_ref*, const std::string&, size_t, size_t, size_t, size_t, bool, bool)
    asm("__real__ZN4asn116asn_string_utils4packERNS_7bit_refERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEmmmmbb");
extern "C" asn1::SRSASN_CODE wrap_string_pack(asn1::bit_ref* self, const std::string& s, size_t lb, size_t ub, size_t alb, size_t aub, bool ext, bool aligned)
    asm("__wrap__ZN4asn116asn_string_utils4packERNS_7bit_refERKNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEEmmmmbb");
extern "C" asn1::SRSASN_CODE wrap_string_pack(asn1::bit_ref* self, const std::string& s, size_t lb, size_t ub, size_t alb, size_t aub, bool ext, bool aligned)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_string_pack(self, s, lb, ub, alb, aub, ext, aligned);
  }
  return asn1::zig_codec_bridge::pack_string(*self, s, lb, ub, alb, aub, ext, aligned);
}

extern "C" asn1::SRSASN_CODE real_string_unpack(std::string&, asn1::cbit_ref*, size_t, size_t, size_t, size_t, bool, bool)
    asm("__real__ZN4asn116asn_string_utils6unpackERNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEERNS_8cbit_refEmmmmbb");
extern "C" asn1::SRSASN_CODE wrap_string_unpack(std::string& s, asn1::cbit_ref* self, size_t lb, size_t ub, size_t alb, size_t aub, bool ext, bool aligned)
    asm("__wrap__ZN4asn116asn_string_utils6unpackERNSt7__cxx1112basic_stringIcSt11char_traitsIcESaIcEEERNS_8cbit_refEmmmmbb");
extern "C" asn1::SRSASN_CODE wrap_string_unpack(std::string& s, asn1::cbit_ref* self, size_t lb, size_t ub, size_t alb, size_t aub, bool ext, bool aligned)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_string_unpack(s, self, lb, ub, alb, aub, ext, aligned);
  }
  return asn1::zig_codec_bridge::unpack_string(s, *self, lb, ub, alb, aub, ext, aligned);
}

extern "C" asn1::SRSASN_CODE real_unconstrained_real_pack(asn1::bit_ref*, float, bool)
    asm("__real__ZN4asn123pack_unconstrained_realERNS_7bit_refEfb");
extern "C" asn1::SRSASN_CODE wrap_unconstrained_real_pack(asn1::bit_ref* self, float n, bool aligned)
    asm("__wrap__ZN4asn123pack_unconstrained_realERNS_7bit_refEfb");
extern "C" asn1::SRSASN_CODE wrap_unconstrained_real_pack(asn1::bit_ref* self, float n, bool aligned)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_unconstrained_real_pack(self, n, aligned);
  }
  return asn1::zig_codec_bridge::pack_real(*self, n, aligned);
}

extern "C" asn1::SRSASN_CODE real_unconstrained_real_unpack(float&, asn1::cbit_ref*, bool)
    asm("__real__ZN4asn125unpack_unconstrained_realERfRNS_8cbit_refEb");
extern "C" asn1::SRSASN_CODE wrap_unconstrained_real_unpack(float& n, asn1::cbit_ref* self, bool aligned)
    asm("__wrap__ZN4asn125unpack_unconstrained_realERfRNS_8cbit_refEb");
extern "C" asn1::SRSASN_CODE wrap_unconstrained_real_unpack(float& n, asn1::cbit_ref* self, bool aligned)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_unconstrained_real_unpack(n, self, aligned);
  }
  return asn1::zig_codec_bridge::unpack_real(n, *self, aligned);
}

#define SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE(SUFFIX, TYPE, MPACK, MUNPACK)                                       \
  extern "C" asn1::SRSASN_CODE real_uw_pack_##SUFFIX(asn1::bit_ref*, TYPE, bool) asm("__real_" MPACK);                \
  extern "C" asn1::SRSASN_CODE wrap_uw_pack_##SUFFIX(asn1::bit_ref* self, TYPE n, bool aligned) asm("__wrap_" MPACK);  \
  extern "C" asn1::SRSASN_CODE wrap_uw_pack_##SUFFIX(asn1::bit_ref* self, TYPE n, bool aligned)                         \
  {                                                                                                                     \
    if (not asn1::zig_codec_bridge::active()) {                                                                         \
      return real_uw_pack_##SUFFIX(self, n, aligned);                                                                   \
    }                                                                                                                   \
    return asn1::zig_codec_bridge::pack_unconstrained_whole_typed<TYPE>(*self, n, aligned);                             \
  }                                                                                                                     \
  extern "C" asn1::SRSASN_CODE real_uw_unpack_##SUFFIX(TYPE&, asn1::cbit_ref*, uint32_t, bool) asm("__real_" MUNPACK); \
  extern "C" asn1::SRSASN_CODE wrap_uw_unpack_##SUFFIX(TYPE& out, asn1::cbit_ref* self, uint32_t len, bool aligned)     \
      asm("__wrap_" MUNPACK);                                                                                           \
  extern "C" asn1::SRSASN_CODE wrap_uw_unpack_##SUFFIX(TYPE& out, asn1::cbit_ref* self, uint32_t len, bool aligned)     \
  {                                                                                                                     \
    if (not asn1::zig_codec_bridge::active()) {                                                                         \
      return real_uw_unpack_##SUFFIX(out, self, len, aligned);                                                          \
    }                                                                                                                   \
    return asn1::zig_codec_bridge::unpack_unconstrained_whole_typed<TYPE>(out, *self, len, aligned);                     \
  }

SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE(i8, int8_t, "_ZN4asn131pack_unconstrained_whole_numberIaEENS_11SRSASN_CODEERNS_7bit_refET_b", "_ZN4asn133unpack_unconstrained_whole_numberIaEENS_11SRSASN_CODEERT_RNS_8cbit_refEjb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE(u8, uint8_t, "_ZN4asn131pack_unconstrained_whole_numberIhEENS_11SRSASN_CODEERNS_7bit_refET_b", "_ZN4asn133unpack_unconstrained_whole_numberIhEENS_11SRSASN_CODEERT_RNS_8cbit_refEjb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE(i16, int16_t, "_ZN4asn131pack_unconstrained_whole_numberIsEENS_11SRSASN_CODEERNS_7bit_refET_b", "_ZN4asn133unpack_unconstrained_whole_numberIsEENS_11SRSASN_CODEERT_RNS_8cbit_refEjb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE(u16, uint16_t, "_ZN4asn131pack_unconstrained_whole_numberItEENS_11SRSASN_CODEERNS_7bit_refET_b", "_ZN4asn133unpack_unconstrained_whole_numberItEENS_11SRSASN_CODEERT_RNS_8cbit_refEjb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE(i32, int32_t, "_ZN4asn131pack_unconstrained_whole_numberIiEENS_11SRSASN_CODEERNS_7bit_refET_b", "_ZN4asn133unpack_unconstrained_whole_numberIiEENS_11SRSASN_CODEERT_RNS_8cbit_refEjb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE(u32, uint32_t, "_ZN4asn131pack_unconstrained_whole_numberIjEENS_11SRSASN_CODEERNS_7bit_refET_b", "_ZN4asn133unpack_unconstrained_whole_numberIjEENS_11SRSASN_CODEERT_RNS_8cbit_refEjb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE(i64, int64_t, "_ZN4asn131pack_unconstrained_whole_numberIlEENS_11SRSASN_CODEERNS_7bit_refET_b", "_ZN4asn133unpack_unconstrained_whole_numberIlEENS_11SRSASN_CODEERT_RNS_8cbit_refEjb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE(u64, uint64_t, "_ZN4asn131pack_unconstrained_whole_numberImEENS_11SRSASN_CODEERNS_7bit_refET_b", "_ZN4asn133unpack_unconstrained_whole_numberImEENS_11SRSASN_CODEERT_RNS_8cbit_refEjb")

#define SRSRAN_DEFINE_WRAP_UNCONSTRAINED_INT(SUFFIX, TYPE, MPACK, MUNPACK)                                       \
  extern "C" asn1::SRSASN_CODE real_ui_pack_##SUFFIX(asn1::bit_ref*, TYPE, bool, bool) asm("__real_" MPACK);   \
  extern "C" asn1::SRSASN_CODE wrap_ui_pack_##SUFFIX(asn1::bit_ref* self, TYPE n, bool has_ext, bool aligned)    \
      asm("__wrap_" MPACK);                                                                                      \
  extern "C" asn1::SRSASN_CODE wrap_ui_pack_##SUFFIX(asn1::bit_ref* self, TYPE n, bool has_ext, bool aligned)    \
  {                                                                                                              \
    if (not asn1::zig_codec_bridge::active()) {                                                                  \
      return real_ui_pack_##SUFFIX(self, n, has_ext, aligned);                                                   \
    }                                                                                                            \
    return asn1::zig_codec_bridge::pack_unconstrained_integer_typed<TYPE>(*self, n, has_ext, aligned);            \
  }                                                                                                              \
  extern "C" asn1::SRSASN_CODE real_ui_unpack_##SUFFIX(TYPE&, asn1::cbit_ref*, bool, bool) asm("__real_" MUNPACK);\
  extern "C" asn1::SRSASN_CODE wrap_ui_unpack_##SUFFIX(TYPE& out, asn1::cbit_ref* self, bool has_ext, bool aligned) \
      asm("__wrap_" MUNPACK);                                                                                    \
  extern "C" asn1::SRSASN_CODE wrap_ui_unpack_##SUFFIX(TYPE& out, asn1::cbit_ref* self, bool has_ext, bool aligned) \
  {                                                                                                              \
    if (not asn1::zig_codec_bridge::active()) {                                                                  \
      return real_ui_unpack_##SUFFIX(out, self, has_ext, aligned);                                               \
    }                                                                                                            \
    return asn1::zig_codec_bridge::unpack_unconstrained_integer_typed<TYPE>(out, *self, has_ext, aligned);        \
  }

SRSRAN_DEFINE_WRAP_UNCONSTRAINED_INT(i8, int8_t, "_ZN4asn126pack_unconstrained_integerIaEENS_11SRSASN_CODEERNS_7bit_refET_bb", "_ZN4asn128unpack_unconstrained_integerIaEENS_11SRSASN_CODEERT_RNS_8cbit_refEbb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_INT(i16, int16_t, "_ZN4asn126pack_unconstrained_integerIsEENS_11SRSASN_CODEERNS_7bit_refET_bb", "_ZN4asn128unpack_unconstrained_integerIsEENS_11SRSASN_CODEERT_RNS_8cbit_refEbb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_INT(i32, int32_t, "_ZN4asn126pack_unconstrained_integerIiEENS_11SRSASN_CODEERNS_7bit_refET_bb", "_ZN4asn128unpack_unconstrained_integerIiEENS_11SRSASN_CODEERT_RNS_8cbit_refEbb")
SRSRAN_DEFINE_WRAP_UNCONSTRAINED_INT(i64, int64_t, "_ZN4asn126pack_unconstrained_integerIlEENS_11SRSASN_CODEERNS_7bit_refET_bb", "_ZN4asn128unpack_unconstrained_integerIlEENS_11SRSASN_CODEERT_RNS_8cbit_refEbb")

extern "C" asn1::SRSASN_CODE real_bit_ref_pack_bytes_span(asn1::bit_ref*, srsran::span<const uint8_t>)
    asm("__real__ZN4asn17bit_ref10pack_bytesEN6srsran4spanIKhEE");
extern "C" asn1::SRSASN_CODE wrap_bit_ref_pack_bytes_span(asn1::bit_ref* self, srsran::span<const uint8_t> bytes)
    asm("__wrap__ZN4asn17bit_ref10pack_bytesEN6srsran4spanIKhEE");
extern "C" asn1::SRSASN_CODE wrap_bit_ref_pack_bytes_span(asn1::bit_ref* self, srsran::span<const uint8_t> bytes)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_bit_ref_pack_bytes_span(self, bytes);
  }
  return asn1::zig_codec_bridge::pack_byte_range(*self, bytes.data(), static_cast<uint32_t>(bytes.size()));
}

extern "C" asn1::SRSASN_CODE real_bit_ref_pack_bytes_view(asn1::bit_ref*, srsran::byte_buffer_view)
    asm("__real__ZN4asn17bit_ref10pack_bytesEN6srsran16byte_buffer_viewE");
extern "C" asn1::SRSASN_CODE wrap_bit_ref_pack_bytes_view(asn1::bit_ref* self, srsran::byte_buffer_view bytes)
    asm("__wrap__ZN4asn17bit_ref10pack_bytesEN6srsran16byte_buffer_viewE");
extern "C" asn1::SRSASN_CODE wrap_bit_ref_pack_bytes_view(asn1::bit_ref* self, srsran::byte_buffer_view bytes)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_bit_ref_pack_bytes_view(self, bytes);
  }
  return asn1::zig_codec_bridge::pack_byte_view(*self, bytes);
}

extern "C" asn1::SRSASN_CODE real_cbit_ref_unpack_bytes(asn1::cbit_ref*, srsran::span<uint8_t>)
    asm("__real__ZN4asn18cbit_ref12unpack_bytesEN6srsran4spanIhEE");
extern "C" asn1::SRSASN_CODE wrap_cbit_ref_unpack_bytes(asn1::cbit_ref* self, srsran::span<uint8_t> bytes)
    asm("__wrap__ZN4asn18cbit_ref12unpack_bytesEN6srsran4spanIhEE");
extern "C" asn1::SRSASN_CODE wrap_cbit_ref_unpack_bytes(asn1::cbit_ref* self, srsran::span<uint8_t> bytes)
{
  if (not asn1::zig_codec_bridge::active()) {
    return real_cbit_ref_unpack_bytes(self, bytes);
  }
  return asn1::zig_codec_bridge::unpack_byte_range(*self, bytes.data(), static_cast<uint32_t>(bytes.size()));
}

#define SRSRAN_DEFINE_WRAP_OCTSTRING(SUFFIX, AL, TEMPLATE_ARG, MPACK, MUNPACK)                                         \
  extern "C" asn1::SRSASN_CODE real_oct_pack_##SUFFIX(                                                               \
      const asn1::unbounded_octstring<TEMPLATE_ARG>* self, asn1::bit_ref* bref) asm("__real_" MPACK);                \
  extern "C" asn1::SRSASN_CODE wrap_oct_pack_##SUFFIX(                                                               \
      const asn1::unbounded_octstring<TEMPLATE_ARG>* self, asn1::bit_ref* bref) asm("__wrap_" MPACK);                \
  extern "C" asn1::SRSASN_CODE wrap_oct_pack_##SUFFIX(                                                               \
      const asn1::unbounded_octstring<TEMPLATE_ARG>* self, asn1::bit_ref* bref)                                      \
  {                                                                                                                  \
    if (not asn1::zig_codec_bridge::active()) {                                                                      \
      return real_oct_pack_##SUFFIX(self, bref);                                                                     \
    }                                                                                                                \
    return asn1::zig_codec_bridge::pack_unbounded_octstring<AL>(*self, *bref);                                       \
  }                                                                                                                  \
  extern "C" asn1::SRSASN_CODE real_oct_unpack_##SUFFIX(                                                             \
      asn1::unbounded_octstring<TEMPLATE_ARG>* self, asn1::cbit_ref* bref) asm("__real_" MUNPACK);                   \
  extern "C" asn1::SRSASN_CODE wrap_oct_unpack_##SUFFIX(                                                             \
      asn1::unbounded_octstring<TEMPLATE_ARG>* self, asn1::cbit_ref* bref) asm("__wrap_" MUNPACK);                   \
  extern "C" asn1::SRSASN_CODE wrap_oct_unpack_##SUFFIX(                                                             \
      asn1::unbounded_octstring<TEMPLATE_ARG>* self, asn1::cbit_ref* bref)                                           \
  {                                                                                                                  \
    if (not asn1::zig_codec_bridge::active()) {                                                                      \
      return real_oct_unpack_##SUFFIX(self, bref);                                                                   \
    }                                                                                                                \
    return asn1::zig_codec_bridge::unpack_unbounded_octstring<AL>(*self, *bref);                                     \
  }

SRSRAN_DEFINE_WRAP_OCTSTRING(u, false, false, "_ZNK4asn119unbounded_octstringILb0EE4packERNS_7bit_refE", "_ZN4asn119unbounded_octstringILb0EE6unpackERNS_8cbit_refE")
SRSRAN_DEFINE_WRAP_OCTSTRING(a, true, true, "_ZNK4asn119unbounded_octstringILb1EE4packERNS_7bit_refE", "_ZN4asn119unbounded_octstringILb1EE6unpackERNS_8cbit_refE")

#undef SRSRAN_DEFINE_WRAP_OCTSTRING
#undef SRSRAN_DEFINE_WRAP_PACK
#undef SRSRAN_DEFINE_WRAP_UNPACK
#undef SRSRAN_DEFINE_WRAP_CONSTRAINED
#undef SRSRAN_DEFINE_WRAP_NORM
#undef SRSRAN_DEFINE_WRAP_UNCONSTRAINED_WHOLE
#undef SRSRAN_DEFINE_WRAP_UNCONSTRAINED_INT
