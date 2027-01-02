# M17 P63 ASN.1 Bridge Coverage Report

- Canonical wrap symbols: **92** (P62 71 + P63 7).
- Bridge scope: PER bit/length/whole-number/norm-small/enum/bitstring/restricted-string/REAL/octet-string primitives.

## Covered by P63

- `bit_ref::pack_bytes(span<const uint8_t>)`
- `bit_ref::pack_bytes(byte_buffer_view)`
- `cbit_ref::unpack_bytes(span<uint8_t>)`
- `unbounded_octstring<false>::pack/unpack`
- `unbounded_octstring<true>::pack/unpack`

## Remaining unwrapped C++ surface

- bit_ref::align_bytes_zero / cbit_ref::align_bytes / advance_bits / advance_bytes: state-only operations, exercised through wrapped bit/length primitives
- pack_integer / unpack_integer / pack_length / unpack_length templates: C++ dispatch layer over already wrapped constrained/unconstrained/whole-number primitives
- fixed_octstring / bounded_octstring / bitstring templates: header-inline loops over wrapped bit_ref/cbit_ref pack/unpack primitives
- octet_string_helper conversions (to_uint, to_octet_string, hex helpers): non-PER utility helpers, not wire codec primitives
- protocol schema bindings in lib/asn1 generated files: intentionally frozen on the 48-file whitelist; P65 schema pilot explores Zig schema codegen
