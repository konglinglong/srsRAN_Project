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

/// \brief Return codes used by the Zig support C ABI.
enum srsran_support_zig_status {
  SRSRAN_SUPPORT_ZIG_OK            = 0,
  SRSRAN_SUPPORT_ZIG_INVALID_ARGS  = -1,
  SRSRAN_SUPPORT_ZIG_NOT_FOUND     = -2,
};

/// \brief Finds the smallest prime number strictly greater than n.
/// \return SRSRAN_SUPPORT_ZIG_OK and writes the result to out, or SRSRAN_SUPPORT_ZIG_NOT_FOUND.
int srsran_support_zig_prime_greater_than(unsigned n, unsigned* out);

/// \brief Finds the largest prime number strictly smaller than n (precondition n < 3299).
/// \return SRSRAN_SUPPORT_ZIG_OK and writes the result to out, or SRSRAN_SUPPORT_ZIG_INVALID_ARGS.
int srsran_support_zig_prime_lower_than(unsigned n, unsigned* out);

/// \brief Callbacks used by the Zig bit_encoder implementation.
struct srsran_support_zig_bit_writer {
  void* ctx;
  /// Appends one zero byte to the underlying byte buffer. Returns non-zero on success.
  int (*append_zero_byte)(void* ctx);
  /// Adds val to the last byte of the underlying byte buffer. Returns non-zero on success.
  int (*add_last_byte)(void* ctx, uint8_t val);
};

/// \brief Appends n_bits of val (MSB first) into a bit stream.
/// \return non-zero on success, zero if the underlying byte buffer cannot grow.
int srsran_support_zig_bit_encode_pack(const struct srsran_support_zig_bit_writer* writer,
                                       uint8_t*                                     offset,
                                       uint64_t                                     val,
                                       uint32_t                                     n_bits);

/// \brief Advances a bit decoder cursor by n_bits bits.
/// \return non-zero on success and writes the number of bytes to advance to bytes_to_advance.
int srsran_support_zig_bit_decode_advance(uint8_t* offset,
                                          size_t   remaining_bytes,
                                          uint32_t n_bits,
                                          size_t*  bytes_to_advance);

/// \brief Callbacks used by the Zig bit_decoder implementation.
struct srsran_support_zig_bit_reader {
  void* ctx;
  int (*is_end)(void* ctx);
  uint8_t (*current_byte)(void* ctx);
  void (*advance_byte)(void* ctx);
};

/// \brief Reads n_bits (MSB first) from a bit decoder stream into *out.
/// \return non-zero on success, zero if the stream ended before all bits were read.
int srsran_support_zig_bit_decode_bits(const struct srsran_support_zig_bit_reader* reader,
                                       uint8_t*                                    offset,
                                       uint32_t                                    n_bits,
                                       uint64_t*                                   out);

/// \brief Reads len bytes from a bit decoder stream (aligned or unaligned).
/// \return non-zero on success, zero if the stream ended before all bytes were read.
int srsran_support_zig_bit_decode_bytes(const struct srsran_support_zig_bit_reader* reader,
                                        uint8_t*                                    offset,
                                        uint8_t*                                    out,
                                        size_t                                      len,
                                        size_t                                      remaining_bytes);


/// \brief Parses an IPv4/IPv6 string into a Linux sockaddr_storage.
/// \return SRSRAN_SUPPORT_ZIG_OK on success.
int srsran_support_zig_tla_from_string(const char* ip_str,
                                       size_t      ip_len,
                                       void*       storage,
                                       uint32_t*   addrlen);

/// \brief Parses a 32-bit IPv4 or 128-bit IPv6 bit string into a Linux sockaddr_storage.
/// \return SRSRAN_SUPPORT_ZIG_OK on success.
int srsran_support_zig_tla_from_bitstring(const char* bit_str,
                                          size_t      bit_len,
                                          void*       storage,
                                          uint32_t*   addrlen);

