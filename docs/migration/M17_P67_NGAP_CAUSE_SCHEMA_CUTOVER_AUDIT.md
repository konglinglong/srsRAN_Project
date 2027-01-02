# M17 P67 NGAP Cause Schema Codec 生产路径接入

- **生产路径**：在 `ngap_asn1` 目标中新增 `zig/asn1/ngap_cause_schema_bridge.cpp`，通过 linker `--wrap` 包装生成 `asn1::ngap::cause_c::pack/unpack`（2 个新 wrap 符号，总 **80**）；`zig_codec_scope` 激活时五个 Cause 分支由 Zig schema codec 编解码，未激活或 `ENABLE_ZIG_PROTO=OFF` 调用原 C++ `__real_*`。
- **位偏移兼容**：Cause 可出现在 PDU 任意 bit offset；pack 将 Zig 输出位逐位写入目标 `bit_ref`，unpack 通过 `cbit_ref` 探针复制最多 2 字节后 `advance_bits` 精确消费，避免假设字节对齐或整体重写 byte_buffer。
- **choice-Extensions**：`Cause-ExtIEs` 是空 IE 对象集，生成 C++ codec 对 choice-Extensions pack 返回 `ENCODE_FAIL`；wrapper 对该分支显式回退到原 C++ `__real_cause_pack/unpack`，测试确认 pack 错误码、decode 行为与消费位距离与 fallback 完全一致。
- **一致性验证**：新增 `ngap_cause_wrapper_uses_zig_schema_codec`（13 组值覆盖五分支及扩展值，断言 schema 后端调用计数增长、字节一致、双向解析一致）与 `ngap_cause_wrapper_preserves_choice_extensions_fallback`；原 P65 pilot 测试保持通过。
- **P67 门禁**：Zig **341/341**、`zig build test` **196/196**、M11 **307/307**、fallback **153/153**、ASN.1 oracle Zig ON **100% tests passed, 0 tests failed out of 64**、fallback **100% tests passed, 0 tests failed out of 43**、32/32 配置矩阵、aarch64/native rc 0、ZeroMQ TCP **56.0 Mbps** / crc=OK 12707 KO 0、直接 gNB `5e7ffa49166655d5584feb453fcc295e37a6b67d98093d223007709d309547d8`；证据 `results_zmq/m11_p67/`。
- **审计**：`M17_P67_NGAP_CAUSE_SCHEMA_CUTOVER_AUDIT.json` **9/9 checks**；48 个 `lib/asn1` 白名单生成文件保持不变。
