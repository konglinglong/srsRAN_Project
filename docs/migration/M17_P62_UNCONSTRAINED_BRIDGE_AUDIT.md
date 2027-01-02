# M17 P62 Unconstrained Whole Number / Integer Zig bridge 接入

- 新增 24 个 wrap 符号（总 **71**）：`pack/unpack_unconstrained_whole_number` 8 种类型与 `pack/unpack_unconstrained_integer` 4 种有符号类型；bridge 的未约束整型长度计算、length determinant、字节对齐与位字段读写通过 Zig bit writer/reader/length 原语执行，fallback 继续调用原 C++ 实现。
- 新增 `unconstrained_whole_number_wrapped_backend_matches_fallback` 与 `unconstrained_integer_wrapped_backend_matches_fallback` 差分测试，覆盖 8/16/32/64 位、aligned/unaligned、has_ext 及跨字节边界值，逐字节对比 Zig/fallback 并断言 `zig_codec_backend_calls()` 增长。
- **P62 门禁**：Zig **340/340**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 58**、fallback **100% tests passed, 0 tests failed out of 41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **49.8 Mbps** / crc=OK 11860 KO 0、直接 gNB `ac17de4ecd356c90ad23446f7f08ec3ce0741b228fd6cedd13f0d5bfba28b0c5`；证据 `results_zmq/m11_p62/`。
- **审计**：`M17_P62_UNCONSTRAINED_BRIDGE_AUDIT.json` **7/7 checks**；48 个 `lib/asn1` 白名单保持不变。
