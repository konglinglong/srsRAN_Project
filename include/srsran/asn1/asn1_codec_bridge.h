/*
 * Copyright 2021-2026 Software Radio Systems Limited
 * SPDX-License-Identifier: AGPL-3.0-or-later
 */

#pragma once

namespace asn1 {

#if defined(SRSRAN_USE_ZIG_PROTO) && defined(SRSRAN_ASN1_ZIG_BRIDGE)
/// Number of Zig PER primitive calls made through the bridge (diagnostics/conformance).
unsigned long zig_codec_backend_calls();

/// Returns true when a Zig PER codec scope is currently active.
bool zig_codec_bridge_active();

/// Activates the Zig PER codec backend for the lifetime of this scope.
/// Nested scopes are supported; when all scopes are destroyed the C++ fallback is restored.
class zig_codec_scope
{
public:
  zig_codec_scope();
  ~zig_codec_scope();
  zig_codec_scope(const zig_codec_scope&)            = delete;
  zig_codec_scope& operator=(const zig_codec_scope&) = delete;

private:
  bool prev_enabled;
};
#else
class zig_codec_scope
{
public:
  zig_codec_scope() {}
  ~zig_codec_scope() {}
  zig_codec_scope(const zig_codec_scope&)            = delete;
  zig_codec_scope& operator=(const zig_codec_scope&) = delete;
};
#endif

} // namespace asn1
