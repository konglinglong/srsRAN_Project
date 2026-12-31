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

#include "srsran/radio/radio_factory.h"
#include <cmath>
#include <gtest/gtest.h>

using namespace srsran;

namespace {

radio_configuration::stream make_stream(double center_freq, double gain, const std::string& args)
{
  radio_configuration::channel ch;
  ch.freq.center_frequency_Hz = center_freq;
  ch.freq.lo_frequency_Hz     = 0.0;
  ch.gain_dB                  = gain;
  ch.args                     = args;
  radio_configuration::stream stream;
  stream.channels.push_back(ch);
  return stream;
}

radio_configuration::radio base_uhd_config()
{
  radio_configuration::radio config{};
  config.clock = {radio_configuration::clock_sources::source::DEFAULT,
                  radio_configuration::clock_sources::source::DEFAULT};
  config.tx_streams.push_back(make_stream(3.5e9, 20.0, "channel_arg0=123"));
  config.rx_streams.push_back(make_stream(3.5e9, 10.0, "channel_arg1=456"));
  config.sampling_rate_Hz = 1.92e6;
  config.otw_format       = radio_configuration::over_the_wire_format::DEFAULT;
  config.tx_mode          = radio_configuration::transmission_mode::continuous;
  config.power_ramping_us = 0.0F;
  config.args             = "";
  return config;
}

struct uhd_case {
  radio_configuration::radio config;
  std::string                message;
};

} // namespace

TEST(radio_uhd_validator_test, valid_and_invalid_configurations)
{
  std::unique_ptr<radio_factory> factory = create_radio_factory("uhd");
  ASSERT_NE(factory, nullptr);
  const radio_configuration::validator& validator = factory->get_configuration_validator();
  radio_configuration::radio             base      = base_uhd_config();

  std::vector<uhd_case> cases;
  cases.push_back({base, ""});

  auto c = base;
  c.clock.clock = radio_configuration::clock_sources::source::INTERNAL;
  c.otw_format  = radio_configuration::over_the_wire_format::SC16;
  cases.push_back({c, ""});

  c = base;
  c.clock.clock = static_cast<radio_configuration::clock_sources::source>(9);
  cases.push_back({c, "Invalid clock source.\n"});

  c = base;
  c.clock.sync = static_cast<radio_configuration::clock_sources::source>(9);
  cases.push_back({c, "Invalid sync source.\n"});

  c = base;
  c.tx_streams.clear();
  cases.push_back({c, "Transmit and receive number of streams must be equal.\n"});

  c = base;
  c.tx_streams.clear();
  c.rx_streams.clear();
  cases.push_back({c, "At least one transmit and one receive stream must be configured.\n"});

  c = base;
  c.tx_streams.front().channels.clear();
  cases.push_back({c, "Streams must contain at least one channel.\n"});

  c = base;
  c.tx_streams.front().channels.front().freq.center_frequency_Hz = 0.0;
  cases.push_back({c, "TX center frequency must be non-zero, NAN nor infinite.\n"});

  c = base;
  c.rx_streams.front().channels.front().freq.center_frequency_Hz = NAN;
  cases.push_back({c, "RX center frequency must be non-zero, NAN nor infinite.\n"});

  c = base;
  c.tx_streams.front().channels.front().gain_dB = INFINITY;
  cases.push_back({c, "Channel gain must not be NAN nor infinite.\n"});

  c = base;
  c.tx_streams.front().channels.front().args = "a-b";
  cases.push_back({c, "Arguments 'a-b' format is invalid.\n"});

  c = base;
  c.args = "type=b2";
  c.tx_streams.front().channels.push_back(
      {radio_configuration::lo_frequency{3.5e9, 0.0}, 20.0, ""});
  cases.push_back({c, "B2x0 devices do not support different number of transmit and receive antennas.\n"});

  c = base;
  c.sampling_rate_Hz = 0.0;
  cases.push_back({c, "The sampling rate must be non-zero, NAN nor infinite.\n"});

  c = base;
  c.sampling_rate_Hz = -1.0;
  cases.push_back({c, "The sampling rate must be greater than zero.\n"});

  c = base;
  c.otw_format = static_cast<radio_configuration::over_the_wire_format>(9);
  cases.push_back({c, "The selected over the wire format is not supported.\n"});

  c = base;
  c.power_ramping_us = -1.0F;
  cases.push_back({c, "Power ramping time, i.e., -1.0 us, must be positive or zero.\n"});

  for (const uhd_case& test_case : cases) {
    ::testing::internal::CaptureStdout();
    bool        is_valid = validator.is_configuration_valid(test_case.config);
    std::string output   = ::testing::internal::GetCapturedStdout();
    ASSERT_EQ(test_case.message.empty(), is_valid);
    ASSERT_EQ(output, test_case.message);
  }
}
