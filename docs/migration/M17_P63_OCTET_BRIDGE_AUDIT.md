# M17 P63 Octet String / Bytes IO Zig bridge 接入与覆盖率审计

- 新增 7 个 wrap 符号（总 **78**）：`bit_ref::pack_bytes(span)`、`bit_ref::pack_bytes(byte_buffer_view)`、`cbit_ref::unpack_bytes(span)`、`unbounded_octstring<false/true>::pack/unpack`；非对齐路径通过 Zig bit writer/reader 原语逐字节编解码，对齐路径保持原 C++ append/copy 语义，`unbounded_octstring` 长度前缀经 Zig length determinant，fallback 继续调用原 C++ 实现。
- 新增 `unbounded_octstring_wrapped_backend_matches_fallback` 与 `bytes_io_wrapped_backend_matches_fallback` 差分测试，覆盖对齐/非对齐、span/byte_buffer_view、aligned/unbounded_octstring，逐字节对比 Zig/fallback 并断言 `zig_codec_backend_calls()` 增长。
- 生成覆盖报告 `M17_P63_BRIDGE_COVERAGE.md`：列出 P63 已覆盖 octet/bytes 原语及仍未 wrap 的 C++ 表面（状态操作、模板分发层、白名单 schema 绑定等）。
- **P63 门禁**：Zig **340/340**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 60**、fallback **100% tests passed, 0 tests failed out of 41**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **51.8 Mbps** / crc=OK 12097 KO 0、直接 gNB `694e60def7c872e3b5efe6c4e7f42c34a5ba61d6cb520a879b66b5c4a66137ab`；证据 `results_zmq/m11_p63/`。
- **审计**：`M17_P63_OCTET_BRIDGE_AUDIT.json` **8/8 checks**；48 个 `lib/asn1` 白名单保持不变。
