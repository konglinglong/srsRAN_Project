/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#pragma once

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef void (*srslog_zig_append_fn)(void* ctx, const char* data, size_t len);

/// \brief Copies input skipping all '#' characters into out.
/// \return number of bytes written.
size_t srslog_zig_remove_sharp_chars(const char* in, size_t len, char* out, size_t out_cap);

/// \brief Formats the contextual text formatter metadata prefix.
void srslog_zig_format_metadata(srslog_zig_append_fn append,
                                void*                ctx,
                                int64_t              time_sec,
                                uint32_t             time_usec,
                                const char*          log_name,
                                size_t               log_name_len,
                                char                 log_tag,
                                uint8_t              context_enabled,
                                uint64_t             context_value,
                                const char*          label,
                                size_t               label_len);

/// \brief Formats the classic text formatter hex dump.
void srslog_zig_format_hex_dump(srslog_zig_append_fn append,
                                void*                ctx,
                                const uint8_t*       data,
                                size_t               len);

/// \brief Formats the JSON formatter hex dump field (without surrounding braces/newline).
void srslog_zig_format_json_hex_dump(srslog_zig_append_fn append,
                                     void*                ctx,
                                     const uint8_t*       data,
                                     size_t               len);


typedef int (*srslog_zig_backend_is_running_fn)(void* ctx);
typedef int (*srslog_zig_backend_try_process_fn)(void* ctx);
typedef void (*srslog_zig_backend_finish_fn)(void* ctx);

/// \brief Runs the backend worker loop, sleeping 100us while try_process returns 0.
void srslog_zig_backend_run(srslog_zig_backend_is_running_fn is_running,
                            srslog_zig_backend_try_process_fn try_process,
                            srslog_zig_backend_finish_fn finish,
                            void* ctx);



/// \brief Formats the local time as YYYY-MM-DDTHH:MM:SS into out. Returns bytes written (excluding NUL).
size_t srslog_zig_format_trace_time(char* out, size_t out_len);

/// \brief Returns non-zero if elapsed_us >= threshold_us.
int srslog_zig_duration_exceeds(int64_t elapsed_us, int64_t threshold_us);



/// \brief Writes data to a stdio FILE* and optionally flushes. Returns non-zero on success.
int srslog_zig_stream_write(void* file_handle, const char* data, size_t len, int flush);
int srslog_zig_stream_flush(void* file_handle);

/// \brief Selects syslog priority category from log entry text: 0=err, 1=warning, 2=info, 3=debug.
int srslog_zig_syslog_category(const char* data, size_t len);

/// \brief Updates file sink current_size and returns non-zero when rotation is required.
int srslog_zig_file_update_size(uint64_t max_size, uint64_t* current_size, uint64_t write_size);

/// \brief Converts srslog C API level enum to internal basic_levels value.
int srslog_zig_convert_c_level(int c_level);



/// \\brief Formats text formatter context/metric/list state transitions.
void srslog_zig_format_text_ctx_begin(srslog_zig_append_fn append, void* ctx, int one_line, const char* ctx_name, size_t len);
void srslog_zig_format_text_ctx_end_prefix(srslog_zig_append_fn append, void* ctx, int one_line);
void srslog_zig_format_text_set_begin(srslog_zig_append_fn append, void* ctx, int one_line, unsigned level, const char* name, size_t len);
void srslog_zig_format_text_set_end(srslog_zig_append_fn append, void* ctx, int one_line);
void srslog_zig_format_text_list_begin(srslog_zig_append_fn append, void* ctx, int one_line, unsigned level, const char* name, size_t len);
void srslog_zig_format_text_metric(srslog_zig_append_fn append,
                                   void* ctx,
                                   int one_line,
                                   unsigned level,
                                   const char* set_name,
                                   size_t set_name_len,
                                   const char* name,
                                   size_t name_len,
                                   const char* value,
                                   size_t value_len,
                                   const char* units,
                                   size_t units_len,
                                   unsigned needs_comma);

/// \\brief Formats JSON formatter context/scope/metric structure.
void srslog_zig_format_json_ctx_begin(srslog_zig_append_fn append, void* ctx);
void srslog_zig_format_json_ctx_end(srslog_zig_append_fn append, void* ctx);
void srslog_zig_format_json_set_begin(srslog_zig_append_fn append, void* ctx, unsigned indent, const char* name, size_t len);
void srslog_zig_format_json_list_open_object(srslog_zig_append_fn append, void* ctx, unsigned indent);
void srslog_zig_format_json_list_begin(srslog_zig_append_fn append, void* ctx, unsigned indent, const char* name, size_t len);
void srslog_zig_format_json_close_scope(srslog_zig_append_fn append, void* ctx, unsigned indent, int comma);
void srslog_zig_format_json_list_end(srslog_zig_append_fn append, void* ctx, unsigned indent, int comma);
void srslog_zig_format_json_metric(srslog_zig_append_fn append,
                                   void* ctx,
                                   unsigned indent,
                                   const char* name,
                                   size_t name_len,
                                   const char* value,
                                   size_t value_len,
                                   int is_string,
                                   int comma);

/// \\brief Splits a filename into base and optional extension offsets.
/// \\return 1 if an extension is present, 0 otherwise.
int srslog_zig_split_filename_extension(const char* filename, size_t len, size_t* base_len, size_t* ext_offset);

/// \\brief Appends basename with an optional .index suffix before the extension.
void srslog_zig_build_filename_with_index(srslog_zig_append_fn append, void* ctx, const char* basename, size_t len, size_t index);


#ifdef __cplusplus
}
#endif