/// \brief Formats a Linux sockaddr_storage as a bit string (32 bits for IPv4, 128 bits for IPv6).
/// \return number of characters written, or -1 on failure.
int srsran_support_zig_tla_to_bitstring(const void* storage, uint32_t addrlen, char* out, size_t out_len);

/// \brief Compares two Linux sockaddr_storage values.
int srsran_support_zig_tla_equal(const void* a, uint32_t a_len, const void* b, uint32_t b_len);

/// \brief Orders two Linux sockaddr_storage values.
int srsran_support_zig_tla_less(const void* a, uint32_t a_len, const void* b, uint32_t b_len);



/// \brief Formats a sockaddr as a numeric host string and port.
/// \return SRSRAN_SUPPORT_ZIG_OK on success.
int srsran_support_zig_getnameinfo(const void* addr,
                                   uint32_t    addrlen,
                                   char*       host,
                                   size_t      host_len,
                                   int*        port);

/// \brief Formats a sockaddr IPv4/IPv6 address as a string.
int srsran_support_zig_sockaddr_to_ip_str(const void* addr, uint32_t addrlen, char* out, size_t out_len);

/// \brief Extracts the port from a sockaddr in host byte order. Sets *ok to non-zero on success.
uint16_t srsran_support_zig_sockaddr_to_port(const void* addr, int* ok);

/// \brief Socket option/file-descriptor helpers. Return non-zero on success and write errno on failure.
int srsran_support_zig_set_reuse_addr(int fd, int* err);
int srsran_support_zig_bind_to_interface(int fd, const char* ifname, size_t len, int* err);
int srsran_support_zig_set_receive_timeout(int fd, int64_t seconds, int* err);
int srsran_support_zig_set_non_blocking(int fd, int* err);

/// \brief Returns a static string describing a socket type.
const char* srsran_support_zig_sock_type_to_str(int type);



/// \brief Token bucket state transitions. Return non-zero on success / action required.
int srsran_support_zig_token_bucket_consume(uint32_t* tokens_in_bucket, uint32_t tokens, uint8_t stopped);

/// \brief Refills the bucket and returns whether the refill timer should stop (1), keep running (0), or is stopped (2).
int srsran_support_zig_token_bucket_refill(uint32_t* tokens_in_bucket,
                                           uint32_t  max_tokens,
                                           uint32_t  tokens,
                                           uint8_t   stopped);

/// \brief Marks bucket stopped. Returns 1 if it was previously running.
int srsran_support_zig_token_bucket_stop(uint8_t* stopped);



/// \brief Thread-local execution context description used by task worker pools.
unsigned srsran_support_zig_exec_ctx_get_workers(void);
unsigned srsran_support_zig_exec_ctx_get_worker_index(void);
void     srsran_support_zig_exec_ctx_set(unsigned nof_workers, unsigned worker_index);



/// \brief Decodes a hexadecimal string into bytes. Returns non-zero on success.
int srsran_support_zig_hex_decode(const char* hex, size_t hex_len, uint8_t* out, size_t out_len);

/// \brief Returns the first address >= ptr aligned to alignment (power of two).
uintptr_t srsran_support_zig_align_next(uintptr_t ptr, size_t alignment);



/// \brief Runs a blocking task-worker loop. pop_fn returns non-zero while the loop should continue.
typedef int (*srsran_support_zig_pop_task_fn)(void* ctx);
void srsran_support_zig_worker_loop(void* ctx, srsran_support_zig_pop_task_fn pop_fn);



/// \brief Timer timeout/wheel helpers.
uint32_t srsran_support_zig_timer_next_timeout(uint32_t now, int64_t duration_count);
uint32_t srsran_support_zig_timer_wheel_index(uint32_t timeout, uint32_t mask);

/// \brief Classifies epoll event flags: 0=readable, 1=hang-up, 2=error, 3=other/unhandled.
int srsran_support_zig_epoll_classify(uint32_t events);

