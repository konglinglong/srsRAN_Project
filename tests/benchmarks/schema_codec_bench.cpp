// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

#if defined(SRSRAN_USE_ZIG_PROTO)
#include "srsran/asn1/asn1_codec_bridge.h"
#include "srsran/asn1/e1ap/e1ap_ies.h"
#include "srsran/asn1/f1ap/f1ap_ies.h"
#include "srsran/asn1/generated_schema_adapters.h"
#include "srsran/asn1/ngap/ngap_ies.h"
#include <chrono>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <optional>
#include <vector>

namespace {

using clock_type = std::chrono::steady_clock;

template <typename Fn>
double measure_ns(Fn&& fn, uint32_t reps)
{
  for (uint32_t i = 0; i != 1000; ++i) {
    fn();
  }
  const auto t0 = clock_type::now();
  for (uint32_t i = 0; i != reps; ++i) {
    fn();
  }
  const auto t1 = clock_type::now();
  return std::chrono::duration<double, std::nano>(t1 - t0).count() / static_cast<double>(reps);
}

template <typename T>
bool pack_bytes(const T& obj, bool zig, std::vector<uint8_t>& out)
{
  srsran::byte_buffer                 buf;
  asn1::bit_ref                       wref(buf);
  std::optional<asn1::zig_codec_scope> scope;
  if (zig) {
    scope.emplace();
  }
  if (obj.pack(wref) != asn1::SRSASN_SUCCESS) {
    return false;
  }
  out.assign(buf.begin(), buf.end());
  return true;
}

template <typename T>
bool unpack_bytes(T& out, const std::vector<uint8_t>& bytes, bool zig)
{
  auto                                buf = srsran::byte_buffer::create(bytes).value();
  asn1::cbit_ref                      rref(buf);
  std::optional<asn1::zig_codec_scope> scope;
  if (zig) {
    scope.emplace();
  }
  return out.unpack(rref) == asn1::SRSASN_SUCCESS;
}

template <typename T>
void bench_schema(const char* name, const T& src, uint32_t reps)
{
  std::vector<uint8_t> cpp_bytes;
  std::vector<uint8_t> zig_bytes;
  if (not pack_bytes(src, false, cpp_bytes) or not pack_bytes(src, true, zig_bytes) or cpp_bytes != zig_bytes) {
    std::printf("MISMATCH %s\n", name);
    return;
  }
  T cpp_out;
  T zig_out;
  if (not unpack_bytes(cpp_out, cpp_bytes, false) or not unpack_bytes(zig_out, cpp_bytes, true)) {
    std::printf("UNPACK_FAIL %s\n", name);
    return;
  }

  double cpp_pack_ns = -1.0;
  double zig_pack_ns = -1.0;
  double cpp_unpack_ns = -1.0;
  double zig_unpack_ns = -1.0;
  for (bool zig : {false, true}) {
    int failures = 0;
    const double pack_ns = measure_ns([&] {
      srsran::byte_buffer                 buf;
      asn1::bit_ref                       wref(buf);
      std::optional<asn1::zig_codec_scope> scope;
      if (zig) {
        scope.emplace();
      }
      if (src.pack(wref) != asn1::SRSASN_SUCCESS) {
        ++failures;
      }
    }, reps);
    auto buf = srsran::byte_buffer::create(cpp_bytes).value();
    const double unpack_ns = measure_ns([&] {
      asn1::cbit_ref                      rref(buf);
      T                                   out;
      std::optional<asn1::zig_codec_scope> scope;
      if (zig) {
        scope.emplace();
      }
      if (out.unpack(rref) != asn1::SRSASN_SUCCESS) {
        ++failures;
      }
    }, reps);
    if (failures != 0) {
      std::printf("FAIL %s zig=%d\n", name, zig ? 1 : 0);
      return;
    }
    if (zig) {
      zig_pack_ns = pack_ns;
      zig_unpack_ns = unpack_ns;
    } else {
      cpp_pack_ns = pack_ns;
      cpp_unpack_ns = unpack_ns;
    }
  }
  std::printf("metric %s cpp_pack %.3f\n", name, cpp_pack_ns);
  std::printf("metric %s zig_pack %.3f\n", name, zig_pack_ns);
  std::printf("metric %s cpp_unpack %.3f\n", name, cpp_unpack_ns);
  std::printf("metric %s zig_unpack %.3f\n", name, zig_unpack_ns);
}

template <typename PackFn, typename UnpackFn>
void bench_adapter(const char* name, PackFn&& pack, UnpackFn&& unpack, uint32_t reps)
{
  uint8_t  buf[32] = {};
  uint32_t len     = 0;
  if (not pack(buf, sizeof(buf), &len) or len == 0) {
    std::printf("ADAPTER_PACK_FAIL %s\n", name);
    return;
  }
  int failures = 0;
  const double pack_ns = measure_ns([&] {
    uint32_t out_len = 0;
    if (not pack(buf, sizeof(buf), &out_len)) {
      ++failures;
    }
  }, reps);
  const double unpack_ns = measure_ns([&] {
    if (not unpack(buf, len)) {
      ++failures;
    }
  }, reps);
  if (failures != 0) {
    std::printf("ADAPTER_UNPACK_FAIL %s\n", name);
    return;
  }
  std::printf("metric %s adapter_pack %.3f\n", name, pack_ns);
  std::printf("metric %s adapter_unpack %.3f\n", name, unpack_ns);
}

} // namespace

