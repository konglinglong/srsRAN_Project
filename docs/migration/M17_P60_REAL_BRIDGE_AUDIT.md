# M17 P60 REAL 原语 Zig bridge 接入

- 新增 2 个 wrap 符号（总 **47**）：`pack_unconstrained_real`、`unpack_unconstrained_real`，bridge 中 REAL 编码/解码的位字段读写与 length determinant 全部通过 Zig 原语执行，fallback 继续调用原 C++ 实现。
- 新增 `real_primitive_wrapped_backend_matches_fallback` 差分测试，覆盖 0、有限值、±inf、NaN、aligned/unaligned，逐字节对比 Zig/fallback 并校验浮点位模式，断言 `zig_codec_backend_calls()` 增长。
- **P60 门禁**：Zig **340/340**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 56**、fallback **100% tests passed, 0 tests failed out of 41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **27.2 Mbps** / crc=OK 8458 KO 0、直接 gNB `ee56a5094d147b57c4ea2f81d435ecb82b8b3911bfc2bf1538e93ea2ad7c3a8f`；证据 `results_zmq/m11_p60/`。
- **审计**：`M17_P60_REAL_BRIDGE_AUDIT.json` **7/7 checks**；48 个 `lib/asn1` 白名单保持不变。
