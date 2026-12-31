# Shared pure Zig modules

This directory contains pure Zig implementation modules shared by multiple
Zig domain libraries (for example `ran` and `mac`) without exporting duplicate
C ABI symbols.

Rules:

- A shared module must not declare `export fn` C ABI symbols.
- Consumers import it through a named Zig module in `build.zig`
  (see the `tbs` module and `zig/shared/tbs.zig`).
- Tables and constants live in exactly one shared module; each domain adds its
  own C ABI adapter functions.
- Changes to a shared module must pass the `ran` and `mac` test suites and the
  full M11 batch gates.
