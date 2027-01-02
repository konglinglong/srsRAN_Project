# M17 P58 Bitstring 工具 Zig bridge 接入

- 新增 3 个 wrap 符号（总 **43**）：`bitstring_utils::pack`、`unpack_length_prefix`、`unpack_bitfield`，bridge 中 bitfield/length prefix 逻辑通过 Zig bit writer/reader 与 length determinant 原语执行，fallback 继续调用 C++ 原实现。
- 新增 `bitstring_wrapped_backend_matches_fallback` 差分测试，覆盖 fixed/bounded/extended/aligned 位串编解码，逐字节对比 Zig/fallback 并断言 `zig_codec_backend_calls()` 增长。
- **P58 门禁**：Zig **340/340**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 54**、fallback **100% tests passed, 0 tests failed out of 41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **36.8 Mbps** / crc=OK 10027 KO 0、直接 gNB `7398f9a31623fe86b5b8b038f43c7724124f85113b87c9fe337dc64c364bda25`；证据 `results_zmq/m11_p58/`。
- **审计**：`M17_P58_BITSTRING_BRIDGE_AUDIT.json` **7/7 checks**；48 个 `lib/asn1` 白名单保持不变。