/// \brief Sets SCTP_NODELAY on a socket. Returns non-zero on success.
int srsran_support_zig_sctp_set_nodelay(int fd, int value, int* err);



/// \brief YAML config tree adapter callbacks used by Zig config flattening.
struct srsran_support_zig_yaml_node_api {
  void* ctx;
  /// 1=scalar, 2=map, 3=sequence, 4=defined null, 0=other/undefined.
  int (*node_type)(void* ctx, const void* node);
  /// Writes the key of a map entry. Returns non-zero on success.
  int (*map_key)(void* ctx, const void* node, size_t index, const char** data, size_t* len);
  /// Returns number of map entries or sequence elements.
  size_t (*child_count)(void* ctx, const void* node);
  /// Returns opaque pointer to map value at index.
  const void* (*map_value)(void* ctx, const void* node, size_t index);
  /// Returns opaque pointer to sequence item at index.
  const void* (*seq_item)(void* ctx, const void* node, size_t index);
  /// Returns scalar data of node.
  const char* (*scalar_data)(void* ctx, const void* node, size_t* len);
  /// Returns dumped scalar/sequence item text.
  const char* (*dump_data)(void* ctx, const void* node, size_t* len);
};

struct srsran_support_zig_yaml_emit_api {
  void* ctx;
  int (*emit_item)(void*                                ctx,
                   const char*                          name,
                   size_t                               name_len,
                   const char* const*                   parents,
                   const size_t*                        parent_lens,
                   size_t                               nof_parents,
                   const char* const*                   inputs,
                   const size_t*                        input_lens,
                   size_t                               nof_inputs);
};

/// \brief Flattens a YAML config tree into CLI ConfigItem emission callbacks.
/// \return SRSRAN_SUPPORT_ZIG_OK on success, -1 on adapter error.
int srsran_support_zig_yaml_flatten(const struct srsran_support_zig_yaml_node_api* node_api,
                                    const struct srsran_support_zig_yaml_emit_api* emit_api,
                                    const void*                                  root);



/// \brief Priority queue pop helpers using callbacks.
typedef int (*srsran_support_zig_priority_try_pop_fn)(void* ctx, size_t queue_idx);
typedef size_t (*srsran_support_zig_priority_try_pop_bulk_fn)(void* ctx,
                                                              size_t queue_idx,
                                                              size_t offset,
                                                              size_t max_count);
int    srsran_support_zig_priority_try_pop(void* ctx, size_t nof_queues, srsran_support_zig_priority_try_pop_fn fn);
size_t srsran_support_zig_priority_try_pop_bulk(void*                                  ctx,
                                                size_t                                 nof_queues,
                                                size_t                                 batch_size,
                                                srsran_support_zig_priority_try_pop_bulk_fn fn);

/// \brief Execution manager context insertion/rollback callback interface.
struct srsran_support_zig_exec_manager_api {
  void* ctx;
  int (*is_null_context)(void* ctx);
  int (*context_name)(void* ctx, const char** data, size_t* len);
  int (*insert_context)(void* ctx, const char* name, size_t len);
  void (*erase_context)(void* ctx, const char* name, size_t len);
  size_t (*executor_count)(void* ctx);
  int (*executor_name)(void* ctx, size_t idx, const char** data, size_t* len);
  void* (*executor_ptr)(void* ctx, size_t idx);
  int (*insert_executor)(void* ctx, const char* name, size_t len, void* ptr);
  void (*erase_executor)(void* ctx, const char* name, size_t len);
};

/// \brief Adds an execution context and its executors, rolling back on failure.
/// \return 0 success, 1 null context, 2 empty name, 3 duplicate context, 4 duplicate/invalid executor.
int srsran_support_zig_exec_manager_add_context(const struct srsran_support_zig_exec_manager_api* api);