int main(int argc, char** argv)
{
  const uint32_t reps = argc > 1 ? static_cast<uint32_t>(std::strtoul(argv[1], nullptr, 10)) : 100000;

  asn1::ngap::cause_c ngap_cause;
  ngap_cause.set_radio_network() = asn1::ngap::cause_radio_network_opts::unspecified;
  bench_schema("ngap_cause", ngap_cause, reps);

  asn1::e1ap::cause_c e1ap_cause;
  e1ap_cause.set_radio_network() = asn1::e1ap::cause_radio_network_opts::unspecified;
  bench_schema("e1ap_cause", e1ap_cause, reps);

  asn1::f1ap::cause_c f1ap_cause;
  f1ap_cause.set_radio_network() = asn1::f1ap::cause_radio_network_opts::unspecified;
  bench_schema("f1ap_cause", f1ap_cause, reps);

  asn1::f1ap::pos_srs_info_s pos_srs_info;
  pos_srs_info.ext            = false;
  pos_srs_info.pos_srs_res_id = 17;
  bench_schema("f1ap_pos_srs_info", pos_srs_info, reps);

  asn1::f1ap::nr_cgi_s nr_cgi;
  nr_cgi.ext             = false;
  nr_cgi.ie_exts_present = false;
  nr_cgi.plmn_id.from_string("00f110");
  nr_cgi.nr_cell_id.from_string("000000000000101111000110000101001110");
  bench_schema("f1ap_nr_cgi", nr_cgi, reps);

  asn1::e1ap::drb_failed_item_ng_ran_s drb_item;
  drb_item.ext             = false;
  drb_item.ie_exts_present = false;
  drb_item.drb_id          = 7;
  drb_item.cause.set_radio_network() = asn1::e1ap::cause_radio_network_opts::unspecified;
  bench_schema("e1ap_drb_failed_item_ng_ran", drb_item, reps);

  bench_adapter(
      "ngap_cause",
      [](uint8_t* out, uint32_t cap, uint32_t* len) {
        return srsran::asn1_schema_adapters::pack_ngap_cause(out, cap, 0, 0, len) == 0;
      },
      [](const uint8_t* in, uint32_t len) {
        uint32_t choice = 9;
        uint32_t value  = 9;
        return srsran::asn1_schema_adapters::unpack_ngap_cause(in, len, &choice, &value) == 0
               and choice == 0 and value == 0;
      },
      reps);
  bench_adapter(
      "e1ap_cause",
      [](uint8_t* out, uint32_t cap, uint32_t* len) {
        return srsran::asn1_schema_adapters::pack_e1ap_cause(out, cap, 0, 0, len) == 0;
      },
      [](const uint8_t* in, uint32_t len) {
        uint32_t choice = 9;
        uint32_t value  = 9;
        return srsran::asn1_schema_adapters::unpack_e1ap_cause(in, len, &choice, &value) == 0
               and choice == 0 and value == 0;
      },
      reps);
  bench_adapter(
      "f1ap_cause",
      [](uint8_t* out, uint32_t cap, uint32_t* len) {
        return srsran::asn1_schema_adapters::pack_f1ap_cause(out, cap, 0, 0, len) == 0;
      },
      [](const uint8_t* in, uint32_t len) {
        uint32_t choice = 9;
        uint32_t value  = 9;
        return srsran::asn1_schema_adapters::unpack_f1ap_cause(in, len, &choice, &value) == 0
               and choice == 0 and value == 0;
      },
      reps);
  bench_adapter(
      "f1ap_pos_srs_info",
      [](uint8_t* out, uint32_t cap, uint32_t* len) {
        return srsran::asn1_schema_adapters::pack_f1ap_pos_srs_info(out, cap, 0, 17, len) == 0;
      },
      [](const uint8_t* in, uint32_t len) {
        uint32_t ext   = 9;
        int64_t  value = 99;
        return srsran::asn1_schema_adapters::unpack_f1ap_pos_srs_info(in, len, &ext, &value) == 0
               and ext == 0 and value == 17;
      },
      reps);
  const uint8_t plmn[3] = {0x00, 0xf1, 0x10};
  const uint8_t cell[5] = {0x00, 0x0b, 0xc6, 0x14, 0xe0};
  bench_adapter(
      "f1ap_nr_cgi",
      [&](uint8_t* out, uint32_t cap, uint32_t* len) {
        return srsran::asn1_schema_adapters::pack_f1ap_nr_cgi(out, cap, 0, 0, plmn, cell, len) == 0;
      },
      [](const uint8_t* in, uint32_t len) {
        uint32_t ext     = 9;
        uint32_t present = 9;
        uint8_t  out_plmn[3] = {};
        uint8_t  out_cell[5] = {};
        return srsran::asn1_schema_adapters::unpack_f1ap_nr_cgi(
                   in, len, &ext, &present, out_plmn, out_cell)
                   == 0
               and ext == 0 and present == 0;
      },
      reps);
  bench_adapter(
      "e1ap_drb_failed_item_ng_ran",
      [](uint8_t* out, uint32_t cap, uint32_t* len) {
        return srsran::asn1_schema_adapters::pack_e1ap_drb_failed_item_ng_ran(
                   out, cap, 0, 0, 7, 0, 0, len)
               == 0;
      },
      [](const uint8_t* in, uint32_t len) {
        uint32_t ext     = 9;
        uint32_t present = 9;
        int64_t  drb_id  = 0;
        uint32_t choice  = 9;
        uint32_t value   = 9;
        return srsran::asn1_schema_adapters::unpack_e1ap_drb_failed_item_ng_ran(
                   in, len, &ext, &present, &drb_id, &choice, &value)
                   == 0
               and ext == 0 and present == 0 and drb_id == 7 and choice == 0 and value == 0;
      },
      reps);
  return 0;
}

#else

int main()
{
  std::printf("schema_codec_bench: ENABLE_ZIG_PROTO=OFF, benchmark skipped\n");
  return 0;
}

#endif
