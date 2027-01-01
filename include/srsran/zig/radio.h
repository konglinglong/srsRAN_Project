/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#pragma once

#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/* M10 radio configuration validation helpers backed by Zig. */

typedef struct {
    double         center_frequency_hz;
    double         lo_frequency_hz;
    double         gain_db;
    const char*    args;
    uint32_t       args_len;
} srsran_radio_zig_channel;

typedef struct {
    const srsran_radio_zig_channel* channels;
    uint32_t                        nof_channels;
    const char*                     args;
    uint32_t                        args_len;
    uint32_t                        is_tx;
} srsran_radio_zig_stream;

typedef struct {
    uint32_t                       clock_src;
    uint32_t                       sync_src;
    const srsran_radio_zig_stream* tx_streams;
    uint32_t                       nof_tx_streams;
    const srsran_radio_zig_stream* rx_streams;
    uint32_t                       nof_rx_streams;
    double                         sampling_rate_hz;
    uint32_t                       otw_format;
    uint32_t                       tx_mode;
    float                          power_ramping_us;
    uint32_t                       has_b2_args;
} srsran_radio_zig_config;

typedef struct {
    const char* args;
    uint32_t    args_len;
} srsran_radio_zig_result;

/*
 * Returns 0 when the configuration is valid, otherwise the first validation error code.
 * ZMQ codes: 1 clock, 2 sync, 3 stream count mismatch, 4 no streams, 5 empty stream channels,
 * 6 center frequency, 7 custom LO, 8 gain, 9 channel args, 10 stream args, 11 sampling rate,
 * 12 negative sampling rate, 13 OTW format, 14 tx mode, 15 power ramping.
 * UHD codes: 1 clock, 2 sync, 3 stream count mismatch, 4 no streams, 5 empty stream channels,
 * 6 TX center frequency, 7 RX center frequency, 8 gain, 9 args format, 10 B2 antenna mismatch,
 * 11 sampling rate, 12 negative sampling rate, 13 OTW format, 14 negative power ramping.
 */
int32_t srsran_radio_zig_validate_zmq(const srsran_radio_zig_config* config,
                                      srsran_radio_zig_result*       result);

int32_t srsran_radio_zig_validate_uhd(const srsran_radio_zig_config* config,
                                      srsran_radio_zig_result*       result);

/* M13 P23 ZMQ channel validation and timestamp helpers. */
uint32_t srsran_radio_zig_zmq_socket_type_valid(int32_t actual, int32_t expected);
uint32_t srsran_radio_zig_zmq_tx_needs_align(uint64_t sample_count, uint64_t timestamp);
uint32_t srsran_radio_zig_zmq_tx_late(uint64_t sample_count, uint64_t timestamp);
uint64_t srsran_radio_zig_zmq_timestamp_add(uint64_t base, uint64_t increment);

#ifdef __cplusplus
}
#endif