/// \brief Byte buffer linked-list operation callbacks (opaque nodes owned by C++).
typedef const void* (*srsran_support_zig_bb_next_fn)(void* ctx, const void* node);
typedef size_t (*srsran_support_zig_bb_len_fn)(void* ctx, const void* node);
typedef void (*srsran_support_zig_bb_trim_fn)(void* ctx, const void* node, size_t bytes);
typedef const void* (*srsran_support_zig_bb_pop_head_fn)(void* ctx, const void* node);
typedef int (*srsran_support_zig_bb_append_segment_fn)(void* ctx, const void* head, const void* segment);
typedef void (*srsran_support_zig_bb_destroy_node_fn)(void* ctx, const void* node);

/// \brief Removes nof_bytes from the head segment chain using opaque callbacks.
void srsran_support_zig_bb_trim_head(void*                             ctx,
                                     const void*                       head,
                                     size_t                            nof_bytes,
                                     srsran_support_zig_bb_len_fn      len_fn,
                                     srsran_support_zig_bb_trim_fn     trim_fn,
                                     srsran_support_zig_bb_pop_head_fn pop_head_fn);

/// \brief Appends all segments after head into head and destroys them.
int srsran_support_zig_bb_linearize(void*                                   ctx,
                                    const void*                             head,
                                    srsran_support_zig_bb_next_fn           next_fn,
                                    srsran_support_zig_bb_append_segment_fn append_fn,
                                    srsran_support_zig_bb_destroy_node_fn   destroy_fn);

/// \brief Computes byte_buffer_chain slice array alignment and capacity.
void srsran_support_zig_chain_layout(void*   mem,
                                     size_t  alignment,
                                     size_t  slice_size,
                                     size_t  mem_block_size,
                                     void**  slices_ptr,
                                     size_t* max_slices);


/// \\brief CLI11 app/option inspection callbacks used by Zig to_config traversal.
struct srsran_support_zig_cli_api {
  void* ctx;
  size_t (*option_count)(void* ctx, const void* app);
  int (*option_info)(void*                                   ctx,
                     const void*                             app,
                     size_t                                  index,
                     const char**                            name,
                     size_t*                                 name_len,
                     int*                                    configurable,
                     unsigned*                               type_size,
                     unsigned*                               count,
                     size_t*                                 results_count,
                     const char**                            default_str,
                     size_t*                                 default_len);
  int (*option_result)(void*       ctx,
                       const void* app,
                       size_t      option_index,
                       size_t      result_index,
                       const char** data,
                       size_t*      len);
  size_t (*subcommand_count)(void* ctx, const void* app);
  int (*subcommand_info)(void*       ctx,
                         const void* app,
                         size_t      index,
                         const void** child_app,
                         const char** name,
                         size_t*      name_len,
                         int*         disabled,
                         unsigned*    count);
};

/// \\brief YAML map building callbacks for Zig to_config traversal.
struct srsran_support_zig_yaml_builder_api {
  void* ctx;
  const void* (*create_map)(void* ctx);
  int (*set_scalar_string)(void* ctx, const void* map, const char* key, size_t key_len, const char* val, size_t val_len);
  int (*append_loaded_result)(void* ctx, const void* map, const char* key, size_t key_len, const char* val, size_t val_len);
  int (*set_default_loaded)(void* ctx, const void* map, const char* key, size_t key_len, const char* val, size_t val_len);
  int (*set_bool)(void* ctx, const void* map, const char* key, size_t key_len, int value);
  int (*set_count)(void* ctx, const void* map, const char* key, size_t key_len, size_t value);
  int (*attach_subcommand)(void* ctx, const void* parent, const char* key, size_t key_len, const void* child);
  void (*emit_dump)(void* ctx, const void* root);
};

/// \\brief Serializes a CLI11 app tree to YAML via the provided callbacks.
int srsran_support_zig_yaml_to_config(const struct srsran_support_zig_cli_api*          cli,
                                      const struct srsran_support_zig_yaml_builder_api* builder,
                                      const void*                                       app,
                                      int                                               default_also);


#ifdef __cplusplus
}
#endif
