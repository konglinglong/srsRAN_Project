# M17 P59 Restricted-string 工具 Zig bridge 接入

- 新增 2 个 wrap 符号（总 **45**）：`asn_string_utils::pack`、`unpack`，字符串长度/字符位宽/对齐逻辑通过 bridge 调用 Zig bit writer/reader 与 length determinant/constrained 原语，fallback 继续调用原 C++ 实现。
- 新增 `string_utils_wrapped_backend_matches_fallback` 差分测试，覆盖 aligned/unaligned、extended、fixed-size 与不同字符位宽的字符串编解码，逐字节对比 Zig/fallback 并断言 `zig_codec_backend_calls()` 增长。
- **P59 门禁**：Zig **340/340**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 55**、fallback **100% tests passed, 0 tests failed out of 41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **48.8 Mbps** / crc=OK 11692 KO 0、直接 gNB `0a24d0d2548d9864e7c2a6febe73943e7db6115eb89950d83e4b34c3a6308473`；证据 `results_zmq/m11_p59/`。
- **审计**：`M17_P59_STRING_BRIDGE_AUDIT.json` **7/7 checks**；48 个 `lib/asn1` 白名单保持不变。
