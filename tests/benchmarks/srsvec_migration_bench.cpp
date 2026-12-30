// Copyright 2021-2026 Software Radio Systems Limited
// SPDX-License-Identifier: AGPL-3.0-or-later

#include "srsran/srsvec/add.h"
#include "srsran/srsvec/clip.h"
#include "srsran/srsvec/conversion.h"
#include "srsran/srsvec/dot_prod.h"
#include "srsran/srsvec/modulus_square.h"
#include "srsran/srsvec/prod.h"
#include "srsran/srsvec/sc_prod.h"
#include <chrono>
#include <complex>
#include <cstdio>
#include <vector>

using namespace srsran;
using clock_type = std::chrono::steady_clock;

template <typename Fn>
double measure(Fn&& fn, std::size_t reps = 20000)
{
  for (std::size_t i = 0; i != 100; ++i) {
    fn();
  }
  const auto t0 = clock_type::now();
  for (std::size_t i = 0; i != reps; ++i) {
    fn();
  }
  const auto t1 = clock_type::now();
  return std::chrono::duration<double, std::nano>(t1 - t0).count() / static_cast<double>(reps);
}

int main()
{
  constexpr std::size_t n = 4096;

  std::vector<float>   xf(n), yf(n), zf(n);
  std::vector<cf_t>    xc(n), yc(n), zc(n);
  std::vector<int16_t> xi(n), iout(2 * n);
  for (std::size_t i = 0; i != n; ++i) {
    xf[i] = static_cast<float>(i % 17) * 0.125F - 1.0F;
    yf[i] = static_cast<float>(i % 13) * 0.25F - 1.5F;
    xc[i] = cf_t(xf[i], yf[i]);
    yc[i] = cf_t(yf[i], xf[i] * 0.5F);
    xi[i] = static_cast<int16_t>(static_cast<int>(i % 2001) - 1000);
  }

  const double add_f        = measure([&] { srsvec::add(zf, xf, yf); });
  const double add_c        = measure([&] { srsvec::add(zc, xc, yc); });
  const double prod_c       = measure([&] { srsvec::prod(zc, xc, yc); });
  const double sc_prod_c    = measure([&] { srsvec::sc_prod(zc, xc, cf_t(0.5F, -0.25F)); });
  const double dot_c        = measure([&] {
    volatile cf_t v = srsvec::dot_prod(xc, yc);
    (void)v;
  }, 10000);
  const double modsq        = measure([&] { srsvec::modulus_square(zf, xc); });
  const double clip_c       = measure([&] {
    volatile unsigned v = srsvec::clip_magnitude(zc, xc, 0.5F);
    (void)v;
  });
  const double convert_i    = measure([&] { srsvec::convert(iout, xc, 1000.0F); });
  const double convert_f    = measure([&] { srsvec::convert(zf, xi, 1000.0F); });

  std::printf("add_f32 %.2f\n", add_f);
  std::printf("add_cf32 %.2f\n", add_c);
  std::printf("prod_cf32 %.2f\n", prod_c);
  std::printf("sc_prod_cf32 %.2f\n", sc_prod_c);
  std::printf("dot_prod_cf32 %.2f\n", dot_c);
  std::printf("modulus_square_cf32 %.2f\n", modsq);
  std::printf("clip_magnitude_cf32 %.2f\n", clip_c);
  std::printf("convert_cf32_i16 %.2f\n", convert_i);
  std::printf("convert_i16_f32 %.2f\n", convert_f);
  return 0;
}
